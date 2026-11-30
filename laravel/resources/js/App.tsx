import { FormEvent, useEffect, useState } from "react";
import {
  ArrowRight,
  AlertCircle,
  Bell,
  Bolt,
  BriefcaseBusiness,
  Building2,
  Camera,
  Check,
  CheckCircle2,
  ChevronDown,
  CircleUserRound,
  ClipboardList,
  Clock3,
  History,
  Eye,
  EyeOff,
  FileCheck2,
  Flame,
  Headphones,
  Handshake,
  ImagePlus,
  KeyRound,
  LockKeyhole,
  LogOut,
  LocateFixed,
  MapPin,
  Menu,
  MessageCircle,
  Pencil,
  Phone,
  Search,
  RefreshCw,
  Send,
  ShieldCheck,
  Sparkles,
  Star,
  Settings2,
  Trash2,
  UploadCloud,
  UserRound,
  UsersRound,
  Wrench,
  X,
  XCircle,
} from "lucide-react";
import MapView, { JOB_OFFERS, type JobOffer } from "./MapView";
import solvexLogo from "./assets/solvex-logo.png";

type View = "home" | "login" | "register" | "dashboard";
type Role = "cliente" | "técnico" | "gerente";
type RegisterRole = "cliente" | "técnico";

type AccountCredentials = { password: string; role: Role; name: string; email: string };

const INITIAL_CREDENTIALS: Record<string, AccountCredentials> = {
  "1985412478": { password: "1402", role: "cliente", name: "Carlos Ramírez", email: "carlos@email.co" },
  "0354": { password: "1465", role: "gerente", name: "Laura Mendoza", email: "gerencia@solvex.co" },
  "1254654874": { password: "1210", role: "técnico", name: "Javier Moreno", email: "javier@solvex.co" },
};

const services = [
  {
    name: "Electricidad",
    description: "Soluciones eléctricas seguras para cada espacio de tu hogar.",
    items: ["Reparación de cortocircuitos", "Cambio de breakers", "Iluminación LED", "Acometidas y tableros eléctricos"],
    icon: Bolt,
    color: "bg-blue-50 text-blue-700",
    image: "https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900",
    imageAlt: "Tablero eléctrico profesional con breakers y cableado organizado",
  },
  {
    name: "Gas",
    description: "Instalación, diagnóstico y certificación para tu tranquilidad.",
    items: ["Detección y reparación de fugas", "Mantenimiento de calentadores y boilers", "Conversión de redes de gas", "Certificación de redes residenciales"],
    icon: Flame,
    color: "bg-orange-50 text-orange-600",
    image: "https://images.unsplash.com/photo-1676210134188-4c05dd172f89?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900",
    imageAlt: "Técnico realizando mantenimiento profesional a una red de gas",
  },
  {
    name: "Cerrajería",
    description: "Acceso y protección profesional para tu vivienda o negocio.",
    items: ["Apertura de puertas", "Cambio de guarda o bombín", "Cerraduras inteligentes", "Duplicado de llaves"],
    icon: KeyRound,
    color: "bg-sky-50 text-sky-700",
    image: "https://images.unsplash.com/flagged/photo-1564767609213-c75ee685263a?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=85&w=900",
    imageAlt: "Cerrajero instalando una manija y cerradura de seguridad",
  },
];

function Logo({ compact = false }: { compact?: boolean }) {
  return (
    <button
      className="flex items-center gap-2.5"
      onClick={() => window.scrollTo({ top: 0, behavior: "smooth" })}
      aria-label="Solvex, ir al inicio"
    >
      <span className={`${compact ? "h-12 w-16" : "h-14 w-20"} relative block shrink-0`} aria-hidden="true">
        <img src={solvexLogo} alt="" className="absolute inset-0 h-full w-full object-contain" />
      </span>
      <span className="sr-only">Solvex, soluciones inmediatas</span>
    </button>
  );
}

function ConfirmDialog({ title, message, confirmLabel, cancelLabel, destructive = false, onConfirm, onCancel }: { title: string; message: string; confirmLabel: string; cancelLabel: string; destructive?: boolean; onConfirm: () => void; onCancel: () => void }) {
  return (
    <div className="fixed inset-0 z-[5000] grid place-items-center bg-[#0A192F]/65 p-4 backdrop-blur-sm" role="dialog" aria-modal="true">
      <div className="w-full max-w-md rounded-3xl bg-white p-7 shadow-2xl">
        <span className={`grid h-12 w-12 place-items-center rounded-2xl ${destructive ? "bg-red-50 text-red-600" : "bg-blue-50 text-blue-700"}`}>{destructive ? <AlertCircle /> : <ShieldCheck />}</span>
        <h2 className="mt-5 text-xl font-extrabold text-[#0A192F]">{title}</h2>
        <p className="mt-2 text-sm leading-6 text-slate-600">{message}</p>
        <div className="mt-6 grid grid-cols-2 gap-3"><button onClick={onCancel} className="secondary-btn">{cancelLabel}</button><button onClick={onConfirm} className={`rounded-xl px-4 py-3 text-sm font-extrabold text-white ${destructive ? "bg-red-600 hover:bg-red-700" : "bg-[#FF6B00] hover:bg-orange-600"}`}>{confirmLabel}</button></div>
      </div>
    </div>
  );
}

function Home({ onNavigate }: { onNavigate: (view: View, registerRole?: RegisterRole) => void }) {
  const [mobileOpen, setMobileOpen] = useState(false);

  const scrollTo = (id: string) => {
    document.getElementById(id)?.scrollIntoView({ behavior: "smooth" });
    setMobileOpen(false);
  };

  return (
    <div className="min-h-screen bg-white text-slate-900">
      <header className="fixed inset-x-0 top-0 z-[1000] border-b border-slate-100 bg-white/95 backdrop-blur">
        <div className="mx-auto flex h-[76px] max-w-7xl items-center justify-between border border-black px-5 pb-2 pt-1 lg:px-8">
          <Logo />
          <nav className="hidden items-center gap-8 text-sm font-semibold text-slate-600 md:flex">
            <button onClick={() => scrollTo("inicio")} className="nav-link">Inicio</button>
            <button onClick={() => scrollTo("servicios")} className="nav-link">Servicios</button>
            <button onClick={() => scrollTo("proceso")} className="nav-link">Cómo funciona</button>
            <button onClick={() => scrollTo("cobertura")} className="nav-link">Cobertura</button>
          </nav>
          <div className="hidden items-center gap-3 md:flex">
            <button onClick={() => onNavigate("login")} className="px-4 py-2.5 text-sm font-bold text-[#0b376d]">
              Iniciar sesión
            </button>
            <button onClick={() => onNavigate("register")} className="primary-btn">
              Crear una cuenta
            </button>
          </div>
          <button className="rounded-xl p-2 text-[#092b57] md:hidden" onClick={() => setMobileOpen(!mobileOpen)} aria-label="Abrir menú">
            {mobileOpen ? <X /> : <Menu />}
          </button>
        </div>
        {mobileOpen && (
          <div className="border-t border-slate-100 bg-white p-5 md:hidden">
            <div className="flex flex-col gap-4 font-semibold">
              <button onClick={() => scrollTo("servicios")} className="text-left">Servicios</button>
              <button onClick={() => scrollTo("proceso")} className="text-left">Cómo funciona</button>
              <button onClick={() => onNavigate("login")} className="secondary-btn">Iniciar sesión</button>
              <button onClick={() => onNavigate("register")} className="primary-btn">Crear una cuenta</button>
            </div>
          </div>
        )}
      </header>

      <main>
        <section id="inicio" className="relative overflow-hidden bg-[#f7faff] pt-[76px]">
          <div className="absolute -left-20 top-28 h-64 w-64 rounded-full bg-blue-200/30 blur-3xl" />
          <div className="mx-auto grid min-h-[690px] max-w-7xl items-center gap-12 px-5 py-16 lg:grid-cols-[1.05fr_.95fr] lg:px-8 lg:py-20">
            <div className="relative z-10">
              <div className="mb-6 inline-flex items-center gap-2 rounded-full border border-blue-100 bg-white px-3.5 py-2 text-xs font-bold text-blue-700 shadow-sm">
                <MapPin size={14} className="text-orange-500" />
                Servicio exclusivo en Ciudad Bolívar, Bogotá
              </div>
              <h1 className="max-w-2xl text-[3.15rem] font-extrabold leading-[1.03] tracking-[-0.055em] text-[#092b57] sm:text-6xl lg:text-[4.4rem]">
                Tu hogar en buenas manos, <span className="text-orange-500">siempre.</span>
              </h1>
              <p className="mt-6 max-w-xl text-lg leading-8 text-slate-600">
                Encuentra técnicos verificados de electricidad, gas y cerrajería cerca de ti. Atención confiable cuando más la necesitas.
              </p>
              <div className="mt-9 flex flex-col gap-3 sm:flex-row">
                <button onClick={() => onNavigate("register")} className="primary-btn px-6 py-4 text-base">
                  Solicitar un servicio <ArrowRight size={18} />
                </button>
                <button onClick={() => scrollTo("proceso")} className="secondary-btn px-6 py-4 text-base">
                  ¿Cómo funciona?
                </button>
              </div>
              <div className="mt-10 flex flex-wrap gap-x-7 gap-y-3 text-sm font-semibold text-slate-600">
                {["Técnicos verificados", "Atención segura", "Soporte local"].map((item) => (
                  <span key={item} className="flex items-center gap-2">
                    <CheckCircle2 size={18} className="text-blue-600" /> {item}
                  </span>
                ))}
              </div>
            </div>

            <div className="relative mx-auto w-full max-w-[550px]">
              <div className="absolute -right-7 -top-7 h-36 w-36 rounded-[2.5rem] border-[18px] border-orange-100/70" />
              <div className="relative overflow-hidden rounded-[2.25rem] bg-[#0b376d] p-3 shadow-2xl shadow-blue-950/20">
                <img
                  src="https://images.unsplash.com/photo-1621905251189-08b45d6a269e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixid=M3w3Nzg4Nzd8MHwxfHNlYXJjaHwxfHxlbGVjdHJpY2lhbiUyMHdvcmtpbmd8ZW58MXx8fHwxNzkxMDU5OTc5fDA&ixlib=rb-4.1.0&q=80&w=1080"
                  alt="Técnico electricista certificado trabajando"
                  className="h-[500px] w-full rounded-[1.7rem] object-cover object-center"
                />
                <div className="absolute inset-x-3 bottom-3 rounded-b-[1.7rem] bg-gradient-to-t from-[#061c37]/95 via-[#061c37]/55 to-transparent px-7 pb-7 pt-28 text-white">
                  <div className="flex items-end justify-between gap-4">
                    <div>
                      <div className="flex items-center gap-2 text-sm font-semibold text-blue-100">
                        <ShieldCheck size={18} className="text-orange-400" /> Profesional verificado
                      </div>
                      <p className="mt-1 text-xl font-bold">Soluciones que dan tranquilidad</p>
                    </div>
                    <div className="flex rounded-xl bg-white/15 px-3 py-2 backdrop-blur">
                      {[1, 2, 3, 4, 5].map((n) => <Star key={n} size={14} className="fill-orange-400 text-orange-400" />)}
                    </div>
                  </div>
                </div>
              </div>
              <div className="absolute -left-8 top-12 hidden rounded-2xl bg-white p-4 shadow-xl sm:flex sm:items-center sm:gap-3">
                <div className="grid h-10 w-10 place-items-center rounded-full bg-emerald-50 text-emerald-600"><Check size={20} /></div>
                <div><p className="text-xs text-slate-500">Disponibles ahora</p><p className="font-extrabold text-[#092b57]">+24 técnicos</p></div>
              </div>
            </div>
          </div>
        </section>

        <section id="servicios" className="mx-auto max-w-7xl px-5 py-24 lg:px-8">
          <div className="mx-auto max-w-2xl text-center">
            <span className="eyebrow">Lo resolvemos por ti</span>
            <h2 className="section-title">Servicios para cuidar tu hogar</h2>
            <p className="section-copy">Profesionales certificados, atención cercana y la solución que necesitas en un solo lugar.</p>
          </div>
          <div className="mt-12 grid gap-5 md:grid-cols-3">
            {services.map(({ name, description, items, icon: Icon, color, image, imageAlt }) => (
              <article key={name} className="group overflow-hidden rounded-3xl border border-slate-100 bg-white shadow-[0_12px_45px_rgba(15,43,79,0.07)] transition hover:-translate-y-1 hover:shadow-xl">
                <div className="relative h-52 overflow-hidden">
                  <img src={image} alt={imageAlt} className="h-full w-full object-cover transition duration-500 group-hover:scale-105" />
                  <div className="absolute inset-0 bg-gradient-to-t from-[#0A192F]/75 via-transparent to-transparent" />
                  <div className={`absolute bottom-4 left-5 grid h-12 w-12 place-items-center rounded-2xl bg-white ${color.split(" ")[1]} shadow-lg`}><Icon size={24} /></div>
                </div>
                <div className="p-7">
                <h3 className="text-xl font-extrabold text-[#092b57]">{name}</h3>
                <p className="mt-3 leading-7 text-slate-600">{description}</p>
                <ul className="mt-5 space-y-2 border-t border-slate-100 pt-5">
                  {items.map((item) => (
                    <li key={item} className="flex items-start gap-2 text-sm leading-5 text-slate-600">
                      <CheckCircle2 size={16} className="mt-0.5 shrink-0 text-[#10B981]" /> {item}
                    </li>
                  ))}
                </ul>
                <button onClick={() => onNavigate("register")} className="mt-6 flex items-center gap-2 text-sm font-bold text-blue-700">
                  Solicitar ahora <ArrowRight size={16} className="transition group-hover:translate-x-1" />
                </button>
                </div>
              </article>
            ))}
          </div>
        </section>

        <section id="proceso" className="bg-[#092b57] py-24 text-white">
          <div className="mx-auto max-w-7xl px-5 lg:px-8">
            <div className="grid gap-14 lg:grid-cols-[.8fr_1.2fr] lg:items-center">
              <div>
                <span className="eyebrow !bg-white/10 !text-orange-300">Simple y seguro</span>
                <h2 className="mt-4 text-4xl font-extrabold tracking-[-0.04em]">La ayuda que necesitas en 3 pasos</h2>
                <p className="mt-5 leading-7 text-blue-100/80">Desde la solicitud hasta la calificación, mantienes el control y la comunicación directa.</p>
              </div>
              <div className="grid gap-4 sm:grid-cols-3">
                {[
                  ["01", "Cuéntanos", "Elige el servicio y comparte tu ubicación."],
                  ["02", "Conversa", "Aclara el problema con el técnico por chat."],
                  ["03", "Acuerda", "Confirma, coordina directamente y califica."],
                ].map(([n, title, text]) => (
                  <div key={n} className="rounded-3xl border border-white/10 bg-white/[.06] p-6">
                    <span className="text-sm font-extrabold text-orange-400">{n}</span>
                    <h3 className="mt-8 text-lg font-bold">{title}</h3>
                    <p className="mt-2 text-sm leading-6 text-blue-100/70">{text}</p>
                  </div>
                ))}
              </div>
            </div>
          </div>
        </section>

        <section id="cobertura" className="mx-auto max-w-7xl px-5 py-24 lg:px-8">
          <div className="overflow-hidden rounded-[2rem] bg-orange-500 px-7 py-12 text-white sm:px-12 lg:flex lg:items-center lg:justify-between">
            <div className="max-w-2xl">
              <p className="text-sm font-bold uppercase tracking-[.16em] text-orange-100">¿Eres técnico certificado?</p>
              <h2 className="mt-3 text-3xl font-extrabold tracking-tight sm:text-4xl">Haz crecer tu trabajo con Solvex</h2>
              <p className="mt-4 text-orange-50">Recibe solicitudes cercanas por una membresía mensual única de $20.000 COP.</p>
            </div>
            <button onClick={() => onNavigate("register", "técnico")} className="mt-7 inline-flex items-center gap-2 rounded-xl bg-white px-6 py-4 font-extrabold text-orange-600 shadow-lg lg:mt-0">
              Quiero unirme <ArrowRight size={18} />
            </button>
          </div>
        </section>
      </main>
      <Footer />
    </div>
  );
}

function AuthShell({ children, onHome }: { children: React.ReactNode; onHome: () => void }) {
  return (
    <div className="min-h-screen bg-[#f5f8fc]">
      <header className="border-b border-slate-100 bg-white">
        <div className="mx-auto flex h-[76px] max-w-7xl items-center justify-between px-5 lg:px-8">
          <div onClick={onHome}><Logo /></div>
          <button onClick={onHome} className="text-sm font-bold text-slate-500 hover:text-[#092b57]">Volver al inicio</button>
        </div>
      </header>
      {children}
    </div>
  );
}

function Login({ onNavigate, onLogin, credentials }: { onNavigate: (v: View) => void; onLogin: (role: Role, name: string) => void; credentials: Record<string, AccountCredentials> }) {
  const [user, setUser] = useState("");
  const [password, setPassword] = useState("");
  const [passwordVisible, setPasswordVisible] = useState(false);
  const [error, setError] = useState("");
  const [recoveryOpen, setRecoveryOpen] = useState(false);
  const [recoveryUser, setRecoveryUser] = useState("");
  const [recoveryError, setRecoveryError] = useState("");
  const [recoveryEmail, setRecoveryEmail] = useState("");

  const recoverPassword = (event: FormEvent) => {
    event.preventDefault();
    const match = credentials[recoveryUser.trim()];
    if (!match) {
      setRecoveryEmail("");
      setRecoveryError("No encontramos una cuenta asociada a esa identificación.");
      return;
    }
    const [localPart, domain] = match.email.split("@");
    const visibleStart = localPart.slice(0, Math.min(2, localPart.length));
    setRecoveryError("");
    setRecoveryEmail(`${visibleStart}${"*".repeat(Math.max(3, localPart.length - visibleStart.length))}@${domain}`);
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    const match = credentials[user.trim()];
    if (match && match.password === password) {
      onLogin(match.role, match.name);
      return;
    }
    // Cuentas guardadas en la base de datos (MySQL)
    try {
      const response = await fetch("/api/auth/login", {
        method: "POST",
        headers: { "Content-Type": "application/json", Accept: "application/json" },
        body: JSON.stringify({ login: user.trim(), password }),
      });
      if (response.ok) {
        const result = await response.json();
        onLogin(result.user.role, result.user.name);
        return;
      }
    } catch {
      // sin conexión con el servidor: se muestra el error de credenciales
    }
    setError("Usuario o contraseña incorrectos. Inténtalo nuevamente");
  };

  return (
    <AuthShell onHome={() => onNavigate("home")}>
      <main className="mx-auto grid min-h-[calc(100vh-76px)] max-w-6xl items-center gap-12 px-5 py-12 lg:grid-cols-2">
        <div className="hidden lg:block">
          <span className="eyebrow">Acceso seguro</span>
          <h1 className="mt-5 max-w-md text-5xl font-extrabold tracking-[-0.05em] text-[#092b57]">Bienvenido de nuevo a Solvex</h1>
          <p className="mt-5 max-w-md text-lg leading-8 text-slate-600">Tu rol se identifica automáticamente con tus credenciales. Sin pasos innecesarios.</p>
          <div className="mt-9 space-y-4">
            {["Datos protegidos", "Técnicos previamente verificados", "Soporte para Ciudad Bolívar"].map((item) => (
              <div key={item} className="flex items-center gap-3 font-semibold text-slate-700">
                <span className="grid h-9 w-9 place-items-center rounded-full bg-blue-100 text-blue-700"><Check size={17} /></span>{item}
              </div>
            ))}
          </div>
        </div>
        <div className="mx-auto w-full max-w-md rounded-[2rem] border border-slate-100 bg-white p-7 shadow-[0_25px_70px_rgba(9,43,87,.10)] sm:p-10">
          <div className="grid h-14 w-14 place-items-center rounded-2xl bg-blue-50 text-blue-700"><LockKeyhole /></div>
          <h2 className="mt-6 text-3xl font-extrabold tracking-tight text-[#092b57]">Iniciar sesión</h2>
          <p className="mt-2 text-sm text-slate-500">Ingresa tus datos para continuar.</p>
          <form onSubmit={submit} className="mt-8 space-y-5">
            <Field label="Usuario o identificación" value={user} onChange={(value) => { setUser(value); setError(""); }} placeholder="Ej. 1985412478" icon={<UserRound size={18} />} />
            <label className="block">
              <span className="mb-2 block text-sm font-bold text-slate-700">Contraseña</span>
              <span className="relative block">
                <KeyRound size={18} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
                <input
                  required
                  type={passwordVisible ? "text" : "password"}
                  value={password}
                  onChange={(event) => { setPassword(event.target.value); setError(""); }}
                  placeholder="Ingresa tu contraseña"
                  autoComplete="current-password"
                  className="w-full rounded-xl border border-slate-200 bg-white py-3 pl-11 pr-12 text-sm outline-none transition placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-100"
                />
                <button
                  type="button"
                  onClick={() => setPasswordVisible((visible) => !visible)}
                  className="absolute right-3 top-1/2 -translate-y-1/2 rounded-lg p-1 text-slate-400 hover:bg-slate-100 hover:text-[#0A192F]"
                  aria-label={passwordVisible ? "Ocultar contraseña" : "Mostrar contraseña"}
                  title={passwordVisible ? "Ocultar contraseña" : "Mostrar contraseña"}
                >
                  {passwordVisible ? <EyeOff size={18} /> : <Eye size={18} />}
                </button>
              </span>
              <button
                type="button"
                onClick={() => { setRecoveryUser(user); setRecoveryOpen(true); setRecoveryError(""); setRecoveryEmail(""); }}
                className="mt-2 block text-sm font-bold text-blue-700 hover:text-[#FF6B00]"
              >
                ¿Olvidaste tu contraseña?
              </button>
            </label>
            {error && <div className="flex gap-2 rounded-xl bg-red-50 p-3 text-sm font-medium text-red-700"><XCircle size={18} className="shrink-0" />{error}</div>}
            <button type="submit" className="primary-btn w-full justify-center py-3.5">Ingresar <ArrowRight size={18} /></button>
          </form>
          <p className="mt-7 text-center text-sm text-slate-500">¿Aún no tienes cuenta?{" "}<button onClick={() => onNavigate("register")} className="font-bold text-blue-700">Regístrate</button></p>
        </div>
      </main>
      {recoveryOpen && (
        <div className="fixed inset-0 z-[5000] grid place-items-center bg-[#0A192F]/65 p-4 backdrop-blur-sm" role="dialog" aria-modal="true" aria-labelledby="recovery-title">
          <div className="w-full max-w-md rounded-3xl bg-white p-7 shadow-2xl">
            <div className="flex items-start justify-between gap-4">
              <span className="grid h-12 w-12 place-items-center rounded-2xl bg-blue-50 text-blue-700"><RefreshCw size={22} /></span>
              <button type="button" onClick={() => setRecoveryOpen(false)} className="rounded-xl p-2 text-slate-400 hover:bg-slate-100 hover:text-[#0A192F]" aria-label="Cerrar recuperación"><X size={20} /></button>
            </div>
            <h2 id="recovery-title" className="mt-5 text-2xl font-extrabold text-[#0A192F]">Recuperar contraseña</h2>
            <p className="mt-2 text-sm leading-6 text-slate-600">Ingresa tu usuario o identificación. Validaremos la cuenta antes de enviar las instrucciones.</p>
            {recoveryEmail ? (
              <div className="mt-6">
                <div className="flex gap-3 rounded-2xl bg-emerald-50 p-4 text-sm text-emerald-800">
                  <CheckCircle2 size={20} className="shrink-0 text-[#10B981]" />
                  <p>Cuenta validada. Enviamos las instrucciones a <strong>{recoveryEmail}</strong>.</p>
                </div>
                <p className="mt-3 text-xs leading-5 text-slate-500">Este envío es simulado en el prototipo. La recuperación real requiere el servicio de correo del backend.</p>
                <button type="button" onClick={() => setRecoveryOpen(false)} className="primary-btn mt-6 w-full">Volver al inicio de sesión</button>
              </div>
            ) : (
              <form onSubmit={recoverPassword} className="mt-6">
                <Field label="Usuario o identificación" value={recoveryUser} onChange={(value) => { setRecoveryUser(value); setRecoveryError(""); }} placeholder="Ingresa tu identificación" icon={<UserRound size={18} />} />
                {recoveryError && <div className="mt-3 flex gap-2 rounded-xl bg-red-50 p-3 text-sm font-medium text-red-700"><XCircle size={18} className="shrink-0" />{recoveryError}</div>}
                <button type="submit" className="primary-btn mt-5 w-full">Validar y recuperar <ArrowRight size={18} /></button>
              </form>
            )}
          </div>
        </div>
      )}
    </AuthShell>
  );
}

