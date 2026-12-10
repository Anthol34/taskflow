# TaskFlow 📱✨

**TaskFlow** es una aplicación móvil desarrollada con **Flutter** para la gestión eficiente y organizada de tareas diarias. El proyecto implementa una arquitectura orientada al dominio (**MVVM + Repository + ApiService**) y está preparado para sincronizarse con una **API REST**.

---

## 🎯 1. Problema que resuelve

En entornos académicos y laborales, las personas suelen enfrentarse a dificultades para gestionar sus actividades pendientes debido a:
- Falta de visibilidad y priorización de tareas urgentes frente a secundarias.
- Herramientas sobrecargadas de funciones complejas que entorpecen el registro ágil.
- Pérdida de seguimiento del estado real (pendiente vs. completada) y de los objetivos diarios.

**TaskFlow** soluciona esta problemática proporcionando una interfaz rápida, limpia y reactiva que permite consultar, crear, detallar y completar tareas en cualquier momento.

---

## 👥 2. Usuario objetivo

- **Estudiantes universitarios y técnicos** que necesitan planificar entregas de proyectos, talleres y exámenes.
- **Profesionales y trabajadores autónomos** que gestionan actividades diarias y requieren categorizar tareas por niveles de urgencia.
- **Cualquier usuario** que busque organizar su rutina diaria de manera directa sin complicaciones ni interfaces saturadas.

---

## 📋 3. Historias de Usuario

A continuación se presentan las cinco historias de usuario principales que definen el alcance esencial del producto:

### HU-01: Visualizar el listado de tareas
- **Como** usuario,  
- **quiero** ver todas mis tareas organizadas en una lista desplazable con su estado y prioridad,  
- **para** tener una visión global inmediata de mis pendientes del día.
- **Criterios de aceptación:**
  1. Cada tarjeta muestra título, prioridad (`Alta`, `Media`, `Baja`), descripción resumida e icono de estado.
  2. Las tareas completadas muestran un icono distintivo (`check_circle` en verde) y las pendientes un círculo sin rellenar.
  3. La lista se renderiza bajo demanda mediante `ListView.builder` para optimizar el rendimiento.

### HU-02: Consultar el detalle de una tarea
- **Como** usuario,  
- **quiero** tocar una tarjeta de tarea para abrir su pantalla de detalle,  
- **para** revisar su información completa (título, descripción detallada, prioridad y estado).
- **Criterios de aceptación:**
  1. La navegación utiliza rutas declarativas con parámetro dinámico (`/task/:id`) mediante `go_router`.
  2. La pantalla presenta un `Chip` visual con la prioridad y el texto del estado.
  3. Incluye un botón para regresar fácilmente al listado principal (`context.pop()`).

### HU-03: Crear una nueva tarea
- **Como** usuario,  
- **quiero** completar un formulario para registrar una nueva tarea,  
- **para** agregar compromisos a mi backlog de actividades.
- **Criterios de aceptación:**
  1. Formulario con validaciones: título obligatorio (mínimo 3 caracteres) y selección de prioridad.
  2. La tarea se inicializa por defecto con estado pendiente (`isCompleted = false`).
  3. Al guardar satisfactoriamente, se actualiza la lista y se regresa a la pantalla principal.

### HU-04: Marcar una tarea como completada o editarla
- **Como** usuario,  
- **quiero** cambiar el estado de una tarea o modificar sus datos existentes,  
- **para** reflejar el progreso real de mis actividades.
- **Criterios de aceptación:**
  1. Posibilidad de alternar el estado entre pendiente y completada.
  2. Actualización reactiva de la interfaz sin necesidad de recargar la app.
  3. Sincronización del cambio enviando la petición correspondiente a la API REST.

### HU-05: Eliminar una tarea
- **Como** usuario,  
- **quiero** borrar una tarea que ya no es necesaria o fue creada por error,  
- **para** mantener mi lista despejada y con información relevante.
- **Criterios de aceptación:**
  1. La acción solicita confirmación previa al usuario mediante un cuadro de diálogo para evitar borrados accidentales.
  2. Se ejecuta la petición HTTP de eliminación y se retira el elemento del listado.

