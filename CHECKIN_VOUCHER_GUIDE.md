# Check-In & Voucher Redemption Guide

## Overview

This guide covers the check-in functionality and voucher redemption features in the Women's Den mobile app, including how they work and how to use them.

---

## 🎫 Check-In System

### Available Check-In Methods

The app supports multiple check-in methods across different services:

#### 1. **Gym Class Check-In**

**Service:** `CheckInService.checkInToGymClass(qrCode)`

**Endpoint:** `POST /gym/classes/checkin`

**How It Works:**
- User books a gym class
- QR code can be scanned at the gym entrance/class location
- Check-in validates the booking and marks attendance
- Requires indemnity form to be signed

**Status Flow:**
```
booked → checked_in → in_progress → completed
```

**Alternative Method:**
- Direct check-in via booking ID: `PTBookingService.checkInSession(bookingId)`
- Endpoint: `POST /pt/bookings/:bookingId/checkin`

---

#### 2. **Personal Training (PT) Check-In**

**Service:** `PTBookingService.checkInSession(bookingId)`

**Endpoint:** `POST /pt/bookings/:bookingId/checkin`

**How It Works:**
- User books a PT session with a trainer
- Check-in available 30 minutes before to 15 minutes after scheduled time
- Trainer receives notification when client checks in
- Session starts automatically on check-in

**UI Location:**
- [PT Bookings Screen](lib/screens/gym/pt_bookings_screen.dart) - Shows "Check In" button for upcoming sessions

**Features:**
- Time window validation
- Status tracking with color indicators
- Performance metrics recorded on completion
- Loyalty points awarded

---

#### 3. **Childcare Check-In/Check-Out**

**Service:** `CheckInService.checkInChild(bookingId)` / `CheckInService.checkOutChild(bookingId)`

**Endpoints:**
- Check-in: `POST /childcare/bookings/:id/check-in`
- Check-out: `POST /childcare/bookings/:id/check-out`

**How It Works:**
- Parent books childcare session for their child
- Check-in when dropping off child
- Check-out when picking up child
- Real-time status updates

**Safety Features:**
- Child profile with allergies and medical info
- Emergency contact information
- Activity logging during session
- Incident reporting capability

**UI Location:**
- [Childcare Screen](lib/screens/childcare/childcare_screen.dart) - Manage children and bookings

---

#### 4. **Spa Appointment Check-In**

**Service:** `CheckInService.checkInToSpa(bookingId)`

**Endpoint:** `POST /spa/bookings/:id/checkin` *(Backend implementation pending)*

**How It Works:**
- User books a spa treatment
- Check-in at spa reception
- Therapist notified when client arrives
- Treatment can begin

**Status:** Framework ready, backend endpoint needs implementation

---

#### 5. **Kiosk Check-In (Advanced)**

**Services:**
- `CheckInService.kioskScanCheckIn(qrCode)` - QR scan at kiosk
- `CheckInService.kioskManualCheckIn(phone, serviceType)` - Manual entry

**Endpoints:**
- Scan: `POST /kiosk/checkin/scan`
- Manual: `POST /kiosk/checkin/manual`

**How It Works:**
- Self-service kiosk at facility entrance
- Scan QR code from booking confirmation
- Or manually enter phone number
- Automatic check-in and access granted

**Requirements:**
- Device authentication (kiosk must be registered)
- QR code from booking
- Valid booking within time window

---

## 💳 Voucher System

### Voucher Types

The app supports two main voucher types:

1. **Childcare Vouchers** - Free childcare sessions
2. **Spa Vouchers** - Free spa treatments

### Voucher Sources

Vouchers can be obtained through:

- **Gym Membership** - Monthly childcare vouchers for members
- **Premium Membership** - Spa + childcare vouchers
- **Purchase** - Guest passes
- **Promotions** - Special offers and campaigns
- **Loyalty Rewards** - Redemption of loyalty points

---

## 🎟️ Voucher Features

### 1. **View Vouchers**

**Service:** `VoucherService.getUserVouchers(userId, status, type)`

**Endpoint:** `GET /vouchers/customer/:customerId`

**Query Parameters:**
- `status` - Filter by: available, redeemed, expired, all
- `type` - Filter by: childcare, spa

**UI Location:**
- [Vouchers Screen](lib/screens/vouchers/vouchers_screen.dart) - Three tabs: Available, Redeemed, Expired

