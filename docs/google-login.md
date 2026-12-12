# Setting up "Continue with Google"

The app already has the button and the code. Google and Supabase need three
one-time settings, which only you can make because they belong to your own
accounts. Never put the Google **client secret** in the app or in Git: it goes
only into the Supabase dashboard.

## 1. Google Cloud (about 10 minutes)

1. Open <https://console.cloud.google.com/> and create a project (or pick one).
2. Go to **APIs & Services > OAuth consent screen** (in newer consoles it is
   called **Google Auth Platform**) and set it up:
   - App name: `Wayfern`
   - User support email and developer email: yours
   - Audience: **External**
   - While the app is in *Testing*, add your own Google address under
     **Test users**, otherwise Google refuses the sign-in.
3. Go to **Credentials > Create credentials > OAuth client ID**:
   - Application type: **Web application**
   - **Authorized redirect URIs**, add exactly:
     `https://<your-project-ref>.supabase.co/auth/v1/callback`
     (your Supabase project address with `/auth/v1/callback` on the end)
4. Click **Create** and keep the **Client ID** and **Client secret** handy.

## 2. Supabase: turn Google on

1. **Authentication > Sign In / Providers > Google**.
2. Switch it on, paste the Client ID and Client secret, and **Save**.

## 3. Supabase: allow the app's addresses

Go to **Authentication > URL Configuration > Redirect URLs** and add:

- `io.supabase.wayfern://login-callback/` (the phone app)
- The address you open the web app on while developing, for example
  `http://localhost:8123`

Then try it: open the login screen and tap **Continue with Google**.

## How it works (for learning)

1. The button calls `signInWithOAuth` (see `SupabaseService.signInWithGoogle`).
   The browser opens Google's page.
2. Google sends the user to Supabase, and Supabase sends them back to the app:
   to the same web address on the web, or through the `io.supabase.wayfern`
   link on a phone. That link is registered in
   `android/app/src/main/AndroidManifest.xml` and `ios/Runner/Info.plist`.
3. `supabase_flutter` reads the link and stores the session. The app hears
   about it through `SupabaseService.userChanges`, which
   `AuthRepositorySupabase` listens to, and the account appears.
