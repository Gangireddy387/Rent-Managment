import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/property_service.dart';
import '../../services/maintenance_service.dart';
import '../../models/maintenance_model.dart';
import '../../models/property_model.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class MaintenanceScreen extends StatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  State<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends State<MaintenanceScreen> {
  final MaintenanceService _maintenanceService = MaintenanceService();
  final PropertyService _propertyService = PropertyService();
  final AuthService _authService = AuthService();

  List<MaintenanceModel> _maintenanceRequests = [];
  List<PropertyModel> _properties = [];
  Map<String, PropertyModel> _propertyMap = {};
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

      // Load properties
      _properties = await _propertyService.getProperties(userId).first;
      _propertyMap = {
        for (var p in _properties) p.id: p,
      };

      // Load maintenance requests
      final propertyIds = _properties.map((p) => p.id).toList();
      _maintenanceRequests = await _maintenanceService
          .getMaintenanceForProperties(propertyIds);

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

  Future<void> _showAddDialog() async {
    if (_properties.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please add a property first'),
        ),
      );
      return;
    }

    final titleController = TextEditingController();
    final descriptionController = TextEditingController();
    String? selectedPropertyId = _properties.first.id;

    await showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Add Maintenance Request'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<String>(
                  value: selectedPropertyId,
                  decoration: const InputDecoration(
                    labelText: 'Property',
                    border: OutlineInputBorder(),
                  ),
                  items: _properties.map((property) {
                    return DropdownMenuItem(
                      value: property.id,
                      child: Text(property.name),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() => selectedPropertyId = value);
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(
                    labelText: 'Title',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 3,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (titleController.text.isEmpty ||
                    descriptionController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please fill all fields')),
                  );
                  return;
                }

                try {
                  final maintenance = MaintenanceModel(
                    id: '',
                    propertyId: selectedPropertyId!,
                    title: titleController.text,
                    description: descriptionController.text,
                    status: AppConstants.statusPending,
                    createdAt: DateTime.now(),
                  );

                  await _maintenanceService.addMaintenanceRequest(maintenance);
                  Navigator.pop(context);
                  await _loadData();
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error: $e')),
                    );
                  }
                }
              },
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _updateStatus(
    MaintenanceModel maintenance,
    String newStatus,
  ) async {
    try {
      await _maintenanceService.updateMaintenanceStatus(
        maintenance.id,
        newStatus,
      );
      await _loadData();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case AppConstants.statusPending:
        return Colors.orange;
      case AppConstants.statusInProgress:
        return Colors.blue;
      case AppConstants.statusCompleted:
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        appBar: AppBar(title: Text('Maintenance')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maintenance Requests'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
      ),
      body: _maintenanceRequests.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.build_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No maintenance requests',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              itemCount: _maintenanceRequests.length,
              itemBuilder: (context, index) {
                final maintenance = _maintenanceRequests[index];
                final property = _propertyMap[maintenance.propertyId];

                return Card(
                  margin: const EdgeInsets.all(16),
                  child: ListTile(
                    title: Text(
                      maintenance.title,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text('Property: ${property?.name ?? "Unknown"}'),
                        const SizedBox(height: 4),
                        Text(maintenance.description),
                        const SizedBox(height: 4),
                        Text(
                          'Created: ${DateUtils.formatDate(maintenance.createdAt)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (status) => _updateStatus(maintenance, status),
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: AppConstants.statusPending,
                          child: Text('Pending'),
                        ),
                        const PopupMenuItem(
                          value: AppConstants.statusInProgress,
                          child: Text('In Progress'),
                        ),
                        const PopupMenuItem(
                          value: AppConstants.statusCompleted,
                          child: Text('Completed'),
                        ),
                      ],
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _getStatusColor(maintenance.status),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          maintenance.status,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Request'),
      ),
    );
  }
}
