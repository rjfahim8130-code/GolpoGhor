# Batch 4 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **supabase/functions/create-upload-url/index.ts**
   - Clean path validation
   - Folder whitelist (stories/ novels/ episodes/ videos/ avatars/ covers/)
   - Content-Type whitelist
   - Clear 400/403 errors

2. **supabase/functions/delete-object/index.ts**
   - Same folder whitelist
   - Path traversal protection

3. **lib/core/services/bookmark_service.dart**
   - DRY `_toggle()` helper for story/novel/episode
   - `getTotalBookmarkCount` / story / novel counts now use `CountOption.exact`

4. **lib/core/services/comment_service.dart**
   - Mention notification now targets the comment itself (`targetType: 'comment'`)
   - `_refreshCount` uses efficient count queries instead of fetching all IDs

## How to apply
1. Extract ZIP
2. Overwrite files in your project
3. **Redeploy Edge Functions**:
   ```bash
   supabase functions deploy create-upload-url
   supabase functions deploy delete-object
   ```

## Next Batch (Batch 5) planned:
- home_feed_screen.dart + video_feed_screen.dart (real tab filters)
- comment_section.dart (mention race + send filter)
- empty_state / empty_view cleanup
- More l10n + remaining P1 items
