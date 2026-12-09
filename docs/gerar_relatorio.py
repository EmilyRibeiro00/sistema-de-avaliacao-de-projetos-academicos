# -*- coding: utf-8 -*-
"""Gera docs/relatorio-sistema-sispac.pdf a partir do estado atual do sistema (backend + frontend)."""

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak,
    ListFlowable, ListItem, HRFlowable,
)
from reportlab.lib.enums import TA_CENTER

OUT = "relatorio-sistema-sicac.pdf"

styles = getSampleStyleSheet()

NAVY = colors.HexColor("#173267")
BLUE = colors.HexColor("#2563eb")
MUTED = colors.HexColor("#5b6472")
LINE = colors.HexColor("#d9dee7")
SOFT = colors.HexColor("#f4f6fa")

styles.add(ParagraphStyle("CoverTitle", fontName="Helvetica-Bold", fontSize=26, leading=32,
                          textColor=NAVY, alignment=TA_CENTER, spaceAfter=10))
styles.add(ParagraphStyle("CoverSubtitle", fontName="Helvetica", fontSize=13, leading=18,
                          textColor=MUTED, alignment=TA_CENTER, spaceAfter=4))
styles.add(ParagraphStyle("CoverMeta", fontName="Helvetica", fontSize=10, leading=14,
                          textColor=MUTED, alignment=TA_CENTER))
styles.add(ParagraphStyle("H1", fontName="Helvetica-Bold", fontSize=16, leading=20,
                          textColor=NAVY, spaceBefore=14, spaceAfter=8))
styles.add(ParagraphStyle("H2", fontName="Helvetica-Bold", fontSize=12.5, leading=16,
                          textColor=BLUE, spaceBefore=10, spaceAfter=6))
styles.add(ParagraphStyle("Body", fontName="Helvetica", fontSize=9.5, leading=14,
                          textColor=colors.HexColor("#1f2430"), spaceAfter=6, alignment=4))
styles.add(ParagraphStyle("BodySmall", fontName="Helvetica", fontSize=8.7, leading=12.5,
                          textColor=MUTED, spaceAfter=4))
styles.add(ParagraphStyle("CodeBlock", fontName="Courier", fontSize=8.3, leading=11.5,
                          textColor=colors.HexColor("#173267")))
styles.add(ParagraphStyle("TableCell", fontName="Helvetica", fontSize=8.3, leading=11.5,
                          textColor=colors.HexColor("#1f2430")))
styles.add(ParagraphStyle("TableCellMono", fontName="Courier", fontSize=7.8, leading=11,
                          textColor=NAVY))
styles.add(ParagraphStyle("TableHead", fontName="Helvetica-Bold", fontSize=8.3, leading=11.5,
                          textColor=colors.white))

def P(text, style="Body"):
    return Paragraph(text, styles[style])

def h1(text):
    return P(text, "H1")

def h2(text):
    return P(text, "H2")

def rule():
    return HRFlowable(width="100%", thickness=0.6, color=LINE, spaceBefore=2, spaceAfter=10)

def bullets(items, style="Body"):
    return ListFlowable(
        [ListItem(P(i, style), spaceAfter=4) for i in items],
        bulletType="bullet", start="•", leftIndent=14, bulletFontSize=7,
    )

def table(head, rows, col_widths, head_bg=NAVY, mono_cols=None):
    mono_cols = mono_cols or set()
    data = [[Paragraph(h, styles["TableHead"]) for h in head]]
    for row in rows:
        data.append([
            Paragraph(cell, styles["TableCellMono"] if i in mono_cols else styles["TableCell"])
            for i, cell in enumerate(row)
        ])
    t = Table(data, colWidths=col_widths, repeatRows=1)
    t.setStyle(TableStyle([
        ("BACKGROUND", (0, 0), (-1, 0), head_bg),
        ("ROWBACKGROUNDS", (0, 1), (-1, -1), [colors.white, SOFT]),
        ("GRID", (0, 0), (-1, -1), 0.4, LINE),
        ("VALIGN", (0, 0), (-1, -1), "TOP"),
        ("TOPPADDING", (0, 0), (-1, -1), 5),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
        ("LEFTPADDING", (0, 0), (-1, -1), 6),
        ("RIGHTPADDING", (0, 0), (-1, -1), 6),
    ]))
    return t

