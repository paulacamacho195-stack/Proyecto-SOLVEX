import { useEffect, useState } from "react";
import { Bolt, Crosshair, Flame, KeyRound, LocateFixed } from "lucide-react";
import L from "leaflet";
import { Circle, MapContainer, Marker, Popup, TileLayer, useMap } from "react-leaflet";

const BOGOTA: [number, number] = [4.6097, -74.0817];

export type JobOffer = {
  id: number;
  category: "Electricidad" | "Gas" | "Cerrajería";
  address: string;
  description: string;
  availability: "Disponible" | "En Ruta" | "Ocupado";
  required: string;
  position: [number, number];
  rating: number;
  reviews: number;
  latestReview: string;
};

export const JOB_OFFERS: JobOffer[] = [
  { id: 1, category: "Electricidad", address: "Lucero Alto", description: "Se fue la luz de la cocina y los tomacorrientes producen chispas.", availability: "Disponible", required: "Hoy, 2:00–5:00 p. m.", position: [4.5507, -74.1458], rating: 4.9, reviews: 42, latestReview: "Excelente comunicación, información clara y trato respetuoso." },
  { id: 2, category: "Gas", address: "Candelaria La Nueva", description: "El calentador no enciende y necesito revisión preventiva de la red.", availability: "En Ruta", required: "Mañana, 8:00–11:00 a. m.", position: [4.5658, -74.1512], rating: 4.7, reviews: 28, latestReview: "Todo estaba preparado y el servicio se pudo realizar a tiempo." },
  { id: 3, category: "Cerrajería", address: "Arborizadora Alta", description: "Necesito cambiar la guarda principal e instalar una cerradura digital.", availability: "Ocupado", required: "Sábado, 9:00 a. m.", position: [4.5732, -74.1595], rating: 4.5, reviews: 17, latestReview: "Cliente verificado, amable y puntual durante la visita." },
];

const markerColors = { Electricidad: "#2563EB", Gas: "#FF6B00", Cerrajería: "#0A192F" };
const markerSymbols = {
  Electricidad: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="m13 2-7 12h6l-1 8 7-12h-6z"/></svg>',
  Gas: '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 22c4 0 7-3 7-7 0-5-4-8-7-13-1 5-7 7-7 13 0 4 3 7 7 7Zm0-3c-2 0-3-1-3-3s2-3 3-5c1 2 3 3 3 5s-1 3-3 3Z"/></svg>',
  Cerrajería: '<svg viewBox="0 0 24 24" aria-hidden="true"><circle cx="8" cy="15" r="4"/><path d="m11 12 9-9m-3 3 3 3m-6 0 3 3"/></svg>',
};

function createCategoryIcon(category: JobOffer["category"]) {
  return L.divIcon({
    className: "",
    html: `<div class="category-pin" style="--pin-color:${markerColors[category]}"><span>${markerSymbols[category]}</span></div>`,
    iconSize: [42, 52],
    iconAnchor: [21, 48],
  });
}

function LocateButton() {
  const map = useMap();
  const [loading, setLoading] = useState(false);

  const locate = () => {
    setLoading(true);
    navigator.geolocation?.getCurrentPosition(
      ({ coords }) => {
        map.flyTo([coords.latitude, coords.longitude], 15);
        setLoading(false);
      },
      () => {
        map.flyTo(BOGOTA, 13);
        setLoading(false);
      },
      { enableHighAccuracy: true },
    );
  };

  return (
    <button onClick={locate} className="absolute bottom-5 right-4 z-[500] grid h-11 w-11 place-items-center rounded-xl bg-white text-blue-700 shadow-lg hover:bg-blue-50 active:scale-95" title="Usar mi ubicación">
      <Crosshair size={20} className={loading ? "animate-spin" : ""} />
    </button>
  );
}

function FocusJob({ jobId }: { jobId?: number }) {
  const map = useMap();
  useEffect(() => {
    const job = JOB_OFFERS.find((item) => item.id === jobId);
    if (job) map.flyTo(job.position, 16, { duration: 0.8 });
  }, [jobId, map]);
  return null;
}

