<?php

namespace Database\Seeders;

use App\Models\AuditEvent;
use App\Models\ChatMessage;
use App\Models\JobOffer;
use App\Models\NegativeReport;
use App\Models\Review;
use App\Models\Service;
use App\Models\ServiceRequest;
use App\Models\TechnicianProfile;
use App\Models\User;
use Illuminate\Database\Seeder;

/**
 * Datos iniciales idénticos a los que el prototipo React (App.tsx / MapView.tsx)
 * trae cargados en memoria: cuentas de demostración, técnicos, solicitudes,
 * reportes, historial, reseñas y ofertas del mapa.
 */
class SolvexSeeder extends Seeder
{
    /** Contraseña de demostración para las cuentas que el prototipo no traía con credenciales. */
    private const DEMO_PASSWORD = 'Solvex2025*';

    public function run(): void
    {
        $this->services();
        $this->users();
        $this->technicians();
        $this->requests();
        $this->reviews();
        $this->reports();
        $this->audit();
        $this->jobOffers();
    }

    private function services(): void
    {
        $rows = [
            ['Electricidad', 'Soluciones eléctricas seguras para cada espacio de tu hogar.',
                ['Reparación de cortocircuitos', 'Cambio de breakers', 'Iluminación LED', 'Acometidas y tableros eléctricos'],
                'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900',
                'Tablero eléctrico profesional con breakers y cableado organizado'],
            ['Gas', 'Instalación, diagnóstico y certificación para tu tranquilidad.',
                ['Detección y reparación de fugas', 'Mantenimiento de calentadores y boilers', 'Conversión de redes de gas', 'Certificación de redes residenciales'],
                'https://images.unsplash.com/photo-1676210134188-4c05dd172f89?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900',
                'Técnico realizando mantenimiento profesional a una red de gas'],
            ['Cerrajería', 'Acceso y protección profesional para tu vivienda o negocio.',
                ['Apertura de puertas', 'Cambio de guarda o bombín', 'Cerraduras inteligentes', 'Duplicado de llaves'],
                'https://images.unsplash.com/flagged/photo-1564767609213-c75ee685263a?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900',
                'Cerrajero instalando una manija y cerradura de seguridad'],
        ];

        foreach ($rows as [$name, $description, $items, $image, $alt]) {
            Service::updateOrCreate(['name' => $name], [
                'description' => $description, 'items' => $items, 'image_url' => $image, 'image_alt' => $alt,
            ]);
        }
    }

    private function users(): void
    {
        $users = [
            // login_id, code, nombre, email, teléfono, clave, rol, estado, creado, último acceso
            ['1985412478', 'CLI-0101', 'Carlos Ramírez', 'carlos@email.co', '310 555 0198', '1402', 'cliente', 'Activo', '2025-06-12 08:30', now()],
            ['CLI-0102', 'CLI-0102', 'Laura Martínez', 'laura@email.co', null, self::DEMO_PASSWORD, 'cliente', 'Activo', '2025-06-10 14:10', '2025-06-16 09:00'],
            ['CLI-0103', 'CLI-0103', 'Andrés Gómez', 'andres@email.co', null, self::DEMO_PASSWORD, 'cliente', 'Inactivo', '2025-05-02 11:40', null],
            ['0354', 'GER-0001', 'Laura Mendoza', 'gerencia@solvex.co', null, '1465', 'gerente', 'Activo', '2025-01-01 08:00', null],
            ['1254654874', 'TEC-0241', 'Javier Moreno', 'javier@solvex.co', '310 456 7821', '1210', 'técnico', 'Activo', '2025-06-08 09:20', null],
            ['TEC-0242', 'TEC-0242', 'María Vega', 'maria@solvex.co', '315 803 1149', self::DEMO_PASSWORD, 'técnico', 'Activo', '2025-06-16 15:45', null],
            ['TEC-0243', 'TEC-0243', 'Luis Herrera', 'luis@solvex.co', '300 228 9012', self::DEMO_PASSWORD, 'técnico', 'Activo', '2025-05-03 10:05', null],
        ];

        foreach ($users as [$login, $code, $name, $email, $phone, $password, $role, $status, $created, $last]) {
            $user = User::updateOrCreate(['login_id' => $login], [
                'code' => $code, 'name' => $name, 'email' => $email, 'phone' => $phone,
                'password' => $password, 'role' => $role, 'status' => $status, 'city' => 'Bogotá',
                'last_access_at' => $last,
            ]);
            $user->forceFill(['created_at' => $created, 'updated_at' => $created])->saveQuietly();
        }
    }