function Field({ label, value, onChange, placeholder, type = "text", icon, required = true }: {
  label: string; value?: string; onChange?: (v: string) => void; placeholder: string; type?: string; icon?: React.ReactNode; required?: boolean;
}) {
  return (
    <label className="block">
      <span className="mb-2 block text-sm font-bold text-slate-700">{label}</span>
      <span className="relative block">
        {icon && <span className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400">{icon}</span>}
        <input type={type} required={required} value={value} onChange={(e) => onChange?.(e.target.value)} placeholder={placeholder}
          className={`w-full rounded-xl border border-slate-200 bg-white py-3 text-sm outline-none transition placeholder:text-slate-400 focus:border-blue-500 focus:ring-4 focus:ring-blue-100 ${icon ? "pl-11 pr-4" : "px-4"}`} />
      </span>
    </label>
  );
}

function PasswordField({ label, value, onChange, showStrength = false }: { label: string; value: string; onChange: (value: string) => void; showStrength?: boolean }) {
  const [visible, setVisible] = useState(false);
  const strength = Math.min(4, [value.length >= 8, /[A-Z]/.test(value), /\d/.test(value), /[^A-Za-z0-9]/.test(value)].filter(Boolean).length);
  const strengthLabel = ["Sin contraseña", "Débil", "Básica", "Buena", "Segura"][strength];
  const strengthColor = ["bg-slate-200", "bg-red-500", "bg-orange-500", "bg-amber-400", "bg-[#10B981]"][strength];

  return (
    <label className="block">
      <span className="mb-2 block text-sm font-bold text-slate-700">{label}</span>
      <span className="relative block">
        <KeyRound size={18} className="absolute left-3.5 top-1/2 -translate-y-1/2 text-slate-400" />
        <input
          required
          minLength={8}
          type={visible ? "text" : "password"}
          value={value}
          onChange={(event) => onChange(event.target.value)}
          placeholder="Mínimo 8 caracteres"
          className="w-full rounded-xl border border-slate-200 py-3 pl-11 pr-12 text-sm outline-none transition placeholder:text-slate-400 hover:border-slate-300 focus:border-blue-500 focus:ring-4 focus:ring-blue-100"
        />
        <button type="button" onClick={() => setVisible(!visible)} className="absolute right-3 top-1/2 -translate-y-1/2 rounded-lg p-1 text-slate-400 hover:bg-slate-100 hover:text-[#0A192F]" aria-label={visible ? "Ocultar contraseña" : "Mostrar contraseña"}>
          {visible ? <EyeOff size={18} /> : <Eye size={18} />}
        </button>
      </span>
      {showStrength && (
        <span className="mt-2 block">
          <span className="flex gap-1">{[1, 2, 3, 4].map((level) => <span key={level} className={`h-1 flex-1 rounded-full ${level <= strength ? strengthColor : "bg-slate-200"}`} />)}</span>
          <span className="mt-1 block text-right text-xs font-semibold text-slate-500">Seguridad: {strengthLabel}</span>
        </span>
      )}
    </label>
  );
}

type ClientRecord = {
  id: string;
  name: string;
  email: string;
  registeredAt: string;
  lastAccess: string;
  status: "Activo" | "Inactivo" | "Suspendido";
  city: string;
  requests: number;
  completed: number;
};

type TechnicianRecord = {
  id: string;
  name: string;
  email: string;
  phone: string;
  specialty: string;
  city: string;
  coverage: string;
  registeredAt: string;
  verification: "Pendiente" | "En revisión" | "Aprobado" | "Rechazado";
  account: "Pendiente de activación" | "Activo" | "Suspendido" | "Inactivo";
  rating: number | null;
  reports: number;
  documents: { name: string; uploadedAt: string; status: "Pendiente" | "Válido" | "Ilegible o incompleto"; required: boolean }[];
  observation: string;
};

function Register({ onNavigate, onRegister, initialRole = "cliente" }: { onNavigate: (v: View) => void; onRegister: (role: RegisterRole, data: { id: string; password: string; name: string; email: string; phone: string; specialty: string }) => void; initialRole?: RegisterRole }) {
  const [role, setRole] = useState<RegisterRole>(initialRole);
  const [fileError, setFileError] = useState("");
  const [success, setSuccess] = useState(false);
  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [passwordError, setPasswordError] = useState("");
  const [assignedUser, setAssignedUser] = useState("");
  const [form, setForm] = useState({ name: "", email: "", phone: "", specialty: "" });
  const needsDocs = role === "técnico";

  const validateFiles = (event: React.ChangeEvent<HTMLInputElement>) => {
    const files = Array.from(event.target.files ?? []);
    if (files.some((file) => file.type !== "application/pdf" && !file.name.toLowerCase().endsWith(".pdf"))) {
      event.target.value = "";
      setFileError("Solo aceptamos archivos en formato PDF.");
    } else {
      setFileError("");
    }
  };

  const submit = async (event: FormEvent) => {
    event.preventDefault();
    if (password !== confirmPassword) {
      setPasswordError("Las contraseñas no coinciden.");
      return;
    }
    if (!fileError) {
      setPasswordError("");
      try {
        // Guarda la cuenta en la base de datos (MySQL) y recibe el usuario asignado
        const response = await fetch("/api/auth/register", {
          method: "POST",
          headers: { "Content-Type": "application/json", Accept: "application/json" },
          body: JSON.stringify({ role, ...form, password }),
        });
        const result = await response.json().catch(() => ({}));
        if (!response.ok) {
          const firstError = result.errors ? (Object.values(result.errors)[0] as string[])[0] : "";
          setPasswordError(firstError || result.message || "No pudimos crear tu cuenta. Inténtalo nuevamente.");
          return;
        }
        const user = result.assignedUser as string;
        setAssignedUser(user);
        onRegister(role, { ...form, id: user, password });
        setSuccess(true);
      } catch {
        setPasswordError("No pudimos conectar con el servidor. Verifica que Laravel esté en ejecución.");
      }
    }
  };

  return (
    <AuthShell onHome={() => onNavigate("home")}>
      <main className="mx-auto max-w-4xl px-5 py-12">
        <div className="text-center">
          <span className="eyebrow">Únete a Solvex</span>
          <h1 className="mt-4 text-4xl font-extrabold tracking-[-0.04em] text-[#092b57]">Crea tu cuenta</h1>
          <p className="mt-3 text-slate-500">Selecciona el tipo de perfil que deseas registrar.</p>
        </div>
        <div className="mt-8 rounded-[2rem] border border-slate-100 bg-white p-5 shadow-[0_20px_65px_rgba(9,43,87,.08)] sm:p-9">
          <div className="grid grid-cols-2 gap-2 rounded-2xl bg-slate-100 p-1.5">
            {(["cliente", "técnico"] as RegisterRole[]).map((item) => (
              <button key={item} onClick={() => { setRole(item); setSuccess(false); }} className={`rounded-xl px-3 py-3 text-sm font-bold capitalize transition ${role === item ? "bg-white text-blue-700 shadow-sm" : "text-slate-500 hover:text-slate-800"}`}>
                {item}
              </button>
            ))}
          </div>
          {success ? (
            <div className="py-16 text-center">
              <span className="mx-auto grid h-16 w-16 place-items-center rounded-full bg-emerald-100 text-emerald-600"><CheckCircle2 size={32} /></span>
              <h2 className="mt-5 text-2xl font-extrabold text-[#092b57]">Registro recibido</h2>
              <p className="mx-auto mt-2 max-w-md text-slate-500">
                {needsDocs ? "Recibimos tus documentos y creamos tu acceso de Técnico. Te notificaremos por correo cuando finalice la validación." : "Tu cuenta de Cliente fue creada correctamente. Ya puedes iniciar sesión."}
              </p>
              <div className="mx-auto mt-6 max-w-md rounded-2xl border border-blue-100 bg-blue-50/70 p-5 text-left">
                <div className="flex items-start gap-3">
                  <Send size={20} className="mt-0.5 shrink-0 text-blue-700" />
                  <div>
                    <p className="text-sm font-extrabold text-[#0A192F]">Credenciales enviadas al correo</p>
                    <p className="mt-1 text-xs leading-5 text-slate-600">Enviamos tus datos de acceso a <strong>{form.email}</strong>. Guárdalos también desde aquí:</p>
                  </div>
                </div>
                <dl className="mt-4 grid gap-3 rounded-xl bg-white p-4 text-sm shadow-sm">
                  <div className="flex items-center justify-between gap-4">
                    <dt className="font-semibold text-slate-500">Usuario asignado</dt>
                    <dd className="font-extrabold text-[#0A192F]">{assignedUser}</dd>
                  </div>
                  <div className="flex items-center justify-between gap-4">
                    <dt className="font-semibold text-slate-500">Contraseña</dt>
                    <dd className="font-extrabold text-[#0A192F]">{password}</dd>
                  </div>
                </dl>
                <p className="mt-3 text-xs leading-5 text-slate-500">El correo es simulado en este prototipo. Estas credenciales son válidas durante la sesión actual.</p>
              </div>
              <button onClick={() => onNavigate("login")} className="primary-btn mx-auto mt-7">Iniciar sesión con mis credenciales</button>
            </div>
          ) : (
            <form onSubmit={submit} className="mt-8">
              <div className="grid gap-5 sm:grid-cols-2">
                <Field label="Nombre completo" value={form.name} onChange={(name) => setForm({ ...form, name })} placeholder="Nombre y apellido" icon={<CircleUserRound size={18} />} />
                <Field label="Correo electrónico" value={form.email} onChange={(email) => setForm({ ...form, email })} placeholder="nombre@correo.com" type="email" />
                <Field label="Teléfono" value={form.phone} onChange={(phone) => setForm({ ...form, phone })} placeholder="Número de contacto" type="tel" icon={<Phone size={18} />} />
                {needsDocs && (
                  <label className="block">
                    <span className="mb-2 block text-sm font-bold text-slate-700">Especialidad</span>
                    <select required value={form.specialty} onChange={(event) => setForm({ ...form, specialty: event.target.value })} className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm outline-none focus:border-blue-500">
                      <option value="">Selecciona una categoría</option>
                      <option>Electricidad</option><option>Gas</option><option>Cerrajería</option>
                    </select>
                  </label>
                )}
                <PasswordField label="Crear contraseña" value={password} onChange={setPassword} showStrength />
                <PasswordField label="Confirmar contraseña" value={confirmPassword} onChange={setConfirmPassword} />
              </div>
              {confirmPassword && (
                <p className={`mt-3 flex items-center gap-2 text-sm font-semibold ${password === confirmPassword ? "text-[#10B981]" : "text-red-600"}`}>
                  {password === confirmPassword ? <CheckCircle2 size={16} /> : <XCircle size={16} />}
                  {password === confirmPassword ? "Las contraseñas coinciden." : "Las contraseñas aún no coinciden."}
                </p>
              )}
              {passwordError && <p className="mt-3 flex items-center gap-2 text-sm font-semibold text-red-600"><XCircle size={16} />{passwordError}</p>}
              {needsDocs && (
                <div className="mt-7">
                  <div className="mb-3 flex items-center justify-between gap-3">
                    <span className="text-sm font-bold text-slate-700">Documentos de validación</span>
                    <span className="rounded-full bg-orange-50 px-3 py-1 text-xs font-bold text-orange-600">Solo PDF</span>
                  </div>
                  <label className="flex cursor-pointer flex-col items-center rounded-2xl border-2 border-dashed border-blue-200 bg-blue-50/40 px-5 py-8 text-center transition hover:border-blue-400">
                    <UploadCloud size={28} className="text-blue-600" />
                    <span className="mt-3 text-sm font-bold text-[#092b57]">Adjunta certificados, antecedentes y hoja de vida</span>
                    <span className="mt-1 text-xs text-slate-500">Puedes seleccionar varios archivos PDF</span>
                    <input required type="file" multiple accept=".pdf,application/pdf" onChange={validateFiles} className="sr-only" />
                  </label>
                  {fileError && <p className="mt-2 flex items-center gap-2 text-sm font-semibold text-red-600"><XCircle size={16} />{fileError}</p>}
                </div>
              )}
              {needsDocs && (
                <div className="mt-6 flex items-center justify-between rounded-2xl bg-orange-50 p-4">
                  <div className="flex items-center gap-3"><Sparkles className="text-orange-500" /><div><p className="text-sm font-bold text-slate-800">Membresía profesional</p><p className="text-xs text-slate-500">Pago posterior a la aprobación</p></div></div>
                  <p className="font-extrabold text-orange-600">$20.000 <span className="text-xs font-semibold">COP/mes</span></p>
                </div>
              )}
              <label className="mt-6 flex items-start gap-3 text-sm text-slate-500">
                <input required type="checkbox" className="mt-1 accent-blue-700" />
                Acepto los términos, el tratamiento de datos y la validación de identidad.
              </label>
              <button type="submit" className="primary-btn mt-7 w-full justify-center py-3.5">Crear mi cuenta <ArrowRight size={18} /></button>
            </form>
          )}
        </div>
      </main>
    </AuthShell>
  );
}

const availabilityStyles: Record<JobOffer["availability"], string> = {
  Disponible: "bg-emerald-50 text-[#10B981] ring-emerald-100",
  "En Ruta": "bg-amber-50 text-[#F59E0B] ring-amber-100",
  Ocupado: "bg-red-50 text-[#EF4444] ring-red-100",
};

function StarRating({ rating, reviews, compact = false }: { rating: number; reviews: number; compact?: boolean }) {
  return (
    <div className="flex flex-wrap items-center gap-1.5" aria-label={`${rating.toFixed(1)} de 5 estrellas, ${reviews} reseñas`}>
      <div className="flex">{[1, 2, 3, 4, 5].map((star) => <Star key={star} size={compact ? 13 : 15} className={star <= Math.round(rating) ? "fill-[#F59E0B] text-[#F59E0B]" : "fill-slate-200 text-slate-200"} />)}</div>
      <span className={`${compact ? "text-[11px]" : "text-xs"} font-extrabold text-[#0A192F]`}>{rating.toFixed(1)} ★</span>
      <span className={`${compact ? "text-[10px]" : "text-xs"} text-slate-400`}>({reviews} reseñas)</span>
    </div>
  );
}

function JobOfferCard({ job, active, onMap, onAccept }: { job: JobOffer; active: boolean; onMap: () => void; onAccept: () => void }) {
  const Icon = job.category === "Electricidad" ? Bolt : job.category === "Gas" ? Flame : KeyRound;
  return (
    <article className={`rounded-2xl border bg-white p-4 transition-all ${active ? "border-orange-300 shadow-lg shadow-orange-100" : "border-slate-200 hover:border-slate-300 hover:shadow-md"}`}>
      <div className="flex items-start justify-between gap-3">
        <div className="flex items-center gap-3">
          <span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-blue-50 text-blue-700"><Icon size={19} /></span>
          <div><p className="font-extrabold text-[#0A192F]">{job.category}</p><p className="flex items-center gap-1 text-xs text-slate-500"><MapPin size={12} />{job.address}</p></div>
        </div>
        <span className={`shrink-0 rounded-full px-2.5 py-1 text-[10px] font-extrabold ring-1 ${availabilityStyles[job.availability]}`}>{job.availability}</span>
      </div>
      <div className="mt-3"><StarRating rating={job.rating} reviews={job.reviews} compact /></div>
      <div className="mt-4">
        <p className="text-[11px] font-extrabold uppercase tracking-wider text-slate-400">Descripción del trabajo</p>
        <p className="mt-1.5 line-clamp-3 text-sm leading-6 text-slate-600">{job.description}</p>
      </div>
      <div className="mt-3 rounded-xl bg-slate-50 p-3">
        <div className="mb-1.5 flex items-center gap-1.5 text-[10px] font-extrabold uppercase tracking-wide text-[#10B981]"><ShieldCheck size={13} />Cliente verificado</div>
        <p className="text-xs italic leading-5 text-slate-500">“{job.latestReview}”</p>
      </div>
      <p className="mt-3 flex items-center gap-1.5 text-xs font-semibold text-slate-500"><Clock3 size={14} className="text-orange-500" />{job.required}</p>
      <div className="mt-4 grid grid-cols-2 gap-2">
        <button onClick={onMap} className="rounded-xl border border-slate-300 px-3 py-2.5 text-xs font-extrabold text-[#0A192F] hover:border-blue-500 hover:bg-blue-50 active:scale-[.98]">Ver en mapa</button>
        <button onClick={onAccept} disabled={job.availability !== "Disponible"} className="rounded-xl bg-[#FF6B00] px-3 py-2.5 text-xs font-extrabold text-white shadow-sm hover:bg-orange-600 active:scale-[.98] disabled:cursor-not-allowed disabled:bg-slate-300">Postularme</button>
      </div>
    </article>
  );
}

const workPhotos = [
  "https://images.unsplash.com/photo-1544724569-5f546fd6f2b5?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=700",
  "https://images.unsplash.com/photo-1621905251189-08b45d6a269e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=700",
  "https://images.unsplash.com/photo-1676210134188-4c05dd172f89?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=700",
  "https://images.unsplash.com/photo-1660330589693-99889d60181e?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&ixlib=rb-4.1.0&q=80&w=700",
];

type Specialist = {
  id: string;
  name: string;
  initials: string;
  phone: string;
  email: string;
  coverage: string;
  specialty: string;
  description: string;
  rating: number;
  reviews: number;
  status: JobOffer["availability"];
  tools: string[];
  photos: number[];
};

const specialists: Specialist[] = [
  { id: "TEC-0241", name: "Javier Moreno", initials: "JM", phone: "310 456 7821", email: "javier@solvex.co", coverage: "Lucero Alto y barrios cercanos", specialty: "Electricidad", description: "Técnico electricista certificado con 9 años de experiencia en instalaciones residenciales, tableros y diagnóstico de fallas.", rating: 4.9, reviews: 32, status: "Disponible", tools: ["Multímetro digital", "Pinza amperimétrica", "Taladro percutor", "Detector de voltaje"], photos: [0, 1, 3] },
  { id: "TEC-0242", name: "María Vega", initials: "MV", phone: "315 803 1149", email: "maria@solvex.co", coverage: "Candelaria La Nueva y Arborizadora", specialty: "Gas", description: "Especialista en redes internas, detección de fugas y mantenimiento preventivo de calentadores.", rating: 4.8, reviews: 27, status: "En Ruta", tools: ["Detector de fugas", "Manómetro", "Llaves de tubería", "Analizador de combustión"], photos: [2, 1, 0] },
  { id: "TEC-0243", name: "Luis Herrera", initials: "LH", phone: "300 228 9012", email: "luis@solvex.co", coverage: "San Francisco y Meissen", specialty: "Cerrajería", description: "Cerrajero profesional para aperturas, cambios de guardas e instalación de cerraduras de seguridad.", rating: 4.7, reviews: 19, status: "Ocupado", tools: ["Kit de ganzúas", "Extractor de cilindros", "Taladro inalámbrico", "Duplicadora portátil"], photos: [3, 0, 2] },
];

function SpecialistCatalog({ onSelect, onViewReviews }: { onSelect: (specialist: Specialist) => void; onViewReviews: () => void }) {
  const [filter, setFilter] = useState("Todas");
  const visible = specialists.filter((specialist) => filter === "Todas" || specialist.specialty === filter);

  return (
    <section id="specialists" className="mt-10 scroll-mt-28">
      <div className="flex flex-col justify-between gap-3 sm:flex-row sm:items-end">
        <div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Profesionales cerca de ti</p><h2 className="mt-1 text-2xl font-extrabold tracking-tight text-[#0A192F]">Especialistas verificados</h2><p className="mt-1 text-sm text-slate-500">Consulta su perfil, herramientas y trabajos antes de solicitar.</p></div>
        <div className="flex flex-wrap gap-2">{["Todas", "Electricidad", "Gas", "Cerrajería"].map((item) => <button key={item} onClick={() => setFilter(item)} className={`rounded-full px-3 py-2 text-xs font-extrabold ${filter === item ? "bg-[#0A192F] text-white" : "border border-slate-200 bg-white text-slate-500"}`}>{item}</button>)}</div>
      </div>
      <div className="mt-5 grid gap-5 md:grid-cols-2 xl:grid-cols-3">
        {visible.map((specialist) => (
          <article key={specialist.name} className="overflow-hidden rounded-3xl border border-slate-200 bg-white p-5 shadow-sm transition hover:-translate-y-1 hover:shadow-xl">
            <div className="flex items-start gap-3">
              <span className="grid h-14 w-14 shrink-0 place-items-center rounded-2xl bg-[#0A192F] text-sm font-extrabold text-white">{specialist.initials}</span>
              <div className="min-w-0 flex-1"><div className="flex flex-wrap items-center gap-2"><h3 className="font-extrabold text-[#0A192F]">{specialist.name}</h3><span className="flex items-center gap-1 rounded-full bg-blue-50 px-2 py-0.5 text-[10px] font-extrabold text-blue-700"><ShieldCheck size={11} />Verificado</span></div><StarRating rating={specialist.rating} reviews={specialist.reviews} compact /></div>
              <span className={`rounded-full px-2 py-1 text-[10px] font-extrabold ${availabilityStyles[specialist.status]}`}>{specialist.status}</span>
            </div>
            <div className="mt-5 flex snap-x gap-2 overflow-x-auto pb-1">
              {specialist.photos.map((photo, index) => <img key={`${specialist.name}-${photo}`} src={workPhotos[photo]} alt={`Trabajo realizado por ${specialist.name} ${index + 1}`} className="h-24 w-32 shrink-0 snap-start rounded-xl object-cover" />)}
            </div>
            <p className="mt-4 line-clamp-2 text-sm leading-6 text-slate-600">{specialist.description}</p>
            <div className="mt-4 flex flex-wrap gap-2">{specialist.tools.slice(0, 3).map((tool) => <span key={tool} className="rounded-full bg-slate-100 px-3 py-1.5 text-[11px] font-bold text-slate-600">{tool}</span>)}</div>
            <div className="mt-5 grid grid-cols-2 gap-2"><button onClick={onViewReviews} className="rounded-xl border border-slate-300 px-4 py-3 text-sm font-extrabold text-[#0A192F]">Reseñas</button><button onClick={() => onSelect(specialist)} className="rounded-xl bg-[#FF6B00] px-4 py-3 text-sm font-extrabold text-white hover:bg-orange-600 active:scale-[.98]">Ver perfil</button></div>
          </article>
        ))}
      </div>
    </section>
  );
}

type Review = { name: string; rating: number; date: string; text: string; initials: string };

const initialReviews: Review[] = [
  { name: "Laura Martínez", rating: 5, date: "12 jun 2025", text: "Excelente servicio, muy puntual y profesional. Explicó la reparación y dejó todo limpio.", initials: "LM" },
  { name: "Andrés Gómez", rating: 5, date: "8 jun 2025", text: "Solucionó el problema del tablero rápidamente. La comunicación fue clara desde el inicio.", initials: "AG" },
  { name: "Camila Ruiz", rating: 4, date: "29 may 2025", text: "Buen trabajo y atención amable. Volvería a contratar el servicio para futuros mantenimientos.", initials: "CR" },
  { name: "Pedro Sánchez", rating: 5, date: "18 may 2025", text: "Muy recomendado. Llegó a tiempo y el precio final coincidió con lo acordado.", initials: "PS" },
];

function ReviewsPanel() {
  const [reviews, setReviews] = useState(initialReviews);
  const [showAll, setShowAll] = useState(false);
  const [modalOpen, setModalOpen] = useState(false);
  const [rating, setRating] = useState(0);
  const [hoverRating, setHoverRating] = useState(0);
  const [reviewForm, setReviewForm] = useState({ name: "", title: "", comment: "" });
  const [reviewNotice, setReviewNotice] = useState("");

  const submitReview = (event: FormEvent) => {
    event.preventDefault();
    if (!rating) return;
    setReviews([{ name: reviewForm.name, rating, date: "Ahora", text: reviewForm.comment, initials: reviewForm.name.split(" ").map((part) => part[0]).join("").slice(0, 2).toUpperCase() }, ...reviews]);
    setReviewForm({ name: "", title: "", comment: "" });
    setRating(0);
    setModalOpen(false);
    setReviewNotice("La reseña quedó asociada localmente al prototipo durante esta sesión.");
    setTimeout(() => setReviewNotice(""), 4000);
  };

  return (
    <section id="reviews-panel" className="mt-10 scroll-mt-24">
      <div className="mb-5"><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Experiencias verificadas</p><h2 className="mt-1 text-2xl font-extrabold tracking-tight text-[#0A192F]">Calificaciones y Reseñas</h2></div>
      {reviewNotice && <div className="mb-4 flex items-center gap-2 rounded-xl bg-emerald-50 p-3 text-sm font-bold text-emerald-700"><CheckCircle2 size={17} />{reviewNotice}</div>}
      <div className="grid gap-5 lg:grid-cols-12">
        <div className="space-y-5 lg:col-span-8">
          <div className="relative aspect-video overflow-hidden rounded-3xl bg-slate-200">
            <img src={workPhotos[1]} alt="Trabajo eléctrico finalizado por especialista Solvex" className="h-full w-full object-cover" />
            <div className="absolute inset-x-0 bottom-0 flex items-end justify-between bg-gradient-to-t from-[#0A192F]/90 to-transparent p-6 pt-20 text-white"><div><p className="text-xs font-bold text-orange-300">Trabajo verificado</p><p className="mt-1 font-extrabold">Instalación y organización de tablero eléctrico</p></div><div className="text-right"><p className="text-4xl font-extrabold">4.8</p><StarRating rating={4.8} reviews={32} compact /></div></div>
          </div>
          <div className="max-h-[520px] space-y-3 overflow-y-auto pr-1">
            {(showAll ? reviews : reviews.slice(0, 3)).map((review, index) => (
              <article key={`${review.name}-${index}`} className="rounded-2xl border border-slate-200 bg-white p-5">
                <div className="flex items-start gap-3"><span className="grid h-11 w-11 shrink-0 place-items-center rounded-full bg-blue-100 text-xs font-extrabold text-blue-700">{review.initials}</span><div className="min-w-0 flex-1"><div className="flex flex-wrap items-center justify-between gap-2"><p className="font-extrabold text-[#0A192F]">{review.name}</p><span className="text-xs text-slate-400">{review.date}</span></div><div className="mt-1 flex">{[1, 2, 3, 4, 5].map((star) => <Star key={star} size={14} className={star <= review.rating ? "fill-[#F59E0B] text-[#F59E0B]" : "fill-slate-200 text-slate-200"} />)}</div><p className="mt-3 text-sm leading-6 text-slate-600">{review.text}</p></div></div>
              </article>
            ))}
          </div>
          <div className="grid gap-3 sm:grid-cols-2"><button onClick={() => setShowAll(!showAll)} className="rounded-xl border border-slate-300 bg-white px-4 py-3 text-sm font-extrabold text-[#0A192F] hover:bg-slate-50 active:scale-[.98]">{showAll ? "Mostrar menos" : "Ver todas las reseñas"}</button><button onClick={() => setModalOpen(true)} className="rounded-xl bg-[#FF6B00] px-4 py-3 text-sm font-extrabold text-white hover:bg-orange-600 active:scale-[.98]">Escribir una reseña</button></div>
        </div>
        <aside className="lg:col-span-4">
          <div className="sticky top-24 rounded-3xl border border-slate-200 bg-white p-6 shadow-sm">
            <p className="text-sm font-extrabold text-[#0A192F]">Resumen de puntuaciones</p>
            <div className="mt-4 flex items-end gap-3"><span className="text-5xl font-extrabold text-[#0A192F]">4.8</span><div><StarRating rating={4.8} reviews={32} compact /><p className="mt-1 text-[11px] text-slate-400">Basado en trabajos verificados</p></div></div>
            <div className="mt-6 space-y-3">{[[5, 78], [4, 16], [3, 4], [2, 2], [1, 0]].map(([stars, percent]) => <div key={stars} className="grid grid-cols-[28px_1fr_34px] items-center gap-2 text-xs"><span className="font-bold text-slate-600">{stars}★</span><span className="h-2 overflow-hidden rounded-full bg-slate-100"><span className="block h-full rounded-full bg-[#F59E0B]" style={{ width: `${percent}%` }} /></span><span className="text-right text-slate-400">{percent}%</span></div>)}</div>
            <div className="mt-7 border-t border-slate-100 pt-5"><p className="text-xs font-extrabold uppercase tracking-wider text-slate-400">Atributos destacados</p><div className="mt-3 space-y-3">{[["Puntualidad", "4.9"], ["Limpieza", "4.8"], ["Calidad", "4.9"]].map(([label, value]) => <div key={label} className="flex items-center justify-between"><span className="text-sm text-slate-600">{label}</span><span className="rounded-full bg-emerald-50 px-2.5 py-1 text-xs font-extrabold text-[#10B981]">{value}</span></div>)}</div></div>
          </div>
        </aside>
      </div>
      {modalOpen && (
        <div className="fixed inset-0 z-[4000] grid place-items-center bg-[#0A192F]/65 p-5 backdrop-blur-sm" role="dialog" aria-modal="true" aria-labelledby="review-title">
          <form onSubmit={submitReview} className="w-full max-w-lg rounded-3xl bg-white p-6 shadow-2xl sm:p-8">
            <div className="flex items-center justify-between"><div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Trabajo verificado</p><h3 id="review-title" className="mt-1 text-2xl font-extrabold text-[#0A192F]">Escribe tu opinión</h3></div><button type="button" onClick={() => setModalOpen(false)} className="rounded-xl p-2 text-slate-400 hover:bg-slate-100 hover:text-[#0A192F]"><X /></button></div>
            <div className="mt-6 space-y-5"><Field label="Nombre completo" value={reviewForm.name} onChange={(name) => setReviewForm({ ...reviewForm, name })} placeholder="Tu nombre y apellido" /><Field label="Correo electrónico / Título de la reseña" value={reviewForm.title} onChange={(title) => setReviewForm({ ...reviewForm, title })} placeholder="correo@ejemplo.com · Excelente servicio" /><label className="block"><span className="mb-2 block text-sm font-bold text-slate-700">Tu calificación</span><span className="flex gap-1">{[1, 2, 3, 4, 5].map((star) => <button key={star} type="button" onMouseEnter={() => setHoverRating(star)} onMouseLeave={() => setHoverRating(0)} onClick={() => setRating(star)} className="rounded-lg p-1 transition hover:scale-110 active:scale-95" aria-label={`${star} estrellas`}><Star size={30} className={star <= (hoverRating || rating) ? "fill-[#F59E0B] text-[#F59E0B]" : "fill-slate-200 text-slate-200"} /></button>)}</span></label><label className="block"><span className="mb-2 block text-sm font-bold text-slate-700">Comentario detallado</span><textarea required rows={5} value={reviewForm.comment} onChange={(event) => setReviewForm({ ...reviewForm, comment: event.target.value })} placeholder="Cuéntanos cómo fue el servicio recibido..." className="w-full resize-none rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none transition hover:border-slate-300 focus:border-blue-500 focus:ring-4 focus:ring-blue-100" /></label></div>
            {!rating && <p className="mt-3 text-xs font-semibold text-amber-600">Selecciona una puntuación para poder enviar.</p>}
            <div className="mt-6 grid grid-cols-2 gap-3"><button type="button" onClick={() => setModalOpen(false)} className="rounded-xl border border-slate-300 px-4 py-3 text-sm font-extrabold text-[#0A192F] hover:bg-slate-50 active:scale-[.98]">Cancelar</button><button type="submit" disabled={!rating} className="rounded-xl bg-[#FF6B00] px-4 py-3 text-sm font-extrabold text-white hover:bg-orange-600 active:scale-[.98] disabled:cursor-not-allowed disabled:bg-slate-300">Enviar</button></div>
          </form>
        </div>
      )}
    </section>
  );
}

type Complaint = { id: string; type: string; subject: string; date: string; status: "Recibido" | "En revisión" | "Resuelto" };

function ComplaintsPanel() {
  const [complaints, setComplaints] = useState<Complaint[]>([]);
  const [sentId, setSentId] = useState("");
  const [form, setForm] = useState({ type: "Queja", order: "", subject: "", details: "" });

  const submitComplaint = (event: FormEvent) => {
    event.preventDefault();
    const id = `PQR-2025-${String(185 + complaints.length).padStart(4, "0")}`;
    setComplaints([{ id, type: form.type, subject: form.subject, date: "Ahora", status: "Recibido" }, ...complaints]);
    setSentId(id);
    setForm({ type: "Queja", order: "", subject: "", details: "" });
  };

  const statusStyle: Record<Complaint["status"], string> = {
    Recibido: "bg-blue-50 text-blue-700",
    "En revisión": "bg-amber-50 text-amber-700",
    Resuelto: "bg-emerald-50 text-[#10B981]",
  };

  return (
    <section className="rounded-3xl border border-slate-200 bg-white p-5 shadow-sm sm:p-7">
      <div className="flex flex-col justify-between gap-4 border-b border-slate-100 pb-6 sm:flex-row sm:items-center">
        <div className="flex items-start gap-3"><span className="grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-orange-50 text-[#FF6B00]"><AlertCircle size={21} /></span><div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Canal confidencial</p><h2 className="mt-1 text-2xl font-extrabold tracking-tight text-[#0A192F]">Centro privado de soporte</h2><p className="mt-1 text-sm text-slate-500">Registra un caso y consulta su seguimiento de forma privada.</p></div></div>
        <span className="self-start rounded-full bg-blue-50 px-3 py-1.5 text-xs font-bold text-blue-700">Respuesta en 2–5 días hábiles</span>
      </div>
      <div className="mt-6 grid gap-7 lg:grid-cols-12">
        <form onSubmit={submitComplaint} className="space-y-4 lg:col-span-7">
          <div className="grid gap-4 sm:grid-cols-2">
            <label className="block"><span className="mb-2 block text-sm font-bold text-slate-700">Tipo de solicitud</span><select required value={form.type} onChange={(event) => setForm({ ...form, type: event.target.value })} className="w-full rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm outline-none hover:border-slate-300 focus:border-blue-500 focus:ring-4 focus:ring-blue-100"><option>Queja</option><option>Reclamo</option><option>Petición</option><option>Sugerencia</option></select></label>
            <Field label="Número de orden" value={form.order} onChange={(order) => setForm({ ...form, order })} placeholder="Ej. SVX-2025-0148" required={false} />
          </div>
          <Field label="Asunto" value={form.subject} onChange={(subject) => setForm({ ...form, subject })} placeholder="Describe brevemente el motivo" />
          <label className="block"><span className="mb-2 block text-sm font-bold text-slate-700">Detalle de la solicitud</span><textarea required rows={5} value={form.details} onChange={(event) => setForm({ ...form, details: event.target.value })} placeholder="Incluye fechas, servicio relacionado y toda la información que nos ayude a resolver el caso..." className="w-full resize-none rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none transition placeholder:text-slate-400 hover:border-slate-300 focus:border-blue-500 focus:ring-4 focus:ring-blue-100" /></label>
          <button type="submit" className="flex w-full items-center justify-center gap-2 rounded-xl bg-[#FF6B00] px-5 py-3.5 text-sm font-extrabold text-white hover:bg-orange-600 active:scale-[.99] sm:w-auto"><Send size={17} />Enviar solicitud</button>
          {sentId && <div className="flex items-start gap-3 rounded-2xl bg-emerald-50 p-4 text-sm text-emerald-800"><CheckCircle2 size={19} className="mt-0.5 shrink-0 text-[#10B981]" /><div><p className="font-extrabold">Solicitud registrada en el prototipo</p><p className="mt-1">Tu número de radicado es <strong>{sentId}</strong>. Se conservará durante esta sesión; no se ha enviado un correo real.</p></div></div>}
        </form>
        <div className="lg:col-span-5">
          <div className="rounded-2xl bg-[#F8FAFC] p-4 sm:p-5"><div className="flex items-center justify-between"><h3 className="font-extrabold text-[#0A192F]">Mis radicados</h3><span className="text-xs font-bold text-slate-400">{complaints.length} casos</span></div><div className="mt-4 space-y-3">{complaints.map((complaint) => <article key={complaint.id} className="rounded-xl border border-slate-200 bg-white p-4"><div className="flex items-center justify-between gap-3"><p className="text-xs font-extrabold text-blue-700">{complaint.id}</p><span className={`rounded-full px-2.5 py-1 text-[10px] font-extrabold ${statusStyle[complaint.status]}`}>{complaint.status}</span></div><p className="mt-2 text-sm font-bold text-[#0A192F]">{complaint.subject}</p><div className="mt-2 flex items-center justify-between text-[11px] text-slate-400"><span>{complaint.type}</span><span>{complaint.date}</span></div></article>)}{complaints.length === 0 && <div className="rounded-xl border border-dashed border-slate-200 bg-white p-6 text-center"><ShieldCheck className="mx-auto text-slate-300" /><p className="mt-2 text-sm font-bold text-slate-500">No tienes casos registrados</p><p className="mt-1 text-xs text-slate-400">Tus solicitudes privadas aparecerán aquí.</p></div>}</div></div>
        </div>
      </div>
    </section>
  );
}

function Dashboard({ role, name, onLogout }: { role: Role; name: string; onLogout: () => void }) {
  const [service, setService] = useState("Electricidad");
  const [notice, setNotice] = useState("");
  const [chatOpen, setChatOpen] = useState(false);
  const [message, setMessage] = useState("");
  const [messages, setMessages] = useState(["Hola, soy Daniel, técnico verificado de Solvex. ¿En qué puedo ayudarte?"]);
  const [focusJobId, setFocusJobId] = useState<number>();
  const [selectedJob, setSelectedJob] = useState<JobOffer | null>(null);
  const [supportOpen, setSupportOpen] = useState(false);
  const [userPosition, setUserPosition] = useState<[number, number]>([4.565, -74.15]);
  const [gpsLoading, setGpsLoading] = useState(false);
  const [updatedAt, setUpdatedAt] = useState("hace 1 min");
  const [techStatus, setTechStatus] = useState<JobOffer["availability"]>("Disponible");
  const [ratingFilter, setRatingFilter] = useState("all");
  const professional = role === "técnico";

  const refreshGps = () => {
    setGpsLoading(true);
    navigator.geolocation?.getCurrentPosition(
      ({ coords }) => {
        setUserPosition([coords.latitude, coords.longitude]);
        setUpdatedAt("ahora");
        setGpsLoading(false);
      },
      () => {
        setUpdatedAt("hace 1 min");
        setGpsLoading(false);
      },
      { enableHighAccuracy: true, maximumAge: 30000 },
    );
  };

  useEffect(() => {
    refreshGps();
  }, []);

  const visibleJobs = [...JOB_OFFERS]
    .filter((job) => ratingFilter === "all" || job.rating >= 4.5)
    .sort((a, b) => ratingFilter === "top" ? b.rating - a.rating : a.id - b.id);

  const requestService = () => {
    setNotice(`Tu solicitud de ${service.toLowerCase()} fue creada. Notificaremos a los técnicos cercanos.`);
    setTimeout(() => setNotice(""), 5000);
  };

  return (
    <div className="min-h-screen bg-[#f4f7fb] text-slate-800">
      <header className="sticky top-0 z-[1000] border-b border-slate-100 bg-white">
        <div className="mx-auto flex h-[72px] max-w-[1440px] items-center justify-between px-5 lg:px-8">
          <Logo compact />
          <div className="flex items-center gap-3">
            <button onClick={() => setNotice("Tienes actividad reciente en tus solicitudes y conversaciones.")} className="relative rounded-xl bg-slate-50 p-2.5 text-slate-500" title="Ver notificaciones"><Bell size={19} /><span className="absolute right-2 top-2 h-2 w-2 rounded-full bg-orange-500" /></button>
            <div className="hidden text-right sm:block"><p className="text-sm font-bold text-[#092b57]">{name}</p><p className="text-xs capitalize text-slate-500">{role}</p></div>
            <span className="grid h-10 w-10 place-items-center rounded-full bg-blue-100 font-extrabold text-blue-700">{name.charAt(0)}</span>
            <button onClick={onLogout} title="Cerrar sesión" className="rounded-xl p-2 text-slate-400 hover:bg-red-50 hover:text-red-500"><LogOut size={19} /></button>
          </div>
        </div>
      </header>

      <main className="mx-auto max-w-[1440px] px-5 py-8 lg:px-8">
        <div className="mb-7 flex flex-col justify-between gap-4 sm:flex-row sm:items-end">
          <div><p className="text-sm font-bold text-orange-500">Panel de {role}</p><h1 className="mt-1 text-3xl font-extrabold tracking-tight text-[#092b57]">Hola, {name.split(" ")[0]}</h1><p className="mt-1 text-sm text-slate-500">Gestiona tus servicios en Ciudad Bolívar.</p></div>
          {role === "cliente" && <button onClick={() => setSupportOpen(true)} className="flex items-center gap-2 self-start rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-extrabold text-[#0A192F] shadow-sm hover:border-blue-200 hover:bg-blue-50 active:scale-[.98]"><Headphones size={17} className="text-blue-600" />Soporte privado</button>}
          {professional && <div className="flex flex-wrap items-center gap-3"><button onClick={() => setTechStatus(techStatus === "Disponible" ? "En Ruta" : techStatus === "En Ruta" ? "Ocupado" : "Disponible")} className={`flex items-center gap-2 rounded-2xl px-4 py-3 text-sm font-extrabold ring-1 transition active:scale-[.98] ${availabilityStyles[techStatus]}`}><span className="h-2.5 w-2.5 animate-pulse rounded-full bg-current" />{techStatus}<ChevronDown size={15} /></button><div className="flex items-center gap-3 rounded-2xl border border-orange-100 bg-orange-50 px-4 py-3"><Sparkles size={19} className="text-orange-500" /><div><p className="text-xs text-slate-500">Membresía activa</p><p className="text-sm font-extrabold text-orange-600">$20.000 COP / mes</p></div></div></div>}
        </div>

        {role === "gerente" ? (
          <AdminPanel superAdmin={false} />
        ) : (
          <>
            <div className="grid gap-5 lg:grid-cols-[390px_1fr]">
              <aside className="space-y-5">
                <div className="rounded-2xl border border-blue-100 bg-white p-4 shadow-sm">
                  <div className="flex items-start gap-3"><span className="relative grid h-11 w-11 shrink-0 place-items-center rounded-xl bg-blue-50 text-blue-600"><span className="absolute inset-2 animate-ping rounded-full bg-blue-300/50" /><LocateFixed size={20} className="relative" /></span><div className="min-w-0 flex-1"><div className="flex items-center gap-2"><p className="text-sm font-extrabold text-[#0A192F]">Ubicación detectada por GPS</p><span className="h-2 w-2 rounded-full bg-[#10B981]" /></div><p className="mt-1 text-xs leading-5 text-slate-500">Ciudad Bolívar, Bogotá · Actualizado {updatedAt}</p></div></div>
                  <button onClick={refreshGps} className="mt-3 flex w-full items-center justify-center gap-2 rounded-xl border border-blue-200 px-3 py-2.5 text-xs font-extrabold text-blue-700 hover:bg-blue-50 active:scale-[.98]"><RefreshCw size={15} className={gpsLoading ? "animate-spin" : ""} />Recalibrar / Actualizar GPS</button>
                </div>
                {professional ? (
                  <div>
                    <div className="mb-3 flex items-end justify-between"><div><p className="text-xs font-extrabold uppercase tracking-wider text-orange-500">Ofertas cercanas</p><h2 className="mt-1 text-xl font-extrabold text-[#0A192F]">Panel de trabajo</h2></div><span className="rounded-full bg-blue-50 px-2.5 py-1 text-xs font-bold text-blue-700">{visibleJobs.length} nuevas</span></div>
                    <select value={ratingFilter} onChange={(event) => setRatingFilter(event.target.value)} className="mb-3 w-full rounded-xl border border-slate-200 bg-white px-3 py-2.5 text-xs font-bold text-slate-600 outline-none hover:border-slate-300 focus:border-blue-500">
                      <option value="all">Todas las calificaciones</option><option value="top">Mejor calificados (4.5+ ★)</option>
                    </select>
                    <div className="max-h-[550px] space-y-3 overflow-y-auto pr-1">
                      {visibleJobs.map((job) => <JobOfferCard key={job.id} job={job} active={focusJobId === job.id} onMap={() => setFocusJobId(job.id)} onAccept={() => setSelectedJob(job)} />)}
                    </div>
                  </div>
                ) : (
                  <div className="rounded-3xl bg-[#0A192F] p-6 text-white shadow-lg shadow-blue-950/10">
                    <p className="text-xs font-bold uppercase tracking-[.15em] text-blue-200">¿Qué necesitas?</p>
                    <h2 className="mt-2 text-xl font-extrabold">Solicita ayuda ahora</h2>
                    <div className="mt-5 space-y-2">
                      {services.map(({ name: item, icon: Icon }) => (
                        <button key={item} onClick={() => setService(item)} className={`flex w-full items-center gap-3 rounded-xl px-3.5 py-3 text-sm font-bold transition active:scale-[.99] ${service === item ? "bg-white text-[#0A192F]" : "bg-white/[.07] text-blue-100 hover:bg-white/10"}`}>
                          <Icon size={19} className={service === item ? "text-[#FF6B00]" : ""} />{item}{service === item && <Check size={16} className="ml-auto text-blue-600" />}
                        </button>
                      ))}
                    </div>
                    <div className="mt-4 flex items-center gap-3 rounded-xl border border-blue-400/20 bg-blue-400/10 p-3"><LocateFixed size={18} className="shrink-0 text-[#10B981]" /><div><p className="text-xs font-bold text-white">Ubicación GPS vinculada</p><p className="text-[11px] text-blue-200">Ciudad Bolívar · Actualización automática</p></div></div>
                    <label className="mt-4 block"><span className="mb-2 block text-xs font-semibold text-blue-200">Descripción del trabajo</span><textarea rows={3} className="w-full resize-none rounded-xl border border-white/10 bg-white/10 px-4 py-3 text-sm text-white outline-none placeholder:text-blue-200/60 hover:border-white/30 focus:border-orange-400" placeholder="Cuéntanos qué falla o qué necesitas instalar..." /></label>
                    <button onClick={requestService} className="mt-4 flex w-full items-center justify-center gap-2 rounded-xl bg-[#FF6B00] px-4 py-3.5 text-sm font-extrabold text-white hover:bg-orange-600 active:scale-[.98]">Solicitar servicio <ArrowRight size={17} /></button>
                  </div>
                )}

                <div className="rounded-3xl border border-slate-100 bg-white p-5 shadow-sm">
                  <div className="flex items-center gap-3"><span className="grid h-10 w-10 place-items-center rounded-xl bg-emerald-50 text-emerald-600"><ShieldCheck size={20} /></span><div><p className="text-sm font-extrabold text-[#092b57]">Cuenta verificada</p><p className="text-xs text-slate-500">Identidad validada por Solvex</p></div></div>
                  <div className="mt-4 h-1.5 overflow-hidden rounded-full bg-slate-100"><div className="h-full w-full rounded-full bg-emerald-500" /></div>
                </div>
              </aside>
              <div>
                <MapView focusJobId={focusJobId} onAccept={setSelectedJob} userPosition={userPosition} />
              </div>
            </div>

            <div className="mt-5 grid gap-5 md:grid-cols-3">
              {[
                [FileCheck2, "SVX-2025-0148", "Última orden", "Finalizada"],
                [Star, "4.9 / 5.0", "Calificación", "32 reseñas"],
                [MessageCircle, "Chat directo", "Comunicación segura", "Disponible"],
              ].map(([Icon, value, label, status], i) => {
                const CardIcon = Icon as typeof Star;
                return <div key={String(value)} className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm"><div className="flex items-center justify-between"><span className={`grid h-10 w-10 place-items-center rounded-xl ${i === 0 ? "bg-blue-50 text-blue-600" : i === 1 ? "bg-orange-50 text-orange-500" : "bg-emerald-50 text-emerald-600"}`}><CardIcon size={20} /></span><span className="text-xs font-semibold text-slate-400">{String(status)}</span></div><p className="mt-4 text-lg font-extrabold text-[#092b57]">{String(value)}</p><p className="text-xs text-slate-500">{String(label)}</p>{i === 1 && <div className="mt-3"><StarRating rating={4.9} reviews={32} compact /></div>}</div>;
              })}
            </div>
            {role === "cliente" && (
              <>
                <SpecialistCatalog onSelect={(specialist) => setNotice(`Perfil de ${specialist.name} seleccionado.`)} onViewReviews={() => document.getElementById("reviews-panel")?.scrollIntoView({ behavior: "smooth" })} />
                <ReviewsPanel />
              </>
            )}
          </>
        )}
      </main>

      {notice && <div className="fixed bottom-6 left-1/2 z-[2000] flex -translate-x-1/2 items-center gap-3 rounded-2xl bg-[#092b57] px-5 py-4 text-sm font-semibold text-white shadow-2xl"><CheckCircle2 className="text-emerald-400" />{notice}</div>}
      {supportOpen && role === "cliente" && (
        <div className="fixed inset-0 z-[3500] bg-[#0A192F]/55 backdrop-blur-sm" role="dialog" aria-modal="true" aria-labelledby="private-support-title">
          <button onClick={() => setSupportOpen(false)} className="absolute inset-0 h-full w-full cursor-default" aria-label="Cerrar panel de soporte" />
          <aside className="absolute inset-y-0 right-0 w-full max-w-3xl overflow-y-auto bg-[#F8FAFC] p-4 shadow-2xl sm:p-7">
            <div className="mb-4 flex items-center justify-between"><div><p className="text-xs font-extrabold uppercase tracking-wider text-blue-600">Área privada del cliente</p><h2 id="private-support-title" className="mt-1 text-xl font-extrabold text-[#0A192F]">Soporte y seguimiento</h2></div><button onClick={() => setSupportOpen(false)} className="rounded-xl bg-white p-2.5 text-slate-500 shadow-sm hover:bg-slate-100 hover:text-[#0A192F]" aria-label="Cerrar"><X size={20} /></button></div>
            <div className="mb-4 flex items-center gap-2 rounded-xl border border-blue-100 bg-blue-50 p-3 text-xs font-semibold text-blue-700"><ShieldCheck size={17} className="shrink-0" />Esta información solo es visible dentro de tu sesión.</div>
            <ComplaintsPanel />
          </aside>
        </div>
      )}
      {selectedJob && (
        <div className="fixed inset-0 z-[3000] grid place-items-center bg-[#0A192F]/60 p-5 backdrop-blur-sm" role="dialog" aria-modal="true" aria-labelledby="offer-title">
          <div className="w-full max-w-md rounded-3xl bg-white p-6 shadow-2xl sm:p-7">
            <div className="flex items-start justify-between"><span className="grid h-12 w-12 place-items-center rounded-2xl bg-orange-50 text-[#FF6B00]"><FileCheck2 /></span><button onClick={() => setSelectedJob(null)} className="rounded-xl p-2 text-slate-400 hover:bg-slate-100 hover:text-[#0A192F]"><X size={20} /></button></div>
            <p className="mt-5 text-xs font-extrabold uppercase tracking-wider text-orange-500">Confirmar postulación</p>
            <h2 id="offer-title" className="mt-1 text-2xl font-extrabold text-[#0A192F]">{selectedJob.category} · {selectedJob.address}</h2>
            <p className="mt-3 text-sm leading-6 text-slate-600">{selectedJob.description}</p>
            <div className="mt-5 rounded-2xl bg-slate-50 p-4"><p className="flex items-center gap-2 text-sm font-bold text-[#0A192F]"><Clock3 size={17} className="text-[#FF6B00]" />{selectedJob.required}</p><p className="mt-2 flex items-center gap-2 text-xs text-slate-500"><MapPin size={15} />Ciudad Bolívar, Bogotá</p></div>
            <p className="mt-5 text-xs leading-5 text-slate-500">Al aceptar, compartiremos tu perfil verificado con el cliente y habilitaremos el chat del servicio.</p>
            <div className="mt-6 grid grid-cols-2 gap-3"><button onClick={() => setSelectedJob(null)} className="rounded-xl border border-slate-300 px-4 py-3 text-sm font-extrabold text-[#0A192F] hover:bg-slate-50 active:scale-[.98]">Cancelar</button><button onClick={() => { setNotice("Oferta aceptada. El chat con el cliente ya está disponible."); setSelectedJob(null); setChatOpen(true); }} className="rounded-xl bg-[#FF6B00] px-4 py-3 text-sm font-extrabold text-white hover:bg-orange-600 active:scale-[.98]">Aceptar oferta</button></div>
          </div>
        </div>
      )}
      <button onClick={() => setChatOpen(!chatOpen)} className="fixed bottom-6 right-6 z-[1500] grid h-14 w-14 place-items-center rounded-2xl bg-orange-500 text-white shadow-xl shadow-orange-500/25 transition hover:-translate-y-1" aria-label="Abrir chat"><MessageCircle /></button>
      {chatOpen && (
        <div className="fixed bottom-24 right-5 z-[1500] w-[calc(100%-2.5rem)] max-w-sm overflow-hidden rounded-3xl border border-slate-100 bg-white shadow-2xl">
          <div className="flex items-center justify-between bg-[#092b57] p-4 text-white"><div className="flex items-center gap-3"><span className="grid h-9 w-9 place-items-center rounded-full bg-orange-500"><Headphones size={18} /></span><div><p className="text-sm font-bold">Chat del servicio</p><p className="text-[11px] text-blue-200">En línea</p></div></div><button onClick={() => setChatOpen(false)}><X size={19} /></button></div>
          <div className="h-64 space-y-3 overflow-y-auto bg-slate-50 p-4">{messages.map((item, i) => <div key={`${item}-${i}`} className={`max-w-[85%] rounded-2xl p-3 text-sm leading-5 ${i === 0 ? "rounded-tl-sm bg-white text-slate-600 shadow-sm" : "ml-auto rounded-tr-sm bg-blue-600 text-white"}`}>{item}</div>)}</div>
          <form onSubmit={(e) => { e.preventDefault(); if (message.trim()) { setMessages([...messages, message]); setMessage(""); } }} className="flex gap-2 border-t border-slate-100 p-3"><input value={message} onChange={(e) => setMessage(e.target.value)} placeholder="Escribe un mensaje..." className="min-w-0 flex-1 rounded-xl bg-slate-100 px-3 text-sm outline-none" /><button className="rounded-xl bg-orange-500 px-4 py-3 text-sm font-bold text-white">Enviar</button></form>
        </div>
      )}
    </div>
  );
}

type RequestStatus = "Pendiente de revisión" | "En conversación" | "Pendiente de confirmación" | "Aceptada" | "En proceso" | "Finalizada" | "Rechazada o cancelada";
type ChatMessage = { id: string; sender: "cliente" | "técnico"; text: string; time: string; attachment?: string };
type ServiceRequest = {
  id: string;
  groupId: string;
  clientName: string;
  technicianId: string;
  technicianName: string;
  service: string;
  description: string;
  address: string;
  location: [number, number];
  contactPhone: string;
  contactEmail: string;
  createdAt: string;
  photos: string[];
  status: RequestStatus;
  messages: ChatMessage[];
  feedback?: string;
};

const initialServiceRequests: ServiceRequest[] = [
  {
    id: "SVX-2025-0152",
    groupId: "SVX-2025-0152",
    clientName: "Carlos Ramírez",
    technicianId: "TEC-0241",
    technicianName: "Javier Moreno",
    service: "Electricidad",
    description: "El breaker principal se baja cuando conecto la lavadora y se percibe olor a cable caliente cerca del tablero.",
    address: "Barrio Lucero Alto, Calle 70 Sur #18-24",
    location: [4.5507, -74.1458],
    contactPhone: "310 555 0198",
    contactEmail: "carlos@email.co",
    createdAt: "18 jun 2025 · 10:42 a. m.",
    photos: [workPhotos[0]],
    status: "Pendiente de revisión",
    messages: [],
  },
];

const requestStatusStyles: Record<RequestStatus, string> = {
  "Pendiente de revisión": "bg-amber-50 text-amber-700",
  "En conversación": "bg-blue-50 text-blue-700",
  "Pendiente de confirmación": "bg-orange-50 text-orange-700",
  Aceptada: "bg-emerald-50 text-emerald-700",
  "En proceso": "bg-indigo-50 text-indigo-700",
  Finalizada: "bg-slate-100 text-slate-700",
  "Rechazada o cancelada": "bg-red-50 text-red-700",
};

function RequestCard({ request, onOpen, onRespond }: { request: ServiceRequest; onOpen: () => void; onRespond?: () => void }) {
  return (
    <article className="rounded-2xl border border-slate-200 bg-white p-5 shadow-sm">
      <div className="flex flex-wrap items-start justify-between gap-3">
        <div><p className="text-xs font-extrabold text-blue-700">{request.id}</p><h3 className="mt-1 font-extrabold text-[#0A192F]">{request.service} · {request.clientName}</h3></div>
        <span className={`rounded-full px-3 py-1.5 text-[11px] font-extrabold ${requestStatusStyles[request.status]}`}>{request.status}</span>
      </div>
      <p className="mt-3 line-clamp-2 text-sm leading-6 text-slate-600">{request.description}</p>
      <div className="mt-3 flex flex-wrap gap-x-4 gap-y-2 text-xs text-slate-500"><span className="flex items-center gap-1"><MapPin size={14} />{request.address}</span><span className="flex items-center gap-1"><Clock3 size={14} />{request.createdAt}</span></div>
      {onRespond ? <div className="mt-4 grid grid-cols-2 gap-2"><button onClick={onOpen} className="rounded-xl border border-slate-300 px-3 py-3 text-xs font-extrabold text-[#0A192F]">Ver solicitud</button><button onClick={onRespond} className="flex items-center justify-center gap-2 rounded-xl bg-[#0A192F] px-3 py-3 text-xs font-extrabold text-white"><MessageCircle size={15} />Responder al cliente</button></div> : <button onClick={onOpen} className="mt-4 flex w-full items-center justify-center gap-2 rounded-xl bg-[#0A192F] px-4 py-3 text-sm font-extrabold text-white"><MessageCircle size={17} />Abrir solicitud y chat</button>}
    </article>
  );
}

function TechnicianProfileModal({ specialist, onClose, onRequest }: { specialist: Specialist; onClose: () => void; onRequest: () => void }) {
  return (
    <div className="fixed inset-0 z-[3000] grid place-items-center overflow-y-auto bg-[#0A192F]/65 p-4 backdrop-blur-sm" role="dialog" aria-modal="true">
      <div className="my-6 w-full max-w-3xl overflow-hidden rounded-3xl bg-white shadow-2xl">
        <div className="bg-[#0A192F] p-6 text-white sm:p-8">
          <div className="flex items-start justify-between gap-4"><div className="flex items-center gap-4"><span className="grid h-16 w-16 place-items-center rounded-2xl bg-orange-500 text-lg font-extrabold">{specialist.initials}</span><div><p className="text-xs font-bold uppercase tracking-wider text-blue-200">Perfil profesional verificado</p><h2 className="mt-1 text-2xl font-extrabold">{specialist.name}</h2><p className="mt-1 text-sm text-blue-100">{specialist.specialty} · {specialist.coverage}</p></div></div><button onClick={onClose} className="rounded-xl bg-white/10 p-2"><X /></button></div>
        </div>
        <div className="p-6 sm:p-8">
          <div className="grid gap-7 md:grid-cols-[1.25fr_.75fr]">
            <div><h3 className="font-extrabold text-[#0A192F]">Acerca de mi servicio</h3><p className="mt-2 text-sm leading-7 text-slate-600">{specialist.description}</p><div className="mt-5 grid gap-3 sm:grid-cols-2"><p className="flex items-center gap-2 text-sm text-slate-600"><Phone size={16} className="text-orange-500" />{specialist.phone}</p><p className="flex items-center gap-2 text-sm text-slate-600"><Send size={16} className="text-orange-500" />{specialist.email}</p></div></div>
            <div className="rounded-2xl bg-slate-50 p-5"><div className="flex items-center gap-2"><Wrench size={18} className="text-blue-700" /><h3 className="font-extrabold text-[#0A192F]">Mis herramientas</h3></div><div className="mt-3 flex flex-wrap gap-2">{specialist.tools.map((tool) => <span key={tool} className="rounded-full bg-white px-3 py-1.5 text-xs font-bold text-slate-600 shadow-sm">{tool}</span>)}</div></div>
          </div>
          <div className="mt-7"><div className="flex items-center gap-2"><Camera size={18} className="text-orange-500" /><h3 className="font-extrabold text-[#0A192F]">Mis trabajos realizados</h3></div><div className="mt-3 grid grid-cols-3 gap-3">{specialist.photos.map((photo, index) => <div key={photo} className="overflow-hidden rounded-2xl"><img src={workPhotos[photo]} alt={`Evidencia ${index + 1} de ${specialist.name}`} className="aspect-[4/3] h-full w-full object-cover" /><p className="bg-slate-50 p-2 text-[11px] font-bold text-slate-600">{specialist.specialty} · Trabajo finalizado</p></div>)}</div></div>
          <div className="mt-7 flex flex-col gap-3 border-t border-slate-100 pt-6 sm:flex-row sm:items-center sm:justify-between"><p className="max-w-md text-xs leading-5 text-slate-500">El precio, los materiales y la forma de pago se acuerdan directamente con el técnico. Solvex no procesa pagos ni cobra comisión por el servicio.</p><button onClick={onRequest} className="primary-btn shrink-0">Solicitar servicio <ArrowRight size={17} /></button></div>
        </div>
      </div>
    </div>
  );
}

function RequestFormModal({ specialist, clientName, location, onClose, onCreate }: { specialist: Specialist; clientName: string; location: [number, number]; onClose: () => void; onCreate: (request: ServiceRequest) => void }) {
  const [description, setDescription] = useState("");
  const [address, setAddress] = useState("");
  const [photos, setPhotos] = useState<string[]>([]);
  const submit = (event: FormEvent) => {
    event.preventDefault();
    const requestId = `SVX-${new Date().getFullYear()}-${String(Date.now()).slice(-5)}`;
    const request: ServiceRequest = {
      id: requestId,
      groupId: requestId,
      clientName,
      technicianId: specialist.id,
      technicianName: specialist.name,
      service: specialist.specialty,
      description: description.trim(),
      address: address.trim(),
      location,
      contactPhone: "",
      contactEmail: "",
      createdAt: new Intl.DateTimeFormat("es-CO", { dateStyle: "medium", timeStyle: "short" }).format(new Date()),
      photos,
      status: "Pendiente de revisión",
      messages: [],
    };
    onCreate(request);
  };
  return (
    <div className="fixed inset-0 z-[3200] grid place-items-center overflow-y-auto bg-[#0A192F]/65 p-4 backdrop-blur-sm" role="dialog" aria-modal="true">
      <form onSubmit={submit} className="my-6 w-full max-w-xl rounded-3xl bg-white p-6 shadow-2xl sm:p-8">
        <div className="flex items-start justify-between gap-4"><div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Nueva solicitud para {specialist.name}</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">{specialist.specialty}</h2></div><button type="button" onClick={onClose} className="rounded-xl bg-slate-100 p-2 text-slate-500"><X /></button></div>
        <div className="mt-6 space-y-5">
          <label className="block"><span className="mb-2 block text-sm font-bold text-slate-700">Describe detalladamente el problema <b className="text-red-500">*</b></span><textarea required minLength={20} rows={5} value={description} onChange={(event) => setDescription(event.target.value)} placeholder="Explica qué sucede, qué necesitas reparar y cualquier detalle que ayude al técnico..." className="w-full resize-none rounded-xl border border-slate-200 px-4 py-3 text-sm outline-none focus:border-blue-500 focus:ring-4 focus:ring-blue-100" /><span className="mt-1 block text-xs text-slate-400">Obligatorio · mínimo 20 caracteres</span></label>
          <Field label="Dirección o ubicación del servicio" value={address} onChange={setAddress} placeholder="Barrio, calle y referencia de llegada" icon={<MapPin size={18} />} />
          <label className="block"><span className="mb-2 block text-sm font-bold text-slate-700">Adjuntar fotografías <span className="font-medium text-slate-400">(opcional)</span></span><span className="flex cursor-pointer items-center gap-3 rounded-2xl border-2 border-dashed border-blue-200 bg-blue-50/50 p-4"><ImagePlus className="text-blue-600" /><span><span className="block text-sm font-bold text-[#0A192F]">Seleccionar una o varias fotos</span><span className="block text-xs text-slate-500">{photos.length ? `${photos.length} fotografía(s) lista(s)` : "JPG, PNG o WEBP"}</span></span><input type="file" multiple accept="image/*" className="sr-only" onChange={(event) => setPhotos(Array.from(event.target.files ?? []).map((file) => URL.createObjectURL(file)))} /></span></label>
        </div>
        <div className="mt-6 rounded-2xl bg-orange-50 p-4 text-xs leading-5 text-orange-800"><strong>Acuerdo directo:</strong> Solvex facilita el contacto y la gestión de la solicitud, pero no procesa, retiene ni administra el pago del servicio.</div>
        <button type="submit" className="primary-btn mt-6 w-full py-3.5">Enviar solicitud a {specialist.name} <Send size={17} /></button>
      </form>
    </div>
  );
}

function RequestChat({ request, role, onClose, onUpdate, onShowLocation }: { request: ServiceRequest; role: Role; onClose: () => void; onUpdate: (request: ServiceRequest) => void; onShowLocation?: (request: ServiceRequest) => void }) {
  const [message, setMessage] = useState("");
  const [suggestionReason, setSuggestionReason] = useState("");
  const [confirmAction, setConfirmAction] = useState<"reject" | "cancel" | null>(null);
  const [feedbackStep, setFeedbackStep] = useState<"prompt" | "form" | "thanks" | "declined" | null>(request.status === "Finalizada" && role === "cliente" && !request.feedback ? "prompt" : null);
  const [feedback, setFeedback] = useState("");
  const updateStatus = (status: RequestStatus) => onUpdate({ ...request, status });
  const sendMessage = (event: FormEvent) => {
    event.preventDefault();
    if (!message.trim()) return;
    onUpdate({ ...request, status: request.status === "Pendiente de revisión" ? "En conversación" : request.status, messages: [...request.messages, { id: `MSG-${Date.now()}`, sender: role === "técnico" ? "técnico" : "cliente", text: message.trim(), time: "Ahora" }] });
    setMessage("");
    setSuggestionReason("");
  };
  const safetySuggestion = request.service === "Gas"
    ? { label: "Priorizar seguridad", text: "Antes de revisar el trabajo, ¿hay olor fuerte a gas o una fuga activa? Si es así, por favor ventila el lugar, evita interruptores y cierra la llave únicamente si puedes hacerlo con seguridad.", reason: "En servicios de gas conviene descartar primero una situación de riesgo antes de hablar de costos o materiales." }
    : request.service === "Electricidad"
      ? { label: "Verificar riesgo eléctrico", text: "¿El problema produce chispas, olor a cable caliente o dispara los breakers? Por seguridad, evita manipular la instalación mientras aclaramos el diagnóstico.", reason: "Los síntomas eléctricos de sobrecalentamiento o cortocircuito requieren una primera validación de seguridad." }
      : { label: "Verificar acceso", text: "¿La puerta está cerrada con personas dentro o se trata de un cambio de cerradura? Para realizar el servicio será necesario validar la autorización sobre el inmueble.", reason: "En cerrajería es importante aclarar la urgencia y verificar que exista autorización para intervenir el acceso." };
  const suggestions = role === "técnico"
    ? [
        safetySuggestion,
        { label: "Solicitar evidencia", text: `Gracias por la información. ¿Puedes enviar una fotografía clara del área relacionada con ${request.service.toLowerCase()} y contarme desde cuándo ocurre el problema?`, reason: "Una evidencia visual y el tiempo de aparición ayudan a preparar herramientas y materiales antes de aceptar." },
        { label: "Proponer visita", text: `Con la información disponible puedo realizar una revisión inicial en ${request.address}. ¿Qué horario te resulta conveniente para coordinar la visita?`, reason: "La visita debe coordinarse solo después de confirmar la ubicación y contar con suficiente información técnica." },
        { label: "Aclarar condiciones", text: "Antes de confirmar, podemos acordar directamente el alcance, los materiales, el valor estimado y la forma de pago. Solvex no procesa el pago del servicio.", reason: "Deja explícito que las condiciones económicas se acuerdan entre las partes antes de aceptar." },
      ]
    : [
        { label: "Ampliar el problema", text: `El problema de ${request.service.toLowerCase()} comenzó recientemente y necesito saber qué revisión inicial recomiendas. ¿Qué información adicional necesitas?`, reason: "Ayuda al técnico a pedir datos concretos antes de proponer una solución." },
        { label: "Consultar materiales", text: "¿Consideras que será necesario llevar materiales o repuestos? Me gustaría conocer las alternativas antes de confirmar el servicio.", reason: "Permite diferenciar el diagnóstico, los materiales y la mano de obra antes del acuerdo." },
        { label: "Consultar disponibilidad", text: `La dirección del servicio es ${request.address}. ¿Qué fecha y horario tienes disponibles para realizar la revisión?`, reason: "Confirma que el técnico puede atender la ubicación y facilita coordinar la visita." },
        { label: "Confirmar condiciones", text: "Quisiera confirmar el alcance del trabajo, el precio acordado, los materiales y la forma de pago antes de continuar.", reason: "Resume las condiciones que ambas partes deben aclarar antes de confirmar el servicio." },
      ];
  return (
    <div className="fixed inset-0 z-[3500] bg-[#0A192F]/60 backdrop-blur-sm" role="dialog" aria-modal="true">
      <section className="absolute inset-y-0 right-0 flex w-full max-w-2xl flex-col bg-white shadow-2xl">
        <div className="bg-[#0A192F] p-5 text-white"><div className="flex items-start justify-between gap-3"><div><p className="text-xs font-bold text-orange-300">{request.id} · Chat asociado únicamente a esta solicitud</p><h2 className="mt-1 text-xl font-extrabold">{request.service} · {role === "técnico" ? request.clientName : request.technicianName}</h2><span className={`mt-2 inline-flex rounded-full px-3 py-1 text-[11px] font-extrabold ${requestStatusStyles[request.status]}`}>{request.status}</span></div><button onClick={onClose} className="rounded-xl bg-white/10 p-2"><X /></button></div></div>
        <div className="border-b border-slate-100 bg-slate-50 p-5"><div className="flex items-center justify-between"><h3 className="font-extrabold text-[#0A192F]">Detalles de la solicitud</h3><span className="text-xs text-slate-400">{request.createdAt}</span></div><p className="mt-2 text-sm leading-6 text-slate-600">{request.description}</p><div className="mt-2 flex flex-wrap gap-x-4 gap-y-2 text-xs font-semibold text-slate-500"><span className="flex items-center gap-2"><MapPin size={14} />{request.address}</span>{request.contactPhone && <span className="flex items-center gap-2"><Phone size={14} />{request.contactPhone}</span>}{request.contactEmail && <span className="flex items-center gap-2"><Send size={14} />{request.contactEmail}</span>}</div><button onClick={() => { onShowLocation?.(request); onClose(); setTimeout(() => document.getElementById("gps-panel")?.scrollIntoView({ behavior: "smooth" }), 100); }} className="mt-3 flex items-center gap-2 rounded-xl bg-blue-50 px-3 py-2 text-xs font-extrabold text-blue-700"><LocateFixed size={15} />Ver ubicación en el GPS</button>{request.photos.length > 0 && <div className="mt-3 flex gap-2 overflow-x-auto">{request.photos.map((photo, index) => <img key={photo} src={photo} alt={`Fotografía adjunta ${index + 1}`} className="h-20 w-24 shrink-0 rounded-xl object-cover" />)}</div>}</div>
        <div className="flex-1 space-y-3 overflow-y-auto bg-white p-5">{request.messages.length === 0 && <div className="rounded-2xl border border-dashed border-slate-200 bg-slate-50 p-6 text-center"><MessageCircle className="mx-auto text-slate-300" /><p className="mt-2 text-sm font-bold text-slate-600">Inicia la conversación antes de aceptar</p><p className="mt-1 text-xs text-slate-400">Aclaren materiales, precio, forma de pago y condiciones directamente.</p></div>}{request.messages.map((item) => { const mine = item.sender === role; return <div key={item.id} className={`max-w-[85%] rounded-2xl p-3 text-sm leading-6 ${mine ? "ml-auto rounded-tr-sm bg-blue-600 text-white" : "rounded-tl-sm bg-slate-100 text-slate-700"}`}>{item.attachment && <img src={item.attachment} alt="Fotografía adjunta en la conversación" className="mb-2 max-h-48 w-full rounded-xl object-cover" />}<p>{item.text}</p><span className={`mt-1 block text-[10px] ${mine ? "text-blue-100" : "text-slate-400"}`}>{item.sender === "cliente" ? request.clientName : request.technicianName} · {item.time}</span></div>; })}</div>
        <div className="border-t border-slate-100 p-4">
          <div className="mb-3 flex flex-wrap gap-2"><button onClick={() => updateStatus("Pendiente de confirmación")} className="flex items-center gap-1 rounded-xl border border-orange-200 bg-orange-50 px-3 py-2 text-xs font-extrabold text-orange-700"><Handshake size={15} />Proponer condiciones</button><button disabled={request.messages.length === 0} onClick={() => updateStatus("Aceptada")} className="flex items-center gap-1 rounded-xl border border-emerald-200 bg-emerald-50 px-3 py-2 text-xs font-extrabold text-emerald-700 disabled:cursor-not-allowed disabled:opacity-40"><CheckCircle2 size={15} />{role === "técnico" ? "Aceptar servicio" : "Confirmar acuerdo"}</button>{role === "técnico" && request.status === "Aceptada" && <button onClick={() => updateStatus("En proceso")} className="rounded-xl bg-blue-50 px-3 py-2 text-xs font-extrabold text-blue-700">Iniciar servicio</button>}{role === "técnico" && request.status === "En proceso" && <button onClick={() => { updateStatus("Finalizada"); }} className="rounded-xl bg-slate-100 px-3 py-2 text-xs font-extrabold text-slate-700">Marcar finalizada</button>}{role === "cliente" && request.status === "Finalizada" && !request.feedback && <button onClick={() => setFeedbackStep("prompt")} className="rounded-xl bg-orange-50 px-3 py-2 text-xs font-extrabold text-orange-700">Calificar experiencia</button>}<button onClick={() => setConfirmAction(role === "técnico" ? "reject" : "cancel")} className="rounded-xl bg-red-50 px-3 py-2 text-xs font-extrabold text-red-600">{role === "técnico" ? "Rechazar solicitud" : "Cancelar solicitud"}</button></div>
          <div className="mb-3 rounded-2xl bg-blue-50/70 p-3"><div className="flex items-center gap-2"><Sparkles size={15} className="text-blue-700" /><p className="text-xs font-extrabold text-[#0A192F]">Respuestas sugeridas según el servicio</p></div><div className="mt-2 flex gap-2 overflow-x-auto pb-1">{suggestions.map((suggestion) => <button key={suggestion.label} onClick={() => { setMessage(suggestion.text); setSuggestionReason(suggestion.reason); }} className="shrink-0 rounded-full border border-blue-200 bg-white px-3 py-2 text-xs font-bold text-blue-700 hover:bg-blue-100">{suggestion.label}</button>)}</div>{suggestionReason && <div className="mt-2 rounded-xl bg-white p-2 text-[11px] leading-5 text-slate-500"><strong className="text-[#0A192F]">Por qué se sugiere:</strong> {suggestionReason}</div>}<p className="mt-2 text-[10px] text-slate-400">Estas respuestas se generan con reglas locales del prototipo. Puedes editarlas antes de enviarlas; no sustituyen el criterio profesional.</p></div>
          <form onSubmit={sendMessage} className="flex flex-wrap gap-2"><label className="flex cursor-pointer items-center gap-2 rounded-xl border border-slate-200 px-3 py-3 text-xs font-bold text-slate-600"><Camera size={18} />Adjuntar fotografías<input type="file" accept="image/*" multiple className="sr-only" onChange={(event) => { const files = Array.from(event.target.files ?? []); if (!files.length) return; onUpdate({ ...request, status: request.status === "Pendiente de revisión" ? "En conversación" : request.status, messages: [...request.messages, ...files.map((file, index) => ({ id: `IMG-${Date.now()}-${index}`, sender: role === "técnico" ? "técnico" as const : "cliente" as const, text: file.name, time: "Ahora", attachment: URL.createObjectURL(file) }))] }); }} /></label><input value={message} onChange={(event) => setMessage(event.target.value)} placeholder="Escribe sobre el problema o las condiciones..." className="min-w-0 flex-1 rounded-xl bg-slate-100 px-4 py-3 text-sm outline-none focus:ring-2 focus:ring-blue-200" /><button type="submit" className="flex items-center gap-2 rounded-xl bg-[#FF6B00] px-4 py-3 text-sm font-extrabold text-white"><Send size={16} /><span className="hidden sm:inline">Enviar mensaje</span></button></form>
          <p className="mt-2 text-center text-[10px] text-slate-400">El acuerdo económico ocurre directamente entre cliente y técnico. Solvex no interviene en la transacción.</p>
        </div>
      </section>
      {confirmAction && <ConfirmDialog title={confirmAction === "reject" ? "¿Estás seguro de que deseas rechazar esta solicitud?" : "¿Deseas cancelar este servicio?"} message={confirmAction === "reject" ? "El cliente será notificado y la solicitud conservará su historial." : "El estado se actualizará para ambas partes sin eliminar la conversación."} confirmLabel={confirmAction === "reject" ? "Sí, rechazar solicitud" : "Sí, cancelar"} cancelLabel={confirmAction === "reject" ? "No, volver" : "No, continuar"} destructive onCancel={() => setConfirmAction(null)} onConfirm={() => { updateStatus("Rechazada o cancelada"); setConfirmAction(null); }} />}
      {feedbackStep && <div className="fixed inset-0 z-[5100] grid place-items-center bg-[#0A192F]/70 p-4"><div className="w-full max-w-lg rounded-3xl bg-white p-7 shadow-2xl">{feedbackStep === "prompt" && <><span className="grid h-12 w-12 place-items-center rounded-2xl bg-orange-50 text-orange-600"><Star /></span><h2 className="mt-5 text-xl font-extrabold text-[#0A192F]">¿Quieres dejarnos un comentario sobre tu experiencia con Solvex?</h2><p className="mt-2 text-sm text-slate-500">Tu opinión es opcional y quedará asociada al servicio {request.id}.</p><div className="mt-6 grid grid-cols-2 gap-3"><button onClick={() => setFeedbackStep("declined")} className="secondary-btn">No, gracias</button><button onClick={() => setFeedbackStep("form")} className="primary-btn">Sí, dejar un comentario</button></div></>}{feedbackStep === "form" && <><h2 className="text-xl font-extrabold text-[#0A192F]">Comparte tu experiencia</h2><label className="mt-5 block"><span className="mb-2 block text-sm font-bold text-slate-700">Comentario</span><textarea value={feedback} onChange={(event) => setFeedback(event.target.value)} minLength={10} rows={5} className="w-full rounded-xl border border-slate-200 p-4 text-sm outline-none focus:border-blue-500" placeholder="Cuéntanos cómo fue el servicio..." /></label><div className="mt-5 grid grid-cols-2 gap-3"><button onClick={() => setFeedbackStep("prompt")} className="secondary-btn">Volver</button><button disabled={feedback.trim().length < 10} onClick={() => { onUpdate({ ...request, feedback: feedback.trim() }); setFeedbackStep("thanks"); }} className="primary-btn disabled:bg-slate-300">Enviar comentario</button></div></>}{feedbackStep === "thanks" && <div className="text-center"><CheckCircle2 size={44} className="mx-auto text-emerald-600" /><h2 className="mt-4 text-xl font-extrabold text-[#0A192F]">¡Gracias por compartir tu experiencia!</h2><p className="mt-2 text-sm text-slate-500">Tu comentario se ha registrado correctamente en este prototipo.</p><button onClick={() => { setFeedbackStep(null); onClose(); }} className="primary-btn mt-6">Continuar</button></div>}{feedbackStep === "declined" && <div className="text-center"><CheckCircle2 size={44} className="mx-auto text-blue-600" /><h2 className="mt-4 text-xl font-extrabold text-[#0A192F]">¡Gracias por elegir Solvex!</h2><p className="mt-2 text-sm text-slate-500">Esperamos ayudarte nuevamente cuando lo necesites.</p><button onClick={() => { setFeedbackStep(null); onClose(); }} className="primary-btn mt-6">Volver a mis solicitudes</button></div>}</div></div>}
    </div>
  );
}

function ProfessionalProfile() {
  const [editing, setEditing] = useState(false);
  const [saved, setSaved] = useState(false);
  const [profile, setProfile] = useState({ phone: "310 456 7821", email: "javier@solvex.co", coverage: "Lucero Alto y barrios cercanos", specialty: "Electricidad", description: "Técnico electricista certificado con 9 años de experiencia en instalaciones residenciales, tableros y diagnóstico de fallas.", tools: "Multímetro digital, Pinza amperimétrica, Taladro percutor, Detector de voltaje" });
  const [draft, setDraft] = useState(profile);
  const [works, setWorks] = useState([{ id: 1, image: workPhotos[0], title: "Renovación de tablero eléctrico" }, { id: 2, image: workPhotos[1], title: "Instalación residencial segura" }]);
  useEffect(() => {
    const openEditor = () => { setDraft(profile); setEditing(true); };
    window.addEventListener("edit-tech-profile", openEditor);
    return () => window.removeEventListener("edit-tech-profile", openEditor);
  }, [profile]);
  return (
    <section id="professional-profile" className="rounded-3xl border border-slate-200 bg-white p-6 shadow-sm sm:p-8">
      <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-start"><div className="flex items-center gap-4"><span className="grid h-16 w-16 place-items-center rounded-2xl bg-[#0A192F] text-lg font-extrabold text-white">JM</span><div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Mi perfil profesional</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Javier Moreno</h2><p className="text-sm text-slate-500">{profile.specialty} · {profile.coverage}</p></div></div><button onClick={() => { if (editing) setEditing(false); else { setDraft(profile); setEditing(true); } }} className="flex items-center justify-center gap-2 rounded-xl border border-blue-200 bg-blue-50 px-4 py-3 text-sm font-extrabold text-blue-700"><Pencil size={16} />{editing ? "Cancelar edición" : "Editar perfil"}</button></div>
      {saved && <div className="mt-5 flex items-center gap-2 rounded-xl bg-emerald-50 p-3 text-sm font-bold text-emerald-700"><CheckCircle2 size={17} />Los cambios del perfil se guardaron en este prototipo.</div>}
      {editing ? <form onSubmit={(event) => { event.preventDefault(); setProfile(draft); setEditing(false); setSaved(true); setTimeout(() => setSaved(false), 3500); }} className="mt-7 grid gap-5 sm:grid-cols-2"><Field label="Teléfono" value={draft.phone} onChange={(phone) => setDraft({ ...draft, phone })} placeholder="Teléfono" /><Field label="Correo electrónico" value={draft.email} onChange={(email) => setDraft({ ...draft, email })} placeholder="Correo" type="email" /><Field label="Cobertura" value={draft.coverage} onChange={(coverage) => setDraft({ ...draft, coverage })} placeholder="Zona de cobertura" /><Field label="Especialidad" value={draft.specialty} onChange={(specialty) => setDraft({ ...draft, specialty })} placeholder="Especialidad" /><label className="block sm:col-span-2"><span className="mb-2 block text-sm font-bold text-slate-700">Descripción de servicios</span><textarea required value={draft.description} onChange={(event) => setDraft({ ...draft, description: event.target.value })} rows={4} className="w-full rounded-xl border border-slate-200 p-4 text-sm outline-none focus:border-blue-500" /></label><Field label="Mis herramientas (separadas por coma)" value={draft.tools} onChange={(tools) => setDraft({ ...draft, tools })} placeholder="Herramientas disponibles" /><button type="submit" className="primary-btn self-end">Guardar cambios <Check size={17} /></button></form> : <div className="mt-7 grid gap-6 md:grid-cols-[1fr_.8fr]"><div><h3 className="font-extrabold text-[#0A192F]">Descripción de mis servicios</h3><p className="mt-2 text-sm leading-7 text-slate-600">{profile.description}</p><div className="mt-4 flex flex-wrap gap-3 text-sm text-slate-500"><span className="flex items-center gap-2"><Phone size={15} />{profile.phone}</span><span className="flex items-center gap-2"><Send size={15} />{profile.email}</span></div></div><div id="tools" className="rounded-2xl bg-slate-50 p-5"><h3 className="flex items-center gap-2 font-extrabold text-[#0A192F]"><Wrench size={17} />Mis herramientas</h3><div className="mt-3 flex flex-wrap gap-2">{profile.tools.split(",").map((tool) => <span key={tool} className="rounded-full bg-white px-3 py-1.5 text-xs font-bold text-slate-600">{tool.trim()}</span>)}</div></div></div>}
      <div id="completed-work" className="mt-8 border-t border-slate-100 pt-7"><div className="flex flex-wrap items-center justify-between gap-3"><div><h3 className="font-extrabold text-[#0A192F]">Mis trabajos realizados</h3><p className="text-sm text-slate-500">Administra las evidencias visibles en tu perfil público.</p></div><label className="flex cursor-pointer items-center gap-2 rounded-xl bg-[#0A192F] px-4 py-3 text-sm font-extrabold text-white"><UploadCloud size={16} />Subir evidencia<input type="file" accept="image/*" className="sr-only" onChange={(event) => { const file = event.target.files?.[0]; if (file) setWorks([...works, { id: Date.now(), image: URL.createObjectURL(file), title: "Nuevo trabajo publicado" }]); }} /></label></div><div className="mt-4 grid gap-4 sm:grid-cols-2">{works.map((work) => <article key={work.id} className="overflow-hidden rounded-2xl border border-slate-200"><img src={work.image} alt={work.title} className="h-40 w-full object-cover" /><div className="flex items-center justify-between p-4"><div><p className="text-xs font-bold text-orange-600">{profile.specialty}</p><p className="mt-1 text-sm font-extrabold text-[#0A192F]">{work.title}</p></div><button onClick={() => { if (window.confirm("¿Deseas eliminar esta evidencia del perfil público?")) setWorks(works.filter((item) => item.id !== work.id)); }} className="rounded-lg p-2 text-red-500 hover:bg-red-50" title="Eliminar evidencia"><Trash2 size={16} /></button></div></article>)}</div></div>
    </section>
  );
}

type NegativeReport = {
  id: string;
  date: string;
  client: string;
  technician: string;
  service: string;
  reason: string;
  priority: "Alta" | "Media" | "Baja";
  status: "Nuevo" | "En revisión" | "Resuelto";
  notes: string;
};

type AuditEvent = { id: string; date: string; type: string; record: string; status: string };
type ManagerSection = "Dashboard" | "Clientes" | "Técnicos" | "Verificación de técnicos" | "Solicitudes de servicio" | "Servicios en ejecución" | "Servicios finalizados" | "Reportes negativos" | "Informes y estadísticas" | "Historial de actividad" | "Configuración";

const statePill = (value: string) => value.includes("Activo") || value.includes("Aprobado") || value.includes("Resuelto") || value.includes("Finalizada")
  ? "bg-emerald-50 text-emerald-700"
  : value.includes("Pendiente") || value.includes("revisión") || value.includes("ejecución")
    ? "bg-amber-50 text-amber-700"
    : value.includes("Rechazado") || value.includes("Suspendido") || value.includes("Alta")
      ? "bg-red-50 text-red-700"
      : "bg-slate-100 text-slate-600";

function ManagerDashboard({ name, onLogout, clients, setClients, technicians, setTechnicians, requests, reports, setReports, audit, setAudit }: {
  name: string;
  onLogout: () => void;
  clients: ClientRecord[];
  setClients: React.Dispatch<React.SetStateAction<ClientRecord[]>>;
  technicians: TechnicianRecord[];
  setTechnicians: React.Dispatch<React.SetStateAction<TechnicianRecord[]>>;
  requests: ServiceRequest[];
  reports: NegativeReport[];
  setReports: React.Dispatch<React.SetStateAction<NegativeReport[]>>;
  audit: AuditEvent[];
  setAudit: React.Dispatch<React.SetStateAction<AuditEvent[]>>;
}) {
  const [section, setSection] = useState<ManagerSection>("Dashboard");
  const [search, setSearch] = useState("");
  const [clientFilter, setClientFilter] = useState("Todos");
  const [techFilter, setTechFilter] = useState("Todos");
  const [selectedClient, setSelectedClient] = useState<ClientRecord | null>(null);
  const [selectedTechId, setSelectedTechId] = useState<string | null>(null);
  const [selectedReportId, setSelectedReportId] = useState<string | null>(null);
  const [selectedRequestId, setSelectedRequestId] = useState<string | null>(null);
  const [rejectionReason, setRejectionReason] = useState("");
  const [activationOpen, setActivationOpen] = useState(false);
  const [notificationOpen, setNotificationOpen] = useState(false);
  const [notificationState, setNotificationState] = useState("Pendiente de envío");
  const [logoutOpen, setLogoutOpen] = useState(false);
  const selectedTech = technicians.find((item) => item.id === selectedTechId) ?? null;
  const selectedReport = reports.find((item) => item.id === selectedReportId) ?? null;
  const selectedManagerRequest = requests.find((item) => item.id === selectedRequestId) ?? null;
  const filteredClients = clients.filter((item) => (clientFilter === "Todos" || item.status === clientFilter) && `${item.name} ${item.email} ${item.id}`.toLowerCase().includes(search.toLowerCase()));
  const filteredTechs = technicians.filter((item) => (techFilter === "Todos" || item.verification === techFilter || item.specialty === techFilter) && `${item.name} ${item.email} ${item.id}`.toLowerCase().includes(search.toLowerCase()));
  const addAudit = (type: string, record: string, status: string) => setAudit((items) => [{ id: `AUD-${Date.now()}`, date: new Intl.DateTimeFormat("es-CO", { dateStyle: "medium", timeStyle: "short" }).format(new Date()), type, record, status }, ...items]);
  const updateTech = (next: TechnicianRecord) => setTechnicians((items) => items.map((item) => item.id === next.id ? next : item));
  const menu: ManagerSection[] = ["Dashboard", "Clientes", "Técnicos", "Verificación de técnicos", "Solicitudes de servicio", "Servicios en ejecución", "Servicios finalizados", "Reportes negativos", "Informes y estadísticas", "Historial de actividad", "Configuración"];
  const stats = [
    ["Total de clientes registrados", clients.length, "Clientes"], ["Clientes activos", clients.filter((item) => item.status === "Activo").length, "Clientes"], ["Clientes inactivos", clients.filter((item) => item.status === "Inactivo").length, "Clientes"], ["Total de técnicos registrados", technicians.length, "Técnicos"],
    ["Técnicos activos y verificados", technicians.filter((item) => item.account === "Activo" && item.verification === "Aprobado").length, "Técnicos"], ["Pendientes de verificación", technicians.filter((item) => item.verification === "Pendiente" || item.verification === "En revisión").length, "Verificación de técnicos"], ["Técnicos rechazados", technicians.filter((item) => item.verification === "Rechazado").length, "Técnicos"], ["Técnicos suspendidos", technicians.filter((item) => item.account === "Suspendido").length, "Técnicos"],
    ["Solicitudes recibidas", requests.length, "Solicitudes de servicio"], ["Pendientes de asignación", requests.filter((item) => item.status === "Pendiente de revisión").length, "Solicitudes de servicio"], ["Servicios en ejecución", requests.filter((item) => item.status === "En proceso").length, "Servicios en ejecución"], ["Servicios finalizados", requests.filter((item) => item.status === "Finalizada").length, "Servicios finalizados"],
    ["Reportes negativos", reports.length, "Reportes negativos"], ["Reportes por revisar", reports.filter((item) => item.status !== "Resuelto").length, "Reportes negativos"], ["Reportes resueltos", reports.filter((item) => item.status === "Resuelto").length, "Reportes negativos"], ["Técnicos con reportes recurrentes", technicians.filter((item) => item.reports > 1).length, "Reportes negativos"],
  ] as const;

  const HeaderBlock = ({ title, copy }: { title: string; copy: string }) => <div className="mb-6"><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Panel de Gerencia</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">{title}</h2><p className="mt-1 text-sm text-slate-500">{copy}</p></div>;
  const Empty = ({ text }: { text: string }) => <div className="rounded-2xl border border-dashed border-slate-200 bg-white p-8 text-center text-sm text-slate-400">{text}</div>;

  const renderSection = () => {
    if (section === "Dashboard") return <div>
      <div className="mb-6 flex flex-col justify-between gap-3 sm:flex-row sm:items-end"><HeaderBlock title="Resumen operativo" copy="Indicadores calculados con datos de demostración del prototipo." /><span className="rounded-full bg-blue-50 px-3 py-2 text-xs font-bold text-blue-700">Datos de demostración</span></div>
      <div className="grid gap-3 sm:grid-cols-2 xl:grid-cols-4">{stats.map(([label, value, destination], index) => <button key={label} onClick={() => setSection(destination)} className="group rounded-2xl border border-slate-200 bg-white p-5 text-left shadow-sm transition hover:-translate-y-0.5 hover:border-blue-200 hover:shadow-md"><div className="flex items-center justify-between"><span className={`grid h-10 w-10 place-items-center rounded-xl ${index >= 12 ? "bg-red-50 text-red-600" : index >= 8 ? "bg-orange-50 text-orange-600" : "bg-blue-50 text-blue-700"}`}>{index >= 12 ? <AlertCircle size={19} /> : index >= 8 ? <ClipboardList size={19} /> : <UsersRound size={19} />}</span><ArrowRight size={16} className="text-slate-300 group-hover:text-blue-600" /></div><p className="mt-4 text-2xl font-extrabold text-[#0A192F]">{value}</p><p className="mt-1 text-xs leading-5 text-slate-500">{label}</p></button>)}</div>
      <div className="mt-6 grid gap-5 lg:grid-cols-[1.2fr_.8fr]"><div className="rounded-3xl border border-slate-200 bg-white p-6"><h3 className="font-extrabold text-[#0A192F]">Actividad por módulo</h3><div className="mt-6 flex h-48 items-end gap-4">{[["Clientes", 72, "bg-blue-600"], ["Técnicos", 55, "bg-orange-500"], ["Solicitudes", 88, "bg-emerald-500"], ["Reportes", 36, "bg-red-500"]].map(([label, height, color]) => <div key={label} className="flex h-full flex-1 flex-col justify-end"><span className={`mx-auto w-full max-w-16 rounded-t-xl ${color} ${Number(height) > 80 ? "h-40" : Number(height) > 65 ? "h-32" : Number(height) > 45 ? "h-24" : "h-16"}`} /><p className="mt-2 text-center text-[11px] font-bold text-slate-500">{label}</p></div>)}</div></div><div className="rounded-3xl bg-[#0A192F] p-6 text-white"><h3 className="font-extrabold">Notificaciones recientes</h3><div className="mt-4 space-y-3">{audit.slice(0, 4).map((event) => <button key={event.id} onClick={() => setSection("Historial de actividad")} className="w-full rounded-xl bg-white/[.07] p-3 text-left"><p className="text-xs font-bold">{event.type}</p><p className="mt-1 text-[11px] text-blue-200">{event.record} · {event.date}</p></button>)}</div></div></div>
    </div>;
    if (section === "Clientes") return <div><HeaderBlock title="Clientes" copy="Consulta perfiles, actividad, solicitudes y estado de cada cuenta." /><div className="mb-4 flex flex-wrap gap-2">{["Todos", "Activo", "Inactivo", "Suspendido"].map((item) => <button key={item} onClick={() => setClientFilter(item)} className={`rounded-full px-3 py-2 text-xs font-bold ${clientFilter === item ? "bg-[#0A192F] text-white" : "bg-white text-slate-500"}`}>{item}</button>)}</div><div className="overflow-x-auto rounded-3xl border border-slate-200 bg-white"><table className="w-full min-w-[1050px] text-left text-sm"><thead className="bg-slate-50 text-xs uppercase text-slate-400"><tr>{["ID", "Nombre", "Correo", "Registro", "Último acceso", "Estado", "Solicitudes", "Completados", "Acciones"].map((item) => <th key={item} className="px-5 py-4">{item}</th>)}</tr></thead><tbody>{filteredClients.map((client) => <tr key={client.id} className="border-t border-slate-100"><td className="px-5 py-4 font-bold text-blue-700">{client.id}</td><td className="px-5 py-4 font-bold text-[#0A192F]">{client.name}</td><td className="px-5 py-4 text-slate-500">{client.email}</td><td className="px-5 py-4 text-slate-500">{client.registeredAt}</td><td className="px-5 py-4 text-slate-500">{client.lastAccess}</td><td className="px-5 py-4"><span className={`rounded-full px-2.5 py-1 text-xs font-bold ${statePill(client.status)}`}>{client.status}</span></td><td className="px-5 py-4">{client.requests}</td><td className="px-5 py-4">{client.completed}</td><td className="px-5 py-4"><div className="flex gap-2"><button onClick={() => setSelectedClient(client)} className="rounded-lg bg-blue-50 p-2 text-blue-700" title="Consultar perfil"><Eye size={16} /></button><button onClick={() => { const next = client.status === "Suspendido" ? "Activo" : "Suspendido"; if (window.confirm(`¿Confirmas cambiar la cuenta a ${next}?`)) { setClients((items) => items.map((item) => item.id === client.id ? { ...item, status: next } : item)); addAudit("Estado de cliente actualizado", client.id, next); } }} className="rounded-lg bg-slate-100 p-2 text-slate-600" title="Activar o suspender"><ShieldCheck size={16} /></button></div></td></tr>)}</tbody></table></div></div>;
    if (section === "Técnicos" || section === "Verificación de técnicos") return <div><HeaderBlock title={section} copy={section === "Técnicos" ? "Verificación y actividad son estados independientes." : "Revisa documentos obligatorios antes de aprobar y activar."} /><div className="mb-4 flex flex-wrap gap-2">{["Todos", "Pendiente", "En revisión", "Aprobado", "Rechazado", "Electricidad", "Gas", "Cerrajería"].map((item) => <button key={item} onClick={() => setTechFilter(item)} className={`rounded-full px-3 py-2 text-xs font-bold ${techFilter === item ? "bg-[#0A192F] text-white" : "bg-white text-slate-500"}`}>{item}</button>)}</div><div className="overflow-x-auto rounded-3xl border border-slate-200 bg-white"><table className="w-full min-w-[1200px] text-left text-sm"><thead className="bg-slate-50 text-xs uppercase text-slate-400"><tr>{["ID", "Técnico", "Contacto", "Especialidad", "Cobertura", "Registro", "Verificación", "Cuenta", "Calificación", "Reportes", "Acción"].map((item) => <th key={item} className="px-5 py-4">{item}</th>)}</tr></thead><tbody>{filteredTechs.map((tech) => <tr key={tech.id} className="border-t border-slate-100"><td className="px-5 py-4 font-bold text-blue-700">{tech.id}</td><td className="px-5 py-4 font-bold text-[#0A192F]">{tech.name}</td><td className="px-5 py-4 text-xs text-slate-500">{tech.email}<br />{tech.phone}</td><td className="px-5 py-4">{tech.specialty}</td><td className="px-5 py-4 text-slate-500">{tech.city} · {tech.coverage}</td><td className="px-5 py-4 text-slate-500">{tech.registeredAt}</td><td className="px-5 py-4"><span className={`rounded-full px-2.5 py-1 text-xs font-bold ${statePill(tech.verification)}`}>{tech.verification}</span></td><td className="px-5 py-4"><span className={`rounded-full px-2.5 py-1 text-xs font-bold ${statePill(tech.account)}`}>{tech.account}</span></td><td className="px-5 py-4">{tech.rating ? `${tech.rating} ★` : "Sin información"}</td><td className="px-5 py-4">{tech.reports}</td><td className="px-5 py-4"><button onClick={() => { setSelectedTechId(tech.id); if (tech.verification === "Pendiente") updateTech({ ...tech, verification: "En revisión" }); }} className="rounded-xl bg-[#0A192F] px-3 py-2 text-xs font-extrabold text-white">Abrir expediente</button></td></tr>)}</tbody></table></div></div>;
    if (section === "Solicitudes de servicio" || section === "Servicios en ejecución" || section === "Servicios finalizados") {
      const visible = requests.filter((item) => section === "Servicios en ejecución" ? item.status === "En proceso" : section === "Servicios finalizados" ? item.status === "Finalizada" : true);
      return <div><HeaderBlock title={section} copy="Información sincronizada por identificador de solicitud, cliente y técnico." /><div className="grid gap-4 lg:grid-cols-2">{visible.map((request) => <RequestCard key={request.id} request={request} onOpen={() => setSelectedRequestId(request.id)} />)}{visible.length === 0 && <Empty text="No existen registros para este estado." />}</div></div>;
    }
    if (section === "Reportes negativos") return <div><HeaderBlock title="Reportes negativos" copy="Una queja no suspende automáticamente al técnico; cada caso requiere revisión." /><div className="mb-5 grid gap-3 sm:grid-cols-4">{[["Total", reports.length], ["Nuevos", reports.filter((item) => item.status === "Nuevo").length], ["En revisión", reports.filter((item) => item.status === "En revisión").length], ["Resueltos", reports.filter((item) => item.status === "Resuelto").length]].map(([label, value]) => <div key={label} className="rounded-2xl bg-white p-4 shadow-sm"><p className="text-2xl font-extrabold text-[#0A192F]">{value}</p><p className="text-xs text-slate-500">{label}</p></div>)}</div><div className="overflow-x-auto rounded-3xl border border-slate-200 bg-white"><table className="w-full min-w-[1000px] text-left text-sm"><thead className="bg-slate-50 text-xs uppercase text-slate-400"><tr>{["ID", "Fecha", "Cliente", "Técnico", "Servicio", "Motivo", "Prioridad", "Estado", "Acción"].map((item) => <th key={item} className="px-5 py-4">{item}</th>)}</tr></thead><tbody>{reports.map((report) => <tr key={report.id} className="border-t border-slate-100"><td className="px-5 py-4 font-bold text-blue-700">{report.id}</td><td className="px-5 py-4 text-slate-500">{report.date}</td><td className="px-5 py-4">{report.client}</td><td className="px-5 py-4">{report.technician}</td><td className="px-5 py-4">{report.service}</td><td className="px-5 py-4 text-slate-500">{report.reason}</td><td className="px-5 py-4"><span className={`rounded-full px-2 py-1 text-xs font-bold ${statePill(report.priority)}`}>{report.priority}</span></td><td className="px-5 py-4"><span className={`rounded-full px-2 py-1 text-xs font-bold ${statePill(report.status)}`}>{report.status}</span></td><td className="px-5 py-4"><button onClick={() => setSelectedReportId(report.id)} className="rounded-xl bg-blue-50 px-3 py-2 text-xs font-bold text-blue-700">Revisar</button></td></tr>)}</tbody></table></div></div>;
    if (section === "Historial de actividad") return <div><HeaderBlock title="Historial de actividad" copy="Eventos administrativos y operativos sin exponer contraseñas ni documentos completos." /><div className="space-y-3">{audit.map((event) => <article key={event.id} className="flex flex-col justify-between gap-3 rounded-2xl border border-slate-200 bg-white p-4 sm:flex-row sm:items-center"><div className="flex items-center gap-3"><span className="grid h-10 w-10 place-items-center rounded-xl bg-blue-50 text-blue-700"><History size={18} /></span><div><p className="text-sm font-extrabold text-[#0A192F]">{event.type}</p><p className="text-xs text-slate-500">{event.record} · {event.date}</p></div></div><span className={`self-start rounded-full px-3 py-1 text-xs font-bold ${statePill(event.status)}`}>{event.status}</span></article>)}</div></div>;
    if (section === "Informes y estadísticas") return <div><HeaderBlock title="Informes y estadísticas" copy="Lectura consolidada de clientes, técnicos, servicios y calidad." /><div className="grid gap-5 md:grid-cols-3">{[["Tasa de finalización", "67%", "Servicios finalizados frente al total"], ["Técnicos aprobados", `${Math.round((technicians.filter((item) => item.verification === "Aprobado").length / Math.max(technicians.length, 1)) * 100)}%`, "Expedientes aprobados"], ["Reportes resueltos", `${Math.round((reports.filter((item) => item.status === "Resuelto").length / Math.max(reports.length, 1)) * 100)}%`, "Casos con resolución documentada"]].map(([label, value, copy]) => <div key={label} className="rounded-3xl border border-slate-200 bg-white p-6"><p className="text-sm font-bold text-slate-500">{label}</p><p className="mt-3 text-4xl font-extrabold text-[#0A192F]">{value}</p><p className="mt-2 text-xs text-slate-400">{copy}</p></div>)}</div></div>;
    return <div><HeaderBlock title="Configuración" copy="Preferencias del prototipo de Gerencia." /><div className="rounded-3xl border border-slate-200 bg-white p-6"><h3 className="font-extrabold text-[#0A192F]">Seguridad y acceso</h3><p className="mt-2 text-sm leading-6 text-slate-500">Las credenciales actuales son únicamente de demostración. En producción, la autenticación debe validarse en servidor, con contraseñas cifradas y permisos por rol.</p></div></div>;
  };

  return <div className="min-h-screen bg-[#F8FAFC] text-slate-800">
    <aside className="fixed inset-y-0 left-0 z-[1100] hidden w-72 flex-col bg-[#0A192F] text-white lg:flex"><div className="border border-black px-6 pb-1 pt-1"><div className="flex items-center gap-3"><Logo compact /><div><p className="text-lg font-extrabold tracking-wide">SOLEX</p><p className="text-xs text-blue-200">Panel de Gerencia</p></div></div></div><nav className="flex-1 space-y-1 overflow-y-auto p-4">{menu.map((item) => <button key={item} onClick={() => setSection(item)} className={`flex w-full items-center gap-3 rounded-xl px-4 py-3 text-left text-sm font-bold ${section === item ? "bg-[#FF6B00] text-white" : "text-blue-100 hover:bg-white/10"}`}><span className="h-2 w-2 rounded-full bg-current" />{item}</button>)}</nav><button onClick={() => setLogoutOpen(true)} className="m-4 flex items-center gap-3 rounded-xl border border-white/10 px-4 py-3 text-sm font-bold text-blue-100 hover:bg-white/10"><LogOut size={18} />Cerrar sesión</button></aside>
    <div className="lg:pl-72"><header className="sticky top-0 z-[1000] border-b border-slate-200 bg-white/95 backdrop-blur"><div className="flex min-h-20 flex-wrap items-center justify-between gap-4 px-5 py-3 lg:px-8"><div><p className="text-xl font-extrabold text-[#0A192F]">Panel de Gerencia</p><p className="text-xs capitalize text-slate-500">{new Intl.DateTimeFormat("es-CO", { dateStyle: "full" }).format(new Date())}</p></div><div className="order-3 w-full lg:order-none lg:w-96"><label className="relative block"><Search size={17} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" /><input value={search} onChange={(event) => setSearch(event.target.value)} placeholder="Buscar clientes, técnicos o solicitudes" className="w-full rounded-xl bg-slate-100 py-3 pl-10 pr-4 text-sm outline-none focus:ring-2 focus:ring-blue-200" /></label></div><div className="flex items-center gap-3"><button onClick={() => setSection("Historial de actividad")} className="relative rounded-xl bg-slate-100 p-2.5 text-slate-500" title="Abrir notificaciones"><Bell size={19} /><span className="absolute right-2 top-2 h-2 w-2 rounded-full bg-orange-500" /></button><div className="hidden text-right sm:block"><p className="text-sm font-bold text-[#0A192F]">{name}</p><p className="text-xs text-slate-500">Gerente</p></div><span className="grid h-10 w-10 place-items-center rounded-full bg-blue-100 font-extrabold text-blue-700">LM</span><button onClick={() => setLogoutOpen(true)} className="rounded-xl p-2 text-red-500 hover:bg-red-50" title="Cerrar sesión"><LogOut size={19} /></button></div></div><div className="flex gap-2 overflow-x-auto border-t border-slate-100 p-3 lg:hidden">{menu.map((item) => <button key={item} onClick={() => setSection(item)} className={`shrink-0 rounded-full px-3 py-2 text-xs font-bold ${section === item ? "bg-[#0A192F] text-white" : "bg-slate-100 text-slate-600"}`}>{item}</button>)}</div></header><main className="p-5 lg:p-8">{renderSection()}</main></div>
    {selectedClient && <div className="fixed inset-0 z-[4000] grid place-items-center bg-[#0A192F]/60 p-4"><div className="w-full max-w-lg rounded-3xl bg-white p-6"><div className="flex items-start justify-between"><div><p className="text-xs font-bold text-blue-700">{selectedClient.id}</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">{selectedClient.name}</h2></div><button onClick={() => setSelectedClient(null)} className="rounded-xl bg-slate-100 p-2"><X /></button></div><div className="mt-5 grid grid-cols-2 gap-3">{[["Correo", selectedClient.email], ["Ciudad", selectedClient.city], ["Solicitudes", selectedClient.requests], ["Servicios completados", selectedClient.completed]].map(([label, value]) => <div key={label} className="rounded-xl bg-slate-50 p-3"><p className="text-xs text-slate-400">{label}</p><p className="mt-1 text-sm font-bold text-[#0A192F]">{value}</p></div>)}</div><h3 className="mt-6 font-extrabold text-[#0A192F]">Historial asociado</h3><div className="mt-3 space-y-2">{requests.filter((item) => item.clientName === selectedClient.name).map((item) => <p key={item.id} className="rounded-xl border border-slate-200 p-3 text-sm"><strong>{item.id}</strong> · {item.service} · {item.status}</p>)}{!requests.some((item) => item.clientName === selectedClient.name) && <Empty text="Sin solicitudes asociadas." />}</div></div></div>}
    {selectedTech && <div className="fixed inset-0 z-[4000] grid place-items-center overflow-y-auto bg-[#0A192F]/65 p-4"><div className="my-6 w-full max-w-3xl rounded-3xl bg-white p-6 sm:p-8"><div className="flex items-start justify-between"><div><p className="text-xs font-bold text-orange-600">{selectedTech.id} · Expediente profesional</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">{selectedTech.name}</h2><p className="mt-1 text-sm text-slate-500">{selectedTech.specialty} · {selectedTech.city}, {selectedTech.coverage}</p></div><button onClick={() => setSelectedTechId(null)} className="rounded-xl bg-slate-100 p-2"><X /></button></div><div className="mt-5 grid gap-3 sm:grid-cols-2">{selectedTech.documents.map((document, index) => <article key={document.name} className="rounded-2xl border border-slate-200 p-4"><div className="flex items-start justify-between gap-2"><div><p className="text-sm font-extrabold text-[#0A192F]">{document.name}</p><p className="mt-1 text-xs text-slate-400">{document.uploadedAt || "Documento pendiente de cargar"}</p></div><FileCheck2 className="text-blue-600" /></div><span className={`mt-3 inline-flex rounded-full px-2.5 py-1 text-xs font-bold ${statePill(document.status)}`}>{document.status}</span><div className="mt-3 flex gap-2"><button disabled={!document.uploadedAt} onClick={() => updateTech({ ...selectedTech, documents: selectedTech.documents.map((item, itemIndex) => itemIndex === index ? { ...item, status: "Válido" } : item) })} className="rounded-lg bg-emerald-50 px-2 py-1.5 text-xs font-bold text-emerald-700 disabled:opacity-40">Válido</button><button disabled={!document.uploadedAt} onClick={() => updateTech({ ...selectedTech, documents: selectedTech.documents.map((item, itemIndex) => itemIndex === index ? { ...item, status: "Ilegible o incompleto" } : item) })} className="rounded-lg bg-red-50 px-2 py-1.5 text-xs font-bold text-red-700 disabled:opacity-40">Solicitar corrección</button><button disabled={!document.uploadedAt} onClick={() => window.alert("El visor requiere almacenamiento seguro de documentos. En este prototipo solo se muestra el estado del archivo, no su contenido.")} className="rounded-lg bg-blue-50 px-2 py-1.5 text-xs font-bold text-blue-700 disabled:opacity-40">Ampliar</button></div></article>)}</div><label className="mt-5 block"><span className="mb-2 block text-sm font-bold text-slate-700">Observaciones del Gerente</span><textarea rows={3} value={selectedTech.observation} onChange={(event) => updateTech({ ...selectedTech, observation: event.target.value })} className="w-full rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-blue-500" placeholder="Registra hallazgos o solicitudes de corrección..." /></label><div className="mt-5 rounded-2xl bg-slate-50 p-4"><p className="text-sm font-extrabold text-[#0A192F]">Lista de comprobación</p>{selectedTech.documents.filter((item) => item.required).map((item) => <p key={item.name} className="mt-2 flex items-center gap-2 text-xs text-slate-600">{item.status === "Válido" ? <CheckCircle2 size={15} className="text-emerald-600" /> : <XCircle size={15} className="text-red-500" />}{item.name} revisado y válido</p>)}</div><div className="mt-5 flex flex-col gap-3 sm:flex-row"><select value={rejectionReason} onChange={(event) => setRejectionReason(event.target.value)} className="rounded-xl border border-slate-200 px-3 py-3 text-sm"><option value="">Motivo para rechazo...</option><option>Documento ilegible</option><option>Información incompleta</option><option>Datos inconsistentes</option><option>Certificado pendiente</option><option>Documento no válido</option><option>Otro motivo</option></select><button disabled={!rejectionReason} onClick={() => { updateTech({ ...selectedTech, verification: "Rechazado", account: "Pendiente de activación", observation: rejectionReason }); addAudit("Verificación rechazada", selectedTech.id, "Rechazado"); setSelectedTechId(null); }} className="rounded-xl bg-red-50 px-4 py-3 text-sm font-extrabold text-red-700 disabled:opacity-40">Rechazar verificación</button><button disabled={!selectedTech.documents.filter((item) => item.required).every((item) => item.status === "Válido") || selectedTech.documents.some((item) => item.status === "Ilegible o incompleto")} onClick={() => setActivationOpen(true)} className="primary-btn ml-auto disabled:cursor-not-allowed disabled:bg-slate-300">Aprobar y activar técnico</button></div></div></div>}
    {activationOpen && selectedTech && <div className="fixed inset-0 z-[4100] grid place-items-center bg-[#0A192F]/70 p-4"><div className="w-full max-w-md rounded-3xl bg-white p-7"><p className="text-xs font-bold uppercase text-orange-600">Confirmación administrativa</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Aprobar y activar técnico</h2><div className="mt-5 space-y-2 rounded-2xl bg-slate-50 p-4 text-sm text-slate-600"><p><strong>Nombre:</strong> {selectedTech.name}</p><p><strong>Correo:</strong> {selectedTech.email}</p><p><strong>Especialidad:</strong> {selectedTech.specialty}</p><p><strong>Revisión:</strong> Documentos obligatorios válidos</p><p><strong>Cuenta actual:</strong> {selectedTech.account}</p></div><div className="mt-6 grid grid-cols-2 gap-3"><button onClick={() => setActivationOpen(false)} className="rounded-xl border border-slate-200 px-4 py-3 text-sm font-bold">Cancelar</button><button onClick={() => { updateTech({ ...selectedTech, verification: "Aprobado", account: "Activo" }); addAudit("Técnico aprobado y activado", selectedTech.id, "Aprobado"); setActivationOpen(false); setNotificationOpen(true); }} className="primary-btn">Confirmar activación</button></div></div></div>}
    {notificationOpen && selectedTech && <div className="fixed inset-0 z-[4200] grid place-items-center bg-[#0A192F]/70 p-4"><div className="w-full max-w-xl rounded-3xl bg-white p-7"><div className="flex items-start justify-between"><div><p className="text-xs font-bold text-blue-700">Correo simulado · No se enviará un mensaje real</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Notificar activación al técnico</h2></div><button onClick={() => { setNotificationOpen(false); setSelectedTechId(null); }} className="rounded-xl bg-slate-100 p-2"><X /></button></div><div className="mt-5 rounded-2xl bg-slate-50 p-4 text-sm"><p><strong>Para:</strong> {selectedTech.email}</p><p className="mt-2"><strong>Asunto:</strong> Tu cuenta de SOLEX ha sido aprobada y activada.</p><p className="mt-4 whitespace-pre-line leading-6 text-slate-600">{`Hola, ${selectedTech.name}:\n\nTe informamos que tu documentación ha sido revisada y tu registro como técnico en SOLEX ha sido aprobado.\n\nTu cuenta se encuentra activa. Ya puedes ingresar a la plataforma para completar tu perfil, consultar las funciones disponibles y recibir solicitudes de servicios de acuerdo con tu especialidad y zona de cobertura.\n\nIngresa a SOLEX utilizando el correo registrado y el método de acceso seguro que hayas configurado. Si necesitas ayuda, contacta al equipo de soporte de SOLEX.\n\n¡Bienvenido a SOLEX!`}</p></div><div className="mt-4 flex items-center justify-between"><span className={`rounded-full px-3 py-1.5 text-xs font-bold ${statePill(notificationState)}`}>{notificationState}</span><button onClick={() => { setNotificationState("Notificación simulada enviada"); addAudit("Notificación de activación simulada", selectedTech.id, "Enviada"); }} className="primary-btn">Enviar notificación</button></div></div></div>}
    {selectedReport && <div className="fixed inset-0 z-[4000] grid place-items-center bg-[#0A192F]/65 p-4"><div className="w-full max-w-lg rounded-3xl bg-white p-7"><div className="flex items-start justify-between"><div><p className="text-xs font-bold text-red-600">{selectedReport.id} · {selectedReport.priority}</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Revisar reporte</h2></div><button onClick={() => setSelectedReportId(null)} className="rounded-xl bg-slate-100 p-2"><X /></button></div><div className="mt-5 rounded-2xl bg-slate-50 p-4 text-sm text-slate-600"><p><strong>Cliente:</strong> {selectedReport.client}</p><p><strong>Técnico:</strong> {selectedReport.technician}</p><p><strong>Motivo:</strong> {selectedReport.reason}</p><p><strong>Servicio:</strong> {selectedReport.service}</p></div><label className="mt-5 block"><span className="mb-2 block text-sm font-bold">Observaciones y resolución</span><textarea rows={4} value={selectedReport.notes} onChange={(event) => setReports((items) => items.map((item) => item.id === selectedReport.id ? { ...item, notes: event.target.value, status: "En revisión" } : item))} className="w-full rounded-xl border border-slate-200 p-3 text-sm" placeholder="Documenta evidencias, respuestas y acciones..." /></label><button disabled={!selectedReport.notes.trim()} onClick={() => { setReports((items) => items.map((item) => item.id === selectedReport.id ? { ...item, status: "Resuelto" } : item)); addAudit("Reporte negativo resuelto", selectedReport.id, "Resuelto"); setSelectedReportId(null); }} className="primary-btn mt-5 w-full disabled:bg-slate-300">Registrar resolución y notificar</button></div></div>}
    {selectedManagerRequest && <div className="fixed inset-0 z-[4000] grid place-items-center bg-[#0A192F]/65 p-4"><div className="w-full max-w-xl rounded-3xl bg-white p-7"><div className="flex items-start justify-between"><div><p className="text-xs font-bold text-blue-700">{selectedManagerRequest.id}</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Detalle de solicitud</h2></div><button onClick={() => setSelectedRequestId(null)} className="rounded-xl bg-slate-100 p-2"><X /></button></div><div className="mt-5 space-y-3 rounded-2xl bg-slate-50 p-5 text-sm text-slate-600"><p><strong>Cliente:</strong> {selectedManagerRequest.clientName}</p><p><strong>Técnico:</strong> {selectedManagerRequest.technicianName}</p><p><strong>Servicio:</strong> {selectedManagerRequest.service}</p><p><strong>Dirección:</strong> {selectedManagerRequest.address}</p><p><strong>Descripción:</strong> {selectedManagerRequest.description}</p><p><strong>Mensajes:</strong> {selectedManagerRequest.messages.length}</p></div><span className={`mt-4 inline-flex rounded-full px-3 py-1.5 text-xs font-bold ${requestStatusStyles[selectedManagerRequest.status]}`}>{selectedManagerRequest.status}</span><p className="mt-4 text-xs text-slate-400">La conversación se muestra solo como conteo en Gerencia para proteger su contenido.</p></div></div>}
    {logoutOpen && <ConfirmDialog title="¿Deseas cerrar sesión?" message="Se cerrará tu sesión de Gerencia y regresarás al inicio. Los datos de demostración de esta sesión permanecerán en memoria hasta recargar la aplicación." confirmLabel="Sí, cerrar sesión" cancelLabel="No, continuar" destructive onCancel={() => setLogoutOpen(false)} onConfirm={onLogout} />}
  </div>;
}

type MultiServiceDraft = Record<string, { description: string; photos: string[] }>;

function MultiServiceWizard({ clientName, location, onCreate }: { clientName: string; location: [number, number]; onCreate: (requests: ServiceRequest[]) => void }) {
  const [step, setStep] = useState<1 | 2 | 3>(1);
  const [selected, setSelected] = useState<string[]>([]);
  const [details, setDetails] = useState<MultiServiceDraft>({});
  const [contact, setContact] = useState({ address: "", phone: "", email: "" });
  const toggleService = (service: string) => {
    setSelected((items) => items.includes(service) ? items.filter((item) => item !== service) : [...items, service]);
    setDetails((current) => current[service] ? current : { ...current, [service]: { description: "", photos: [] } });
  };
  const assignedTechnician = (service: string) => specialists.find((item) => item.specialty === service) ?? specialists[0];
  const canReview = selected.every((service) => details[service]?.description.trim().length >= 10) && Boolean(contact.address.trim() && contact.phone.trim() && contact.email.trim());
  const confirm = () => {
    const groupId = `SVX-${new Date().getFullYear()}-${String(Date.now()).slice(-5)}`;
    const createdAt = new Intl.DateTimeFormat("es-CO", { dateStyle: "medium", timeStyle: "short" }).format(new Date());
    const groupedRequests = selected.map((service, index): ServiceRequest => {
      const technician = assignedTechnician(service);
      return {
        id: `${groupId}-${String(index + 1).padStart(2, "0")}`,
        groupId,
        clientName,
        technicianId: technician.id,
        technicianName: technician.name,
        service,
        description: details[service].description.trim(),
        address: contact.address.trim(),
        location,
        contactPhone: contact.phone.trim(),
        contactEmail: contact.email.trim(),
        createdAt,
        photos: details[service].photos,
        status: "Pendiente de revisión",
        messages: [],
      };
    });
    onCreate(groupedRequests);
    setSelected([]);
    setDetails({});
    setContact({ address: "", phone: "", email: "" });
    setStep(1);
  };
  return (
    <section id="client-services" className="mt-8 scroll-mt-28 overflow-hidden rounded-3xl border border-slate-200 bg-white shadow-sm">
      <div className="border-b border-slate-100 bg-gradient-to-r from-blue-50 to-white p-6 sm:p-8">
        <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-center">
          <div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Solicitud conjunta</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">¿Qué servicios necesitas?</h2><p className="mt-1 text-sm text-slate-500">Selecciona uno o varios servicios y organiza todos los trabajos en una sola solicitud.</p></div>
          <div className="flex items-center gap-2">{[1, 2, 3].map((item) => <span key={item} className={`grid h-9 w-9 place-items-center rounded-full text-xs font-extrabold ${step >= item ? "bg-[#0A192F] text-white" : "bg-slate-100 text-slate-400"}`}>{item}</span>)}</div>
        </div>
      </div>
      <div className="p-6 sm:p-8">
        {step === 1 && <>
          <div className="grid gap-4 md:grid-cols-3">{services.map(({ name, description, icon: Icon, color }) => { const active = selected.includes(name); return <button key={name} onClick={() => toggleService(name)} className={`relative rounded-2xl border-2 p-5 text-left transition ${active ? "border-blue-600 bg-blue-50 shadow-sm" : "border-slate-100 bg-white hover:border-blue-200"}`}><span className={`grid h-12 w-12 place-items-center rounded-xl ${color}`}><Icon size={23} /></span><p className="mt-4 font-extrabold text-[#0A192F]">{name}</p><p className="mt-1 text-xs leading-5 text-slate-500">{description}</p><span className={`absolute right-4 top-4 grid h-6 w-6 place-items-center rounded-full border-2 ${active ? "border-blue-600 bg-blue-600 text-white" : "border-slate-300 text-transparent"}`}><Check size={14} /></span></button>; })}</div>
          <div className="mt-6 rounded-2xl bg-slate-50 p-5"><div className="flex flex-wrap items-center justify-between gap-3"><div><p className="text-sm font-extrabold text-[#0A192F]">Servicios seleccionados</p><p className="text-xs text-slate-500">{selected.length ? `${selected.length} servicio(s) dentro de la solicitud` : "Aún no has seleccionado servicios"}</p></div>{selected.length > 0 && <button onClick={() => setSelected([])} className="text-xs font-bold text-red-600">Eliminar selección</button>}</div><div className="mt-3 flex flex-wrap gap-2">{selected.map((item) => <span key={item} className="flex items-center gap-2 rounded-full bg-white px-3 py-2 text-xs font-bold text-slate-700 shadow-sm">{item}<button onClick={() => toggleService(item)} className="text-slate-400 hover:text-red-500" aria-label={`Eliminar ${item}`}><X size={14} /></button></span>)}</div></div>
          <button disabled={!selected.length} onClick={() => setStep(2)} className="primary-btn mt-6 w-full py-3.5 disabled:cursor-not-allowed disabled:bg-slate-300">Continuar con la solicitud <ArrowRight size={17} /></button>
        </>}
        {step === 2 && <>
          <div className="space-y-5">{selected.map((service) => { const Icon = services.find((item) => item.name === service)?.icon ?? Wrench; const data = details[service] ?? { description: "", photos: [] }; return <article key={service} className="rounded-2xl border border-slate-200 p-5"><div className="flex items-center gap-3"><span className="grid h-10 w-10 place-items-center rounded-xl bg-blue-50 text-blue-700"><Icon size={19} /></span><div><h3 className="font-extrabold text-[#0A192F]">{service}</h3><p className="text-xs text-slate-500">Describe únicamente el problema de esta especialidad.</p></div></div><label className="mt-4 block"><span className="mb-2 block text-sm font-bold text-slate-700">Descripción específica <b className="text-red-500">*</b></span><textarea required minLength={10} rows={4} value={data.description} onChange={(event) => setDetails({ ...details, [service]: { ...data, description: event.target.value } })} placeholder={`Explica qué necesitas solucionar en ${service.toLowerCase()}...`} className="w-full resize-none rounded-xl border border-slate-200 p-3 text-sm outline-none focus:border-blue-500 focus:ring-4 focus:ring-blue-100" /></label><label className="mt-3 flex cursor-pointer items-center gap-3 rounded-xl border border-dashed border-blue-200 bg-blue-50/50 p-3"><ImagePlus size={19} className="text-blue-600" /><span className="text-xs"><strong className="block text-[#0A192F]">Adjuntar fotografías de {service}</strong><span className="text-slate-500">{data.photos.length ? `${data.photos.length} fotografía(s) adjunta(s)` : "Opcional · JPG, PNG o WEBP"}</span></span><input type="file" multiple accept="image/*" className="sr-only" onChange={(event) => setDetails({ ...details, [service]: { ...data, photos: Array.from(event.target.files ?? []).map((file) => URL.createObjectURL(file)) } })} /></label>{data.photos.length > 0 && <div className="mt-3 flex gap-2 overflow-x-auto">{data.photos.map((photo, index) => <img key={photo} src={photo} alt={`Evidencia ${index + 1} de ${service}`} className="h-16 w-20 rounded-lg object-cover" />)}</div>}</article>; })}</div>
          <div className="mt-6 grid gap-4 sm:grid-cols-2"><Field label="Dirección de los trabajos" value={contact.address} onChange={(address) => setContact({ ...contact, address })} placeholder="Barrio, dirección y referencia" icon={<MapPin size={17} />} /><Field label="Teléfono de contacto" value={contact.phone} onChange={(phone) => setContact({ ...contact, phone })} placeholder="Número de contacto" type="tel" icon={<Phone size={17} />} /><Field label="Correo electrónico" value={contact.email} onChange={(email) => setContact({ ...contact, email })} placeholder="correo@ejemplo.com" type="email" /></div>
          <div className="mt-6 grid grid-cols-2 gap-3"><button onClick={() => setStep(1)} className="secondary-btn">Volver a servicios</button><button disabled={!canReview} onClick={() => setStep(3)} className="primary-btn disabled:cursor-not-allowed disabled:bg-slate-300">Revisar solicitud <ArrowRight size={16} /></button></div>
        </>}
        {step === 3 && <>
          <div className="flex items-center justify-between gap-3"><div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Resumen antes de enviar</p><h3 className="mt-1 text-xl font-extrabold text-[#0A192F]">{selected.length} servicios en una solicitud</h3></div><button onClick={() => setStep(2)} className="flex items-center gap-2 rounded-xl bg-blue-50 px-3 py-2 text-xs font-extrabold text-blue-700"><Pencil size={14} />Editar solicitud</button></div>
          <div className="mt-5 space-y-4">{selected.map((service) => { const technician = assignedTechnician(service); return <article key={service} className="rounded-2xl border border-slate-200 p-5"><div className="flex flex-wrap items-start justify-between gap-3"><div><p className="font-extrabold text-[#0A192F]">{service}</p><p className="mt-1 text-xs text-blue-700">Técnico sugerido: {technician.name}</p></div><span className="rounded-full bg-amber-50 px-3 py-1 text-xs font-bold text-amber-700">Pendiente de revisión</span></div><p className="mt-3 text-sm leading-6 text-slate-600">{details[service].description}</p>{details[service].photos.length > 0 && <div className="mt-3 flex gap-2">{details[service].photos.map((photo) => <img key={photo} src={photo} alt={`Adjunto de ${service}`} className="h-14 w-16 rounded-lg object-cover" />)}</div>}<p className="mt-3 flex items-center gap-2 text-xs text-slate-400"><MessageCircle size={14} />Tendrá una conversación independiente con {technician.name}</p></article>; })}</div>
          <div className="mt-5 grid gap-3 rounded-2xl bg-slate-50 p-5 text-sm sm:grid-cols-3"><p><span className="block text-xs text-slate-400">Dirección y GPS</span><strong className="text-[#0A192F]">{contact.address}</strong><span className="mt-1 block text-[10px] text-blue-600">{location[0].toFixed(5)}, {location[1].toFixed(5)}</span></p><p><span className="block text-xs text-slate-400">Teléfono</span><strong className="text-[#0A192F]">{contact.phone}</strong></p><p><span className="block text-xs text-slate-400">Correo</span><strong className="text-[#0A192F]">{contact.email}</strong></p></div>
          <div className="mt-4 rounded-xl bg-orange-50 p-3 text-xs leading-5 text-orange-800">Cada servicio se asignará por especialidad y mantendrá su propio estado, fotografías y chat. Solvex no procesa pagos ni mezcla las condiciones acordadas con cada técnico.</div>
          <div className="mt-6 grid grid-cols-2 gap-3"><button onClick={() => setStep(2)} className="secondary-btn">Editar solicitud</button><button onClick={confirm} className="primary-btn">Confirmar solicitud <CheckCircle2 size={17} /></button></div>
        </>}
      </div>
    </section>
  );
}

function RoleDashboard({ role, name, onLogout, requests, setRequests }: { role: Role; name: string; onLogout: () => void; requests: ServiceRequest[]; setRequests: React.Dispatch<React.SetStateAction<ServiceRequest[]>> }) {
  const [selectedSpecialist, setSelectedSpecialist] = useState<Specialist | null>(null);
  const [requestSpecialist, setRequestSpecialist] = useState<Specialist | null>(null);
  const [activeRequestId, setActiveRequestId] = useState<string | null>(null);
  const [mapRequestId, setMapRequestId] = useState<string | null>(null);
  const [notice, setNotice] = useState("");
  const [supportOpen, setSupportOpen] = useState(false);
  const [notificationsOpen, setNotificationsOpen] = useState(false);
  const [logoutOpen, setLogoutOpen] = useState(false);
  const [userPosition, setUserPosition] = useState<[number, number]>([4.565, -74.15]);
  const [gpsLoading, setGpsLoading] = useState(false);
  const [gpsUpdatedAt, setGpsUpdatedAt] = useState("ubicación de demostración");
  const refreshGps = () => {
    setGpsLoading(true);
    if (!navigator.geolocation) {
      setGpsUpdatedAt("geolocalización no disponible en este navegador");
      setGpsLoading(false);
      return;
    }
    navigator.geolocation.getCurrentPosition(
      ({ coords }) => {
        setUserPosition([coords.latitude, coords.longitude]);
        setGpsUpdatedAt("ahora");
        setGpsLoading(false);
      },
      () => {
        setGpsUpdatedAt("permiso pendiente o ubicación no disponible");
        setGpsLoading(false);
      },
      { enableHighAccuracy: true, maximumAge: 30000 },
    );
  };
  useEffect(() => {
    if (role === "cliente") refreshGps();
  }, [role]);
  if (role === "gerente") return <Dashboard role={role} name={name} onLogout={onLogout} />;
  const mine = requests.filter((request) => role === "técnico" ? request.technicianId === "TEC-0241" : request.clientName === name);
  const groupedMine = Object.values(mine.reduce<Record<string, ServiceRequest[]>>((groups, request) => {
    (groups[request.groupId] ??= []).push(request);
    return groups;
  }, {}));
  const activeRequest = requests.find((request) => request.id === activeRequestId);
  const mapRequest = requests.find((request) => request.id === mapRequestId);
  const mapPosition = mapRequest?.location ?? (role === "técnico" && mine[0]?.location ? mine[0].location : userPosition);
  const updateRequest = (updated: ServiceRequest) => setRequests((items) => items.map((item) => item.id === updated.id ? updated : item));
  const showNotice = (text: string) => { setNotice(text); setTimeout(() => setNotice(""), 4000); };
  return (
    <div className="min-h-screen bg-[#F8FAFC] text-slate-800">
      <header className="sticky top-0 z-[1000] border-b border-slate-100 bg-white"><div className="mx-auto flex h-[72px] max-w-[1440px] items-center justify-between px-5 lg:px-8"><Logo compact /><div className="flex items-center gap-3"><button onClick={() => setNotificationsOpen(true)} className="relative rounded-xl bg-slate-50 p-2.5 text-slate-500" title="Abrir notificaciones"><Bell size={19} />{mine.some((request) => request.status === "Pendiente de revisión" || (request.messages.length > 0 && request.messages.at(-1)?.sender !== role)) && <span className="absolute right-2 top-2 h-2 w-2 rounded-full bg-orange-500" />}</button><div className="hidden text-right sm:block"><p className="text-sm font-bold text-[#092b57]">{name}</p><p className="text-xs capitalize text-slate-500">{role}</p></div><span className="grid h-10 w-10 place-items-center rounded-full bg-blue-100 font-extrabold text-blue-700">{name.charAt(0)}</span><button onClick={() => setLogoutOpen(true)} className="rounded-xl p-2 text-slate-400 hover:bg-red-50 hover:text-red-500" title="Cerrar sesión"><LogOut size={19} /></button></div></div><nav className="mx-auto flex max-w-[1440px] gap-2 overflow-x-auto border-t border-slate-100 px-5 py-2 lg:px-8">{(role === "cliente" ? [["GPS", "#gps-panel"], ["Servicios", "#client-services"], ["Buscar técnicos", "#specialists"], ["Mis solicitudes", "#client-requests"], ["Calificaciones y reseñas", "#reviews-panel"], ["Ayuda y soporte", "support"]] : [["GPS de solicitudes", "#gps-panel"], ["Mi perfil", "#professional-profile"], ["Mis herramientas", "#tools"], ["Mis trabajos realizados", "#completed-work"], ["Mensajes", "#tech-requests"], ["Membresía", "membership"]]).map(([label, target]) => <button key={label} onClick={() => { if (target === "support") setSupportOpen(true); else if (target === "membership") showNotice("Tu membresía profesional está activa. El cobro mostrado es informativo dentro del prototipo."); else document.querySelector(target)?.scrollIntoView({ behavior: "smooth" }); }} className="shrink-0 rounded-full bg-slate-50 px-3 py-2 text-xs font-bold text-slate-600 hover:bg-blue-50 hover:text-blue-700">{label}</button>)}</nav></header>
      <main className="mx-auto max-w-[1440px] px-5 py-8 lg:px-8">
        <div className="flex flex-col justify-between gap-4 sm:flex-row sm:items-end"><div><p className="text-sm font-bold text-orange-500">Panel de {role}</p><h1 className="mt-1 text-3xl font-extrabold tracking-tight text-[#092b57]">Hola, {name.split(" ")[0]}</h1><p className="mt-1 text-sm text-slate-500">{role === "técnico" ? "Administra tu perfil, solicitudes y conversaciones." : "Encuentra profesionales y controla tus solicitudes."}</p></div>{role === "cliente" && <button onClick={() => setSupportOpen(true)} className="flex items-center gap-2 self-start rounded-xl border border-slate-200 bg-white px-4 py-3 text-sm font-extrabold text-[#0A192F] shadow-sm"><Headphones size={17} className="text-blue-600" />Soporte privado</button>}</div>
        <section id="gps-panel" className="mt-7 scroll-mt-32">
          <div className="mb-4 flex flex-col justify-between gap-3 sm:flex-row sm:items-end"><div><p className="text-xs font-extrabold uppercase tracking-wider text-blue-700">Ubicación vinculada</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">{role === "cliente" ? "GPS y cobertura del servicio" : "GPS de la solicitud recibida"}</h2><p className="mt-1 text-sm text-slate-500">{role === "cliente" ? "Autoriza tu ubicación actual y complementa la dirección en el formulario de solicitud." : mine[0] ? `${mine[0].id} · ${mine[0].address}` : "Cuando recibas una solicitud, su ubicación aparecerá en este mapa."}</p></div>{role === "cliente" && <button onClick={refreshGps} className="flex items-center justify-center gap-2 rounded-xl border border-blue-200 bg-white px-4 py-3 text-sm font-extrabold text-blue-700"><RefreshCw size={16} className={gpsLoading ? "animate-spin" : ""} />Usar mi ubicación actual</button>}</div>
          <div className="mb-4 flex items-start gap-3 rounded-2xl border border-blue-100 bg-blue-50 p-4"><LocateFixed size={20} className="mt-0.5 shrink-0 text-blue-700" /><div><p className="text-sm font-extrabold text-[#0A192F]">{role === "cliente" ? "Punto GPS listo para asociar" : "Ubicación proporcionada por el cliente"}</p><p className="mt-1 text-xs leading-5 text-slate-500">Coordenadas: {mapPosition[0].toFixed(5)}, {mapPosition[1].toFixed(5)} · {role === "cliente" ? `Actualizado: ${gpsUpdatedAt}` : "Vinculada por identificador de solicitud"}</p><p className="mt-1 text-[11px] text-slate-400">La sincronización en tiempo real entre dispositivos requiere backend, permisos de geolocalización y un servicio de notificaciones.</p></div></div>
          <MapView userPosition={mapPosition} locationLabel={mapRequest ? `Servicio ${mapRequest.id} · ${mapRequest.clientName}` : role === "cliente" ? "Tu ubicación actual para el servicio" : mine[0] ? `Servicio ${mine[0].id} · ${mine[0].clientName}` : "Ubicación pendiente de una solicitud"} />
        </section>
        {role === "técnico" ? <>
          <div className="mt-7 grid gap-3 sm:grid-cols-2 lg:grid-cols-5">{[[BriefcaseBusiness, "Mi perfil profesional", "#professional-profile"], [Pencil, "Editar mis datos", "#professional-profile"], [Wrench, "Mis herramientas", "#tools"], [Camera, "Mis trabajos realizados", "#completed-work"], [MessageCircle, "Mensajes y conversaciones", "#tech-requests"]].map(([Icon, label, href]) => { const ItemIcon = Icon as typeof Wrench; return <button key={String(label)} onClick={() => { document.querySelector(String(href))?.scrollIntoView({ behavior: "smooth" }); if (label === "Editar mis datos") window.dispatchEvent(new Event("edit-tech-profile")); }} className="flex items-center gap-3 rounded-2xl border border-slate-200 bg-white p-4 text-left text-sm font-extrabold text-[#0A192F] shadow-sm"><span className="grid h-10 w-10 shrink-0 place-items-center rounded-xl bg-blue-50 text-blue-700"><ItemIcon size={18} /></span>{String(label)}</button>; })}</div>
          <div className="mt-5 grid gap-4 sm:grid-cols-2 lg:grid-cols-5">{[["Nuevas solicitudes", mine.filter((r) => r.status === "Pendiente de revisión").length], ["En conversación", mine.filter((r) => r.status === "En conversación" || r.status === "Pendiente de confirmación").length], ["Servicios aceptados", mine.filter((r) => r.status === "Aceptada").length], ["En proceso", mine.filter((r) => r.status === "En proceso").length], ["Historial", mine.filter((r) => r.status === "Finalizada").length]].map(([label, value]) => <div key={label} className="rounded-2xl bg-[#0A192F] p-5 text-white"><p className="text-2xl font-extrabold">{value}</p><p className="mt-1 text-xs text-blue-200">{label}</p></div>)}</div>
          <div className="mt-7 grid gap-6 xl:grid-cols-[1.1fr_.9fr]"><ProfessionalProfile /><section id="tech-requests"><div className="mb-4"><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Notificaciones</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Nuevas solicitudes</h2></div><div className="space-y-4">{mine.map((request) => <RequestCard key={request.id} request={request} onOpen={() => setActiveRequestId(request.id)} onRespond={() => { if (request.status === "Pendiente de revisión") updateRequest({ ...request, status: "En conversación" }); setActiveRequestId(request.id); }} />)}{mine.length === 0 && <div className="rounded-3xl border border-dashed border-slate-200 bg-white p-10 text-center text-slate-400">No hay solicitudes asignadas.</div>}</div></section></div>
        </> : <>
          <section className="mt-7 rounded-3xl bg-[#0A192F] p-6 text-white sm:p-8"><div className="flex flex-col justify-between gap-5 lg:flex-row lg:items-center"><div><p className="text-xs font-bold uppercase tracking-wider text-orange-300">Flujo transparente</p><h2 className="mt-2 text-2xl font-extrabold">Busca, conversa y acuerda directamente</h2><p className="mt-2 max-w-2xl text-sm leading-6 text-blue-100/80">Cada solicitud conserva su descripción, fotografías, técnico, estado y conversación bajo un identificador único.</p></div><div className="flex items-center gap-3 rounded-2xl bg-white/10 p-4"><Handshake className="text-orange-400" /><p className="text-xs leading-5 text-blue-100">Sin pagos ni comisiones dentro de Solvex.<br /><strong className="text-white">El acuerdo es entre las partes.</strong></p></div></div></section>
          <MultiServiceWizard clientName={name} location={userPosition} onCreate={(created) => { setRequests((items) => [...created, ...items]); showNotice(`Solicitud conjunta ${created[0].groupId} registrada y notificada en el panel de cada técnico dentro de este prototipo.`); setTimeout(() => document.getElementById("client-requests")?.scrollIntoView({ behavior: "smooth" }), 150); }} />
          {mine.length > 0 && <section id="client-requests" className="mt-8 scroll-mt-28"><div className="flex items-end justify-between"><div><p className="text-xs font-extrabold uppercase tracking-wider text-[#FF6B00]">Seguimiento conjunto</p><h2 className="mt-1 text-2xl font-extrabold text-[#0A192F]">Mis solicitudes</h2></div><span className="text-xs font-bold text-slate-400">{groupedMine.length} solicitudes · {mine.length} servicios</span></div><div className="mt-4 space-y-5">{groupedMine.map((group) => <article key={group[0].groupId} className="rounded-3xl border border-slate-200 bg-slate-50 p-4 sm:p-5"><div className="mb-4 flex flex-wrap items-center justify-between gap-3"><div><p className="text-xs font-extrabold text-blue-700">Solicitud principal {group[0].groupId}</p><p className="mt-1 text-sm text-slate-500">{group.length} servicio(s) · {group[0].address}</p></div><div className="flex -space-x-2">{group.map((request) => <span key={request.id} title={request.technicianName} className="grid h-9 w-9 place-items-center rounded-full border-2 border-white bg-[#0A192F] text-[10px] font-extrabold text-white">{request.technicianName.split(" ").map((part) => part[0]).join("").slice(0, 2)}</span>)}</div></div><div className="grid gap-4 lg:grid-cols-2">{group.map((request) => <RequestCard key={request.id} request={request} onOpen={() => setActiveRequestId(request.id)} />)}</div></article>)}</div></section>}
          <SpecialistCatalog onSelect={setSelectedSpecialist} onViewReviews={() => document.getElementById("reviews-panel")?.scrollIntoView({ behavior: "smooth" })} />
          <ReviewsPanel />
        </>}
      </main>
      {selectedSpecialist && <TechnicianProfileModal specialist={selectedSpecialist} onClose={() => setSelectedSpecialist(null)} onRequest={() => { setRequestSpecialist(selectedSpecialist); setSelectedSpecialist(null); }} />}
      {requestSpecialist && <RequestFormModal specialist={requestSpecialist} clientName={name} location={userPosition} onClose={() => setRequestSpecialist(null)} onCreate={(request) => { setRequests((items) => [request, ...items]); setRequestSpecialist(null); showNotice(`Solicitud ${request.id} registrada y visible para ${request.technicianName} dentro de este prototipo.`); setTimeout(() => document.getElementById("client-requests")?.scrollIntoView({ behavior: "smooth" }), 150); }} />}
      {activeRequest && <RequestChat request={activeRequest} role={role} onClose={() => setActiveRequestId(null)} onUpdate={updateRequest} onShowLocation={(request) => setMapRequestId(request.id)} />}
      {notificationsOpen && <div className="fixed inset-0 z-[3600] bg-[#0A192F]/55 p-4 backdrop-blur-sm"><aside className="ml-auto h-full w-full max-w-md overflow-y-auto rounded-3xl bg-white p-6 shadow-2xl"><div className="flex items-center justify-between"><div><p className="text-xs font-bold uppercase text-orange-600">Centro de notificaciones</p><h2 className="mt-1 text-xl font-extrabold text-[#0A192F]">Actividad relacionada</h2></div><button onClick={() => setNotificationsOpen(false)} className="rounded-xl bg-slate-100 p-2"><X /></button></div><div className="mt-5 space-y-3">{mine.map((request) => <article key={request.id} className="rounded-2xl border border-slate-200 p-4"><div className="flex items-center justify-between gap-2"><p className="text-sm font-extrabold text-[#0A192F]">{request.service} · {request.id}</p><span className={`rounded-full px-2 py-1 text-[10px] font-bold ${requestStatusStyles[request.status]}`}>{request.status}</span></div><p className="mt-2 text-xs font-bold text-slate-600">{role === "técnico" ? `Cliente: ${request.clientName}` : `Técnico: ${request.technicianName}`}</p><p className="mt-1 line-clamp-2 text-xs leading-5 text-slate-500">{request.description}</p><div className="mt-2 space-y-1 text-[11px] text-slate-400"><p className="flex items-center gap-1"><MapPin size={12} />{request.address}</p><p className="flex items-center gap-1"><Clock3 size={12} />{request.createdAt} · {request.messages.length} mensajes</p></div>{request.photos.length > 0 && <div className="mt-2 flex gap-2">{request.photos.slice(0, 2).map((photo) => <img key={photo} src={photo} alt="Adjunto de la solicitud" className="h-12 w-14 rounded-lg object-cover" />)}</div>}<div className="mt-3 grid grid-cols-2 gap-2"><button onClick={() => { setNotificationsOpen(false); setActiveRequestId(request.id); }} className="rounded-xl border border-slate-200 px-3 py-2 text-xs font-extrabold text-[#0A192F]">Ver solicitud</button><button onClick={() => { if (role === "técnico" && request.status === "Pendiente de revisión") updateRequest({ ...request, status: "En conversación" }); setNotificationsOpen(false); setActiveRequestId(request.id); }} className="rounded-xl bg-[#0A192F] px-3 py-2 text-xs font-extrabold text-white">{role === "técnico" ? "Responder al cliente" : "Abrir conversación"}</button></div></article>)}{mine.length === 0 && <p className="rounded-2xl bg-slate-50 p-6 text-center text-sm text-slate-400">No tienes notificaciones relacionadas.</p>}</div></aside></div>}
      {supportOpen && <div className="fixed inset-0 z-[3500] bg-[#0A192F]/55 backdrop-blur-sm"><aside className="absolute inset-y-0 right-0 w-full max-w-3xl overflow-y-auto bg-[#F8FAFC] p-4 shadow-2xl sm:p-7"><div className="mb-4 flex items-center justify-between"><div><p className="text-xs font-extrabold uppercase tracking-wider text-blue-600">Área privada del cliente</p><h2 className="mt-1 text-xl font-extrabold text-[#0A192F]">Soporte y seguimiento</h2></div><button onClick={() => setSupportOpen(false)} className="rounded-xl bg-white p-2.5 text-slate-500 shadow-sm"><X size={20} /></button></div><ComplaintsPanel /></aside></div>}
      {notice && <div className="fixed bottom-6 left-1/2 z-[4000] flex -translate-x-1/2 items-center gap-3 rounded-2xl bg-[#092b57] px-5 py-4 text-sm font-semibold text-white shadow-2xl"><CheckCircle2 className="text-emerald-400" />{notice}</div>}
      {logoutOpen && <ConfirmDialog title="¿Deseas cerrar sesión?" message="Regresarás al inicio y se cerrará el acceso a tu panel privado." confirmLabel="Sí, cerrar sesión" cancelLabel="No, continuar" destructive onCancel={() => setLogoutOpen(false)} onConfirm={onLogout} />}
    </div>
  );
}

function AdminPanel({ superAdmin }: { superAdmin: boolean }) {
  const initialRows = [
    ["TEC-0241", "Daniel Rojas", "Electricidad", "Verificado", "Ciudad Bolívar"],
    ["TEC-0242", "María Vega", "Gas", "Pendiente", "Ciudad Bolívar"],
    ["TEC-0243", "Luis Herrera", "Cerrajería", "Verificado", "Ciudad Bolívar"],
  ];
  const [rows, setRows] = useState(initialRows);
  const [adminOffers, setAdminOffers] = useState(JOB_OFFERS.slice(0, 2));
  const [adminNotice, setAdminNotice] = useState("");
  const notify = (message: string) => {
    setAdminNotice(message);
    setTimeout(() => setAdminNotice(""), 3500);
  };
  return (
    <>
      {superAdmin && (
        <div className="mb-6 flex flex-col justify-between gap-4 rounded-3xl bg-[#0A192F] p-6 text-white sm:flex-row sm:items-center">
          <div className="flex items-center gap-4"><span className="grid h-12 w-12 place-items-center rounded-2xl bg-white/10 text-orange-400"><ShieldCheck /></span><div><p className="text-xs font-bold uppercase tracking-wider text-blue-200">Acceso de Gerencia</p><h2 className="mt-1 text-xl font-extrabold">Control global del sistema</h2><p className="mt-1 text-sm text-blue-100/70">Auditoría, ofertas, especialistas y parámetros de Solvex.</p></div></div>
          <button onClick={() => notify("Parámetros globales abiertos para edición.")} className="flex items-center justify-center gap-2 rounded-xl bg-white px-4 py-3 text-sm font-extrabold text-[#0A192F] hover:bg-blue-50 active:scale-[.98]"><Settings2 size={17} />Configurar sistema</button>
        </div>
      )}
      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
        {[[UsersRound, "248", "Usuarios activos"], [ShieldCheck, "64", "Técnicos verificados"], [FileCheck2, "137", "Servicios realizados"], [Building2, "12", "Gerentes activos"]].map(([Icon, number, label], i) => {
          const StatIcon = Icon as typeof UsersRound;
          return <div key={String(label)} className="rounded-2xl border border-slate-100 bg-white p-5 shadow-sm"><span className={`grid h-10 w-10 place-items-center rounded-xl ${i === 2 ? "bg-orange-50 text-orange-500" : "bg-blue-50 text-blue-600"}`}><StatIcon size={20} /></span><p className="mt-4 text-2xl font-extrabold text-[#092b57]">{String(number)}</p><p className="text-sm text-slate-500">{String(label)}</p></div>;
        })}
      </div>
      <div className="mt-6 overflow-hidden rounded-3xl border border-slate-100 bg-white shadow-sm">
        <div className="flex flex-col gap-4 border-b border-slate-100 p-6 sm:flex-row sm:items-center sm:justify-between"><div><h2 className="text-lg font-extrabold text-[#092b57]">Validación de técnicos</h2><p className="text-sm text-slate-500">Gestiona documentos, certificados y estados.</p></div><div className="relative"><Search size={17} className="absolute left-3 top-1/2 -translate-y-1/2 text-slate-400" /><input placeholder="Buscar registro" className="rounded-xl border border-slate-200 py-2.5 pl-10 pr-4 text-sm outline-none" /></div></div>
        <div className="overflow-x-auto"><table className="w-full min-w-[760px] text-left text-sm"><thead className="bg-slate-50 text-xs uppercase tracking-wider text-slate-400"><tr>{["ID", "Nombre", "Categoría", "Estado", "Zona", "Acción"].map((h) => <th key={h} className="px-6 py-4">{h}</th>)}</tr></thead><tbody>{rows.map((row) => <tr key={row[0]} className="border-t border-slate-100">{row.map((cell, i) => <td key={cell} className={`px-6 py-4 ${i === 1 ? "font-bold text-[#092b57]" : "text-slate-500"}`}>{i === 3 ? <span className={`rounded-full px-2.5 py-1 text-xs font-bold ${cell === "Verificado" ? "bg-emerald-50 text-emerald-600" : "bg-orange-50 text-orange-600"}`}>{cell}</span> : cell}</td>)}<td className="px-6 py-4"><div className="flex items-center gap-2"><button onClick={() => notify(`Perfil ${row[0]} abierto para edición.`)} className="rounded-lg p-2 text-blue-700 hover:bg-blue-50 active:scale-95" title="Editar especialista"><Pencil size={16} /></button>{superAdmin && <button onClick={() => setRows(rows.filter((item) => item[0] !== row[0]))} className="rounded-lg p-2 text-red-500 hover:bg-red-50 active:scale-95" title="Eliminar especialista"><Trash2 size={16} /></button>}</div></td></tr>)}</tbody></table></div>
      </div>
      {superAdmin && (
        <div className="mt-6 grid gap-5 lg:grid-cols-2">
          <div className="rounded-3xl border border-slate-100 bg-white p-6 shadow-sm"><div className="flex items-center justify-between"><div><h3 className="font-extrabold text-[#0A192F]">Gestión de ofertas</h3><p className="mt-1 text-sm text-slate-500">Edita o elimina solicitudes activas.</p></div><FileCheck2 className="text-orange-500" /></div><div className="mt-4 space-y-3">{adminOffers.map((offer) => <div key={offer.id} className="flex items-center justify-between rounded-xl bg-slate-50 p-3"><div><p className="text-sm font-bold text-[#0A192F]">{offer.category} · {offer.address}</p><p className="text-xs text-slate-400">{offer.required}</p></div><div className="flex"><button onClick={() => notify(`Oferta ${offer.id} lista para editar.`)} className="rounded-lg p-2 text-blue-600 hover:bg-blue-100"><Pencil size={15} /></button><button onClick={() => { setAdminOffers(adminOffers.filter((item) => item.id !== offer.id)); notify(`Oferta ${offer.id} eliminada del tablero.`); }} className="rounded-lg p-2 text-red-500 hover:bg-red-100"><Trash2 size={15} /></button></div></div>)}{adminOffers.length === 0 && <p className="rounded-xl border border-dashed border-slate-200 p-5 text-center text-sm text-slate-400">No hay ofertas activas.</p>}</div></div>
          <div className="rounded-3xl border border-slate-100 bg-white p-6 shadow-sm"><div className="flex items-center justify-between"><div><h3 className="font-extrabold text-[#0A192F]">Servicios y parámetros</h3><p className="mt-1 text-sm text-slate-500">Descripción, cobertura y reglas globales.</p></div><Settings2 className="text-blue-600" /></div><div className="mt-4 space-y-2">{services.map((service) => <button key={service.name} onClick={() => notify(`${service.name} abierto para modificar descripción.`)} className="flex w-full items-center justify-between rounded-xl border border-slate-100 px-4 py-3 text-left text-sm font-bold text-[#0A192F] hover:border-blue-200 hover:bg-blue-50">{service.name}<Pencil size={15} className="text-slate-400" /></button>)}</div></div>
        </div>
      )}
      <div className="mt-6 rounded-3xl border border-blue-100 bg-blue-50 p-6"><h3 className="font-extrabold text-[#092b57]">Modelo de datos validado</h3><p className="mt-2 text-sm leading-6 text-slate-600">Las entidades Usuario, Técnico, Solicitud, Servicio, Reseña, Mensaje y Notificación usan identificadores únicos. Cada conversación conserva la relación exclusiva con su solicitud, cliente y técnico, sin gestionar transacciones económicas.</p></div>
      {adminNotice && <div className="fixed bottom-6 left-1/2 z-[2000] flex -translate-x-1/2 items-center gap-2 rounded-2xl bg-[#0A192F] px-5 py-4 text-sm font-bold text-white shadow-2xl"><CheckCircle2 className="text-[#10B981]" />{adminNotice}</div>}
    </>
  );
}

function Footer() {
  return (
    <footer className="border-t border-slate-100 bg-white py-10">
      <div className="mx-auto flex max-w-7xl flex-col items-center justify-between gap-6 px-5 text-center sm:flex-row sm:text-left lg:px-8">
        <Logo compact /><p className="text-sm text-slate-500">© 2025 Solvex. Hecho para Ciudad Bolívar, Bogotá.</p>
        <div className="flex gap-5 text-sm font-semibold text-slate-500"><span className="flex items-center gap-1"><Phone size={15} /> Soporte</span><span>Privacidad</span></div>
      </div>
    </footer>
  );
}

const initialClients: ClientRecord[] = [
  { id: "CLI-0101", name: "Carlos Ramírez", email: "carlos@email.co", registeredAt: "12 jun 2025 · 8:30 a. m.", lastAccess: "Hoy · 9:15 a. m.", status: "Activo", city: "Bogotá", requests: 3, completed: 2 },
  { id: "CLI-0102", name: "Laura Martínez", email: "laura@email.co", registeredAt: "10 jun 2025 · 2:10 p. m.", lastAccess: "16 jun 2025", status: "Activo", city: "Bogotá", requests: 2, completed: 2 },
  { id: "CLI-0103", name: "Andrés Gómez", email: "andres@email.co", registeredAt: "2 may 2025 · 11:40 a. m.", lastAccess: "No disponible", status: "Inactivo", city: "Bogotá", requests: 0, completed: 0 },
];

const initialTechnicians: TechnicianRecord[] = [
  { id: "TEC-0241", name: "Javier Moreno", email: "javier@solvex.co", phone: "310 456 7821", specialty: "Electricidad", city: "Bogotá", coverage: "Lucero Alto", registeredAt: "8 jun 2025 · 9:20 a. m.", verification: "Aprobado", account: "Activo", rating: 4.9, reports: 0, observation: "", documents: [{ name: "Documento de identidad", uploadedAt: "8 jun 2025", status: "Válido", required: true }, { name: "Certificado profesional", uploadedAt: "8 jun 2025", status: "Válido", required: true }] },
  { id: "TEC-0242", name: "María Vega", email: "maria@solvex.co", phone: "315 803 1149", specialty: "Gas", city: "Bogotá", coverage: "Candelaria La Nueva", registeredAt: "16 jun 2025 · 3:45 p. m.", verification: "Pendiente", account: "Pendiente de activación", rating: null, reports: 0, observation: "", documents: [{ name: "Documento de identidad", uploadedAt: "16 jun 2025", status: "Pendiente", required: true }, { name: "Certificado profesional", uploadedAt: "16 jun 2025", status: "Pendiente", required: true }] },
  { id: "TEC-0243", name: "Luis Herrera", email: "luis@solvex.co", phone: "300 228 9012", specialty: "Cerrajería", city: "Bogotá", coverage: "San Francisco", registeredAt: "3 may 2025 · 10:05 a. m.", verification: "Rechazado", account: "Pendiente de activación", rating: 4.2, reports: 2, observation: "Certificado pendiente de corrección.", documents: [{ name: "Documento de identidad", uploadedAt: "3 may 2025", status: "Válido", required: true }, { name: "Certificado profesional", uploadedAt: "", status: "Pendiente", required: true }] },
];

const initialReports: NegativeReport[] = [
  { id: "REP-0081", date: "17 jun 2025", client: "Laura Martínez", technician: "Luis Herrera", service: "SVX-2025-0141", reason: "Servicio incompleto", priority: "Alta", status: "Nuevo", notes: "" },
  { id: "REP-0079", date: "10 jun 2025", client: "Carlos Ramírez", technician: "Luis Herrera", service: "SVX-2025-0133", reason: "Comunicación inadecuada", priority: "Media", status: "En revisión", notes: "Se solicitó respuesta al técnico." },
  { id: "REP-0074", date: "2 jun 2025", client: "Camila Ruiz", technician: "María Vega", service: "SVX-2025-0120", reason: "Cobro diferente al acordado", priority: "Baja", status: "Resuelto", notes: "Acuerdo aclarado por ambas partes." },
];

const initialAudit: AuditEvent[] = [
  { id: "AUD-101", date: "18 jun 2025 · 10:42 a. m.", type: "Solicitud recibida", record: "SVX-2025-0152", status: "Pendiente" },
  { id: "AUD-100", date: "17 jun 2025 · 4:18 p. m.", type: "Reporte negativo recibido", record: "REP-0081", status: "Nuevo" },
  { id: "AUD-099", date: "16 jun 2025 · 3:45 p. m.", type: "Nuevo técnico registrado", record: "TEC-0242", status: "Pendiente" },
  { id: "AUD-098", date: "12 jun 2025 · 8:30 a. m.", type: "Nuevo cliente registrado", record: "CLI-0101", status: "Activo" },
];

export default function App() {
  const [view, setView] = useState<View>("home");
  const [registerRole, setRegisterRole] = useState<RegisterRole>("cliente");
  const [session, setSession] = useState<{ role: Role; name: string } | null>(null);
  const [credentials, setCredentials] = useState<Record<string, AccountCredentials>>(INITIAL_CREDENTIALS);
  const [requests, setRequests] = useState<ServiceRequest[]>(initialServiceRequests);
  const [clients, setClients] = useState<ClientRecord[]>(initialClients);
  const [technicians, setTechnicians] = useState<TechnicianRecord[]>(initialTechnicians);
  const [reports, setReports] = useState<NegativeReport[]>(initialReports);
  const [audit, setAudit] = useState<AuditEvent[]>(initialAudit);

  const navigate = (next: View, requestedRole: RegisterRole = "cliente") => {
    if (next === "register") setRegisterRole(requestedRole);
    setView(next);
    window.scrollTo({ top: 0, behavior: "smooth" });
  };

  if (view === "login") return <Login credentials={credentials} onNavigate={navigate} onLogin={(role, name) => { setSession({ role, name }); setView("dashboard"); }} />;
  if (view === "register") return <Register initialRole={registerRole} onNavigate={navigate} onRegister={(role, data) => {
    const now = new Intl.DateTimeFormat("es-CO", { dateStyle: "medium", timeStyle: "short" }).format(new Date());
    setCredentials((items) => ({ ...items, [data.id]: { password: data.password, role, name: data.name, email: data.email } }));
    if (role === "cliente") {
      const record: ClientRecord = { id: data.id, name: data.name, email: data.email, registeredAt: now, lastAccess: "Aún no disponible", status: "Activo", city: "Bogotá", requests: 0, completed: 0 };
      setClients((items) => [record, ...items]);
      setAudit((items) => [{ id: `AUD-${Date.now()}`, date: now, type: "Nuevo cliente registrado", record: record.id, status: "Activo" }, ...items]);
    } else {
      const record: TechnicianRecord = { id: data.id, name: data.name, email: data.email, phone: data.phone, specialty: data.specialty, city: "Bogotá", coverage: "Ciudad Bolívar", registeredAt: now, verification: "Pendiente", account: "Pendiente de activación", rating: null, reports: 0, observation: "", documents: [{ name: "Documento de identidad", uploadedAt: now, status: "Pendiente", required: true }, { name: "Certificado profesional", uploadedAt: now, status: "Pendiente", required: true }] };
      setTechnicians((items) => [record, ...items]);
      setAudit((items) => [{ id: `AUD-${Date.now()}`, date: now, type: "Nuevo técnico registrado", record: record.id, status: "Pendiente" }, ...items]);
    }
  }} />;
  if (view === "dashboard" && session?.role === "gerente") return <ManagerDashboard name={session.name} clients={clients} setClients={setClients} technicians={technicians} setTechnicians={setTechnicians} requests={requests} reports={reports} setReports={setReports} audit={audit} setAudit={setAudit} onLogout={() => { setSession(null); setView("login"); }} />;
  if (view === "dashboard" && session) return <RoleDashboard {...session} requests={requests} setRequests={setRequests} onLogout={() => { setSession(null); setView("login"); }} />;
  return <Home onNavigate={navigate} />;
}