doc = SimpleDocTemplate(
    OUT, pagesize=A4,
    topMargin=1.6 * cm, bottomMargin=1.6 * cm, leftMargin=1.8 * cm, rightMargin=1.8 * cm,
    title="Relatorio do Sistema - SICAC",
)

story = []

# ---------- Capa ----------
story.append(Spacer(1, 5 * cm))
story.append(P("SICAC", "CoverTitle"))
story.append(P("Sistema Integrado de Comitês para Avaliação Científica", "CoverSubtitle"))
story.append(Spacer(1, 0.6 * cm))
story.append(P("Relatório técnico do sistema — backend e frontend", "CoverSubtitle"))
story.append(Spacer(1, 2 * cm))
story.append(P("Gerado em 2026-12-09", "CoverMeta"))
story.append(P("Repositório: projeto_lab_prog — módulos backend/ e frontend/", "CoverMeta"))
story.append(PageBreak())

# ---------- 1. Visão geral ----------
story.append(h1("1. Visão geral"))
story.append(rule())
story.append(P(
    "O SICAC organiza a avaliação às cegas de projetos submetidos por discentes (via Sigaa) em edições "
    "anuais de uma mostra/edital científico, do tipo SEMITI/SEMIC da UFMA — evento que acontece "
    "simultaneamente em vários campi. Avaliadores (professores) recebem projetos atribuídos "
    "automaticamente dentro do mesmo comitê de avaliação <i>e</i> do mesmo campus de atuação, nunca veem "
    "quem são os autores ou orientadores, e dão nota por critério configurável. Administradores gerenciam "
    "edições, critérios, atribuições e a consolidação dos resultados."
))
story.append(P(
    "O sistema é dividido em dois módulos independentes neste repositório: um backend em Spring Boot "
    "(Java 21) que expõe a API REST, e um frontend em React + TypeScript que consome essa API. Não há "
    "mais dados simulados (\"mock\") em nenhuma das duas pontas — cada tela do frontend chama o endpoint "
    "real correspondente."
))

story.append(h2("1.1 Arquitetura e stack"))
story.append(table(
    ["Camada", "Tecnologia", "Observações"],
    [
        ["Backend", "Java 21, Spring Boot 3.3.4, Spring Security 6, Spring Data JPA",
         "Auth por JWT, autorização por role via SecurityFilterChain"],
        ["Banco de dados", "PostgreSQL 16 + Flyway",
         "10 migrations versionadas (schema, seed, evolução de comitê/campus, senha padrão e importação "
         "por planilha)"],
        ["Testes (backend)", "JUnit 5, Mockito, AssertJ, H2 (perfil de teste), MockMvc",
         "228 testes — serviço, repository e controller"],
        ["Frontend", "React 19, TypeScript, Vite, React Router, TanStack Query",
         "CSS próprio (sem biblioteca de componentes), sem dados mock"],
        ["Orquestração", "Docker Compose (Postgres + backend + frontend) + Maven/npm nativos",
         "backend/Dockerfile (build multi-stage Maven) valida o stack completo via "
         "docker compose up --build"],
    ],
    [3.3 * cm, 7.3 * cm, 6.4 * cm],
))

story.append(h2("1.2 Estrutura do repositório"))
story.append(P(
    "<font face='Courier' size='8.3'>"
    "projeto_lab_prog/<br/>"
    "|-- docker-compose.yml&nbsp;&nbsp;&nbsp;# sobe banco (+ backend/frontend)<br/>"
    "|-- docs/&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;# modelagem, plano de implementação, dump do banco e relatório em PDF<br/>"
    "|-- diagrams/&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;# diagramas de casos de uso e classes<br/>"
    "|-- backend/&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;# API Spring Boot — 20 entidades, serviços, controllers, testes<br/>"
    "`-- frontend/&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;&nbsp;# React + TypeScript, integrado de verdade com a API"
    "</font>", "Body"
))

