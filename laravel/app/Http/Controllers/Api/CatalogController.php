<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Http\Resources\SpecialistResource;
use App\Models\JobOffer;
use App\Models\Review;
use App\Models\Service;
use App\Models\TechnicianProfile;
use Illuminate\Http\JsonResponse;
use Illuminate\Http\Request;
use Illuminate\Support\Str;

class CatalogController extends Controller
{
    /** Público: categorías de servicio de la página de inicio. */
    public function services(): JsonResponse
    {
        return response()->json(Service::orderBy('id')->get()->map(fn ($s) => [
            'name' => $s->name,
            'description' => $s->description,
            'items' => $s->items,
            'image' => $s->image_url,
            'imageAlt' => $s->image_alt,
        ]));
    }

    /** Catálogo de especialistas (filtro opcional ?specialty=Gas). */
    public function specialists(Request $request)
    {
        $query = TechnicianProfile::with('user')->orderBy('id');

        if ($request->filled('specialty') && $request->specialty !== 'Todas') {
            $query->where('specialty', $request->specialty);
        }

        return SpecialistResource::collection($query->get());
    }

    /** Ofertas de trabajo para el mapa. */
    public function jobOffers(): JsonResponse
    {
        return response()->json(JobOffer::orderBy('id')->get()->map(fn ($o) => [
            'id' => $o->id,
            'category' => $o->category,
            'address' => $o->address,
            'description' => $o->description,
            'availability' => $o->availability,
            'required' => $o->schedule,
            'position' => [$o->latitude, $o->longitude],
            'rating' => $o->rating,
            'reviews' => $o->reviews_count,
            'latestReview' => $o->latest_review,
        ]));
    }

    /** Reseñas (filtro opcional ?technician=TEC-0241). */
    public function reviews(Request $request): JsonResponse
    {
        $query = Review::orderByDesc('created_at')->orderByDesc('id');

        if ($request->filled('technician')) {
            $query->whereHas('technicianProfile.user', fn ($q) => $q->where('code', $request->technician));
        }

        return response()->json($query->get()->map(fn ($r) => [
            'id' => $r->id,
            'name' => $r->author_name,
            'initials' => $r->initials ?: Str::upper(Str::substr($r->author_name, 0, 2)),
            'rating' => $r->rating,
            'title' => $r->title,
            'text' => $r->comment,
            'date' => $r->created_at?->toIso8601String(),
        ]));
    }

    /** Crea una reseña (usuario autenticado). */
    public function storeReview(Request $request): JsonResponse
    {
        $data = $request->validate([
            'rating' => ['required', 'integer', 'between:1,5'],
            'comment' => ['required', 'string', 'max:2000'],
            'title' => ['nullable', 'string', 'max:255'],
            'name' => ['nullable', 'string', 'max:120'],
            'technician' => ['nullable', 'string', 'exists:users,code'],
            'service_request' => ['nullable', 'string', 'exists:service_requests,code'],
        ]);

        $name = $data['name'] ?? $request->user()->name;

        $review = Review::create([
            'user_id' => $request->user()->id,
            'technician_profile_id' => isset($data['technician'])
                ? TechnicianProfile::whereHas('user', fn ($q) => $q->where('code', $data['technician']))->value('id')
                : null,
            'service_request_id' => isset($data['service_request'])
                ? \App\Models\ServiceRequest::where('code', $data['service_request'])->value('id')
                : null,
            'author_name' => $name,
            'initials' => Str::upper(collect(preg_split('/\s+/', trim($name)))->filter()->take(2)->map(fn ($p) => Str::substr($p, 0, 1))->implode('')),
            'rating' => $data['rating'],
            'title' => $data['title'] ?? null,
            'comment' => $data['comment'],
        ]);

        return response()->json(['id' => $review->id], 201);
    }
}
