/// Configuración de autenticación para el package supabase_client
/// 
/// Cada app debe proporcionar sus propios redirect URLs
class AuthConfig {
  /// URL de redirección para OAuth (Google, Apple)
  /// 
  /// Ejemplo: 'io.supabase.fisioapp://login-callback/'
  final String oauthRedirectUrl;
  
  /// URL de redirección para emails de verificación
  /// 
  /// Ejemplo: 'io.supabase.fisioapp://login-callback/'
  final String emailRedirectUrl;
  
  const AuthConfig({
    required this.oauthRedirectUrl,
    required this.emailRedirectUrl,
  });
  
  /// Configuración por defecto (debe ser sobrescrita por cada app)
  factory AuthConfig.defaultConfig() {
    return const AuthConfig(
      oauthRedirectUrl: 'io.supabase.fisioapp://login-callback/',
      emailRedirectUrl: 'io.supabase.fisioapp://login-callback/',
    );
  }
}