# ---------- 2. Modelo de dados ----------
story.append(PageBreak())
story.append(h1("2. Modelo de dados — 20 entidades"))
story.append(rule())
story.append(P(
    "As entidades (<font face='Courier'>backend/.../entity/</font>) estão organizadas em cinco grupos. "
    "<b>Comitê</b> e <b>Campus</b> substituem o que antes era só \"área de conhecimento\", já que o evento "
    "acontece simultaneamente em vários campi e um avaliador só avalia projetos do seu próprio comitê "
    "<i>e</i> do seu próprio campus."
))

story.append(h2("2.1 Pessoas e acesso"))
story.append(bullets([
    "<b>Pessoa</b> — identificação de qualquer humano no sistema (nome, CPF único, matrícula, SIAPE, e-mail "
    "único, instituição). Separada de Usuario de propósito: autores/orientadores também são Pessoa, mesmo "
    "sem login, para permitir a checagem de conflito de interesse.",
    "<b>Usuario</b> — a conta que loga. Tem pessoa (1:1), senha com hash, <i>tipo</i> (a role), status de "
    "ativação (PENDENTE_ATIVACAO / ATIVO / INATIVO), <i>precisaTrocarSenha</i> (força a troca de senha no "
    "próximo acesso) e, se for avaliador, um <b>Comitê</b> fixo — vale pra todas as edições "
    "em que participar, não muda a cada edição.",
    "<b>Instituicao</b> — nome e sigla; referenciada por Pessoa e Projeto.",
    "<b>Comitê</b> — nome e sigla; é o comitê de avaliação (ex.: \"Comitê de Tecnologia\") que casa avaliador "
    "com projeto no sorteio. Cada projeto responde a exatamente um comitê, e cada avaliador pertence a "
    "exatamente um comitê — por isso não é mais uma tabela de junção N:N, é FK direta em Usuario e em Projeto.",
    "<b>ComiteAlias</b> — mapeia um texto cru vindo de fora (ex.: \"Engenharias\", como chega do Sigaa) para "
    "um Comitê real.",
    "<b>Campus</b> — nome e sigla; o local físico do evento (ex.: \"Campus Bacanga\"), separado de "
    "Instituição porque o mesmo evento pode acontecer em vários campi da mesma instituição.",
    "<b>CampusAlias</b> — mesmo papel do ComiteAlias, para strings cruas de campus vindas de importação.",
]))

story.append(h2("2.2 Edição (o ciclo anual)"))
story.append(bullets([
    "<b>Edicao</b> — nome, ano, status (PLANEJADA / ATIVA / ENCERRADA), janela de datas, mínimo de "
    "avaliadores por projeto, limite de projetos por avaliador, divergência aceitável e escala de nota.",
    "<b>Criterio</b> — nome, peso e ordem, pertence a uma Edicao; compõe a nota final ponderada.",
    "<b>EdicaoAvaliador</b> — junção Edicao × Usuario: se o avaliador está ativo <i>nesta</i> edição, com "
    "limite de carga próprio e o <b>Campus</b> em que atua <i>nesta</i> edição especificamente — diferente "
    "do comitê, o campus pode mudar de uma edição para outra.",
]))

story.append(h2("2.3 Projetos e autoria"))
story.append(bullets([
    "<b>Projeto</b> — o que é avaliado: identificador do Sigaa (único por edição), título, conteúdo "
    "técnico, comitê, campus de origem, instituição e status (SUBMETIDO / EM_AVALIACAO / AVALIADO).",
    "<b>ProjetoDiscente</b> — Pessoa × Projeto com papel (AUTOR ou COAUTOR); só um AUTOR por projeto.",
    "<b>ProjetoOrientador</b> — Pessoa × Projeto, sempre como orientador. Autores, coautores e orientadores "
    "juntos formam a base do conflito de interesse checado no sorteio.",
]))

