import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/profile.dart';

// ── Supabase client provider ──────────────────────────────────────────────────
final supabaseProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});

// ── Auth state ────────────────────────────────────────────────────────────────
final authStateProvider = StreamProvider<AuthState>((ref) {
  final supabase = ref.watch(supabaseProvider);
  return supabase.auth.onAuthStateChange;
});

final sessionProvider = Provider<Session?>((ref) {
  final authState = ref.watch(authStateProvider);
  return authState.when(
    data: (state) => state.session,
    loading: () => Supabase.instance.client.auth.currentSession,
    error: (_, __) => null,
  );
});

final currentUserProvider = Provider<User?>((ref) {
  return ref.watch(sessionProvider)?.user;
});

// ── Profile ───────────────────────────────────────────────────────────────────
final profileProvider = FutureProvider<Profile?>((ref) async {
  final user = ref.watch(currentUserProvider);
  if (user == null) return null;

  final supabase = ref.watch(supabaseProvider);
  final response = await supabase
      .from('profiles')
      .select()
      .eq('id', user.id)
      .single();

  return Profile.fromMap(response);
});

// ── Auth notifier ─────────────────────────────────────────────────────────────
class AuthNotifier extends AsyncNotifier<Profile?> {
  @override
  Future<Profile?> build() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return null;
    return _fetchProfile(user.id);
  }

  Future<Profile?> _fetchProfile(String userId) async {
    try {
      final supabase = ref.read(supabaseProvider);
      final response = await supabase
          .from('profiles')
          .select()
          .eq('id', userId)
          .single();
      return Profile.fromMap(response);
    } catch (_) {
      return null;
    }
  }

  Future<void> signIn(String email, String password) async {
    state = const AsyncLoading();
    try {
      final supabase = ref.read(supabaseProvider);
      final response = await supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );
      if (response.user != null) {
        final profile = await _fetchProfile(response.user!.id);
        state = AsyncData(profile);
      }
    } catch (e) {
      state = AsyncError(e, StackTrace.current);
      rethrow;
    }
  }

  Future<void> signOut() async {
    final supabase = ref.read(supabaseProvider);
    await supabase.auth.signOut();
    state = const AsyncData(null);
  }

  Future<void> refreshProfile() async {
    final user = Supabase.instance.client.auth.currentUser;
    if (user == null) return;
    state = AsyncData(await _fetchProfile(user.id));
  }
}

final authNotifierProvider = AsyncNotifierProvider<AuthNotifier, Profile?>(
  AuthNotifier.new,
);
