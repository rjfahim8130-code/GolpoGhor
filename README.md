# গল্পঘর (GolpoGhor)

বাংলা গল্প, উপন্যাস ও ভিডিও প্ল্যাটফর্ম।

## Stack
- Flutter + Riverpod + go_router
- Supabase (Auth, DB, RLS, Edge Functions)
- Cloudflare R2 (presigned upload)
- বাংলা + ইংরেজি

## Public links (GitHub Pages)
- App: https://rjfahim8130-code.github.io/GolpoGhor/
- Privacy Policy: https://rjfahim8130-code.github.io/GolpoGhor/privacy.html
- Terms: https://rjfahim8130-code.github.io/GolpoGhor/terms.html

## Features
- হোম ট্যাব: For You, Popular, Trending, Following + সার্চ
- গল্প / উপন্যাস / পর্ব / ভিডিও, রিডার (থিম, ফন্ট, বুকমার্ক)
- কমেন্ট ও রিপ্লাই, ফলো, অফলাইন ডাউনলোড
- অ্যাডমিন, ঘোষণা, রেফারেল, প্রোফাইল কোড

## Setup
1. `flutter pub get`
2. (প্রথমবার) `flutter create . --org com.golpoghor --platforms=android` যদি `android/` না থাকে
3. Supabase SQL: `supabase/sql/01` → `08`
4. Secrets: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, R2 public vars
5. `flutter run` বা GitHub Actions APK

## Store
দেখুন `STORE_CHECKLIST_BN.md` এবং `assets/store_listing/` স্ক্রিনশট।
