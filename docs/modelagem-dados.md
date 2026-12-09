# Modelagem de Dados — SICAC

Stack: Java 21 + Spring Boot (JPA/Hibernate + PostgreSQL 16, migrations via Flyway — 10 migrations, `V1` a `V10`).

> Este documento foi revisado para refletir o schema **de verdade implementado**, não o plano original de projeto.
> Duas decisões do plano inicial mudaram ao longo da implementação:
> - **Avaliadores** não chegam por arquivo importado: o admin cadastra um por um (`POST /api/admin/avaliadores`), já com uma senha padrão e `precisaTrocarSenha=true` — sem link de ativação por e-mail.
> - **Projetos** não chegam por um JSON exportado do Sigaa (essa integração não existe): podem ser cadastrados manualmente, um de cada vez, **ou** importados em lote a partir de uma planilha CSV de "aluno x trabalho" cujas colunas o admin mapeia na hora (não existe formato fixo vindo do Sigaa) — ver `ImportacaoProjetoService` e `ImportacaoLoteTipo.PROJETOS_ARQUIVO`.
>
> Também nasceu no meio do caminho o conceito de **Comitê** e **Campus** (substituindo "área de conhecimento"), porque o evento acontece simultaneamente em vários campi da mesma instituição e um avaliador só avalia projetos do seu próprio comitê *e* do seu próprio campus.

## Diagrama entidade-relacionamento

```mermaid
erDiagram
    INSTITUICAO o|--o{ PESSOA : possui
    PESSOA ||--o| USUARIO : "tem login"
    USUARIO }o--o| COMITE : "pertence a (fixo)"
    USUARIO ||--o{ EDICAO_AVALIADOR : "participa em"
    EDICAO ||--o{ EDICAO_AVALIADOR : habilita
    EDICAO_AVALIADOR }o--o| CAMPUS : "atua em (por edição)"
    USUARIO ||--o{ ATRIBUICAO : "avalia como"
    USUARIO o|--o{ LOG_AUDITORIA : realiza

    EDICAO ||--o{ CRITERIO : define
    EDICAO ||--o{ PROJETO : contem
    EDICAO ||--o{ IMPORTACAO_LOTE : recebe

    COMITE o|--o{ PROJETO : classifica
    CAMPUS o|--o{ PROJETO : origina
    COMITE_ALIAS }o--o| COMITE : resolve_para
    CAMPUS_ALIAS }o--o| CAMPUS : resolve_para

    PROJETO ||--o{ PROJETO_DISCENTE : envolve
    PROJETO ||--o{ PROJETO_ORIENTADOR : orientado_por
    PROJETO_DISCENTE }o--|| PESSOA : referencia
    PROJETO_ORIENTADOR }o--|| PESSOA : referencia

    PROJETO ||--o{ ATRIBUICAO : recebe
    ATRIBUICAO ||--o| AVALIACAO : gera
    AVALIACAO ||--o{ AVALIACAO_NOTA : contem
    CRITERIO ||--o{ AVALIACAO_NOTA : pontua

    IMPORTACAO_LOTE ||--o{ IMPORTACAO_ITEM : contem
    INTEGRACAO_CREDENCIAL o|--o{ IMPORTACAO_LOTE : autentica
```

## Entidades de domínio

### Instituicao
| campo | tipo | obs |
|---|---|---|
| id | PK | |
| nome | string, unique (case-insensitive) | |
| sigla | string | |

### Pessoa
Identidade única de qualquer indivíduo referenciado no sistema (avaliador, orientador, discente, admin). Existir separada de `Usuario` é o que permite (a) checar conflito de interesse mesmo para gente sem login, e (b) casar registros repetidos vindos do cadastro manual ou de uma importação (mesmo orientador aparece em vários projetos importados da mesma planilha).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| nome | string | |
| cpf | string, unique, nullable | chave de deduplicação — é a **única** usada hoje (`ProjetoService.buscarOuCriarPessoa`); sem CPF na origem, uma pessoa com o mesmo nome em cadastros/linhas diferentes gera registros duplicados (limitação conhecida, não corrigida) |
| matricula | string, nullable | |
| siape | string, nullable | |
| email | string, unique (`V5`) | |
| instituicao_id | FK Instituicao | dado cadastral, não usado em conflito de interesse |

