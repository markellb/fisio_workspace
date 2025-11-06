import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/auth_config.dart';

abstract class IAuthRepository {
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  });
  
  Future<User?> signInWithGoogle();
  
  Future<User?> signInWithApple();
  
  Future<void> signOut();
  
  Future<User?> signUp({
    required String email,
    required String password,
  });
  
  Future<bool> isEmailVerified();
  
  Future<void> resendVerificationEmail();
  
  Stream<AuthState> get authStateChanges;
}

class AuthRepository implements IAuthRepository {
  final SupabaseClient _supabaseClient;
  final AuthConfig _config;
  
  AuthRepository(this._supabaseClient, this._config);
  
  @override
  Future<User?> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signInWithPassword(
        email: email,
        password: password,
      );
      return response.user;
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<User?> signInWithGoogle() async {
    try {
      await _supabaseClient.auth.signInWithOAuth(
        OAuthProvider.google,
        redirectTo: _config.oauthRedirectUrl,
      );
      return _supabaseClient.auth.currentUser;
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<User?> signInWithApple() async {
    try {
      await _supabaseClient.auth.signInWithOAuth(
        OAuthProvider.apple,
        redirectTo: _config.oauthRedirectUrl,
      );
      return _supabaseClient.auth.currentUser;
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<void> signOut() async {
    try {
      await _supabaseClient.auth.signOut();
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<User?> signUp({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabaseClient.auth.signUp(
        email: email,
        password: password,
        emailRedirectTo: _config.emailRedirectUrl,
        data: {
          'email_confirmed': false,
        },
      );
      
      if (response.user != null) {
        // Enviar email de verificación
        await _supabaseClient.auth.resend(
          type: OtpType.signup,
          email: email,
        );
      }
      
      return response.user;
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<bool> isEmailVerified() async {
    try {
      final user = _supabaseClient.auth.currentUser;
      if (user == null) return false;
      
      final response = await _supabaseClient.auth.getUser();
      return response.user?.emailConfirmedAt != null;
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Future<void> resendVerificationEmail() async {
    try {
      final user = _supabaseClient.auth.currentUser;
      if (user == null) throw Exception('No user logged in');
      
      await _supabaseClient.auth.resend(
        type: OtpType.signup,
        email: user.email!,
      );
    } catch (e) {
      rethrow;
    }
  }
  
  @override
  Stream<AuthState> get authStateChanges => 
      _supabaseClient.auth.onAuthStateChange;
}

