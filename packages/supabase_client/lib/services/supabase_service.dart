import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Inicializa Supabase con la configuración del proyecto
/// 
/// Debe llamarse antes de usar cualquier funcionalidad de Supabase
Future<void> initSupabase() async {
  await Supabase.initialize(
    url: 'https://knxaexfwjhxxllfygsgs.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImtueGFleGZ3amh4eGxsZnlnc2dzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NDg3OTUwMjgsImV4cCI6MjA2NDM3MTAyOH0.IF9OxGw_oL_hJ8ED2G4P6vyLcbGCe5GOYD1Tvjnc-4U',
  );
}

/// Proveedor de SupabaseClient para usarlo con Riverpod
/// 
/// Usa este provider para inyectar el cliente de Supabase en tus repositories
/// 
/// Ejemplo:
/// ```dart
/// final myRepositoryProvider = Provider((ref) {
///   final supabase = ref.watch(supabaseClientProvider);
///   return MyRepository(supabase);
/// });
/// ```
final supabaseClientProvider = Provider<SupabaseClient>((ref) {
  return Supabase.instance.client;
});