### Usuario
Credenciais de login. 1:1 com `Pessoa`. Só existe para quem acessa o sistema (Admin e Avaliador).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| pessoa_id | FK Pessoa, unique | |
| senha_hash | string | já vem preenchido no cadastro (senha padrão configurável, `app.auth.senha-padrao-avaliador`) |
| tipo | enum: ADMIN, AVALIADOR | |
| status_ativacao | enum: PENDENTE_ATIVACAO, ATIVO, INATIVO | **não** bloqueia o login (qualquer status diferente de INATIVO consegue logar); avaliador nasce `PENDENTE_ATIVACAO` e vira `ATIVO` quando é vinculado a uma edição pela primeira vez (`EdicaoAvaliadorService.vincular` — ponto em que comitê/campus ficam definidos); `INATIVO` é reservado pra remoção lógica |
| precisa_trocar_senha | boolean, default false (`V9`) | força a troca de senha no próximo acesso; limpo quando o usuário troca a senha |
| comite_id | FK Comite, nullable | comitê do avaliador — **fixo**, vale em todas as edições em que participar; `CHECK chk_usuario_avaliador_comite` exige preenchido se `tipo=AVALIADOR` e `status_ativacao=ATIVO` |
| created_at / updated_at | timestamp | |

As colunas `token_ativacao`/`token_ativacao_expira_em` do plano original (link de ativação por e-mail) **foram removidas** na `V9` — não existe mais esse fluxo.

### Comite
Substitui o antigo "área de conhecimento". Cada projeto responde a exatamente um comitê; cada avaliador pertence a exatamente um comitê (FK direta em `Usuario`, não mais tabela de junção).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| nome | string, unique (case-insensitive) | |
| sigla | string, nullable | |

### ComiteAlias
Mapeia um texto cru vindo de fora (ex.: planilha de importação) para um `Comite` real.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| texto_origem | string, unique | |
| comite_id | FK Comite, nullable | nulo até um admin mapear a primeira ocorrência |

### Campus
O local físico do evento (ex.: "Campus Bacanga"), separado de `Instituicao` porque o mesmo evento acontece em vários campi da mesma instituição.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| nome | string, unique (case-insensitive) | |
| sigla | string, nullable | |

### CampusAlias
Mesmo papel do `ComiteAlias`, para strings cruas de campus vindas de importação.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| texto_origem | string, unique | |
| campus_id | FK Campus, nullable | |

### EdicaoAvaliador
Participação do avaliador **numa edição específica**: se está ativo nesta edição, com que limite de carga próprio e em que campus atua. Diferente do comitê (fixo em `Usuario`), o campus pode mudar de uma edição para outra — por isso mora aqui, não em `Usuario`.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| edicao_id | FK Edicao | |
| avaliador_id | FK Usuario | |
| status | enum: ATIVO, INATIVO | vincular a uma nova edição libera (INATIVO) qualquer outra em que o avaliador estivesse ativo |
| limite_max_projetos | int, nullable | override do limite global da edição, se precisar |
| campus_id | FK Campus, nullable | obrigatório se `status=ATIVO` — `CHECK chk_edicao_avaliador_ativo_campus` |
| importado_de | FK ImportacaoLote, nullable | rastreabilidade (hoje sem uso real — não há importação de avaliadores) |

Unique `(edicao_id, avaliador_id)`. O pool elegível para sorteio é sempre `EdicaoAvaliador` com `status=ATIVO` na edição ativa, filtrado por `Usuario.comite_id` **e** `EdicaoAvaliador.campus_id` iguais aos do projeto.

