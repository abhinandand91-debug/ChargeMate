# ⚡ ChargeMate — EV Charging Platform MVP

> India's first peer-to-peer home EV charging network. Built for investors.

---

## 📁 Folder Structure

```
lib/
├── core/
│   ├── constants/        # App-wide constants & strings
│   ├── routes/           # GoRouter setup (app_router.dart)
│   ├── theme/            # Dark theme, colors, typography
│   └── utils/            # Helpers (formatters, etc.)
│
├── data/
│   ├── models/           # Dart data classes (User, Charger, Booking)
│   ├── repositories/     # Charger + Booking repos (mock ↔ Firebase toggle)
│   └── services/         # Auth, Payment, MockData services
│
├── domain/               # (Extend for use-cases in scale-up)
│
└── presentation/
    ├── providers/         # Riverpod state (auth, charger, booking)
    ├── screens/
    │   ├── auth/          # Login, OTP
    │   ├── map/           # Google Maps + charger markers
    │   ├── charger/       # Charger detail
    │   ├── booking/       # Slot picker + confirm
    │   ├── payment/       # Mock UPI flow + success
    │   ├── session/       # Live charging timer
    │   ├── history/       # Booking history
    │   └── host/          # Host dashboard + list charger
    └── widgets/           # Shared: GradientButton, RatingStars, etc.
```

---

## 🚀 Setup Guide

### Step 1 — Prerequisites

```bash
flutter --version   # Requires Flutter 3.16+
dart --version      # Requires Dart 3.0+
```

### Step 2 — Install Dependencies

```bash
cd ev_charging
flutter pub get
```

### Step 3 — Google Maps Setup

1. Go to [Google Cloud Console](https://console.cloud.google.com)
2. Enable **Maps SDK for Android** and **Places API**
3. Create an API key with Android app restriction
4. Replace `YOUR_GOOGLE_MAPS_API_KEY` in:
   - `android/app/src/main/AndroidManifest.xml`
   - `lib/core/constants/app_constants.dart`

### Step 4 — Run the App (Mock Mode)

No Firebase or real APIs needed for demo:

```bash
flutter run
```

Use **"Demo Login (Skip OTP)"** button on the login screen.

---

## 🔥 Firebase Integration (When Ready)

### Step 1 — Create Firebase Project

1. Go to [Firebase Console](https://console.firebase.google.com)
2. Create project → Add Android app
3. Package name: `com.chargemate.app`
4. Download `google-services.json` → place in `android/app/`

### Step 2 — Install FlutterFire CLI

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

### Step 3 — Enable Services

In Firebase Console:
- **Authentication** → Phone Sign-In ✓
- **Firestore** → Create database (production mode)

### Step 4 — Firestore Data Structure

```
users/
  {userId}/
    id, name, phone, role, isVerified, totalEarnings

chargers/
  {chargerId}/
    id, hostId, hostName, name, address,
    latitude, longitude, pricePerHour,
    rating, type, powerKw, isAvailable, isVerified, amenities

bookings/
  {bookingId}/
    id, userId, chargerId, chargerName, chargerAddress,
    hostId, startTime, endTime, pricePerHour,
    totalAmount, status, paymentId
```

### Step 5 — Firestore Security Rules

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /users/{userId} {
      allow read, write: if request.auth != null && request.auth.uid == userId;
    }
    match /chargers/{chargerId} {
      allow read: if request.auth != null;
      allow write: if request.auth != null &&
        (resource == null || resource.data.hostId == request.auth.uid);
    }
    match /bookings/{bookingId} {
      allow read: if request.auth != null &&
        (resource.data.userId == request.auth.uid ||
         resource.data.hostId == request.auth.uid);
      allow create: if request.auth != null;
      allow update: if request.auth != null &&
        (resource.data.userId == request.auth.uid ||
         resource.data.hostId == request.auth.uid);
    }
  }
}
```

### Step 6 — Switch to Live Mode

In both repositories, change:
```dart
static const bool useMockData = false;  // charger_repository.dart
static const bool useMockData = false;  // booking_repository.dart
```

In `auth_service.dart`, implement real Firebase OTP:
```dart
await FirebaseAuth.instance.verifyPhoneNumber(
  phoneNumber: phone,
  verificationCompleted: (credential) => ...,
  verificationFailed: (e) => onError(e.message ?? 'Error'),
  codeSent: (verificationId, _) => onCodeSent(verificationId),
  codeAutoRetrievalTimeout: (_) {},
);
```

---

## 💳 Razorpay Integration (Production)

```bash
flutter pub add razorpay_flutter
```

```dart
// In payment_service.dart, replace mock with:
final razorpay = Razorpay();
razorpay.on(Razorpay.EVENT_PAYMENT_SUCCESS, (PaymentSuccessResponse r) {
  // r.paymentId, r.orderId, r.signature
});
razorpay.open({
  'key': 'rzp_live_XXXXXXXXXX',
  'amount': (amount * 100).toInt(),  // in paise
  'name': 'ChargeMate',
  'description': 'EV Charging - $bookingId',
  'prefill': {'contact': userPhone},
  'theme': {'color': '#00E5A0'},
});
```

---

## 📱 Screen Flow

```
Login → OTP → Map
               ↓ (tap marker)
           Charger Detail
               ↓ (Book Now)
           Booking Screen (date + slot + duration)
               ↓ (Confirm)
           Payment Screen (mock UPI)
               ↓ (Pay)
           ✅ Success → Start Charging Session
               ↓
           Charging Timer (live %)
               ↓
           Complete → Booking History
```

---

## 🧩 Architecture Decisions

| Concern | Solution |
|---|---|
| State Management | Riverpod (StateNotifier + FutureProvider) |
| Navigation | GoRouter with ShellRoute for bottom nav |
| Data Layer | Repository pattern with mock/Firebase toggle |
| Mock → Real switch | Single boolean `useMockData` per repository |
| UI Theme | Dark theme with CSS-like AppColors system |
| Animations | flutter_animate for all transitions |

---

## 🎯 Investor Demo Flow

1. Open app → Tap **"Demo Login"**
2. See map with **5 mock chargers** around Pune
3. Tap a marker → Bottom sheet with details
4. Tap **"View & Book"** → Charger detail screen
5. Tap **"Book Now"** → Pick date + time slot + duration
6. Confirm → Payment screen → Tap **"Pay Securely"**
7. 2-second mock processing → **Success animation**
8. **"Start Charging"** → Live session screen with real-time timer
9. Bottom nav → **History** to see past/upcoming
10. Bottom nav → **Host** to see earnings dashboard

---

## 🚧 Roadmap (Post-MVP)

- [ ] Real-time availability with Firestore streams
- [ ] Push notifications (FCM) for booking confirmations
- [ ] Google Maps custom marker icons (charger icons)
- [ ] Review & rating system
- [ ] Host payout via Razorpay Route
- [ ] EV range calculator
- [ ] Smart scheduling with ML suggestions
- [ ] iOS build + App Store submission
