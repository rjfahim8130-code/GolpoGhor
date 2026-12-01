# Batch 9 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **lib/core/services/notification_service.dart**
   - `unreadCount()` now uses efficient `CountOption.exact` query

2. **lib/features/social/presentation/screens/comment_replies_screen.dart**
   - Parent comment `onLike` now works (was empty `() {}`)

3. **lib/core/services/search_suggestion_service.dart**
   - Case-normalize queries
   - Prune frequency map when > 100 entries
   - Prefer queries used ≥ 2 times for top suggestions

4. **lib/core/providers/session_cache_provider.dart**
   - Empty avatar string → `null` (shows initials instead of broken image)

## How to apply
1. Extract ZIP
2. Overwrite files in your project

## Status
Batches 1–9 cover virtually all high-impact items from the original guide.
Further batches would be optional polish only.
