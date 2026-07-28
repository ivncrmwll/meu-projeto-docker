# =============================================================
# ESTÁGIO 1 — BUILD: instala e compila as dependências
# =============================================================
FROM node:20-alpine AS builder

# O pacote sqlite3 é um módulo NATIVO: no Alpine (musl) ele precisa
# ser compilado do zero. python3, make e g++ pesam ~200MB e ficam
# SOMENTE neste estágio — não vão para a imagem final.
RUN apk add --no-cache python3 make g++

WORKDIR /app

# Copia apenas os manifests ANTES do código-fonte.
# Assim o Docker reaproveita a camada do "npm ci" enquanto o
# package.json / package-lock.json não mudarem (cache de camadas).
COPY package.json package-lock.json ./

# --omit=dev deixa nodemon e outras devDependencies de fora
RUN npm ci --omit=dev


# =============================================================
# ESTÁGIO 2 — RUNTIME: imagem final, enxuta e sem compiladores
# =============================================================
FROM node:20-alpine AS runtime

ENV NODE_ENV=production

WORKDIR /app

# Traz do estágio anterior APENAS as dependências já compiladas
COPY --from=builder /app/node_modules ./node_modules

# E só então o código da aplicação
COPY package.json ./
COPY src ./src

# O SQLite grava em /etc/todos/todo.db. Como a aplicação roda como
# usuário não-root, esse diretório precisa pertencer ao usuário "node".
# O volume nomeado herda essa permissão na primeira montagem.
RUN mkdir -p /etc/todos && chown -R node:node /etc/todos

# A imagem oficial do Node já traz o usuário "node" (uid 1000).
# A partir daqui nada roda como root.
USER node

EXPOSE 3000

CMD ["node", "src/index.js"]
