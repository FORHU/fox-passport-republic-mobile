# Invitation links that open the app (mobile#603)

Invitation emails link to the web app: `${FRONTEND_URL}/invite/<token>`
(API `invitation.service.ts`). The app shows the same invitation at
`/invite/:token`, signed in or not (`app_routes.dart`).

## Works now

- **The web page's "Open in the app" button** opens
  `foxpassport://app/invite/<token>` (web `InvitationPageClient.tsx`).
  - Android takes it (`AndroidManifest.xml`, `/invite` filter).
  - iOS takes it from mobile#603's change: `foxpassport` is registered in
    `ios/Runner/Info.plist` (`CFBundleURLTypes`). Before, the button did
    nothing on an iPhone.
- Flutter's deep linking passes the path, `/invite/<token>`, to go_router,
  which opens the invitation.

## Still blocked, and what each step needs

Opening the **email's https link** straight in the app needs the web domain
to vouch for the app. None of this can be done until the items in brackets
are known.

1. **Production web domain** [decision]. Call it `HOST` below.
2. **Android App Links** [`HOST`, the Play signing key's SHA-256 from Play
   Console, App signing].
   - Publish `https://HOST/.well-known/assetlinks.json`:

     ```json
     [{
       "relation": ["delegate_permission/common.handle_all_urls"],
       "target": {
         "namespace": "android_app",
         "package_name": "com.forhu.foxpassport",
         "sha256_cert_fingerprints": ["<SHA-256>"]
       }
     }]
     ```

   - Add to `MainActivity` in `AndroidManifest.xml`, beside the
     `foxpassport` filter:

     ```xml
     <intent-filter android:autoVerify="true">
         <action android:name="android.intent.action.VIEW" />
         <category android:name="android.intent.category.DEFAULT" />
         <category android:name="android.intent.category.BROWSABLE" />
         <data android:scheme="https" android:host="HOST"
             android:pathPrefix="/invite/" />
     </intent-filter>
     ```

3. **iOS Universal Links** [`HOST`, the Apple Team ID, a Mac with Xcode].
   - Publish `https://HOST/.well-known/apple-app-site-association`
     (no extension, `application/json`):

     ```json
     {
       "applinks": {
         "details": [{
           "appIDs": ["<TEAM_ID>.com.foxpassport.app"],
           "components": [{ "/": "/invite/*" }]
         }]
       }
     }
     ```

   - In Xcode, Runner, Signing & Capabilities: add Associated Domains with
     `applinks:HOST`. This creates `Runner.entitlements`.
4. **Check on a phone** that an invitation email's link opens the app when
   it is installed, and the web page when it is not.

Only `/invite/` is claimed, so the web app's other pages, and the sign-in
callback (`foxpassport://app/auth/...`), are not affected.
