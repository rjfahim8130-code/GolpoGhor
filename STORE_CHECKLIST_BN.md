# Galaxy Store / Play Store চেকলিস্ট

## স্ক্রিনশট (এই রিপোতে)
`assets/store_listing/`
- 01_splash.jpg
- 02_home_feed.jpg
- 03_profile.jpg
- 04_settings.jpg
- 05_drawer.jpg
- 06_novel_details.jpg
- 07_reader.jpg

এগুলো Galaxy Seller Office / Play Console-এ Phone screenshots হিসেবে আপলোড করা যাবে।

## পাবলিক URL (GitHub Pages)
Web deploy এর পর:
- অ্যাপ: https://rjfahim8130-code.github.io/GolpoGhor/
- Privacy: https://rjfahim8130-code.github.io/GolpoGhor/privacy.html
- Terms: https://rjfahim8130-code.github.io/GolpoGhor/terms.html

`web/privacy.html` ও `web/terms.html` Flutter web build-এর সাথে কপি হয়।

## APK / AAB
1. GitHub Actions → Flutter CI → `golpoghor-release-apk` আর্টিফ্যাক্ট
2. স্টোরের জন্য **upload keystore দিয়ে সাইন** করতে হবে (debug সাইন যথেষ্ট নয়)
3. Play Store: `flutter build appbundle --release` (সাইনড)
4. Galaxy Store: সাইনড APK বা AAB

## android/ ফোল্ডার
রিপোতে না থাকলে CI `flutter create` চালায়। স্থায়ী করতে লোকালে একবার:
```bash
flutter create . --project-name golpoghor --org com.golpoghor --platforms=android
git add android
```

## বাকি
- [ ] Seller / Play ডেভেলপার অ্যাকাউন্ট
- [ ] Privacy URL ফর্মে পেস্ট
- [ ] স্ক্রিনশট আপলোড
- [ ] Content rating
- [ ] সাইনড রিলিজ বিল্ড