---

## 🧱 4. Modelo Principal de Datos (`Task`)

La entidad central del dominio es la clase `Task`, definida en [`lib/features/tasks/domain/task.dart`](lib/features/tasks/domain/task.dart).

### Atributos del modelo:
| Campo | Tipo | Descripción |
|---|---|---|
| `id` | `int` | Identificador único de la tarea |
| `title` | `String` | Título conciso de la tarea |
| `description` | `String` | Descripción detallada de la actividad |
| `priority` | `String` | Prioridad (`Alta`, `Media`, `Baja`) |
| `isCompleted` | `bool` | Estado de la tarea (`true`: completada, `false`: pendiente) |
| `userId` | `int` | Identificador del usuario propietario |

### Representación JSON:
```json
{
  "id": 1,
  "title": "Diseñar arquitectura de TaskFlow",
  "description": "Estructurar capas y componentes principales",
  "priority": "Alta",
  "isCompleted": false,
  "userId": 1
}
```

### Implementación en Dart:
```dart
class Task {
  const Task({
    required this.id,
    required this.title,
    required this.description,
    required this.priority,
    required this.isCompleted,
    required this.userId,
  });

  final int id;
  final String title;
  final String description;
  final String priority;
  final bool isCompleted;
  final int userId;

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      priority: json['priority'] as String,
      isCompleted: json['isCompleted'] as bool,
      userId: json['userId'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'isCompleted': isCompleted,
      'userId': userId,
    };
  }
}
```

---

## 📱 5. Boceto y Flujo de Pantallas

### Estructura de navegación declarativa (`GoRouter`):
```text
  [ / ]                      [ /task/:id ]                  [ /create ]
┌────────────────────┐     ┌────────────────────┐         ┌────────────────────┐
│    TaskListScreen  │     │  TaskDetailScreen  │         │   TaskFormScreen   │
│ ────────────────── │     │ ────────────────── │         │ ────────────────── │
│ • AppBar:          │ ──> │ • Título grande    │         │ • Campo: Título    │
│   "Mis tareas"     │ onTap│ • Descripción     │         │ • Campo: Descrip.  │
│ • Listado Cards    │     │ • Chip Prioridad   │         │ • Dropdown: Prior. │
│ • FAB [+]          │ ──> │ • Estado           │         │ • Botón: Guardar   │
└────────────────────┘     │ • [Volver listado] │         └────────────────────┘
                           └────────────────────┘
```

1. **Pantalla de Listado (`TaskListScreen`)**:
   - Ruta: `/`
   - Vista inicial con AppBar centrada. Muestra la colección de tareas mediante `ListView.builder`.
   - Cada tarjeta `TaskCard` incluye icono de estado, textos y chevron interactivo.
2. **Pantalla de Detalle (`TaskDetailScreen`)**:
   - Ruta: `/task/:id`
   - Muestra la información desglosada de la tarea seleccionada por su identificador único.
   - Botón tonal inferior para regresar a la pantalla anterior (`context.pop()`).
3. **Pantalla de Formulario (`TaskFormScreen`)**:
   - Ruta: `/create` (o `/task/:id/edit` para edición).
   - Formulario de entrada validado para creación y actualización de tareas.

---

## 🌐 6. Endpoints requeridos de la API REST

Para la integración con el backend remoto, se establecen las siguientes operaciones CRUD:

| Método | Endpoint | Descripción | Cuerpo de la petición (Body) | Código esperado |
|---|---|---|---|---|
| `GET` | `/tasks` | Obtener listado de tareas del usuario | Vacío | `200 OK` |
| `GET` | `/tasks/:id` | Obtener una tarea específica por id | Vacío | `200 OK` |
| `POST` | `/tasks` | Crear una nueva tarea | JSON con datos de la tarea | `201 Created` |
| `PUT` / `PATCH` | `/tasks/:id` | Modificar datos o estado de una tarea | JSON con campos actualizados | `200 OK` |
| `DELETE` | `/tasks/:id` | Eliminar una tarea del sistema | Vacío | `200 OK` / `204 No Content` |

