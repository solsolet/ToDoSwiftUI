# ToDo SwiftUI — Práctica 3: Notificaciones

Aplicación de gestión de tareas en **SwiftUI** extendida con notificaciones locales mediante el framework **UserNotifications** de iOS.

---

## Funcionalidades implementadas

### Parte obligatoria

- **Solicitud de permisos** al usuario para mostrar alertas, reproducir sonidos y actualizar el globo (*badge*) del icono de la app. La petición se realiza en el momento en que la app arranca por primera vez, usando `UNUserNotificationCenter.requestAuthorization`.

- **Notificación local con disparo en 10 segundos** desde la pantalla de tareas completadas (*Hechas*). La notificación incluye:
  - Título, subtítulo y cuerpo con el número de tareas completadas.
  - **Imagen adjunta** generada programáticamente (círculo verde con checkmark blanco) mediante `UIGraphicsImageRenderer` y `UNNotificationAttachment`.
  - Sonido por defecto y actualización del badge.
  - **Dos acciones personalizadas** visibles al expandir la notificación:
    - *Ver tareas* — trae la app al primer plano (opción `.foreground`).
    - *Descartar* — acción destructiva, la app permanece en background.

- **Alerta al volver a la app** informando de la acción que el usuario escogió sobre la notificación. El identificador de la acción se persiste en `UserDefaults` para que la alerta aparezca incluso si la app fue terminada entre medias.

### Parte opcional

- **Notificación basada en calendario** con `UNCalendarNotificationTrigger`. Desde la misma pantalla de tareas completadas, el usuario puede seleccionar una hora y minuto con un `DatePicker` y programar una notificación para ese momento del día.

---

## Estructura de los ficheros modificados / añadidos

| Fichero | Cambio |
|---|---|
| `NotificationManager.swift` | **Nuevo.** Clase `@Observable` que centraliza permisos, registro de categorías, programación de notificaciones y manejo de respuestas del usuario (`UNUserNotificationCenterDelegate`). |
| `ToDoSwiftUIApp.swift` | Añade `AppDelegate` con `@UIApplicationDelegateAdaptor` para inicializar el delegado de notificaciones en `application(_:didFinishLaunchingWithOptions:)`. |
| `DoneTasks.swift` | Botón para la notificación de intervalo (10 s) y `DatePicker` para la notificación por calendario. |
| `ToDoList.swift` | Observa `scenePhase` y muestra un `Alert` con la acción escogida por el usuario en la notificación. |