story.append(h2("2.4 Atribuição e avaliação"))
story.append(bullets([
    "<b>Atribuicao</b> — liga um avaliador a um projeto; status (ATIVA/CANCELADA), origem "
    "(AUTOMATICA/MANUAL) e motivo (quando manual). Só uma ATIVA por par projeto/avaliador.",
    "<b>Avaliacao</b> — 1:1 com Atribuicao; status (RASCUNHO/ENVIADA), nota final calculada pelo servidor "
    "(nunca aceita como input direto), e os campos de reabertura.",
    "<b>AvaliacaoNota</b> — Avaliacao × Criterio → a nota naquele critério; é a partir daqui que a nota "
    "final é calculada.",
]))

story.append(h2("2.5 Importação e auditoria"))
story.append(bullets([
    "<b>ImportacaoLote</b> e <b>ImportacaoItem</b> — modelam um lote de importação e cada item dentro dele, "
    "com status de processamento. Hoje usadas de verdade pela importação de projetos por planilha CSV "
    "(tipo <font face='Courier'>PROJETOS_ARQUIVO</font> — ver seção 4); o tipo "
    "<font face='Courier'>WEBHOOK</font> (integração direta com o Sigaa) continua só modelado, sem "
    "controller que o use.",
    "<b>IntegracaoCredencial</b> — credencial de uma integração externa (hash da chave, nunca o valor em "
    "texto puro). Reservada para quando a integração via webhook/API com o Sigaa existir.",
    "<b>LogAuditoria</b> — quem fez o quê: usuário, ação, entidade afetada, detalhes e data/hora. Toda ação "
    "relevante do admin é registrada aqui.",
]))

# ---------- 3. Role / autorização ----------
story.append(PageBreak())
story.append(h1("3. Onde está a role do usuário"))
story.append(rule())
story.append(P(
    "A role não é uma entidade própria — é um campo (<font face='Courier'>Usuario.tipo</font>, só ADMIN "
    "ou AVALIADOR) que atravessa três camadas até chegar na autorização de cada rota:"
))
story.append(bullets([
    "<b>Entidade:</b> coluna <font face='Courier'>usuario.tipo</font> no schema (enum UsuarioTipo).",
    "<b>Login (JWT):</b> JwtService grava <i>tipo</i> como claim do token; UsuarioPrincipal traduz isso "
    "para uma authority do Spring Security — \"ROLE_\" + tipo (ex.: ROLE_ADMIN, ROLE_AVALIADOR).",
    "<b>Autorização de rota:</b> SecurityConfig decide por prefixo de URL — /api/admin/** exige ROLE_ADMIN, "
    "/api/avaliador/** exige ROLE_AVALIADOR. Não há checagem método a método.",
]))
story.append(P(
    "O frontend não re-decide nada disso: apenas decodifica o claim <i>tipo</i> do JWT para redirecionar "
    "quem tenta acessar a área errada. É só UX — a segurança de fato está no backend."
))