---

## 🛠️ 7. Stack Técnico y Arquitectura

- **Lenguaje:** Dart 3.x
- **Framework:** Flutter 3.x (Material 3)
- **Navegación:** `go_router`
- **Arquitectura:** MVVM (Model-View-ViewModel) con repositorio desacoplado.
- **Control de versiones:** Git y GitHub.

---

## 🚀 8. Instalación y Ejecución

1. Clonar el repositorio o ingresar a la carpeta del proyecto:
   ```bash
   cd taskflow
   ```

2. Obtener las dependencias:
   ```bash
   flutter pub get
   ```

3. Ejecutar análisis de código para validar calidad:
   ```bash
   flutter analyze
   ```

4. Iniciar la aplicación:
   ```bash
   # En navegador Microsoft Edge
   flutter run -d edge

   # En dispositivo Android conectado
   flutter run
   ```

---

## 🔄 9. Estados asíncronos y verificación de flujo (Sesión 8)

La pantalla principal (`TaskListScreen`) consume `TasksViewModel` mediante `context.watch` para renderizar los cuatro estados explícitos de una consulta remota y utiliza `context.read` para disparar `loadTasks()` sin crear suscripciones innecesarias:

| Estado | Condición en `TasksViewModel` | Comportamiento en interfaz |
|---|---|---|
| **Carga** | `isLoading == true` | Muestra `CircularProgressIndicator` con mensaje de consulta y bloquea peticiones simultáneas (`if (_isLoading) return;`). |
| **Éxito** | `!isLoading && errorMessage == null && tasks.isNotEmpty` | Renderiza la lista con `TaskCard`, badge de estado `HTTP 200` y `RefreshIndicator` deslizable. |
| **Vacío** | `isEmpty` (`!isLoading && errorMessage == null && tasks.isEmpty`) | Muestra `'Todavía no hay tareas para mostrar.'` y el botón **Actualizar**. |
| **Error** | `errorMessage != null` | Muestra `'No se pudieron cargar las tareas.'` (detalle técnico registrado con `debugPrint`) y el botón **Reintentar**. |

### Cómo se provocó y comprobó cada estado:
1. **Éxito**: Ejecución normal con conexión a internet consultando `GET /todos?_limit=10` en `TaskApiService`; se verificó el listado remoto y la navegación al detalle de una tarea por su `id`.
2. **Carga**: Se observó el indicador durante la solicitud inicial y mediante limitación de ancho de banda (*Slow 3G* en DevTools del navegador) para confirmar que el botón de recarga se deshabilita mientras la petición sigue en curso.
3. **Vacío**: Se simuló una respuesta válida sin elementos (`[]` con código `200 OK`, equivalente a consultar un `userId` inexistente como `9999`), comprobando que se distingue del error mostrando el mensaje de lista vacía y el botón **Actualizar**.
4. **Error y Reintento**: Se cortó temporalmente la conexión de red (*Offline* en DevTools) y se pulsó el botón de recarga para verificar la pantalla de error; luego se restableció la red y se presionó **Reintentar**, recuperando la lista completa sin reiniciar la aplicación.

---

## 📝 10. Formulario de nueva tarea y validaciones (Sesión 9)

Se implementó la pantalla [`TaskFormScreen`](lib/features/tasks/presentation/task_form_screen.dart) conectada a la ruta `/new` mediante `GoRouter` y accesible desde el botón flotante **Nueva tarea** en `TaskListScreen`:

- **Validación con `Form` y `GlobalKey<FormState>`**:
  - **Título obligatorio**: rechaza entradas vacías (`'Ingresa un título para la tarea.'`) o menores a 3 caracteres (`'El título debe tener al menos 3 caracteres.'`).
  - **Descripción opcional**: campo multilínea con `TextEditingController`.
  - **Selector de prioridad**: `DropdownButtonFormField<String>` con opciones `Alta`, `Media` y `Baja` (valor inicial `Media`) y validación obligatoria.
  - **Fecha límite opcional**: selección mediante `showDatePicker` sin exigirla para guardar, con opción para limpiar la fecha elegida.
