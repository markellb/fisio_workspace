# Guía de Uso del Package Supabase Client

## 🚀 Inicio Rápido

### 1. Inicializar Supabase

En tu `main.dart`:

```dart
import 'package:supabase_client/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // ⚠️ IMPORTANTE: Inicializar Supabase antes de correr la app
  await initSupabase();
  
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}
```

**Nota**: Asegúrate de envolver tu app con `ProviderScope` para que Riverpod funcione.

---

## 📱 Uso en Widgets

### Observar Datos en Tiempo Real

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_client/supabase_client.dart';

class PatientsListScreen extends ConsumerWidget {
  const PatientsListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ✅ Observar el estado - se actualiza automáticamente
    final patients = ref.watch(patientNotifierProvider);
    
    // El widget se reconstruye automáticamente cuando cambian los pacientes
    if (patients.isEmpty) {
      return const Center(child: Text('No hay pacientes'));
    }
    
    return ListView.builder(
      itemCount: patients.length,
      itemBuilder: (context, index) {
        final patient = patients[index];
        return ListTile(
          leading: CircleAvatar(
            child: Text(patient.name[0]),
          ),
          title: Text(patient.name),
          subtitle: Text(patient.email),
          trailing: Text(patient.phone),
        );
      },
    );
  }
}
```

### Modificar Datos

```dart
class AddPatientScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar Paciente')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              decoration: const InputDecoration(labelText: 'Nombre'),
              onChanged: (value) => _name = value,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () async {
                // Obtener el notifier para modificar datos
                final notifier = ref.read(patientNotifierProvider.notifier);
                
                final newPatient = PatientModel(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: _name,
                  lastName: _lastName,
                  email: _email,
                  phone: _phone,
                  createdAt: DateTime.now(),
                  updatedAt: DateTime.now(),
                );
                
                try {
                  // Esto actualiza la DB y el estado se actualiza automáticamente
                  await notifier.addPatient(newPatient);
                  
                  // Navegar de vuelta
                  Navigator.pop(context);
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Paciente agregado')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('Guardar'),
            ),
          ],
        ),
      ),
    );
  }
}
```

### Filtrar y Transformar Datos

```dart
// Crear un provider derivado para datos filtrados
final activePatientsProvider = Provider<List<PatientModel>>((ref) {
  final allPatients = ref.watch(patientNotifierProvider);
  
  // Filtrar solo pacientes activos (si tienes un campo isActive)
  return allPatients.where((p) => p.isActive ?? true).toList();
});

// Usar en un widget
class ActivePatientsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final activePatients = ref.watch(activePatientsProvider);
    // ... mostrar lista
  }
}
```

### Filtrar por Relaciones

```dart
// Obtener pacientes de un terapeuta específico
final therapistPatientsProvider = Provider<List<PatientModel>>((ref) {
  final appointments = ref.watch(appointmentNotifierProvider);
  final allPatients = ref.watch(patientNotifierProvider);
  
  // Obtener IDs únicos de pacientes de los appointments
  final patientIds = appointments
      .map((a) => a.pacientId)
      .toSet();
  
  // Filtrar pacientes
  return allPatients
      .where((p) => patientIds.contains(p.id))
      .toList();
});
```

---

## ⚡ Tiempo Real - Cómo Funciona

### ¿Qué se Actualiza Automáticamente?

Cuando usas `ref.watch(patientNotifierProvider)`, tu widget:

1. ✅ **Se suscribe** al estado del notifier
2. ✅ **Se reconstruye** automáticamente cuando el estado cambia
3. ✅ **Recibe actualizaciones** en tiempo real desde Supabase

### Flujo de Actualización

```
┌─────────────────────────────────────────┐
│  Cambio en Supabase DB                  │
│  (INSERT, UPDATE, DELETE)               │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│  Supabase Realtime                      │
│  (Notifica el cambio)                   │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│  Repository Stream                      │
│  (streamAll() recibe el evento)        │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│  Notifier._listenToPatients()           │
│  (Actualiza el estado)                 │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│  Riverpod Notifica a los Widgets       │
│  (ref.watch() detecta el cambio)       │
└──────────────┬──────────────────────────┘
               │
               ▼
┌─────────────────────────────────────────┐
│  Widget se Reconstruye                  │
│  (UI actualizada automáticamente)       │
└─────────────────────────────────────────┘
```

### Ejemplo Práctico

```dart
// Pantalla 1: Lista de pacientes
class PatientsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(patientNotifierProvider);
    return ListView(...); // Se actualiza automáticamente
  }
}

// Pantalla 2: Agregar paciente
class AddPatientScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        final notifier = ref.read(patientNotifierProvider.notifier);
        await notifier.addPatient(newPatient);
        // ✅ La Pantalla 1 se actualiza automáticamente
        // sin necesidad de refrescar manualmente
      },
      child: Text('Agregar'),
    );
  }
}
```

---

## 🎯 Casos de Uso Comunes

### 1. Dashboard con Múltiples Datos

```dart
class DashboardScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(patientNotifierProvider);
    final appointments = ref.watch(appointmentNotifierProvider);
    final therapists = ref.watch(therapistNotifierProvider);
    
    return Column(
      children: [
        StatCard(
          title: 'Pacientes',
          count: patients.length,
        ),
        StatCard(
          title: 'Citas',
          count: appointments.length,
        ),
        StatCard(
          title: 'Terapeutas',
          count: therapists.length,
        ),
      ],
    );
  }
}
```

### 2. Lista con Búsqueda

```dart
class SearchablePatientsScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<SearchablePatientsScreen> createState() => 
      _SearchablePatientsScreenState();
}

