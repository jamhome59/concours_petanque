// Serveur de production (DAT §1, §7) : Next.js + injection de l'IP client pour le contrôle d'accès.
import http from 'node:http';
import os from 'node:os';
import next from 'next';

const port = Number(process.env.PORT ?? 3000);
const app = next({ dev: false, dir: process.cwd(), port, hostname: '0.0.0.0' });
const handle = app.getRequestHandler();
await app.prepare();

const ipsLocales = Object.values(os.networkInterfaces())
  .flat()
  .filter((i) => i && i.family === 'IPv4' && !i.internal)
  .map((i) => i.address);

http
  .createServer((req, res) => {
    // L'IP réelle du socket est transmise à l'application ; toute valeur envoyée par le client est écrasée.
    req.headers['x-client-ip'] = req.socket.remoteAddress ?? '';
    delete req.headers['x-forwarded-for'];
    handle(req, res);
  })
  .listen(port, '0.0.0.0', () => {
    console.log('Concours de pétanque démarré.');
    console.log(`  Organisateur (ce PC) : http://localhost:${port}`);
    for (const ip of ipsLocales) console.log(`  Joueurs (Wi-Fi)      : http://${ip}:${port}`);
  });
