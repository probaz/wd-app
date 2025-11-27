import 'api_service.dart';

class CheckInService {
  final ApiService _apiService = ApiService();

  // Check-in to gym class
  // Backend endpoint: POST /gym/classes/checkin
  Future<Map<String, dynamic>> checkInToGymClass(String qrCode) async {
    try {
      final response = await _apiService.post(
        '/gym/classes/checkin',
        data: {'qrCode': qrCode},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Checked in successfully',
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Check-in failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check in. Please try again.',
      };
    }
  }

  // Check-in to spa appointment
  // Note: Backend endpoint needs to be implemented
  // Expected: POST /spa/bookings/:id/checkin
  Future<Map<String, dynamic>> checkInToSpa(String bookingId) async {
    try {
      final response = await _apiService.post(
        '/spa/bookings/$bookingId/checkin',
        data: {},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Checked in successfully',
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Check-in failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check in. Please try again.',
      };
    }
  }

  // Check-in child to childcare (direct booking ID)
  // Backend endpoint: POST /childcare/bookings/:id/check-in
  Future<Map<String, dynamic>> checkInChild(String bookingId) async {
    try {
      final response = await _apiService.post(
        '/childcare/bookings/$bookingId/check-in',
        data: {},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Child checked in successfully',
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Check-in failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check in. Please try again.',
      };
    }
  }

  // Check-out child from childcare (direct booking ID)
  // Backend endpoint: POST /childcare/bookings/:id/check-out
  Future<Map<String, dynamic>> checkOutChild(String bookingId) async {
    try {
      final response = await _apiService.post(
        '/childcare/bookings/$bookingId/check-out',
        data: {},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Child checked out successfully',
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Check-out failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check out. Please try again.',
      };
    }
  }

  // Kiosk QR scan check-in (for kiosk devices)
  // Backend endpoint: POST /kiosk/checkin/scan
  // Note: Requires device authentication
  Future<Map<String, dynamic>> kioskScanCheckIn(String qrCode) async {
    try {
      final response = await _apiService.post(
        '/kiosk/checkin/scan',
        data: {'qrCode': qrCode},
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Checked in successfully',
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Check-in failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to scan QR code for check-in.',
      };
    }
  }

  // Kiosk manual check-in (for kiosk devices)
  // Backend endpoint: POST /kiosk/checkin/manual
  Future<Map<String, dynamic>> kioskManualCheckIn({
    required String phone,
    required String serviceType,
  }) async {
    try {
      final response = await _apiService.post(
        '/kiosk/checkin/manual',
        data: {
          'phone': phone,
          'serviceType': serviceType,
        },
      );

      if (response.statusCode == 200) {
        return {
          'success': true,
          'message': response.data['message'] ?? 'Checked in successfully',
          'data': response.data,
        };
      }

      return {
        'success': false,
        'message': response.data['message'] ?? 'Check-in failed',
      };
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to check in manually.',
      };
    }
  }
}
