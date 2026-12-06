#!/usr/bin/env bash
# inicia o cobalt: API na porta 9000 + interface web na porta 4173
# uso: ./start.sh   (depois abra http://localhost:4173 no navegador)
set -e
cd "$(dirname "$0")"

# node 24 local (o node 26 do sistema não compila o isolated-vm da API)
export PATH="$PWD/.tools/node24/bin:$PATH"

# --- API (backend, porta 9000) ---
if curl -s -o /dev/null --max-time 2 http://localhost:9000/; then
    echo "[ok] API já está rodando em http://localhost:9000"
else
    (cd api && pnpm start > /tmp/cobalt-api.log 2>&1 &)
    echo "[ok] API subindo em http://localhost:9000  (log: /tmp/cobalt-api.log)"
fi

# --- interface web (porta 4173) ---
if [ ! -f web/build/index.html ]; then
    echo "[!] web/build não existe. Rode uma vez:"
    echo "      cd web && pnpm build"
    exit 1
fi
if curl -s -o /dev/null --max-time 2 http://localhost:4173/; then
    echo "[ok] interface web já está rodando"
else
    (node serve-web.mjs > /tmp/cobalt-web.log 2>&1 &)
    sleep 1
    echo "[ok] interface web: http://localhost:4173  (log: /tmp/cobalt-web.log)"
fi

echo
echo "abra no navegador: http://localhost:4173"