- **Retorno de borrador (`TaskDraft`)**:
  - **Guardar** valida el formulario y devuelve el `TaskDraft` con `context.pop(draft)`, mostrando un `SnackBar` de confirmación en el listado.
  - **Cancelar** cierra el formulario sin devolver borrador ni mostrar notificaciones.
  - En ambos casos, los controladores de texto se liberan correctamente en `dispose()`.

---

## 🔄 11. Operaciones CRUD remotas y persistencia simulada (Sesión 10)

Se completó el ciclo **CRUD** conectando la interfaz con `TaskApiService`, `TaskRepository` y `TasksViewModel`:

- **Crear (`POST /todos`)**: Al guardar un borrador válido en `TaskFormScreen`, `TaskListScreen` llama a `TasksViewModel.createTask(...)` y solo muestra el `SnackBar` `'Tarea creada'` después de confirmar la respuesta HTTP (`await`).
- **Editar (`PATCH /todos/:id`)**: Desde `TaskDetailScreen` es posible editar el título mediante un `AlertDialog` o alternar el estado entre *pendiente* y *completada*.
- **Eliminar (`DELETE /todos/:id`)**: La acción **Eliminar** solicita confirmación previa mediante `AlertDialog` (`Cancelar` / `Eliminar`); solo si el usuario confirma y la petición responde correctamente se retira del listado y se regresa a la lista con aviso `SnackBar`.

> **Nota sobre la API de práctica (`JSONPlaceholder`):**  
> `JSONPlaceholder` **simula las operaciones de escritura** (`POST`, `PATCH` y `DELETE` devuelven códigos exitosos `201`/`200`), pero **no persiste los cambios en su base de datos**. Por ello, `RemoteTaskRepository` y `TasksViewModel` mantienen los cambios en memoria durante la sesión actual; al recargar manualmente (`Actualizar`) o reiniciar la aplicación, el servidor vuelve a devolver los registros originales. Asimismo, descripción y prioridad se conservan localmente ya que `/todos` solo maneja `id`, `title`, `completed` y `userId`.

---

## 🛡️ 12. Manejo de errores, excepciones y resiliencia (Sesión 11)

Se fortaleció la capa de datos y presentación para traducir fallos técnicos en mensajes comprensibles y prevenir envíos duplicados:

- **Excepción de dominio [`TaskFailure`](lib/core/task_failure.dart)**: encapsula mensajes claros para la interfaz manteniendo los detalles técnicos en `debugPrint`.
- **Traducción diferenciada en `RemoteTaskRepository`**:
  - **Tiempo de espera agotado (`connectionTimeout` / `sendTimeout` / `receiveTimeout`)** → `'El servidor tardó demasiado en responder.'`
  - **Respuesta HTTP de error (`4xx` / `5xx`)** → `'La API respondió con HTTP <código>.'`
  - **Fallo de red / sin conexión** → `'Revisa tu conexión a internet.'`
  - **Datos o JSON inesperados (`FormatException` / `TypeError`)** → `'La API devolvió datos inesperados.'`
- **Control de envíos concurrentes (`isSaving`)**:
  - `TasksViewModel` expone `isSaving` e impide ejecutar dos operaciones `createTask`, `updateTask` o `deleteTask` simultáneamente.
  - En `TaskFormScreen`, el botón **Guardar** se deshabilita mientras `isSaving` sea `true` (`'Guardando...'`) y se rehabilita en `finally`, conservando los datos escritos si ocurre un fallo.
  - En `TaskDetailScreen`, las acciones de edición y eliminación se bloquean durante el envío y ofrecen **Reintentar** mediante `SnackBarAction` cuando el error es recuperable.

---

## 🧪 13. Pruebas unitarias y de widgets (Sesión 12)

Se implementó una suite de pruebas determinista y sin dependencia de red dentro de [`test/`](test/):

