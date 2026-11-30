// Vercel build step: reads SUPABASE_URL and SUPABASE_ANON_KEY from
// Environment Variables and writes config.js (never committed to the repo)
const fs = require('fs');
const url = process.env.SUPABASE_URL;
const key = process.env.SUPABASE_ANON_KEY;
if (!url || !key) { console.error('SUPABASE_URL / SUPABASE_ANON_KEY env vars are missing'); process.exit(1); }
fs.writeFileSync('config.js', 'window.APP_CONFIG = { SUPABASE_URL: ' + JSON.stringify(url) + ', SUPABASE_ANON_KEY: ' + JSON.stringify(key) + ' };\n');
console.log('config.js written');
