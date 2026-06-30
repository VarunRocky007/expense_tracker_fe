package com.varun.expense_tracker_fe

import android.content.Context
import androidx.security.crypto.EncryptedSharedPreferences
import androidx.security.crypto.MasterKey
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "com.varun.expense_tracker_fe/secure_storage",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveGoogleAccessToken" -> {
                    val accessToken = call.argument<String>("accessToken")
                    if (accessToken.isNullOrBlank()) {
                        result.error("missing_token", "Google access token is required.", null)
                    } else {
                        securePreferences()
                            .edit()
                            .putString(KEY_GOOGLE_ACCESS_TOKEN, accessToken)
                            .apply()
                        result.success(null)
                    }
                }
                "deleteGoogleAccessToken" -> {
                    securePreferences()
                        .edit()
                        .remove(KEY_GOOGLE_ACCESS_TOKEN)
                        .apply()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun securePreferences() = encryptedPreferences(this)

    companion object {
        const val KEY_GOOGLE_ACCESS_TOKEN = "googleAccessToken"
        const val SECURE_PREFS_NAME = "expense_tracker_secure_preferences"

        fun encryptedPreferences(context: Context) = EncryptedSharedPreferences.create(
            context,
            SECURE_PREFS_NAME,
            MasterKey.Builder(context)
                .setKeyScheme(MasterKey.KeyScheme.AES256_GCM)
                .build(),
            EncryptedSharedPreferences.PrefKeyEncryptionScheme.AES256_SIV,
            EncryptedSharedPreferences.PrefValueEncryptionScheme.AES256_GCM,
        )
    }
}
