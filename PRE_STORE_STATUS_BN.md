# Keystore বাদে স্টোর প্রস্তুতি — স্ট্যাটাস

## ✅ ঠিক আছে (এখনই)
- অ্যাপ কোড / ফিচার (lib ~144 dart)
- `android/` টেমপ্লেট + `applicationId` = `com.golpoghor.golpoghor`
- Release signing কোড (`key.properties` থাকলে সাইন)
- Manifest permissions (Internet, notifications, media)
- Privacy / Terms URL (GitHub Pages)
  - https://rjfahim8130-code.github.io/GolpoGhor/privacy.html
  - https://rjfahim8130-code.github.io/GolpoGhor/terms.html
- স্টোর স্ক্রিনশট: `assets/store_listing/`
- CI: APK build + (ঐচ্ছিক) keystore decode
- SQL 01–08, Edge functions
- version: 1.0.1+2 (`pubspec.yaml`)
- keystore ফাইল gitignore-এ বাদ

## ⏳ আপনি পরে করবেন (keystore)
1. Termux/PC-তে `upload-keystore.jks` তৈরি
2. GitHub Secrets:
   - KEYSTORE_BASE64
   - KEYSTORE_PASSWORD
   - KEY_PASSWORD
   - KEY_ALIAS=upload
3. Actions → সাইনড APK ডাউনলোড
4. Galaxy / Play অ্যাকাউন্ট + content rating + লিস্টিং

## ⚠️ মনে রাখবেন
- `android/gradle/wrapper/gradle-wrapper.jar` ও mipmap আইকন CI-তে `flutter create` / `flutter_launcher_icons` দিয়ে তৈরি হয়
- Secrets ছাড়া বিল্ড = টেস্টের জন্য debug-সাইন (স্টোরে নয়)
- Supabase SQL প্রোডে রান ও Secrets (SUPABASE_*, R2_*) সেট থাকতে হবে

## আপলোড সিকোয়েন্স (keystore এর পর)
1. সাইনড APK/AAB
2. Privacy URL ফর্মে
3. স্ক্রিনশট `assets/store_listing/`
4. Content rating
5. সাবমিট
