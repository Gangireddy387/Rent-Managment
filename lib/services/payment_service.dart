import 'package:razorpay_flutter/razorpay_flutter.dart';
import '../core/constants/app_constants.dart';
import '../services/auth_service.dart';

class PaymentService {
  late Razorpay _razorpay;
  final AuthService _authService = AuthService();

  // Payment callback
  Function(String plan, DateTime expiryDate)? onPaymentSuccess;

  // Initialize Razorpay
  void initialize() {
    _razorpay = Razorpay();
    _razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
    _razorpay.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
    _razorpay.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
  }

  // Open payment gateway
  Future<void> initiatePayment(String plan) async {
    try {
      final amount = _getPlanAmount(plan);
      final options = {
        'key': AppConstants.razorpayKey,
        'amount': (amount * 100).toInt(), // Amount in paise
        'name': 'RentFlow',
        'description': 'Subscription: ${plan.toUpperCase()} Plan',
        'prefill': {
          'contact': '',
          'email': _authService.currentUser?.email ?? '',
        },
        'external': {
          'wallets': ['paytm']
        }
      };

      _razorpay.open(options);
    } catch (e) {
      throw Exception('Failed to initiate payment: $e');
    }
  }

  // Get plan amount
  double _getPlanAmount(String plan) {
    switch (plan) {
      case AppConstants.basicPlan:
        return AppConstants.basicPlanPrice;
      case AppConstants.proPlan:
        return AppConstants.proPlanPrice;
      case AppConstants.premiumPlan:
        return AppConstants.premiumPlanPrice;
      default:
        return 0.0;
    }
  }

  // Handle payment success
  void _handlePaymentSuccess(PaymentSuccessResponse response) {
    // Extract plan from payment description or use a callback
    // For now, we'll use a callback pattern
    // In production, verify payment signature on backend
    
    // Calculate expiry date (30 days from now)
    final expiryDate = DateTime.now().add(const Duration(days: 30));
    
    // Determine plan from amount
    final amount = response.amount! / 100;
    String plan = AppConstants.basicPlan;
    
    if (amount == AppConstants.premiumPlanPrice) {
      plan = AppConstants.premiumPlan;
    } else if (amount == AppConstants.proPlanPrice) {
      plan = AppConstants.proPlan;
    }

    if (onPaymentSuccess != null) {
      onPaymentSuccess!(plan, expiryDate);
    }
  }

  // Handle payment error
  void _handlePaymentError(PaymentFailureResponse response) {
    throw Exception('Payment failed: ${response.message}');
  }

  // Handle external wallet
  void _handleExternalWallet(ExternalWalletResponse response) {
    // Handle external wallet selection
  }

  // Dispose
  void dispose() {
    _razorpay.clear();
  }
}
