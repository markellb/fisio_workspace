import 'package:fisioapp/core/design_system/typography/app_typography.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_text.dart';
import 'package:fisioapp/core/supabase/models/patient_model.dart';
import 'package:fisioapp/features/auth/presentation/screens/auth_screen.dart';
import 'package:fisioapp/features/mis_citas/presentation/screens/appointments_screen.dart';
import 'package:fisioapp/features/perfil/presentation/screens/add_credit_card_screen.dart';
import 'package:fisioapp/features/perfil/presentation/screens/profile_screen.dart';
import 'package:fisioapp/features/perfil/presentation/screens/seleccionar_metodo_pago.dart';
import 'package:fisioapp/features/reservar/presentation/screens/booking_screen.dart';
import 'package:flutter/material.dart';
import 'package:fisioapp/core/design_system/widgets/basics/app_icon_button.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fisioapp/features/wger/presentation/screens/exercises_screen.dart';
import 'package:fisioapp/features/wger/presentation/screens/workouts_screen.dart';
import 'package:fisioapp/core/supabase/providers/patient_provider.dart';

// Get a reference your Supabase client
final supabaseInstance = Supabase.instance.client;

class EntryPointScreen extends ConsumerStatefulWidget {
  EntryPointScreen({super.key, required this.activeScreen});

  int activeScreen;
  @override
  ConsumerState<EntryPointScreen> createState() => _EntryPointScreenState();
}

class _EntryPointScreenState extends ConsumerState<EntryPointScreen>
    with SingleTickerProviderStateMixin {
  late Widget _mainContent;

  @override
  void initState() {
    super.initState();
    widget.activeScreen = 0;
  }

  @override
  void dispose() {
    // TODO: implement dispose
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    List<PatientModel> patients = ref.watch(patientNotifierProvider);
    print("🏥 EntryPoint - patients count: ${patients.length}");
    
    if (patients.isNotEmpty) {
      print("🏥 EntryPoint - First patient: ${patients.first.name} (${patients.first.email})");
    } else {
      print("🏥 EntryPoint - No patients found");
    }

    if (widget.activeScreen == 0) {
      _mainContent = BookingScreen();
    }
    else if (widget.activeScreen == 1) {
      _mainContent = AppointmentsScreen();
    } else if (widget.activeScreen == 2) {
      _mainContent = const WorkoutsScreen();
    } else if (widget.activeScreen == 3) {
      _mainContent = const ExercisesScreen();
    } else if (widget.activeScreen == 4) {
      _mainContent = ProfileScreen();
    }

    return Container(
      color: colorScheme.surface,
      child: SafeArea(
        child: Scaffold(
          resizeToAvoidBottomInset: false,
          extendBody: true,
          backgroundColor: colorScheme.surface,
          body: _mainContent,
          bottomNavigationBar: BottomNavigationBar(
            currentIndex: widget.activeScreen,
            onTap: (index) {
              setState(() {
                widget.activeScreen = index;
              });
            },
            showUnselectedLabels: true,
            backgroundColor: colorScheme.surface,
            selectedItemColor: colorScheme.primary,
            unselectedItemColor: colorScheme.onSurface,
            elevation: 0,
            type: BottomNavigationBarType.fixed,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.calendar_today_outlined),
                label: 'Reservar',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.library_books_outlined),
                label: 'Mis citas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.fitness_center_rounded),
                label: 'Rutinas',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.sports_gymnastics_rounded),
                label: 'Ejercicios',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.person),
                label: 'Perfil',
              ),
            ],
          ),    
        ),
      ),
    );
  }
}
