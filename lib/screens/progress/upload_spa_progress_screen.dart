import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/progress_photo_provider.dart';

class UploadSpaProgressScreen extends StatefulWidget {
  const UploadSpaProgressScreen({super.key});

  @override
  State<UploadSpaProgressScreen> createState() => _UploadSpaProgressScreenState();
}

class _UploadSpaProgressScreenState extends State<UploadSpaProgressScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Form fields
  File? _imageFile;
  String _photoType = 'before';
  String _treatmentType = 'facial';
  final TextEditingController _targetAreaController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  int _satisfactionRating = 5;
  bool _consentGiven = false;
  bool _isUploading = false;

  final List<Map<String, String>> _treatmentTypes = [
    {'value': 'facial', 'label': 'Facial Treatment'},
    {'value': 'massage', 'label': 'Massage'},
    {'value': 'body_treatment', 'label': 'Body Treatment'},
    {'value': 'waxing', 'label': 'Waxing'},
    {'value': 'manicure', 'label': 'Manicure'},
    {'value': 'pedicure', 'label': 'Pedicure'},
    {'value': 'other', 'label': 'Other'},
  ];

  @override
  void dispose() {
    _targetAreaController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1920,
        maxHeight: 1920,
        imageQuality: 85,
      );

      if (pickedFile != null) {
        setState(() {
          _imageFile = File(pickedFile.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking image: $e')),
        );
      }
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Select Photo Source',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.camera_alt, color: AppColors.primary),
                title: const Text('Take Photo'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.camera);
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library, color: AppColors.primary),
                title: const Text('Choose from Gallery'),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage(ImageSource.gallery);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a photo')),
      );
      return;
    }

    if (!_consentGiven) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please give consent to store progress photos')),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final progressProvider = Provider.of<ProgressPhotoProvider>(context, listen: false);

      final result = await progressProvider.uploadSpaProgress(
        customerId: authProvider.user!.id,
        photoFile: _imageFile!,
        photoType: _photoType,
        treatmentType: _treatmentType,
        targetArea: _targetAreaController.text.isNotEmpty ? _targetAreaController.text : null,
        satisfactionRating: _satisfactionRating,
        notes: _notesController.text.isNotEmpty ? _notesController.text : null,
        consentGiven: _consentGiven,
      );

      setState(() => _isUploading = false);

      if (mounted) {
        if (result['success'] == true) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Progress photo uploaded successfully!'),
              backgroundColor: AppColors.success,
            ),
          );
          Navigator.pop(context, true); // Return true to indicate success
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(result['message'] ?? 'Failed to upload photo'),
              backgroundColor: AppColors.error,
            ),
          );
        }
      }
    } catch (e) {
      setState(() => _isUploading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Spa Progress'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Photo Selection
              _buildPhotoSection(),
              const SizedBox(height: 24),

              // Photo Type
              _buildPhotoTypeSection(),
              const SizedBox(height: 24),

              // Treatment Type
              _buildTreatmentTypeSection(),
              const SizedBox(height: 24),

              // Target Area
              TextFormField(
                controller: _targetAreaController,
                decoration: const InputDecoration(
                  labelText: 'Target Area (Optional)',
                  hintText: 'e.g., Face, Back, Legs',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.place),
                ),
              ),
              const SizedBox(height: 24),

              // Satisfaction Rating
              _buildSatisfactionRatingSection(),
              const SizedBox(height: 24),

              // Notes
              TextFormField(
                controller: _notesController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Notes (Optional)',
                  hintText: 'Add any notes about the treatment...',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 24),

              // Consent
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _consentGiven ? AppColors.primary : AppColors.grey300,
                  ),
                ),
                child: CheckboxListTile(
                  value: _consentGiven,
                  onChanged: (value) {
                    setState(() => _consentGiven = value ?? false);
                  },
                  title: const Text(
                    'I consent to storing my progress photos',
                    style: TextStyle(fontSize: 14),
                  ),
                  subtitle: const Text(
                    'Your photos will be stored securely and used only for tracking your treatment progress.',
                    style: TextStyle(fontSize: 12),
                  ),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isUploading ? null : _submitForm,
                  child: _isUploading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          'Upload Progress Photo',
                          style: TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Progress Photo',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: _showImageSourceDialog,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.grey100,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.grey300),
            ),
            child: _imageFile == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate,
                        size: 48,
                        color: AppColors.grey400,
                      ),
                      SizedBox(height: 8),
                      Text(
                        'Tap to select photo',
                        style: TextStyle(
                          color: AppColors.grey600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  )
                : ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(
                          _imageFile!,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: 8,
                          right: 8,
                          child: IconButton(
                            icon: const Icon(Icons.close, color: Colors.white),
                            style: IconButton.styleFrom(
                              backgroundColor: Colors.black54,
                            ),
                            onPressed: () {
                              setState(() => _imageFile = null);
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Photo Type',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildPhotoTypeButton('Before', 'before'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildPhotoTypeButton('After', 'after'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPhotoTypeButton(String label, String value) {
    final isSelected = _photoType == value;
    return InkWell(
      onTap: () {
        setState(() => _photoType = value);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.grey300,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: isSelected ? Colors.white : AppColors.grey700,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildTreatmentTypeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Treatment Type',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: _treatmentType,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.spa),
          ),
          items: _treatmentTypes.map((treatment) {
            return DropdownMenuItem(
              value: treatment['value'],
              child: Text(treatment['label']!),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => _treatmentType = value);
            }
          },
        ),
      ],
    );
  }

  Widget _buildSatisfactionRatingSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Satisfaction Rating',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.grey100,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.grey300),
          ),
          child: Column(
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(10, (index) {
                    final rating = index + 1;
                    final isSelected = rating == _satisfactionRating;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: InkWell(
                        onTap: () {
                          setState(() => _satisfactionRating = rating);
                        },
                        child: Container(
                          width: 28,
                          height: 28,
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.grey400,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            '$rating',
                            style: TextStyle(
                              color: isSelected ? Colors.white : AppColors.grey700,
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }),
              ),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Text(
                    'Not Satisfied',
                    style: TextStyle(fontSize: 12, color: AppColors.grey600),
                  ),
                  Text(
                    'Very Satisfied',
                    style: TextStyle(fontSize: 12, color: AppColors.grey600),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
