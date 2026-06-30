package com.varun.expense_tracker_fe

class SmsFilter {
    fun shouldProcess(sender: String?, message: String): Boolean {
        return evaluate(sender, message).shouldProcess
    }

    fun evaluate(sender: String?, message: String): Result {
        val normalizedSender = sender.orEmpty().lowercase().trim()
        val normalizedMessage = message.lowercase().trim()

        if (!isHdfcSender(normalizedSender, normalizedMessage)) {
            return Result(false, "sender is not HDFC")
        }

        val ignoredTerm = IGNORED_TERMS.firstOrNull { normalizedMessage.contains(it) }
        if (ignoredTerm != null) {
            return Result(false, "message contains ignored term: $ignoredTerm")
        }

        if (!containsCurrency(normalizedMessage)) {
            return Result(false, "message does not contain Rs or INR")
        }

        if (!containsDebitAction(normalizedMessage)) {
            return Result(false, "message does not contain a debit action")
        }

        if (!containsAmount(normalizedMessage)) {
            return Result(false, "amount not found")
        }

        return Result(true, "likely HDFC debit transaction SMS")
    }

    private fun isHdfcSender(sender: String, message: String): Boolean {
        return sender.contains("hdfcbk") ||
            sender.contains("hdfc") ||
            message.contains("hdfc bank")
    }

    private fun containsCurrency(message: String): Boolean {
        return message.contains("rs") || message.contains("inr")
    }

    private fun containsDebitAction(message: String): Boolean {
        return DEBIT_ACTIONS.any { message.contains(it) }
    }

    private fun containsAmount(message: String): Boolean {
        return containsAmountAfterCurrency(message, "rs") ||
            containsAmountAfterCurrency(message, "inr")
    }

    private fun containsAmountAfterCurrency(message: String, currency: String): Boolean {
        var startIndex = message.indexOf(currency)
        while (startIndex >= 0) {
            var index = startIndex + currency.length
            while (index < message.length && isAmountSeparator(message[index])) {
                index++
            }

            if (index < message.length && message[index].isDigit()) {
                return true
            }

            startIndex = message.indexOf(currency, startIndex + currency.length)
        }

        return false
    }

    private fun isAmountSeparator(character: Char): Boolean {
        return character == '.' || character == ' ' || character == '\t' || character == ':'
    }

    data class Result(
        val shouldProcess: Boolean,
        val reason: String,
    )

    companion object {
        private val DEBIT_ACTIONS = listOf("sent", "debited", "spent")

        private val IGNORED_TERMS = listOf(
            "otp",
            "one time password",
            "verification",
            "offer",
            "cashback offer",
            "pre-approved",
            "loan",
            "credit card offer",
            "statement",
            "minimum due",
            "emi",
            "reward points",
            "voucher",
            "coupon",
            "kyc",
            "password",
            "login",
            "bill reminder",
            "insurance",
            "promotion",
        )
    }
}
