# Setting up push notifications

When someone sends you a private message, comments on your community post, or
a new offer starts, and Wayfern is closed or in the background, your phone shows
a notification. Tapping a message alert opens that conversation; tapping a
comment alert opens the community feed; tapping an offer alert opens the
Notifications list. This works on **Android**. (iPhones need a paid Apple Developer account, so they
are not covered.)

How it fits together:

1. The app asks Firebase for an address for your phone and saves it in the
   `device_tokens` table (`PushRegistration`).
2. After you send a message or a comment, the app calls the `push-message`
   function in Supabase (`SupabaseService.sendPush` and `sendCommentPush`).
3. The function checks that you really wrote it, works out who to alert (the
   message's recipient, or the post's author, never yourself), looks up their
   phones, and asks Firebase to show a notification on each one.
4. Offers are added in the dashboard, so a database webhook calls the same
   function instead (step 5, optional).

You need to set up four things, once. Keys go only into the Supabase and
Firebase dashboards, never into Git.

## 1. Firebase project

1. Open <https://console.firebase.google.com/> and **Create a project**
   (Google Analytics can stay off).
2. Click the **Android** icon to add an app:
   - Android package name: `com.example.wayfern`
   - Click **Register app**, then **Download google-services.json**. You do not
     need to follow the remaining steps in the wizard.
3. Open **Project settings** (gear icon) > **Service accounts** > **Generate new
   private key**. This downloads a second JSON file. **It is a secret**: it can
   send notifications as your project, so never commit it or share it.

## 2. Supabase: database

Run [`supabase/push.sql`](../supabase/push.sql) in **SQL Editor > New query**.

## 3. Supabase: the function

1. **Edge Functions > Deploy a new function** (via the editor). The dashboard
   may pick a random name such as `hyper-action`. The app calls the name set
   in `_pushFunction` in `lib/data/services/supabase_service.dart`, so make
   the two match (rename the function if the dashboard lets you, or change
   that constant).
2. Paste the whole of
   [`supabase/functions/push-message/index.ts`](../supabase/functions/push-message/index.ts)
   and click **Deploy**.
3. **Edge Functions > Secrets** (or **Manage secrets**): add a secret named
   `FIREBASE_SERVICE_ACCOUNT`. For the value, open the service account JSON
   file from step 1.3 in a text editor and paste **everything** in it.

## 4. Tell the app which Firebase project to use

Open the `google-services.json` file from step 1.2. Copy these four values into
`supabase.env.json` (the file that is already in `.gitignore`):

| Add this key to `supabase.env.json` | It is this value in `google-services.json` |
| --- | --- |
| `FIREBASE_PROJECT_ID` | `project_info.project_id` |
| `FIREBASE_SENDER_ID` | `project_info.project_number` |
| `FIREBASE_APP_ID` | `client[0].client_info.mobilesdk_app_id` |
| `FIREBASE_API_KEY` | `client[0].api_key[0].current_key` |

Then build the Android app as usual:

```
flutter build apk --release --dart-define-from-file=supabase.env.json
```

## 5. Alerts for new offers (optional)

Offers are added in the dashboard, not from the app, so the app cannot ask for
an alert. A **database webhook** does it instead: when an offer is added or
switched on, Supabase calls the same function, and every saved phone gets an
alert ("Summer sale: 20% off everywhere"). Tapping it opens the notifications
list.

1. Deploy the latest [`push-message`](../supabase/functions/push-message/index.ts)
   again (Edge Functions > push-message > Code > paste the whole file > Deploy).
2. **Database > Webhooks > Create a new hook** (it may be under
   **Integrations > Database Webhooks**):
   - Name: `offer-alerts`
   - Table: `offers`
   - Events: **Insert** and **Update**
   - Type: **Supabase Edge Functions**, and pick `push-message`
   - Method: `POST`. Leave the headers as they are: the dashboard adds the
     key that proves the call is yours.
3. Click **Create webhook**.

Without the webhook everything else still works; offers then only appear in
the in-app Notifications list.

## Trying it

Install the app on a phone and sign in. Allow notifications when asked. From
another account (a second phone, or the web app), message that account, then
close Wayfern on the phone and wait for the notification.

Nothing happens on the web, on iPhone, or if the four `FIREBASE_` values are
missing. The app just works without alerts.
