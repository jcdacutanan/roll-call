#!/bin/sh
# Builds the installable web app into ./docs
set -e
sh build.sh
mkdir -p docs/lib docs/fonts docs/icons
cp lib/* docs/lib/
python3 - <<'PY'
import hashlib,json,re,pathlib
s=pathlib.Path('index.html').read_text()
s=re.sub(r'<meta name="claude:search"[^>]*>\n','<meta name="description" content="Take attendance on any phone, tablet or computer, then export it. For companies, schools, churches and clubs. Works offline.">\n',s)
s=re.sub(r'<link rel="stylesheet" href="https://fonts[^>]*>\n','<link rel="manifest" href="manifest.webmanifest">\n<link rel="icon" href="icons/192.png">\n<link rel="apple-touch-icon" href="icons/180.png">\n<meta name="theme-color" content="#1b3fc4">\n<meta name="apple-mobile-web-app-title" content="Roll call">\n<style>@font-face{font-family:"Schibsted Grotesk";src:url(fonts/schibsted.woff2) format("woff2");font-weight:400 900;font-display:swap}</style>\n',s)
s=s.replace('<claude-people></claude-people><claude-comment></claude-comment><claude-share></claude-share>','')
d=pathlib.Path('docs');(d/'index.html').write_text(s)
(d/'manifest.webmanifest').write_text(json.dumps({"id":"./","name":"Roll call attendance","short_name":"Roll call","description":"Take attendance, then export it.","start_url":"./","scope":"./","display":"standalone","background_color":"#1b3fc4","theme_color":"#1b3fc4","icons":[{"src":"icons/192.png","sizes":"192x192","type":"image/png"},{"src":"icons/512.png","sizes":"512x512","type":"image/png"},{"src":"icons/mask.png","sizes":"512x512","type":"image/png","purpose":"maskable"}]},indent=1))
(d/'.nojekyll').write_text('')
files=sorted(str(p.relative_to(d)) for p in d.rglob('*') if p.is_file() and p.name not in('sw.js','.nojekyll','LICENSES.txt','FONT-LICENSE.txt'))
v=hashlib.sha256(b''.join((d/f).read_bytes() for f in files)).hexdigest()[:10]
(d/'sw.js').write_text("""const V='roll-call-%s',F=%s;
self.addEventListener('install',e=>e.waitUntil(caches.open(V).then(c=>c.addAll(F.map(f=>new Request(f,{cache:'reload'}))))));
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(n=>n.startsWith('roll-call-')&&n!==V).map(n=>caches.delete(n)))).then(()=>self.clients.claim())));
self.addEventListener('message',e=>{if(e.data==='go')self.skipWaiting()});
self.addEventListener('fetch',e=>{const r=e.request;if(r.method!=='GET'||!r.url.startsWith(self.registration.scope))return;e.respondWith(caches.open(V).then(c=>c.match(r.mode==='navigate'?'./':r,{ignoreSearch:true})).then(m=>m||fetch(r)))});
"""%(v,json.dumps(['./']+[f for f in files if f!='index.html'])))
PY