- **[`fake_task_repository.dart`](test/fake_task_repository.dart)**: implementación en memoria de `TaskRepository` que permite simular éxito, respuestas vacías, cargas pendientes (`Completer`) y fallos controlados (`TaskFailure`).
- **[`task_model_test.dart`](test/task_model_test.dart)**: valida la conversión `Task.fromJson` (incluyendo `completed` y valores por defecto) y `Task.copyWith`.
- **[`tasks_view_model_test.dart`](test/tasks_view_model_test.dart)**: prueba estados de lista vacía, traducción de `TaskFailure` y ciclo CRUD en `TasksViewModel`.
- **[`task_widgets_test.dart`](test/task_widgets_test.dart)**: verifica validación de formulario en `TaskFormScreen`, estado de carga/vacío en `TaskListScreen` y recuperación tras pulsar **Reintentar** ante un fallo.

Para ejecutar todas las pruebas localmente:
```bash
flutter test
```

---

## ⚙️ 14. Preferencias locales y configuración (Sesión 13)

Se incorporó persistencia ligera de preferencias no sensibles mediante `shared_preferences` (`SharedPreferencesAsync`):

- **Servicio y controlador ([`user_preferences.dart`](lib/core/user_preferences.dart))**:
  - `UserPreferences` lee y guarda las claves `user_name` (valor inicial `'Estudiante'`) y `dark_mode` (`false` por defecto).
  - `UserPreferencesController` (`ChangeNotifier`) expone y actualiza el estado reactivamente al iniciar la aplicación y tras cada cambio.
- **Pantalla de configuración ([`settings_screen.dart`](lib/core/settings_screen.dart))**:
  - Accesible desde el icono de engranaje en la barra superior (`/settings`), permite guardar el nombre mostrado (`Hola, <nombre>`) y activar o desactivar el **Modo oscuro**.
- **Comprobación tras reinicio**: al guardar un nombre y activar una preferencia, cerrar completamente la aplicación y volver a abrirla conserva la configuración cargada desde almacenamiento local.

> **Alcance de persistencia (sin autenticación):**  
> Esta funcionalidad guarda **preferencias locales de interfaz** (`user_name` y `dark_mode`), **no** representa una sesión autenticada ni almacena tokens o contraseñas, ya que la API de práctica (`JSONPlaceholder`) no requiere inicio de sesión.

---

## 🔍 15. Búsqueda, filtros y accesibilidad (Sesión 14)

Se agregaron controles reactivos de búsqueda y filtrado sobre la lista en memoria (`TasksViewModel.visibleTasks`) sin modificar los datos originales ni realizar llamadas redundantes a la API:

- **Controles de búsqueda y filtro ([`task_search_controls.dart`](lib/features/tasks/presentation/task_search_controls.dart))**:
  - Campo **Buscar por título** (`TextEditingController` preservado en `StatefulWidget`, insensible a mayúsculas/minúsculas).
  - Filtro de estado **Solo pendientes** (`FilterChip`) y filtros de prioridad (`Alta`, `Media`, `Baja` mediante `ChoiceChip`).
  - Acción **Limpiar filtros** que restablece el texto y las condiciones activas.
- **Estado sin coincidencias**: distingue entre una API vacía y un filtro sin resultados mostrando `'No hay resultados para estos filtros.'`.
- **Accesibilidad básica**:
  - `tooltip` descriptivos en botones de icono (`Actualizar tareas`, `Configuración`, `Limpiar búsqueda`).
  - `Semantics` y `semanticLabel` en [`TaskCard`](lib/features/tasks/presentation/task_card.dart), acompañando siempre el color con texto (`Completada` / `Pendiente`) e icono distintivo.

---

## 📦 16. Guía de entrega, Arquitectura y Limitaciones (Sesión 15)

### Requisitos del entorno
- **Flutter SDK** 3.x (con **Dart** `^3.13.7`)
- **Android SDK** y un emulador o dispositivo físico Android (o **Microsoft Edge** para ejecución Web)
- **Git**

### Instalación paso a paso
```bash
git clone https://github.com/Anthol34/taskflow.git
cd taskflow
flutter pub get
flutter run
```

