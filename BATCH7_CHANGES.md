# Batch 7 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **Models (createdAt fallback)**
   - comment_model.dart
   - episode_model.dart
   - notification_model.dart
   - novel_model.dart
   - story_model.dart
   - video_model.dart
   → `DateTime.fromMillisecondsSinceEpoch(0)` → `DateTime.now()`
   (prevents "56 years ago" display)

2. **lib/core/models/user_model.dart**
   - Bangla-safe `initial` using `characters` package

3. **lib/core/widgets/empty_state.dart**
   - Now a thin wrapper around `EmptyView` (consistent UI)

4. **lib/features/profile/presentation/screens/blocked_users_screen.dart**
   - Fixed wrong AppBar title (`settings` → `blockedUsers`)
   - Uses EmptyView + proper l10n keys

5. **lib/core/localization/app_en.dart** + **app_bn.dart**
   - Added: `blockedUsers`, `noBlockedUsers`

## How to apply
1. Extract ZIP
2. Overwrite files in your project

## Status so far (Batches 1–7)
Most P0 critical bugs are fixed:
- offline remove bug
- TabController crash
- R2 cascade delete
- push notification leak
- follow count trigger (SQL)
- UNIQUE public_code (SQL)
- Edge Function path validation
- Feed tabs working
- Hardcoded Bangla cleaned in main cards
- Model date fallbacks
- Mention race + deleted comment UI

Remaining lower-priority items can continue in later batches if needed.
