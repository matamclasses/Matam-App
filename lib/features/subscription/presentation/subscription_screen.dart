import 'package:flutter/material.dart';
import 'package:matam/core/services/payment_service.dart';
import 'package:razorpay_flutter/razorpay_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:matam/core/providers/theme_provider.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  _SubscriptionScreenState createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final PaymentService _paymentService = PaymentService();
  bool _isLoading = false;

  String _selectedPlanName = 'Monthly Pro';
  int _selectedPlanDuration = 30;

  @override
  void initState() {
    super.initState();
    _paymentService.init(
      onSuccess: _handlePaymentSuccess,
      onFailure: _handlePaymentError,
      onExternalWallet: _handleExternalWallet,
    );
  }

  @override
  void dispose() {
    _paymentService.dispose();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    setState(() => _isLoading = true);
    // Update Firestore
    await PaymentService.updateUserSubscription(
        _selectedPlanName, _selectedPlanDuration);

    if (mounted) {
      setState(() => _isLoading = false);
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (dialogCtx) {
          final isDark = Theme.of(context).brightness == Brightness.dark;
          final cardBg = isDark ? const Color(0xFF161B22) : Colors.white;
          final textColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
          
          return AlertDialog(
            backgroundColor: cardBg,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(32)),
            title: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.green.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check_circle_outline_rounded, color: Colors.green, size: 50),
                ),
                const SizedBox(height: 20),
                Text(
                  'Payment Successful!', 
                  textAlign: TextAlign.center,
                  style: GoogleFonts.sourceSerif4(
                    fontWeight: FontWeight.w800,
                    color: textColor,
                  ),
                ),
              ],
            ),
            content: Text(
              'Welcome to $_selectedPlanName. Your subscription is now active.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: textColor.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Center(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(dialogCtx); // Close dialog
                      Navigator.pop(context);   // Go back from SubscriptionScreen
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF964408),
                      foregroundColor: Colors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      'Great! Let\'s Start',
                      style: GoogleFonts.manrope(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Payment Failed: ${response.message}', style: GoogleFonts.manrope()),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('External Wallet: ${response.walletName}', style: GoogleFonts.manrope()),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Future<void> _startPayment(
      int amountInPaise, String planName, int duration) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    _selectedPlanName = planName;
    _selectedPlanDuration = duration;

    await _paymentService.openCheckout(
      amountInPaise: amountInPaise.toString(),
      name: 'MATAM',
      description: planName,
      email: user.email ?? '',
      contact: '', // Optional: collect from user profile
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        final isDark = themeProvider.themeMode == ThemeMode.dark;
        final bg = isDark ? const Color(0xFF0D1117) : const Color(0xFFFAF8F5);
        final textColor = isDark ? Colors.white : const Color(0xFF1C1C2E);
        final accent = const Color(0xFF964408);
        final cardBg = isDark ? const Color(0xFF161B22) : Colors.white;
        final borderColor = isDark ? const Color(0xFF1C2333) : const Color(0xFFE9DFD5);

        return Scaffold(
          backgroundColor: bg,
          appBar: AppBar(
            backgroundColor: bg,
            elevation: 0,
            surfaceTintColor: Colors.transparent,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: cardBg,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: textColor),
              ),
            ),
            title: Text(
              'Pricing Plans',
              style: GoogleFonts.sourceSerif4(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textColor,
              ),
            ),
            centerTitle: true,
          ),
          body: _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF964408)))
              : ListView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                  children: [
                    Text(
                      'Choose your learning path',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: textColor.withOpacity(0.6),
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildPlanCard(
                      title: 'Dummy Trial',
                      price: 'Rs. 10',
                      features: [
                        'Test payment gateway for development',
                        'Valid for 1 day access'
                      ],
                      color: const Color(0xFFFBBF24),
                      onTap: () => _startPayment(1000, 'Dummy Trial', 1),
                      isDark: isDark,
                      cardBg: cardBg,
                      textColor: textColor,
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 24),
                    _buildPlanCard(
                      title: 'Monthly Pro',
                      price: 'Rs. 499',
                      originalPrice: 'Rs. 999',
                      priceDetail: 'Save 50% for 1 month',
                      features: [
                        'All feature access',
                        'All test unlock',
                        'Question banks and Notes',
                        'Doubt support',
                      ],
                      color: accent,
                      onTap: () => _startPayment(49900, 'Monthly Pro', 30),
                      isDark: isDark,
                      cardBg: cardBg,
                      textColor: textColor,
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 24),
                    _buildPlanCard(
                      title: '6 Months Pro',
                      price: 'Rs. 4,795',
                      originalPrice: 'Rs. 5,994',
                      priceDetail: 'Save 20%',
                      features: [
                        'All feature access',
                        'All test unlock',
                        'Question banks and Notes',
                        'Doubt support',
                      ],
                      color: const Color(0xFF201A18),
                      isBestseller: true,
                      onTap: () => _startPayment(479500, '6 Months Pro', 180),
                      isDark: isDark,
                      cardBg: cardBg,
                      textColor: textColor,
                      borderColor: borderColor,
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
        );
      },
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String price,
    String? originalPrice,
    String? priceDetail,
    required List<String> features,
    required Color color,
    required VoidCallback onTap,
    required bool isDark,
    required Color cardBg,
    required Color textColor,
    required Color borderColor,
    bool isBestseller = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(
            color: isBestseller ? color : borderColor,
            width: isBestseller ? 2.5 : 1.5),
        boxShadow: [
          if (isBestseller)
            BoxShadow(
              color: color.withOpacity(0.15),
              blurRadius: 20,
              offset: const Offset(0, 10),
            )
          else
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
        ],
      ),
      child: Stack(
        children: [
          if (isBestseller)
            Positioned(
              right: 28,
              top: 0,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius:
                      const BorderRadius.vertical(bottom: Radius.circular(14)),
                ),
                child: Text(
                  'BEST VALUE',
                  style: GoogleFonts.manrope(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.5),
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.sourceSerif4(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: color,
                  ),
                ),
                const SizedBox(height: 16),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (originalPrice != null) ...[
                        Text(
                          originalPrice,
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: textColor.withOpacity(0.4),
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        price,
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 36,
                          fontWeight: FontWeight.w900,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(width: 6),
                      if (title != 'Dummy Trial')
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            title.contains('Yearly')
                                ? '/ year'
                                : title.contains('6 Months')
                                    ? '/ 6 months'
                                    : '/ month',
                            style: GoogleFonts.manrope(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: textColor.withOpacity(0.4),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                if (priceDetail != null) ...[
                  const SizedBox(height: 6),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF964408).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      priceDetail,
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: const Color(0xFF964408),
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                Divider(color: borderColor, thickness: 1),
                const SizedBox(height: 24),
                ...features.map((f) => Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: color.withOpacity(0.1),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.check_rounded,
                                color: color, size: 14),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              f,
                              style: GoogleFonts.manrope(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: textColor.withOpacity(0.8),
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: onTap,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18)),
                    ),
                    child: Text(
                      'Choose Plan',
                      style: GoogleFonts.manrope(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
