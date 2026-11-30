# Solvex Service Platform — Laravel + MySQL (phpMyAdmin)

Proyecto original de Figma Make (React + Vite + Tailwind v4) integrado en **Laravel 12**,
con base de datos **MySQL/MariaDB** (administrable desde **phpMyAdmin**) y una API REST.

## Qué se hizo con el código del diseño

El frontend **no se modificó**. Los archivos son idénticos byte a byte a los del ZIP original;
solo cambiaron de carpeta (`src/` → `resources/js/`):

| Original (Figma Make)  | Laravel                          |
| ---------------------- | -------------------------------- |
| `src/App.tsx`          | `resources/js/App.tsx`           |
| `src/MapView.tsx`      | `resources/js/MapView.tsx`       |
| `src/main.tsx`         | `resources/js/main.tsx`          |
| `src/index.css`        | `resources/js/index.css`         |
| `src/assets/*`         | `resources/js/assets/*`          |
| `index.html`           | `resources/views/app.blade.php`  |
| `vite.config.ts`       | `vite.config.ts` (+ `laravel-vite-plugin`, sin plugins exclusivos de Figma) |

Laravel sirve la app React en cualquier ruta que no sea `/api/*` (`routes/web.php`).

## Requisitos

- PHP 8.2+ y Composer
- Node.js 20+ y npm
- MySQL/MariaDB con phpMyAdmin (XAMPP, WAMP, Laragon, MAMP…)

## Instalación (con XAMPP / phpMyAdmin)

1. Enciende **Apache** y **MySQL** en XAMPP.
2. Instala dependencias y prepara el entorno:
   ```bash
   composer install
   cp .env.example .env
   php artisan key:generate
   npm install
   ```
3. Crea la base de datos — elige **una** opción:

   **Opción A · Importar desde phpMyAdmin (sin comandos)**
   1. Abre `http://localhost/phpmyadmin`
   2. Pestaña **Importar** → elige `database/sql/solvex.sql` → **Continuar**.
      Crea la base `solvex`, todas las tablas y los datos iniciales.

   **Opción B · Con migraciones de Laravel**
   1. En phpMyAdmin crea una base de datos vacía llamada `solvex` (cotejamiento `utf8mb4_unicode_ci`).
   2. Ejecuta:
      ```bash
      php artisan migrate --seed
      ```

4. Revisa la conexión en `.env` (valores por defecto de XAMPP):
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=solvex
   DB_USERNAME=root
   DB_PASSWORD=
   ```
   > phpMyAdmin es solo la interfaz web de MySQL: Laravel se conecta directamente a MySQL
   > (puerto 3306) y por eso en phpMyAdmin verás las mismas tablas.
   > Si tu MySQL tiene contraseña o usa otro puerto, cámbialo aquí.
   > Para comprobar la conexión: `php artisan migrate:status`.

5. Arranca el proyecto (dos terminales):
   ```bash
   php artisan serve        # http://localhost:8000
   npm run dev              # Vite con recarga en caliente
   ```
   Para producción: `npm run build` y servir solo con `php artisan serve` / Apache.

## Cuentas de demostración

Son las mismas que traía el prototipo:

| Rol      | Usuario      | Contraseña |
| -------- | ------------ | ---------- |
| Cliente  | `1985412478` | `1402`     |
| Técnico  | `1254654874` | `1210`     |
| Gerente  | `0354`       | `1465`     |

Las demás cuentas sembradas (`CLI-0102`, `CLI-0103`, `TEC-0242`, `TEC-0243`) usan la
contraseña de demostración `Solvex2025*`. **Cámbialas o elimínalas antes de publicar.**

## Base de datos

Tablas principales (ver `database/migrations/`):

`users` (cliente/técnico/gerente) · `technician_profiles` · `technician_documents` ·
`services` · `job_offers` · `service_requests` · `service_request_photos` · `chat_messages` ·
`reviews` · `complaints` (PQR) · `negative_reports` · `audit_events` · `personal_access_tokens`
(+ `sessions`, `cache`, `jobs` de Laravel).

Los valores (roles, estados, especialidades) son exactamente los textos que usa `App.tsx`
(`"técnico"`, `"Pendiente de revisión"`, `"En Ruta"`, …) para que el frontend pueda
conectarse sin traducciones.

## API REST (`/api`)

Autenticación con Laravel Sanctum (`Authorization: Bearer <token>`).

| Método | Ruta | Acceso |
| ------ | ---- | ------ |
| GET | `/api/services` | público |
| POST | `/api/auth/login` · `/api/auth/register` | público |
| GET · POST | `/api/auth/me` · `/api/auth/logout` | autenticado |
| GET | `/api/specialists` · `/api/job-offers` · `/api/reviews` | autenticado |
| POST | `/api/reviews` | autenticado |
| GET/POST | `/api/service-requests` | cliente / técnico / gerente (cada uno ve lo suyo) |
| GET | `/api/service-requests/{code}` | participantes y gerente |
| PATCH | `/api/service-requests/{code}/status` · `/feedback` | participantes |
| POST | `/api/service-requests/{code}/messages` | cliente / técnico |
| GET/POST | `/api/complaints` | autenticado |
| GET | `/api/manager/dashboard` · `/clients` · `/technicians` · `/reports` · `/audit` | gerente |
| PATCH | `/api/manager/clients/{code}` · `/technicians/{code}` · `/technicians/{code}/documents/{id}` · `/reports/{code}` · `/complaints/{code}` | gerente |

Ejemplo:
```bash
curl -X POST http://localhost:8000/api/auth/login \
  -H "Accept: application/json" -H "Content-Type: application/json" \
  -d '{"login":"1985412478","password":"1402"}'
```

## Importante

El código de `App.tsx` se dejó intacto, así que las pantallas **siguen usando los datos en memoria del
prototipo** (se pierden al recargar). La base de datos y la API ya están listas y con los mismos
datos iniciales; conectar las pantallas a la API implica modificar `App.tsx` (reemplazar los
`useState(initial…)` por llamadas `fetch('/api/...')`).
