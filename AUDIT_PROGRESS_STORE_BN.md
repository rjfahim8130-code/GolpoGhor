# অডিট রিপোর্ট — Progress / Offline Recent / Store

তারিখ: 2026-12-23

## ✅ বিল্ড
Flutter CI release APK সফল (ইউজার নিশ্চিত)।

## 🔧 এই প্যাচে ঠিক করা

### রিডিং প্রোগ্রেস (%)
**সমস্যা:** স্ক্রল করলে UI তে % দেখাত, কিন্তু হিস্টরিতে প্রায়ই 0% থেকে যেত (শুধু লোডে একবার save)।

**সমাধান:**
- স্ক্রলে ডিবাউন্সড `updateProgress` (≈600ms)
- `dispose`-এ ফোর্স সেভ
- আগের progress থেকে স্ক্রল পজিশন রিস্টোর
- progress সবসময় 0.0–1.0 ক্ল্যাম্প
- `progressPercent` গেটার (কার্ডে নিখুঁত %)

ফাইল:
- `lib/core/services/reading_history_service.dart`
- `lib/features/reader/presentation/screens/reader_screen.dart`
- `lib/features/offline/presentation/screens/offline_reader_screen.dart`
- `continue_reading_card.dart` / `reading_history_screen.dart` (percent display)

### অফলাইন স্ক্রিনে Recent
- ডাউনলোড করা কনটেন্টের সাথে মিল রেখে Recent লিস্ট
- প্রোগ্রেস বার + % + অফলাইন রিডারে ট্যাপ

ফাইল: `offline_downloads_screen.dart`

## 📦 স্টোর রেডিনেস

| আইটেম | স্ট্যাটাস |
|--------|-----------|
| Release CI / সাইনড APK পাথ | ✅ (keystore Secrets সেট থাকলে) |
| applicationId `com.golpoghor.golpoghor` | ✅ |
| version 1.0.1+2 | ✅ |
| Privacy / Terms URL (GitHub Pages) | ✅ |
| স্টোর স্ক্রিনশট assets | ✅ `assets/store_listing/` |
| Monetization / Ads | ❌ নেই (চাহিদা অনুযায়ী) |
| Galaxy/Play অ্যাকাউন্ট + content rating | ⏳ অ্যাকাউন্ট সাইড |
| AAB (Play পছন্দ) | ⏳ চাইলে `flutter build appbundle` |

**উপসংহার:** টেকনিক্যালি স্টোর আপলোডের জন্য প্রস্তুত — বাকি শুধু স্টোর অ্যাকাউন্ট, লিস্টিং টেক্সট, content rating।

## ডুপ্লিকেট / অসম্পূর্ণ
- আলাদা Popular/Trending/Discover স্ক্রিন রিপোতে নেই (হোম ট্যাবে ফিল্টার) ✅
- Reader progress এখন সম্পূর্ণ লুপ ✅