# ---------- 4. Serviços ----------
story.append(h1("4. Serviços do backend"))
story.append(rule())
story.append(bullets([
    "<b>EdicaoService</b> — cria, ativa e encerra edições. Só uma edição ativa por vez; uma edição "
    "encerrada não volta a ser ativada.",
    "<b>CriterioService</b> — cria e remove critérios de uma edição (peso &gt; 0; edição encerrada é "
    "somente leitura) e soma os pesos.",
    "<b>AtribuicaoService</b> — o sorteio automático: sorteia até o mínimo da edição, só entre avaliadores "
    "ativos na edição, no mesmo comitê <i>e</i> no mesmo campus do projeto, sem conflito de interesse e "
    "respeitando o limite de carga. Se o pool não bastar, atribui o que der e devolve os \"faltantes\" em "
    "vez de falhar silenciosamente. A reatribuição manual passa pelas mesmas regras de comitê/campus — "
    "elas valem tanto pro sorteio automático quanto pra escolha manual do admin.",
    "<b>AvaliacaoService</b> — o que o avaliador faz: só vê os projetos atribuídos a ele, em visão cega "
    "(nunca autor, orientador ou instituição). Salva rascunho, envia (todos os critérios obrigatórios, "
    "nota na escala, dentro do prazo) e calcula a nota final como média ponderada. Só o admin reabre uma "
    "avaliação enviada.",
    "<b>ConsolidacaoService</b> — calcula a nota do projeto, a divergência entre avaliadores e se o "
    "projeto já está avaliado, atualizando o status do projeto.",
    "<b>CatalogoService</b> — ponto único de \"buscar ou criar\" comitê, campus e instituição a partir de "
    "um nome digitado: primeiro tenta um alias conhecido, senão busca pelo nome (sem diferenciar "
    "maiúscula/minúscula), senão cria. Usado por ProjetoService, UsuarioService e "
    "EdicaoAvaliadorService — evita que o mesmo nome escrito de formas diferentes crie registros "
    "duplicados.",
    "<b>AuthService</b> — login (JWT) e troca de senha (<i>trocarSenha</i>: valida a senha atual, "
    "re-hasheia a nova, limpa <i>precisaTrocarSenha</i> e devolve um token novo).",
    "<b>UsuarioService</b> — cadastro de avaliador pelo admin: cria Pessoa + Usuario já com a senha padrão "
    "(configurável) e <i>precisaTrocarSenha</i> = true, sem token nem link de ativação; reaproveita a "
    "instituição pelo nome se já existir. Dispara EmailService com a senha — hoje só loga no console "
    "(ConsoleEmailService), sem provedor de e-mail real. Também lista, atualiza e remove avaliadores.",
    "<b>ProjetoService</b> — cadastro manual de projeto, um de cada vez, além de listar, atualizar e "
    "remover. Recusa edição "
    "encerrada e sigaaId duplicado na mesma edição (gera um próprio se não vier nenhum); reaproveita "
    "comitê/campus/instituição pelo nome (via <font face='Courier'>CatalogoService</font>) e a pessoa do "
    "autor pelo CPF.",
    "<b>ImportacaoProjetoService</b> — importa vários projetos de uma vez a partir de uma planilha CSV "
    "cujas colunas não são conhecidas de antemão, em duas chamadas: <i>preview</i> lê o cabeçalho e guarda "
    "o conteúdo bruto; <i>confirmar</i> recebe o mapeamento de colunas escolhido pelo admin, agrupa as "
    "linhas por uma coluna-chave (um grupo = um Projeto, com AUTOR/COAUTOR) e grava um ImportacaoItem por "
    "trabalho — ver seção 5 e seção 6.",
    "<b>EdicaoAvaliadorService</b> — vincula um avaliador a uma edição, fixando o comitê do avaliador "
    "(usuario.comite) e o campus em que ele atua nesta edição especificamente. Os dois são obrigatórios: "
    "o banco rejeita um avaliador ativo sem os dois definidos, então o serviço valida antes de tentar "
    "salvar. Um avaliador só fica ativo em uma edição por vez: vincular a uma nova libera (INATIVO) "
    "qualquer outra em que ele estivesse ativo, para o sorteio automático só considerar quem está livre.",
    "<b>AuditoriaService</b> — grava o log de cada ação relevante.",
]))

