// File: lib/routing/route_names.dart
// ─────────────────────────────────────────────────────

abstract final class RouteNames {
  // ---------- Splash / Auth ----------
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const welcome = '/welcome';
  static const login = '/login';
  static const register = '/register';
  static const forgotPassword = '/forgot-password';
  static const profileSetup = '/profile-setup';

  // ---------- Main ----------
  static const home = '/home';
  static const discover = '/discover';
  static const inbox = '/inbox';
  static const popular = '/popular';
  static const trending = '/trending';
  static const category = '/category';
  static const search = '/search';
  static const notifications = '/notifications';

  // ---------- Reader ----------
  static const story = '/story';
  static const novel = '/novel';
  static const episode = '/episode';

  // ---------- Write ----------
  static const writeStory = '/write/story';
  static const writeNovel = '/write/novel';
  static const addEpisode = '/write/episode';
  static const editEpisode = '/edit-episode';
  static const drafts = '/drafts';

  // ---------- Video ----------
  static const videos = '/videos';
  static const createVideo = '/create-video';
  static const videoSearch = '/video-search';

  // ---------- Author ----------
  static const author = '/author';

  // ---------- History ----------
  static const history = '/history';

  // ---------- Profile ----------
  static const profile = '/profile';
  static const user = '/user';
  static const editProfile = '/edit-profile';
  static const setPassword = '/set-password';
  static const myWorks = '/my-works';
  static const saved = '/saved';
  static const follows = '/follows';
  static const insights = '/insights';
  static const profileAnalytics = '/profile/analytics';
  static const referral = '/referral';

  // ---------- Settings sub ----------
  static const notificationSettings = '/settings/notifications';
  static const blockedUsers = '/settings/blocked';
  static const deleteAccount = '/settings/delete-account';

  // ---------- Offline ----------
  static const offline = '/offline';
  static const offlineReader = '/offline-reader';
  static const offlineNovelDetails = '/offline-novel';

  // ---------- Settings ----------
  static const settings = '/settings';

  // ---------- Admin ----------
  static const admin = '/admin';
  static const adminReports = '/admin/reports';
  static const adminReportDetail = '/admin/report-detail';
  static const adminUsers = '/admin/users';
  static const adminLinks = '/admin/links';
  static const adminAnnouncements = '/admin/announcements';

  // ---------- Legal ----------
  static const legal = '/legal';

  // ---------- 404 ----------
  static const notFound = '/not-found';
}