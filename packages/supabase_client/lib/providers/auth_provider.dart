import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../repositories/auth_repository.dart';
import '../config/auth_config.dart';
import '../supabase_client.dart';

/// Provider para configurar AuthConfig
/// 
/// Cada app debe sobrescribir este provider con su configuración
/// 
/// Ejemplo en la app:
/// ```dart
/// final authConfigProvider = Provider<AuthConfig>((ref) {
///   return AuthConfig(
///     oauthRedirectUrl: 'io.supabase.fisioapp://login-callback/',
///     emailRedirectUrl: 'io.supabase.fisioapp://login-callback/',
///   );
/// });
/// ```
final authConfigProvider = Provider<AuthConfig>((ref) {
  return AuthConfig.defaultConfig();
});

/// Provider del repositorio de autenticación
final authRepositoryProvider = Provider<IAuthRepository>((ref) {
  final supabaseClient = ref.watch(supabaseClientProvider);
  final config = ref.watch(authConfigProvider);
  return AuthRepository(supabaseClient, config);
});

/// Controller para manejar el estado de autenticación
class AuthController extends StateNotifier<AsyncValue<User?>> {
  final IAuthRepository _repository;
  
  AuthController(this._repository) : super(const AsyncValue.loading()) {
    _init();
  }
  
  void _init() {
    _repository.authStateChanges.listen((event) {
      state = AsyncValue.data(event.session?.user);
    });
  }
  
  Future<void> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      state = const AsyncValue.loading();
      final user = await _repository.signInWithEmail(
        email: email,
        password: password,
      );
      
      if (user != null) {
        final isVerified = await _repository.isEmailVerified();
        if (!isVerified) {
          await _repository.signOut();
          throw Exception('Por favor, verifica tu correo electrónico antes de iniciar sesión.');
        }
      }
      
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
  
  Future<void> signInWithGoogle() async {
    try {
      state = const AsyncValue.loading();
      final user = await _repository.signInWithGoogle();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
  
  Future<void> signInWithApple() async {
    try {
      state = const AsyncValue.loading();
      final user = await _repository.signInWithApple();
      state = AsyncValue.data(user);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
  
  Future<void> signUp({
    required String email,
    required String password,
  }) async {
    try {
      state = const AsyncValue.loading();
      final user = await _repository.signUp(
        email: email,
        password: password,
      );
      
      if (user != null) {
        // Forzar cierre de sesión después del registro
        await _repository.signOut();
        state = const AsyncValue.data(null);
        throw Exception(
          'Por favor, verifica tu correo electrónico. Te hemos enviado un enlace de confirmación.',
        );
      }
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
  
  Future<void> resendVerificationEmail() async {
    try {
      await _repository.resendVerificationEmail();
    } catch (e) {
      rethrow;
    }
  }
  
  Future<void> signOut() async {
    try {
      state = const AsyncValue.loading();
      await _repository.signOut();
      state = const AsyncValue.data(null);
    } catch (e, stack) {
      state = AsyncValue.error(e, stack);
      rethrow;
    }
  }
}

/// Provider del Controller de autenticación
final authControllerProvider = StateNotifierProvider<AuthController, AsyncValue<User?>>((ref) {
  final repository = ref.watch(authRepositoryProvider);
  return AuthController(repository);
});

