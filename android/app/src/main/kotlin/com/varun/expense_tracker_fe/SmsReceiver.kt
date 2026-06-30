package com.varun.expense_tracker_fe

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.provider.Telephony
import android.util.Log
import androidx.work.Data
import androidx.work.OneTimeWorkRequestBuilder
import androidx.work.WorkManager

class SmsReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (!isSmsTrackingEnabled(context)) {
            Log.i(TAG, "SMS auto tracking disabled; ignoring incoming SMS.")
            return
        }

        if (intent.action != Telephony.Sms.Intents.SMS_RECEIVED_ACTION) {
            return
        }

        val messages = Telephony.Sms.Intents.getMessagesFromIntent(intent)
        if (messages.isEmpty()) {
            return
        }

        val sender = messages.firstOrNull()?.originatingAddress.orEmpty()
        val body = messages.joinToString(separator = "") { it.messageBody.orEmpty() }
        val receivedAt = messages.firstOrNull()?.timestampMillis ?: System.currentTimeMillis()

        val data = Data.Builder()
            .putString(SmsUploadWorker.KEY_SENDER, sender)
            .putString(SmsUploadWorker.KEY_BODY, body)
            .putLong(SmsUploadWorker.KEY_RECEIVED_AT, receivedAt)
            .build()

        val request = OneTimeWorkRequestBuilder<SmsUploadWorker>()
            .setInputData(data)
            .build()

        WorkManager.getInstance(context).enqueue(request)
    }

    private fun isSmsTrackingEnabled(context: Context): Boolean {
        val preferences = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        return preferences.getBoolean("flutter.smsTrackingEnabled", false)
    }

    companion object {
        private const val TAG = "SmsReceiver"
    }
}