# ---------- 5. Endpoints ----------
story.append(PageBreak())
story.append(h1("5. Endpoints da API"))
story.append(rule())
story.append(P("Todas as rotas autenticadas usam o usuário logado via JWT; as de admin exigem ROLE_ADMIN e as do avaliador exigem ROLE_AVALIADOR."))
story.append(table(
    ["Rota", "Quem", "O que faz"],
    [
        ["POST /auth/login<br/>PUT /api/conta/senha", "público<br/>autenticado", "Login; troca a própria senha (devolve token novo)"],
        ["GET/POST /api/admin/avaliadores<br/>PUT/DELETE .../{id}", "admin", "Lista, cadastra (nasce com a senha padrão, devolvida na resposta), atualiza e remove avaliador"],
        ["POST /api/admin/avaliadores/{id}/edicoes", "admin", "Vincula o avaliador a uma edição, com comitê e campus obrigatórios; libera qualquer outra edição ativa anterior"],
        ["GET/POST /api/admin/projetos<br/>PUT/DELETE .../{id}", "admin", "Lista, cadastra (manual, não é importação), atualiza e remove projeto"],
        ["GET/POST /api/admin/edicoes<br/>GET /api/admin/edicoes/{id}", "admin", "Lista, cria e busca edições"],
        ["POST /api/admin/edicoes/{id}/ativar<br/>POST /api/admin/edicoes/{id}/encerrar", "admin", "Muda o status da edição"],
        ["GET/POST /api/admin/edicoes/{id}/criterios<br/>DELETE /api/admin/criterios/{id}", "admin", "Critérios da edição"],
        ["POST /api/admin/atribuicoes/projetos/{id}<br/>POST /api/admin/atribuicoes/edicao-ativa", "admin", "Sorteio automático de um projeto ou de toda a edição ativa"],
        ["POST /api/admin/atribuicoes/{id}/reatribuir", "admin", "Troca um avaliador, com motivo obrigatório"],
        ["GET /api/admin/projetos/{id}/consolidacao", "admin", "Nota do projeto, divergência e comparação entre avaliadores"],
        ["POST /api/admin/avaliacoes/{id}/reabrir", "admin", "Reabre uma avaliação enviada, com motivo"],
        ["GET /api/avaliador/projetos", "avaliador", "Projetos atribuídos, em visão cega"],
        ["GET /api/avaliador/atribuicoes/{id}", "avaliador", "Formulário da avaliação e notas já salvas"],
        ["PUT /api/avaliador/atribuicoes/{id}/rascunho", "avaliador", "Salva notas parciais"],
        ["POST /api/avaliador/atribuicoes/{id}/enviar", "avaliador", "Envio final da avaliação"],
    ],
    [6.5 * cm, 2 * cm, 8.5 * cm],
    mono_cols={0},
))
story.append(Spacer(1, 6))
story.append(P(
    "Os três endpoints de <font face='Courier'>/api/importacoes/projetos/*</font> (preview, confirmar e "
    "status) ficaram fora desta tabela por espaço; cobrem a importação por planilha CSV (ver seção 4). "
    "Ficaram de fora deste recorte: a integração de verdade com a API do Sigaa (webhook — ainda não existe "
    "nenhum endpoint, só o tipo modelado em ImportacaoLoteOrigem), o envio de e-mail real (hoje só loga no "
    "console), os endpoints de listagem de Atribuições e Consolidação (por isso essas duas telas do "
    "frontend continuam sendo formulário por ID), e a listagem/seed de comitê/campus/instituição prontos "
    "pra escolher — o cadastro de avaliador, o de projeto e o vínculo a uma edição aceitam apenas o nome "
    "digitado, que é reaproveitado se já existir (via CatalogoService).",
    "BodySmall"
))

