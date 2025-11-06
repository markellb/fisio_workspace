# Arquitectura del Package Supabase Client

## 📐 Estructura del Código

Este package sigue los principios de **Clean Architecture** y el patrón **Repository**, organizando el código en capas bien definidas:

```
supabase_client/
├── models/          # Capa de Datos (Entities)
├── repositories/    # Capa de Acceso a Datos
├── providers/       # Capa de Estado (Riverpod)
└── services/        # Servicios Auxiliares
```

---

## 🎯 Propósito de Cada Capa

### 1. **Models** (`_model.dart`)
**¿Qué son?**
- Representan la estructura de datos de tu aplicación
- Son clases inmutables que encapsulan los datos de las tablas de Supabase
- Convierten entre JSON (formato de Supabase) y objetos Dart

**¿Para qué se usan?**
- Definir la estructura de datos de cada entidad (Patient, Appointment, etc.)
- Serialización/Deserialización (`fromJson`, `toJson`)
- Inmutabilidad con `copyWith` para crear variaciones del modelo
- Validación de tipos y estructura de datos

**Ejemplo:**
```dart
// Representa un paciente con todos sus campos
PatientModel patient = PatientModel(
  id: '123',
  name: 'Juan',
  email: 'juan@example.com',
  // ... más campos
);
```

**¿Por qué se organiza así?**
- Separa la representación de datos de la lógica de negocio
- Facilita el mantenimiento y cambios en la estructura de datos
- Permite reutilización en diferentes partes de la aplicación

---

### 2. **Repositories** (`_repository.dart`)
**¿Qué son?**
- Capa de abstracción entre la aplicación y Supabase
- Encapsulan todas las operaciones de base de datos (CRUD)
- Proporcionan streams para cambios en tiempo real

**¿Para qué se usan?**
- Operaciones CRUD (Create, Read, Update, Delete)
- Consultas específicas (getByTherapistId, getByPatientId, etc.)
- Streams para escuchar cambios en tiempo real
- Abstracción de la fuente de datos (si cambias de Supabase a otra DB, solo cambias aquí)

**Operaciones típicas:**
```dart
// Síncronas (una vez)
Future<List<PatientModel>> getAll()
Future<PatientModel?> getById(String id)
Future<PatientModel> create(PatientModel patient)
Future<PatientModel> update(PatientModel patient)
Future<void> delete(String id)

// Asíncronas (tiempo real)
Stream<List<PatientModel>> streamAll()
Stream<PatientModel?> streamById(String id)
```

**¿Por qué se organiza así?**
- **Separación de responsabilidades**: La UI no sabe cómo se obtienen los datos
- **Testabilidad**: Puedes mockear el repository fácilmente
- **Reutilización**: Múltiples providers pueden usar el mismo repository
- **Mantenibilidad**: Cambios en Supabase solo afectan esta capa

---

### 3. **Providers** (`_provider.dart`)
**¿Qué son?**
- Gestionan el estado de la aplicación usando Riverpod
- Mantienen los datos en memoria para acceso rápido
- Escuchan cambios en tiempo real y actualizan el estado automáticamente

**¿Para qué se usan?**
- **Estado global**: Datos accesibles desde cualquier parte de la app
- **Reactividad**: La UI se actualiza automáticamente cuando cambian los datos
- **Caché en memoria**: Evita múltiples llamadas a la base de datos
- **Sincronización en tiempo real**: Escucha cambios y actualiza el estado

**Componentes:**
1. **RepositoryProvider**: Proporciona el repository a otros providers
2. **Notifier**: Clase que extiende `StateNotifier` y maneja el estado
3. **NotifierProvider**: Provider que expone el Notifier a la aplicación

**Flujo de datos:**
```
Supabase DB → Repository → Notifier → UI (Riverpod)
     ↑                              ↓
     └────────── Stream ───────────┘
          (Actualización en tiempo real)
```

**¿Por qué se organiza así?**
- **Estado centralizado**: Un solo lugar para los datos
- **Reactividad automática**: Riverpod notifica a los widgets cuando cambia el estado
- **Tiempo real**: Los streams mantienen los datos sincronizados
- **Performance**: Los datos están en memoria, acceso instantáneo

---

### 4. **Services** (`_service.dart`)
**¿Qué son?**
- Servicios auxiliares que no son específicos de una entidad
- Operaciones transversales (almacenamiento, autenticación, etc.)

**Tipos de servicios:**
- **SupabaseService**: Configuración e inicialización de Supabase
- **StorageService**: Operaciones con archivos (imágenes de perfil, etc.)

**¿Para qué se usan?**
- Inicialización de Supabase
- Autenticación (signIn, signOut)
- Subida/descarga de archivos
- Operaciones que no pertenecen a una entidad específica

**¿Por qué se organiza así?**
- **Reutilización**: Servicios compartidos por múltiples entidades
- **Separación**: Lógica auxiliar separada de la lógica de negocio
- **Mantenibilidad**: Cambios en servicios no afectan otras capas

---

## 🔄 Flujo de Datos Completo

