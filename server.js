// ROOTS dev server: static files + a small JSON API. No dependencies.
const http = require('http');
const fs = require('fs');
const path = require('path');

const PORT = process.env.PORT || 3000;
const PUBLIC = path.join(__dirname, 'public');
const DB_FILE = path.join(__dirname, 'data', 'db.json');

const MIME = {
  '.html': 'text/html; charset=utf-8',
  '.css': 'text/css; charset=utf-8',
  '.js': 'text/javascript; charset=utf-8',
  '.json': 'application/json',
  '.svg': 'image/svg+xml',
  '.png': 'image/png',
};

const ago = (h) => new Date(Date.now() - h * 3600 * 1000).toISOString();

const seed = () => ({
  posts: [
    {
      id: 'p1', author: 'u1', name: 'Gurpreet Singh', place: 'Ludhiana, Punjab', crop: 'Wheat',
      lang: 'pa', text: 'ਇਸ ਵਾਰ ਮੈਂ ਕਣਕ ਦੀ ਬਿਜਾਈ 10 ਨਵੰਬਰ ਤੋਂ ਪਹਿਲਾਂ ਕੀਤੀ ਅਤੇ 4 ਵਾਰ ਪਾਣੀ ਦਿੱਤਾ। ਝਾੜ ਪਿਛਲੇ ਸਾਲ ਨਾਲੋਂ ਵਧੀਆ ਰਿਹਾ।',
      translations: { hi: 'इस बार मैंने गेहूं की बुवाई 10 नवंबर से पहले की और 4 बार पानी दिया। पैदावार पिछले साल से अच्छी रही।', en: 'This time I sowed wheat before 10 November and irrigated 4 times. The yield was better than last year.' },
      photo: null, status: 'approved', likes: 24, createdAt: ago(48),
    },
    {
      id: 'p2', author: 'u2', name: 'Sunita Patil', place: 'Nashik, Maharashtra', crop: 'Onion',
      lang: 'mr', text: 'ठिबक सिंचन लावल्यावर कांद्याला निम्मंच पाणी लागलं आणि सगळं पीक एकसारखं वाढलं.',
      translations: { hi: 'ड्रिप सिंचाई लगाने के बाद प्याज़ में आधा ही पानी लगा और पूरी फसल एक जैसी बढ़ी।', en: 'After installing drip irrigation the onion crop needed only half the water and grew evenly.' },
      photo: null, status: 'approved', likes: 41, createdAt: ago(96),
    },
    {
      id: 'p3', author: 'u3', name: 'Ramesh Yadav', place: 'Barabanki, Uttar Pradesh', crop: 'Rice',
      lang: 'en', text: 'I mixed neem cake into the soil at transplanting. Stem borer attacks were much lower this season.',
      translations: { hi: 'धान की रोपाई के समय मैंने मिट्टी में नीम की खली मिलाई। इस मौसम तना छेदक का हमला काफ़ी कम रहा।' }, photo: null, status: 'approved', likes: 17, createdAt: ago(168),
    },
    {
      id: 'p4', author: 'u4', name: 'Lakshmi Reddy', place: 'Guntur, Andhra Pradesh', crop: 'Chilli',
      lang: 'te', text: 'వరుసల మధ్య పసుపు రంగు జిగురు అట్టలు పెట్టాను. రెండు వారాల్లో తామర పురుగులు తగ్గాయి.',
      translations: { hi: 'मैंने कतारों के बीच पीले चिपचिपे जाल लगाए। दो हफ़्तों में थ्रिप्स कम हो गए।', en: 'I placed yellow sticky traps between the rows. Thrips came down within two weeks.' },
      photo: null, status: 'pending', likes: 0, createdAt: ago(5),
    },
    {
      id: 'p5', author: 'u5', name: 'Murugan K.', place: 'Thanjavur, Tamil Nadu', crop: 'Rice',
      lang: 'ta', text: 'இந்த முறை SRI முறையில் நாற்று நட்டேன். குறைவான நாற்றுகள், அகலமான இடைவெளி. கிளைகள் வலுவாக உள்ளன.',
      translations: { hi: 'इस मौसम मैंने SRI विधि आज़माई: एक जगह कम पौध और ज़्यादा दूरी। कल्ले मज़बूत दिख रहे हैं।', en: 'This season I tried the SRI method: fewer seedlings per hill and wider spacing. Tillers look strong.' },
      photo: null, status: 'pending', likes: 0, createdAt: ago(26),
    },
  ],
  questions: [
    {
      id: 'q1', name: 'Harjinder Kaur', place: 'Bathinda, Punjab', crop: 'Cotton', createdAt: ago(20),
      text: 'Leaves are curling and turning yellow at the edges. What should I spray?',
      answers: [
        { id: 'a1', name: 'Ramesh Yadav', text: 'Check for whitefly under the leaf first. Yellow sticky traps helped me before I sprayed anything.', createdAt: ago(12) },
      ],
    },
    {
      id: 'q2', name: 'Mahesh Gowda', place: 'Mandya, Karnataka', crop: 'Sugarcane', createdAt: ago(70),
      text: 'How many days gap between irrigations in summer for ratoon cane?', answers: [],
    },
  ],
});

