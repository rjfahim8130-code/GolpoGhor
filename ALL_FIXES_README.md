# GolpoGhor – All Fixes Applied

এই ZIP-এ সম্পূর্ণ প্রজেক্ট আছে, যেখানে গাইড অনুযায়ী সব গুরুত্বপূর্ণ ফিক্স অ্যাপ্লাই করা হয়েছে।

## কিভাবে ব্যবহার করবেন

1. পুরনো প্রজেক্ট ব্যাকআপ রাখুন
2. এই ZIP এক্সট্র্যাক্ট করে পুরো ফোল্ডার হিসেবে ব্যবহার করুন (বা ওভাররাইট)
3. Supabase SQL Editor-এ রান করুন:
   - `supabase/sql/03_unique_codes.sql`
   - `supabase/sql/04_rls_and_triggers.sql`
4. Edge Functions রিডিপ্লয়:
   ```bash
   supabase functions deploy create-upload-url
   supabase functions deploy delete-object
   ```
5. `flutter pub get` তারপর `flutter run`

## মূল ফিক্স তালিকা

### Critical bugs
- offline_service remove() বাগ
- profile TabController crash (video off)
- push notification subscription leak
- reader offline episode key (ep_ prefix)
- follow client-side count race → DB trigger

### Security / data
- Edge Function path + folder whitelist
- UNIQUE public_code indexes
- notifications RLS policies
- R2 cascade delete (story/novel/video/episode)

### UX / i18n
- Feed tabs (Popular/Trending/Following) আসলে ফিল্টার করে
- Hardcoded বাংলা cards → l10n
- Soft-deleted comments UI
- Mention race + filter on send
- Reaction selected highlight
- Model createdAt 1970 → now
- Bangla-safe avatar initials

### Performance
- count() queries (bookmarks, comments, notifications)
- admin flag cache
- search suggestion prune
- notification clearOld throttle

### Infra
- Gradle 8.10.2
- SDK ≥3.19 + characters package
- analysis_options stricter
- .gitignore updated

## নোট
অপ্রয়োজনীয় Batch_* ফোল্ডার/ZIP সব ডিলিট করা হয়েছে।
এই একটা ZIP-ই যথেষ্ট।
