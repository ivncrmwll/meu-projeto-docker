# Atividade Docker + CI — Ivan Bentes Bulcão Cromwell Filho

**Aluno(a):** Ivan Bentes Bulcão Cromwell Filho
**Turma:** `[PREENCHER — ex.: Full Stack Noturno / Módulo 09]`
**Data:** `[PREENCHER]`
**Aplicação usada:** `docker/getting-started-app` — To-Do em Node.js

---

## 1. Como executar este projeto

```bash
git clone https://github.com/ivncrmwll/[PREENCHER-NOME-DO-REPO].git
cd [PREENCHER-NOME-DO-REPO]
cp .env.example .env
docker compose up -d --build
```

Acesse: <http://localhost:3000>

Para derrubar: `docker compose down` (mantém os dados) ou `docker compose down -v` (apaga os dados).

---

## 2. Imagem e Dockerfile multi-stage

**Estágios utilizados:**

- `builder` — instala `python3`, `make` e `g++` (necessários para compilar o módulo nativo `sqlite3`) e roda `npm ci --omit=dev`.
- `runtime` — estágio final, apenas com o runtime do Node, o `node_modules` já compilado e o código-fonte.

**Imagem base:** `node:20-alpine`
**Usuário de execução:** `node` (uid 1000, não-root)
**Tamanho final da imagem:** `[PREENCHER — o valor que aparecer em docker images]`

**Por que o multi-stage ajuda?**
Porque os compiladores (`g++`, `make`, `python3`) e o cache do npm ficam presos no estágio de build e nunca entram na imagem final — o resultado é uma imagem bem menor e com uma superfície de ataque reduzida, já que ferramentas de compilação não ficam disponíveis para quem eventualmente comprometer o container.

**Print 1 — build + `docker images`**

![Build e tamanho da imagem](docs/imagens/01-build-e-images.png)

**Print 2 — aplicação rodando com tarefas cadastradas**

![Aplicação rodando](docs/imagens/02-app-rodando.png)

---

## 3. Volumes e persistência

**Volume usado:** `todo-db` → montado em `/etc/todos` (caminho onde o SQLite grava o arquivo `todo.db`).

**Print 3 — SEM volume: dados perdidos ao recriar o container**

![Sem volume](docs/imagens/03-sem-volume-vazio.png)

**Print 4 — COM volume: dados preservados**

![Com volume](docs/imagens/04-com-volume-persistiu.png)

**Diferença entre `docker compose down` e `docker compose down -v`:**
O `down` remove containers e rede mas preserva os volumes nomeados (os dados sobrevivem); o `down -v` remove também esses volumes, apagando o banco de forma definitiva.

---

## 4. Rede

**Rede criada:** `todo-net` — criada na mão na Parte 3; no Compose ela é declarada explicitamente e recebe o prefixo do projeto (`todo-docker-ci_todo-net`)
**Serviços conectados:** `app` e `db`

**A porta do banco está exposta ao host?**
Não — o serviço `db` não declara nenhum `ports:`. O banco só é alcançável de dentro da rede `todo-net`, o que evita expor o MySQL à máquina e à rede local sem necessidade.

**Por que o app consegue chamar o host `mysql` / `db` sem saber o IP?**
Porque o Docker mantém um servidor DNS interno em cada rede definida pelo usuário, que resolve o nome do serviço (ou o `--network-alias`) para o IP atual do container automaticamente.

**Print 5 — `docker network inspect`**

![Network inspect](docs/imagens/05-network-inspect.png)

**Print 6 — dados dentro do MySQL (`select * from todo_items;`)**

![Select no MySQL](docs/imagens/06-select-mysql.png)

---

## 5. Docker Compose

**Serviços:** `app` (build a partir do Dockerfile local) e `db` (`mysql:8.0`)
**Rede:** `todo-net` · **Volume:** `todo-mysql-data` → `todo-docker-ci_todo-mysql-data`, montado em `/var/lib/mysql`
**Healthcheck em:** `db` (`mysqladmin ping`) · **`depends_on` com:** `condition: service_healthy`
**Variáveis sensíveis:** carregadas via `.env` (não versionado). Modelo em `.env.example`.

**Print 7 — `docker compose ps`**

![Compose ps](docs/imagens/07-compose-ps.png)

---

## 6. Integração Contínua (GitHub Actions)

**Arquivo do workflow:** `.github/workflows/ci.yml`
**Gatilhos:** `push` e `pull_request`

**O que o pipeline faz:**

1. Faz o checkout do código e cria o `.env` a partir do `.env.example`.
2. Valida o `compose.yaml` com `docker compose config`.
3. Builda a imagem da aplicação (`docker compose build app`).
4. Sobe a stack completa (`docker compose up -d`).
5. Aguarda a aplicação responder em `GET /items` (até 30 tentativas com 3s de intervalo).
6. Faz o smoke test: cria uma tarefa via `POST /items` e confere se ela aparece no `GET /items`.
7. Publica os logs em caso de falha e derruba a stack com `docker compose down -v`.

**Print 8 — execução verde ✅**

![Actions verde](docs/imagens/08-actions-verde.png)

---

## 7. Quebra proposital do CI

**O que eu quebrei:** `[PREENCHER — ex.: alterei o CMD do Dockerfile de "src/index.js" para "src/indexx.js"]`

**Erro que apareceu no log:** `[PREENCHER — cole a mensagem principal, ex.: Error: Cannot find module '/app/src/indexx.js']`

**Como o CI reagiu:** `[PREENCHER — ex.: o step "Aguardar a aplicação responder" falhou após 30 tentativas, porque o container do app subia e morria imediatamente; o step "Logs em caso de falha" mostrou o motivo]`

**Como eu corrigi:** `[PREENCHER — ex.: voltei o CMD para "src/index.js", commitei na mesma branch e o pipeline ficou verde]`

**Link do Pull Request:** `[PREENCHER — URL]`

**Print 9 — execução vermelha ❌ + log do erro**

![Actions vermelha](docs/imagens/09-actions-vermelha.png)

---

## 8. Dificuldades e aprendizados

`[PREENCHER — 3 a 5 linhas. Sugestões de tópicos reais que você vai encontrar:]`

- `A ordem das instruções no Dockerfile muda tudo: copiar o package.json antes do código faz o npm ci vir do cache em quase todo build.`
- `O sqlite3 é um módulo nativo e precisa de compilador no Alpine — foi aí que o multi-stage fez mais sentido, porque nada disso precisa existir na imagem final.`
- `Rodar como usuário não-root quebrou a escrita do banco até eu dar chown no /etc/todos.`
- `Sem o healthcheck no banco, o app subia antes do MySQL aceitar conexão e morria por timeout.`
- `[Complete com o que travou de verdade no seu caso]`

---

## 9. Checklist de autoavaliação

- [ ] Dockerfile multi-stage funcionando
- [ ] `.dockerignore` presente
- [ ] Container não roda como root
- [ ] Volume nomeado + persistência demonstrada
- [ ] Rede nomeada + banco não exposto ao host
- [ ] `compose.yaml` sobe tudo com um comando
- [ ] `.env` no `.gitignore` e `.env.example` versionado
- [ ] CI verde
- [ ] PR com CI vermelho documentado
- [ ] Todos os 9 prints no README
