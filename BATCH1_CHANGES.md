# Batch 1 – Fully Replaced Files (according to guide)

## Files fully replaced / fixed in this ZIP:

1. **.github/workflows/flutter-ci.yml**
   - Gradle pin: 9.5.0 → **8.10.2**

2. **lib/core/services/follow_service.dart**
   - Removed client-side `_adjustCounts()` completely
   - Counts now handled by DB trigger (04_rls_and_triggers.sql)
   - Added proper try/catch + AppException('followFailed')

3. **lib/core/services/offline_service.dart**
   - Fixed inverted logic in `remove()`:
     `if (await f.exists()) await f.delete();`

4. **lib/core/widgets/cached_avatar.dart**
   - Added `characters` package support
   - Bangla conjuncts (ক্ষ, ত্র...) no longer break
   - Dark-mode aware background tint

5. **pubspec.yaml**
   - SDK: `>=3.19.0 <4.0.0`
   - adaptive_icon_background: `#159447`
   - Added `characters: ^1.3.0`

6. **analysis_options.yaml**
   - Enabled `use_build_context_synchronously: true`
   - Enabled `unawaited_futures: true`

7. **supabase/sql/03_unique_codes.sql** (NEW)
   - UNIQUE indexes on public_code + invite_code
   - Backfill script

8. **supabase/sql/04_rls_and_triggers.sql** (NEW)
   - comments UPDATE policy
   - Proper notifications RLS
   - follows count trigger

## How to apply
1. Extract this ZIP
2. Copy the files into your project root (overwrite)
3. Run in Supabase SQL Editor:
   - 03_unique_codes.sql
   - 04_rls_and_triggers.sql
4. `flutter pub get`

## Next Batch (Batch 2) will include:
- profile_screen.dart (TabController crash)
- home_feed_screen.dart + video_feed_screen.dart (tab filters)
- push_notification_service.dart (subscription leak)
- reader_screen.dart (offline key)
- story_service / novel_service / video_service (R2 cascade)
- comment_service + comment_section (mention fixes)
- story_card / novel_card / episode_card (hardcoded Bangla)
