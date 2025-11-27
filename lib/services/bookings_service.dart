import '../models/booking_model.dart';
import 'gym_service.dart';
import 'spa_service.dart';
import 'childcare_service.dart';
import 'api_service.dart';

class BookingsService {
  final GymService _gymService = GymService();
  final SpaService _spaService = SpaService();
  final ChildcareService _childcareService = ChildcareService();
  final ApiService _apiService = ApiService();

  // Get all bookings from all services
  Future<List<Booking>> getAllBookings() async {
    try {
      final allBookings = <Booking>[];

      // Get gym bookings
      final gymBookings = await _gymService.getMyBookings();
      for (var booking in gymBookings) {
        final classInfo = booking['class'] ?? booking['session'] ?? booking['gymClass'];
        final bookingId = booking['bookingId'] ?? booking['id'] ?? booking['_id'] ?? '';
        final instructor = classInfo?['trainer']?['name'] ??
            classInfo?['instructor'] ??
            booking['trainer']?['name'] ??
            booking['instructor'];
        allBookings.add(Booking(
          id: bookingId,
          type: 'gym',
          title: classInfo?['name'] ?? booking['className'] ?? 'Gym Class',
          dateTime: DateTime.parse(
            booking['startTime'] ??
                booking['bookingDate'] ??
                booking['sessionDate'] ??
                booking['classDate'] ??
                DateTime.now().toString(),
          ),
          instructor: instructor,
          status: booking['status'] ?? 'confirmed',
          notes: booking['notes'],
          metadata: booking,
        ));
      }

      // Get spa bookings
      final spaBookings = await _spaService.getMyBookings();
      for (var booking in spaBookings) {
        allBookings.add(Booking(
          id: booking.id,
          type: 'spa',
          title: booking.treatmentName,
          dateTime: booking.dateTime,
          therapist: booking.therapistName,
          status: booking.status,
          notes: booking.notes,
          metadata: booking.toJson(),
        ));
      }

      // Get childcare bookings
      final childcareBookings = await _childcareService.getMyBookings();
      for (var booking in childcareBookings) {
        allBookings.add(Booking(
          id: booking.id,
          type: 'childcare',
          title: 'Childcare • ${booking.childName}',
          dateTime: booking.startTime,
          childName: booking.childName,
          status: booking.status,
          notes: booking.notes,
          metadata: booking.toJson(),
        ));
      }

      // Sort by date (upcoming first)
      allBookings.sort((a, b) => a.dateTime.compareTo(b.dateTime));

      return allBookings;
    } catch (e) {
      print('Error fetching all bookings: $e');
      return [];
    }
  }

  // Cancel booking based on type
  Future<Map<String, dynamic>> cancelBooking(Booking booking) async {
    try {
      switch (booking.type) {
        case 'gym':
          return await _gymService.cancelBooking(booking.id);
        case 'spa':
          return await _spaService.cancelBooking(booking.id);
        case 'childcare':
          return await _childcareService.cancelBooking(booking.id);
        default:
          return {
            'success': false,
            'message': 'Unknown booking type',
          };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to cancel booking',
      };
    }
  }

  // Check in to a booking
  Future<Map<String, dynamic>> checkIn(String bookingId, String bookingType) async {
    try {
      String endpoint;
      switch (bookingType) {
        case 'gym':
          endpoint = '/gym/bookings/$bookingId/checkin';
          break;
        case 'spa':
          endpoint = '/spa/bookings/$bookingId/checkin';
          break;
        case 'childcare':
          endpoint = '/childcare/bookings/$bookingId/checkin';
          break;
        default:
          return {
            'success': false,
            'message': 'Unknown booking type',
          };
      }

      final response = await _apiService.post(endpoint, data: {});
      final responseData = response.data as Map<String, dynamic>;
      return {
        'success': true,
        'message': responseData['message'] ?? 'Checked in successfully',
        'data': responseData,
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check in: ${e.toString()}',
      };
    }
  }

  // Get today's bookings that are eligible for check-in
  Future<List<Booking>> getTodayCheckInEligibleBookings() async {
    try {
      final allBookings = await getAllBookings();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      final tomorrow = today.add(const Duration(days: 1));

      // Filter bookings for today that are confirmed
      return allBookings.where((booking) {
        final bookingDate = DateTime(
          booking.dateTime.year,
          booking.dateTime.month,
          booking.dateTime.day,
        );
        return bookingDate.isAtSameMomentAs(today) ||
            (bookingDate.isBefore(tomorrow) && bookingDate.isAfter(today.subtract(const Duration(days: 1)))) &&
            booking.status == 'confirmed';
      }).toList();
    } catch (e) {
      print('Error fetching check-in eligible bookings: $e');
      return [];
    }
  }
}