# ---------- 6. Testes ----------
story.append(h1("6. Testes automatizados"))
story.append(rule())
story.append(P("São 228 testes, em três camadas, executados com <font face='Courier'>mvn test</font>:"))
story.append(table(
    ["Camada", "Qtde", "O que cobre"],
    [
        ["Serviço (Mockito puro, sem banco)", "162",
         "AtribuicaoServiceTest (24), AvaliacaoServiceTest (23), ConsolidacaoServiceTest (17), "
         "EdicaoServiceTest (18), ImportacaoProjetoServiceTest (12), ProjetoServiceTest (14), "
         "UsuarioServiceTest (14), CriterioServiceTest (12), "
         "CatalogoServiceTest (12), EdicaoAvaliadorServiceTest (9), AuthServiceTest (5), "
         "AuditoriaServiceTest (2). Conflito de interesse, limite de carga, pool insuficiente, "
         "elegibilidade por comitê <i>e</i> campus (automática e na reatribuição manual), acesso cruzado "
         "entre avaliadores, prazo, nota fora da escala, média ponderada, divergência, duplicidade de "
         "e-mail/CPF/sigaaId, que vincular a uma nova edição libera a anterior, troca de senha (senha "
         "atual incorreta, usuário inexistente, token novo devolvido), a resolução de comitê/campus/"
         "instituição (alias, reaproveitamento, criação) isolada no CatalogoService, e a importação por "
         "planilha (agrupamento por chave, autor/coautor, orientador, coluna mapeada inexistente, linha "
         "sem chave, duplicado ignorado, lote já processado — ver seção 4)."],
        ["Repository (H2 em memória)", "8",
         "UsuarioRepositoryTest e MapeamentoObjetoRelacionalTest — CPF único, sigaaId único por edição, "
         "o CHECK que exige comitê de um avaliador ativo, e os defaults do schema, contra uma cópia "
         "adaptada das 10 migrations (sem TIMESTAMPTZ, índice único parcial nem expressão em índice, que "
         "o H2 não entende do mesmo jeito que o Postgres; a V10 também precisou virar dois ALTER TABLE "
         "separados, porque o H2 não aceita múltiplos ADD COLUMN por vírgula num só)."],
        ["Controller (@WebMvcTest + MockMvc)", "58",
         "Um arquivo por controller, com autenticação injetada direto (sem passar pelo filtro JWT real). "
         "Cobrem status HTTP, validação de @Valid (inclusive comitê/campus obrigatórios no vínculo, a "
         "senha nova com no mínimo 8 caracteres em ContaControllerTest, e o upload multipart em "
         "ImportacaoProjetoControllerTest), e que cada rota exige o papel "
         "certo (401 sem autenticação, 403 com papel errado)."],
    ],
    [4.2 * cm, 1.3 * cm, 11.5 * cm],
))
story.append(Spacer(1, 6))
story.append(P(
    "Quebrar de propósito uma regra (o filtro de conflito de interesse, a validação de um controller) faz "
    "o teste correspondente falhar — são testes que pegam regressão de verdade, não só cobertura de linha.",
    "BodySmall"
))

# ---------- 7. Frontend ----------
story.append(PageBreak())
story.append(h1("7. Frontend"))
story.append(rule())
story.append(P(
    "Interface em React + TypeScript integrada de verdade com a API — sem dados simulados. Rotas "
    "protegidas por papel (/admin/* exige ADMIN, /avaliador/* exige AVALIADOR), cache e mutações via "
    "TanStack Query, visual com CSS próprio (fundo cinza claro, cards, tipografia Inter)."
))
story.append(h2("7.1 Telas"))
story.append(table(
    ["Área", "Telas", "Situação"],
    [
        ["Autenticação", "Login, Trocar senha", "Reais"],
        ["Admin", "Edições, Critérios, Avaliadores, Atribuições, Consolidação", "Reais"],
        ["Admin", "Projetos (cadastro manual + importação por planilha)",
         "Real — a lista/cadastro manual tem um botão \"Importar planilha\" que troca pelo assistente de "
         "upload de CSV, mapeamento de colunas, confirmação e resultado por item (ver seção 4), sem ser "
         "uma rota separada; integração direta com o Sigaa continua sem existir"],
        ["Avaliador", "Meus projetos, Avaliação (rascunho/envio)", "Reais"],
    ],
    [2.7 * cm, 8.3 * cm, 6 * cm],
))
story.append(h2("7.2 Lacunas conhecidas"))
story.append(bullets([
    "<b>Atribuições</b> e <b>Consolidação</b> são formulários por ID, não listas navegáveis — o backend "
    "não expõe endpoint de listagem pra esses dois recursos (Avaliadores e Projetos já são listas de "
    "verdade, ver seção 7.1).",
    "<b>Consolidação</b> mostra a nota final por avaliador, mas não o detalhe por critério (o endpoint "
    "não devolve isso), e reabrir avaliação pede um ID que a própria tela não lista.",
    "Não há envio de e-mail real: a senha padrão do avaliador recém-cadastrado aparece na própria "
    "resposta do cadastro, para ser repassada manualmente.",
]))
story.append(P(
    "A tela <b>Avaliadores</b> tem a seção \"Vincular a uma edição\" "
    "(<font face='Courier'>POST /api/admin/avaliadores/{id}/edicoes</font>), já enviando comitê e campus "
    "obrigatórios; o frontend inteiro já fala comitê/campus, sem nenhuma referência remanescente à antiga "
    "\"área de conhecimento\".",
    "BodySmall"
))

