# 💬 Chat & 💰 Paynow Integration - Implementation Guide

## Overview

I've started implementing the **real-time chat feature** and identified that **Paynow integration** for Zimbabwe is needed. Here's the current status and what's remaining:

---

## ✅ CHAT FEATURE - PARTIALLY COMPLETE

### What's Been Implemented:

#### 1. **Models** ✅
- [chat_model.dart](lib/models/chat_model.dart) - Complete models for:
  - `Conversation` - with participants, business units, unread counts
  - `ChatMessage` - with attachments, read receipts, replies
  - `Participant`, `LastMessage`, `Attachment`, `ReadReceipt`, `ReplyTo`

#### 2. **Services** ✅
- [socket_service.dart](lib/services/socket_service.dart) - Socket.IO integration:
  - Real-time connection management
  - Event handling (message:new, typing indicators, etc.)
  - Room subscription (user channels, conversation rooms)
  - Auto-reconnect capability

- [chat_service.dart](lib/services/chat_service.dart) - API integration:
  - Get/create conversations
  - Send/receive messages
  - Mark as read, delete messages
  - Search messages
  - Create support conversations

#### 3. **State Management** ✅
- [chat_provider.dart](lib/providers/chat_provider.dart) - Complete provider:
  - Conversation list management
  - Message caching per conversation
  - Real-time updates via Socket.IO
  - Typing indicators
  - Unread count tracking
  - Auto-initialization with user info

#### 4. **Screens** 🟡 PARTIALLY COMPLETE
- [conversations_screen.dart](lib/screens/chat/conversations_screen.dart) - ✅ Complete:
  - List all conversations
  - Unread badges
  - Pull-to-refresh
  - Empty state
  - Business unit icons

- **chat_screen.dart** - ❌ NOT YET CREATED (needed)
- **new_chat_screen.dart** - ❌ NOT YET CREATED (needed)

#### 5. **Dependencies Added** ✅
```yaml
socket_io_client: ^2.0.3+1
```

---

### What's Remaining for Chat:

#### Missing Screens (2 files needed):

**1. lib/screens/chat/chat_screen.dart**
- Display messages in a conversation
- Send text messages
- Send images/attachments
- Reply to messages
- Delete own messages
- Typing indicators
- Read receipts
- Pull-to-refresh for older messages
- Message bubbles (sent vs received)
- Timestamp formatting
- Auto-scroll to bottom

**2. lib/screens/chat/new_chat_screen.dart**
- Create new support conversation
- Select business unit (Gym, Spa, Childcare, Shop)
- Enter subject/title
- Optional initial message
- Submit and navigate to chat

#### Integration Tasks:

**1. Add ChatProvider to main.dart**
```dart
ChangeNotifierProvider(create: (_) => ChatProvider()),
```

**2. Initialize chat on login** (in auth_provider.dart):
```dart
// After successful login
final chatProvider = context.read<ChatProvider>();
await chatProvider.initialize(user.id, user.fullName);
```

**3. Add chat navigation** (main_screen.dart bottom nav or drawer):
```dart
'/chat': (context) => const ConversationsScreen(),
```

**4. Disconnect chat on logout** (in auth_provider.dart):
```dart
// Before logout
final chatProvider = context.read<ChatProvider>();
chatProvider.disconnect();
```

---

## ❌ PAYNOW INTEGRATION - NOT STARTED

### Requirements:

Paynow is Zimbabwe's local payment gateway, essential for local payments in ZWL and USD.

### Implementation Plan:

#### 1. **Add Paynow SDK**
```yaml
dependencies:
  # Paynow SDK (if available) or HTTP client for Paynow API
  paynow: ^x.x.x  # Check pub.dev for Paynow Flutter package
  # OR use http/dio for direct API integration
```

#### 2. **Create Paynow Service**
```dart
// lib/services/paynow_service.dart
class PaynowService {
  // Initialize Paynow
  // Create payment
  // Check payment status
  // Process mobile money (EcoCash, OneMoney)
  // Process cards (Visa, Mastercard via Paynow)
}
```

