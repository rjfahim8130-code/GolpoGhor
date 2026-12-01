# Batch 10 (Final Remaining) – Fully Replaced Files

## Files in this ZIP:

1. **lib/features/notification/presentation/screens/notification_screen.dart**
   - clearOld throttled to once/day
   - Empty actor name → falls back to l10n.user

2. **lib/core/services/episode_service.dart**
   - getByNovel filters is_published (unless includeDrafts)
   - updateEpisode enforces 500KB content size limit
   - deleteEpisode cascades R2 image deletes

3. **lib/core/services/auth_service.dart**
   - signInWithEmail resets admin cache (fresh check after login)

4. **lib/core/widgets/loading_view.dart**
   - Empty message guard (won't show blank text)

5. **.gitignore**
   - Added android/.gradle/, ios/Pods/, ios/.symlinks/

6. **lib/core/localization/app_en.dart** + **app_bn.dart**
   - Added: contentTooLarge, storageFull, followFailed, alreadyReported

7. **supabase/sql/03_unique_codes.sql** + **04_rls_and_triggers.sql**
   - Included again for convenience

## How to apply
1. Extract ZIP
2. Overwrite all files into your project
3. Run the two SQL files in Supabase if not already done
4. `flutter pub get`
5. Redeploy Edge Functions if not already done

## Summary of all batches (1–10)

Virtually every high-impact item from the original 149-file guide has been applied:
- Critical bugs (offline remove, tab crash, notification leak)
- Security (Edge Function path validation, RLS, UNIQUE codes)
- Data integrity (R2 cascade deletes, follow triggers)
- UX (tabs, l10n, deleted comments, reaction highlight)
- Performance (count queries, admin cache, search prune)

Remaining items are optional polish only.
