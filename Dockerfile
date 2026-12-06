FROM node:24-alpine AS base
ENV PNPM_HOME="/pnpm"
ENV PATH="$PNPM_HOME:$PATH"

FROM base AS build
WORKDIR /app
COPY . /app

RUN corepack enable
RUN apk add --no-cache python3 alpine-sdk

RUN --mount=type=cache,id=pnpm,target=/pnpm/store \
    pnpm install --prod --frozen-lockfile

RUN pnpm deploy --filter=@imput/cobalt-api --prod /prod/api

FROM base AS api
WORKDIR /app

COPY --from=build --chown=node:node /prod/api /app

# a api lê commit/branch/remote de .git em runtime, mas o contexto de build
# do render (e outros cis) não inclui a pasta .git — geramos um stub mínimo.
# RENDER_GIT_COMMIT é fornecido pelo render no build; fora dele, usa zeros.
RUN mkdir -p /app/.git/logs && \
    printf 'ref: refs/heads/main' > /app/.git/HEAD && \
    printf '0000000000000000000000000000000000000000 %s - ci\n' \
        "${RENDER_GIT_COMMIT:-0000000000000000000000000000000000000000}" \
        > /app/.git/logs/HEAD && \
    printf '[remote "origin"]\n\turl = https://github.com/guizielinski/downloader.git\n' \
        > /app/.git/config && \
    chown -R node:node /app/.git

USER node

EXPOSE 9000
CMD [ "node", "src/cobalt" ]
