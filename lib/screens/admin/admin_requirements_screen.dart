import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/admin_provider.dart';
import '../../config/theme.dart';
import '../../services/admin_service.dart';

class AdminRequirementsScreen extends StatefulWidget {
  const AdminRequirementsScreen({super.key});

  @override
  State<AdminRequirementsScreen> createState() =>
      _AdminRequirementsScreenState();
}

class _AdminRequirementsScreenState extends State<AdminRequirementsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = Provider.of<AdminProvider>(context, listen: false);
      provider.fetchRequirements();
      provider.fetchSemesters();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<AdminProvider>(context);

    return RefreshIndicator(
      onRefresh: provider.fetchRequirements,
      child: provider.isLoading && provider.requirements.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Document Requirements',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Define the documents faculty need to submit.',
                          style: TextStyle(
                            color: AppTheme.textMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    FloatingActionButton.small(
                      heroTag: 'addReq',
                      onPressed: () => _showModal(context),
                      backgroundColor: AppTheme.primary,
                      child: const Icon(Icons.add, color: Colors.white),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (provider.requirements.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No requirements found.\nCreate one to get started.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppTheme.textMuted),
                      ),
                    ),
                  )
                else
                  ...provider.requirements.map(
                    (req) => Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.assignment,
                                  color: AppTheme.primary,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    req['name'] ?? '',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 6,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color:
                                        (req['is_required'] == true ||
                                            req['is_required'] == 1)
                                        ? AppTheme.primary.withOpacity(0.1)
                                        : AppTheme.textMuted.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Text(
                                    (req['is_required'] == true ||
                                            req['is_required'] == 1)
                                        ? 'REQUIRED'
                                        : 'OPTIONAL',
                                    style: TextStyle(
                                      fontSize: 9,
                                      fontWeight: FontWeight.bold,
                                      color:
                                          (req['is_required'] == true ||
                                              req['is_required'] == 1)
                                          ? AppTheme.primary
                                          : AppTheme.textMuted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (req['description'] != null &&
                                req['description'].toString().isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 6,
                                  left: 28,
                                ),
                                child: Text(
                                  req['description'],
                                  style: const TextStyle(
                                    color: AppTheme.textMuted,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_month,
                                  size: 14,
                                  color: AppTheme.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  req['semester']?['name'] ?? 'N/A',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Icon(
                                  Icons.file_copy,
                                  size: 14,
                                  color: AppTheme.textMuted,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${req['submissions_count'] ?? 0} submissions',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textMuted,
                                  ),
                                ),
                                const Spacer(),
                                IconButton(
                                  icon: const Icon(Icons.edit, size: 18),
                                  color: AppTheme.textMuted,
                                  onPressed: () =>
                                      _showModal(context, requirement: req),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, size: 18),
                                  color: AppTheme.error,
                                  onPressed: () => _confirmDelete(context, req),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
    );
  }

  void _showModal(BuildContext context, {Map<String, dynamic>? requirement}) {
    final provider = Provider.of<AdminProvider>(context, listen: false);
    final isEditing = requirement != null;

    String name = isEditing ? (requirement['name'] ?? '') : '';
    String description = isEditing ? (requirement['description'] ?? '') : '';
    String semesterId = '';
    bool isRequired = isEditing
        ? (requirement['is_required'] == true ||
              requirement['is_required'] == 1)
        : true;

    if (isEditing) {
      semesterId =
          (requirement['semester_id'] ?? requirement['semester']?['id'] ?? '')
              .toString();
    } else {
      // Default to active semester
      final active = provider.semesters.firstWhere(
        (s) => s['is_active'] == true || s['is_active'] == 1,
        orElse: () =>
            provider.semesters.isNotEmpty ? provider.semesters.first : {},
      );
      if (active.isNotEmpty) semesterId = active['id'].toString();
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
              left: 20,
              right: 20,
              top: 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        isEditing ? 'Edit Requirement' : 'New Requirement',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Requirement Name *',
                      hintText: 'e.g., Course Syllabus',
                    ),
                    controller: TextEditingController(text: name),
                    onChanged: (v) => name = v,
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    decoration: const InputDecoration(
                      labelText: 'Description',
                      hintText: 'Brief description...',
                    ),
                    maxLines: 3,
                    controller: TextEditingController(text: description),
                    onChanged: (v) => description = v,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    value: semesterId.isNotEmpty ? semesterId : null,
                    decoration: const InputDecoration(labelText: 'Semester *'),
                    items: provider.semesters.map((s) {
                      final isActive =
                          s['is_active'] == true || s['is_active'] == 1;
                      return DropdownMenuItem(
                        value: s['id'].toString(),
                        child: Text(
                          '${s['name']}${isActive ? ' (Active)' : ''}',
                        ),
                      );
                    }).toList(),
                    onChanged: (v) => semesterId = v ?? '',
                  ),
                  const SizedBox(height: 12),
                  CheckboxListTile(
                    title: const Text('This is a compulsory requirement'),
                    value: isRequired,
                    onChanged: (v) =>
                        setModalState(() => isRequired = v ?? true),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () async {
                        final payload = {
                          'name': name,
                          'description': description,
                          'semester_id': semesterId,
                          'is_required': isRequired,
                        };

                        bool success;
                        if (isEditing) {
                          success = await provider.updateRequirement(
                            requirement['id'],
                            payload,
                          );
                        } else {
                          success = await provider.createRequirement(payload);
                        }

                        if (success && ctx.mounted) {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                isEditing
                                    ? 'Requirement updated!'
                                    : 'Requirement created!',
                              ),
                            ),
                          );
                        } else if (ctx.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                provider.errorMessage ?? 'Operation failed',
                              ),
                              backgroundColor: AppTheme.error,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      child: Text(
                        isEditing ? 'Update Requirement' : 'Save Requirement',
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _confirmDelete(BuildContext context, Map<String, dynamic> req) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Requirement?'),
        content: const Text("You won't be able to revert this!"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final success = await Provider.of<AdminProvider>(
                  context,
                  listen: false,
                ).deleteRequirement(req['id']);
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Requirement deleted!')),
                  );
                }
              } on RequiresConfirmationException catch (e) {
                if (context.mounted) {
                  _confirmForceDelete(context, req['id'], e.submissionCount);
                }
              }
            },
            child: const Text(
              'Delete',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmForceDelete(BuildContext context, int id, int count) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Force Delete?'),
        content: Text(
          'This requirement has $count submissions. Deleting it will remove ALL associated submissions. Are you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final success = await Provider.of<AdminProvider>(
                context,
                listen: false,
              ).deleteRequirement(id, force: true);
              if (success && context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Requirement and submissions deleted!'),
                  ),
                );
              }
            },
            child: const Text(
              'FORCE DELETE',
              style: TextStyle(color: AppTheme.error),
            ),
          ),
        ],
      ),
    );
  }
}
