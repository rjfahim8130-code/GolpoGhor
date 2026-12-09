GolpoGhor — authorFollowerCount fix (Analyze error)
====================================================

Error fixed:
  getter 'authorFollowerCount' isn't defined for type 'EpisodeModel'

Files:
1. lib/core/models/episode_model.dart
   → authorFollowerCount field + fromJson / toJson / copyWith

2. lib/core/services/episode_service.dart
   → profiles select includes follower_count
   → maps author_follower_count
   → content_blocks first image → cover_url

3–5. story/novel/video services
   → same follower_count select + map (cards show real counts)

Replace into project root paths, then push / rebuild.