    private function technicians(): void
    {
        $techs = [
            ['TEC-0241', 'JM', 'Electricidad', 'Lucero Alto', 'Lucero Alto y barrios cercanos',
                'Técnico electricista certificado con 9 años de experiencia en instalaciones residenciales, tableros y diagnóstico de fallas.',
                4.9, 32, 'Disponible', 'Aprobado', 'Activo', 0, '',
                ['Multímetro digital', 'Pinza amperimétrica', 'Taladro percutor', 'Detector de voltaje'], [0, 1, 3],
                [['Documento de identidad', '2025-06-08', 'Válido'], ['Certificado profesional', '2025-06-08', 'Válido']]],
            ['TEC-0242', 'MV', 'Gas', 'Candelaria La Nueva', 'Candelaria La Nueva y Arborizadora',
                'Especialista en redes internas, detección de fugas y mantenimiento preventivo de calentadores.',
                4.8, 27, 'En Ruta', 'Pendiente', 'Pendiente de activación', 0, '',
                ['Detector de fugas', 'Manómetro', 'Llaves de tubería', 'Analizador de combustión'], [2, 1, 0],
                [['Documento de identidad', '2025-06-16', 'Pendiente'], ['Certificado profesional', '2025-06-16', 'Pendiente']]],
            ['TEC-0243', 'LH', 'Cerrajería', 'San Francisco', 'San Francisco y Meissen',
                'Cerrajero profesional para aperturas, cambios de guardas e instalación de cerraduras de seguridad.',
                4.7, 19, 'Ocupado', 'Rechazado', 'Pendiente de activación', 2, 'Certificado pendiente de corrección.',
                ['Kit de ganzúas', 'Extractor de cilindros', 'Taladro inalámbrico', 'Duplicadora portátil'], [3, 0, 2],
                [['Documento de identidad', '2025-05-03', 'Válido'], ['Certificado profesional', null, 'Pendiente']]],
        ];

        foreach ($techs as [$code, $initials, $specialty, $coverage, $detail, $description, $rating, $reviews,
            $availability, $verification, $account, $reports, $observation, $tools, $photos, $docs]) {
            $user = User::where('code', $code)->firstOrFail();
            $profile = TechnicianProfile::updateOrCreate(['user_id' => $user->id], [
                'specialty' => $specialty, 'initials' => $initials, 'coverage' => $coverage,
                'coverage_detail' => $detail, 'description' => $description, 'rating' => $rating,
                'reviews_count' => $reviews, 'availability' => $availability, 'verification' => $verification,
                'account_status' => $account, 'reports_count' => $reports, 'observation' => $observation,
                'tools' => $tools, 'photos' => $photos,
            ]);

            $profile->documents()->delete();
            foreach ($docs as [$name, $uploaded, $status]) {
                $profile->documents()->create([
                    'name' => $name, 'uploaded_at' => $uploaded, 'status' => $status, 'required' => true,
                ]);
            }
        }
    }

    private function requests(): void
    {
        $client = User::where('code', 'CLI-0101')->firstOrFail();
        $tech = TechnicianProfile::whereHas('user', fn ($q) => $q->where('code', 'TEC-0241'))->firstOrFail();

        $request = ServiceRequest::updateOrCreate(['code' => 'SVX-2025-0152'], [
            'group_id' => 'SVX-2025-0152',
            'client_id' => $client->id,
            'technician_id' => $tech->id,
            'service' => 'Electricidad',
            'description' => 'El breaker principal se baja cuando conecto la lavadora y se percibe olor a cable caliente cerca del tablero.',
            'address' => 'Barrio Lucero Alto, Calle 70 Sur #18-24',
            'latitude' => 4.5507,
            'longitude' => -74.1458,
            'contact_phone' => '310 555 0198',
            'contact_email' => 'carlos@email.co',
            'status' => 'Pendiente de revisión',
        ]);
        $request->forceFill(['created_at' => '2025-06-18 10:42', 'updated_at' => '2025-06-18 10:42'])->saveQuietly();

        $request->photos()->delete();
        $request->photos()->create([
            'url' => 'https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=700',
        ]);
    }

