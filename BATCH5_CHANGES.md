# Batch 5 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **lib/core/widgets/empty_view.dart**
   - TextButton → FilledButton (brand green, consistent UI)

2. **lib/core/widgets/error_view.dart**
   - Tries to translate raw message keys via `l10n.t()`
   - ElevatedButton → FilledButton

3. **lib/features/social/presentation/widgets/comment_section.dart**
   - Send only includes mentions still present in the text
   - MentionPicker race-condition fix (`_searchToken`)

4. **lib/features/social/presentation/widgets/comment_tile.dart**
   - Soft-deleted comments show localized "[Comment deleted]"
   - Hardcoded "mention" → `l10n.t('mentioned')`

5. **lib/core/localization/app_en.dart** + **app_bn.dart**
   - Added: `commentDeleted`, `mentioned`

## How to apply
1. Extract ZIP
2. Overwrite files in your project

## Next Batch (Batch 6) planned:
- home_feed_screen + video_feed_screen (tab filters)
- empty_state merge / cleanup
- More remaining P1 items
