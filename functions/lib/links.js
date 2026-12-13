// The pages behind shared links (hosting rewrites / , /u/** and /c/** here):
//
//   /u/<username>   a profile   (also /u/<uid>, and the old /?userId=<uid>)
//   /c/<capsuleId>  a capsule   (also the old /?capsuleId=<id>)
//
// A messenger that shows a card for a link reads the page without running
// its script, so the title, the words and the picture are written into the
// page here (Open Graph). On a phone with Later the link opens the app
// itself (Android App Links); elsewhere the page has "Open in Later".
//
// Nothing private leaves, and nothing is spoiled: a capsule's photo is
// never shown here, since in the app it is seen only by unwrapping it. A
// public capsule shows its title, author and place (a waiting one its
// day); any other shows nothing of itself.
'use strict';

const USERNAME = /^[a-z0-9._-]{3,30}$/;
const USER_ID = /^[A-Za-z0-9]{1,128}$/;
const CAPSULE_ID = /^[A-Za-z0-9_-]{1,64}$/;

/** Where the app is downloaded until it is in the stores. */
const DOWNLOAD = 'https://github.com/Better-Then-Never/later/releases/latest';
const PACKAGE = 'com.btn.later';
const COLORS = ['red', 'blue', 'green', 'yellow', 'orange', 'purple'];

/** What a request asks for; null when it is no page of ours. */
function route(path, query = {}) {
  const parts = String(path || '/').split('/').filter(Boolean);
  if (parts.length === 0) {
    // Links from before 13 Dec 2026.
    if (typeof query.capsuleId === 'string') return { kind: 'capsule', id: query.capsuleId };
    if (typeof query.userId === 'string') return { kind: 'profile', ref: query.userId };
    return { kind: 'home' };
  }
  let ref;
  try {
    ref = decodeURIComponent(parts[1] || '');
  } catch (_) {
    return null;
  }
  // A person's picture, served from here as a picture (see sendPhoto).
  if (parts.length === 3 && parts[0] === 'u' && parts[2] === 'photo.jpg') return { kind: 'photo', ref };
  if (parts.length !== 2) return null;
  if (parts[0] === 'u') return { kind: 'profile', ref };
  if (parts[0] === 'c') return { kind: 'capsule', id: ref };
  return null;
}

const PHOTOS = ['profile_image_small', 'profile_image'];

/** A person's picture in storage, the small one first; null when none. */
async function photoFile(bucket, userId) {
  for (const name of PHOTOS) {
    try {
      const file = bucket.file(`userdata/${userId}/assets/images/${name}`);
      const [exists] = await file.exists();
      if (exists) return file;
    } catch (_) {
      // No picture is fine.
    }
  }
  return null;
}

/** What kind of picture [bytes] are, by their first bytes; null when none we serve. */
function pictureType(bytes) {
  if (bytes.length > 3 && bytes[0] === 0xff && bytes[1] === 0xd8) return 'image/jpeg';
  if (bytes.length > 8 && bytes[0] === 0x89 && bytes.toString('latin1', 1, 4) === 'PNG') return 'image/png';
  if (bytes.length > 12 && bytes.toString('latin1', 0, 4) === 'RIFF' && bytes.toString('latin1', 8, 12) === 'WEBP') {
    return 'image/webp';
  }
  return null;
}

/** The account [ref] (a username or an account id) names; null when none. */
async function uidOf(db, ref) {
  if (typeof ref !== 'string') return null;
  const name = ref.toLowerCase();
  if (USERNAME.test(name)) {
    const reserved = await db.collection('usernames').doc(name).get();
    if (reserved.exists && typeof reserved.get('uid') === 'string') return reserved.get('uid');
  }
  return USER_ID.test(ref) ? ref : null;
}

/**
 * Sends the picture of the person [ref] names. Storage hands the app's
 * uploads out as plain bytes of no kind, which a messenger will not show
 * in a card, so the picture goes out from here under its real kind.
 */
