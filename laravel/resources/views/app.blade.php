<!doctype html>
<html lang="es">
  <head>
    <meta charset="UTF-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1.0" />
    <meta name="csrf-token" content="{{ csrf_token() }}" />
    <meta name="description" content="Connects certified electricians, gas, and locksmith technicians with clients in Bogotá for service booking, real-time location, chat, and secure payments." />
    <meta name="robots" content="noindex" />
    <title>Solvex Service Platform</title>
    @viteReactRefresh
    @vite('resources/js/main.tsx')
  </head>
  <body>
    <div id="root"></div>
  </body>
</html>
