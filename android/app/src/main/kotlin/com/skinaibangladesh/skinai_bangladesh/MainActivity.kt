package com.skinaibangladesh.skinai_bangladesh

import ai.onnxruntime.OnnxTensor
import ai.onnxruntime.OrtEnvironment
import ai.onnxruntime.OrtSession
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.nio.FloatBuffer
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val channelName = "com.skinaibangladesh/offline_ai"
    private val executor = Executors.newSingleThreadExecutor()

    private var cachedModelPath: String? = null
    private var cachedSession: OrtSession? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                if (call.method != "runInference") {
                    result.notImplemented()
                    return@setMethodCallHandler
                }

                val modelPath = call.argument<String>("modelPath")
                val tensor = call.argument<FloatArray>("tensor")
                if (modelPath.isNullOrBlank() || tensor == null) {
                    result.error("INVALID_ARGS", "Missing modelPath or tensor.", null)
                    return@setMethodCallHandler
                }

                executor.execute {
                    try {
                        val logits = runOnnxInference(modelPath, tensor)
                        runOnUiThread { result.success(logits) }
                    } catch (e: Exception) {
                        runOnUiThread {
                            result.error(
                                "ONNX_ERROR",
                                e.localizedMessage ?: "Offline inference failed.",
                                null
                            )
                        }
                    }
                }
            }
    }

    @Synchronized
    private fun getOrCreateSession(env: OrtEnvironment, modelPath: String): OrtSession {
        val existing = cachedSession
        if (existing != null && cachedModelPath == modelPath) {
            return existing
        }
        existing?.close()
        val session = env.createSession(modelPath, OrtSession.SessionOptions())
        cachedModelPath = modelPath
        cachedSession = session
        return session
    }

    private fun runOnnxInference(modelPath: String, tensor: FloatArray): List<Double> {
        val expectedCount = 3 * 224 * 224
        if (tensor.size != expectedCount) {
            throw IllegalArgumentException("Unexpected tensor length: ${tensor.size}")
        }

        val env = OrtEnvironment.getEnvironment()
        val session = getOrCreateSession(env, modelPath)
        val inputName = session.inputNames.firstOrNull() ?: "pixel_values"
        val shape = longArrayOf(1L, 3L, 224L, 224L)

        OnnxTensor.createTensor(env, FloatBuffer.wrap(tensor), shape).use { inputTensor ->
            session.run(mapOf(inputName to inputTensor)).use { outputs ->
                val raw = outputs[0].value
                @Suppress("UNCHECKED_CAST")
                val batch = raw as? Array<FloatArray>
                    ?: throw IllegalStateException("Unexpected ONNX output format.")
                return batch[0].map { it.toDouble() }
            }
        }
    }

    override fun onDestroy() {
        cachedSession?.close()
        cachedSession = null
        executor.shutdown()
        super.onDestroy()
    }
}