### Edicao
Só uma pode estar `ATIVA` por vez (validado em serviço). Remoção é lógica (`ativo`, `V8`).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| nome | string | ex: "Mostra Científica 2026" |
| ano | int | |
| status | enum: PLANEJADA, ATIVA, ENCERRADA | |
| data_abertura / data_fechamento | timestamp | prazo de avaliação |
| min_avaliadores_por_projeto | int, default 3 | |
| limite_max_projetos_por_avaliador | int, nullable | default por edição; pode ser sobrescrito em `EdicaoAvaliador` |
| limite_divergencia_notas | decimal | threshold para sinalizar divergência |
| escala_nota_min / escala_nota_max | decimal, default 0/10 | |
| ativo | boolean, default true (`V8`) | remoção lógica |

### Criterio
Configurável por edição. Remoção é lógica (`ativo`, `V8`).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| edicao_id | FK Edicao | |
| nome | string | ex: clareza, rigor metodológico, relevância |
| peso | decimal | |
| ordem | int | |
| ativo | boolean, default true (`V8`) | remoção lógica |

### Projeto
Remoção é lógica (`ativo`, `V8`).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| edicao_id | FK Edicao | |
| sigaa_id | string, unique por edição | identificador externo; gerado automaticamente no cadastro/importação se não vier nenhum |
| titulo | string | visível ao avaliador |
| conteudo_tecnico | text | visível ao avaliador |
| comite_id | FK Comite, nullable | resolvido por nome via `CatalogoService` (alias ou criação) |
| campus_id | FK Campus, nullable | idem, via `CatalogoService` |
| instituicao_id | FK Instituicao, nullable | **oculto** ao avaliador |
| status | enum: SUBMETIDO, EM_AVALIACAO, AVALIADO | derivado |
| importado_de | FK ImportacaoLote, nullable | preenchido quando veio da importação por planilha; nulo no cadastro manual |
| ativo | boolean, default true (`V8`) | remoção lógica |

### ProjetoDiscente / ProjetoOrientador (N:N)
Ligam `Projeto` a `Pessoa` com papel. Nunca expostos ao avaliador — usados só pelo admin e pelo motor de conflito de interesse.

| campo | tipo |
|---|---|
| projeto_id | FK Projeto |
| pessoa_id | FK Pessoa |
| papel (só em ProjetoDiscente) | enum: AUTOR, COAUTOR |

- Um projeto tem **exatamente um** `AUTOR` e pode ter quantos `COAUTOR` forem necessários — garantido por índice único parcial (`uk_projeto_discente_um_autor`, `WHERE papel = 'AUTOR'`).
- Um projeto pode ter **mais de um** `ProjetoOrientador` — sem limite, é N:N puro.
- O conflito de interesse (sorteio automático e reatribuição manual) bloqueia a combinação orientador/coautor↔projeto específico, não a pessoa como um todo — a mesma pessoa pode orientar o Projeto A e avaliar o Projeto B.

### Atribuicao
Vínculo avaliador↔projeto. Unicidade `(projeto_id, avaliador_id)` **entre as ATIVA** (`uk_atribuicao_ativa`, índice parcial). Um mesmo avaliador pode ter `Atribuicao` ativa em vários projetos ao mesmo tempo — o teto é o `limite_max_projetos_por_avaliador`/`EdicaoAvaliador.limite_max_projetos`, não um limite fixo de "um projeto por avaliador".

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| projeto_id | FK Projeto | |
| avaliador_id | FK Usuario | |
| status | enum: ATIVA, CANCELADA | reatribuição cancela a antiga e cria nova |
| origem | enum: AUTOMATICA, MANUAL | |
| motivo | text, nullable | obrigatório quando origem = MANUAL |
| criado_por | FK Usuario, nullable | admin quando manual; null quando automática |
| created_at | timestamp | |

