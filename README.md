# ToDo SwiftUI — Práctica 4: iCloud y CloudKit

Continuación de la ToDo app con servicios en la nube (**iCloud Key-Value Store**, **CloudKit**)

---

## Funcionalidades implementadas

### Parte obligatoria

**iCloud Key-Value Store — contador de tareas completadas**

El número de tareas completadas (`itemsTerminados`) se sincroniza automáticamente
con iCloud usando `NSUbiquitousKeyValueStore`. El valor se guarda cada vez que el
usuario marca tareas como hechas y se recupera al volver a abrir la app, por lo que
el contador persiste entre sesiones y entre dispositivos con la misma cuenta iCloud.
Se registra también un observador de cambios externos para actualizar el contador en
tiempo real si otro dispositivo modifica el valor mientras la app está activa.

**CloudKit — persistencia de tareas en la base de datos privada**

Las tareas pendientes se guardan y recuperan de la base de datos privada del usuario
en CloudKit (`privateCloudDatabase`). Al añadir una tarea se crea un registro de tipo
`Tarea` con el campo `nombre` en la nube. Al arrancar la app las tareas se cargan
desde CloudKit y se muestran en la lista. Cuando el usuario completa una tarea y
navega a la pantalla de hechas, el registro correspondiente se elimina de CloudKit
mediante una operación por lotes (`CKModifyRecordsOperation`) para evitar errores de
permisos que ocurren al encadenar múltiples borrados individuales.

### Parte opcional

**Base de datos pública — tareas compartidas**

Al añadir una tarea el usuario puede activar un toggle para publicarla en la base de
datos pública de CloudKit (`publicCloudDatabase`), haciéndola visible para todos los
usuarios de la app. Las tareas públicas se distinguen visualmente en la lista
mostrándose en azul con un icono de globo; en `ToDoRow` lo conseguimos com la propiedad `.foregroundStyle`. Al completar una tarea pública sólo se
elimina de la lista local; el registro en CloudKit se conserva porque puede pertenecer
a otro usuario y CloudKit no permite borrar registros ajenos.

**Pull-to-refresh**

Tirando hacia abajo en la lista de tareas se fuerza una recarga desde CloudKit,
actualizando tanto las tareas privadas como las públicas. Se consigue en `ToDoList` con la propiedad `.refreshable`.

---

## Estructura de los ficheros modificados / añadidos

| Fichero | Cambio |
|---|---|
| `ToDoItem.swift` | Añadidos `recordID: CKRecord.ID?` (vincula la tarea con su registro en CloudKit) y `publica: Bool` (parte opcional). |
| `CloudKitManager.swift` | **Nuevo.** Clase que centraliza todas las operaciones con CloudKit: carga, guardado y borrado por lotes en bases de datos privada y pública. |
| `ToDoModel.swift` | Integra `NSUbiquitousKeyValueStore` para `itemsTerminados` y `CloudKitManager` para la lista de tareas. Elimina los datos de prueba estáticos. |
| `ToDoSwiftUIApp.swift` | El modelo se mueve al `AppDelegate` para poder llamar a `synchronizeKVStore()` en `application(_:didFinishLaunchingWithOptions:)`. |
| `ToDoList.swift` | Añade carga inicial con `.task`, indicador de carga, sincronización del KV store al volver al primer plano y pull-to-refresh con `.refreshable`. |
| `ToDoRow.swift` | Las tareas públicas se muestran en azul con icono de globo. |
| `AddTask.swift` | Toggle para elegir si la tarea nueva se guarda en la base de datos privada o pública. |
