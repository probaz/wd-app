import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../../config/app_theme.dart';
import '../../models/booking_model.dart';
import '../../models/childcare_model.dart';
import '../../providers/auth_provider.dart';
import '../../services/childcare_service.dart';
import '../../services/bookings_service.dart';
import '../bookings/booking_detail_screen.dart';
import 'childcare_booking_flow.dart';

class ChildcareScreen extends StatefulWidget {
  const ChildcareScreen({super.key});

  @override
  State<ChildcareScreen> createState() => _ChildcareScreenState();
}

class _ChildcareScreenState extends State<ChildcareScreen> with SingleTickerProviderStateMixin {
  final ChildcareService _childcareService = ChildcareService();
  final BookingsService _bookingsService = BookingsService();
  late TabController _tabController;

  List<Child> _children = [];
  List<ChildcareBooking> _bookings = [];
  bool _isLoadingChildren = true;
  bool _isLoadingBookings = true;
  String? _errorMessage;
  String? _parentId;
  bool _hasInitialized = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _tabController.addListener(() {
      setState(() {}); // Rebuild to update FAB
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      _parentId = authProvider.user?.id;
      _loadChildren();
      _loadBookings();
      _hasInitialized = true;
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadChildren() async {
    if (_parentId == null) {
      setState(() {
        _isLoadingChildren = false;
        _errorMessage = 'Please login to view your children';
      });
      return;
    }
    setState(() {
      _isLoadingChildren = true;
      _errorMessage = null;
    });

    try {
      final children = await _childcareService.getChildren(parentId: _parentId);
      setState(() {
        _children = children;
        _isLoadingChildren = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to load children';
        _isLoadingChildren = false;
      });
    }
  }

  Future<void> _loadBookings() async {
    setState(() {
      _isLoadingBookings = true;
    });

    try {
      final bookings = await _childcareService.getMyBookings();
      setState(() {
        _bookings = bookings;
        _isLoadingBookings = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingBookings = false;
      });
    }
  }

  void _showAddChildDialog() {
    if (_parentId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login again to add a child.')),
      );
      return;
    }

    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    final allergiesController = TextEditingController();
    final medicalController = TextEditingController();
    final dietaryController = TextEditingController();
    final emergencyNameController = TextEditingController();
    final emergencyPhoneController = TextEditingController();
    final emergencyRelationshipController = TextEditingController(text: 'Parent');

    DateTime selectedDate = DateTime.now().subtract(const Duration(days: 365 * 3));
    String gender = 'male';
    bool isSaving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            Future<void> submit() async {
              final firstName = firstNameController.text.trim();
              final lastName = lastNameController.text.trim();
              if (firstName.isEmpty || lastName.isEmpty) {
                ScaffoldMessenger.of(sheetContext).showSnackBar(
                  const SnackBar(content: Text('Please enter first and last name')),
                );
                return;
              }

              setModalState(() => isSaving = true);
              final result = await _childcareService.addChild(
                parentId: _parentId!,
                firstName: firstName,
                lastName: lastName,
                dateOfBirth: selectedDate,
                gender: gender,
                allergies: _splitInputList(allergiesController.text),
                medicalConditions: _splitInputList(medicalController.text),
                dietaryRestrictions: _splitInputList(dietaryController.text),
                emergencyContactName: emergencyNameController.text.trim(),
                emergencyContactRelationship: emergencyRelationshipController.text.trim(),
                emergencyContactPhone: emergencyPhoneController.text.trim(),
              );
              if (!mounted) return;
              setModalState(() => isSaving = false);

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(result['message'] ?? 'Child added'),
                  backgroundColor: result['success'] ? AppColors.success : AppColors.error,
                ),
              );

              if (result['success']) {
                Navigator.pop(sheetContext);
                _loadChildren();
              }
            }

            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
              ),
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Add Child',
                          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: () => Navigator.pop(sheetContext),
                          icon: const Icon(Icons.close),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: firstNameController,
                      decoration: const InputDecoration(labelText: 'First Name *'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lastNameController,
                      decoration: const InputDecoration(labelText: 'Last Name *'),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: gender,
                            decoration: const InputDecoration(labelText: 'Gender'),
                            items: const [
                              DropdownMenuItem(value: 'male', child: Text('Male')),
                              DropdownMenuItem(value: 'female', child: Text('Female')),
                              DropdownMenuItem(value: 'other', child: Text('Other')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setModalState(() => gender = value);
                              }
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: GestureDetector(
                            onTap: () async {
                              final date = await showDatePicker(
                                context: sheetContext,
                                initialDate: selectedDate,
                                firstDate: DateTime(2010),
                                lastDate: DateTime.now(),
                              );
                              if (date != null) {
                                setModalState(() => selectedDate = date);
                              }
                            },
                            child: InputDecorator(
                              decoration: const InputDecoration(
                                labelText: 'Date of Birth',
                                suffixIcon: Icon(Icons.calendar_month),
                              ),
                              child: Text(DateFormat('MMM dd, yyyy').format(selectedDate)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: allergiesController,
                      decoration: const InputDecoration(
                        labelText: 'Allergies (comma separated)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: medicalController,
                      decoration: const InputDecoration(
                        labelText: 'Medical Conditions',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: dietaryController,
                      decoration: const InputDecoration(
                        labelText: 'Dietary Restrictions',
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Emergency Contact',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: emergencyNameController,
                      decoration: const InputDecoration(labelText: 'Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emergencyRelationshipController,
                      decoration: const InputDecoration(labelText: 'Relationship'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emergencyPhoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(labelText: 'Phone'),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.childcare,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Save Child'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Childcare'),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'My Children', icon: Icon(Icons.child_care)),
            Tab(text: 'Bookings', icon: Icon(Icons.calendar_today)),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildChildrenTab(),
          _buildBookingsTab(),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _tabController.index == 0
            ? _showAddChildDialog
            : () {
                if (_children.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Add a child before booking childcare.')),
                  );
                  return;
                }
                _startBookingFlow();
              },
        backgroundColor: AppColors.childcare,
        icon: const Icon(Icons.add),
        label: Text(_tabController.index == 0 ? 'Add Child' : 'Book Childcare'),
      ),
    );
  }

  Widget _buildChildrenTab() {
    if (_isLoadingChildren) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadChildren,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    if (_children.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.child_friendly,
              size: 80,
              color: AppColors.grey300,
            ),
            const SizedBox(height: 16),
            Text(
              'No children added',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add your first child to get started',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.grey400,
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadChildren,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _children.length,
        itemBuilder: (context, index) {
          final child = _children[index];
          return _buildChildCard(child);
        },
      ),
    );
  }

  Widget _buildChildCard(Child child) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: AppColors.childcare.withValues(alpha: 0.2),
              child: Text(
                child.displayName.isNotEmpty ? child.displayName.substring(0, 1).toUpperCase() : '?',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.childcare,
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              child.displayName,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.cake, size: 14, color: AppColors.grey500),
                                const SizedBox(width: 4),
                                Text(
                                  '${child.age} yrs • ${child.gender}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'DOB: ${DateFormat('MMM dd, yyyy').format(child.dateOfBirth)}',
                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                    color: AppColors.grey500,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: child.indemnityFormSigned
                              ? AppColors.success.withValues(alpha: 0.12)
                              : AppColors.warning.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              child.indemnityFormSigned ? Icons.verified : Icons.warning_amber,
                              size: 14,
                              color: child.indemnityFormSigned ? AppColors.success : AppColors.warning,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              child.indemnityFormSigned ? 'Indemnity signed' : 'Form required',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: child.indemnityFormSigned ? AppColors.success : AppColors.warning,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (child.allergies.isNotEmpty || child.medicalConditions.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          ...child.allergies.map(
                            (item) => _buildChip(item, AppColors.warning),
                          ),
                          ...child.medicalConditions.map(
                            (item) => _buildChip(item, AppColors.spa),
                          ),
                        ],
                      ),
                    ),
                  if (child.emergencyContact != null) ...[
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.phone, size: 16, color: AppColors.childcare),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${child.emergencyContact!.name} (${child.emergencyContact!.relationship}) • ${child.emergencyContact!.phone}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            PopupMenuButton<String>(
              onSelected: (value) => _handleChildMenu(value, child),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'details', child: Text('View details')),
                const PopupMenuItem(value: 'book', child: Text('Book childcare')),
                const PopupMenuItem(value: 'delete', child: Text('Remove')),
              ],
            )
          ],
        ),
      ),
    );
  }

  Widget _buildBookingsTab() {
    if (_isLoadingBookings) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_bookings.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.event_busy,
              size: 80,
              color: AppColors.grey300,
            ),
            const SizedBox(height: 16),
            Text(
              'No bookings found',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.grey500,
                  ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadBookings,
      child: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: _bookings.length,
        itemBuilder: (context, index) {
          final booking = _bookings[index];
          return _buildBookingCard(booking);
        },
      ),
    );
  }

  Widget _buildBookingCard(ChildcareBooking booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _openBookingDetail(booking),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.childcare.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.child_care,
                      color: AppColors.childcare,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          booking.childName,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          DateFormat('MMM dd, yyyy').format(booking.startTime),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: _getStatusColor(booking.status).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      booking.status.toUpperCase(),
                      style: TextStyle(
                        color: _getStatusColor(booking.status),
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.access_time, size: 16, color: AppColors.grey500),
                  const SizedBox(width: 4),
                  Text(
                    '${DateFormat('hh:mm a').format(booking.startTime)} - ${DateFormat('hh:mm a').format(booking.endTime)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Icon(Icons.receipt_long, size: 16, color: AppColors.grey500),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      booking.notes?.isNotEmpty == true ? booking.notes! : 'No special notes',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
        return AppColors.success;
      case 'pending':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      case 'checked-in':
        return AppColors.childcare;
      case 'checked-out':
        return AppColors.success;
      default:
        return AppColors.grey500;
    }
  }

  List<String> _splitInputList(String value) {
    if (value.trim().isEmpty) return [];
    return value
        .split(',')
        .map((item) => item.trim())
        .where((element) => element.isNotEmpty)
        .toList();
  }

  Widget _buildChip(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  void _handleChildMenu(String value, Child child) {
    switch (value) {
      case 'details':
        _showChildDetails(child);
        break;
      case 'book':
        _startBookingFlow(child: child);
        break;
      case 'delete':
        _confirmDeleteChild(child);
        break;
    }
  }

  void _startBookingFlow({Child? child}) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ChildcareBookingFlow(initialChild: child),
      ),
    ).then((_) => _loadBookings());
  }

  Future<void> _confirmDeleteChild(Child child) async {
    final shouldDelete = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Remove child'),
            content: Text('Are you sure you want to remove ${child.displayName}?'),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                child: const Text('Remove'),
              ),
            ],
          ),
        ) ??
        false;

    if (!shouldDelete) return;

    final result = await _childcareService.deleteChild(child.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Unable to delete child'),
        backgroundColor: result['success'] ? AppColors.success : AppColors.error,
      ),
    );
    if (result['success']) {
      _loadChildren();
    }
  }

  void _showChildDetails(Child child) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.child_care, color: AppColors.childcare),
                    const SizedBox(width: 10),
                    Text(
                      child.displayName,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDetailRow('Date of Birth', DateFormat('EEE, MMM dd yyyy').format(child.dateOfBirth)),
                _buildDetailRow('Age', '${child.age} years'),
                _buildDetailRow('Gender', child.gender),
                if (child.emergencyContact != null)
                  _buildDetailRow(
                    'Emergency Contact',
                    '${child.emergencyContact!.name} • ${child.emergencyContact!.relationship} • ${child.emergencyContact!.phone}',
                  ),
                if (child.allergies.isNotEmpty)
                  _buildDetailRow('Allergies', child.allergies.join(', ')),
                if (child.medicalConditions.isNotEmpty)
                  _buildDetailRow('Medical', child.medicalConditions.join(', ')),
                if (child.dietaryRestrictions.isNotEmpty)
                  _buildDetailRow('Dietary', child.dietaryRestrictions.join(', ')),
                if (child.authorizedPickup.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Text(
                    'Authorized Pickup',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  ...child.authorizedPickup.map(
                    (person) => ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: CircleAvatar(
                        backgroundColor: AppColors.childcare.withValues(alpha: 0.15),
                        child: Text(person.name.substring(0, 1).toUpperCase()),
                      ),
                      title: Text(person.name),
                      subtitle: Text('${person.relationship}${person.phone != null ? ' • ${person.phone}' : ''}'),
                      trailing: person.idVerified
                          ? const Icon(Icons.verified, color: AppColors.success)
                          : const Icon(Icons.pending_outlined, color: AppColors.warning),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.grey500,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _openBookingDetail(ChildcareBooking booking) async {
    final detail = Booking(
      id: booking.id,
      type: 'childcare',
      title: 'Childcare • ${booking.childName}',
      dateTime: booking.startTime,
      status: booking.status,
      childName: booking.childName,
      notes: booking.notes,
      metadata: booking.toJson(),
    );

    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => BookingDetailScreen(
          booking: detail,
          bookingsService: _bookingsService,
        ),
      ),
    );

    if (updated == true) {
      _loadBookings();
    }
  }
}
