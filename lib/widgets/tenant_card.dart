import 'package:flutter/material.dart';
import '../models/tenant_model.dart';
import '../core/utils/date_utils.dart';

class TenantCard extends StatelessWidget {
  final TenantModel tenant;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  const TenantCard({
    super.key,
    required this.tenant,
    this.onTap,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final nextDueDate = tenant.getNextDueDate();
    final isOverdue = nextDueDate.isBefore(DateTime.now());

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ListTile(
        title: Text(
          tenant.name,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text('Phone: ${tenant.phone}'),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'Next Due: ${DateUtils.formatDate(nextDueDate)}',
                  style: TextStyle(
                    color: isOverdue ? Colors.red : Colors.green,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isOverdue) ...[
                  const SizedBox(width: 8),
                  const Icon(Icons.warning, color: Colors.red, size: 16),
                ],
              ],
            ),
          ],
        ),
        trailing: onDelete != null
            ? IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: onDelete,
              )
            : null,
        onTap: onTap,
      ),
    );
  }
}
