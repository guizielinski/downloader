// servidor estático mínimo para a interface web do cobalt (web/build)
// só módulos nativos do node, sem dependências
import { appendFileSync, createReadStream, existsSync, statSync } from 'node:fs';
import { createServer } from 'node:http';
import { join } from 'node:path';

const TYPES = {
    '.html': 'text/html; charset=utf-8',
    '.js': 'text/javascript',
    '.mjs': 'text/javascript',
    '.css': 'text/css',
    '.json': 'application/json',
    '.webmanifest': 'application/manifest+json',
    '.png': 'image/png',
    '.webp': 'image/webp',
    '.svg': 'image/svg+xml',
    '.ico': 'image/x-icon',
    '.woff': 'font/woff',
    '.woff2': 'font/woff2',
    '.wasm': 'application/wasm',
    '.map': 'application/json',
    '.txt': 'text/plain; charset=utf-8',
};

const root = new URL('./web/build', import.meta.url).pathname;
const port = Number(process.env.WEB_PORT || 4173);

const send = (res, file) => {
    res.setHeader('Content-Type', TYPES[file.slice(file.lastIndexOf('.'))] || 'application/octet-stream');
    createReadStream(file).pipe(res);
};

createServer((req, res) => {
    // necessários para processamento local no navegador (SharedArrayBuffer)
    res.setHeader('Cross-Origin-Opener-Policy', 'same-origin');
    res.setHeader('Cross-Origin-Embedder-Policy', 'require-corp');

    // endpoint interno do probe de diagnóstico (POST -> /tmp/cobalt-probe-report.log)
    if (req.url.startsWith('/__report')) {
        let body = '';
        req.on('data', (c) => body += c);
        req.on('end', () => {
            if (body) {
                appendFileSync('/tmp/cobalt-probe-report.log', body + '\n');
            }
            res.statusCode = 204;
            res.end();
        });
        return;
    }

    let pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
    if (pathname === '/') pathname = '/index.html';

    const file = join(root, pathname);
    if (file.startsWith(root) && existsSync(file) && statSync(file).isFile()) {
        return send(res, file);
    }
    // fallback de SPA (adapter-static usa 404.html para rotas)
    return send(res, join(root, '404.html'));
}).listen(port, '127.0.0.1', () => {
    console.log(`cobalt web: http://localhost:${port}`);
});
