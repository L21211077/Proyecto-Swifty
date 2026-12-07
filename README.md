# Swift Invoice

**Swift Invoice** es una aplicación web para administrar clientes, empresas, productos, ventas y facturas de demostración. Usa PHP y MySQL/MariaDB.

> **Importante:** Las facturas generadas por el sistema son de demostración; no son CFDI válidos. El QR y la cadena digital son ficticios, no usan CSD ni e.firma y no validan ante el SAT.

## Contenido

- [Módulos y capturas](#módulos-del-sistema-y-capturas)
- [Requisitos](#requisitos)
- [Instalación](#instalación)
- [API REST](#api-rest)
- [Demo MariaDB/MongoDB](#demo-de-cambios-incompletos-mariadbmongodb)
- [Respaldos en MongoDB Atlas](#respaldos-completos-en-mongodb-atlas)
- [Producción y seguridad](#configuración-de-producción-y-seguridad)


### Inicio

Pantalla de bienvenida y navegación principal del sistema.

<img width="3376" height="1304" alt="Inicio" src="https://github.com/user-attachments/assets/a2c55f02-9dbc-40cb-85d9-1bb16cef06d3" />


### Clientes

Registro y consulta de personas físicas, con datos de contacto, RFC y régimen fiscal.

<img width="3376" height="1304" alt="Clientes" src="https://github.com/user-attachments/assets/da05cf9c-0470-43c1-91de-987ad330a48e" />

<img width="3376" height="1304" alt="Nuevo Cliente" src="https://github.com/user-attachments/assets/6286fa18-d768-4289-91c1-a1dc7a32b393" />


### Empresas

Administración de empresas, forma legal (por ejemplo, S.A. de C.V. o S. de R.L. de C.V.) y régimen fiscal.

<img width="3366" height="1304" alt="Empresas" src="https://github.com/user-attachments/assets/6c6c2148-0116-46c2-97ab-9fbe6403e3f3" />

<img width="3388" height="1300" alt="Empresas Registradas" src="https://github.com/user-attachments/assets/62cc9bf9-9c13-4ad3-ae40-fb9b5d266187" />

<img width="3306" height="1300" alt="Agregar Empresa" src="https://github.com/user-attachments/assets/6f661002-431a-4496-8c6c-df7e9f2c0f04" />



### Ventas y notas de venta

Creación e impresión de ventas, selección de efectivo o transferencia digital, y tasas de IVA de 0%, 8% o 16%. Los productos y servicios se agregan desde el catálogo durante la venta.

<img width="3324" height="1302" alt="Ventas" src="https://github.com/user-attachments/assets/0c47baf5-f180-4ca2-a4bb-c73dbb0a81f1" />

<img width="3393" height="1302" alt="Ventas realizadas" src="https://github.com/user-attachments/assets/c75535d8-1752-4a88-9bde-1efd00ae163b" />

<img width="3360" height="1302" alt="Nueva Venta" src="https://github.com/user-attachments/assets/67d70da3-e744-4ef9-af99-62c2ac71d6be" />



### Facturas

Consulta y descarga en PDF, Excel y XML. Las facturas muestran el tipo de persona, el régimen fiscal y, para empresas, su forma legal. Los folios usan `F` para personas físicas y `M` para personas morales. El PDF incluye el QR y la cadena ficticios de demostración descritos arriba.

<img width="3374" height="1304" alt="Facturas" src="https://github.com/user-attachments/assets/6718ded3-ab04-45e9-9d20-0b99c82115d5" />

<img width="3376" height="1304" alt="Registros Facturas" src="https://github.com/user-attachments/assets/de9153ec-bec3-4b1a-803c-b4035c58094a" />

<img width="1608" height="1130" alt="Descarga Facturas" src="https://github.com/user-attachments/assets/fc2ae12f-7d8d-4de4-be94-530a4ec53b70" />


## Requisitos

- PHP 8.5 o superior, según la versión de `endroid/qr-code` fijada en `composer.lock`.
- Composer para instalar las dependencias PHP.
- MySQL o MariaDB.
- Servidor web como Apache o Nginx.

## Instalación

1. Clona el repositorio o descarga el proyecto.
2. Desde la raíz del proyecto, instala las dependencias:

   ```sh
   composer install
   ```

3. Crea una base de datos MySQL/MariaDB. En desarrollo local, la conexión predeterminada es `localhost:3306`, base `swift_invoice_db`, usuario `root` y contraseña vacía.
4. Importa `script.sql` para crear el esquema y los catálogos. No contiene cuentas ni transacciones de ejemplo. Si actualizas una base existente, aplica las migraciones pendientes de `database/migrations/`.
5. Configura el servidor web para apuntar a la carpeta del proyecto y abre Swift Invoice en el navegador.

## API REST

La especificación OpenAPI está en [`openapi.yaml`](./openapi.yaml). En el XAMPP local con el proyecto en `htdocs\Proyecto-Swifty` y `mod_rewrite` activo, la API se sirve bajo `/Proyecto-Swifty/api/v1`; sustituye `Proyecto-Swifty` por el nombre/ruta pública usada al desplegar:

- `GET /auth/csrf` entrega un token CSRF y establece la cookie de sesión.
- `POST /auth/login` inicia sesión; envía JSON y el token en `X-CSRF-Token`.
- `POST /auth/logout` cierra la sesión; requiere cookie y token CSRF.
- `/clients`, `/companies` y `/products` tienen operaciones de lectura y CRUD protegidas por sesión; las mutaciones requieren CSRF.
- `/sales` permite listar, consultar, crear y eliminar ventas. Los precios se obtienen del catálogo del servidor.
- `/invoices` permite listar y consultar facturas.
- `/catalogs/business-types` y `/catalogs/tax-regimes` exponen catálogos de solo lectura.

Las listas aceptan `limit` (1–100, predeterminado 20) y `offset` (predeterminado 0). La paginación se informa en `X-Total-Count`, `X-Limit` y `X-Offset`. Los errores usan una respuesta JSON común y códigos HTTP específicos.

La autenticación de la API utiliza la sesión PHP de la aplicación; no es una API de tokens para clientes externos. No se habilita CORS. Las peticiones de escritura deben conservar la cookie y enviar el token CSRF recibido para esa sesión. Las sesiones vencen tras 30 minutos de inactividad y los cuerpos JSON están limitados a 1 MiB.

## Demo de cambios incompletos MariaDB/MongoDB

[`api/multibase_demo.php`](./api/multibase_demo.php) usa `swift_invoice_db` por defecto y, en la acción `update`, actualiza el teléfono del usuario `8` a `6649998877`. Si MongoDB está desconectado, la escritura falla o el snapshot no contiene ese usuario, guarda una fila en `audit_log` con `modified_by = 'PENDIENTE_SNAPSHOT_MONGO'`. La URI de Atlas debe configurarse como `MONGODB_URI` (o `MONGO_URI`); no hay credenciales de MongoDB predeterminadas en el código. Para MariaDB usa `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` y `DB_PASSWORD` (también admite `DB_PASS` por compatibilidad).

Para probar el fallo sin cortar la conexión real de Atlas, configura en el `.env` local:

```dotenv
APP_ENV=development
MULTIBASE_DEMO_ALLOW_FAILURE_SIMULATION=true
MULTIBASE_DEMO_TEST_TOKEN=un-token-local-largo-y-aleatorio
```

La simulación solo está disponible en `development`, requiere el token en el encabezado `X-Demo-Test-Token` y no escribe en MongoDB. No habilites esta opción en producción. Consulta primero un ID existente con el cliente MariaDB:

```powershell
& "C:\xampp\mysql\bin\mysql.exe" --host=127.0.0.1 --user=root --database=swift_invoice_db --execute="SELECT id FROM users ORDER BY id;"
```

Con Apache/XAMPP iniciado, envía el ID y un teléfono de prueba desde PowerShell:

```powershell
$token = Read-Host "Token local de prueba"
$userId = 8
Invoke-RestMethod -Method Post `
  -Uri "http://localhost/swift_invoice/api/multibase_demo.php?action=update" `
  -Headers @{ "X-Demo-Test-Token" = $token } `
  -Body @{ simulate_mongo_failure = "1"; user_id = "$userId"; phone = "6641234567" }
```

Comprueba el registro en MariaDB:

```powershell
& "C:\xampp\mysql\bin\mysql.exe" --host=127.0.0.1 --user=root --database=swift_invoice_db --execute="SELECT id_audit, table_name, action_type, record_id, modified_by, modification_date FROM audit_log WHERE modified_by = 'PENDIENTE_SNAPSHOT_MONGO' ORDER BY id_audit DESC LIMIT 10;"
```

Si MariaDB requiere contraseña, añade `--password` para que el cliente la solicite. La acción normal sin simulación conserva el usuario `8`; en la simulación, usa un `user_id` existente y un teléfono de prueba.

Cuando Atlas vuelva a estar disponible, regenera el snapshot desde MariaDB y consulta el reporte integrado:

```powershell
php scripts\create_mongodb_snapshot.php
Invoke-RestMethod -Uri "http://localhost/swift_invoice/api/multibase_demo.php?action=report" | ConvertTo-Json -Depth 10
```

Si el teléfono coincide, el reporte muestra `SINCRONIZADO`. El registro pendiente de `audit_log` es histórico y no se marca automáticamente como resuelto.

## Respaldos completos en MongoDB Atlas

La conexión reutilizable [`getMongoDatabase`](./config/mongodb.php) usa la librería oficial `mongodb/mongodb`. La base de datos de Atlas predeterminada es `swift_invoice` y puede cambiarse con `MONGODB_DATABASE`. Para respaldar la base MySQL completa, el script CLI [`create_mongodb_backup.php`](./scripts/create_mongodb_backup.php) ejecuta `mysqldump` incluyendo estructura, datos, rutinas, triggers y eventos, y almacena el archivo `.sql` en MongoDB GridFS (`database_backups`, configurable con `MONGODB_BACKUP_BUCKET`). GridFS permite guardar respaldos mayores que el límite de 16 MB de un documento BSON. Es un respaldo manual puntual, no una réplica ni espejo en tiempo real: los cambios realizados después del respaldo no se reflejan en Atlas hasta la siguiente ejecución. El snapshot anterior de solo usuarios sigue disponible por separado en [`create_mongodb_snapshot.php`](./scripts/create_mongodb_snapshot.php); no lo uses como respaldo completo.

Habilita la extensión PHP `mongodb` compatible con tu versión de PHP e instala `mysqldump` (XAMPP incluye `C:\xampp\mysql\bin\mysqldump.exe`; el script lo detecta automáticamente en la instalación estándar). Configura las variables de MongoDB en el entorno de PHP o en el archivo `.env` de la raíz, y las variables de MySQL en el entorno del proceso PHP:

- `MONGODB_URI`: cadena de conexión de Atlas, incluyendo usuario y contraseña.
- `MONGODB_DATABASE`: base de datos de destino (opcional; predeterminada `swift_invoice`).
- `MONGODB_BACKUP_BUCKET`: bucket GridFS de respaldos (opcional; predeterminado `database_backups`).
- `MYSQLDUMP_BIN`: ruta al ejecutable `mysqldump` si no está en `PATH` (por ejemplo, `C:\xampp\mysql\bin\mysqldump.exe` en XAMPP).
- `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` y `DB_PASSWORD`: configuración de la base MySQL que se respaldará.

La conexión MySQL usa `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER` y `DB_PASSWORD`; en desarrollo, si no se configuran, usa `localhost:3306`, `swift_invoice_db`, usuario `root` y contraseña vacía. Ejecuta el respaldo manual desde la raíz del proyecto:

```sh
php scripts/create_mongodb_backup.php
```

Cada ejecución agrega un respaldo nuevo e imprime su ID de GridFS. Descárgalo sustituyendo `<ID>` por ese identificador:

```sh
php scripts/download_mongodb_backup.php <ID> respaldo.sql
```

Para restaurarlo, usa una instancia MySQL/MariaDB de recuperación y el cliente de la misma instalación (por ejemplo, en `cmd.exe`):

```cmd
C:\xampp\mysql\bin\mysql.exe --user=USUARIO --password < respaldo.sql
```

El dump contiene la estructura, datos y rutinas de esa base; no incluye usuarios/permisos globales del servidor MySQL. Protege los permisos de Atlas: los respaldos contienen todos los datos, incluidas credenciales y hashes almacenados en MySQL. No publiques el `.env` ni la URI/contraseñas. El script usa un archivo temporal de credenciales para `mysqldump` y lo elimina al terminar. Ejecuta periódicamente el comando según la frecuencia de respaldo que necesites; no se configura ni ejecuta automáticamente.

## Configuración de producción y seguridad

- Configura `APP_ENV=production`, `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` y `DB_SSL_CA` en el entorno de Apache/PHP. `DB_SSL_CA` debe señalar un certificado o bundle CA legible para verificar TLS con MySQL. En producción, la aplicación no acepta las credenciales locales predeterminadas.
- Usa un usuario MySQL dedicado con los permisos mínimos necesarios; no uses `root`.
- Publica el sitio solo por HTTPS. Configura PHP para `display_errors=Off` y `log_errors=On`, y protege los archivos de log.
- Las cookies de sesión usan `HttpOnly` y `SameSite=Lax`; se marcan `Secure` y se envía HSTS cuando PHP detecta una conexión HTTPS.
- El registro público se desactiva por defecto cuando `APP_ENV=production`. Para crear la primera cuenta, habilita `ALLOW_REGISTRATION=true` solo durante una ventana controlada y vuelve a desactivarlo al terminar.
- El formulario de registro está en [`auth/register.php`](./auth/register.php) y solicita correo electrónico, contraseña, confirmación de contraseña y aceptación explícita del aviso. Valida el formato y la disponibilidad del correo, exige una contraseña de al menos 8 caracteres con mayúsculas, minúsculas, números y símbolos, y muestra un indicador de fuerza (débil, media o segura). La contraseña permanece oculta mientras se escribe. La casilla de privacidad está desmarcada por defecto y es obligatoria; enlaza al [`Aviso de Privacidad`](./auth/privacy.php), que se abre en otra pestaña. Configura `PRIVACY_CONTROLLER_NAME` y `PRIVACY_CONTACT_EMAIL` con la identidad y el contacto reales de quien administra cada instalación. Las obligaciones y los plazos de conservación deben ajustarse a la jurisdicción aplicable.
- El límite de intentos de inicio de sesión usa la tabla `auth_login_attempts`. En instalaciones existentes ejecuta una vez [`20261104_auth_login_attempts.sql`](./database/migrations/20261104_auth_login_attempts.sql); las instalaciones nuevas la crean al importar `script.sql`.
- Los archivos `.htaccess` protegen rutas y archivos en Apache. Si se usa Nginx u otro servidor, aplica reglas equivalentes y habilita el enrutamiento de `/api/v1`.
- Los usuarios autenticados comparten los mismos permisos; el esquema actual no implementa roles. Antes de ofrecer acceso a varios perfiles, agrega autorización por rol y propiedad de datos.
- Revisa y anonimiza `script.sql` antes de importarlo en producción: puede contener registros de usuarios, clientes y transacciones. Eliminar datos del archivo actual no los quita de commits anteriores; si el repositorio estuvo compartido, rota las credenciales expuestas y limpia el historial de forma coordinada.

Estas medidas reducen riesgos comunes, pero no permiten garantizar que una aplicación sea “inhackeable”. Mantén PHP, dependencias y servidor actualizados, y realiza pruebas de seguridad antes de publicar el sistema.
