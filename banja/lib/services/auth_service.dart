// lib/services/auth_service.dart
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../screens/auth/otp_screen.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static String verificationId = "";

  // lib/services/auth_service.dart
static Future<void> sendOTP(BuildContext context, String phoneNumber) async {
  print("╔══════════════════════════════════════════════╗");
  print("║              SEND OTP DEBUG LOG              ║");
  print("╚══════════════════════════════════════════════╝");
  print("Phone Number: $phoneNumber");
  print("Starting verifyPhoneNumber call...");

  try {
    await FirebaseAuth.instance.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: const Duration(seconds: 60),

      verificationCompleted: (PhoneAuthCredential credential) {
        print("✅ VerificationCompleted: Auto-signed in");
      },

      verificationFailed: (FirebaseAuthException e) {
        print("❌ VERIFICATION FAILED");
        print("Error Code    : ${e.code}");
        print("Error Message : ${e.message}");
        print("Full Error    : $e");

        String userMessage = "Failed to send OTP";

        switch (e.code) {
          case 'invalid-phone-number':
            userMessage = "Invalid phone number format";
            break;
          case 'too-many-requests':
            userMessage = "Too many attempts. Please try again later.";
            break;
          case 'billing-not-enabled':
            userMessage = "Billing not enabled in Firebase";
            break;
          case 'quota-exceeded':
            userMessage = "SMS quota exceeded";
            break;
          case 'network-request-failed':
            userMessage = "Network error. Check your internet connection.";
            break;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(userMessage)),
        );
      },

      codeSent: (String verId, int? resendToken) {
        print("✅ CODE SENT SUCCESSFULLY!");
        print("Verification ID: $verId");
        verificationId = verId;

        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => OTPScreen(phoneNumber: phoneNumber),
          ),
        );
      },

      codeAutoRetrievalTimeout: (String verId) {
        print("⏰ Auto retrieval timeout");
        verificationId = verId;
      },
    );

    print("verifyPhoneNumber call completed without immediate error");
  } catch (e, stackTrace) {
    print("💥 EXCEPTION CAUGHT in sendOTP:");
    print("Error: $e");
    print("Stack Trace: $stackTrace");

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Exception: ${e.toString()}")),
    );
  }

  print("══════════════ SEND OTP PROCESS ENDED ══════════════");
}

  static Future<void> verifyOTP(BuildContext context, String otp) async {
    try {
      PhoneAuthCredential credential = PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: otp,
      );

      await _auth.signInWithCredential(credential);

      // Success - Go to Home
      if (context.mounted) {
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid OTP. Please try again.")),
      );
    }
  }
}