### Arquitectura y estructura de carpetas
Flujo unidireccional de datos:
```text
View (Screens / Widgets) → ViewModel (TasksViewModel) → Repository (TaskRepository) → Service (TaskApiService) → API REST
```

Estructura principal del proyecto:
- [`lib/main.dart`](lib/main.dart): punto de entrada de la aplicación.
- [`lib/app/app.dart`](lib/app/app.dart) y [`lib/app/router.dart`](lib/app/router.dart): inyección de dependencias (`MultiProvider`), tema claro/oscuro y rutas con `GoRouter` (`/`, `/new`, `/settings`, `/task/:id`).
- [`lib/core/`](lib/core/): excepción [`task_failure.dart`](lib/core/task_failure.dart), preferencias locales [`user_preferences.dart`](lib/core/user_preferences.dart), [`settings_screen.dart`](lib/core/settings_screen.dart) y constantes.
- [`lib/features/tasks/domain/`](lib/features/tasks/domain/): entidad [`task.dart`](lib/features/tasks/domain/task.dart).
- [`lib/features/tasks/data/`](lib/features/tasks/data/): cliente HTTP [`task_api_service.dart`](lib/features/tasks/data/task_api_service.dart) (`Dio`) y repositorios [`task_repository.dart`](lib/features/tasks/data/task_repository.dart).
- [`lib/features/tasks/presentation/`](lib/features/tasks/presentation/): [`tasks_view_model.dart`](lib/features/tasks/presentation/tasks_view_model.dart), [`task_list_view.dart`](lib/features/tasks/presentation/task_list_view.dart), [`task_card.dart`](lib/features/tasks/presentation/task_card.dart), [`task_detail_screen.dart`](lib/features/tasks/presentation/task_detail_screen.dart), [`task_form_screen.dart`](lib/features/tasks/presentation/task_form_screen.dart) y [`task_search_controls.dart`](lib/features/tasks/presentation/task_search_controls.dart).
- [`test/`](test/): pruebas unitarias y de widgets con dobles en memoria (`FakeTaskRepository` e `InMemoryUserPreferences`).

### API real utilizada y limitaciones conocidas
- **Base URL:** `https://jsonplaceholder.typicode.com`
- **Endpoints consumidos:** `GET /todos?_limit=10`, `GET /todos/:id`, `POST /todos`, `PATCH /todos/:id`, `DELETE /todos/:id`.
- **Campos JSON del servicio:** `id`, `title`, `completed` (mapeado a `isCompleted`) y `userId`.
- **Limitaciones conocidas:**
  1. `JSONPlaceholder` **simula** las escrituras (`POST`, `PATCH`, `DELETE`): devuelve respuestas exitosas (`201` / `200`), pero **no guarda cambios permanentes** en su servidor al reiniciar o recargar la lista.
  2. `description`, `priority` y `dueDate` se manejan localmente porque `/todos` no persiste esos atributos.
  3. No hay autenticación ni tokens de sesión; `SharedPreferencesAsync` almacena únicamente preferencias locales no sensibles (`user_name` y `dark_mode`).

### Comprobaciones de calidad y pruebas
```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```

### Pantallas y flujos verificados
- **Listado remoto (`/`):** indicador de carga, tarjetas con estado y prioridad, estado vacío, errores diferenciados (`TaskFailure`) con botón **Reintentar**, búsqueda por título y filtros.
- **Detalle (`/task/:id`):** edición de título (`PATCH`), cambio de estado completada/pendiente y eliminación con confirmación (`DELETE`).
- **Formulario (`/new`):** validación de título y prioridad, fecha opcional (`showDatePicker`) y bloqueo de **Guardar** durante envío (`isSaving`).
- **Configuración (`/settings`):** nombre de usuario y modo oscuro persistidos localmente tras reiniciar.

### Lista de verificación de entrega
- [x] La app inicia y consulta la API
- [x] Lista y detalle muestran la tarea correcta
- [x] Crear, editar y eliminar muestran éxito o error
- [x] Reintentar recupera una carga fallida
- [x] Filtros y preferencias funcionan
- [x] `flutter analyze` y `flutter test` terminan bien
