# Batch 2 – Fully Replaced Files

## Files fully replaced in this ZIP:

1. **lib/core/services/push_notification_service.dart**
   - Added StreamSubscription management
   - Cancel on logout / re-subscribe on login
   - Prevents memory leak and wrong-user notifications
   - Tracks last shown ID to avoid duplicates

2. **lib/features/profile/presentation/screens/profile_screen.dart**
   - Fixed TabController crash when video feature is OFF
   - Dynamically recreates TabController (length 2 or 3)
   - Starts with length 2 (safe default)

3. **lib/core/services/story_service.dart**
   - deleteStory now cascades R2 media (cover + content_blocks images)

4. **lib/core/services/novel_service.dart**
   - deleteNovel now cascades R2 media (all episode images + novel cover)

5. **lib/core/services/video_service.dart**
   - deleteVideo now cascades R2 media (video file + thumbnail)

## How to apply
1. Extract ZIP
2. Overwrite the files in your project with the same paths
3. `flutter pub get` (if needed)
4. Test delete flows and profile screen with video feature on/off

## Next Batch (Batch 3) planned:
- home_feed_screen.dart + video_feed_screen.dart (real tab filters)
- reader_screen.dart (offline episode key + shared reader settings)
- comment_service.dart + comment_section.dart (mention fixes)
- story_card / novel_card / episode_card (hardcoded Bangla → l10n)
- create-upload-url path validation
