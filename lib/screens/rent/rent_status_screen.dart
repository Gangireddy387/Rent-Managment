import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/tenant_service.dart';
import '../../services/property_service.dart';
import '../../services/rent_service.dart';
import '../../models/rent_model.dart';
import '../../models/tenant_model.dart';
import '../../models/property_model.dart';
import '../../core/utils/date_utils.dart';

class RentStatusScreen extends StatefulWidget {
  const RentStatusScreen({super.key});

  @override
  State<RentStatusScreen> createState() => _RentStatusScreenState();
}

class _RentStatusScreenState extends State<RentStatusScreen> {
  final TenantService _tenantService = TenantService();
  final PropertyService _propertyService = PropertyService();
  final RentService _rentService = RentService();
  final AuthService _authService = AuthService();

  List<TenantModel> _tenants = [];
  Map<String, PropertyModel> _properties = {};
  Map<String, List<RentModel>> _rents = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final userId = _authService.currentUser?.uid;
      if (userId == null) return;

      // Load tenants
      _tenants = await _tenantService.getTenants(userId).first;

      // Load properties
      final properties = await _propertyService.getProperties(userId).first;
      _properties = {
        for (var p in properties) p.id: p,
      };

      // Load rents for each tenant
      final Map<String, List<RentModel>> rentsMap = {};
      for (var tenant in _tenants) {
        final rents = await _rentService.getRentsForTenant(tenant.id).first;
        rentsMap[tenant.id] = rents;
      }
      _rents = rentsMap;

      setState(() => _isLoading = false);
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading data: $e')),
        );
      }
    }
  }

  Future<void> _markAsPaid(RentModel rent) async {
    try {
      await _rentService.markRentAsPaid(rent.id);
      await _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Rent marked as paid')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        appBar: AppBar(title: Text('Rent Status')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Rent Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: _tenants.isEmpty
            ? const Center(
                child: Text('No tenants found. Add tenants to track rent.'),
              )
            : ListView.builder(
                itemCount: _tenants.length,
                itemBuilder: (context, index) {
                  final tenant = _tenants[index];
                  final property = _properties[tenant.propertyId];
                  final rents = _rents[tenant.id] ?? [];

                  return Card(
                    margin: const EdgeInsets.all(16),
                    child: ExpansionTile(
                      title: Text(
                        tenant.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        property?.name ?? 'Unknown Property',
                      ),
                      children: [
                        if (rents.isEmpty)
                          const Padding(
                            padding: EdgeInsets.all(16),
                            child: Text('No rent records yet'),
                          )
                        else
                          ...rents.map((rent) {
                            final isOverdue = rent.isOverdue;
                            return ListTile(
                              title: Text(DateUtils.formatMonth(rent.month)),
                              subtitle: Text(
                                rent.paid
                                    ? 'Paid on ${rent.paidDate != null ? DateUtils.formatDate(rent.paidDate!) : "N/A"}'
                                    : isOverdue
                                        ? 'Overdue'
                                        : 'Pending',
                              ),
                              trailing: rent.paid
                                  ? const Icon(Icons.check_circle, color: Colors.green)
                                  : ElevatedButton(
                                      onPressed: () => _markAsPaid(rent),
                                      child: const Text('Mark Paid'),
                                    ),
                              tileColor: isOverdue && !rent.paid
                                  ? Colors.red[50]
                                  : rent.paid
                                      ? Colors.green[50]
                                      : null,
                            );
                          }).toList(),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
