// Static dev server for LIVE FIRE: node tools/serve.mjs [port] [--open]  (no caching, correct MIME types for ES modules)
//   --open   (used by PLAY.bat) if the port is taken, try the next ones, then open the game in the default browser
import http from 'node:http'; import fs from 'node:fs'; import path from 'node:path'; import url from 'node:url'; import { exec } from 'node:child_process';
const root = path.resolve(path.dirname(url.fileURLToPath(import.meta.url)), '..');
const args = process.argv.slice(2); const open = args.includes('--open');
let port = +args.find(a => /^\d+$/.test(a)) || +process.env.PORT || 8080;
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript', '.css': 'text/css', '.json': 'application/json',
  '.png': 'image/png', '.jpg': 'image/jpeg', '.jpeg': 'image/jpeg', '.webp': 'image/webp', '.svg': 'image/svg+xml', '.glb': 'model/gltf-binary',
  '.gltf': 'model/gltf+json', '.bin': 'application/octet-stream', '.hdr': 'application/octet-stream', '.env': 'application/octet-stream',
  '.ktx2': 'image/ktx2', '.wav': 'audio/wav', '.ogg': 'audio/ogg', '.mp3': 'audio/mpeg', '.txt': 'text/plain', '.ico': 'image/x-icon' };
const server = http.createServer((req, res) => {
  let p = decodeURIComponent(new URL(req.url, 'http://x').pathname); if (p.endsWith('/')) p += 'index.html';
  const f = path.join(root, p); if (!f.startsWith(root)) { res.writeHead(403); return res.end(); }
  fs.readFile(f, (err, data) => {
    if (err) { res.writeHead(404, { 'Content-Type': 'text/plain' }); return res.end('not found'); }
    res.writeHead(200, { 'Content-Type': MIME[path.extname(f).toLowerCase()] || 'application/octet-stream', 'Cache-Control': 'no-store', 'Access-Control-Allow-Origin': '*' });
    res.end(data);
  });
});
let tries = 0;
server.on('error', e => {
  if (open && e.code === 'EADDRINUSE' && ++tries < 20) { port++; return server.listen(port); }
  console.error('LIVE FIRE server could not start on port ' + port + ': ' + e.message); process.exit(1);
});
server.listen(port, () => {
  const link = 'http://localhost:' + port + '/';
  console.log('LIVE FIRE dev server on ' + link);
  if (open) {
    console.log('Opening the game in your browser. Keep this window open while you play; close it to stop the server.');
    const cmd = process.platform === 'win32' ? 'start "" "' + link + '"' : process.platform === 'darwin' ? 'open "' + link + '"' : 'xdg-open "' + link + '"';
    exec(cmd, err => { if (err) console.log('Open ' + link + ' in your browser.'); });
  }
});