**Display Information:**
- Voucher type with icon
- Source (membership, purchase, promotion)
- Expiry date with warnings
- Status badge
- Value (if applicable)
- QR code for redemption

---

### 2. **Redeem Voucher**

**Service:** `VoucherService.redeemVoucher(voucherCode, businessUnit, amount, bookingReference)`

**Endpoint:** `POST /vouchers/redeem`

**How It Works:**
```
1. User selects voucher to redeem
2. Chooses service (spa or childcare)
3. Creates booking
4. Voucher applied to booking
5. Voucher marked as redeemed
6. Booking confirmed with $0 or reduced cost
```

**Backend Processing:**
- Validates voucher is available and not expired
- Checks voucher type matches service
- Verifies sufficient remaining value
- Creates inter-business ledger entry
- Updates voucher status
- Links to booking reference

**Redemption Status:**
- `available` → `partially_redeemed` (if partial) → `fully_redeemed`

---

### 3. **Validate Voucher**

**Service:** `VoucherService.validateVoucher(voucherCode, businessUnit, amount)`

**Endpoint:** `GET /vouchers/details/:voucherCode`

**Validation Checks:**
- Voucher exists
- Status is 'available'
- Not expired (current date < expiryDate)
- Type matches service (childcare or spa)
- Sufficient remaining value

**Returns:**
```dart
{
  'valid': bool,
  'message': string,
  'voucher': Voucher object
}
```

---

### 4. **Purchase Guest Pass**

**Service:** `VoucherService.purchaseGuestPass(userId, quantity, paymentMethod)`

**Endpoint:** `POST /gym/guest-passes/purchase`

**How It Works:**
- User selects number of guest passes (1-10)
- Chooses payment method:
  - Stripe (Cards)
  - PayNow EcoCash
  - PayNow OneMoney
  - PayNow Zimbabwean Cards
- Payment processed
- Guest passes generated
- QR codes created for each pass

**Guest Pass Features:**
- Valid for 30 days from purchase
- Full gym access for 1 day
- Circuit training included
- All classes included
- Requires indemnity form signing
- QR code for check-in

**UI Location:**
- [Purchase Guest Pass Screen](lib/screens/vouchers/purchase_guest_pass_screen.dart)

**Cost:** $10 USD per guest pass

---

### 5. **Transfer Voucher**

**Service:** `VoucherService.transferVoucher(voucherCode, recipientEmail, message)`

**Endpoint:** `POST /vouchers/transfer` *(Backend implementation pending)*

**How It Works:**
- Only transferable vouchers can be sent
- Enter recipient email
- Optional message
- Recipient receives notification
- Voucher ownership transferred

**Status:** UI ready, backend endpoint needs implementation

---

## 📱 QR Code System

### QR Code Scanner

**Component:** [QR Scanner Screen](lib/screens/common/qr_scanner_screen.dart)

**Features:**
- Real-time camera scanning
- Torch/flash toggle
- Camera switching (front/back)
- Custom overlay with scanning area
- Haptic feedback on detection
- Auto-pause after scan

**Technology:** `mobile_scanner` package (v5.2.3+)

**Usage:**
```dart
Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => QRScannerScreen(
      title: 'Scan Booking QR Code',
      onScanComplete: (barcode) {
        // Handle scanned QR code
        print('Scanned: ${barcode.rawValue}');
      },
    ),
  ),
);
```

---

## 🔄 Check-In & Redemption Flow

### Combined Flow Example: Spa Treatment with Voucher

```
1. User browses spa treatments
   ↓
2. Selects treatment and books appointment
   ↓
3. During booking, option to "Use Voucher"
   ↓
4. User selects available spa voucher
   ↓
5. Voucher validated for service type and amount
   ↓
6. Booking created with voucher reference
   ↓
7. Voucher redeemed (status updated)
   ↓
8. Booking confirmed at $0 or reduced price
   ↓
9. User receives booking confirmation with QR code
   ↓
10. On appointment day:
    - User arrives at spa
    - Staff scans QR code OR
    - User checks in via app
    ↓
11. Check-in validated
    ↓
12. Treatment begins
    ↓
13. Treatment completed
    ↓
14. Loyalty points awarded
```

---

## 🛠️ Implementation Status

### ✅ Fully Implemented

