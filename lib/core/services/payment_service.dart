import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentService {
  static final PaymentService _instance = PaymentService._internal();
  factory PaymentService() => _instance;
  PaymentService._internal();

  late Razorpay _razorpay;
  Function(PaymentSuccessResponse)? _onSuccess;
  Function(PaymentFailureResponse)? _onFailure;
  Function(ExternalWalletResponse)? _onExternalWallet;

  void init({
    required Function(PaymentSuccessResponse) onSuccess,
    required Function(PaymentFailureResponse) onFailure,
    required Function(ExternalWalletResponse) onExternalWallet,
  }) {
    _razorpay = Razorpay();
    _onSuccess = onSuccess;
    _onFailure = onFailure;
    _onExternalWallet = onExternalWallet;

    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  void dispose() {
    _razorpay.clear();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    _onSuccess?.call(response);
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    _onFailure?.call(response);
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    _onExternalWallet?.call(response);
  }

  Future<void> openCheckout({
    required String amountInPaise,
    required String name,
    required String description,
    required String email,
    required String contact,
  }) async {
    // razorpay_flutter only supports Android and iOS.
    // For Windows/Desktop/Web during development, we simulate success.
    if (kIsWeb || (!Platform.isAndroid && !Platform.isIOS)) {
      debugPrint('Payment simulation on non-mobile platform');
      await Future.delayed(const Duration(seconds: 2));
      _handlePaymentSuccess(PaymentSuccessResponse(
        'pay_simulated_${DateTime.now().millisecondsSinceEpoch}',
        'order_simulated',
        'sig_simulated',
        null,
      ));
      return;
    }

    var options = {
      'key': 'rzp_live_SjIyrVPkKr3Ci5', // MATAM Live Key
      'amount': int.parse(amountInPaise), // Razorpay requires numeric type
      'name': name,
      'description': description,
      'prefill': {
        'contact': contact.isEmpty ? '9999999999' : contact, // Empty string fails validation
        'email': email.isEmpty ? 'test@example.com' : email,
      },
      'external': {
        'wallets': ['paytm']
      }
    };

    try {
      _razorpay.open(options);
    } catch (e) {
      debugPrint('Error opening Razorpay: $e');
    }
  }

  /// Checks if the current user has an active, non-expired subscription.
  static Future<bool> isUserSubscribed() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return false;

    try {
      final doc = await FirebaseFirestore.instance
          .collection('profiles')
          .doc(user.uid)
          .get();

      if (!doc.exists) return false;

      final data = doc.data();
      final sub = data?['subscription'] as Map<String, dynamic>?;

      if (sub == null || sub['status'] != 'active') return false;

      final expiry = sub['expiry_date'] as Timestamp?;
      if (expiry == null) return false;

      // Check if current time is before expiry
      return DateTime.now().isBefore(expiry.toDate());
    } catch (e) {
      debugPrint('Error checking subscription: $e');
      return false;
    }
  }

  static Future<void> updateUserSubscription(
      String planName, int durationDays) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final expiryDate = DateTime.now().add(Duration(days: durationDays));

    await FirebaseFirestore.instance.collection('profiles').doc(user.uid).set({
      'subscription': {
        'plan': planName,
        'status': 'active',
        'expiry_date': Timestamp.fromDate(expiryDate),
        'updated_at': FieldValue.serverTimestamp(),
      }
    }, SetOptions(merge: true));
  }
}
