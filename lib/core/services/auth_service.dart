// File: lib/core/services/auth_service.dart
// ─────────────────────────────────────────────────────

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../constants/supabase_constants.dart';
import '../models/user_model.dart';
import '../utils/public_code_utils.dart';

/// কাস্টম এক্সসেপশন (UI-তে l10n key দিয়ে translate হবে)
class AppException implements Exception {
  final String key;
  AppException(this.key);
  @override
  String toString() => key;
}

class AuthService {
  final SupabaseClient _client = Supabase.instance.client;

  User? get currentUser => _client.auth.currentUser;
  Session? get currentSession => _client.auth.currentSession;
  bool get isLoggedIn => currentUser != null;
  String? get currentUserId => currentUser?.id;

  Stream<AuthState> get authStateChanges => _client.auth.onAuthStateChange;

  bool get isAdminSync => _adminCached == true;

  static bool? _adminCached;

  static Future<void> refreshAdminFlag(bool value) async {
    _adminCached = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_admin_cached', value);
  }

  static Future<void> loadAdminFlag() async {
    final prefs = await SharedPreferences.getInstance();
    _adminCached = prefs.getBool('is_admin_cached') ?? false;
  }

  static Future<void> clearAdminFlag() async {
    _adminCached = false;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('is_admin_cached');
  }

  // ---------------- Auth ----------------

  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? fullName,
    String? referredByCode,
  }) async {
    final code = referredByCode?.trim().toUpperCase();
    final res = await _client.auth.signUp(
      email: email.trim(),
      password: password,
      data: {
        if (fullName != null && fullName.trim().isNotEmpty)
          'full_name': fullName.trim(),
        if (code != null && code.isNotEmpty) 'referred_by_code': code,
      },
    );

    // Referral: link new user to referrer by invite_code
    if (code != null && code.isNotEmpty && res.user != null) {
      try {
        final referrer = await _client
            .from(SupabaseConstants.profiles)
            .select('id')
            .eq('invite_code', code)
            .maybeSingle();

        if (referrer != null && referrer['id'] != res.user!.id) {
          await _client.from('referrals').insert({
            'referrer_id': referrer['id'],
            'referred_id': res.user!.id,
          });
          await _client.from(SupabaseConstants.profiles).update({
            'referred_by': referrer['id'],
          }).eq('id', res.user!.id);
        }
      } catch (e) {
        debugPrint('REFERRAL_PROCESS_FAILED: $e');
      }
    }

    return res;
  }

  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final res = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password,
    );
    await refreshAdminFlag(false);
    try {
      await ensureMyInviteCode();
    } catch (e) {
      debugPrint('ENSURE_INVITE_CODE_FAILED: $e');
    }
    return res;
  }

  Future<void> setPassword(String newPassword) async {
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> sendPasswordResetOtp(String email) async {
    await _client.auth.resetPasswordForEmail(email.trim());
  }

  Future<void> resetPasswordWithOtp({
    required String email,
    required String token,
    required String newPassword,
  }) async {
    final res = await _client.auth.verifyOTP(
      email: email.trim(),
      token: token.trim(),
      type: OtpType.recovery,
    );
    if (res.user == null && res.session == null) {
      throw AppException('invalidOtp');
    }
    await _client.auth.updateUser(UserAttributes(password: newPassword));
  }

  Future<void> signOut() async {
    await clearAdminFlag();
    await _client.auth.signOut();
  }

  // ---------------- Profile ----------------

  Future<UserModel?> getMyProfile() async {
    final uid = currentUser?.id;
    if (uid == null) return null;
    return getProfile(uid);
  }

  Future<UserModel?> getProfile(String userId) async {
    final data = await _client
        .from(SupabaseConstants.profiles)
        .select()
        .eq('id', userId)
        .maybeSingle();
    if (data == null) return null;
    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<UserModel> updateProfile({
    String? fullName,
    String? nickname,
    String? bio,
    String? avatarUrl,
    bool? profileSetupDone,
  }) async {
    final uid = currentUser?.id;
    if (uid == null) throw AppException('notLoggedIn');

    final map = <String, dynamic>{
      'updated_at': DateTime.now().toIso8601String(),
    };
    if (fullName != null) map['full_name'] = fullName.trim();
    if (nickname != null) map['nickname'] = nickname.trim();
    if (bio != null) map['bio'] = bio.trim();
    if (avatarUrl != null) map['avatar_url'] = avatarUrl;
    if (profileSetupDone != null) map['profile_setup_done'] = profileSetupDone;

    final data = await _client
        .from(SupabaseConstants.profiles)
        .update(map)
        .eq('id', uid)
        .select()
        .single();

    if (profileSetupDone == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('profile_setup_done', true);
    }

    return UserModel.fromJson(Map<String, dynamic>.from(data));
  }

  Future<void> markProfileSetupDone() async {
    final uid = currentUser?.id;
    if (uid == null) return;
    await _client.from(SupabaseConstants.profiles).update({
      'profile_setup_done': true,
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', uid);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('profile_setup_done', true);
  }

  Future<bool> needsProfileSetup() async {
    final p = await getMyProfile();
    if (p == null) return true;
    return !p.profileSetupDone;
  }

  Future<String?> ensureMyInviteCode() async {
    final uid = currentUser?.id;
    if (uid == null) return null;

    final row = await _client
        .from(SupabaseConstants.profiles)
        .select('invite_code')
        .eq('id', uid)
        .maybeSingle();

    final existing = (row?['invite_code'] as String?)?.trim();
    if (existing != null && existing.isNotEmpty) return existing;

    for (var i = 0; i < 3; i++) {
      final code = PublicCodeUtils.generateInvite();
      try {
        final updated = await _client
            .from(SupabaseConstants.profiles)
            .update({
              'invite_code': code,
              'updated_at': DateTime.now().toIso8601String(),
            })
            .eq('id', uid)
            .select('invite_code')
            .maybeSingle();
        final saved = (updated?['invite_code'] as String?)?.trim();
        if (saved != null && saved.isNotEmpty) return saved;
      } catch (e) {
        debugPrint('INVITE_CODE_COLLISION_RETRY: $e');
      }
    }
    return null;
  }

  Future<void> scheduleAccountDeletion() async {
    final uid = currentUser?.id;
    if (uid == null) throw AppException('notLoggedIn');
    final deleteAt = DateTime.now().add(const Duration(days: 7)).toUtc();
    await _client.from(SupabaseConstants.profiles).update({
      'deletion_scheduled_at': deleteAt.toIso8601String(),
      'updated_at': DateTime.now().toIso8601String(),
    }).eq('id', uid);
  }

  Future<void> cancelAccountDeletion() async {
    final uid = currentUser?.id;
    if (uid == null) return;
    try {
      await _client.from(SupabaseConstants.profiles).update({
        'deletion_scheduled_at': null,
        'updated_at': DateTime.now().toIso8601String(),
      }).eq('id', uid);
    } catch (e) {
      debugPrint('CANCEL_DELETION_FAILED: $e');
    }
  }
}