class _SearchablePatientsScreenState 
    extends ConsumerState<SearchablePatientsScreen> {
  String _searchQuery = '';
  
  @override
  Widget build(BuildContext context) {
    final allPatients = ref.watch(patientNotifierProvider);
    
    // Filtrar localmente
    final filteredPatients = allPatients.where((patient) {
      final query = _searchQuery.toLowerCase();
      return patient.name.toLowerCase().contains(query) ||
             patient.email.toLowerCase().contains(query);
    }).toList();
    
    return Column(
      children: [
        TextField(
          onChanged: (value) {
            setState(() => _searchQuery = value);
          },
          decoration: const InputDecoration(
            hintText: 'Buscar pacientes...',
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: filteredPatients.length,
            itemBuilder: (context, index) {
              final patient = filteredPatients[index];
              return ListTile(title: Text(patient.name));
            },
          ),
        ),
      ],
    );
  }
}
```

### 3. Detalles con Actualización en Tiempo Real

```dart
class PatientDetailScreen extends ConsumerWidget {
  final String patientId;
  
  const PatientDetailScreen({required this.patientId, super.key});
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final patients = ref.watch(patientNotifierProvider);
    
    // Buscar el paciente específico
    final patient = patients.firstWhere(
      (p) => p.id == patientId,
      orElse: () => throw Exception('Paciente no encontrado'),
    );
    
    // El widget se actualiza automáticamente si el paciente cambia
    return Scaffold(
      appBar: AppBar(title: Text(patient.name)),
      body: Column(
        children: [
          Text('Email: ${patient.email}'),
          Text('Teléfono: ${patient.phone}'),
          // ... más detalles
        ],
      ),
    );
  }
}
```

### 4. Appointments de Hoy

```dart
final todayAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final allAppointments = ref.watch(appointmentNotifierProvider);
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));
  
  return allAppointments
      .where((appointment) {
        final appointmentDate = appointment.dateTime;
        return appointmentDate.isAfter(today) &&
               appointmentDate.isBefore(tomorrow);
      })
      .toList()
    ..sort((a, b) => a.dateTime.compareTo(b.dateTime));
});

// Usar en widget
class TodayAppointmentsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final todayAppointments = ref.watch(todayAppointmentsProvider);
    // Se actualiza automáticamente cuando hay cambios en appointments
    return ListView(...);
  }
}
```

---

## 🔧 Operaciones CRUD Completas

### Create (Crear)

```dart
final notifier = ref.read(patientNotifierProvider.notifier);

final newPatient = PatientModel(
  id: 'unique-id',
  name: 'Juan',
  lastName: 'Pérez',
  email: 'juan@example.com',
  phone: '123456789',
  createdAt: DateTime.now(),
  updatedAt: DateTime.now(),
);

await notifier.addPatient(newPatient);
// ✅ El estado se actualiza automáticamente
```

### Read (Leer)

```dart
// Obtener todos
final allPatients = ref.watch(patientNotifierProvider);

// Obtener uno específico
final patient = allPatients.firstWhere(
  (p) => p.id == patientId,
);

// Filtrar
final activePatients = allPatients.where(
  (p) => p.isActive ?? true,
).toList();
```

### Update (Actualizar)

```dart
final notifier = ref.read(patientNotifierProvider.notifier);

final updatedPatient = existingPatient.copyWith(
  name: 'Nuevo Nombre',
  email: 'nuevo@example.com',
);

await notifier.updatePatient(updatedPatient);
// ✅ El estado se actualiza automáticamente
```

### Delete (Eliminar)

```dart
final notifier = ref.read(patientNotifierProvider.notifier);

await notifier.deletePatient(patientId);
// ✅ El estado se actualiza automáticamente
```

---

## ⚠️ Errores Comunes

### ❌ No usar `ref.watch()` para acciones

```dart
// ❌ MAL
final notifier = ref.watch(patientNotifierProvider.notifier);
await notifier.addPatient(patient);

// ✅ BIEN
final notifier = ref.read(patientNotifierProvider.notifier);
await notifier.addPatient(patient);
```

### ❌ No inicializar Supabase

```dart
// ❌ MAL - Falta initSupabase()
void main() {
  runApp(MyApp());
}

// ✅ BIEN
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initSupabase();
  runApp(ProviderScope(child: MyApp()));
}
```

### ❌ No usar ProviderScope

```dart
// ❌ MAL
runApp(MyApp());

// ✅ BIEN
runApp(ProviderScope(child: MyApp()));
```

---

## 🎓 Resumen

1. **Observar datos**: Usa `ref.watch(provider)` - se actualiza automáticamente
2. **Modificar datos**: Usa `ref.read(provider.notifier)` - llama métodos
3. **Tiempo real**: Funciona automáticamente - no necesitas hacer nada extra
4. **Filtros**: Crea providers derivados con `Provider((ref) => ...)`
5. **Inicialización**: Siempre llama `initSupabase()` antes de `runApp()`

¡Tu aplicación ya está configurada para recibir actualizaciones en tiempo real! 🎉

