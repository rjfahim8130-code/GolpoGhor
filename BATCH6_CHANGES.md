# Batch 6 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **lib/core/services/video_service.dart**
   - `getFeed` now accepts `tab` parameter:
     - `foryou` → created_at desc
     - `popular` → reaction_count desc
     - `trending` → view_count desc
     - `following` → only authors the user follows

2. **lib/features/video/presentation/screens/video_feed_screen.dart**
   - Tabs now actually filter data (calls getFeed with tab)
   - Switching tab reloads the feed

3. **lib/features/home/presentation/screens/home_feed_screen.dart**
   - Tabs now load different data:
     - For You → mixed recent feed
     - Popular → getPopular (stories + novels)
     - Trending → getTrending (stories + novels)
     - Following → regular feed (can be enhanced later)
   - "See More" → `l10n.viewAll`

## How to apply
1. Extract ZIP
2. Overwrite files in your project
3. Test tab switching on Home and Videos screens

## Next Batch (Batch 7) planned:
- Remaining model createdAt fallbacks (1970 → now)
- empty_state cleanup
- More l10n keys + small UX fixes
