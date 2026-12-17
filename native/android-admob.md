# Android (later)

1. `npx cap add android`
2. In `android/app/src/main/AndroidManifest.xml`, inside `<application>`:
   `<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="@string/admob_app_id"/>`
3. In `android/app/src/main/res/values/strings.xml`:
   `<string name="admob_app_id">ca-app-pub-3940256099942544~3347511713</string>` (Google's test id; replace with yours)
4. New personal Google Play accounts: 12+ testers in a closed test for 14 days in a row before production.