| Feature | Status | Details |
|---------|--------|---------|
| PT Check-in | ✅ Complete | Direct booking ID method |
| Childcare Check-in/out | ✅ Complete | Direct booking ID method |
| Gym Class Check-in | ✅ Complete | QR code method |
| Voucher Display | ✅ Complete | All voucher info shown |
| Voucher Validation | ✅ Complete | Client-side validation |
| Guest Pass Purchase | ✅ Complete | Payment integration |
| QR Scanner | ✅ Complete | Full functionality |

### ⚠️ Partially Implemented

| Feature | Status | Details |
|---------|--------|---------|
| Spa Check-in | ⚠️ Partial | Service ready, backend endpoint pending |
| Voucher Transfer | ⚠️ Partial | UI ready, backend endpoint pending |
| Kiosk Check-in | ⚠️ Partial | Service ready, requires device registration |

### ❌ Not Connected

| Feature | Status | Required Work |
|---------|--------|---------------|
| Booking + Voucher Flow | ❌ Not Connected | Add voucher selection to booking screens |
| Spa Booking UI | ❌ Missing | Currently shows "Coming soon" |
| QR Generation for Bookings | ❌ Not Implemented | Backend endpoint needed |

---

## 🔧 API Endpoint Reference

### Check-In Endpoints

```
POST /gym/classes/checkin
POST /pt/bookings/:bookingId/checkin
POST /childcare/bookings/:id/check-in
POST /childcare/bookings/:id/check-out
POST /spa/bookings/:id/checkin (pending)
POST /kiosk/checkin/scan
POST /kiosk/checkin/manual
POST /kiosk/checkin/confirm
```

### Voucher Endpoints

```
GET  /vouchers/customer/:customerId
GET  /vouchers/details/:voucherCode
POST /vouchers/redeem
POST /vouchers/create (admin)
POST /vouchers/manual-generate (admin)
POST /vouchers/bulk-generate (admin)
GET  /vouchers/expiring
POST /vouchers/transfer (pending)
```

### Guest Pass Endpoints

```
POST /gym/guest-passes/purchase
GET  /gym/guest-passes
POST /gym/guest-passes/validate
GET  /gym/guest-passes/:passId
```

---

## 📋 To-Do: Complete Integration

### High Priority

1. **Add Voucher Selection to Booking Flows**
   - [ ] Spa booking screen with voucher option
   - [ ] Childcare booking with voucher option
   - [ ] Display available vouchers during booking
   - [ ] Apply voucher discount in real-time
   - [ ] Link voucher to booking on confirmation

2. **Implement Spa Booking UI**
   - [ ] Replace "Coming soon" message
   - [ ] Treatment selection screen
   - [ ] Therapist selection
   - [ ] Date/time picker
   - [ ] Voucher application option
   - [ ] Booking confirmation

3. **Backend Spa Check-in Endpoint**
   - [ ] Create `POST /spa/bookings/:id/checkin`
   - [ ] Status tracking (booked → checked_in → completed)
   - [ ] Notification to therapist

### Medium Priority

4. **QR Code Generation**
   - [ ] Generate QR for bookings
   - [ ] Display in booking details
   - [ ] Include booking info in QR data

5. **Voucher Transfer**
   - [ ] Backend endpoint implementation
   - [ ] Email notification system
   - [ ] Transfer history tracking

6. **Kiosk Mode**
   - [ ] Device registration system
   - [ ] Kiosk UI optimization
   - [ ] Admin configuration panel

### Low Priority

7. **Enhanced Features**
   - [ ] Booking cancellation with voucher refund
   - [ ] Partial voucher redemption UI
   - [ ] Voucher usage analytics
   - [ ] Push notifications for check-in reminders

---

## 🧪 Testing Checklist

### Check-In Testing

- [ ] PT check-in within time window
- [ ] PT check-in outside time window (should fail)
- [ ] Childcare check-in/check-out flow
- [ ] Gym class QR scan check-in
- [ ] Check-in status updates in real-time
- [ ] Loyalty points awarded on completion

### Voucher Testing

- [ ] Display all vouchers by status
- [ ] Filter by type (childcare, spa)
- [ ] Validate expired vouchers are blocked
- [ ] Redeem voucher successfully
- [ ] Voucher status updates after redemption
- [ ] Purchase guest pass with Stripe
- [ ] Purchase guest pass with PayNow
- [ ] View QR code for voucher
- [ ] Transfer voucher (when implemented)

---

## 📞 Support

For issues or questions:
1. Check this documentation
2. Review the [Setup Guide](SETUP_GUIDE.md)
3. Contact the development team

---

**Last Updated:** 2025-01-18

**Version:** 1.0.0
