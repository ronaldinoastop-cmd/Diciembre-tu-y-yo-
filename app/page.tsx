"use client";
import { useEffect, useState } from "react";
import { createClient } from "@/lib/supabase";
import { Gift, LockKeyhole, Sparkles, Cloud, CalendarDays, Images, Clock3, LogOut } from "lucide-react";

type User = { id: string; email?: string };
export default function Home() {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);
  const [username, setUsername] = useState("");
  const [calendarName, setCalendarName] = useState("Nuestro diciembre");
  const [activeDay, setActiveDay] = useState<number | null>(null);
  const [dark, setDark] = useState(true);
  const [notice, setNotice] = useState("");

  useEffect(() => {
    const supabase = createClient();
    if (!supabase) { setLoading(false); return; }
    supabase.auth.getUser().then(({ data }) => {
      setUser(data.user as User | null);
      setLoading(false);
    });
    const { data: listener } = supabase.auth.onAuthStateChange((_event, session) => {
      setUser(session?.user as User | null);
    });
    return () => listener.subscription.unsubscribe();
  }, []);

  async function signIn() {
    const supabase = createClient();
    if (!supabase) { setNotice("Primero configura Supabase siguiendo el README."); return; }
    const { error } = await supabase.auth.signInWithOAuth({
      provider: "google",
      options: { redirectTo: `${window.location.origin}/auth/callback` }
    });
    if (error) setNotice(error.message);
  }
  async function signOut() {
    const supabase = createClient();
    await supabase?.auth.signOut();
    setUser(null);
  }
  async function saveProfile() {
    const supabase = createClient();
    if (!supabase || !user || !username.trim()) return;
    const { error } = await supabase.from("profiles").upsert({
      id: user.id, username: username.trim().slice(0, 24)
    });
    setNotice(error ? error.message : "Nombre de usuario guardado. Ya puedes crear tu calendario desde la versión conectada.");
  }

  if (loading) return <main className="center"><div className="loader">🎁</div><p>Preparando diciembre…</p></main>;

  return <main className={dark ? "app dark" : "app light"}>
    <header className="topbar">
      <div className="brand"><span className="brandmark">♥</span><div><b>Diciembre, tú y yo</b><small>31 días para recordar</small></div></div>
      <button className="ghost" onClick={() => setDark(!dark)}>{dark ? "☀️" : "🌙"}</button>
    </header>

    {!user ? <section className="welcome">
      <div className="hero-art"><div className="glow">✦</div><div className="giftbox"><span>♥</span></div><div className="spark s1">✧</div><div className="spark s2">✦</div></div>
      <p className="eyebrow">UNA HISTORIA, 31 DÍAS</p>
      <h1>¡Bienvenidos!</h1>
      <p className="lead">Crea un diciembre especial, comparte sorpresas y guarda recuerdos con alguien importante.</p>
      <button className="google" onClick={signIn}><span className="g">G</span> Continuar con Google</button>
      <p className="tiny">Cada persona inicia sesión con su propia cuenta. Tus calendarios son privados.</p>
      <p className="notice">{notice}</p>
    </section> : <section className="dashboard">
      <div className="welcomeCard">
        <p className="eyebrow">TU ESPACIO PRIVADO</p>
        <h1>Qué bueno tenerte aquí ✨</h1>
        <p className="lead">Elige tu nombre y prepara tu calendario compartido.</p>
      </div>
      <div className="panel">
        <label>Tu nombre de usuario</label>
        <div className="field"><input value={username} onChange={e=>setUsername(e.target.value)} placeholder="¿Cómo quieres aparecer?" maxLength={24}/><button onClick={saveProfile}>Guardar</button></div>
        <label>Nombre de tu calendario</label>
        <div className="field"><input value={calendarName} onChange={e=>setCalendarName(e.target.value)} maxLength={50}/></div>
        <p className="tiny">El siguiente paso de configuración conectará la creación de calendarios y las invitaciones privadas.</p>
        <button className="google" onClick={()=>setNotice("La creación y unión de calendarios se habilita al completar el esquema de base de datos indicado en el README.")}>Preparar mi calendario</button>
      </div>
      <div className="featureGrid">
        <div className="feature"><CalendarDays/><b>31 sorpresas</b><small>Una por cada día</small></div>
        <div className="feature"><Clock3/><b>Retos con plazo</b><small>Y penitencias divertidas</small></div>
        <div className="feature"><Images/><b>Álbum compartido</b><small>Fotos y videos privados</small></div>
        <div className="feature"><Cloud/><b>Copias de seguridad</b><small>Preparado para respaldo</small></div>
      </div>
      <p className="notice">{notice}</p>
      <button className="ghost logout" onClick={signOut}><LogOut size={16}/> Cerrar sesión</button>
    </section>}
    <footer>Creado por Ronaldino <span>·</span> <Sparkles size={13}/> Hecho para crear recuerdos</footer>
  </main>;
}