async function sendPhoto({ db, bucket }, ref, res) {
  const uid = await uidOf(db, ref);
  const file = uid && (await photoFile(bucket, uid));
  if (file) {
    const [bytes] = await file.download();
    const type = pictureType(bytes);
    if (type && bytes.length <= 8 * 1024 * 1024) {
      res.status(200);
      res.set('Content-Type', type);
      res.set('Cache-Control', 'public, max-age=3600, s-maxage=3600');
      res.send(bytes);
      return;
    }
  }
  res.status(404);
  res.set('Cache-Control', 'public, max-age=60');
  res.send('No picture');
}

/** The profile behind [ref], a username or an account id; null when none. */
async function loadProfile({ db, bucket }, ref) {
  const uid = await uidOf(db, ref);
  if (!uid) return null;
  const doc = await db.collection('users').doc(uid).get();
  if (!doc.exists || !doc.get('username')) return null;
  const user = doc.data();
  return {
    uid,
    name: String(user.name || user.username),
    username: String(user.username),
    about: typeof user.about === 'string' ? user.about.trim().slice(0, 200) : '',
    photo: (await photoFile(bucket, uid)) ? `/u/${encodeURIComponent(String(user.username))}/photo.jpg` : null,
  };
}

const date = (v) => (v && typeof v.toDate === 'function' ? v.toDate() : null);

/**
 * What of capsule [id] may be shown to anyone holding its link:
 * `open` (public and open: its title, author and place, not its photo), `waiting` (public, not open yet: its
 * title and its day), `closed` (anything else: nothing of it); null when
 * there is no such capsule.
 */
async function loadCapsule({ db }, id, now = new Date()) {
  if (typeof id !== 'string' || !CAPSULE_ID.test(id)) return null;
  const doc = await db.collection('capsules').doc(id).get();
  if (!doc.exists) return null;
  const c = doc.data();
  const color = COLORS.includes(c.color) ? c.color : 'red';
  if (c.privacy !== 'public') return { id, state: 'closed', color };
  const openAt = date(c.openAt);
  const here = typeof c.openWhere === 'string' && c.openWhere !== 'anywhere';
  const waits = c.sealed === true || here || (openAt && openAt > now);
  let author = null;
  if (c.showAuthor !== false && typeof c.ownerId === 'string') {
    const owner = await db.collection('users').doc(c.ownerId).get();
    if (owner.exists) author = String(owner.get('name') || owner.get('username') || '') || null;
  }
  const title = typeof c.title === 'string' ? c.title.trim().slice(0, 80) : '';
  if (waits) {
    return { id, state: 'waiting', color, title, author, openAt: openAt && openAt > now ? openAt : null, here };
  }
  return {
    id,
    state: 'open',
    color,
    title,
    author,
    place: typeof c.placeName === 'string' ? c.placeName.trim().slice(0, 80) : '',
    left: date(c.capturedAt) || date(c.createdAt),
  };
}

