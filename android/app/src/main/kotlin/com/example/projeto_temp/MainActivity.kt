package com.example.projeto_temp

import android.app.ActivityManager
import android.content.Context
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Modo seguro (cadeado): fixa o app na tela para a criança não sair
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "falatea/fixar_tela")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    // Aguarda a janela estar pronta, necessário ao abrir o app
                    "fixar" -> window.decorView.post {
                        try {
                            if (!estaFixado()) startLockTask()
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("fixar_tela", e.message, null)
                        }
                    }

                    "soltar" -> try {
                        if (estaFixado()) stopLockTask()
                        result.success(null)
                    } catch (e: Exception) {
                        result.error("fixar_tela", e.message, null)
                    }

                    else -> result.notImplemented()
                }
            }
    }

    private fun estaFixado(): Boolean {
        val gerenciador = getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        return gerenciador.lockTaskModeState != ActivityManager.LOCK_TASK_MODE_NONE
    }
}
