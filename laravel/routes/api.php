<?php

use App\Http\Controllers\Api\AuthController;
use App\Http\Controllers\Api\CatalogController;
use App\Http\Controllers\Api\ComplaintController;
use App\Http\Controllers\Api\ManagerController;
use App\Http\Controllers\Api\ServiceRequestController;
use Illuminate\Support\Facades\Route;

/*
|--------------------------------------------------------------------------
| API de Solvex  (prefijo /api)
|--------------------------------------------------------------------------
| Autenticación con tokens de Laravel Sanctum: enviar
| "Authorization: Bearer <token>" en las rutas protegidas.
*/

// Públicas
Route::get('/services', [CatalogController::class, 'services']);
Route::post('/auth/login', [AuthController::class, 'login'])->middleware('throttle:10,1');
Route::post('/auth/register', [AuthController::class, 'register'])->middleware('throttle:10,1');
Route::post('/auth/recover', [AuthController::class, 'recover'])->middleware('throttle:10,1');

// Autenticadas (cliente, técnico o gerente)
Route::middleware('auth:sanctum')->group(function () {
    Route::get('/auth/me', [AuthController::class, 'me']);
    Route::post('/auth/logout', [AuthController::class, 'logout']);

    Route::get('/specialists', [CatalogController::class, 'specialists']);
    Route::get('/job-offers', [CatalogController::class, 'jobOffers']);
    Route::get('/reviews', [CatalogController::class, 'reviews']);
    Route::post('/reviews', [CatalogController::class, 'storeReview']);

    Route::get('/service-requests', [ServiceRequestController::class, 'index']);
    Route::post('/service-requests', [ServiceRequestController::class, 'store']);
    Route::get('/service-requests/{code}', [ServiceRequestController::class, 'show']);
    Route::patch('/service-requests/{code}/status', [ServiceRequestController::class, 'updateStatus']);
    Route::patch('/service-requests/{code}/feedback', [ServiceRequestController::class, 'feedback']);
    Route::post('/service-requests/{code}/messages', [ServiceRequestController::class, 'storeMessage']);

    Route::get('/complaints', [ComplaintController::class, 'index']);
    Route::post('/complaints', [ComplaintController::class, 'store']);

    // Panel de gerencia
    Route::middleware('role:gerente')->prefix('manager')->group(function () {
        Route::get('/dashboard', [ManagerController::class, 'dashboard']);

        Route::get('/clients', [ManagerController::class, 'clients']);
        Route::patch('/clients/{code}', [ManagerController::class, 'updateClient']);

        Route::get('/technicians', [ManagerController::class, 'technicians']);
        Route::get('/technicians/{code}', [ManagerController::class, 'technician']);
        Route::patch('/technicians/{code}', [ManagerController::class, 'updateTechnician']);
        Route::patch('/technicians/{code}/documents/{document}', [ManagerController::class, 'updateDocument']);

        Route::get('/reports', [ManagerController::class, 'reports']);
        Route::patch('/reports/{code}', [ManagerController::class, 'updateReport']);

        Route::get('/audit', [ManagerController::class, 'audit']);
        Route::patch('/complaints/{code}', [ComplaintController::class, 'updateStatus']);
    });
});
