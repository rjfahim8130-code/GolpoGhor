// File: lib/routing/app_router.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/services/auth_service.dart';
import '../core/widgets/main_scaffold.dart';
import '../core/widgets/not_found_screen.dart';
import '../features/admin/presentation/screens/admin_dashboard_screen.dart';
import '../features/admin/presentation/screens/admin_announcements_screen.dart';
import '../features/admin/presentation/screens/admin_links_screen.dart';
import '../features/admin/presentation/screens/admin_users_screen.dart';
import '../features/auth/presentation/screens/forgot_password_screen.dart';
import '../features/auth/presentation/screens/login_screen.dart';
import '../features/auth/presentation/screens/onboarding_screen.dart';
import '../features/auth/presentation/screens/profile_setup_screen.dart';
import '../features/auth/presentation/screens/register_screen.dart';
import '../features/auth/presentation/screens/splash_screen.dart';
import '../features/auth/presentation/screens/welcome_screen.dart';
import '../features/author/presentation/screens/author_profile_screen.dart';
import '../features/history/presentation/screens/reading_history_screen.dart';
import '../features/home/presentation/screens/category_screen.dart';
import '../features/home/presentation/screens/home_feed_screen.dart';
import '../features/home/presentation/screens/popular_screen.dart';
import '../features/home/presentation/screens/trending_screen.dart';
import '../features/legal/presentation/screens/legal_screen.dart';
import '../features/notification/presentation/screens/notification_screen.dart';
import '../features/novel/presentation/screens/novel_details_screen.dart';
import '../features/offline/presentation/screens/offline_downloads_screen.dart';
import '../features/offline/presentation/screens/offline_novel_details_screen.dart';
import '../features/offline/presentation/screens/offline_reader_screen.dart';
import '../features/profile/presentation/screens/blocked_users_screen.dart';
import '../features/profile/presentation/screens/delete_account_screen.dart';
import '../features/profile/presentation/screens/edit_profile_screen.dart';
import '../features/profile/presentation/screens/follow_list_screen.dart';
import '../features/profile/presentation/screens/insights_screen.dart';
import '../features/profile/presentation/screens/my_posts_screen.dart';
import '../features/profile/presentation/screens/notification_settings_screen.dart';
import '../features/profile/presentation/screens/profile_analytics_screen.dart';
import '../features/profile/presentation/screens/referral_screen.dart';
import '../features/profile/presentation/screens/profile_screen.dart';
import '../features/profile/presentation/screens/saved_screen.dart';
import '../features/profile/presentation/screens/set_password_screen.dart';
import '../features/profile/presentation/screens/settings_screen.dart';
import '../features/reader/presentation/screens/reader_screen.dart';
import '../features/search/presentation/screens/search_screen.dart';
import '../features/video/presentation/screens/create_video_screen.dart';
import '../features/video/presentation/screens/edit_video_screen.dart';
import '../features/video/presentation/screens/video_feed_screen.dart';
import '../features/video/presentation/screens/video_search_screen.dart';
import '../features/write/presentation/screens/add_episode_screen.dart';
import '../features/write/presentation/screens/edit_episode_screen.dart';
import '../features/write/presentation/screens/draft_list_screen.dart';
import '../features/write/presentation/screens/write_screen.dart';
import 'route_names.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());

final appRouterProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authServiceProvider);

  return GoRouter(
    initialLocation: RouteNames.splash,
    refreshListenable: _AuthRefresh(auth),
    errorBuilder: (context, state) => NotFoundScreen(
      location: state.uri.toString(),
    ),
    redirect: (context, state) {
      final loggedIn = auth.isLoggedIn;
      final loc = state.matchedLocation;

      final isAuthRoute = loc == RouteNames.welcome ||
          loc == RouteNames.login ||
          loc == RouteNames.register ||
          loc == RouteNames.forgotPassword ||
          loc == RouteNames.splash ||
          loc == RouteNames.onboarding ||
          loc == RouteNames.profileSetup;

      final isOfflineRoute = loc == RouteNames.offline ||
          loc.startsWith('${RouteNames.offlineReader}/');

      final isLegalRoute = loc.startsWith(RouteNames.legal);
      final isNotFound = loc == RouteNames.notFound;

      if (!loggedIn &&
          !isAuthRoute &&
          !isOfflineRoute &&
          !isLegalRoute &&
          !isNotFound) {
        return RouteNames.welcome;
      }

      if (loc.startsWith(RouteNames.admin)) {
        if (!loggedIn) return RouteNames.welcome;
        if (auth.isAdminSync != true) {
          return RouteNames.home;
        }
      }

      return null;
    },
    routes: [
      // AUTH ROUTES
      GoRoute(
        path: RouteNames.splash,
        builder: (_, __) => const SplashScreen(),
      ),
      GoRoute(
        path: RouteNames.onboarding,
        builder: (_, __) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.welcome,
        builder: (_, __) => const WelcomeScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (_, __) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.forgotPassword,
        builder: (_, __) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.profileSetup,
        builder: (_, __) => const ProfileSetupScreen(),
      ),

      // SHELL ROUTES
      ShellRoute(
        builder: (context, state, child) {
          return MainScaffold(
            currentRoute: state.matchedLocation,
            child: child,
          );
        },
        routes: [
          GoRoute(
            path: RouteNames.home,
            builder: (_, __) => const HomeFeedScreen(),
          ),
          GoRoute(
            path: RouteNames.inbox,
            builder: (_, __) => const NotificationScreen(),
          ),
          GoRoute(
            path: RouteNames.videos,
            builder: (_, state) {
              final focus = state.uri.queryParameters['focus'];
              return VideoFeedScreen(focusVideoId: focus);
            },
          ),
          GoRoute(
            path: RouteNames.profile,
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),

      // CONTENT
      GoRoute(
        path: RouteNames.popular,
        builder: (_, __) => const PopularScreen(),
      ),
      GoRoute(
        path: RouteNames.trending,
        builder: (_, __) => const TrendingScreen(),
      ),
      GoRoute(
        path: RouteNames.category,
        builder: (context, state) {
          final key = state.uri.queryParameters['key'] ??
              state.uri.queryParameters['name'] ??
              'grp_other';
          return CategoryScreen(categoryKey: key);
        },
      ),
      GoRoute(
        path: RouteNames.search,
        builder: (_, __) => const SearchScreen(),
      ),
      GoRoute(
        path: RouteNames.videoSearch,
        builder: (_, __) => const VideoSearchScreen(),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (_, __) => const NotificationScreen(),
      ),
      GoRoute(
        path: '${RouteNames.story}/:id',
        builder: (_, state) => ReaderScreen(
          kind: ReaderKind.story,
          id: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '${RouteNames.episode}/:id',
        builder: (_, state) => ReaderScreen(
          kind: ReaderKind.episode,
          id: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '${RouteNames.novel}/:id',
        builder: (_, state) => NovelDetailsScreen(
          novelId: state.pathParameters['id']!,
        ),
      ),

      // AUTHOR & HISTORY
      GoRoute(
        path: '${RouteNames.author}/:id',
        builder: (_, state) => AuthorProfileScreen(
          userId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: RouteNames.history,
        builder: (_, __) => const ReadingHistoryScreen(),
      ),

      // WRITE
      GoRoute(
        path: RouteNames.writeStory,
        builder: (_, __) => const WriteScreen(kind: WriteKind.story),
      ),
      GoRoute(
        path: '${RouteNames.writeStory}/:id',
        builder: (_, state) => WriteScreen(
          kind: WriteKind.story,
          editId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: RouteNames.writeNovel,
        builder: (_, __) => const WriteScreen(kind: WriteKind.novel),
      ),
      GoRoute(
        path: '${RouteNames.writeNovel}/:id',
        builder: (_, state) => WriteScreen(
          kind: WriteKind.novel,
          editId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: '${RouteNames.addEpisode}/:novelId',
        builder: (_, state) => AddEpisodeScreen(
          novelId: state.pathParameters['novelId']!,
        ),
      ),
      GoRoute(
        path: '${RouteNames.editEpisode}/:id',
        builder: (_, state) => EditEpisodeScreen(
          episodeId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: RouteNames.drafts,
        builder: (_, __) => const DraftListScreen(),
      ),

      // VIDEO
      GoRoute(
        path: RouteNames.createVideo,
        builder: (_, __) => const CreateVideoScreen(),
      ),
      GoRoute(
        path: '${RouteNames.createVideo}/:id',
        builder: (_, state) => EditVideoScreen(
          videoId: state.pathParameters['id']!,
        ),
      ),

      // PROFILE & USER
      GoRoute(
        path: '${RouteNames.user}/:id',
        builder: (_, state) => ProfileScreen(
          userId: state.pathParameters['id']!,
        ),
      ),
      GoRoute(
        path: RouteNames.editProfile,
        builder: (_, __) => const EditProfileScreen(),
      ),
      GoRoute(
        path: RouteNames.setPassword,
        builder: (_, __) => const SetPasswordScreen(),
      ),
      GoRoute(
        path: RouteNames.myWorks,
        builder: (_, __) => const MyPostsScreen(),
      ),
      GoRoute(
        path: RouteNames.saved,
        builder: (_, __) => const SavedScreen(),
      ),
      GoRoute(
        path: '${RouteNames.follows}/:userId/:mode',
        builder: (_, state) {
          final uid = state.pathParameters['userId']!;
          final mode = state.pathParameters['mode'] ?? 'followers';
          return FollowListScreen(userId: uid, mode: mode);
        },
      ),
      GoRoute(
        path: RouteNames.insights,
        builder: (_, __) => const InsightsScreen(),
      ),
      GoRoute(
        path: RouteNames.profileAnalytics,
        builder: (_, __) => const ProfileAnalyticsScreen(),
      ),
      GoRoute(
        path: RouteNames.referral,
        builder: (_, __) => const ReferralScreen(),
      ),

      // OFFLINE
      GoRoute(
        path: RouteNames.offline,
        builder: (_, __) => const OfflineDownloadsScreen(),
      ),
      GoRoute(
        path: '${RouteNames.offlineReader}/:id',
        builder: (_, state) => OfflineReaderScreen(
          itemId: state.pathParameters['id']!,
          novelId: state.uri.queryParameters['novelId'],
        ),
      ),
      GoRoute(
        path: '${RouteNames.offlineNovelDetails}/:id',
        builder: (_, state) => OfflineNovelDetailsScreen(
          novelId: state.pathParameters['id']!,
        ),
      ),

      // SETTINGS
      GoRoute(
        path: RouteNames.settings,
        builder: (_, __) => const SettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.notificationSettings,
        builder: (_, __) => const NotificationSettingsScreen(),
      ),
      GoRoute(
        path: RouteNames.blockedUsers,
        builder: (_, __) => const BlockedUsersScreen(),
      ),
      GoRoute(
        path: RouteNames.deleteAccount,
        builder: (_, __) => const DeleteAccountScreen(),
      ),

      // ADMIN
      GoRoute(
        path: RouteNames.admin,
        builder: (_, __) => const AdminDashboardScreen(),
      ),
      GoRoute(
        path: RouteNames.adminUsers,
        builder: (_, __) => const AdminUsersScreen(),
      ),
      GoRoute(
        path: RouteNames.adminLinks,
        builder: (_, __) => const AdminLinksScreen(),
      ),
      GoRoute(
        path: RouteNames.adminAnnouncements,
        builder: (_, __) => const AdminAnnouncementsScreen(),
      ),

      // LEGAL
      GoRoute(
        path: '${RouteNames.legal}/:type',
        builder: (_, state) => LegalScreen(
          type: state.pathParameters['type'] ?? 'terms',
        ),
      ),

      // 404
      GoRoute(
        path: RouteNames.notFound,
        builder: (context, state) => NotFoundScreen(
          location: state.uri.toString(),
        ),
      ),
    ],
  );
});

class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(AuthService auth) {
    auth.authStateChanges.listen((_) => notifyListeners());
  }
}