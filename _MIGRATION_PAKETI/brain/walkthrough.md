# FCM Integration Walkthrough

I have successfully integrated the **Firebase Cloud Messaging (FCM)** infrastructure into both your Admin (Flutter) and Customer (Next.js) applications.

## 🚀 What has been done?

### Admin Panel (Flutter)
1.  **Dependencies:** Added `firebase_messaging` and `flutter_local_notifications`.
2.  **Service:** Created `lib/src/services/notification_service.dart` to handle token retrieval and message display.
3.  **Bootstrap:** Connected the service in `main.dart`.
4.  **Web Support:** Added `web/firebase-messaging-sw.js`.

### Customer App (Next.js)
1.  **Dependencies:** Installed `firebase` SDK.
2.  **Helpers:** Created `lib/firebase.ts` for initializing the app and requesting tokens.
3.  **Context:** Updated `NotificationProvider` to listen for foreground messages and allowing users to subscribe via the UI.
4.  **Web Support:** Added `public/firebase-messaging-sw.js`.

### Backend & Database (Supabase)
1.  **Schema:** Added `fcm_token` column to `push_subscriptions` table (`migration_fcm_schema.sql`).
2.  **Edge Function:** Updated `notify-users` to:
    *   Fetch FCM tokens from the database.
    *   Send notifications via FCM Legacy API using `FCM_SERVER_KEY`.
    *   **Branding:** Identify the store name (e.g., "Buhar.co") and use it in the notification title.

---

## 🛠️ Critical Next Steps (You MUST do this)

The integration is complete code-wise, but it needs your **Firebase Project Keys** to actually work.

### 1. Firebase Console Setup
1.  Go to [console.firebase.google.com](https://console.firebase.google.com).
2.  Create a new project (or use an existing one).
3.  **Add a Web App:** Register a web app to get the configuration object.
4.  **Get Keys:**
    *   **Project Config:** `apiKey`, `authDomain`, `projectId`, etc.
    *   **VAPID Key:** Go to *Project Settings -> Cloud Messaging -> Web Configuration* and generate a "Web Push Certificate".

### 2. Update Configuration Files

#### For Admin (Flutter)
Open `admin_flutter/lib/firebase_options.dart` and replace the placeholder values:

```dart
return const FirebaseOptions(
  apiKey: "PASTE_YOUR_API_KEY",
  authDomain: "PASTE_YOUR_PROJECT_ID.firebaseapp.com",
  projectId: "PASTE_YOUR_PROJECT_ID",
  messagingSenderId: "...",
  appId: "...",
  measurementId: "...",
);
```

> **Note:** Also open `admin_flutter/src/services/notification_service.dart` and search for "YOUR_VAPID_KEY_HERE" to paste your Web Push Certificate key.

#### For Customer (Next.js)
Open `frontend/lib/firebase.ts` and replace the config:

```typescript
const firebaseConfig = {
  apiKey: "PASTE_YOUR_API_KEY",
  // ... other keys
};
```

> **Note:** In the same file (`lib/firebase.ts`), update the `vapidKey` in the `getToken` call.

Update `frontend/public/firebase-messaging-sw.js` with the same config values to ensure background messages work.

### 3. Testing
1.  Run the Admin app (`flutter run -d chrome`).
2.  Check the browser console; you should see "FCM Token: ..." (after you accept permissions).
3.  Go to Firebase Console -> Messaging -> New Campaign -> Notifications.
4.  Send a test message to that token.