# ---------- 8. Ciclo validado ----------
story.append(h1("8. Ciclo completo validado de ponta a ponta"))
story.append(rule())
story.append(P(
    "O fluxo abaixo foi testado contra a API real (Postgres, não H2), não apenas camada por camada:"
))
story.append(bullets([
    "Cadastrar avaliador (<font face='Courier'>POST /api/admin/avaliadores</font>) → avaliador loga com a "
    "senha padrão devolvida na resposta → troca a senha em <font face='Courier'>/trocar-senha</font>, "
    "forçada automaticamente antes de acessar qualquer outra tela.",
    "Criar edição, ativar, adicionar critério.",
    "Vincular o avaliador à edição ativa com comitê e campus "
    "(<font face='Courier'>POST /api/admin/avaliadores/{id}/edicoes</font>).",
    "Cadastrar um projeto na mesma edição, comitê e campus (<font face='Courier'>POST /api/admin/projetos</font>).",
    "Sortear avaliadores para o projeto — encontrou o avaliador vinculado.",
    "Logar como avaliador, ver o projeto em \"Meus projetos\", enviar a avaliação.",
    "Admin consultar a consolidação e ver a nota final.",
]))
story.append(P(
    "Antes da primeira rodada de implementação, nenhuma dessas etapas (exceto login/edição) era possível "
    "sem inserir dados manualmente no Postgres — o ciclo inteiro passa pela API desde então, incluindo a "
    "rejeição com 400 quando falta comitê ou campus no vínculo. Os passos continuam cobertos pela suíte "
    "automatizada (seção 6)."
))

# ---------- 9. Como rodar ----------
story.append(PageBreak())
story.append(h1("9. Como rodar"))
story.append(rule())
story.append(h2("9.1 Via Docker Compose completo (recomendado)"))
story.append(P(
    "<font face='Courier' size='8.5'>docker compose up --build</font>  — sobe Postgres, backend e "
    "frontend juntos; o backend builda a partir de <font face='Courier'>backend/Dockerfile</font> "
    "(multi-stage: Maven compila o jar, depois roda em JRE Alpine)."
))
story.append(h2("9.2 Via banco no Docker + backend/frontend nativos"))
story.append(P("<font face='Courier' size='8.5'>docker compose up -d db</font>  — sobe só o Postgres na porta 5433 do host."))
story.append(P("<font face='Courier' size='8.5'>cd backend &amp;&amp; mvn spring-boot:run</font>  — porta 8080; Flyway aplica o schema e semeia o admin automaticamente."))
story.append(P("<font face='Courier' size='8.5'>cd frontend &amp;&amp; npm install &amp;&amp; npm run dev</font>  — porta 5173; chama a API em localhost:8080 por padrão."))
story.append(h2("9.3 Dump do banco"))
story.append(P(
    "<font face='Courier' size='8.5'>docs/dump-sicac.sql</font> — schema completo (10 migrations) mais "
    "apenas o seed do admin padrão, sem dados de teste; restaurável com "
    "<font face='Courier' size='8.5'>psql -U sicac -d sicac -f docs/dump-sicac.sql</font> contra um banco "
    "vazio."
))
story.append(h2("9.4 Usuário de teste"))
story.append(table(
    ["Perfil", "E-mail", "Senha"],
    [["Administrador", "admin@instituicao.edu.br", "admin123"]],
    [3.5 * cm, 7.5 * cm, 3 * cm],
))
story.append(Spacer(1, 6))
story.append(P(
    "Não existe usuário avaliador por padrão — é cadastrado pelo admin em tempo de execução, pela tela "
    "\"Avaliadores\" ou diretamente via <font face='Courier'>POST /api/admin/avaliadores</font>, e já "
    "nasce com a senha padrão <font face='Courier'>Trocar@123</font>.",
    "BodySmall"
))

doc.build(story)
print("Gerado:", OUT)
