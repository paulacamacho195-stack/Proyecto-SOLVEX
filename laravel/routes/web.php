<?php

use Illuminate\Support\Facades\Route;

// La aplicación React (SPA) se sirve para cualquier ruta que no sea /api ni /up
Route::view('/{any?}', 'app')->where('any', '^(?!api|up).*$');
