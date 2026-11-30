# Swift Invoice

**Swift Invoice** es una aplicación web para administrar clientes, empresas, productos, ventas, facturación y comprobantes fiscales. Está diseñada para ejecutarse en entornos locales o servidores web con PHP y utiliza MariaDB/MySQL como base de datos principal.

El proyecto combina una interfaz web administrativa, una API REST protegida por sesiones y operaciones de respaldo mediante MongoDB Atlas.

## Características

- Gestión de clientes y empresas.
- Catálogo de productos y precios.
- Registro y consulta de ventas.
- Generación de facturas y comprobantes en PDF.
- Configuración de tipos de negocio y regímenes fiscales.
- Historial y búsqueda de ventas, clientes y facturas.
- API REST para autenticación y operaciones principales.
- Registro de auditoría con disparadores de MariaDB/MySQL.
- Personalización visual de tamaño, acento y modo nocturno.
- Interfaz adaptable para equipos de escritorio y dispositivos móviles.
- Exportación y respaldo de información en formatos compatibles con Excel y PDF.

## Tecnologías

### Backend

- PHP 7.4 o superior
- MariaDB / MySQL
- PDO
- Sesiones PHP
- MongoDB Atlas y MongoDB PHP Library

### Frontend

- HTML5
- CSS3
- JavaScript
- Bootstrap 5
- DataTables
- SweetAlert2

### Generación de documentos

- mPDF
- Dompdf
- FPDF
- PhpSpreadsheet
- Endroid QR Code

Las dependencias PHP se gestionan con Composer y pueden consultarse en `composer.json`.

## Requisitos

- PHP 7.4 o superior.
- MariaDB o MySQL.
- Apache con `mod_rewrite` habilitado para la API REST.
- Extensión PDO MySQL.
- Extensión MongoDB, opcional para respaldos y integraciones con MongoDB Atlas.
- Composer.
- `mysqldump`, opcional para respaldos completos.

Para desarrollo local en Windows se recomienda XAMPP.

## Instalación local con XAMPP

1. Instala XAMPP y asegúrate de que Apache y MySQL estén activos.
2. Clona o copia el proyecto dentro de la carpeta pública de Apache:

```text
C:\xampp\htdocs\Proyecto-Swifty
```

3. Abre una terminal en la raíz del proyecto e instala las dependencias:

```bash
composer install
```

4. Crea la base de datos `swift_invoice_db` desde phpMyAdmin.
5. Importa el archivo `script.sql` en esa base de datos.
6. Inicia Apache y visita:

```text
http://localhost/Proyecto-Swifty
```

Si el proyecto está en otra ruta o carpeta, sustituye `Proyecto-Swifty` por el nombre utilizado en la publicación.

## Configuración

La aplicación puede conectarse a MariaDB/MySQL mediante variables de entorno. Si no se proporcionan, usa los valores de desarrollo:

| Variable | Valor predeterminado |
|---|---|
| `APP_ENV` | `development` |
| `DB_HOST` | `localhost` |
| `DB_PORT` | `3306` |
| `DB_NAME` | `swift_invoice_db` |
| `DB_USER` | `root` |
| `DB_PASSWORD` | Vacía |

Ejemplo para Apache o el entorno del sistema:

```text
APP_ENV=development
DB_HOST=localhost
DB_PORT=3306
DB_NAME=swift_invoice_db
DB_USER=usuario_mysql
DB_PASSWORD=contraseña_mysql
```

En producción no se permiten las credenciales locales predeterminadas. Debes configurar `DB_USER` y `DB_PASSWORD` explícitamente.

El proyecto puede leer un archivo `.env` en la raíz para las variables opcionales de MongoDB:

```text
MONGODB_URI=mongodb+srv://USUARIO:CONTRASEÑA@CLUSTER.mongodb.net/
MONGODB_DATABASE=swift_invoice
MONGODB_COLLECTION=user_snapshots
MONGODB_BACKUP_BUCKET=database_backups
MYSQLDUMP_BIN=C:\xampp\mysql\bin\mysqldump.exe
```