    private function reviews(): void
    {
        $tech = TechnicianProfile::whereHas('user', fn ($q) => $q->where('code', 'TEC-0241'))->firstOrFail();

        $rows = [
            ['Laura Martínez', 'LM', 5, '2025-06-12', 'Excelente servicio, muy puntual y profesional. Explicó la reparación y dejó todo limpio.'],
            ['Andrés Gómez', 'AG', 5, '2025-06-08', 'Solucionó el problema del tablero rápidamente. La comunicación fue clara desde el inicio.'],
            ['Camila Ruiz', 'CR', 4, '2025-05-29', 'Buen trabajo y atención amable. Volvería a contratar el servicio para futuros mantenimientos.'],
            ['Pedro Sánchez', 'PS', 5, '2025-05-18', 'Muy recomendado. Llegó a tiempo y el precio final coincidió con lo acordado.'],
        ];

        Review::where('technician_profile_id', $tech->id)->delete();
        foreach ($rows as [$name, $initials, $rating, $date, $comment]) {
            $review = Review::create([
                'technician_profile_id' => $tech->id, 'author_name' => $name, 'initials' => $initials,
                'rating' => $rating, 'comment' => $comment,
            ]);
            $review->forceFill(['created_at' => $date, 'updated_at' => $date])->saveQuietly();
        }
    }

    private function reports(): void
    {
        $rows = [
            ['REP-0081', '2025-06-17', 'CLI-0102', 'Laura Martínez', 'TEC-0243', 'Luis Herrera', 'SVX-2025-0141', 'Servicio incompleto', 'Alta', 'Nuevo', ''],
            ['REP-0079', '2025-06-10', 'CLI-0101', 'Carlos Ramírez', 'TEC-0243', 'Luis Herrera', 'SVX-2025-0133', 'Comunicación inadecuada', 'Media', 'En revisión', 'Se solicitó respuesta al técnico.'],
            ['REP-0074', '2025-06-02', null, 'Camila Ruiz', 'TEC-0242', 'María Vega', 'SVX-2025-0120', 'Cobro diferente al acordado', 'Baja', 'Resuelto', 'Acuerdo aclarado por ambas partes.'],
        ];

        foreach ($rows as [$code, $date, $clientCode, $client, $techCode, $tech, $service, $reason, $priority, $status, $notes]) {
            NegativeReport::updateOrCreate(['code' => $code], [
                'client_id' => $clientCode ? User::where('code', $clientCode)->value('id') : null,
                'technician_profile_id' => TechnicianProfile::whereHas('user', fn ($q) => $q->where('code', $techCode))->value('id'),
                'client_name' => $client, 'technician_name' => $tech, 'service_code' => $service,
                'reason' => $reason, 'priority' => $priority, 'status' => $status,
                'notes' => $notes, 'reported_at' => $date,
            ]);
        }
    }

    private function audit(): void
    {
        $rows = [
            ['AUD-101', '2025-06-18 10:42', 'Solicitud recibida', 'SVX-2025-0152', 'Pendiente'],
            ['AUD-100', '2025-06-17 16:18', 'Reporte negativo recibido', 'REP-0081', 'Nuevo'],
            ['AUD-099', '2025-06-16 15:45', 'Nuevo técnico registrado', 'TEC-0242', 'Pendiente'],
            ['AUD-098', '2025-06-12 08:30', 'Nuevo cliente registrado', 'CLI-0101', 'Activo'],
        ];

        foreach ($rows as [$code, $date, $type, $record, $status]) {
            AuditEvent::updateOrCreate(['code' => $code], [
                'event_type' => $type, 'record' => $record, 'status' => $status, 'occurred_at' => $date,
            ]);
        }
    }

    private function jobOffers(): void
    {
        $rows = [
            ['Electricidad', 'Lucero Alto', 'Se fue la luz de la cocina y los tomacorrientes producen chispas.', 'Disponible', 'Hoy, 2:00–5:00 p. m.', 4.5507, -74.1458, 4.9, 42, 'Excelente comunicación, información clara y trato respetuoso.'],
            ['Gas', 'Candelaria La Nueva', 'El calentador no enciende y necesito revisión preventiva de la red.', 'En Ruta', 'Mañana, 8:00–11:00 a. m.', 4.5658, -74.1512, 4.7, 28, 'Todo estaba preparado y el servicio se pudo realizar a tiempo.'],
            ['Cerrajería', 'Arborizadora Alta', 'Necesito cambiar la guarda principal e instalar una cerradura digital.', 'Ocupado', 'Sábado, 9:00 a. m.', 4.5732, -74.1595, 4.5, 17, 'Cliente verificado, amable y puntual durante la visita.'],
        ];

        foreach ($rows as $i => [$category, $address, $description, $availability, $schedule, $lat, $lng, $rating, $reviews, $latest]) {
            JobOffer::updateOrCreate(['id' => $i + 1], [
                'category' => $category, 'address' => $address, 'description' => $description,
                'availability' => $availability, 'schedule' => $schedule, 'latitude' => $lat,
                'longitude' => $lng, 'rating' => $rating, 'reviews_count' => $reviews, 'latest_review' => $latest,
            ]);
        }
    }
}
