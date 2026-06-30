package com.varun.expense_tracker_fe

import android.content.Context
import android.util.Log
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import org.json.JSONObject

class SmsUploadWorker(
    appContext: Context,
    workerParameters: WorkerParameters,
) : CoroutineWorker(appContext, workerParameters) {
    override suspend fun doWork(): Result {
        if (!isSmsTrackingEnabled()) {
            Log.i(TAG, "SMS auto tracking disabled; skipping upload.")
            return Result.success()
        }

        val accessToken = MainActivity.encryptedPreferences(applicationContext)
            .getString(MainActivity.KEY_GOOGLE_ACCESS_TOKEN, null)

        if (accessToken.isNullOrBlank()) {
            Log.w(TAG, "No Google access token available; skipping SMS upload.")
            return Result.retry()
        }

        val body = inputData.getString(KEY_BODY).orEmpty()
        if (body.isBlank()) {
            Log.i(TAG, "SMS body is blank; skipping upload.")
            return Result.success()
        }

        return try {
            uploadSms(accessToken)
            Result.success()
        } catch (error: Exception) {
            Log.e(TAG, "Failed to upload SMS expense.", error)
            Result.retry()
        }
    }

    private fun isSmsTrackingEnabled(): Boolean {
        val preferences = applicationContext.getSharedPreferences(
            "FlutterSharedPreferences",
            Context.MODE_PRIVATE,
        )
        return preferences.getBoolean("flutter.smsTrackingEnabled", false)
    }

    private fun uploadSms(accessToken: String) {
        val url = URL("${BuildConfig.API_BASE_URL}/sms/expenses")
        val connection = (url.openConnection() as HttpURLConnection).apply {
            requestMethod = "POST"
            connectTimeout = 15_000
            readTimeout = 20_000
            doOutput = true
            setRequestProperty("Accept", "application/json")
            setRequestProperty("Content-Type", "application/json")
            setRequestProperty("Authorization", "Bearer $accessToken")
        }

        val payload = JSONObject()
            .put("message", inputData.getString(KEY_BODY).orEmpty())

        OutputStreamWriter(connection.outputStream).use { writer ->
            writer.write(payload.toString())
        }

        val responseCode = connection.responseCode
        connection.disconnect()

        if (responseCode !in 200..299) {
            throw IllegalStateException("SMS upload failed with HTTP $responseCode.")
        }
    }

    companion object {
        const val KEY_SENDER = "sender"
        const val KEY_BODY = "body"
        const val KEY_RECEIVED_AT = "receivedAt"

        private const val TAG = "SmsUploadWorker"
    }
}