const userIcon = L.divIcon({
  className: "",
  html: '<div class="realtime-pin"><span></span></div>',
  iconSize: [28, 28],
  iconAnchor: [14, 14],
});

function FocusUser({ position }: { position: [number, number] }) {
  const map = useMap();
  useEffect(() => {
    map.flyTo(position, 14, { duration: 0.8 });
  }, [map, position]);
  return null;
}

export default function MapView({ focusJobId, onAccept, userPosition = [4.565, -74.15], locationLabel = "Tu ubicación actual" }: { focusJobId?: number; onAccept?: (job: JobOffer) => void; userPosition?: [number, number]; locationLabel?: string }) {
  return (
    <section className="relative h-[620px] overflow-hidden rounded-3xl border border-slate-100 bg-white shadow-sm">
      <div className="absolute left-4 right-4 top-4 z-[500] flex items-center gap-3 rounded-2xl bg-white/95 p-3 shadow-[0_10px_35px_rgba(10,25,47,.16)] backdrop-blur sm:left-6 sm:right-auto sm:w-[350px]">
        <span className="relative grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-blue-50 text-blue-600"><span className="absolute inset-2 animate-ping rounded-full bg-blue-300/60" /><LocateFixed size={19} className="relative" /></span>
        <div><p className="text-xs font-extrabold text-[#0A192F]">Ubicación detectada por GPS</p><p className="text-[11px] text-slate-500">Ciudad Bolívar · En tiempo real</p></div>
      </div>
      <div className="absolute bottom-5 left-4 z-[500] hidden rounded-2xl bg-white p-3.5 shadow-lg sm:block">
        <p className="mb-2 text-[11px] font-extrabold text-[#0A192F]">Especialidades</p>
        <div className="flex gap-3 text-[10px] font-semibold text-slate-500">
          <span className="flex items-center gap-1"><Bolt size={13} className="text-blue-600" /> Electricidad</span>
          <span className="flex items-center gap-1"><Flame size={13} className="text-[#FF6B00]" /> Gas</span>
          <span className="flex items-center gap-1"><KeyRound size={13} className="text-[#0A192F]" /> Cerrajería</span>
        </div>
      </div>
      <MapContainer center={[4.565, -74.15]} zoom={13} scrollWheelZoom zoomControl className="h-full w-full">
        <TileLayer
          attribution='&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>'
          url="https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png"
          referrerPolicy="strict-origin-when-cross-origin"
        />
        {JOB_OFFERS.map((job) => (
          <Marker key={job.id} position={job.position} icon={createCategoryIcon(job.category)}>
            <Popup minWidth={260}>
              <div className="map-popover">
                <div className="map-popover__top"><strong>{job.category}</strong><span className={job.availability === "Disponible" ? "status-available" : job.availability === "En Ruta" ? "status-route" : "status-busy"}>{job.availability}</span></div>
                <div className="map-rating"><b>{job.rating.toFixed(1)} ★</b><span>({job.reviews} reseñas)</span></div>
                <p>{job.description}</p>
                <div className="map-review"><span>Trabajo verificado</span>“{job.latestReview}”</div>
                <small>{job.required} · {job.address}</small>
                {onAccept && <button disabled={job.availability !== "Disponible"} onClick={() => onAccept(job)}>{job.availability === "Disponible" ? "Aceptar trabajo" : "No disponible"}</button>}
              </div>
            </Popup>
          </Marker>
        ))}
        <FocusJob jobId={focusJobId} />
        <Circle center={userPosition} radius={850} pathOptions={{ color: "#2563EB", fillColor: "#3B82F6", fillOpacity: 0.12, weight: 1.5 }} />
        <Marker position={userPosition} icon={userIcon}><Popup><strong>{locationLabel}</strong><br />GPS vinculado a la solicitud</Popup></Marker>
        <FocusUser position={userPosition} />
        <LocateButton />
      </MapContainer>
    </section>
  );
}
