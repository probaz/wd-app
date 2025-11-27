import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../config/app_theme.dart';
import '../../models/child_profile_model.dart';

class ChildDetailScreen extends StatelessWidget {
  final ChildProfile child;

  const ChildDetailScreen({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(child.fullName),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () {
              // TODO: Navigate to edit screen
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header with photo
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.childcare, AppColors.childcare.withOpacity(0.7)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 50,
                    backgroundColor: AppColors.white,
                    backgroundImage: child.photoUrl != null
                        ? NetworkImage(child.photoUrl!)
                        : null,
                    child: child.photoUrl == null
                        ? Text(
                            child.firstName[0].toUpperCase(),
                            style: const TextStyle(
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                              color: AppColors.childcare,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    child.fullName,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${child.age} years old • ${child.gender ?? "Not specified"}',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.white.withOpacity(0.9),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Born: ${DateFormat.yMMMd().format(child.dateOfBirth)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.white.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),

            // Medical Information
            if (child.hasAllergies || child.hasMedications || child.medicalConditions != null)
              _buildSection(
                context,
                'Medical Information',
                Icons.medical_services,
                AppColors.error,
                [
                  if (child.hasAllergies) ...[
                    _buildInfoItem('Allergies', child.allergies.join(', '), Icons.warning_amber),
                  ],
                  if (child.hasMedications) ...[
                    _buildInfoItem('Medications', child.medications.join(', '), Icons.medication),
                  ],
                  if (child.medicalConditions != null) ...[
                    _buildInfoItem('Medical Conditions', child.medicalConditions!, Icons.health_and_safety),
                  ],
                  if (child.bloodType != null) ...[
                    _buildInfoItem('Blood Type', child.bloodType!, Icons.bloodtype),
                  ],
                ],
              ),

            // Emergency Contacts
            _buildSection(
              context,
              'Emergency Contacts',
              Icons.emergency,
              AppColors.error,
              child.emergencyContacts.map((contact) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: contact.isPrimary ? AppColors.error : AppColors.grey300,
                    child: Icon(
                      Icons.phone,
                      color: contact.isPrimary ? AppColors.white : AppColors.grey700,
                    ),
                  ),
                  title: Text(
                    contact.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${contact.relationship}\n${contact.phone}'),
                  isThreeLine: true,
                  trailing: contact.isPrimary
                      ? Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.error.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Text(
                            'PRIMARY',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: AppColors.error,
                            ),
                          ),
                        )
                      : null,
                );
              }).toList(),
              emptyMessage: 'No emergency contacts added',
            ),

            // Authorized Persons
            _buildSection(
              context,
              'Authorized for Pickup',
              Icons.people,
              AppColors.success,
              child.authorizedPersons.map((person) {
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: person.isVerified ? AppColors.success.withOpacity(0.2) : AppColors.grey300,
                    child: Icon(
                      person.isVerified ? Icons.verified_user : Icons.person,
                      color: person.isVerified ? AppColors.success : AppColors.grey700,
                    ),
                  ),
                  title: Text(
                    person.name,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: Text('${person.relationship}\n${person.phone}'),
                  isThreeLine: true,
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (person.canPickup)
                        const Icon(Icons.check_circle, size: 16, color: AppColors.success),
                      if (person.canAuthorizeEmergency)
                        const Icon(Icons.emergency, size: 16, color: AppColors.warning),
                    ],
                  ),
                );
              }).toList(),
              emptyMessage: 'No authorized persons added',
            ),

            // Dietary Information
            if (child.hasDietaryRestrictions || child.foodPreferences != null)
              _buildSection(
                context,
                'Dietary Information',
                Icons.restaurant,
                AppColors.shop,
                [
                  if (child.hasDietaryRestrictions) ...[
                    _buildInfoItem('Restrictions', child.dietaryRestrictions.join(', '), Icons.block),
                  ],
                  if (child.foodPreferences != null) ...[
                    _buildInfoItem('Preferences', child.foodPreferences!, Icons.thumb_up),
                  ],
                ],
              ),

            // Special Needs
            if (child.hasSpecialNeeds || child.behavioralNotes != null)
              _buildSection(
                context,
                'Special Needs & Notes',
                Icons.accessible,
                AppColors.primary,
                [
                  if (child.hasSpecialNeeds) ...[
                    _buildInfoItem('Special Needs', child.specialNeeds!, Icons.accessible),
                  ],
                  if (child.behavioralNotes != null) ...[
                    _buildInfoItem('Behavioral Notes', child.behavioralNotes!, Icons.notes),
                  ],
                  if (child.additionalInfo != null) ...[
                    _buildInfoItem('Additional Info', child.additionalInfo!, Icons.info),
                  ],
                ],
              ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
    List<Widget> children, {
    String? emptyMessage,
  }) {
    return Container(
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.grey200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: color),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
          if (children.isEmpty && emptyMessage != null)
            Padding(
              padding: const EdgeInsets.all(24),
              child: Center(
                child: Text(
                  emptyMessage,
                  style: const TextStyle(
                    color: AppColors.grey500,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
            )
          else
            ...children,
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 20, color: AppColors.grey600),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.grey600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.grey900,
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
