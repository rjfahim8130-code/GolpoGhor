# Android প্যাক — কীভাবে লাগাবেন

## ১. এই জিপ থেকে
- `android/` → প্রজেক্ট রুটে কপি (আগের android থাকলে ব্যাকআপ)
- `scripts/` → রুটে কপি
- `.github/workflows/flutter-ci-signed.yml.example` → ধাপগুলো আপনার `flutter-ci.yml`-এ মার্জ

## ২. গুরুত্বপূর্ণ সত্য
সম্পূর্ণ `gradle-wrapper.jar` ও mipmap আইকন সাধারণত **`flutter create`** দিয়ে আসে।  
লোকালে একবার (PC বা GitHub Codespace):

```bash
flutter create . --project-name golpoghor --org com.golpoghor --platforms=android
```

অথবা শুধু CI-তেই `flutter create` চালু রাখুন (আগের ওয়ার্কফ্লো)।  
এই প্যাকের `build.gradle.kts` **সাইনিং রেডি** — create-এর পর সাইনিং ব্লক ধরে রাখুন।

## ৩. প্যাকেজ আইডি
`com.golpoghor.golpoghor` — স্টোরে একবার সেট করলে পরে বদলাবেন না।

## ৪. আইকন
`dart run flutter_launcher_icons` চালালে mipmap তৈরি হয়।
