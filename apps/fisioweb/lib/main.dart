import 'package:fisioapp/features/auth/presentation/screens/auth_screen.dart';
import 'package:flutter/material.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/config/supabase_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await SupabaseConfig.initialize();
  
  runApp(
    const ProviderScope(
      child: MonifyApp(),
    ),
  );
}


class MonifyApp extends StatefulWidget {
  const MonifyApp({Key? key}) : super(key: key);

  @override
  State<MonifyApp> createState() => _MonifyAppState();
}

class _MonifyAppState extends State<MonifyApp> {

  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final brightness = View.of(context).platformDispatcher.platformBrightness;
    final textTheme = createTextTheme(context, "Inter", "Inter");
    final theme = MaterialTheme(textTheme);
    
    Widget screen = AuthScreen();
    //Widget screen = LoginScreen();
    //Widget screen = EntryPointScreen(activeScreen: 0);
    //Widget screen = LoginScreen();

    return MaterialApp(
      //theme: brightness == Brightness.light ? theme.light() : theme.dark(),
      theme: theme.light(),
      //theme: theme.dark(),
      //color: Colors.lightBlue,
      home: screen,
    );
  }
}