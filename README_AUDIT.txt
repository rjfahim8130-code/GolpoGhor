GolpoGhor navigation & crash audit
==================================

FOLLOWERS (web works / app may not)
-----------------------------------
Route OK:
  path: /follows/:userId/:mode  → FollowListScreen
  push:  /follows/{id}/followers | following

Why app may fail while web works:
  1) Old APK without ProfileStatsCard onTap / layout fix
     → overlapping "My code" box ate taps on stats (common)
  2) Need fresh release APK after profile_layout + this patch

Fixes in this zip:
  - profile_stats_card.dart : Material+InkWell, empty id guard, safe push
  - follow_list_screen.dart : safer error handling
  - follow_service.dart     : list methods never throw (return [])
  - app_router.dart         : register /discover (was missing)

ROUTE AUDIT SUMMARY
-------------------
Registered & used: splash, auth, shell(home/inbox/videos/profile),
  popular, trending, category, search, videoSearch, notifications,
  story/:id, episode/:id, novel/:id, author/:id, history,
  write story/novel, addEpisode, editEpisode, drafts,
  createVideo, user/:id, editProfile, setPassword, myWorks, saved,
  follows/:userId/:mode, insights, profileAnalytics,
  offline, offlineReader, settings, blocked, deleteAccount,
  admin, adminUsers, legal/:type, notFound

Missing route names (no GoRoute before patch):
  /discover  → NOW registered
  /admin/reports, /admin/report-detail → still unused (no screen nav)

Install new APK (not only hot reload of old build) to verify mobile.
