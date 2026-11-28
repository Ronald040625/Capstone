# Base de datos de CoreStream

[esquema_postgresql.sql](esquema_postgresql.sql) define las tablas, claves e
índices de la versión entregada. Puedes revisarlo o ejecutarlo sobre una base
PostgreSQL vacía. Es una referencia de creación inicial y no contiene datos.
Los modelos que usa la API están en
[backend/app/models.py](../Aplicaci%C3%B3n/backend/app/models.py).

| Área | Tablas |
| --- | --- |
| Usuarios y sesión | `users`, `session_tokens`, `push_devices` |
| Proyectos y tickets | `projects`, `epics`, `tickets`, `subtasks`, `ticket_events` |
| Incidencias | `incidents`, `incident_comments` |
| Plazos y notificaciones | `sla_records`, `notifications` |

## Uso local con SQLite

Al ejecutar `Aplicación/INICIAR_MVP.ps1` sin `DATABASE_URL`, la API genera
`corestream.db` en esta carpeta y carga datos de demostración si la base está
vacía. El archivo y sus temporales se excluyen de Git. Para conservar datos de
una copia anterior, detén el backend y copia su `backend/corestream.db` aquí
antes del primer arranque. Conserva el archivo original como respaldo.

## Despliegue con Neon

Configura `DATABASE_URL` en el proyecto Vercel con la conexión del PostgreSQL de
Neon. Al iniciar, la API crea las tablas faltantes con SQLAlchemy y carga los
datos de demostración si la base está vacía. Para reutilizar la base de Neon
actual, conserva la variable existente. El repositorio incluye el esquema.
Los datos del entorno compartido quedan en Neon.
