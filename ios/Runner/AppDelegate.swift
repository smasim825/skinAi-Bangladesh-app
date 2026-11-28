import AVFoundation
import CoreML
import Flutter
import QuickLook
import Speech
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate, QLPreviewControllerDataSource {
  private var compiledModelUrl: URL?
  private var cachedSourcePath: String?
  private var cachedModel: MLModel?
  private var previewPdfUrl: URL?

  private var speechChannel: FlutterMethodChannel?
  private var speechRecognizer: SFSpeechRecognizer?
  private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
  private var recognitionTask: SFSpeechRecognitionTask?
  private let audioEngine = AVAudioEngine()
  private var audioRecorder: AVAudioRecorder?
  private var recordedAudioUrl: URL?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)

    let channel = FlutterMethodChannel(
      name: "com.skinaibangladesh/offline_ai",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )

    let speech = FlutterMethodChannel(
      name: "com.skinaibangladesh/speech",
      binaryMessenger: engineBridge.applicationRegistrar.messenger()
    )
    self.speechChannel = speech
    speech.setMethodCallHandler { [weak self] call, result in
      if call.method == "startAudioRecord" {
        self?.startAudioRecording(result: result)
      } else if call.method == "stopAudioRecord" {
        self?.stopAudioRecording(result: result)
      } else if call.method == "openAppSettings" {
        DispatchQueue.main.async {
          if let url = URL(string: UIApplication.openSettingsURLString) {
            UIApplication.shared.open(url)
          }
          result(true)
        }
      } else if call.method == "startSpeech" {
        let langCode = (call.arguments as? [String: Any])?["languageCode"] as? String ?? "bn-BD"
        self?.startNativeSpeech(languageCode: langCode)
        result(true)
      } else if call.method == "stopSpeech" {
        self?.stopNativeSpeech(notifyEnd: true)
        result(true)
      } else {
        result(FlutterMethodNotImplemented)
      }
    }

    channel.setMethodCallHandler { [weak self] call, result in
      if call.method == "openPdf" {
        guard
          let args = call.arguments as? [String: Any],
          let filePath = args["filePath"] as? String
        else {
          result(
            FlutterError(
              code: "INVALID_ARGS",
              message: "Missing filePath.",
              details: nil
            )
          )
          return
        }
        DispatchQueue.main.async {
          self?.presentPdfPreview(at: filePath, result: result)
        }
        return
      }

      guard call.method == "runInference" else {
        result(FlutterMethodNotImplemented)
        return
      }

      guard
        let args = call.arguments as? [String: Any],
        let modelPath = args["modelPath"] as? String,
        let tensorData = args["tensor"] as? FlutterStandardTypedData
      else {
        result(
          FlutterError(
            code: "INVALID_ARGS",
            message: "Missing modelPath or tensor.",
            details: nil
          )
        )
        return
      }

      DispatchQueue.global(qos: .userInitiated).async {
        do {
          let logits = try self?.runCoreMLInference(
            modelPath: modelPath,
            tensorBytes: tensorData.data
          ) ?? []
          DispatchQueue.main.async {
            result(logits)
          }
        } catch {
          DispatchQueue.main.async {
            result(
              FlutterError(
                code: "COREML_ERROR",
                message: error.localizedDescription,
                details: nil
              )
            )
          }
        }
      }
    }
  }

  private func runCoreMLInference(modelPath: String, tensorBytes: Data) throws -> [Double] {
    let model = try loadOrCompileModel(at: modelPath)

    let expectedCount = 3 * 224 * 224
    let floatCount = tensorBytes.count / MemoryLayout<Float>.size
    guard floatCount == expectedCount else {
      throw NSError(
        domain: "SkinAICoreML",
        code: 1,
        userInfo: [NSLocalizedDescriptionKey: "Unexpected tensor length: \(floatCount)"]
      )
    }

    let multiArray = try MLMultiArray(shape: [1, 3, 224, 224], dataType: .float32)
    let strides = multiArray.strides.map { $0.intValue }
    let dstPtr = multiArray.dataPointer.assumingMemoryBound(to: Float.self)
    tensorBytes.withUnsafeBytes { rawBuffer in
      guard let baseAddress = rawBuffer.baseAddress else { return }
      if strides == [3 * 224 * 224, 224 * 224, 224, 1] {
        memcpy(multiArray.dataPointer, baseAddress, tensorBytes.count)
      } else {
        let src = rawBuffer.bindMemory(to: Float.self)
        for c in 0..<3 {
          for y in 0..<224 {
            for x in 0..<224 {
              let srcIdx = c * 224 * 224 + y * 224 + x
              let dstIdx = c * strides[1] + y * strides[2] + x * strides[3]
              dstPtr[dstIdx] = src[srcIdx]
            }
          }
        }
      }
    }

    let inputName = model.modelDescription.inputDescriptionsByName["pixel_values"] != nil
      ? "pixel_values"
      : (model.modelDescription.inputDescriptionsByName.keys.first ?? "pixel_values")
    let outputName = model.modelDescription.outputDescriptionsByName["logits"] != nil
      ? "logits"
      : (model.modelDescription.outputDescriptionsByName.keys.first ?? "logits")

    let provider = try MLDictionaryFeatureProvider(dictionary: [
      inputName: MLFeatureValue(multiArray: multiArray)
    ])
    let output = try model.prediction(from: provider)

    guard let logitsArray = output.featureValue(for: outputName)?.multiArrayValue else {
      throw NSError(
        domain: "SkinAICoreML",
        code: 2,
        userInfo: [NSLocalizedDescriptionKey: "Missing logits output (\(outputName)) from CoreML model."]
      )
    }

    var logits: [Double] = []
    logits.reserveCapacity(logitsArray.count)
    for i in 0..<logitsArray.count {
      logits.append(logitsArray[i].doubleValue)
    }
    return logits
  }

  private func loadOrCompileModel(at sourcePath: String) throws -> MLModel {
    if let cachedModel = cachedModel, cachedSourcePath == sourcePath {
      return cachedModel
    }

    let sourceUrl = URL(fileURLWithPath: sourcePath)
    let compiledDestination = sourceUrl
      .deletingPathExtension()
      .appendingPathExtension("mlmodelc")

    if !FileManager.default.fileExists(atPath: compiledDestination.path) {
      let tempCompiled = try MLModel.compileModel(at: sourceUrl)
      if FileManager.default.fileExists(atPath: compiledDestination.path) {
        try FileManager.default.removeItem(at: compiledDestination)
      }
      try FileManager.default.moveItem(at: tempCompiled, to: compiledDestination)
    }

    let config = MLModelConfiguration()
    config.computeUnits = .all
    let model: MLModel
    do {
      model = try MLModel(contentsOf: compiledDestination, configuration: config)
    } catch {
      // Recover if a previous .mlmodelc compile was partial/corrupted, or try CPU-only
      try? FileManager.default.removeItem(at: compiledDestination)
      let tempCompiled = try MLModel.compileModel(at: sourceUrl)
      try FileManager.default.moveItem(at: tempCompiled, to: compiledDestination)
      config.computeUnits = .cpuAndGPU
      model = try MLModel(contentsOf: compiledDestination, configuration: config)
    }
    self.compiledModelUrl = compiledDestination
    self.cachedSourcePath = sourcePath
    self.cachedModel = model
    return model
  }

  private func presentPdfPreview(at filePath: String, result: @escaping FlutterResult) {
    previewPdfUrl = URL(fileURLWithPath: filePath)
    let previewController = QLPreviewController()
    previewController.dataSource = self

    guard
      let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
      let root = scene.windows.first(where: { $0.isKeyWindow })?.rootViewController
    else {
      result(
        FlutterError(
          code: "NO_ROOT_VC",
          message: "Unable to find root view controller.",
          details: nil
        )
      )
      return
    }

    var presenter = root
    while let presented = presenter.presentedViewController {
      presenter = presented
    }
    presenter.present(previewController, animated: true) {
      result(true)
    }
  }

  func numberOfPreviewItems(in controller: QLPreviewController) -> Int {
    return previewPdfUrl == nil ? 0 : 1
  }

  func previewController(
    _ controller: QLPreviewController,
    previewItemAt index: Int
  ) -> QLPreviewItem {
    return previewPdfUrl! as NSURL
  }

  // MARK: - Native iOS Speech Recognition

  private func startNativeSpeech(languageCode: String) {
    SFSpeechRecognizer.requestAuthorization { [weak self] authStatus in
      DispatchQueue.main.async {
        guard let self = self else { return }
        guard authStatus == .authorized else {
          self.speechChannel?.invokeMethod("onSpeechError", arguments: ["error": "speech_permission_denied"])
          return
        }

        let handleMicPermission: (Bool) -> Void = { granted in
          DispatchQueue.main.async {
            guard granted else {
              self.speechChannel?.invokeMethod("onSpeechError", arguments: ["error": "mic_permission_denied"])
              return
            }
            self.beginRecognitionSession(languageCode: languageCode)
          }
        }

        if #available(iOS 17.0, *) {
          AVAudioApplication.requestRecordPermission(completionHandler: handleMicPermission)
        } else {
          AVAudioSession.sharedInstance().requestRecordPermission(handleMicPermission)
        }
      }
    }
  }

  private func beginRecognitionSession(languageCode: String) {
    stopNativeSpeech(notifyEnd: false)

    let preferred = SFSpeechRecognizer(locale: Locale(identifier: languageCode))
    let fallbackBn = SFSpeechRecognizer(locale: Locale(identifier: "bn-IN"))
    let fallbackEn = SFSpeechRecognizer(locale: Locale(identifier: "en-US"))

    let recognizer = (preferred?.isAvailable == true ? preferred : nil)
      ?? (fallbackBn?.isAvailable == true ? fallbackBn : nil)
      ?? fallbackEn

    guard let recognizer = recognizer, recognizer.isAvailable else {
      speechChannel?.invokeMethod("onSpeechError", arguments: ["error": "recognizer_unavailable"])
      return
    }
    speechRecognizer = recognizer

    do {
      let audioSession = AVAudioSession.sharedInstance()
      try audioSession.setCategory(.record, mode: .measurement, options: .duckOthers)
      try audioSession.setActive(true, options: .notifyOthersOnDeactivation)

      let request = SFSpeechAudioBufferRecognitionRequest()
      request.shouldReportPartialResults = true
      recognitionRequest = request

      let inputNode = audioEngine.inputNode
      let recordingFormat = inputNode.outputFormat(forBus: 0)
      inputNode.removeTap(onBus: 0)
      inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { buffer, _ in
        request.append(buffer)
      }

      audioEngine.prepare()
      try audioEngine.start()

      recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
        guard let self = self else { return }
        if let result = result {
          let text = result.bestTranscription.formattedString
          DispatchQueue.main.async {
            self.speechChannel?.invokeMethod("onSpeechResult", arguments: ["transcript": text])
          }
          if result.isFinal {
            DispatchQueue.main.async {
              self.stopNativeSpeech(notifyEnd: true)
            }
          }
        } else if let error = error {
          DispatchQueue.main.async {
            self.speechChannel?.invokeMethod("onSpeechError", arguments: ["error": error.localizedDescription])
            self.stopNativeSpeech(notifyEnd: true)
          }
        }
      }
    } catch {
      speechChannel?.invokeMethod("onSpeechError", arguments: ["error": error.localizedDescription])
      stopNativeSpeech(notifyEnd: true)
    }
  }

  private func stopNativeSpeech(notifyEnd: Bool) {
    if audioEngine.isRunning {
      audioEngine.stop()
      audioEngine.inputNode.removeTap(onBus: 0)
    }
    recognitionRequest?.endAudio()
    recognitionRequest = nil
    recognitionTask?.cancel()
    recognitionTask = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    if notifyEnd {
      speechChannel?.invokeMethod("onSpeechEnd", arguments: nil)
    }
  }

  // MARK: - iOS Audio Recording for Groq Whisper

  private func startAudioRecording(result: @escaping FlutterResult) {
    let handlePermission: (Bool) -> Void = { [weak self] granted in
      DispatchQueue.main.async {
        guard let self = self else { return }
        guard granted else {
          result(
            FlutterError(
              code: "MIC_DENIED",
              message: "Microphone permission denied.",
              details: nil
            )
          )
          return
        }

        do {
          let session = AVAudioSession.sharedInstance()
          try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
          try session.setActive(true)

          let fileUrl = FileManager.default.temporaryDirectory
            .appendingPathComponent("skinai_voice.m4a")
          if FileManager.default.fileExists(atPath: fileUrl.path) {
            try? FileManager.default.removeItem(at: fileUrl)
          }

          let settings: [String: Any] = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 16000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue,
          ]

          let recorder = try AVAudioRecorder(url: fileUrl, settings: settings)
          recorder.record()
          self.audioRecorder = recorder
          self.recordedAudioUrl = fileUrl
          result(true)
        } catch {
          result(
            FlutterError(
              code: "RECORD_ERROR",
              message: error.localizedDescription,
              details: nil
            )
          )
        }
      }
    }

    if #available(iOS 17.0, *) {
      AVAudioApplication.requestRecordPermission(completionHandler: handlePermission)
    } else {
      AVAudioSession.sharedInstance().requestRecordPermission(handlePermission)
    }
  }

  private func stopAudioRecording(result: @escaping FlutterResult) {
    audioRecorder?.stop()
    audioRecorder = nil
    try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)

    guard let url = recordedAudioUrl, let data = try? Data(contentsOf: url) else {
      result(nil)
      return
    }
    try? FileManager.default.removeItem(at: url)
    recordedAudioUrl = nil
    result(FlutterStandardTypedData(bytes: data))
  }
}