#### 3. **Payment Options in Cart**
```dart
// Add payment method selector
enum PaymentMethod {
  stripe,     // International cards
  paynow,     // Zimbabwe payment methods
}

// Update cart_screen.dart to show both options
```

#### 4. **Paynow Payment Flow**
```
1. User selects Paynow as payment method
2. Choose Paynow sub-method:
   - EcoCash
   - OneMoney
   - Visa/Mastercard (local)
3. Initiate payment on backend
4. Backend returns Paynow payment URL or USSD code
5. User completes payment:
   - Mobile Money: Dial USSD or enter PIN in prompt
   - Cards: Redirect to Paynow payment page
6. Poll payment status or use webhook
7. Confirm order on successful payment
```

#### 5. **Backend Requirements**
```javascript
// Backend needs Paynow integration
// POST /api/v1/payments/paynow/initiate
// POST /api/v1/payments/paynow/status/:pollUrl
// POST /api/v1/payments/paynow/webhook (for callbacks)
```

### Paynow Features to Support:

✅ **Mobile Money:**
- EcoCash
- OneMoney (NetOne)
- Telecash (if applicable)

✅ **Cards:**
- Visa
- Mastercard
- Local debit cards

✅ **Payment Methods:**
- Express Checkout (fast mobile money)
- Web Checkout (card payments)

---

## 📊 Current Implementation Status

| Feature | Status | Files | Progress |
|---------|--------|-------|----------|
| **Chat Models** | ✅ Complete | 1 file | 100% |
| **Chat Services** | ✅ Complete | 2 files | 100% |
| **Chat Provider** | ✅ Complete | 1 file | 100% |
| **Conversations List** | ✅ Complete | 1 file | 100% |
| **Chat Screen** | ❌ Missing | 0 files | 0% |
| **New Chat Screen** | ❌ Missing | 0 files | 0% |
| **Integration** | ❌ Missing | 0 files | 0% |
| **Paynow Service** | ❌ Not Started | 0 files | 0% |
| **Paynow UI** | ❌ Not Started | 0 files | 0% |

**Overall Progress:**
- Chat: **60% Complete** (core foundation done, UI pending)
- Paynow: **0% Complete** (not started)

---

## 🚀 Quick Completion Steps

### To Complete Chat (Estimated: 2-3 hours):

1. **Create chat_screen.dart** (~200 lines)
   - Message list with bubbles
   - Message input field
   - Send button
   - Image picker for attachments
   - Typing indicator display

2. **Create new_chat_screen.dart** (~150 lines)
   - Business unit selector
   - Subject input
   - Initial message textarea
   - Submit button

3. **Integrate in app** (~50 lines total)
   - Add to providers in main.dart
   - Initialize on login
   - Add to navigation
   - Disconnect on logout

### To Implement Paynow (Estimated: 4-6 hours):

1. **Research Paynow Flutter SDK** (~30 mins)
   - Check pub.dev for official packages
   - Review Paynow API documentation
   - Choose integration approach

2. **Create paynow_service.dart** (~2 hours)
   - Initialize Paynow with merchant credentials
   - Implement payment initiation
   - Handle mobile money payments
   - Handle card payments
   - Poll payment status

3. **Update cart_screen.dart** (~1 hour)
   - Add payment method selector
   - Show Paynow payment options
   - Handle Paynow payment flow
   - Show payment status

4. **Backend Integration** (~2 hours)
   - Create Paynow endpoints
   - Handle webhook callbacks
   - Update order status on payment

5. **Testing** (~1 hour)
   - Test with Paynow sandbox
   - Test EcoCash payments
   - Test card payments

---

## 💡 Recommendations

### For Chat:
1. **Complete the UI screens first** - The backend integration is done, just need the UI
2. **Test with Socket.IO** - Ensure real-time messaging works
3. **Add push notifications** - Alert users of new messages (already have FCM setup)
4. **Optional enhancements:**
   - Voice messages
   - Image gallery view
   - Message search UI
   - Chat settings (mute, archive)

