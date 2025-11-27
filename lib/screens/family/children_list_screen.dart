import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/child_profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/child_profile_model.dart';
import 'child_detail_screen.dart';
import 'add_child_screen.dart';

class ChildrenListScreen extends StatefulWidget {
  const ChildrenListScreen({super.key});

  @override
  State<ChildrenListScreen> createState() => _ChildrenListScreenState();
}

class _ChildrenListScreenState extends State<ChildrenListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadChildren();
    });
  }

  Future<void> _loadChildren() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final childProfileProvider = Provider.of<ChildProfileProvider>(context, listen: false);

    if (authProvider.user != null) {
      await childProfileProvider.loadChildren(authProvider.user!.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final childProfileProvider = Provider.of<ChildProfileProvider>(context);
    final children = childProfileProvider.children;

    return Scaffold(
      appBar: AppBar(
        title: const Text('My Children'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddChildScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: childProfileProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : children.isEmpty
              ? _buildEmptyState()
              : RefreshIndicator(
                  onRefresh: _loadChildren,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: children.length,
                    itemBuilder: (context, index) {
                      final child = children[index];
                      return _buildChildCard(child);
                    },
                  ),
                ),
      floatingActionButton: children.isNotEmpty
          ? FloatingActionButton.extended(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddChildScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add Child'),
            )
          : null,
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.child_care,
              size: 80,
              color: AppColors.grey400,
            ),
            const SizedBox(height: 16),
            const Text(
              'No Children Added',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add your children to manage their profiles and bookings',
              style: TextStyle(
                color: AppColors.grey600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddChildScreen(),
                  ),
                );
              },
              icon: const Icon(Icons.add),
              label: const Text('Add First Child'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChildCard(ChildProfile child) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => ChildDetailScreen(child: child),
            ),
          );
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Photo
              CircleAvatar(
                radius: 32,
                backgroundColor: AppColors.childcare.withOpacity(0.1),
                backgroundImage: child.photoUrl != null
                    ? NetworkImage(child.photoUrl!)
                    : null,
                child: child.photoUrl == null
                    ? Text(
                        child.firstName[0].toUpperCase(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppColors.childcare,
                        ),
                      )
                    : null,
              ),
              const SizedBox(width: 16),

              // Details
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      child.fullName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${child.age} years old',
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.grey600,
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Safety Indicators
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      children: [
                        if (child.hasAllergies)
                          _buildBadge(
                            Icons.warning_amber,
                            'Allergies',
                            AppColors.warning,
                          ),
                        if (child.hasMedications)
                          _buildBadge(
                            Icons.medication,
                            'Medications',
                            AppColors.info,
                          ),
                        if (child.hasDietaryRestrictions)
                          _buildBadge(
                            Icons.restaurant,
                            'Dietary',
                            AppColors.shop,
                          ),
                        if (child.hasSpecialNeeds)
                          _buildBadge(
                            Icons.accessible,
                            'Special Needs',
                            AppColors.primary,
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Quick Stats
                    Row(
                      children: [
                        const Icon(
                          Icons.people,
                          size: 16,
                          color: AppColors.grey500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${child.authorizedPersons.length} authorized',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Icon(
                          Icons.emergency,
                          size: 16,
                          color: AppColors.grey500,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${child.emergencyContacts.length} emergency',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.grey600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.chevron_right,
                color: AppColors.grey400,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
