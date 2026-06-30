package com.varun.expense_tracker_fe

import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class SmsFilterTest {
    private val filter = SmsFilter()

    @Test
    fun shouldProcessHdfcDebitTransactionSms() {
        val message = """
            Sent Rs.100.00
            From HDFC Bank A/C *XXXX
            To COFFEE SHASTRA
            On 30/06/26
            Ref 125402146719
        """.trimIndent()

        assertTrue(filter.shouldProcess("HDFCBK", message))
    }

    @Test
    fun shouldIgnoreOtpSms() {
        assertFalse(filter.shouldProcess("HDFCBK", "Your OTP is 123456."))
    }

    @Test
    fun shouldIgnoreLoanOfferSms() {
        assertFalse(
            filter.shouldProcess(
                "HDFCBK",
                "Pre-approved personal loan up to Rs.10,00,000.",
            ),
        )
    }

    @Test
    fun shouldIgnoreCashbackOfferSms() {
        assertFalse(filter.shouldProcess("HDFCBK", "Get 20% cashback on Swiggy."))
    }

    @Test
    fun shouldIgnoreCreditAlertSms() {
        assertFalse(filter.shouldProcess("HDFCBK", "Rs.5000 credited to your HDFC account."))
    }
}
