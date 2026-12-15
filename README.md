# গল্পঘর (GolpoGhor)

বাংলা গল্প, উপন্যাস ও ভিডিও প্ল্যাটফর্ম।

## Stack
- Flutter + Riverpod + go_router
- Supabase (Auth, DB, RLS, Edge Functions, Realtime)
- Cloudflare R2 (মিডিয়া — presigned URL; ক্লায়েন্টে R2 secret নেই)
- বাংলা + ইংরেজি

## Features
- Auth (email), প্রোফাইল, ফলো/ব্লক
- হোম ফিড ট্যাব: For You, Popular, Trending, Following + সার্চ
- গল্প / উপন্যাস (পর্ব) / ভিডিও
- রিডার: ফন্ট সাইজ, light/sepia/dark, ওয়াটারমার্ক, বুকমার্ক
- কমেন্ট + রিপ্লাই স্ক্রিন
- অফলাইন ডাউনলোড (গল্প + উপন্যাস পর্ব স্মার্ট মার্জ)
- অ্যাডমিন: ইউজার, রিপোর্ট, ডাইনামিক লিংক, ঘোষণা
- রেফারেল / প্রোফাইল কোড
- নোটিফিকেশন, সেভড, হিস্ট্রি, ড্রাফট

## Architecture
```
lib/
  core/        # models, services, theme, localization, widgets
  features/    # feature screens
  routing/     # go_router
  app.dart, main.dart
```

## Setup
1. `flutter pub get`
2. Secrets: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, R2 public config
3. Supabase SQL: `supabase/sql/01` → `08` ক্রমে
4. Edge Functions: `create-upload-url`, `delete-object`
5. `flutter run` বা GitHub Actions (APK / Web)

## Notes
- Popular / Trending / Following শুধু হোম ট্যাব ফিল্টার (আলাদা রুট নেই)
- `category_screen` ক্যাটাগরি ব্রাউজের জন্য
