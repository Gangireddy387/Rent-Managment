import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/property_service.dart';
import '../../services/tenant_service.dart';
import '../../models/tenant_model.dart';
import '../../models/property_model.dart';
import '../../widgets/custom_button.dart';
import '../../widgets/custom_textfield.dart';

class AddTenantScreen extends StatefulWidget {
  final TenantModel? tenant;

  const AddTenantScreen({super.key, this.tenant});

  @override
  State<AddTenantScreen> createState() => _AddTenantScreenState();
}

class _AddTenantScreenState extends State<AddTenantScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _rentDueDateController = TextEditingController();
  
  String? _selectedPropertyId;
  List<PropertyModel> _properties = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadProperties();
    if (widget.tenant != null) {
      _nameController.text = widget.tenant!.name;
      _phoneController.text = widget.tenant!.phone;
      _rentDueDateController.text = widget.tenant!.rentDueDate.toString();
      _selectedPropertyId = widget.tenant!.propertyId;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _rentDueDateController.dispose();
    super.dispose();
  }

  Future<void> _loadProperties() async {
    final authService = Provider.of<AuthService>(context, listen: false);
    final userId = authService.currentUser?.uid;
    if (userId == null) return;

    final propertyService = PropertyService();
    propertyService.getProperties(userId).listen((properties) {
      if (mounted) {
        setState(() {
          _properties = properties;
          if (_selectedPropertyId == null && properties.isNotEmpty) {
            _selectedPropertyId = properties.first.id;
          }
        });
      }
    });
  }

  Future<void> _saveTenant() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedPropertyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a property')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = Provider.of<AuthService>(context, listen: false);
      final userId = authService.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      final rentDueDate = int.tryParse(_rentDueDateController.text.trim());
      if (rentDueDate == null || rentDueDate < 1 || rentDueDate > 31) {
        throw Exception('Rent due date must be between 1 and 31');
      }

      final tenant = TenantModel(
        id: widget.tenant?.id ?? '',
        ownerId: userId,
        propertyId: _selectedPropertyId!,
        name: _nameController.text.trim(),
        phone: _phoneController.text.trim(),
        rentDueDate: rentDueDate,
      );

      final tenantService = TenantService();
      if (widget.tenant != null) {
        await tenantService.updateTenant(tenant);
      } else {
        await tenantService.addTenant(tenant);
      }

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.tenant != null
                  ? 'Tenant updated successfully'
                  : 'Tenant added successfully',
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tenant != null ? 'Edit Tenant' : 'Add Tenant'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_properties.isEmpty)
                  const Card(
                    color: Colors.orange,
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'Please add a property first before adding tenants.',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                else
                  DropdownButtonFormField<String>(
                    value: _selectedPropertyId,
                    decoration: const InputDecoration(
                      labelText: 'Property',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    items: _properties.map((property) {
                      return DropdownMenuItem(
                        value: property.id,
                        child: Text(property.name),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() => _selectedPropertyId = value);
                    },
                  ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Tenant Name',
                  controller: _nameController,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter tenant name';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Phone Number',
                  controller: _phoneController,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter phone number';
                    }
                    if (value.length < 10) {
                      return 'Please enter a valid phone number';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),
                CustomTextField(
                  label: 'Rent Due Date (Day of Month)',
                  controller: _rentDueDateController,
                  keyboardType: TextInputType.number,
                  hint: '1-31',
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Please enter rent due date';
                    }
                    final day = int.tryParse(value);
                    if (day == null || day < 1 || day > 31) {
                      return 'Please enter a day between 1 and 31';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 32),
                CustomButton(
                  text: widget.tenant != null ? 'Update Tenant' : 'Add Tenant',
                  onPressed: _saveTenant,
                  isLoading: _isLoading,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
