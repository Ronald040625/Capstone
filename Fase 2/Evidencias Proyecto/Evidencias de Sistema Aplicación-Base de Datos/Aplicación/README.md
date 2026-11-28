# CoreStream

Proyecto Capstone del Equipo 7 con aplicación Flutter, API FastAPI y base de datos persistente.

## Despliegue en Vercel

El proyecto puede publicarse como una sola aplicación en Vercel:

- Flutter Web se sirve desde `public`.
- FastAPI atiende las rutas de datos bajo `/api` en el mismo dominio.
- Neon PostgreSQL conserva la información compartida entre dispositivos.

La compilación web para producción se genera con:

```powershell
flutter build web --release --dart-define=CS_API_URL=same-origin
```

Después se copia el contenido de `corestream_mobile\build\web` a `public`.
Si el proyecto Vercel se despliega desde GitHub, configura esta ruta como **Root Directory**:

```text
Fase 2/Evidencias Proyecto/Evidencias de Sistema Aplicación-Base de Datos/Aplicación
```

Si el despliegue es manual y el proyecto usa la raíz predeterminada, ejecuta la
CLI desde `Aplicación` y vincúlala al proyecto Vercel existente. Mantén
`DATABASE_URL` con la conexión de Neon y `SECRET_KEY` en las variables del
proyecto Vercel. La API crea las tablas faltantes y carga los datos de
demostración en una base vacía.

## Primera instalación en Windows

Necesitas Git, Python 3 (se recomienda 3.12 o 3.13), Flutter estable y Microsoft Edge.

Comprueba las herramientas disponibles:

```powershell
git --version
python --version
flutter --version
```

Si Flutter no está instalado, puedes dejarlo dentro de tu carpeta de usuario sin permisos de administrador:

```powershell
cd "$env:USERPROFILE"
git clone --depth 1 --branch stable https://github.com/flutter/flutter.git flutter
```

El lanzador detecta automáticamente Flutter en esa ubicación. La primera ejecución descarga componentes adicionales y puede tardar varios minutos.

Si instalaste Flutter o Python fuera del PATH, puedes indicar su ruta absoluta
mediante `CORESTREAM_FLUTTER` (archivo `flutter.bat`) o `CORESTREAM_PYTHON`
(archivo `python.exe`) en la misma sesión de PowerShell.

Clona CoreStream en el Escritorio:

```powershell
cd "$env:USERPROFILE\Desktop"
git clone https://github.com/Ronald040625/Capstone.git
cd Capstone
cd "Fase 2\Evidencias Proyecto\Evidencias de Sistema Aplicación-Base de Datos\Aplicación"
```

Inicia el proyecto:

```powershell
powershell -ExecutionPolicy Bypass -File .\INICIAR_MVP.ps1
```

Se abrirán dos ventanas de PowerShell: una para el backend y otra para Flutter. Deben permanecer abiertas mientras utilices CoreStream. El navegador se abre automáticamente cuando el backend está listo.

## Próximos inicios

```powershell
cd "$env:USERPROFILE\Desktop\Capstone"
git pull origin main
cd "Fase 2\Evidencias Proyecto\Evidencias de Sistema Aplicación-Base de Datos\Aplicación"
powershell -ExecutionPolicy Bypass -File .\INICIAR_MVP.ps1
```

## Comprobación rápida

El backend funciona correctamente si esta dirección muestra los usuarios de prueba:

```text
http://localhost:8000/users/
```

Si una pestaña antigua muestra un error, espera hasta ver `Application startup complete` en la ventana del backend y recarga el navegador con `Ctrl + R`.

## Base de datos

CoreStream crea `Base de datos\corestream.db`, junto a la carpeta `Aplicación`.
Cada computador mantiene su propia base local. Consulta el
[esquema y las instrucciones de base de datos](../Base%20de%20datos/README.md).

También se puede usar PostgreSQL configurando la variable `DATABASE_URL`.

No es necesario crear tablas manualmente. Al iniciar el backend se crean las tablas faltantes y se cargan los usuarios y datos iniciales cuando la base está vacía.

Para comprobar la conexión:

```text
http://localhost:8000/health
```

La respuesta esperada es:

```json
{"status":"ok","database":"connected"}
```

## Componentes

- `corestream_mobile`: aplicación Flutter.
- `backend`: API, autenticación y persistencia.
- `api`, `public` y `vercel.json`: publicación de la API y la aplicación web.