### Avaliacao
1:1 com `Atribuicao`.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| atribuicao_id | FK Atribuicao, unique | |
| status | enum: RASCUNHO, ENVIADA | |
| nota_final | decimal, nullable | calculada pelo servidor a partir de `AvaliacaoNota × Criterio.peso`; nunca aceita como input direto |
| data_envio | timestamp, nullable | |
| reaberta_em | timestamp, nullable | |
| reaberta_por | FK Usuario, nullable | só admin |
| motivo_reabertura | text, nullable | obrigatório quando reaberta |

`Avaliacao.nota_final` é a nota do parecer **individual** de um avaliador. A nota **do projeto** (consolidação) é calculada à parte, em serviço, como a média aritmética das `Avaliacao.nota_final` de todos os avaliadores atribuídos que já enviaram — não existe coluna `Projeto.nota_final` persistida, pra uma reabertura de avaliação nunca deixar um valor salvo desatualizado.

### AvaliacaoNota
| campo | tipo | obs |
|---|---|---|
| id | PK | |
| avaliacao_id | FK Avaliacao | |
| criterio_id | FK Criterio | |
| nota | decimal | validada contra a escala da edição |

Unique `(avaliacao_id, criterio_id)`.

### LogAuditoria
| campo | tipo |
|---|---|
| id | PK |
| usuario_id | FK Usuario, nullable (ação automática do sistema) |
| acao | string/enum |
| entidade | string |
| entidade_id | bigint |
| detalhes | json/text |
| data_hora | timestamp |

## Entidades de integração/importação

### IntegracaoCredencial
Credencial de serviço (API key) para uma eventual integração máquina-a-máquina — **reservada para quando existir** uma integração direta com o Sigaa (webhook/API); hoje nenhum controller usa esta entidade, porque a importação implementada é por upload manual de planilha, que usa a sessão normal do admin.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| nome | string | ex: "Sigaa - Mostra Científica" |
| chave_hash | string | nunca armazenar em texto puro |
| ativo | boolean | |
| criado_em / ultimo_uso_em | timestamp | |

### ImportacaoLote
Registro de cada lote de importação. Hoje usado de verdade só para o tipo `PROJETOS_ARQUIVO` (planilha CSV de projetos); `AVALIADORES_ARQUIVO` e `PROJETOS_SIGAA` continuam só modelados, sem nenhum controller que os use (não existe importação de avaliadores por arquivo, nem integração direta com o Sigaa).

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| tipo | enum: PROJETOS_SIGAA, PROJETOS_ARQUIVO, AVALIADORES_ARQUIVO | só `PROJETOS_ARQUIVO` tem uso real hoje |
| edicao_id | FK Edicao | |
| origem | enum: WEBHOOK, UPLOAD_MANUAL | sempre `UPLOAD_MANUAL` na prática atual |
| payload_bruto_ref | string, nullable | campo do plano original (referência a arquivo em object storage) — não usado pelo fluxo atual |
| status | enum: RECEBIDO, PROCESSANDO, CONCLUIDO, CONCLUIDO_COM_ERROS, FALHOU | |
| total_itens / total_sucesso / total_erro | int | |
| iniciado_em / concluido_em | timestamp | |
| usuario_id | FK Usuario, nullable | quem fez o upload |
| credencial_id | FK IntegracaoCredencial, nullable | sem uso real hoje (nenhuma importação passa por credencial de integração) |
| nome_arquivo | string, nullable (`V10`) | nome do CSV enviado |
| conteudo_arquivo | text, nullable (`V10`) | conteúdo bruto do CSV, guardado entre o preview e a confirmação do mapeamento de colunas — arquivo pequeno (planilha de texto), sem necessidade de object storage externo |

### ImportacaoItem
Resultado por trabalho/projeto dentro do lote — essencial para o admin ver *quais* linhas falharam e por quê, sem o lote inteiro ser tudo-ou-nada.

