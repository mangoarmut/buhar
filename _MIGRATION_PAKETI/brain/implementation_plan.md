# Advanced Notification System Implementation Plan

## Goal Description
Enhance the notification system in the Admin Flutter App and Backend to support a "Notification Center" (persistent inbox), audible alerts, visual cues (badges/animations), and user-controlled settings. This transforms the system from ephemeral "Push" only to a complete "Logging & Alerting" suite.

## User Review Required
> [!IMPORTANT]
> This requires a new table `in_app_notifications` to store notification history.
> The Flutter app will need new dependencies: `audioplayers` (for sound) and `shared_preferences` (for settings persistence).

## Proposed Changes

### Database (Supabase)
#### [NEW] `migration_in_app_notifications.sql`
- Create `in_app_notifications` table:
    - `id` (uuid)
    - `user_id` (uuid, FK to profiles)
    - `store_id` (uuid, FK to stores - optional)
    - `title` (text)
    - `body` (text)
    - `type` (text: 'order', 'stock', 'system', 'message')
    - `is_read` (boolean, default false)
    - `data` (jsonb, for deep linking)
    - `created_at` (timestamp)
- Enable RLS policies (Users see their own, Admins/Store Owners see their stores').

### Backend (Edge Function)
#### [MODIFY] `supabase/functions/notify-users/index.ts`
- Update logic to **INSERT** a row into `in_app_notifications` *before* or *simultaneously* with sending FCM.
- Support `store_id` logic to insert rows for *multiple* admins (loop through the admin list we identified earlier).

### Admin App (Flutter)
#### [MODIFY] `pubspec.yaml`
- Add `audioplayers`
- Add `shared_preferences` (if not present)

#### [NEW] `lib/src/providers/notification_provider.dart`
- Manage `unreadCount`.
- Fetch notifications from Supabase (`in_app_notifications`).
- Handle "Mark as Read".
- Load/Save settings (sound enabled/disabled).

#### [MODIFY] `lib/src/services/notification_service.dart`
- Play sound on foreground message (if enabled).
- Trigger Provider update on new message.

#### [NEW] `lib/src/screens/notification_center_screen.dart`
- List capabilities (Infinite scroll or last 50).
- "Mark all as read" button.
- Click to navigate (Deep link logic).

#### [MODIFY] `lib/src/widgets/app_bar_bell.dart` (or equivalent)
- Add `Badge` widget.
- Add "Shake" animation if `unreadCount` increases.

## Verification Plan

### Automated Tests
- [x] Verify `in_app_notifications` table creation via SQL Editor.
- [x] Verify Edge Function inserts rows when creating an order.

### Manual Verification
1.  **Flow:** Create a new order as Customer.
2.  **Admin Check:**
    -   [x] Bell icon should show badge/animate.
    -   [x] Sound should play (beep).
    -   [x] Clicking bell goes to Notification Center.
    -   [x] New order appears in list.
    -   [x] Clicking item goes to Order Detail.