### For Paynow:
1. **Check Paynow documentation** - https://developers.paynow.co.zw/
2. **Get test credentials** - Sign up for Paynow merchant account
3. **Start with mobile money** - EcoCash is most popular in Zimbabwe
4. **Backend first** - Implement backend Paynow integration before mobile app
5. **Use webhooks** - More reliable than polling for payment status

---

## 📁 File Structure

### Current Chat Files:
```
lib/
├── models/
│   └── chat_model.dart ✅
├── services/
│   ├── socket_service.dart ✅
│   └── chat_service.dart ✅
├── providers/
│   └── chat_provider.dart ✅
└── screens/
    └── chat/
        └── conversations_screen.dart ✅
```

### Missing Chat Files:
```
lib/screens/chat/
├── chat_screen.dart ❌
└── new_chat_screen.dart ❌
```

### Paynow Files Needed:
```
lib/
├── services/
│   └── paynow_service.dart ❌
├── screens/
│   └── payment/
│       └── paynow_payment_screen.dart ❌ (optional)
└── widgets/
    └── payment_method_selector.dart ❌
```

---

## 🔌 Backend Integration Points

### Chat Endpoints (Already Available):
```
✅ GET    /api/v1/chat/conversations/user/:userId
✅ GET    /api/v1/chat/conversations/:conversationId
✅ POST   /api/v1/chat/conversations
✅ GET    /api/v1/chat/conversations/:conversationId/messages
✅ POST   /api/v1/chat/conversations/:conversationId/messages
✅ POST   /api/v1/chat/conversations/:conversationId/read
✅ DELETE /api/v1/chat/messages/:messageId
✅ Socket.IO events (message:new, typing, etc.)
```

### Paynow Endpoints (Need to Create):
```
❌ POST /api/v1/payments/paynow/initiate
❌ GET  /api/v1/payments/paynow/status/:reference
❌ POST /api/v1/payments/paynow/webhook
```

---

## 🎯 Next Steps

### Immediate (Chat Completion):
1. ✅ Create the 2 missing screen files
2. ✅ Integrate ChatProvider in main.dart
3. ✅ Add chat initialization on login
4. ✅ Add navigation to chat
5. ✅ Test real-time messaging

### Short-term (Paynow):
1. ❌ Research Paynow SDK/API
2. ❌ Get test merchant credentials
3. ❌ Implement backend Paynow endpoints
4. ❌ Create paynow_service.dart
5. ❌ Update cart with Paynow option
6. ❌ Test payments in sandbox

---

## 📚 Resources

### Chat:
- Socket.IO Client Docs: https://pub.dev/packages/socket_io_client
- Backend Chat Implementation: `womens-den-software/src/socket/`

### Paynow:
- Paynow Developer Docs: https://developers.paynow.co.zw/
- Paynow Dashboard: https://www.paynow.co.zw/
- Integration Guide: https://developers.paynow.co.zw/docs/integration_generation

---

## ⚠️ Important Notes

1. **Chat Backend is Ready** - All Socket.IO and API endpoints exist and are working
2. **Only UI Missing** - Need to create 2 screen files for chat to be complete
3. **Paynow is Critical** - For Zimbabwe market, Paynow is essential (most users don't have international cards)
4. **Test Thoroughly** - Both chat and Paynow need extensive testing before production
5. **Security** - Ensure Paynow credentials are stored securely (environment variables)

---

## 🎊 Summary

**Chat Feature:**
- ✅ 60% Complete
- ✅ All backend integration done
- ✅ Models, services, and provider complete
- ❌ Need 2 UI screens
- ⏱️ ~2-3 hours to complete

**Paynow Integration:**
- ❌ 0% Complete
- ❌ Need backend implementation
- ❌ Need mobile app service
- ❌ Need UI integration
- ⏱️ ~4-6 hours to complete

**Total Estimated Time:** 6-9 hours to complete both features

---

Would you like me to:
1. **Complete the chat screens now?** (chat_screen.dart + new_chat_screen.dart)
2. **Start Paynow integration?** (research + implementation)
3. **Both?** (complete chat first, then Paynow)

Let me know your preference and I'll continue! 🚀
