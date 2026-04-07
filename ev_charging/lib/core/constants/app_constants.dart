// lib/core/constants/app_constants.dart

class AppConstants {
  // App
  static const appName = 'ChargeMate';
  static const appTagline = 'Find. Book. Charge.';

  // Maps
  static const defaultLat = 18.5204; // Pune, India
  static const defaultLng = 73.8567;
  static const defaultZoom = 13.0;

  // Booking
  static const minBookingHours = 1;
  static const maxBookingHours = 8;
  static const slotDurationMinutes = 60;

  // Mock Payment
  static const mockPaymentDelay = Duration(seconds: 2);

  // Charging Session
  static const fakeChargingDuration = Duration(minutes: 2); // demo only

  // Firebase Collections
  static const usersCollection = 'users';
  static const chargersCollection = 'chargers';
  static const bookingsCollection = 'bookings';
}

class ApiKeys {
  // Replace with actual key from google cloud console
  static const googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
}

class AppStrings {
  static const loginTitle = 'Welcome to ChargeMate';
  static const loginSubtitle = 'India\'s first peer-to-peer\nEV charging network';
  static const findChargers = 'Find Chargers';
  static const bookNow = 'Book Now';
  static const confirmBooking = 'Confirm Booking';
  static const proceedToPayment = 'Proceed to Payment';
  static const payNow = 'Pay Now';
  static const startCharging = 'Start Charging';
  static const chargingInProgress = 'Charging in Progress';
}
