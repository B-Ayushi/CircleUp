# CircleUp

CircleUp is a Flutter + Firebase based social companion matching app that helps users find people nearby for activities, outings, chats, and shared interests.

The app supports real-time matching, chatting, notifications, profile management, online presence, safety tools, and activity history.

---

# Features

## Authentication

* Firebase Authentication
* Signup/Login flow
* Persistent sessions
* Logout handling

## Smart Companion Matching

Users can:

* Select activities/interests
* Choose budget or no-budget outings
* Set:

  * age range
  * distance range
  * budget
  * gender preference
  * preferred time/date

Matching is done using Firestore-based preference comparison.

## Match Requests

* Send match requests
* Accept/reject requests
* Compatibility percentage calculation
* Match notifications

## Active Activities

* Ongoing companion activities
* Multiple active activities support
* Date/time modification requests
* Accept/reject reschedule requests
* Activity completion system

## Chat System

* Real-time chat using Firestore streams
* Chat list screen
* Last message preview
* Sender/receiver fixes
* Typing-ready architecture
* Online presence support

## Notifications System

Bell icon notification center with:

* Match request notifications
* Match accepted notifications
* Activity completed notifications
* Date/time request notifications
* Date/time accepted/rejected notifications
* New message notifications
* Unread notification count badge

## Profile System

* Editable profile
* Username
* Bio
* Age
* Gender
* Upload profile picture

Profile photos are stored directly in Firestore using Base64 for simplified setup.

## Online Presence

* Online status
* Last seen tracking
* Automatic offline update on logout

## Safety Features

* Report user
* Block user
* Realtime block detection

## History

* Completed activities history
* Companion details
* Activity details
* Persistent activity records

---

# Tech Stack

## Frontend

* Flutter
* Provider State Management

## Backend

* Firebase Authentication
* Cloud Firestore
* Firebase Storage (partially integrated)

## Architecture

* Service-based architecture
* Realtime Firestore streams
* Provider-based session management

---

# Project Structure

```text
lib/
 ├── models/
 ├── screens/
 ├── services/
 ├── state/
 ├── widgets/
 ├── theme.dart
 └── main.dart
```

---

# Firebase Collections Used

```text
profiles
matchPreferences
matchRequests
chatRooms
activeActivities
notifications
reports
blockedUsers
presence
```

---

# Setup Instructions

## 1. Clone Repository

```bash
git clone <your-repo-url>
cd circleup
```

## 2. Install Dependencies

```bash
flutter pub get
```

## 3. Configure Firebase

Create your Firebase project and run:

```bash
flutterfire configure
```

Enable:

* Authentication
* Firestore Database

## 4. Run App

```bash
flutter run
```

---

# Firestore Rules (Development)

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    match /{document=**} {
      allow read, write: if true;
    }
  }
}
```

---

# Current Functional Modules

## Fully Working

* Authentication
* Matchmaking
* Match Requests
* Notifications
* Current Activities
* Activity History
* Real-time Chat
* Chat List
* Online Presence
* Blocking & Reporting
* Profile Photo Upload
* Profile Editing

---

# Future Improvements

Potential future additions:

* Push notifications (FCM)
* Voice notes
* Media sharing
* Typing indicators
* Group activities
* AI-based match scoring
* Social companion feed
* Event creation system
* Admin moderation panel

---

# Developer Notes

* Firebase Storage upgrade was avoided by storing compressed profile images in Firestore.
* Matching now uses `matchPreferences` collection instead of old signup prefere
