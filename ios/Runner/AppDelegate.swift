import CoreML
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private var compiledModelUrl: URL?
  private var cachedSourcePath: String?
  private var cachedModel: MLModel?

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

    channel.setMethodCallHandler { [weak self] call, result in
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
    tensorBytes.withUnsafeBytes { rawBuffer in
      if let baseAddress = rawBuffer.baseAddress {
        memcpy(multiArray.dataPointer, baseAddress, tensorBytes.count)
      }
    }

    let provider = try MLDictionaryFeatureProvider(dictionary: [
      "pixel_values": MLFeatureValue(multiArray: multiArray)
    ])
    let output = try model.prediction(from: provider)

    guard let logitsArray = output.featureValue(for: "logits")?.multiArrayValue else {
      throw NSError(
        domain: "SkinAICoreML",
        code: 2,
        userInfo: [NSLocalizedDescriptionKey: "Missing logits output from CoreML model."]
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
    let model = try MLModel(contentsOf: compiledDestination, configuration: config)
    self.compiledModelUrl = compiledDestination
    self.cachedSourcePath = sourcePath
    self.cachedModel = model
    return model
  }
}