| campo | tipo | obs |
|---|---|---|
| id | PK | |
| lote_id | FK ImportacaoLote | |
| referencia_externa | string | o valor da coluna-chave de agrupamento daquele trabalho |
| status | enum: SUCESSO, ERRO, IGNORADO_DUPLICADO, PENDENTE_MAPEAMENTO | `ERRO` cobre tanto linha sem chave de agrupamento quanto falha de validação |
| mensagem_erro | text, nullable | |
| entidade_resultante_id | bigint, nullable | id do `Projeto` criado |

## Mapeamento regra → schema

- **Avaliador só vê projetos atribuídos**: query sempre filtrada por `Atribuicao.avaliador_id = usuário logado`.
- **Avaliação cega**: projeção/DTO separada por perfil — endpoint do avaliador nunca faz join com `ProjetoDiscente`/`ProjetoOrientador`/`Instituicao`.
- **Conflito de interesse**: avaliador excluído do pool se `Pessoa.id` dele aparecer em `ProjetoOrientador` (é o orientador) **ou** em `ProjetoDiscente` (é autor/coautor) do projeto.
- **Elegibilidade por comitê e campus**: pool do sorteio (automático e reatribuição manual) é sempre `Usuario.comite_id = Projeto.comite_id` **e** `EdicaoAvaliador.campus_id = Projeto.campus_id`, com `EdicaoAvaliador.status=ATIVO` na edição do projeto.
- **Edição única ativa**: validação de serviço antes de marcar `Edicao` como ATIVA.
- **Nota final calculada**: recalculada no servidor a partir de `AvaliacaoNota × Criterio.peso`; nunca aceita como input direto.
- **Projeto "avaliado"**: status derivado — todas as `Atribuicao` ATIVAS do projeto têm `Avaliacao.status = ENVIADA`.
- **Um autor, N coautores, N orientadores**: `uk_projeto_discente_um_autor` garante no máximo um `AUTOR` por projeto; `COAUTOR` e `ProjetoOrientador` são N:N sem limite superior.
- **Cadastro manual de projeto**: `ProjetoService` recusa edição encerrada e `sigaa_id` duplicado na mesma edição (gera um próprio se não vier nenhum); resolve comitê/campus/instituição pelo nome via `CatalogoService`, e a pessoa do autor por CPF via `buscarOuCriarPessoa` — mesmo método usado pela importação.
- **Importação de projetos por planilha**: `ImportacaoProjetoService` agrupa as linhas do CSV pela coluna-chave escolhida pelo admin (um grupo = um `Projeto`, primeira linha = `AUTOR`, demais = `COAUTOR` por padrão); grava um `ImportacaoItem` por grupo. Dedup de pessoa só por CPF — sem CPF na origem, mesmo nome gera `Pessoa` duplicada (limitação conhecida).
- **Senha padrão e troca obrigatória**: `Usuario.senha_hash` já nasce preenchido no cadastro; `precisa_trocar_senha=true` força a troca no primeiro acesso, via `AuthService.trocarSenha`.
- **Ativação do avaliador**: `status_ativacao` nasce `PENDENTE_ATIVACAO` no cadastro e vira `ATIVO` em `EdicaoAvaliadorService.vincular`, junto com a definição do comitê/campus — não depende de troca de senha nem de login.
- **Remoção lógica**: `Edicao.ativo`, `Criterio.ativo`, `Projeto.ativo` (`V8`) e `Usuario.status_ativacao=INATIVO`/`EdicaoAvaliador.status=INATIVO` (reaproveitados, sem coluna nova) — "remover" nunca apaga a linha.
- **Comitê/campus de todo avaliador ativo**: `CHECK chk_usuario_avaliador_comite` e `CHECK chk_edicao_avaliador_ativo_campus` — um avaliador não fica silenciosamente inelegível por falta desses campos; o banco rejeita.
