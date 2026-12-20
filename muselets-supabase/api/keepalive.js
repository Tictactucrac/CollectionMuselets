// Appelé chaque jour par Vercel Cron : une requête légère garde le projet Supabase actif.
// Variables à définir dans Vercel : SUPABASE_URL et SUPABASE_ANON_KEY.
module.exports = async (req, res) => {
  const url = process.env.SUPABASE_URL, key = process.env.SUPABASE_ANON_KEY;
  if (!url || !key) return res.status(500).json({ ok: false, error: 'variables manquantes' });
  try {
    const r = await fetch(`${url}/rest/v1/familles?select=id&limit=1`, { headers: { apikey: key, Authorization: `Bearer ${key}` } });
    res.status(200).json({ ok: r.ok, status: r.status });
  } catch (e) {
    res.status(500).json({ ok: false, error: String(e) });
  }
};
