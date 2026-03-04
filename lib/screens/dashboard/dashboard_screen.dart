import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/property_service.dart';
import '../../services/tenant_service.dart';
import '../../services/rent_service.dart';
import '../../widgets/custom_button.dart';
import '../properties/property_list_screen.dart';
import '../tenants/tenant_list_screen.dart';
import '../rent/rent_status_screen.dart';
import '../maintenance/maintenance_screen.dart';
import '../subscription/subscription_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final PropertyService _propertyService = PropertyService();
  final TenantService _tenantService = TenantService();
  final RentService _rentService = RentService();
  final AuthService _authService = AuthService();

  int _totalProperties = 0;
  int _totalTenants = 0;
  double _rentCollected = 0.0;
  double _pendingRent = 0.0;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return;

    // Get properties
    _propertyService.getProperties(userId).listen((properties) {
      setState(() => _totalProperties = properties.length);
      _loadRentData(properties.map((p) => p.id).toList());
    });

    // Get tenants
    _tenantService.getTenants(userId).listen((tenants) {
      setState(() => _totalTenants = tenants.length);
    });
  }

  Future<void> _loadRentData(List<String> propertyIds) async {
    final userId = _authService.currentUser?.uid;
    if (userId == null) return;

    final tenants = await _tenantService.getTenants(userId).first;
    final tenantIds = tenants.map((t) => t.id).toList();

    if (tenantIds.isEmpty) {
      setState(() {
        _rentCollected = 0.0;
        _pendingRent = 0.0;
      });
      return;
    }

    final rents = await _rentService.getRentsForTenants(tenantIds);
    final paidRents = rents.where((r) => r.paid).toList();
    final unpaidRents = rents.where((r) => !r.paid).toList();

    // Calculate rent amounts
    double collected = 0.0;
    double pending = 0.0;

    for (var rent in paidRents) {
      final tenant = tenants.firstWhere((t) => t.id == rent.tenantId);
      final property = await _propertyService.getPropertyById(tenant.propertyId);
      if (property != null) {
        collected += property.rentAmount;
      }
    }

    for (var rent in unpaidRents) {
      final tenant = tenants.firstWhere((t) => t.id == rent.tenantId);
      final property = await _propertyService.getPropertyById(tenant.propertyId);
      if (property != null) {
        pending += property.rentAmount;
      }
    }

    setState(() {
      _rentCollected = collected;
      _pendingRent = pending;
    });
  }

  Future<void> _signOut() async {
    await _authService.signOut();
    if (mounted) {
      Navigator.of(context).pushReplacementNamed('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: _signOut,
            tooltip: 'Sign Out',
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadDashboardData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Summary Cards
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Properties',
                      value: _totalProperties.toString(),
                      icon: Icons.home,
                      color: Colors.blue,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Tenants',
                      value: _totalTenants.toString(),
                      icon: Icons.people,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _SummaryCard(
                      title: 'Rent Collected',
                      value: '₹${_rentCollected.toStringAsFixed(0)}',
                      icon: Icons.account_balance_wallet,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _SummaryCard(
                      title: 'Pending Rent',
                      value: '₹${_pendingRent.toStringAsFixed(0)}',
                      icon: Icons.pending,
                      color: Colors.red,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),
              // Quick Actions
              Text(
                'Quick Actions',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 16),
              CustomButton(
                text: 'Manage Properties',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const PropertyListScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Manage Tenants',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const TenantListScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Rent Status',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const RentStatusScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Maintenance Requests',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const MaintenanceScreen(),
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              CustomButton(
                text: 'Subscription',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const SubscriptionScreen(),
                    ),
                  );
                },
                backgroundColor: Colors.purple,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Icon(icon, color: color, size: 32),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