const esc = (s) =>
  String(s == null ? '' : s).replace(/[&<>"']/g, (ch) => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' })[ch]);

const day = (d) => d.toLocaleDateString('en-GB', { day: 'numeric', month: 'short', year: 'numeric', timeZone: 'UTC' });

/** The words of the pages; the page's script picks the reader's language. */
const WORDS = {
  en: {
    open: 'Open in Later', get: 'Get Later', noApp: 'No Later yet?', by: 'by', opens: 'Opens on',
    waitsHere: 'Waits to be opened at its place', capsule: 'A time capsule',
    closed: 'Only the people it was shared with can open it.', left: 'Left on',
    tagline: 'Leave a photo where it happened. Open it later.',
    how: 'Later keeps your moments as time capsules on a map: yours, your friends’, and the ones left for you.',
    gone: 'This link leads nowhere', goneHint: 'The capsule or the person may have been removed.',
    privacy: 'Privacy', terms: 'Terms', iphone: 'for iPhone', android: 'for Android',
    profile: 'on Later',
  },
  de: {
    open: 'In Later öffnen', get: 'Later holen', noApp: 'Noch kein Later?', by: 'von', opens: 'Öffnet sich am',
    waitsHere: 'Wartet darauf, an ihrem Ort geöffnet zu werden', capsule: 'Eine Zeitkapsel',
    closed: 'Nur wer sie bekommen hat, kann sie öffnen.', left: 'Hinterlassen am',
    tagline: 'Lass ein Foto dort, wo es passiert ist. Öffne es später.',
    how: 'Later bewahrt deine Momente als Zeitkapseln auf einer Karte: deine, die deiner Freunde und die, die für dich hinterlassen wurden.',
    gone: 'Dieser Link führt nirgendwohin', goneHint: 'Die Kapsel oder die Person wurde vielleicht entfernt.',
    privacy: 'Datenschutz', terms: 'Bedingungen', iphone: 'für das iPhone', android: 'für Android',
    profile: 'auf Later',
  },
  es: {
    open: 'Abrir en Later', get: 'Consigue Later', noApp: '¿Aún sin Later?', by: 'de', opens: 'Se abre el',
    waitsHere: 'Espera a que la abran en su lugar', capsule: 'Una cápsula del tiempo',
    closed: 'Solo pueden abrirla las personas con quienes se compartió.', left: 'Dejada el',
    tagline: 'Deja una foto donde ocurrió. Ábrela después.',
    how: 'Later guarda tus momentos como cápsulas del tiempo en un mapa: las tuyas, las de tus amigos y las que te dejaron.',
    gone: 'Este enlace no lleva a ningún sitio', goneHint: 'Puede que la cápsula o la persona ya no estén.',
    privacy: 'Privacidad', terms: 'Condiciones', iphone: 'para iPhone', android: 'para Android',
    profile: 'en Later',
  },
  pl: {
    open: 'Otwórz w Later', get: 'Pobierz Later', noApp: 'Nie masz jeszcze Later?', by: 'od', opens: 'Otworzy się',
    waitsHere: 'Czeka na otwarcie w swoim miejscu', capsule: 'Kapsuła czasu',
    closed: 'Mogą ją otworzyć tylko osoby, którym ją udostępniono.', left: 'Zostawiona',
    tagline: 'Zostaw zdjęcie tam, gdzie to się stało. Otwórz je później.',
    how: 'Later przechowuje twoje chwile jako kapsuły czasu na mapie: twoje, twoich znajomych i te zostawione dla ciebie.',
    gone: 'Ten link prowadzi donikąd', goneHint: 'Kapsuła lub osoba mogły zostać usunięte.',
    privacy: 'Prywatność', terms: 'Regulamin', iphone: 'na iPhone’a', android: 'na Androida',
    profile: 'w Later',
  },
  ru: {
    open: 'Открыть в Later', get: 'Скачать Later', noApp: 'Ещё нет Later?', by: 'от', opens: 'Откроется',
    waitsHere: 'Ждёт, когда её откроют на месте', capsule: 'Капсула времени',
    closed: 'Открыть её могут только те, с кем ей поделились.', left: 'Оставлена',
    tagline: 'Оставь фото там, где это случилось. Открой его позже.',
    how: 'Later хранит ваши моменты как капсулы времени на карте: ваши, ваших друзей и оставленные для вас.',
    gone: 'Эта ссылка никуда не ведёт', goneHint: 'Возможно, капсулу или человека удалили.',
    privacy: 'Конфиденциальность', terms: 'Условия', iphone: 'для iPhone', android: 'для Android',
    profile: 'в Later',
  },
};

/** A word of the page: English in the page itself, the rest by its script. */
const w = (key, tag = 'span', cls = '') =>
  `<${tag}${cls ? ` class="${cls}"` : ''} data-w="${key}">${esc(WORDS.en[key])}</${tag}>`;

/** The card a messenger shows and the page's own middle, for [view]. */
function describe(view, origin) {
  const fallback = `${origin}/img/share.png`;
  if (view.kind === 'profile') {
    const p = view.profile;
    return {
      path: `/u/${encodeURIComponent(p.username)}`,
      app: `later://profile/${p.uid}`,
      title: `${p.name} (@${p.username}) on Later`,
      text: p.about || `Add ${p.name} on Later and leave time capsules together.`,
      image: p.photo ? `${origin}${p.photo}` : fallback,
      small: Boolean(p.photo),
      body:
        (p.photo
          ? `<img class="avatar" src="${esc(p.photo)}" alt="">`
          : `<div class="avatar letter">${esc(p.name.slice(0, 1).toUpperCase())}</div>`) +
        `<h1>${esc(p.name)}</h1>` +
        `<p class="muted">@${esc(p.username)} ${w('profile')}</p>` +
        (p.about ? `<p class="about">${esc(p.about)}</p>` : ''),
    };
  }
  if (view.kind === 'capsule') {
    const c = view.capsule;
    const app = `later://capsule/${c.id}`;
    const path = `/c/${c.id}`;
    const by = c.author ? `<p class="muted">${w('by')} ${esc(c.author)}</p>` : '';
    const wrapped = `<div class="wrap c-${c.color}"><img src="/img/pin_${c.color}.png" alt=""></div>`;
    if (c.state === 'open') {
      const where = [c.place, c.left ? day(c.left) : ''].filter(Boolean).join(' · ');
      return {
        path,
        app,
        title: c.title ? `${c.title} · a time capsule on Later` : 'A time capsule on Later',
        text: [c.author ? `Left by ${c.author}` : '', where].filter(Boolean).join(' · ') || 'Open it in Later.',
        image: fallback,
        small: false,
        body:
          wrapped +
          `<h1>${esc(c.title) || w('capsule')}</h1>${by}` +
          (c.place ? `<p class="place"><img src="/img/pin_${c.color}.png" alt="">${esc(c.place)}</p>` : '') +
          (c.left ? `<p class="muted small">${w('left')} <time datetime="${c.left.toISOString()}">${day(c.left)}</time></p>` : ''),
      };
    }
    if (c.state === 'waiting') {
      const when = c.openAt
        ? `${w('opens')} <time datetime="${c.openAt.toISOString()}">${day(c.openAt)}</time>`
        : w('waitsHere');
      return {
        path,
        app,
        title: c.title ? `${c.title} · a time capsule on Later` : 'A time capsule on Later',
        text:
          [c.author ? `Left by ${c.author}` : '', c.openAt ? `Opens on ${day(c.openAt)}` : 'Waits to be opened at its place']
            .filter(Boolean)
            .join(' · '),
        image: fallback,
        small: false,
        body: `${wrapped}<h1>${esc(c.title) || w('capsule')}</h1>${by}<p class="state">${when}</p>`,
      };
    }
    return {
      path,
      app,
      title: 'A time capsule on Later',
      text: 'Open it in Later.',
      image: fallback,
      small: false,
      body: `${wrapped}${w('capsule', 'h1')}${w('closed', 'p', 'muted')}`,
    };
  }
  if (view.kind === 'home') {
    return {
      path: '/',
      app: null,
      title: 'Later · time capsules on a map',
      text: WORDS.en.tagline,
      image: fallback,
      small: false,
      body: `<img class="logo" src="/img/logo.png" alt="Later"><h1>Later</h1>${w('tagline', 'p', 'lead')}${w('how', 'p', 'muted')}`,
    };
  }
  return {
    path: null,
    app: null,
    title: 'Later',
    text: WORDS.en.gone,
    image: fallback,
    small: false,
    body: `<img class="logo" src="/img/logo.png" alt="Later">${w('gone', 'h1')}${w('goneHint', 'p', 'muted')}`,
  };
}

/** The whole page for [view] (`{kind: profile|capsule|home|missing, ...}`). */
function render(view, origin) {
  const d = describe(view, origin);
  const url = d.path == null ? null : `${origin}${d.path}`;
  const open = d.app
    ? `<a class="btn" id="open" href="${esc(d.app)}">${w('open')}</a>`
    : '';
  return `<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>${esc(d.title)}</title>
<meta name="description" content="${esc(d.text)}">
<meta property="og:site_name" content="Later">
<meta property="og:type" content="${view.kind === 'profile' ? 'profile' : 'website'}">
<meta property="og:title" content="${esc(d.title)}">
<meta property="og:description" content="${esc(d.text)}">
<meta property="og:image" content="${esc(d.image)}">
${url ? `<meta property="og:url" content="${esc(url)}">\n<link rel="canonical" href="${esc(url)}">` : '<meta name="robots" content="noindex">'}
<meta name="twitter:card" content="${d.small ? 'summary' : 'summary_large_image'}">
<meta name="twitter:title" content="${esc(d.title)}">
<meta name="twitter:description" content="${esc(d.text)}">
<meta name="twitter:image" content="${esc(d.image)}">
${view.kind === 'home' ? '' : '<meta name="robots" content="noindex">'}
<meta name="theme-color" content="#56C92E">
<link rel="icon" type="image/png" href="/img/icon.png">
<link rel="stylesheet" href="/site.css">
</head>
<body>
<main class="card ${esc(view.kind)}">
${d.body}
<div class="actions">
${open}
<p class="get"><span class="muted">${view.kind === 'home' ? '' : w('noApp')}</span>
<a ${open ? 'class="link"' : 'class="btn"'} id="get" href="${DOWNLOAD}">${w('get')} <span id="for">${w('android')}</span></a></p>
</div>
</main>
<footer><a href="/">Later</a><a href="/privacy.html">${w('privacy')}</a><a href="/terms.html">${w('terms')}</a></footer>
<script>
(function () {
  var W = ${JSON.stringify(WORDS).replace(/</g, '\\u003c')};
  var lang = (navigator.language || 'en').slice(0, 2).toLowerCase();
  var words = W[lang];
  if (words) {
    document.documentElement.lang = lang;
    document.querySelectorAll('[data-w]').forEach(function (el) {
      var t = words[el.getAttribute('data-w')];
      if (t) el.textContent = t;
    });
  }
  // Days in the reader's own way of writing them.
  document.querySelectorAll('time').forEach(function (el) {
    var d = new Date(el.getAttribute('datetime'));
    if (!isNaN(d)) el.textContent = d.toLocaleDateString(navigator.language, { day: 'numeric', month: 'long', year: 'numeric' });
  });
  var ua = navigator.userAgent;
  var open = document.getElementById('open');
  var get = document.getElementById('get');
  if (/iPhone|iPad|iPod/.test(ua)) {
    // Not in the App Store yet: the page with the steps to install it.
    get.setAttribute('href', '/ios.html');
    document.getElementById('for').textContent = (words || W.en).iphone;
  } else if (/Android/.test(ua) && open) {
    // Chrome on Android opens an app only from an "intent" link.
    var app = open.getAttribute('href').replace('later://', '');
    open.setAttribute('href', 'intent://' + app + '#Intent;scheme=later;package=${PACKAGE};end');
  } else if (open && !/Mobi/.test(ua)) {
    // A computer has no Later to open.
    open.hidden = true;
    get.className = 'btn';
  }
  // A computer gets both builds from the same place.
  if (!/Mobi|Android|iPhone|iPad|iPod/.test(ua)) document.getElementById('for').hidden = true;
})();
</script>
</body>
</html>
`;
}

/** Answers a request for one of the pages. */
async function handle(services, req, res) {
  const origin = `https://${req.headers['x-forwarded-host'] || req.headers.host || 'later-da778.web.app'}`;
  const wanted = route(req.path, req.query);
  if (wanted && wanted.kind === 'photo') {
    await sendPhoto(services, wanted.ref, res);
    return;
  }
  let view = { kind: 'missing' };
  if (wanted && wanted.kind === 'home') {
    view = { kind: 'home' };
  } else if (wanted && wanted.kind === 'profile') {
    const profile = await loadProfile(services, wanted.ref);
    if (profile) view = { kind: 'profile', profile };
  } else if (wanted && wanted.kind === 'capsule') {
    const capsule = await loadCapsule(services, wanted.id);
    if (capsule) view = { kind: 'capsule', capsule };
  }
  // An old link, or a link by account id: on to the one address a page has.
  const d = describe(view, origin);
  const asked = req.path + (Object.keys(req.query || {}).length ? '?' : '');
  if (d.path && d.path !== '/' && asked !== d.path) {
    res.redirect(302, d.path);
    return;
  }
  res.status(view.kind === 'missing' ? 404 : 200);
  res.set('Content-Type', 'text/html; charset=utf-8');
  // Short: a capsule made private must stop showing soon.
  res.set('Cache-Control', view.kind === 'home' ? 'public, max-age=600, s-maxage=3600' : 'public, max-age=60, s-maxage=300');
  res.send(render(view, origin));
}

module.exports = { route, loadProfile, loadCapsule, describe, render, handle, WORDS, DOWNLOAD };