No debes publicar el archivo `.env` ni compartir cadenas de conexión que contengan credenciales.

## Ejecución

Con XAMPP, ejecuta:

1. Apache.
2. MySQL/MariaDB.
3. Abre `http://localhost/Proyecto-Swifty`.

También puede iniciarse temporalmente desde la raíz del proyecto:

```bash
php -S localhost:8000
```

Después visita `http://localhost:8000`. Esta opción sirve principalmente para pruebas locales y puede requerir configurar manualmente el enrutamiento de Apache para reproducciones completas.

## API REST

La especificación OpenAPI está disponible en [`openapi.yaml`](./openapi.yaml).

Con el proyecto en `/Proyecto-Swifty` y `mod_rewrite` activo, la API se sirve en:

```text
/Proyecto-Swifty/api/v1
```

Principales recursos:

- `POST /auth/login` y `POST /auth/logout`
- `GET /auth/csrf`
- `/clients`
- `/companies`
- `/products`
- `/sales`
- `/invoices`
- `/catalogs/business-types`
- `/catalogs/tax-regimes`

## Personalización visual

La interfaz permite ajustar desde la configuración global:

- Tamaño compacto, normal o grande.
- Acento azul o negro.
- Modo nocturno.

Las preferencias se guardan en el navegador. Los estilos se encuentran principalmente en `assets/css/` y los scripts generales en `assets/js/`.

## Estructura del proyecto

```text
auth/                  Inicio de sesión, registro y privacidad
api/                   API REST y demostraciones multifuente
assets/css/            Hojas de estilo
assets/js/             JavaScript del frontend
config/                Conexiones y configuración general
database/migrations/   Migraciones adicionales
includes/              Cabecera y pie compartidos
modules/               Clientes, empresas, ventas y facturas
scripts/               Respaldos y utilidades CLI
script.sql             Esquema principal y disparadores
openapi.yaml           Documentación de la API
vendor/                Dependencias instaladas por Composer
```

## Consideraciones de seguridad

- Publica la aplicación únicamente por HTTPS.
- Usa cuentas MySQL dedicadas con permisos mínimos.
- Protege `.env`, respaldos y cadenas de conexión.
- Mantén PHP, Composer, Apache y las dependencias actualizadas.
- Los registros de auditoría deben estar sujetos a una política de conservación.
- Las sesiones duran 30 minutos de inactividad.
- El sistema actual comparte los mismos permisos entre usuarios autenticados; todavía no implementa autorización por roles.
- El repositorio no debe contener contraseñas reales, datos fiscales ni información personal.
- Después de cambiar o exponer credenciales, revócalas y reemplázalas.

## Limitaciones conocidas

- La aplicación no incluye un sistema de roles ni permisos por función.
- MongoDB funciona principalmente como respaldo o integración demostrativa, no como espejo en tiempo real de MySQL.
- El proyecto utiliza rutas configuradas para Apache/XAMPP y puede requerir ajustes al desplegarse en otra estructura.
- Los respaldos manuales no sustituyen una política automática de respaldos del servidor.
- La auditoría de aplicación no reemplaza los registros y controles de auditoría del motor de base de datos.

## Contribución

1. Crea una rama desde la rama principal.
2. Realiza cambios pequeños y enfocados.
3. Verifica PHP con `php -l` en los archivos modificados.
4. Comprueba que la interfaz funcione en escritorio y móvil.
5. Abre un Pull Request con un resumen claro y evidencia visual cuando aplique.

## Equipo de trabajo

- Chávez Vega Manuel Isbac Mahalaleel
- Vazquez Lopez Martin Antonio
- Andrade Mireles Zeus Roberto
- Dominguez Navarro Axel Antonio
- Garcia Lopez Daniel Enrique
- Larios Gonzalez Cristian Omar