function loadDb() {
  try {
    return JSON.parse(fs.readFileSync(DB_FILE, 'utf8'));
  } catch {
    const db = seed();
    saveDb(db);
    return db;
  }
}

function saveDb(db) {
  fs.mkdirSync(path.dirname(DB_FILE), { recursive: true });
  fs.writeFileSync(DB_FILE, JSON.stringify(db, null, 2));
}

// Sample data, not live. Replace with a real mandi/weather provider later.
const MANDI = {
  updated: 'Sample data',
  mandis: ['Ludhiana', 'Nashik', 'Guntur'],
  rows: [
    { crop: 'Wheat', price: 2425, change: 35, unit: 'quintal' },
    { crop: 'Rice', price: 2320, change: -20, unit: 'quintal' },
    { crop: 'Cotton', price: 7210, change: 110, unit: 'quintal' },
    { crop: 'Onion', price: 1480, change: -90, unit: 'quintal' },
    { crop: 'Tomato', price: 2150, change: 240, unit: 'quintal' },
    { crop: 'Mustard', price: 5650, change: 0, unit: 'quintal' },
  ],
};

const WEATHER = {
  place: 'Ludhiana, Punjab',
  now: { temp: 29, text: 'Partly cloudy', humidity: 58, wind: 11, rainChance: 20 },
  days: [
    { day: 'Today', hi: 31, lo: 19, icon: 'cloud-sun', rain: 20 },
    { day: 'Wed', hi: 30, lo: 18, icon: 'sun', rain: 5 },
    { day: 'Thu', hi: 27, lo: 17, icon: 'rain', rain: 70 },
    { day: 'Fri', hi: 26, lo: 16, icon: 'rain', rain: 60 },
    { day: 'Sat', hi: 29, lo: 17, icon: 'cloud-sun', rain: 15 },
  ],
  advice: 'Rain is likely Thursday and Friday. Hold off on spraying and irrigation until Saturday.',
};

function send(res, code, body, type = 'application/json') {
  res.writeHead(code, { 'Content-Type': type });
  res.end(typeof body === 'string' || Buffer.isBuffer(body) ? body : JSON.stringify(body));
}

function readBody(req) {
  return new Promise((resolve, reject) => {
    let raw = '';
    req.on('data', (c) => {
      raw += c;
      if (raw.length > 8e6) { reject(new Error('Body too large')); req.destroy(); }
    });
    req.on('end', () => {
      try { resolve(raw ? JSON.parse(raw) : {}); } catch (e) { reject(e); }
    });
  });
}

const clean = (s, n) => String(s || '').trim().slice(0, n);

