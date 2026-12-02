'use strict';
/* ROOTS farmer app (demo). Hash-routed single page app, no build step. */

// ---------- helpers ----------
const $ = (s, el = document) => el.querySelector(s);
const esc = (s) => String(s ?? '').replace(/[&<>"']/g, (c) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c]));
const store = {
  get(k, d) { try { const v = localStorage.getItem('roots.' + k); return v == null ? d : JSON.parse(v); } catch { return d; } },
  set(k, v) { try { localStorage.setItem('roots.' + k, JSON.stringify(v)); } catch { /* storage blocked */ } },
};
const api = (p, o) => fetch('/api' + p, o ? { method: o.method, headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(o.body || {}) } : undefined).then((r) => r.json());
const ago = (iso) => {
  const m = Math.max(1, Math.round((Date.now() - new Date(iso)) / 60000));
  if (m < 60) return m + ' min ago';
  if (m < 1440) return Math.round(m / 60) + ' h ago';
  return Math.round(m / 1440) + ' d ago';
};

// ---------- text (English + Hindi UI) ----------
const T = {
  namaste: ['Namaste, farmer!', 'नमस्ते, किसान!'],
  search: ['Search crops or stories', 'फसल या कहानी खोजें'],
  lease: ['Lease / Borrow', 'किराये पर लें / दें'],
  notifs: ['Notifications', 'सूचनाएँ'],
  fromFields: ['From our fields', 'हमारे खेतों से'],
  sample: ['SAMPLE', 'नमूना'],
  community: ['Community example', 'समुदाय का उदाहरण'],
  next: ['Next', 'आगे'], prev: ['Back', 'पीछे'],
  home: ['Home', 'होम'], crops: ['Crops', 'फसलें'], post: ['Post', 'पोस्ट'], saved: ['Saved', 'सेव'], me: ['Me', 'मैं'],
  chooseCrop: ['Choose your crop', 'अपनी फसल चुनें'],
  tapPhoto: ["Tap a photo to see farmers' experiences.", 'किसानों के अनुभव देखने के लिए फ़ोटो दबाएँ।'],
  listen: ['Listen', 'सुनें'], stop: ['Stop', 'रोकें'],
  useful: ['Useful', 'काम का'],
  seeOriginal: ['See original', 'असली देखें'], seeTranslated: ['See translation', 'अनुवाद देखें'],
  translatedFrom: ['Translated from', 'अनुवाद:'],
  notTranslated: ['Not translated yet', 'अभी अनुवाद नहीं हुआ'],
  noStories: ['No stories yet', 'अभी कोई कहानी नहीं'],
  beejTitle: ['Beej, your farm buddy', 'बीज, आपका खेती का साथी'],
  beejSub: ['A place to ask your farming questions.', 'खेती के सवाल पूछने की जगह।'],
  askPh: ['Ask your question…', 'अपना सवाल पूछें…'],
  back: ['Back to stories', 'कहानियों पर लौटें'],
  helping: ['A helping hand, for your farm.', 'आपके खेत के लिए एक मदद का हाथ।'],
  helpingSub: ['Borrow tools from another farmer, or offer your own.', 'दूसरे किसान से औज़ार उधार लें, या अपना दें।'],
  offer: ['Offer an item', 'औज़ार दें'],
  demoListings: ['Demo listings: sample daily rates. Requests stay on this device.', 'डेमो सूची: नमूना दैनिक दरें। अनुरोध इसी फ़ोन में रहते हैं।'],
  request: ['Request to borrow', 'उधार माँगें'], requested: ['Request saved', 'अनुरोध सेव हुआ'],
  perDay: ['/ day', '/ दिन'],
  itemName: ['Item name', 'औज़ार का नाम'], dailyRent: ['Daily rent (₹)', 'रोज़ का किराया (₹)'],
  addDemo: ['Add to demo listings', 'डेमो सूची में जोड़ें'], cancel: ['Cancel', 'रद्द करें'],
  allUpdates: ['All your updates, in one place.', 'आपकी सारी सूचनाएँ, एक जगह।'],
  allUpdatesSub: ['Community news and government scheme alerts.', 'समुदाय की खबरें और सरकारी योजना की सूचनाएँ।'],
  general: ['General', 'सामान्य'], schemes: ['Government schemes', 'सरकारी योजनाएँ'],
  markRead: ['Mark all as read', 'सब पढ़ा हुआ करें'],
  noSchemes: ['No scheme alerts yet', 'अभी कोई योजना सूचना नहीं'],
  noSchemesSub: ['New government announcements will appear here once an official update service is connected.', 'आधिकारिक अपडेट सेवा जुड़ने पर नई सरकारी घोषणाएँ यहाँ दिखेंगी।'],
  liveNot: ['Live scheme updates are not connected in this demo.', 'इस डेमो में लाइव योजना अपडेट जुड़े नहीं हैं।'],
  friendsTitle: ['Good neighbours. Growing together.', 'अच्छे पड़ोसी। साथ बढ़ते हुए।'],
  friendsSub: ['Find familiar faces in the ROOTS community.', 'ROOTS समुदाय में जाने-पहचाने चेहरे खोजें।'],
  friendsNote: ['Sample farmers. Invitations are saved only in this demo.', 'नमूना किसान। न्योते केवल इस डेमो में सेव होते हैं।'],
  addFriend: ['Add friend', 'दोस्त जोड़ें'],
  farmerCommunity: ['Farmer community', 'किसान समुदाय'],
  market: ['Mandi & weather', 'मंडी और मौसम'],
  ask: ['Ask', 'पूछें'],
  welcomeLang: ['Choose your language', 'अपनी भाषा चुनें'],
  welcomeNote: ['App text is available in English and Hindi for now. Your own language is used for your posts.', 'ऐप अभी अंग्रेज़ी और हिन्दी में है। आपकी पोस्ट आपकी अपनी भाषा में रहेंगी।'],
  cont: ['Continue', 'आगे बढ़ें'],
  yourPhone: ['Your mobile number', 'आपका मोबाइल नंबर'],
  otpNote: ['Demo: enter any 4 digits. No SMS is sent.', 'डेमो: कोई भी 4 अंक डालें। SMS नहीं जाएगा।'],
  sendOtp: ['Send OTP', 'OTP भेजें'], enterOtp: ['Enter OTP', 'OTP डालें'], verify: ['Verify', 'जाँचें'],
  yourName: ['Your name', 'आपका नाम'],
  step1: ['Take a photo of your crop', 'फसल की फ़ोटो लें'],
  step1s: ['A photo helps other farmers understand quickly.', 'फ़ोटो से दूसरे किसान जल्दी समझते हैं।'],
  takePhoto: ['Take photo', 'फ़ोटो खींचें'], gallery: ['Choose from gallery', 'गैलरी से चुनें'], skipPhoto: ['Skip photo', 'फ़ोटो छोड़ें'],
  step2: ['Which crop?', 'कौन सी फसल?'],
  step3: ['Tell us your experience', 'अपना अनुभव बताएँ'],
  step3s: ['What did you do? What worked? Speak or type in your own language.', 'क्या किया, क्या अच्छा रहा? अपनी भाषा में बोलें या लिखें।'],
  tapSpeak: ['Tap and speak', 'दबाएँ और बोलें'], listening: ['Listening… tap to stop', 'सुन रहे हैं… रोकने के लिए दबाएँ'],
  typeHere: ['Or type here', 'या यहाँ लिखें'],
  sendReview: ['Send for review', 'जाँच के लिए भेजें'],
  sentTitle: ['Sent!', 'भेज दिया!'],
  sentSub: ['After a quick check, your post will be shown to farmers in their own language.', 'जाँच के बाद आपकी पोस्ट किसानों को उनकी भाषा में दिखेगी।'],
  stSent: ['Post sent', 'पोस्ट भेजी गई'], stCheck: ['Being checked', 'जाँच हो रही है'], stLive: ['Visible to all', 'सबको दिखेगी'],
  myPosts: ['My posts', 'मेरी पोस्ट'],
  pending: ['Being checked', 'जाँच हो रही है'], approved: ['Live for everyone', 'सबको दिख रही है'], rejected: ['Needs changes', 'बदलाव चाहिए'],
  noPosts: ['You have not posted yet.', 'आपने अभी कोई पोस्ट नहीं डाली।'],
  savedTitle: ['Saved stories', 'सेव की हुई कहानियाँ'], noSaved: ['Tap the bookmark on a story to keep it here.', 'किसी कहानी का बुकमार्क दबाएँ, वह यहाँ रहेगी।'],
  location: ['Village / district', 'गाँव / ज़िला'],
  myCrops: ['My crops', 'मेरी फसलें'],
  language: ['Language', 'भाषा'],
  adminPanel: ['Admin panel', 'एडमिन पैनल'],
  askTitle: ['Ask the community', 'समुदाय से पूछें'],
  askSub: ['Ask a farming question. Other farmers can answer.', 'खेती का सवाल पूछें। दूसरे किसान जवाब देंगे।'],
  postQ: ['Post question', 'सवाल भेजें'], answer: ['Answer', 'जवाब'], sendA: ['Send', 'भेजें'], answerPh: ['Write an answer…', 'जवाब लिखें…'],
  noAnswers: ['No answers yet', 'अभी कोई जवाब नहीं'],
  today: ['Today', 'आज'], mandiPrices: ['Mandi prices', 'मंडी भाव'], sampleData: ['Sample data, not live', 'नमूना डेटा, लाइव नहीं'],
  crop: ['Crop', 'फसल'], price: ['Price / quintal', 'भाव / क्विंटल'],
};
let LANG = store.get('lang', 'en');
const t = (k) => { const v = T[k]; return v ? (LANG === 'hi' && v[1] ? v[1] : v[0]) : k; };

const LANGS = [
  ['hi', 'हिन्दी', 'Hindi'], ['en', 'English', 'English'], ['pa', 'ਪੰਜਾਬੀ', 'Punjabi'], ['mr', 'मराठी', 'Marathi'],
  ['gu', 'ગુજરાતી', 'Gujarati'], ['bn', 'বাংলা', 'Bengali'], ['te', 'తెలుగు', 'Telugu'], ['ta', 'தமிழ்', 'Tamil'],
  ['kn', 'ಕನ್ನಡ', 'Kannada'], ['or', 'ଓଡ଼ିଆ', 'Odia'],
];
const langName = (c) => (LANGS.find((l) => l[0] === c) || [0, c, c])[2];
const SPEECH = { hi: 'hi-IN', en: 'en-IN', pa: 'pa-IN', mr: 'mr-IN', gu: 'gu-IN', bn: 'bn-IN', te: 'te-IN', ta: 'ta-IN', kn: 'kn-IN', or: 'or-IN' };

const CROPS = [
  ['Wheat', '#D9B85C', '#8A6A12'], ['Rice', '#A9C77C', '#3F6B22'], ['Apple', '#D8735B', '#7E2418'], ['Coffee', '#8A4B3B', '#EBD3C4'],
  ['Cotton', '#E7E2D2', '#6B6753'], ['Onion', '#C98AA3', '#6B2A45'], ['Chilli', '#D9573F', '#FBE3DC'], ['Sugarcane', '#9CC48A', '#2F5A22'],
];
const cropColors = (name) => CROPS.find((c) => c[0] === name) || ['Other', '#CFCDB8', '#4F5442'];

// ---------- icons ----------
const P = {
  leaf: '<path d="M7 20h10"/><path d="M10 20c5.5-2.5.8-6.4 3-10"/><path d="M9.5 9.4c1.1.8 1.8 2.2 2.3 3.7-2 .4-3.5.4-4.8-.3-1.2-.6-2.3-1.9-3-4.2 2.8-.5 4.4 0 5.5.8z"/><path d="M14.1 6a7 7 0 0 0-1.1 4c1.9-.1 3.3-.6 4.3-1.4 1-1 1.6-2.3 1.7-4.6-2.7.1-4 1-4.9 2z"/>',
  search: '<circle cx="11" cy="11" r="7"/><path d="m21 21-4.3-4.3"/>',
  home: '<path d="m3 10 9-7 9 7v10a2 2 0 0 1-2 2h-4v-7H9v7H5a2 2 0 0 1-2-2z"/>',
  plus: '<path d="M12 5v14"/><path d="M5 12h14"/>',
  bookmark: '<path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"/>',
  user: '<circle cx="12" cy="8" r="4"/><path d="M4 21a8 8 0 0 1 16 0"/>',
  back: '<path d="m12 19-7-7 7-7"/><path d="M19 12H5"/>',
  arrow: '<path d="M5 12h14"/><path d="m12 5 7 7-7 7"/>',
  translate: '<path d="m5 8 6 6"/><path d="m4 14 6-6 2-3"/><path d="M2 5h12"/><path d="M7 2h1"/><path d="m22 22-5-10-5 10"/><path d="M14 18h6"/>',
  handshake: '<path d="m11 17 2 2a1 1 0 1 0 3-3"/><path d="m14 14 2.5 2.5a1 1 0 1 0 3-3l-3.9-3.9a3 3 0 0 0-4.2 0l-.9.9a1 1 0 0 1-1.4 0l-.8-.8"/><path d="m21 3 1 11h-2"/><path d="M3 3 2 14l6.5 6.5a1 1 0 1 0 3-3"/><path d="M3 4h8"/>',
  bell: '<path d="M6 8a6 6 0 0 1 12 0c0 7 3 9 3 9H3s3-2 3-9"/><path d="M10.3 21a1.9 1.9 0 0 0 3.4 0"/>',
  check: '<path d="M20 6 9 17l-5-5"/>',
  tractor: '<path d="M3 4h9l1 7"/><path d="M4 11V4"/><path d="M8 11V4"/><path d="M12 11h7a2 2 0 0 1 2 2v3"/><circle cx="7" cy="16" r="4"/><circle cx="18" cy="17" r="3"/>',
  drop: '<path d="M12 22a7 7 0 0 0 7-7c0-2-1-3.9-3-5.5s-3.5-4-4-6.5c-.5 2.5-2 4.9-4 6.5C6 11.1 5 13 5 15a7 7 0 0 0 7 7z"/>',
  spray: '<rect x="5" y="9" width="10" height="12" rx="2"/><path d="M9 9V6h4l3 2"/><path d="M19 7h2"/><path d="M19 11h2"/>',
  tool: '<path d="M14.7 6.3a1 1 0 0 0 0 1.4l1.6 1.6a1 1 0 0 0 1.4 0l3.8-3.8a6 6 0 0 1-7.9 7.9l-6.9 6.9a2.1 2.1 0 0 1-3-3l6.9-6.9a6 6 0 0 1 7.9-7.9z"/>',
  mail: '<rect x="2" y="4" width="20" height="16" rx="2"/><path d="m22 7-10 6L2 7"/>',
  bank: '<path d="M3 21h18"/><path d="M5 21V10"/><path d="M9 21V10"/><path d="M15 21V10"/><path d="M19 21V10"/><path d="m3 10 9-6 9 6z"/>',
  camera: '<path d="M14.5 4h-5L7 7H4a2 2 0 0 0-2 2v9a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V9a2 2 0 0 0-2-2h-3l-2.5-3z"/><circle cx="12" cy="13" r="3"/>',
  image: '<rect x="3" y="3" width="18" height="18" rx="2"/><circle cx="9" cy="9" r="2"/><path d="m21 15-3.1-3.1a2 2 0 0 0-2.8 0L6 21"/>',
  mic: '<rect x="9" y="2" width="6" height="12" rx="3"/><path d="M19 10v2a7 7 0 0 1-14 0v-2"/><path d="M12 19v3"/>',
  vol: '<path d="M11 5 6 9H2v6h4l5 4V5z"/><path d="M15.5 8.5a5 5 0 0 1 0 7"/>',
  thumb: '<path d="M7 10v12"/><path d="M15 5.9 14 10h5.8a2 2 0 0 1 1.9 2.6l-2.3 8a2 2 0 0 1-1.9 1.4H4a2 2 0 0 1-2-2v-8a2 2 0 0 1 2-2h2.8a2 2 0 0 0 1.8-1.1L12 2a3.1 3.1 0 0 1 3 3.9z"/>',
  clock: '<circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/>',
  sun: '<circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/>',
  'cloud-sun': '<path d="M12 2v2M4.9 4.9l1.4 1.4M2 12h2M20 12h2M17.7 6.3l1.4-1.4"/><path d="M16 12a4 4 0 0 0-7.5-1.9A4 4 0 0 0 8 18h8.5a3.5 3.5 0 0 0 .5-6z" transform="translate(0 1)"/>',
  rain: '<path d="M16 13H8a4 4 0 1 1 .6-8 5.5 5.5 0 0 1 10.6 2A3.5 3.5 0 0 1 16 13z"/><path d="M8 17l-1 3M12 17l-1 3M16 17l-1 3"/>',
  shield: '<path d="M20 13c0 5-3.5 7.5-7.7 9a1 1 0 0 1-.6 0C7.5 20.5 4 18 4 13V6a1 1 0 0 1 1-1c2 0 4.5-1.2 6.2-2.7a1.2 1.2 0 0 1 1.6 0C14.5 3.8 17 5 19 5a1 1 0 0 1 1 1z"/><path d="m9 12 2 2 4-4"/>',
  alert: '<circle cx="12" cy="12" r="10"/><path d="M12 8v4"/><path d="M12 16h.01"/>',
  pin: '<path d="M20 10c0 6-8 12-8 12s-8-6-8-12a8 8 0 0 1 16 0z"/><circle cx="12" cy="10" r="3"/>',
  send: '<path d="M22 2 11 13"/><path d="M22 2 15 22l-4-9-9-4 20-7z"/>',
  stop: '<rect x="6" y="6" width="12" height="12" rx="2"/>',
  chat: '<path d="M21 15a2 2 0 0 1-2 2H7l-4 4V5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2z"/>',
  user2: '<path d="M16 21v-2a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v2"/><circle cx="9" cy="7" r="4"/><path d="M19 8v6"/><path d="M22 11h-6"/>',
  pause: '<rect x="6" y="5" width="4" height="14" rx="1"/><rect x="14" y="5" width="4" height="14" rx="1"/>',
};
const icon = (n, s = 22, w = 2) => `<svg aria-hidden="true" width="${s}" height="${s}" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="${w}" stroke-linecap="round" stroke-linejoin="round">${P[n] || ''}</svg>`;

const beej = (s = 56) => `<svg aria-hidden="true" width="${s}" height="${s}" viewBox="0 0 16 16" shape-rendering="crispEdges">
  <rect x="7" y="0" width="2" height="2" fill="#6E9A3F"/><rect x="5" y="1" width="2" height="1" fill="#8DB85B"/><rect x="9" y="1" width="2" height="1" fill="#8DB85B"/><rect x="7" y="2" width="2" height="2" fill="#3F5F2A"/>
  <rect x="3" y="4" width="10" height="8" fill="#8A7A55"/><rect x="2" y="5" width="1" height="5" fill="#6C5E3F"/><rect x="13" y="5" width="1" height="5" fill="#6C5E3F"/>
  <rect x="4" y="5" width="8" height="5" fill="#E9E2CB"/><rect x="5" y="6" width="2" height="2" fill="#27311F"/><rect x="9" y="6" width="2" height="2" fill="#27311F"/><rect x="7" y="9" width="2" height="1" fill="#27311F"/>
  <rect x="4" y="12" width="3" height="3" fill="#6C5E3F"/><rect x="9" y="12" width="3" height="3" fill="#6C5E3F"/></svg>`;

const cropPh = (name, h) => {
  const [, bg, fg] = cropColors(name);
  return `<div class="ph" style="background:${bg};color:${fg};${h ? 'height:' + h + 'px' : ''}">${icon('leaf', 28, 1.6)}</div>`;
};
const postPh = (p, h) => (p.photo
  ? `<div class="ph" role="img" aria-label="${esc(p.crop)} photo" style="background-image:url('${p.photo}');${h ? 'height:' + h + 'px' : ''}"></div>`
  : cropPh(p.crop, h));

// ---------- state ----------
const me = () => store.get('me', { id: 'me', name: '', place: '', phone: '', crops: [], onboarded: false, speak: 'hi' });
const saveMe = (m) => store.set('me', m);
const ui = { q: '', idx: 0, flip: {}, speaking: null, post: null, notifTab: 'general', mandi: 'Ludhiana', adminTab: 'pending', rec: null };
const $screen = () => $('#screen');

function toast(msg) {
  const el = document.createElement('div');
  el.className = 'toast'; el.setAttribute('role', 'status'); el.textContent = msg;
  $('#app').appendChild(el);
  setTimeout(() => el.remove(), 1800);
}

// ---------- chrome ----------
const mainTop = () => `<header class="top">
  <div class="logo">${icon('leaf', 26, 1.8)} roots</div>
  <div class="top-r">
    <button class="pill" data-act="lang" aria-label="Switch language">${icon('translate', 16)}${LANG === 'hi' ? 'English' : 'हिन्दी'}</button>
    <a class="avatar" href="#/me" aria-label="${t('me')}">${esc((me().name || 'F')[0].toUpperCase())}</a>
  </div></header>`;
const subTop = (title, back = '#/home') => `<header class="sub-top">
  <div class="l"><a class="back" href="${back}" aria-label="${t('prev')}">${icon('back')}</a>${esc(title)}</div>
  <button class="pill" data-act="lang" style="border:none;background:none">${LANG === 'hi' ? 'English' : 'हिन्दी'}</button></header>`;

function renderNav(active) {
  const nav = $('#nav');
  if (!active) { nav.style.display = 'none'; return; }
  nav.style.display = '';
  const item = (k, href, ic, label, cls = '') => `<a class="${cls}" href="${href}" ${active === k ? 'aria-current="page"' : ''}><span class="nb">${icon(ic, cls ? 28 : 22, cls ? 2.5 : 2)}</span>${label}</a>`;
  nav.innerHTML = item('home', '#/home', 'home', t('home')) + item('crops', '#/crops', 'leaf', t('crops')) +
    item('post', '#/post', 'plus', t('post'), 'plus') + item('saved', '#/saved', 'bookmark', t('saved')) + item('me', '#/me', 'user', t('me'));
}
const fab = () => `<button class="beej-fab" data-act="beej" aria-label="${t('ask')} Beej">${beej(52)}<span>${t('ask')}</span></button>`;

// ---------- story rendering ----------
function storyText(p) {
  const showOrig = ui.flip[p.id];
  const own = p.lang === (me().speak || 'hi');
  let text = p.text, note = '', canFlip = false;
  if (!showOrig && !own && p.lang !== LANG) {
    const tr = p.translations && (p.translations[LANG] || p.translations[me().speak]);
    if (tr) { text = tr; note = `${t('translatedFrom')} ${langName(p.lang)}`; canFlip = true; }
    else if (p.lang !== 'en' && p.lang !== LANG) { note = t('notTranslated'); }
  } else if (showOrig) { note = langName(p.lang); canFlip = 'back'; }
  return { text, note, canFlip };
}
function storyCard(p, opts = {}) {
  const { text, note, canFlip } = storyText(p);
  const saved = store.get('saved', []).includes(p.id);
  const liked = store.get('liked', []).includes(p.id);
  return `<article class="story">
    ${postPh(p, opts.h || 170)}
    <div class="body">
      <div class="who">${esc(p.name)} · ${esc(p.place || '')} · ${ago(p.createdAt)}</div>
      <p class="txt">${esc(text)}</p>
      ${note ? `<div class="trans"><span>${icon('translate', 14)} ${esc(note)}</span>${canFlip ? `<button data-act="flip" data-id="${p.id}">${canFlip === 'back' ? t('seeTranslated') : t('seeOriginal')}</button>` : ''}</div>` : ''}
      <div class="meta"><small>${t('community')} · ${esc(p.crop)}</small>
        <div class="row-btns">
          <button class="icon-btn" data-act="speak" data-id="${p.id}" aria-label="${t('listen')}">${icon(ui.speaking === p.id ? 'pause' : 'vol', 18)}</button>
          <button class="icon-btn" data-act="like" data-id="${p.id}" aria-pressed="${liked}" aria-label="${t('useful')}">${icon('thumb', 18)}${p.likes + (liked ? 1 : 0)}</button>
          <button class="icon-btn" data-act="save" data-id="${p.id}" aria-pressed="${saved}" aria-label="${t('saved')}">${icon('bookmark', 18)}</button>
        </div></div>
    </div></article>`;
}

// ---------- screens ----------
const screens = {};
const cache = { posts: [] };

screens.welcome = async () => {
  const m = me();
  const sel = m.speak || 'hi';
  return { nav: null, html: `<div style="padding-top:28px">
    <div class="logo">${icon('leaf', 28, 1.8)} roots</div>
    <h1 class="h1">${t('welcomeLang')}</h1>
    <p class="lead">${t('welcomeNote')}</p>
    <div class="grid2" role="group" aria-label="${t('welcomeLang')}">
      ${LANGS.map(([c, n, e]) => `<button class="chip" style="flex-direction:column;align-items:flex-start;justify-content:center;min-height:68px;border-radius:16px" data-act="pick-lang" data-c="${c}" aria-pressed="${c === sel}"><b style="font-size:20px;font-weight:600">${n}</b><span style="font-size:12px;color:var(--muted)">${e}</span></button>`).join('')}
    </div>
    <a class="btn dark" style="margin-top:18px" href="#/phone">${t('cont')} ${icon('arrow', 20)}</a></div>` };
};

screens.phone = async () => {
  ui.otp = ui.otp || false;
  return { nav: null, html: `${subTop(t('yourPhone'), '#/welcome')}
    <div class="field" style="margin-top:10px"><label for="nm">${t('yourName')}</label><input id="nm" autocomplete="name" value="${esc(me().name)}"></div>
    <div class="field" style="margin-top:12px"><label for="ph">${t('yourPhone')}</label>
      <div style="display:flex;gap:8px;align-items:center"><span style="font-weight:600">+91</span><input id="ph" inputmode="numeric" maxlength="10" autocomplete="tel-national" value="${esc(me().phone)}" placeholder="98765 43210"></div></div>
    <div id="otpbox" style="${ui.otp ? '' : 'display:none'};margin-top:12px" class="field"><label for="otp">${t('enterOtp')}</label><input id="otp" inputmode="numeric" maxlength="4" placeholder="1234"></div>
    <p class="note">${t('otpNote')}</p>
    <button class="btn dark" data-act="phone-go" style="margin-top:8px">${ui.otp ? t('verify') : t('sendOtp')}</button>` };
};

screens.home = async () => {
  const posts = await api('/posts?status=approved'); cache.posts = posts;
  const notifs = await notifItems();
  const unread = notifs.filter((n) => !n.read).length;
  const first = CROPS.slice(0, 4);
  return { nav: 'home', html: `${mainTop()}
    <h1 class="hello">${t('namaste')}</h1>
    <label class="search">${icon('search', 18)}<input id="q" type="search" placeholder="${t('search')}" value="${esc(ui.q)}" aria-label="${t('search')}"></label>
    <div class="tiles">
      <a class="tile" href="#/lease">${icon('handshake', 22)}${t('lease')}</a>
      <a class="tile" href="#/notifs">${icon('bell', 22)}${t('notifs')}${unread ? `<span class="dot">${unread}</span>` : ''}</a>
    </div>
    <a class="strip" href="#/market">${icon('sun', 22)}<div><b>${t('market')}</b><span>${t('sampleData')}</span></div></a>
    <div class="thumbs">${first.map((c) => `<a class="thumb" href="#/crop/${c[0]}" style="text-decoration:none">${cropPh(c[0], 52)}<span>${c[0]}</span></a>`).join('')}</div>
    <div class="sect"><h2>${t('fromFields')}</h2><span class="tag">${t('sample')}</span></div>
    <div id="stories"></div>
    ${fab()}` };
};
function paintStories() {
  const el = $('#stories'); if (!el) return;
  const q = ui.q.trim().toLowerCase();
  const list = cache.posts.filter((p) => !q || (p.crop + ' ' + p.name + ' ' + p.text + ' ' + (p.translations?.en || '')).toLowerCase().includes(q));
  if (!list.length) { el.innerHTML = `<div class="empty"><b>${t('noStories')}</b></div>`; return; }
  ui.idx = Math.min(ui.idx, list.length - 1);
  el.innerHTML = storyCard(list[ui.idx]) + `<div class="pager"><button data-act="sprev" ${ui.idx === 0 ? 'disabled' : ''}>${icon('back', 18)} ${t('prev')}</button><span>${ui.idx + 1} / ${list.length}</span><button data-act="snext" ${ui.idx >= list.length - 1 ? 'disabled' : ''}>${t('next')} ${icon('arrow', 18)}</button></div>`;
  el.dataset.n = list.length;
}

screens.crops = async () => ({ nav: 'crops', html: `${mainTop()}
  <h1 class="h1">${t('chooseCrop')}</h1><p class="lead">${t('tapPhoto')}</p>
  <div class="grid2">${CROPS.map((c) => `<a class="cropcard" href="#/crop/${c[0]}" style="text-decoration:none">${cropPh(c[0], 132)}<span>${c[0]}</span></a>`).join('')}</div>${fab()}` });

screens.crop = async (name) => {
  const posts = (await api('/posts?status=approved')).filter((p) => p.crop === name);
  cache.posts = posts;
  return { nav: 'crops', html: `${subTop(name, '#/crops')}<div style="margin-top:8px">${posts.length ? posts.map((p) => storyCard(p, { h: 150 })).join('') : `<div class="empty"><b>${t('noStories')}</b><a class="btn dark sm" style="width:auto" href="#/post">${t('post')}</a></div>`}</div>` };
};

screens.saved = async () => {
  const ids = store.get('saved', []);
  const all = await api('/posts?status=approved'); cache.posts = all;
  const list = all.filter((p) => ids.includes(p.id));
  return { nav: 'saved', html: `${mainTop()}<h1 class="h1">${t('savedTitle')}</h1><div style="margin-top:12px">${list.length ? list.map((p) => storyCard(p, { h: 150 })).join('') : `<div class="empty">${icon('bookmark', 32)}<span>${t('noSaved')}</span></div>`}</div>` };
};

// -- lease / borrow
const defaultListings = () => [
  { id: 'l1', item: 'Tractor', owner: 'Mohan Singh', rent: 800, icon: 'tractor' },
  { id: 'l2', item: 'Water pump', owner: 'Sunita Devi', rent: 200, icon: 'drop' },
  { id: 'l3', item: 'Sprayer', owner: 'Ravi Kumar', rent: 150, icon: 'spray' },
];
screens.lease = async () => {
  const items = store.get('listings', defaultListings());
  const reqs = store.get('reqs', {});
  return { nav: null, html: `${subTop(t('lease'))}
    <h1 class="h1">${t('helping')}</h1><p class="lead">${t('helpingSub')}</p>
    <button class="btn dark" data-act="offer-open">${icon('plus', 18)} ${t('offer')}</button>
    <p class="note">${t('demoListings')}</p>
    <div class="rows">${items.map((i) => `<div class="lrow"><div class="lhead"><span class="ic">${icon(i.icon || 'tool', 30, 1.6)}</span><div><b>${esc(i.item)}</b><span>${esc(i.owner)}</span><span>₹${i.rent} ${t('perDay')}</span></div></div>
      ${i.mine ? '' : reqs[i.id] ? `<button class="btn line sm done" disabled style="color:var(--ink)">${icon('check', 16, 3)} ${t('requested')}</button>` : `<button class="btn lime sm" data-act="borrow" data-id="${i.id}">${icon('handshake', 16)} ${t('request')}</button>`}</div>`).join('')}</div>` };
};

// -- notifications
async function notifItems() {
  const read = store.get('notifRead', []);
  const mine = (await api('/posts?mine=me&status=all')).filter((p) => p.status !== 'pending');
  const items = [];
  mine.forEach((p) => items.push({ id: 'post-' + p.id + p.status, title: p.status === 'approved' ? 'Your story is live' : 'Your story needs changes', body: p.status === 'approved' ? `${p.crop}: farmers can now see your post.` : `${p.crop}: ${p.reason || 'Please check and send again.'}` }));
  store.get('notes', []).forEach((n) => items.push(n));
  items.push({ id: 'welcome', title: 'Welcome to ROOTS', body: 'Your community updates will appear here.' });
  return items.map((n) => ({ ...n, read: read.includes(n.id) }));
}
screens.notifs = async () => {
  const items = await notifItems();
  const g = ui.notifTab === 'general';
  return { nav: null, html: `${subTop(t('notifs'))}
    <h1 class="h1">${t('allUpdates')}</h1><p class="lead">${t('allUpdatesSub')}</p>
    <div class="chips"><button class="chip" data-act="ntab" data-v="general" aria-pressed="${g}">${g ? icon('check', 14, 3) : ''}${t('general')}</button><button class="chip" data-act="ntab" data-v="schemes" aria-pressed="${!g}">${!g ? icon('check', 14, 3) : ''}${t('schemes')}</button></div>
    ${g ? `<div style="text-align:right;margin-bottom:8px"><button class="chip" style="border:none;background:none;text-decoration:underline" data-act="read-all">${t('markRead')}</button></div>
      ${items.map((n) => `<div class="card ${n.read ? '' : 'unread'}"><div class="nrow"><span class="ic">${icon('mail', 20)}</span><div><h3>${esc(n.title)}</h3><p>${esc(n.body)}</p></div></div></div>`).join('')}`
      : `<div class="empty" style="align-items:flex-start;text-align:left;padding-left:2px">${icon('bank', 34, 1.6)}<b>${t('noSchemes')}</b><span>${t('noSchemesSub')}</span><span>${t('liveNot')}</span></div>`}` };
};

// -- friends
screens.friends = async () => {
  const sent = store.get('friends', {});
  const people = [['f1', 'Mohan Singh'], ['f2', 'Sunita Devi'], ['f3', 'Ravi Kumar']];
  return { nav: null, html: `${subTop('Add friends', '#/me')}
    <h1 class="h1">${t('friendsTitle')}</h1><p class="lead">${t('friendsSub')}</p><p class="note">${t('friendsNote')}</p>
    <div class="rows">${people.map(([id, n]) => `<div class="lrow"><div class="lhead"><span class="avatar" style="background:var(--ok-bg);color:var(--green)">${n[0]}</span><div><b style="font-size:15px">${n}</b><span>${t('farmerCommunity')}</span></div></div>
      ${sent[id] ? `<button class="btn done sm" disabled>${icon('check', 16, 3)} ${t('requested')}</button>` : `<button class="btn lime sm" data-act="friend" data-id="${id}">${icon('user2', 16)} ${t('addFriend')}</button>`}</div>`).join('')}</div>` };
};

// -- market + weather
screens.market = async () => {
  const [w, m] = await Promise.all([api('/weather'), api('/mandi')]);
  const k = { Ludhiana: 1, Nashik: 0.97, Guntur: 1.03 }[ui.mandi] || 1;
  return { nav: null, html: `${subTop(t('market'))}
    <div class="wcard"><div class="wnow"><div><div style="font-size:13px;display:flex;gap:6px;align-items:center">${icon('pin', 14)} ${esc(w.place)}</div><div class="t">${w.now.temp}°</div><div style="font-size:14px">${esc(w.now.text)}</div></div>
      <div style="text-align:right;font-size:13px;line-height:1.7">${t('sample')}<br>Humidity ${w.now.humidity}%<br>Wind ${w.now.wind} km/h</div></div>
      <div class="wdays">${w.days.map((d) => `<div><b>${d.day === 'Today' ? t('today') : d.day}</b>${icon(d.icon, 20)}<span>${d.hi}° / ${d.lo}°</span><span>${d.rain}%</span></div>`).join('')}</div></div>
    <div class="advice">${icon('alert', 20)}<span>${esc(w.advice)}</span></div>
    <div class="sect"><h2>${t('mandiPrices')}</h2><span class="tag">${t('sample')}</span></div>
    <div class="chips">${m.mandis.map((n) => `<button class="chip" data-act="mandi" data-v="${n}" aria-pressed="${ui.mandi === n}">${n}</button>`).join('')}</div>
    <table><thead><tr><th>${t('crop')}</th><th style="text-align:right">${t('price')}</th></tr></thead><tbody>
    ${m.rows.map((r) => { const price = Math.round(r.price * k / 5) * 5; return `<tr><td>${r.crop}</td><td class="p">₹${price.toLocaleString('en-IN')}<br><span class="${r.change > 0 ? 'up' : r.change < 0 ? 'down' : 'flat'}">${r.change > 0 ? '▲ ' + r.change : r.change < 0 ? '▼ ' + Math.abs(r.change) : '–'}</span></td></tr>`; }).join('')}</tbody></table>
    <p class="note">${t('sampleData')}</p>` };
};

// -- ask the community
screens.ask = async () => {
  const qs = await api('/questions');
  return { nav: null, html: `${subTop(t('askTitle'))}
    <p class="lead" style="margin-top:6px">${t('askSub')}</p>
    <div class="field"><textarea id="qtext" aria-label="${t('askPh')}" placeholder="${t('askPh')}"></textarea></div>
    <div class="chips" style="margin-top:10px">${CROPS.slice(0, 6).map((c) => `<button class="chip" data-act="qcrop" data-v="${c[0]}" aria-pressed="${ui.qcrop === c[0]}">${c[0]}</button>`).join('')}</div>
    <button class="btn dark" data-act="qpost">${t('postQ')}</button>
    <div style="margin-top:18px">${qs.map((q) => `<div class="q"><div class="who">${esc(q.name)} · ${esc(q.place || '')} · ${esc(q.crop)} · ${ago(q.createdAt)}</div><p class="txt">${esc(q.text)}</p>
      ${q.answers.length ? q.answers.map((a) => `<div class="ans"><small>${esc(a.name)} · ${ago(a.createdAt)}</small>${esc(a.text)}</div>`).join('') : `<div class="who">${t('noAnswers')}</div>`}
      <div class="inline"><input id="a-${q.id}" placeholder="${t('answerPh')}" aria-label="${t('answerPh')}"><button class="btn lime sm" style="width:auto" data-act="apost" data-id="${q.id}">${t('sendA')}</button></div></div>`).join('')}</div>` };
};

// -- post flow
screens.post = async () => {
  const s = ui.post || (ui.post = { step: 1, photo: null, crop: '', text: '' });
  const bars = `<div class="steps">${[1, 2, 3].map((n) => `<i class="${n <= Math.min(s.step, 3) ? 'on' : ''}"></i>`).join('')}</div>`;
  if (s.step === 1) return { nav: 'post', html: `${subTop(t('post'))}${bars}<h1 class="h1" style="margin-top:4px">${t('step1')}</h1><p class="lead">${t('step1s')}</p>
    <button class="big dark" data-act="pick-photo">${icon('camera', 64, 1.5)}${t('takePhoto')}</button>
    <button class="big line" data-act="pick-photo">${icon('image', 30)}${t('gallery')}</button>
    <button class="btn ghost" style="margin-top:10px" data-act="skip-photo">${t('skipPhoto')}</button>
    <input type="file" id="file" accept="image/*" hidden>` };
  if (s.step === 2) return { nav: 'post', html: `${subTop(t('post'))}${bars}${s.photo ? `<img class="preview" src="${s.photo}" alt="">` : ''}<h1 class="h1" style="margin-top:4px">${t('step2')}</h1>
    <div class="grid2" style="margin-top:12px">${CROPS.map((c) => `<button class="cropcard" data-act="pick-crop" data-v="${c[0]}">${cropPh(c[0], 74)}<span>${c[0]}</span></button>`).join('')}<button class="cropcard" data-act="pick-crop" data-v="Other">${cropPh('Other', 74)}<span>Other</span></button></div>` };
  if (s.step === 3) {
    const canSpeak = !!(window.SpeechRecognition || window.webkitSpeechRecognition);
    return { nav: 'post', html: `${subTop(t('post'))}${bars}<div class="chips"><span class="status approved">${icon('check', 14, 3)} ${esc(s.crop)}</span></div>
      <h1 class="h1" style="margin-top:0">${t('step3')}</h1><p class="lead">${t('step3s')}</p>
      ${canSpeak ? `<div class="center" style="margin:6px 0 14px"><button class="mic ${ui.rec ? 'on' : ''}" data-act="mic" aria-label="${t('tapSpeak')}">${icon(ui.rec ? 'stop' : 'mic', 52, 1.8)}</button><b>${ui.rec ? t('listening') : t('tapSpeak')}</b></div>` : ''}
      <div class="field"><label for="ptext">${t('typeHere')}</label><textarea id="ptext" placeholder="${esc(langName(me().speak || 'hi'))}">${esc(s.text)}</textarea></div>
      <button class="btn dark" data-act="send-post" style="margin-top:14px">${icon('send', 18)} ${t('sendReview')}</button>` };
  }
  return { nav: 'post', html: `<div class="center" style="padding-top:36px;gap:14px"><div style="width:110px;height:110px;border-radius:55px;background:var(--green);color:#fff;display:flex;align-items:center;justify-content:center;box-shadow:0 0 0 12px var(--ok-bg)">${icon('check', 56, 3)}</div>
    <h1 class="h1" style="margin:12px 0 0">${t('sentTitle')}</h1><p class="lead" style="max-width:300px">${t('sentSub')}</p>
    <div class="timeline"><div><span class="c">${icon('check', 16, 3)}</span>${t('stSent')}</div><div style="color:var(--amber-ink)"><span class="c w">${icon('clock', 16, 2.5)}</span>${t('stCheck')}</div><div style="color:var(--muted)"><span class="c n">${icon('translate', 16)}</span>${t('stLive')}</div></div>
    <a class="btn dark" style="margin-top:8px" href="#/me">${t('myPosts')}</a><a class="btn line" href="#/home">${t('home')}</a></div>` };
};

// -- me / profile
screens.me = async () => {
  const m = me();
  const posts = await api('/posts?mine=me&status=all');
  const live = posts.filter((p) => p.status === 'approved');
  const likes = live.reduce((a, p) => a + p.likes, 0);
  return { nav: 'me', html: `${mainTop()}
    <div class="card" style="display:flex;gap:14px;align-items:center"><span class="avatar" style="width:56px;height:56px;font-size:22px">${esc((m.name || 'F')[0].toUpperCase())}</span><div style="flex:1;min-width:0"><b style="font-size:18px">${esc(m.name || 'Farmer')}</b><div class="note" style="margin:2px 0 0">${esc(m.place || '')} ${m.phone ? '· +91 ' + esc(m.phone) : ''}</div></div></div>
    <div class="tiles" style="grid-template-columns:repeat(3,1fr)">${[[posts.length, t('post')], [live.length, 'Live'], [likes, t('useful')]].map(([n, l]) => `<div class="card" style="text-align:center;margin:0"><b style="font-size:22px">${n}</b><div class="note" style="margin:0">${l}</div></div>`).join('')}</div>
    <div class="field"><label for="pl">${t('location')}</label><input id="pl" value="${esc(m.place)}" placeholder="Ludhiana, Punjab"></div>
    <div class="note" style="margin-top:12px">${t('language')}</div>
    <div class="chips">${LANGS.slice(0, 8).map(([c, n]) => `<button class="chip" data-act="pick-speak" data-c="${c}" aria-pressed="${(m.speak || 'hi') === c}">${n}</button>`).join('')}</div>
    <div class="note">${t('myCrops')}</div>
    <div class="chips">${CROPS.map((c) => `<button class="chip" data-act="mycrop" data-v="${c[0]}" aria-pressed="${m.crops.includes(c[0])}">${c[0]}</button>`).join('')}</div>
    <div class="sect" style="margin-top:10px"><h2>${t('myPosts')}</h2></div>
    ${posts.length ? posts.map((p) => `<div class="card" style="display:flex;flex-direction:column;gap:8px"><div class="lhead" style="gap:10px">${postPh(p, 56).replace('class="ph"', 'class="ph" data-sm').replace('<div', '<div style="width:56px;border-radius:10px;flex:none;overflow:hidden"')}<div style="min-width:0"><b style="font-size:15px">${esc(p.crop)} · ${ago(p.createdAt)}</b><br><span class="status ${p.status}">${icon(p.status === 'approved' ? 'check' : p.status === 'pending' ? 'clock' : 'alert', 14, 2.5)} ${t(p.status)}</span></div></div>
      <p style="font-size:14px;line-height:1.5;color:var(--muted)">${esc(p.text.slice(0, 110))}${p.text.length > 110 ? '…' : ''}</p>${p.status === 'rejected' ? `<p style="font-size:14px;color:#8F2018">${esc(p.reason || '')}</p>` : ''}</div>`).join('') : `<div class="empty"><span>${t('noPosts')}</span></div>`}
    <a class="btn lime" href="#/friends" style="margin-top:6px">${icon('user2', 18)} Add friends</a>
    <a class="btn line" href="#/lease" style="margin-top:8px">${icon('handshake', 18)} ${t('lease')}</a>
    <a class="btn ghost" href="#/admin" style="margin-top:8px">${icon('shield', 18)} ${t('adminPanel')}</a>` };
};

// -- admin
screens.admin = async () => {
  const all = await api('/posts?status=all');
  const n = (s) => all.filter((p) => p.status === s).length;
  const list = all.filter((p) => p.status === ui.adminTab);
  return { nav: null, html: `<div class="admin-bar"><span class="sq">${icon('shield', 22)}</span><div><b style="font-size:18px">ROOTS Admin</b><div class="note" style="margin:0">Post approvals</div></div><a class="pill" style="margin-left:auto" href="#/home">App</a></div>
    <div class="seg" role="tablist">${['pending', 'approved', 'rejected'].map((s) => `<button role="tab" data-act="atab" data-v="${s}" aria-selected="${ui.adminTab === s}">${s[0].toUpperCase() + s.slice(1)} · ${n(s)}</button>`).join('')}</div>
    ${list.length ? list.map((p) => `<article class="acard"><div class="ahead">${postPh(p, 62).replace('<div', '<div style="width:62px;border-radius:10px;flex:none;overflow:hidden"')}<div><b>${esc(p.name)}</b><small>${esc(p.place || '')} · ${esc(p.crop)} · ${ago(p.createdAt)}</small><small>${langName(p.lang)}</small></div></div>
      <p style="font-size:14px;line-height:1.5">${esc((p.translations?.en || p.text).slice(0, 140))}</p>
      <div class="btns3"><a class="btn line sm" href="#/admin/${p.id}">Review</a>${p.status === 'pending' ? `<button class="btn sm line" style="border-color:var(--red);color:var(--red)" data-act="areject" data-id="${p.id}">Reject</button><button class="btn dark sm" data-act="aapprove" data-id="${p.id}">Approve</button>` : `<button class="btn sm line" data-act="aundo" data-id="${p.id}">Undo</button>`}</div></article>`).join('') : `<div class="empty">${icon('check', 32)}<b>Nothing here</b></div>`}` };
};
screens.adminReview = async (id) => {
  const p = await api('/posts/' + id);
  if (p.error) return { nav: null, html: `${subTop('Review', '#/admin')}<div class="empty">Post not found</div>` };
  const chk = ui.chk || (ui.chk = { a: true, b: true, c: true });
  const reasons = ['Photo unclear', 'Not about farming', 'Unsafe or wrong advice', 'Ad or phone number'];
  return { nav: null, html: `${subTop('Review post', '#/admin')}
    <div class="lhead" style="margin:6px 0 12px"><span class="avatar" style="background:var(--amber);color:var(--amber-ink)">${esc(p.name[0])}</span><div><b>${esc(p.name)}</b><span>${esc(p.place || '')} · ${esc(p.crop)} · ${ago(p.createdAt)}</span></div></div>
    <div style="border-radius:14px;overflow:hidden;margin-bottom:10px">${postPh(p, 170)}</div>
    <div class="panel"><span class="k">ORIGINAL · ${langName(p.lang).toUpperCase()}</span><p>${esc(p.text)}</p></div>
    <div class="panel"><span class="k">ENGLISH</span><p>${p.translations?.en ? esc(p.translations.en) : p.lang === 'en' ? esc(p.text) : 'No translation yet. Connect a translation service to generate it automatically.'}</p></div>
    <div class="k" style="font-size:11px;font-weight:700;letter-spacing:.06em;color:var(--muted);margin:10px 0 6px">QUICK CHECKS</div>
    ${[['a', 'Photo is clear and real'], ['b', 'About farming'], ['c', 'No ads or phone numbers']].map(([k, l]) => `<button class="check" data-act="chk" data-v="${k}" aria-pressed="${chk[k]}"><span class="bx">${chk[k] ? icon('check', 14, 3.5) : ''}</span>${l}</button>`).join('')}
    ${p.status === 'pending' ? `<div id="rj" style="display:none" class="panel"><span class="k">WHY SEND IT BACK?</span><div class="chips">${reasons.map((r) => `<button class="chip" data-act="reason" data-v="${r}" aria-pressed="false">${r}</button>`).join('')}</div></div>
      <div class="btns3" style="margin-top:10px"><button class="btn line" style="border-color:var(--red);color:var(--red)" data-act="areject-open">Reject</button><button class="btn dark" style="flex:1.6" data-act="aapprove" data-id="${p.id}" data-back="1">${icon('check', 18, 3)} Approve &amp; publish</button></div>
      <button class="btn dark" id="sendback" data-act="asendback" data-id="${p.id}" style="display:none;margin-top:10px;background:var(--red)" disabled>Pick a reason</button>`
      : `<div class="advice" style="margin-top:10px">${icon(p.status === 'approved' ? 'check' : 'alert', 20)}<span>${p.status === 'approved' ? 'Approved. Live for all farmers.' : 'Sent back: ' + esc(p.reason || '')}</span></div><button class="btn line" data-act="aundo" data-id="${p.id}" data-back="1">Undo</button>`}` };
};

// ---------- overlays ----------
function openSheet(html) { $('#overlay').innerHTML = `<div class="sheet-bg" data-act="sheet-bg"><div class="sheet" role="dialog" aria-modal="true"><span class="grab"></span>${html}</div></div>`; const f = $('#overlay input,#overlay textarea'); if (f) f.focus(); }
const closeSheet = () => { $('#overlay').innerHTML = ''; };

// ---------- actions ----------
let chosenReason = '';
const A = {
  async lang() { LANG = LANG === 'hi' ? 'en' : 'hi'; store.set('lang', LANG); document.documentElement.lang = LANG; route(); },
  'pick-lang'(el) { const m = me(); m.speak = el.dataset.c; saveMe(m); LANG = el.dataset.c === 'hi' ? 'hi' : 'en'; store.set('lang', LANG); document.documentElement.lang = LANG; route(); },
  'pick-speak'(el) { const m = me(); m.speak = el.dataset.c; saveMe(m); route(); },
  mycrop(el) { const m = me(); const c = el.dataset.v; m.crops = m.crops.includes(c) ? m.crops.filter((x) => x !== c) : [...m.crops, c]; saveMe(m); route(); },
  async 'phone-go'() {
    const m = me(); m.name = $('#nm').value.trim() || m.name; const ph = $('#ph').value.replace(/\D/g, '');
    if (ph.length !== 10) { toast('Enter a 10 digit number'); return; }
    m.phone = ph; saveMe(m);
    if (!ui.otp) { ui.otp = true; route(); return; }
    if (($('#otp').value || '').replace(/\D/g, '').length !== 4) { toast('Enter 4 digits'); return; }
    m.onboarded = true; saveMe(m); ui.otp = false; location.hash = '#/home';
  },
  sprev() { ui.idx = Math.max(0, ui.idx - 1); paintStories(); },
  snext() { ui.idx += 1; paintStories(); },
  flip(el) { ui.flip[el.dataset.id] = !ui.flip[el.dataset.id]; rerenderCards(); },
  save(el) { const s = store.get('saved', []); const id = el.dataset.id; store.set('saved', s.includes(id) ? s.filter((x) => x !== id) : [...s, id]); rerenderCards(); },
  async like(el) {
    const l = store.get('liked', []); const id = el.dataset.id; const had = l.includes(id);
    store.set('liked', had ? l.filter((x) => x !== id) : [...l, id]); rerenderCards();
  },
  speak(el) {
    if (!('speechSynthesis' in window)) { toast('Voice not supported here'); return; }
    const id = el.dataset.id; speechSynthesis.cancel();
    if (ui.speaking === id) { ui.speaking = null; rerenderCards(); return; }
    const p = cache.posts.find((x) => x.id === id); if (!p) return;
    const { text } = storyText(p); const showOrig = ui.flip[id] || text === p.text;
    const u = new SpeechSynthesisUtterance(text); u.lang = SPEECH[showOrig ? p.lang : LANG] || 'en-IN';
    u.onend = () => { ui.speaking = null; rerenderCards(); };
    ui.speaking = id; speechSynthesis.speak(u); rerenderCards();
  },
  beej() {
    openSheet(`<div class="center">${beej(64)}<h2>${t('beejTitle')}</h2><p class="lead" style="margin:0">${t('beejSub')}</p></div>
      <div class="inline" style="margin-top:4px"><input id="bq" placeholder="${t('askPh')}" aria-label="${t('askPh')}"><button class="btn dark sm" style="width:50px;padding:0" data-act="beej-send" aria-label="${t('sendA')}">${icon('send', 18)}</button></div>
      <p class="note center">Farmers in the community will answer. AI answers are coming soon.</p>
      <a class="btn lime" href="#/ask" data-act="sheet-close">${t('askTitle')}</a><button class="btn line" data-act="sheet-close">${t('back')}</button>`);
  },
  async 'beej-send'() {
    const v = $('#bq').value.trim(); if (!v) return;
    await api('/questions', { method: 'POST', body: { text: v, name: me().name || 'Farmer', place: me().place } });
    closeSheet(); location.hash = '#/ask'; toast('Question posted');
  },
  'sheet-close'() { closeSheet(); },
  'sheet-bg'(el, ev) { if (ev.target === el) closeSheet(); },
  'offer-open'() {
    openSheet(`<h2>${t('offer')}</h2><div class="field"><input id="oi" maxlength="60" placeholder="${t('itemName')}" aria-label="${t('itemName')}"><span class="cnt" id="cnt">0/60</span></div>
      <div class="field"><input id="orent" inputmode="numeric" placeholder="${t('dailyRent')}" aria-label="${t('dailyRent')}"></div>
      <button class="btn dark" data-act="offer-add">${t('addDemo')}</button><button class="btn ghost" data-act="sheet-close">${t('cancel')}</button>`);
  },
  'offer-add'() {
    const item = $('#oi').value.trim(); const rent = parseInt($('#orent').value, 10);
    if (!item || !rent) { toast('Add item name and rent'); return; }
    const l = store.get('listings', defaultListings()); l.push({ id: 'l' + Date.now(), item, owner: me().name || 'You', rent, icon: 'tool', mine: true });
    store.set('listings', l); closeSheet(); route();
  },
  borrow(el) {
    const r = store.get('reqs', {}); r[el.dataset.id] = true; store.set('reqs', r);
    const it = store.get('listings', defaultListings()).find((x) => x.id === el.dataset.id);
    const n = store.get('notes', []); n.unshift({ id: 'br-' + el.dataset.id, title: 'Borrow request saved', body: `${it.item} · ${it.owner}. Demo only; the farmer has not been contacted.` }); store.set('notes', n);
    route();
  },
  friend(el) { const f = store.get('friends', {}); f[el.dataset.id] = true; store.set('friends', f); route(); },
  ntab(el) { ui.notifTab = el.dataset.v; route(); },
  async 'read-all'() { const items = await notifItems(); store.set('notifRead', items.map((i) => i.id)); route(); },
  mandi(el) { ui.mandi = el.dataset.v; route(); },
  qcrop(el) { ui.qcrop = el.dataset.v; const v = $('#qtext').value; route().then(() => { $('#qtext').value = v; }); },
  async qpost() {
    const text = $('#qtext').value.trim(); if (!text) { toast('Write your question'); return; }
    await api('/questions', { method: 'POST', body: { text, crop: ui.qcrop, name: me().name || 'Farmer', place: me().place } }); ui.qcrop = ''; route(); toast('Question posted');
  },
  async apost(el) {
    const i = $('#a-' + el.dataset.id); if (!i.value.trim()) return;
    await api(`/questions/${el.dataset.id}/answers`, { method: 'POST', body: { text: i.value, name: me().name || 'Farmer' } }); route();
  },
  'pick-photo'() { $('#file').click(); },
  'skip-photo'() { ui.post.step = 2; route(); },
  'pick-crop'(el) { ui.post.crop = el.dataset.v; ui.post.step = 3; route(); },
  mic() {
    const SR = window.SpeechRecognition || window.webkitSpeechRecognition;
    if (ui.rec) { ui.rec.stop(); return; }
    const r = new SR(); r.lang = SPEECH[me().speak || 'hi'] || 'hi-IN'; r.interimResults = false; r.continuous = true;
    r.onresult = (e) => { ui.post.text = (ui.post.text + ' ' + Array.from(e.results).slice(e.resultIndex).map((x) => x[0].transcript).join(' ')).trim(); };
    r.onend = () => { ui.rec = null; route(); }; r.onerror = () => { ui.rec = null; toast('Could not hear. Try typing.'); };
    ui.rec = r; r.start(); route();
  },
  async 'send-post'() {
    const text = ($('#ptext').value || '').trim(); if (!text) { toast('Add your experience first'); return; }
    const m = me();
    await api('/posts', { method: 'POST', body: { text, crop: ui.post.crop, photo: ui.post.photo, lang: m.speak || 'hi', name: m.name || 'Farmer', place: m.place, author: 'me' } });
    ui.post.step = 4; route();
  },
  atab(el) { ui.adminTab = el.dataset.v; route(); },
  async aapprove(el) { await api('/posts/' + el.dataset.id, { method: 'PATCH', body: { status: 'approved' } }); ui.chk = null; if (el.dataset.back) location.hash = '#/admin'; else route(); toast('Approved'); },
  async areject(el) { await api('/posts/' + el.dataset.id, { method: 'PATCH', body: { status: 'rejected', reason: 'Please check and send again.' } }); route(); },
  async aundo(el) { await api('/posts/' + el.dataset.id, { method: 'PATCH', body: { status: 'pending' } }); if (el.dataset.back) route(); else route(); },
  chk(el) { ui.chk[el.dataset.v] = !ui.chk[el.dataset.v]; route(); },
  'areject-open'() { $('#rj').style.display = ''; const b = $('#sendback'); b.style.display = ''; chosenReason = ''; },
  reason(el) { chosenReason = el.dataset.v; document.querySelectorAll('[data-act="reason"]').forEach((b) => b.setAttribute('aria-pressed', b === el)); const b = $('#sendback'); b.disabled = false; b.textContent = 'Send back to farmer'; },
  async asendback(el) { await api('/posts/' + el.dataset.id, { method: 'PATCH', body: { status: 'rejected', reason: chosenReason } }); location.hash = '#/admin'; toast('Sent back'); },
};
function rerenderCards() {
  if ($('#stories')) paintStories();
  else route();
}

// ---------- router ----------
async function route() {
  const hash = location.hash || '#/home';
  const [, name = 'home', arg] = hash.match(/^#\/([^/]*)\/?(.*)$/) || [];
  const m = me();
  if (!m.onboarded && !['welcome', 'phone', 'admin'].includes(name)) { location.hash = '#/welcome'; return; }
  closeSheet();
  if (name !== 'post' && ui.post && ui.post.step === 4) ui.post = null;
  let key = name;
  if (name === 'admin' && arg) key = 'adminReview';
  const fn = screens[key]; if (!fn) { location.hash = '#/home'; return; }
  const scr = $screen(); const top = scr.scrollTop;
  let out;
  try { out = await fn(arg); } catch (e) { out = { nav: null, html: `<div class="empty"><b>Cannot reach the server</b><span>${esc(e.message)}</span></div>` }; }
  scr.innerHTML = out.html; renderNav(out.nav);
  scr.scrollTop = hash === route.last ? top : 0;
  route.last = hash;
  if (key === 'home') paintStories();
  const f = $('#file'); if (f) f.onchange = () => readPhoto(f.files[0]);
  const oi = $('#oi'); if (oi) oi.oninput = () => { $('#cnt').textContent = oi.value.length + '/60'; };
}
function readPhoto(file) {
  if (!file) return;
  const img = new Image(); const url = URL.createObjectURL(file);
  img.onload = () => {
    const s = Math.min(1, 800 / Math.max(img.width, img.height)); const c = document.createElement('canvas');
    c.width = Math.round(img.width * s); c.height = Math.round(img.height * s); c.getContext('2d').drawImage(img, 0, 0, c.width, c.height);
    ui.post.photo = c.toDataURL('image/jpeg', 0.75); ui.post.step = 2; URL.revokeObjectURL(url); route();
  };
  img.src = url;
}

document.addEventListener('click', (e) => {
  const el = e.target.closest('[data-act]'); if (!el) return;
  const fn = A[el.dataset.act]; if (fn) { if (el.tagName === 'A' && el.dataset.act !== 'sheet-close') e.preventDefault(); fn(el, e); }
});
document.addEventListener('input', (e) => {
  if (e.target.id === 'q') { ui.q = e.target.value; ui.idx = 0; paintStories(); }
  if (e.target.id === 'ptext' && ui.post) ui.post.text = e.target.value;
});
document.addEventListener('keydown', (e) => { if (e.key === 'Escape') closeSheet(); });
window.addEventListener('hashchange', route);
document.documentElement.lang = LANG;
route();
