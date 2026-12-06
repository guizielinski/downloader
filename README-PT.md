# cobalt — downloader de vídeos (uso local)

Projeto: [imputnet/cobalt](https://github.com/imputnet/cobalt) (AGPL-3.0 API / CC-BY-NC-SA-4.0 web).
Baixe vídeos por link direto no navegador: **YouTube, TikTok, Instagram**, Twitter/X, Reddit,
Twitch, SoundCloud, Vimeo e vários outros.

## Como usar no dia a dia

```sh
cd ~/downloderr
./start.sh
```

Depois abra **http://localhost:4173**, cole o link do vídeo e clique em download.

- Interface web: `http://localhost:4173`
- API (backend): `http://localhost:9000`
- Logs: `/tmp/cobalt-api.log` e `/tmp/cobalt-web.log`
- Para parar: `pkill -f "src/cobalt"; pkill -f serve-web.mjs`

## Customizações locais no frontend (não estão no git upstream)

A interface foi customizada (arquivos modificados, não commitados):

- **100% traduzida pra pt-BR**: strings do locale `en` (`web/i18n/en/**`) substituídas
  por português — o app inteiro fica em pt-BR independente do idioma do navegador.
- **Páginas removidas**: `about`, `updates` e `donate` (rotas, componentes, i18n e
  entradas da sidebar). Ficaram: **baixar**, **remux** e **config**.
- **Disclaimer removido**: o "by continuing, you agree to terms and ethics of use"
  do rodapé da página inicial.
- **Tema estilo Claude** (`web/src/app.css`): creme quente `#F0EEE6` no claro /
  escuro quente `#1F1E1D`, acento terracota `#D97757` (toggles, foco, destaques),
  sidebar em tom mais escuro, fonte sans no lugar da mono.

Se um dia fizer `git pull` / trocar de branch, essas mudanças podem conflitar —
reaplique ou use `git stash`. Depois de qualquer mudança no frontend, rebuild:

```sh
cd ~/downloderr/web && WEB_DEFAULT_API=http://localhost:9000/ pnpm build
```

## IMPORTANTE: branch com o fix do YouTube (VISIONOS)

No fim de 2026 o YouTube passou a exigir PO token para a maioria dos vídeos em
clientes não autenticados — com o padrão (cliente IOS), quase todo download
retornava "file tunnel is empty" (túnel 200 com 0 bytes; só vídeos
super-cachedados tipo Rick Astley passavam).

O que foi feito aqui:
- commits do PR [imputnet/cobalt#1581](https://github.com/imputnet/cobalt/pull/1581):
  suporte ao cliente **VISIONOS** + erro HTTP 500 em stream vazio (em vez de 200 vazio).
- **youtubei.js 18.1.0** (necessário pro VISIONOS nativo).
- `api/.env` → `CUSTOM_INNERTUBE_CLIENT=VISIONOS` (arquivo local, não versionado).

Testado: 7/7 vídeos (musicas VEVO, vídeos normais e o que falhava) streamando
100% no navegador.

Se o YouTube voltar a bloquear (gato e rato eterno), alternativas na ordem:
1. trocar `CUSTOM_INNERTUBE_CLIENT` (ver lista em `api/src/core/env.js`);
2. rodar [yt-session-generator](https://github.com/imputnet/yt-session-generator)
   (Docker, porta 8080) e apontar `YOUTUBE_SESSION_SERVER=http://localhost:8080/`
   no `api/.env` — gera po_token anônimo via BotGuard, sem conta Google;
3. cookies em `COOKIE_PATH` (ver `docs/examples/cookies.example.json`).

## Remotes do git

- `origin` → **este repo** (guizielinski/downloader)
- `upstream` → imputnet/cobalt (projeto original)

## Deploy público (GitHub Pages + Render)

O GitHub Pages só hospeda arquivos estáticos — o frontend dá, mas a **API precisa
rodar numa máquina**. Setup usado aqui: frontend no Pages + API no Render (grátis,
via Docker).

### 1. API no Render (uma vez)

1. `render.com` → criar conta (login com GitHub)
2. **New + → Web Service** → conectar o repo `guizielinski/downloader`
3. Nome: `downloader-api` (define a URL), região mais próxima, runtime **Docker**
   (detecta o Dockerfile sozinho), instance type **Free**
4. Environment variables:
   - `API_URL` = `https://downloader-api.onrender.com/` (a URL pública do serviço)
   - `CUSTOM_INNERTUBE_CLIENT` = `VISIONOS` (fix do YouTube)
5. Create Web Service → aguardar o build

O plano Free "dorme" após 15 min sem uso; a primeira requisição depois disso
demora ~1 minuto pra acordar.

### 2. Liberar a variável da API no GitHub (uma vez)

Repo → **Settings → Secrets and variables → Actions → Variables tab →
New repository variable**:
- Name: `API_URL` — Value: `https://downloader-api.onrender.com/`

### 3. Ligar o GitHub Pages (uma vez)

Repo → **Settings → Pages → Source: GitHub Actions**.

### 4. Publicar

Push na `main` dispara o workflow `.github/workflows/pages.yml` (ou rode
manualmente em **Actions → deploy web to github pages → Run workflow**).

Site final: **https://guizielinski.github.io/downloader/**

### Avisos

- O primeiro run do workflow **vai falhar** até a variável `API_URL` existir (o
  build exige `WEB_DEFAULT_API`).
- Sem headers COOP/COEP no Pages, o processamento local (WebCodecs/libav) fica
  indisponível — os downloads caem pro processamento no servidor (a API do
  Render faz o remux com ffmpeg). Funciona igual, só muda onde processa.
- YouTube em IP de datacenter (Render) pode sofrer mais bloqueio que em casa;
  VISIONOS é a melhor configuração testada. Se piorar, veja as alternativas na
  seção do fix do YouTube.
- Qualquer mudança na URL da API (renomear o serviço no Render) exige atualizar
  a variável `API_URL` e rodar o workflow de novo.

## Primeira vez (já feito, fica aqui como referência)

1. Node 24 baixado em `.tools/node24/` — o Node 26 do sistema não compila o
   `isolated-vm` (dependência nativa da API). O `start.sh` já coloca ele no PATH.
2. Dependências instaladas com `pnpm install` (na raiz, workspace inteiro).
3. Config criada:
   - `api/.env` → `API_URL=http://localhost:9000/`
   - `web/.env` → `WEB_DEFAULT_API=http://localhost:9000/`
4. Build do frontend: `cd web && pnpm build` (gera `web/build/`).

## Atualizar

```sh
cd ~/downloderr
git fetch upstream pull/1581/head && git merge FETCH_HEAD
# (quando o PR for mergeado no upstream: git pull upstream main)
PATH="$PWD/.tools/node24/bin:$PATH" pnpm install
cd web && WEB_DEFAULT_API=http://localhost:9000/ pnpm build
```

## Observações

- Instagram: conteúdo público (reels/posts) funciona sem login; alguns conteúdos
  exigem cookies de sessão — veja `docs/examples/cookies.example.json` e a var
  `COOKIE_PATH` em `docs/api-env-variables.md`.
- Se algum vídeo do YouTube falhar com erro de autenticação, geralmente é
  bloqueio temporário do YouTube contra IPs residenciais; tentar de novo ou
  aguardar costuma resolver. Também há vars opcionais de sessão em
  `docs/api-env-variables.md` (`YOUTUBE_SESSION_SERVER` etc.).
- Isso é uma instância local/pessoal. Se um dia for expor na internet, siga
  `docs/protect-an-instance.md` (Turnstile/chaves de API).
- O download acontece assim: a API busca e processa o vídeo e o navegador
  recebe o arquivo pronto (ou processa localmente via WebCodecs/libav, quando
  disponível).