async function api(req, res, url) {
  const parts = url.pathname.split('/').filter(Boolean).slice(1); // after "api"
  const db = loadDb();
  const [kind, id, action] = parts;

  if (kind === 'posts') {
    if (req.method === 'GET' && !id) {
      const status = url.searchParams.get('status') || 'approved';
      const mine = url.searchParams.get('mine');
      let list = db.posts.filter((p) => (status === 'all' ? true : p.status === status));
      if (mine) list = list.filter((p) => p.author === mine);
      list.sort((a, b) => b.createdAt.localeCompare(a.createdAt));
      return send(res, 200, list);
    }
    if (req.method === 'GET' && id) {
      const p = db.posts.find((x) => x.id === id);
      return p ? send(res, 200, p) : send(res, 404, { error: 'Not found' });
    }
    if (req.method === 'POST' && !id) {
      const b = await readBody(req);
      const text = clean(b.text, 1000);
      if (!text) return send(res, 400, { error: 'Text is required' });
      const post = {
        id: 'p' + Date.now().toString(36),
        author: clean(b.author, 40) || 'me',
        name: clean(b.name, 60) || 'Farmer',
        place: clean(b.place, 80),
        crop: clean(b.crop, 30) || 'Other',
        lang: clean(b.lang, 5) || 'en',
        text,
        translations: {},
        photo: typeof b.photo === 'string' && b.photo.startsWith('data:image/') ? b.photo : null,
        status: 'pending',
        likes: 0,
        createdAt: new Date().toISOString(),
      };
      db.posts.push(post);
      saveDb(db);
      return send(res, 201, post);
    }
    if (req.method === 'PATCH' && id) {
      const p = db.posts.find((x) => x.id === id);
      if (!p) return send(res, 404, { error: 'Not found' });
      const b = await readBody(req);
      if (['pending', 'approved', 'rejected'].includes(b.status)) p.status = b.status;
      p.reason = b.status === 'rejected' ? clean(b.reason, 200) : '';
      if (b.translations && typeof b.translations === 'object') p.translations = b.translations;
      saveDb(db);
      return send(res, 200, p);
    }
    if (req.method === 'POST' && id && action === 'like') {
      const p = db.posts.find((x) => x.id === id);
      if (!p) return send(res, 404, { error: 'Not found' });
      const b = await readBody(req);
      p.likes = Math.max(0, p.likes + (b.undo ? -1 : 1));
      saveDb(db);
      return send(res, 200, p);
    }
  }

  if (kind === 'questions') {
    if (req.method === 'GET' && !id) {
      return send(res, 200, db.questions.slice().sort((a, b) => b.createdAt.localeCompare(a.createdAt)));
    }
    if (req.method === 'POST' && !id) {
      const b = await readBody(req);
      const text = clean(b.text, 600);
      if (!text) return send(res, 400, { error: 'Question is required' });
      const q = {
        id: 'q' + Date.now().toString(36),
        name: clean(b.name, 60) || 'Farmer',
        place: clean(b.place, 80),
        crop: clean(b.crop, 30) || 'Other',
        text, answers: [], createdAt: new Date().toISOString(),
      };
      db.questions.push(q);
      saveDb(db);
      return send(res, 201, q);
    }
    if (req.method === 'POST' && id && action === 'answers') {
      const q = db.questions.find((x) => x.id === id);
      if (!q) return send(res, 404, { error: 'Not found' });
      const b = await readBody(req);
      const text = clean(b.text, 600);
      if (!text) return send(res, 400, { error: 'Answer is required' });
      q.answers.push({ id: 'a' + Date.now().toString(36), name: clean(b.name, 60) || 'Farmer', text, createdAt: new Date().toISOString() });
      saveDb(db);
      return send(res, 201, q);
    }
  }

  if (kind === 'mandi' && req.method === 'GET') return send(res, 200, MANDI);
  if (kind === 'weather' && req.method === 'GET') return send(res, 200, WEATHER);
  if (kind === 'reset' && req.method === 'POST') { saveDb(seed()); return send(res, 200, { ok: true }); }

  return send(res, 404, { error: 'Unknown API route' });
}

const server = http.createServer(async (req, res) => {
  const url = new URL(req.url, 'http://localhost');
  try {
    if (url.pathname.startsWith('/api/')) return await api(req, res, url);
    let rel = decodeURIComponent(url.pathname);
    if (rel === '/') rel = '/index.html';
    const file = path.normalize(path.join(PUBLIC, rel));
    if (!file.startsWith(PUBLIC)) return send(res, 403, 'Forbidden', 'text/plain');
    fs.readFile(file, (err, data) => {
      if (err) return send(res, 404, 'Not found', 'text/plain');
      send(res, 200, data, MIME[path.extname(file)] || 'application/octet-stream');
    });
  } catch (e) {
    send(res, 400, { error: e.message });
  }
});

server.listen(PORT, () => {
  console.log(`ROOTS running at http://localhost:${PORT}`);
  console.log(`Admin panel:     http://localhost:${PORT}/#/admin`);
});
