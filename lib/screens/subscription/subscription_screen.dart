import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/payment_service.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/custom_button.dart';

class SubscriptionScreen extends StatefulWidget {
  const SubscriptionScreen({super.key});

  @override
  State<SubscriptionScreen> createState() => _SubscriptionScreenState();
}

class _SubscriptionScreenState extends State<SubscriptionScreen> {
  final PaymentService _paymentService = PaymentService();
  final AuthService _authService = AuthService();
  
  String? _currentPlan;
  DateTime? _expiryDate;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _paymentService.initialize();
    _paymentService.onPaymentSuccess = _handlePaymentSuccess;
    _loadSubscriptionData();
  }

  @override
  void dispose() {
    _paymentService.dispose();
    super.dispose();
  }

  Future<void> _loadSubscriptionData() async {
    setState(() => _isLoading = true);
    
    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) return;

      final user = await _authService.getUserData(userId);
      if (user != null) {
        setState(() {
          _currentPlan = user.subscriptionPlan;
          _expiryDate = user.subscriptionExpiry;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading subscription: $e')),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _handlePaymentSuccess(String plan, DateTime expiryDate) async {
    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) return;

      await _authService.updateSubscription(userId, plan, expiryDate);
      await _loadSubscriptionData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Subscription activated successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error updating subscription: $e')),
        );
      }
    }
  }

  Future<void> _subscribeToPlan(String plan) async {
    try {
      await _paymentService.initiatePayment(plan);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Payment error: $e')),
        );
      }
    }
  }

  bool get _hasActiveSubscription {
    if (_expiryDate == null) return false;
    return _expiryDate!.isAfter(DateTime.now());
  }

  String _getPlanName(String? plan) {
    switch (plan) {
      case AppConstants.basicPlan:
        return 'Basic';
      case AppConstants.proPlan:
        return 'Pro';
      case AppConstants.premiumPlan:
        return 'Premium';
      default:
        return 'None';
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        appBar: AppBar(title: Text('Subscription')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Subscription Plans'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Current Subscription Card
            Card(
              color: _hasActiveSubscription ? Colors.green[50] : Colors.orange[50],
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Current Plan',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Plan: ${_getPlanName(_currentPlan)}',
                      style: const TextStyle(fontSize: 16),
                    ),
                    if (_expiryDate != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        _hasActiveSubscription
                            ? 'Expires: ${_expiryDate!.toString().split(' ')[0]}'
                            : 'Expired: ${_expiryDate!.toString().split(' ')[0]}',
                        style: TextStyle(
                          fontSize: 14,
                          color: _hasActiveSubscription ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ] else
                      const Text(
                        'No active subscription',
                        style: TextStyle(color: Colors.red),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 32),
            // Subscription Plans
            Text(
              'Choose a Plan',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            // Basic Plan
            _PlanCard(
              planName: 'Basic',
              price: AppConstants.basicPlanPrice,
              features: const [
                'Up to 5 properties',
                'Up to 10 tenants',
                'Rent tracking',
                'Basic notifications',
              ],
              onSubscribe: () => _subscribeToPlan(AppConstants.basicPlan),
              isCurrentPlan: _currentPlan == AppConstants.basicPlan && _hasActiveSubscription,
            ),
            const SizedBox(height: 16),
            // Pro Plan
            _PlanCard(
              planName: 'Pro',
              price: AppConstants.proPlanPrice,
              features: const [
                'Up to 20 properties',
                'Up to 50 tenants',
                'Advanced rent tracking',
                'Push notifications',
                'Maintenance management',
              ],
              onSubscribe: () => _subscribeToPlan(AppConstants.proPlan),
              isCurrentPlan: _currentPlan == AppConstants.proPlan && _hasActiveSubscription,
              isPopular: true,
            ),
            const SizedBox(height: 16),
            // Premium Plan
            _PlanCard(
              planName: 'Premium',
              price: AppConstants.premiumPlanPrice,
              features: const [
                'Unlimited properties',
                'Unlimited tenants',
                'Advanced analytics',
                'Priority support',
                'All features included',
              ],
              onSubscribe: () => _subscribeToPlan(AppConstants.premiumPlan),
              isCurrentPlan: _currentPlan == AppConstants.premiumPlan && _hasActiveSubscription,
            ),
            const SizedBox(height: 32),
            // Note
            Card(
              color: Colors.blue[50],
              child: const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Note: All plans are billed monthly. Payment is processed securely through Razorpay.',
                  style: TextStyle(fontSize: 12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  final String planName;
  final double price;
  final List<String> features;
  final VoidCallback onSubscribe;
  final bool isCurrentPlan;
  final bool isPopular;

  const _PlanCard({
    required this.planName,
    required this.price,
    required this.features,
    required this.onSubscribe,
    this.isCurrentPlan = false,
    this.isPopular = false,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: isPopular ? 4 : 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: isPopular
            ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
            : BorderSide.none,
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isPopular)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  'POPULAR',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            if (isPopular) const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  planName,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '₹${price.toStringAsFixed(0)}/mo',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            ...features.map((feature) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    children: [
                      Icon(
                        Icons.check_circle,
                        color: Colors.green,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(feature)),
                    ],
                  ),
                )),
            const SizedBox(height: 24),
            CustomButton(
              text: isCurrentPlan ? 'Current Plan' : 'Subscribe',
              onPressed: isCurrentPlan ? () {} : onSubscribe,
              backgroundColor: isCurrentPlan
                  ? Colors.grey
                  : isPopular
                      ? Theme.of(context).colorScheme.primary
                      : null,
            ),
          ],
        ),
      ),
    );
  }
}
