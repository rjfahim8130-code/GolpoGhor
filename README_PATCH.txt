Fix: video_service.dart broken _selectWithAuthor string
========================================================

Cause: single-quoted select string was split across lines without
proper quotes → Dart treated full_name, avatar_url as identifiers.

Replace:
  lib/core/services/video_service.dart

Correct select:
  '*, profiles:author_id (full_name, nickname, avatar_url, follower_count)'
