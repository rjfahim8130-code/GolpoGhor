# Batch 3 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **lib/features/reader/presentation/screens/reader_screen.dart**
   - Fixed offline fallback key mismatch
   - Episodes now correctly look up with `ep_${id}` prefix

2. **lib/features/home/presentation/widgets/story_card.dart**
   - Removed hardcoded বাংলা "গল্প:"
   - Uses `l10n.story`
   - Fixed maxLines / overflow for expanded description

3. **lib/features/home/presentation/widgets/novel_card.dart**
   - Removed hardcoded "উপন্যাস:" and "পর্ব"
   - Uses `l10n.novel` + `l10n.episodeLabel` + `l10n.details`
   - Removed isBn ternary

4. **lib/features/home/presentation/widgets/episode_card.dart**
   - Removed hardcoded "পর্ব" and misleading "0 followers"
   - Uses `l10n.episodeLabel`

5. **lib/core/localization/app_en.dart** + **app_bn.dart**
   - Added missing key: `details` → "Details" / "বিস্তারিত"

## How to apply
1. Extract ZIP
2. Overwrite files in your project
3. `flutter pub get` (if needed)

## Next Batch (Batch 4) planned:
- home_feed_screen.dart + video_feed_screen.dart (real tab filtering)
- comment_service.dart + comment_section.dart (mention race + targetId)
- create-upload-url path validation
- More l10n keys + remaining P1 items
