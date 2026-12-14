# Presentación escrita de TaskFlow

## 1. Proyecto
- **Repositorio:** https://github.com/Anthol34/taskflow
- **APK:** [Descargar APK release (v1.0.0)](https://github.com/Anthol34/taskflow/releases/download/v1.0.0/app-release.apk)
- **Problema que resuelve:** Estudiantes y trabajadores autónomos suelen perder seguimiento de sus actividades diarias cuando usan herramientas saturadas o sin priorización clara. TaskFlow centraliza las tareas pendientes y completadas en una interfaz móvil directa conectada a una API REST, con validación previa de formularios y manejo comprensible de fallos de red.
- **Usuario objetivo:** Estudiantes universitarios y profesionales que necesitan organizar entregas y actividades cotidianas por prioridad y estado sin configuraciones complejas.
- **Historial:** el repositorio muestra al menos 16 commits incrementales correspondientes a las 16 sesiones del curso.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)
Listado principal conectado a la API (`HTTP 200`), con saludo configurado localmente, barra de búsqueda por título, filtros por estado/prioridad y tarjetas accesibles.

![Detalle de una tarea](capturas/02-detalle.png)
Pantalla de detalle (`/task/:id`) que muestra título, descripción, prioridad y estado, permitiendo editar el título (`PATCH`), alternar completado y eliminar con confirmación (`DELETE`).

![Formulario y validación](capturas/03-formulario.png)
Formulario **Nueva tarea** (`/new`) mostrando las validaciones activas de longitud mínima en el título, selector de prioridad, fecha límite opcional y control de guardado.

![Error recuperable y Reintentar](capturas/04-error.png)
Estado de fallo diferenciado ante ausencia de conexión (`TaskFailure`), evitando pantallas en blanco y ofreciendo el botón **Reintentar** para recuperar la lista sin reiniciar la app.

## 3. Cómo funciona
- **Arquitectura:** `View → ViewModel → Repository → TaskApiService → API` (MVVM con inyección de dependencias mediante `Provider` y rutas declarativas con `GoRouter`).
- **API y endpoint utilizado:** `https://jsonplaceholder.typicode.com` mediante `Dio`, consumiendo `GET /todos?_limit=10`, `GET /todos/:id`, `POST /todos`, `PATCH /todos/:id` y `DELETE /todos/:id`.
- **Flujo comprobado:** consulta remota con estados explícitos (carga, éxito, vacío y error con reintento), navegación a detalle, creación desde formulario validado (`POST`), edición de título/estado (`PATCH`), eliminación con confirmación previa (`DELETE`), búsqueda/filtros en memoria y persistencia ligera de preferencias (`/settings` con `shared_preferences`).
- **Pruebas:** `dart format --output=none --set-exit-if-changed lib test` sin cambios pendientes, `flutter analyze` (`No issues found!`) y `flutter test` con 13 pruebas unitarias y de widgets aprobadas mediante dobles en memoria (`FakeTaskRepository` e `InMemoryUserPreferences`), sin depender de conexión a internet.
- **Limitación conocida:** `JSONPlaceholder` simula las operaciones de escritura (`POST`, `PATCH` y `DELETE` responden `201`/`200` sin guardar cambios reales en servidor), por lo que las modificaciones se mantienen en memoria durante la sesión y se restablecen al reiniciar o recargar manualmente; además, `description`, `priority` y `dueDate` se manejan localmente.

