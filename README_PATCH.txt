GolpoGhor — Episode Cover + Add Image + Episode Count patch
============================================================

ফাইলগুলো প্রজেক্ট রুটে মিলিয়ে কপি করুন:

1. lib/core/services/episode_service.dart
   → content_blocks থেকে প্রথম image → cover_url (EpisodeCard কভার)

2. lib/features/write/presentation/screens/add_episode_screen.dart
   → লেখার জায়গায় স্পষ্ট "ছবি যোগ করুন" বাটন
   → যেকোনো অবস্থানে image block যোগ করা যায়

3. supabase/sql/06_episode_count_trigger.sql
   → Supabase SQL Editor-এ রান করুন
   → episode INSERT/DELETE-এ novels.episode_count অটো আপডেট

Hot Restart / rebuild করুন।
