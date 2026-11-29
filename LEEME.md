# Solvex - App Flutter (Fase 1)

Incluye: Inicio, Iniciar sesión, Recuperar contraseña y Crear cuenta (cliente y técnico),
todo conectado a la API de Laravel y a la base de datos MySQL (phpMyAdmin).
Después de iniciar sesión aparece una pantalla provisional: los paneles de cliente,
técnico y gerente se construyen en las siguientes fases.

## 1. Actualizar Laravel (2 archivos)
Copia estos archivos dentro de tu proyecto Laravel, reemplazando los existentes:
- laravel\app\Http\Controllers\Api\AuthController.php  ->  solvex\app\Http\Controllers\Api\
- laravel\routes\api.php                               ->  solvex\routes\

## 2. Crear el proyecto Flutter
En una terminal (CMD o la de VS Code), en la carpeta donde quieras el proyecto:

    flutter create solvex_app

Luego copia nuestros archivos encima (ajusta la ruta de Solvex_Flutter_Fase1):

    xcopy /E /Y /I Solvex_Flutter_Fase1\flutter\lib solvex_app\lib
    xcopy /E /Y /I Solvex_Flutter_Fase1\flutter\assets solvex_app\assets
    copy /Y Solvex_Flutter_Fase1\flutter\pubspec.yaml solvex_app\pubspec.yaml
    rmdir /S /Q solvex_app\test

## 3. Permitir internet en Android
Abre  solvex_app\android\app\src\main\AndroidManifest.xml  y:
a) Justo ANTES de la línea  <application  agrega:

    <uses-permission android:name="android.permission.INTERNET"/>

b) Dentro de la etiqueta <application ...>  agrega este atributo:

    android:usesCleartextTraffic="true"

## 4. Instalar dependencias
    cd solvex_app
    flutter pub get

## 5. Encender el servidor (como siempre)
1. XAMPP: Start en MySQL.
2. En la carpeta del proyecto Laravel:  php artisan serve

## 6. Ejecutar la app
Emulador de Android (Android Studio > Device Manager > Play). Luego:

    flutter run

El emulador se conecta al servidor con http://10.0.2.2:8000 (ya configurado).

### Con un celular Android real
1. Celular y PC en la misma red Wi-Fi.
2. Laravel:  php artisan serve --host=0.0.0.0 --port=8000
3. Averigua la IP del PC (ipconfig, "Dirección IPv4"), por ejemplo 192.168.1.15.
4. flutter run --dart-define=API_URL=http://192.168.1.15:8000
5. Si no conecta, permite el puerto 8000 en el Firewall de Windows.

## Cuentas de prueba
Cliente 1985412478 / 1402  -  Técnico 1254654874 / 1210  -  Gerente 0354 / 1465
