import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/chat_provider.dart';
import 'chat_screen.dart';

class NewChatScreen extends StatefulWidget {
  const NewChatScreen({super.key});

  @override
  State<NewChatScreen> createState() => _NewChatScreenState();
}

class _NewChatScreenState extends State<NewChatScreen> {
  final _formKey = GlobalKey<FormState>();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  String _selectedBusinessUnit = 'general';
  bool _isCreating = false;

  final List<Map<String, dynamic>> _businessUnits = [
    {'value': 'gym', 'label': 'Gym', 'icon': Icons.fitness_center, 'color': AppColors.gym},
    {'value': 'spa', 'label': 'Spa', 'icon': Icons.spa, 'color': AppColors.spa},
    {'value': 'childcare', 'label': 'Childcare', 'icon': Icons.child_care, 'color': AppColors.childcare},
    {'value': 'manufacturing', 'label': 'Shop & Retail', 'icon': Icons.storefront, 'color': AppColors.shop},
    {'value': 'marketing', 'label': 'Marketing', 'icon': Icons.campaign, 'color': AppColors.primaryLight},
    {'value': 'general', 'label': 'General Support', 'icon': Icons.support_agent, 'color': AppColors.primary},
  ];

  @override
  void dispose() {
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _createChat() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isCreating = true;
    });

    final chatProvider = Provider.of<ChatProvider>(context, listen: false);

    final conversation = await chatProvider.createSupportConversation(
      businessUnit: _selectedBusinessUnit,
      subject: _subjectController.text.trim(),
      initialMessage: _messageController.text.trim().isNotEmpty
          ? _messageController.text.trim()
          : null,
    );

    setState(() {
      _isCreating = false;
    });

    if (conversation != null && mounted) {
      // Navigate to the chat screen
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ChatScreen(conversation: conversation),
        ),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Failed to create conversation'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('New Conversation'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            // Header
            const Text(
              'Start a Conversation',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Our support team will respond as soon as possible',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey600,
                  ),
            ),
            const SizedBox(height: 32),

            // Business Unit Selector
            const Text(
              'Select Department',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: _businessUnits.map((unit) {
                final isSelected = _selectedBusinessUnit == unit['value'];
                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedBusinessUnit = unit['value'];
                    });
                  },
                  child: Container(
                    width: (MediaQuery.of(context).size.width - 64) / 2,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isSelected ? unit['color'].withOpacity(0.1) : AppColors.grey100,
                      border: Border.all(
                        color: isSelected ? unit['color'] : AppColors.grey300,
                        width: isSelected ? 2 : 1,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          unit['icon'],
                          color: isSelected ? unit['color'] : AppColors.grey600,
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          unit['label'],
                          style: TextStyle(
                            color: isSelected ? unit['color'] : AppColors.grey700,
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // Subject Field
            const Text(
              'Subject',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _subjectController,
              decoration: InputDecoration(
                hintText: 'What do you need help with?',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: AppColors.grey100,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a subject';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Initial Message Field
            const Text(
              'Message (Optional)',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _messageController,
              decoration: InputDecoration(
                hintText: 'Describe your issue or question...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: AppColors.grey100,
              ),
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 32),

            // Create Button
            SizedBox(
              height: 56,
              child: ElevatedButton(
                onPressed: _isCreating ? null : _createChat,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: _isCreating
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                        ),
                      )
                    : const Text(
                        'Start Conversation',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