```
┌─────────────────────────────────────────────────────────┐
│                    UI (Widgets)                       │
│  ref.watch(patientNotifierProvider)                    │
└────────────────────┬──────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              Providers (Riverpod)                       │
│  - PatientNotifier (StateNotifier)                     │
│  - Escucha streams del repository                       │
│  - Mantiene estado en memoria                          │
└────────────────────┬──────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              Repositories                               │
│  - PatientRepository                                    │
│  - Operaciones CRUD                                     │
│  - Streams para tiempo real                             │
└────────────────────┬──────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              Supabase Client                            │
│  - Conexión a la base de datos                         │
│  - Real-time subscriptions                              │
└─────────────────────────────────────────────────────────┘
```

---

## 🚀 Cómo Usar el Package en tu Aplicación

### 1. Inicializar Supabase

En tu `main.dart`:

```dart
import 'package:supabase_client/supabase_client.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Inicializar Supabase antes de correr la app
  await initSupabase();
  
  runApp(const MyApp());
}
```

### 2. Usar Providers en Widgets

```dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_client/supabase_client.dart';

class PatientsScreen extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Observar el estado de pacientes
    final patients = ref.watch(patientNotifierProvider);
    
    // El widget se reconstruye automáticamente cuando cambian los pacientes
    return ListView.builder(
      itemCount: patients.length,
      itemBuilder: (context, index) {
        final patient = patients[index];
        return ListTile(
          title: Text(patient.name),
          subtitle: Text(patient.email),
        );
      },
    );
  }
}
```

### 3. Modificar Datos

```dart
class PatientForm extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ElevatedButton(
      onPressed: () async {
        final notifier = ref.read(patientNotifierProvider.notifier);
        
        final newPatient = PatientModel(
          id: 'new-id',
          name: 'Nuevo Paciente',
          email: 'nuevo@example.com',
          // ... otros campos requeridos
        );
        
        // Esto actualiza la DB y el estado se actualiza automáticamente
        await notifier.addPatient(newPatient);
      },
      child: Text('Agregar Paciente'),
    );
  }
}
```

### 4. Filtrar Datos

```dart
// En un Provider personalizado
final activePatientsProvider = Provider<List<PatientModel>>((ref) {
  final allPatients = ref.watch(patientNotifierProvider);
  
  // Filtrar solo pacientes activos
  return allPatients.where((p) => p.isActive).toList();
});
```

---

## ⚡ Tiempo Real (Real-time)

### ¿Cómo Funciona?

El package ya tiene implementado tiempo real usando **Supabase Realtime**:

1. **Repository**: Expone streams usando `_client.from(_table).stream()`
2. **Notifier**: Escucha el stream y actualiza el estado cuando hay cambios
3. **UI**: Se actualiza automáticamente porque observa el estado con `ref.watch()`

### Flujo de Tiempo Real:

```
Cambio en DB → Supabase Realtime → Stream → Notifier → Estado → UI
```

### Ejemplo de Implementación:

```dart
class PatientNotifier extends StateNotifier<List<PatientModel>> {
  PatientNotifier(this._repository) : super([]) {
    _loadPatients();        // Carga inicial
    _listenToPatients();    // Escucha cambios en tiempo real
  }

  void _listenToPatients() {
    _repository.streamAll().listen((data) {
      state = data;  // Actualiza el estado automáticamente
    });
  }
}
```

### ¿Qué se Actualiza Automáticamente?

- ✅ **INSERT**: Nuevo registro aparece en la lista
- ✅ **UPDATE**: Cambios en un registro se reflejan inmediatamente
- ✅ **DELETE**: Registro eliminado desaparece de la lista

### Requisitos en Supabase:

1. **Realtime habilitado** en la tabla (por defecto está habilitado)
2. **RLS (Row Level Security)** configurado correctamente
3. **Primary Key** definida en la tabla (necesaria para streams)

---

## 📝 Mejores Prácticas

### 1. Usar `ref.watch()` para Observar Estado
```dart
// ✅ Correcto: Se reconstruye cuando cambia
final patients = ref.watch(patientNotifierProvider);
```

### 2. Usar `ref.read()` para Acciones
```dart
// ✅ Correcto: Para llamar métodos, no para observar
final notifier = ref.read(patientNotifierProvider.notifier);
await notifier.addPatient(patient);
```

### 3. Crear Providers Derivados para Filtros
```dart
// ✅ Mejor: Provider derivado que se actualiza automáticamente
final todayAppointmentsProvider = Provider<List<AppointmentModel>>((ref) {
  final all = ref.watch(appointmentNotifierProvider);
  return all.where((a) => isToday(a.dateTime)).toList();
});
```

### 4. Manejar Estados de Carga y Error
```dart
// Para FutureProviders
final appointmentsAsync = ref.watch(appointmentNotifierProvider);

appointmentsAsync.when(
  data: (appointments) => ListView(...),
  loading: () => CircularProgressIndicator(),
  error: (err, stack) => Text('Error: $err'),
);
```

---

## 🔍 Resumen

| Capa | Propósito | Ejemplo |
|------|-----------|---------|
| **Model** | Estructura de datos | `PatientModel` |
| **Repository** | Acceso a datos | `PatientRepository.getAll()` |
| **Provider** | Estado reactivo | `patientNotifierProvider` |
| **Service** | Servicios auxiliares | `StorageService` |

**Flujo**: `Model` ← `Repository` ← `Provider` ← `UI`

**Tiempo Real**: `DB` → `Stream` → `Notifier` → `UI` (automático)

