# Smart Pickup & Delivery Management (Flutter)

## Run
```
cd smart_pickup_delivery
flutter create .        # generates android/ios/web folders (keeps lib/ and pubspec.yaml)
flutter pub get
flutter run
```
Demo login: pre-filled (any valid email + 6+ char password).

## Features
Splash, Login (validation), Dashboard stats, Orders with filters, Create Pickup/Delivery request
(date/time picker, fee estimate), Order tracking timeline, driver card, cancel/advance status, Profile.
State: ChangeNotifier + InheritedNotifier (no external packages). Mock data in lib/app_state.dart.
