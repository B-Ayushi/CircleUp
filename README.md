# CircleUp Flutter App

A polished Flutter application for social companion matching with:
- Splash screen
- Login and 2-step signup
- Home screen with outing entry points
- Budget outing preferences flow
- Matching result screen
- Firebase-backed realtime chat
- Android host code in **Java** (not Kotlin)

## What is production-ready here
- Clean Flutter architecture with models, services, state, and reusable widgets
- Form validation
- Firebase Authentication email/password flow
- Firestore-backed user profiles, matches, and realtime chat messages
- Android project configured with `MainActivity.java`
- Responsive Material 3 styling

## What you need to do before running
1. Install Flutter.
2. Create a Firebase project.
3. Enable **Authentication > Email/Password**.
4. Enable **Cloud Firestore**.
5. Add your Android app in Firebase.
6. Download `google-services.json` and place it at:
   `android/app/google-services.json`
7. Generate Firebase options with FlutterFire CLI or replace the placeholder file:
   - `flutterfire configure`
8. Run:
   ```bash
   flutter pub get
   flutter run
   ```

## Realtime chat behavior
The chat screen uses Firestore streams, so messages update live across devices and sessions as long as both users are using the same Firebase backend.

## Matching logic
The current matching flow is app-side and filters users based on:
- budget range
- distance preference
- age range
- gender preference
- activity overlap

For a fully scaled production launch, you would move ranking and availability logic to a backend service or Cloud Functions.

## Project structure
- `lib/screens/` UI screens
- `lib/services/` Firebase/auth/chat/profile services
- `lib/state/` signup and session state
- `lib/widgets/` reusable UI pieces
- `android/app/src/main/java/.../MainActivity.java` Java Android entry point




this command to run flutter : 
flutter run --no-enable-impeller --enable-software-rendering
