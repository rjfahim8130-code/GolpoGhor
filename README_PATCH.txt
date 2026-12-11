Profile screen layout fix (no overlap)
======================================

Problem: fixed height Stack (height: 220) caused My code / stats / tabs
and Unfollow button to overlap.

Fix: only cover+avatar in Stack; rest in normal Column order:
  avatar → name → bio → stats → follow/unfollow → invite code → tabs

Replace:
  lib/features/profile/presentation/screens/profile_screen.dart
