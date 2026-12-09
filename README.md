# SICAC — Sistema Integrado de Comitês para Avaliação Científica

Plataforma para avaliação às cegas de projetos submetidos por discentes (via Sigaa) em edições anuais de uma mostra/edital científico, do tipo SEMITI/SEMIC da UFMA (evento simultâneo em vários campi). Avaliadores (professores) recebem projetos atribuídos automaticamente dentro do mesmo comitê de avaliação e do mesmo campus de atuação, nunca veem quem são os autores/orientadores, e dão nota por critério configurável. Administradores gerenciam edições, critérios, atribuições e consolidação dos resultados.

Regras de negócio completas e o raciocínio por trás delas: [docs/modelagem-dados.md](docs/modelagem-dados.md) e [docs/plano-implementacao.md](docs/plano-implementacao.md). Para as 20 entidades do backend (o que cada uma guarda e como se relacionam) e pra entender onde mora a role do usuário (`Usuario.tipo` → claim do JWT → `SecurityConfig`), ver [backend/README.md](backend/README.md#entidades).

## Estrutura do repositório

```
projeto_lab_prog/
├── docker-compose.yml     # sobe banco + backend + frontend (ver "Passo a passo para rodar")
├── docs/                  # modelagem de dados, plano de implementação, dump do banco e relatório técnico em PDF
├── diagrams/              # diagrama de casos de uso e de classes (Mermaid)
├── backend/               # API Spring Boot (Java 21) — 20 entidades, auth JWT por role, serviços, controllers, testes
└── frontend/              # frontend React + TypeScript, integrado de verdade com a API
```

## Passo a passo para rodar

Duas formas de rodar: tudo via Docker Compose (mais simples) ou banco via Docker + backend/frontend nativos (mais rápido pra iterar, com hot-reload de verdade).

### Via Docker Compose completo

```bash
docker compose up -d --build
```

| Serviço | Container | URL |
|---|---|---|
| Banco (Postgres 16) | `sispac-postgres` | porta host **5433** |
| Backend (API) | `sispac-backend` | http://localhost:8080 |
| Frontend | `sispac-frontend` | http://localhost:5173 |

O backend builda em dois estágios (Maven + Java 21 → runtime JRE 21, ver [backend/Dockerfile](backend/Dockerfile)) e já sobe com o Flyway aplicando o schema e semeando o usuário admin. O frontend roda em modo dev dentro do container, com o código-fonte montado por bind mount — editar arquivos em `frontend/src` recarrega na hora, sem rebuild de imagem.

### Via banco no Docker + backend/frontend nativos

Alternativa pra quem já tem Java 21/Maven e Node instalados e quer o ciclo de dev mais rápido:

#### 1. Banco de dados (Docker)

Só o Postgres precisa de Docker:

```bash
docker compose up -d db
```

Sobe `sispac-postgres` na porta **5433** do host (evita colidir com um Postgres nativo já usando a 5432).

#### 2. Backend (Java 21 + Maven)

```bash
cd backend
mvn spring-boot:run
```

Espera aparecer `Tomcat started on port 8080` no log. O Flyway aplica o schema e semeia o usuário admin automaticamente — não precisa rodar nada manual no banco. Detalhes dos endpoints, serviços e testes: [backend/README.md](backend/README.md).

#### 3. Frontend (Node)

```bash
cd frontend
npm install
npm run dev
```

Abre em `http://localhost:5173`. Por padrão ele chama a API em `http://localhost:8080` (dá pra trocar com a variável `VITE_API_URL`). Detalhes das telas e das limitações herdadas do backend: [frontend/README.md](frontend/README.md).

### Para parar tudo

```bash
# Se estiver rodando via Docker Compose completo:
docker compose down         # mantém os dados do Postgres (down -v apaga)

# Se estiver rodando backend/frontend nativos, Ctrl+C nos dois terminais e depois:
docker compose stop db      # mantém os dados do Postgres
docker compose down -v      # ou isso, se quiser apagar os dados também
```

## Dump do banco de dados

[docs/dump-sicac.sql](docs/dump-sicac.sql) é um dump completo (schema + dados) gerado com `pg_dump` a partir do banco só com as migrations do Flyway aplicadas — ou seja, o mesmo estado que `docker compose up -d db` + Flyway produzem do zero (schema das 20 entidades + o único usuário seed, o admin). Pra restaurar num Postgres novo:

```bash
createdb -U <usuario> avaliacao
psql -U <usuario> -d avaliacao -f docs/dump-sicac.sql
```

Não é um dump com dados de demonstração (projetos, avaliadores, edições) — isso o próprio fluxo do sistema gera (cadastrar avaliador → vincular à edição → cadastrar projeto → sortear → avaliar), descrito na seção abaixo.

## Funcionalidades

228 testes automatizados cobrem o backend (`cd backend && mvn test`), e o ciclo completo abaixo foi validado de ponta a ponta contra a API real (não só camada por camada) — inclusive com dois avaliadores na mesma edição/comitê/campus, pra conferir sorteio e consolidação com mais de um parecer.

### Autenticação e troca de senha

Login por e-mail/senha, com um token JWT que carrega o perfil (`ADMIN` ou `AVALIADOR`) usado pelo backend pra liberar ou bloquear cada endpoint. Avaliador recém-cadastrado recebe uma senha padrão e é obrigado a trocá-la no primeiro acesso; pode trocar de novo quando quiser depois disso, pela barra lateral. Não existe link de ativação por e-mail nem confirmação de conta — é só usuário/senha desde o primeiro login.

### Cadastro de avaliadores

**É só manual, um por um** — o admin cadastra pela tela **Avaliadores** (ou `POST /api/admin/avaliadores`), já vinculando o avaliador a uma edição, o que fixa o **comitê** dele (vale pra todas as edições em que participar) e o **campus** em que atua *naquela* edição (pode mudar a cada edição). O cadastro gera uma senha padrão (`Trocar@123`, configurável em `app.auth.senha-padrao-avaliador`) e devolve ela na resposta — como não existe envio de e-mail de verdade ainda, quem cadastra precisa repassar a senha manualmente pro avaliador.

Não existe importação de avaliadores em lote por planilha nem por integração externa: o schema até reserva um tipo de lote pra isso (`ImportacaoLoteTipo.AVALIADORES_ARQUIVO`), mas nenhum controller ou serviço usa esse valor — é só um resquício modelado do plano original, nunca implementado.

### Cadastro de projetos (manual ou em lote)

Dois caminhos, lado a lado na mesma tela (**Projetos**):

- **Manual, um de cada vez** — formulário com título, conteúdo técnico, comitê, campus, instituição e autor/coautores/orientadores.
- **Em lote, por planilha CSV** — o admin sobe um arquivo de "aluno × trabalho", o sistema detecta as colunas existentes e deixa o admin escolher qual é qual (não existe um layout fixo vindo do Sigaa), depois agrupa as linhas por um identificador de trabalho e cria um projeto por grupo, com relatório de sucesso/erro/duplicado por item.

Os dois caminhos reaproveitam o mesmo resolvedor de comitê/campus/instituição por nome: se o nome digitado (ou vindo da planilha) já existe ou já tem um alias cadastrado, o sistema reaproveita o registro em vez de duplicar — não há uma taxonomia fixa pra escolher de uma lista.

### Edições e critérios

O admin cria a edição do ano (só uma pode estar ativa por vez), define o prazo de avaliação, o mínimo de avaliadores por projeto e os critérios de nota (cada um com peso próprio — a nota final é a média ponderada desses critérios).

### Atribuição de avaliadores

- **Automática (sorteio)**: sorteia avaliadores até o mínimo definido na edição, só entre quem é do mesmo comitê *e* do mesmo campus do projeto, sem conflito de interesse (quem orienta ou assina o projeto fica de fora) e respeitando o limite de carga de cada avaliador.
- **Manual**: o admin reatribui um avaliador específico a um projeto, com motivo registrado — útil para corrigir um sorteio ou cobrir a ausência de alguém.

### Avaliação às cegas

O avaliador só vê título, comitê e conteúdo técnico do projeto — nunca autor, orientador ou instituição. Pode salvar rascunho quantas vezes quiser; o envio só é aceito com todos os critérios preenchidos e dentro do prazo, e é definitivo (bloqueia edição posterior pelo próprio avaliador — só o admin pode reabrir, com motivo registrado).

### Consolidação

Nota final do projeto (calculada pelo servidor a partir das notas por critério — nunca aceita como entrada direta), divergência entre avaliadores e status do projeto (`SUBMETIDO` → `EM_AVALIACAO` → `AVALIADO`) atualizados automaticamente conforme os pareceres chegam.

### Auditoria

Toda ação relevante (cadastro, atribuição, reabertura de avaliação etc.) fica registrada em log, com quem fez, quando e em que entidade — consultável pelo admin.

## O que ficou de fora

Integração de verdade com a API do Sigaa (a importação por planilha CSV cobre o caso de uso de "aluno x trabalho em massa", mas puxar os dados direto do Sigaa via webhook/API ainda não existe) e envio de e-mail de verdade (hoje só loga no console). Por isso, no frontend, as telas de **Atribuições** e **Consolidação** continuam sendo formulários por ID em vez de listas navegáveis (o backend não expõe listagem desses dois recursos) — ver [frontend/README.md](frontend/README.md). Nada disso é simulado com mock: é exatamente o que a API de hoje sustenta.

## Usuários de teste

O Flyway roda `backend/src/main/resources/db/migration/V2__seed_admin.sql` uma única vez (migration versionada: se já rodou, não roda de novo), de propósito só com o essencial pro primeiro acesso existir — nada de projeto, edição ou avaliador fictício fingindo que já há dados reais:

```sql
INSERT INTO pessoa (id, nome, cpf, email) VALUES
    (1, 'Coordenação Geral', '00000000000', 'admin@instituicao.edu.br');

-- senha_hash gerado com BCrypt (custo 10) para "admin123"
INSERT INTO usuario (id, pessoa_id, senha_hash, tipo, status_ativacao, created_at, updated_at) VALUES
    (1, 1, '$2b$10$yD.8sUzARYVfU1CHfJ8fveNFPXiPYnBNUMzCkxZeQTmbzcmopPhpa', 'ADMIN', 'ATIVO', now(), now());
```

Cria uma `Pessoa` e um `Usuario` com `tipo = ADMIN` e `status_ativacao = ATIVO` já prontos pra logar, com a senha já em hash BCrypt pronta no SQL. As duas últimas linhas da migration (não mostradas acima) reajustam as sequences de `pessoa`/`usuario` pra não colidir com o próximo `id` gerado.

| Perfil | E-mail | Senha |
|---|---|---|
| Administrador | `admin@instituicao.edu.br` | `admin123` |

Não existe usuário avaliador por padrão — veja em "Cadastro de avaliadores", acima, como criar um. Esse seed é só para dev/teste local, não deve ser aplicado em produção.
