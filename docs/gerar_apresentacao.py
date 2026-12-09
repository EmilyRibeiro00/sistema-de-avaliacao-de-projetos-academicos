# -*- coding: utf-8 -*-
"""Gera docs/apresentacao-sicac.pdf — versão resumida e corrida do sistema, pra apresentação/entrega.

Não substitui docs/relatorio-sistema-sicac.pdf (relatório técnico completo, com endpoints, contagem de
testes por arquivo etc.) — este aqui é o resumo executivo: visão geral, arquitetura, funcionalidades e
como rodar, sem o nível de detalhe de implementação.
"""

from reportlab.lib import colors
from reportlab.lib.pagesizes import A4
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.units import cm
from reportlab.platypus import (
    SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle, PageBreak,
    ListFlowable, ListItem, HRFlowable,
)
from reportlab.lib.enums import TA_CENTER

OUT = "apresentacao-sicac.pdf"

styles = getSampleStyleSheet()

NAVY = colors.HexColor("#173267")
BLUE = colors.HexColor("#2563eb")
MUTED = colors.HexColor("#5b6472")
LINE = colors.HexColor("#d9dee7")
SOFT = colors.HexColor("#f4f6fa")

styles.add(ParagraphStyle("CoverTitle", fontName="Helvetica-Bold", fontSize=30, leading=36,
                          textColor=NAVY, alignment=TA_CENTER, spaceAfter=10))
styles.add(ParagraphStyle("CoverSubtitle", fontName="Helvetica", fontSize=14, leading=19,
                          textColor=MUTED, alignment=TA_CENTER, spaceAfter=4))
styles.add(ParagraphStyle("CoverMeta", fontName="Helvetica", fontSize=10, leading=14,
                          textColor=MUTED, alignment=TA_CENTER))
styles.add(ParagraphStyle("H1", fontName="Helvetica-Bold", fontSize=18, leading=23,
                          textColor=NAVY, spaceBefore=14, spaceAfter=10))
styles.add(ParagraphStyle("H2", fontName="Helvetica-Bold", fontSize=13, leading=17,
                          textColor=BLUE, spaceBefore=12, spaceAfter=6))
styles.add(ParagraphStyle("Body", fontName="Helvetica", fontSize=10.5, leading=16,
                          textColor=colors.HexColor("#1f2430"), spaceAfter=8, alignment=4))
styles.add(ParagraphStyle("BodySmall", fontName="Helvetica", fontSize=9, leading=13,
                          textColor=MUTED, spaceAfter=4))
styles.add(ParagraphStyle("TableCell", fontName="Helvetica", fontSize=9, leading=12.5,
                          textColor=colors.HexColor("#1f2430")))
styles.add(ParagraphStyle("TableCellMono", fontName="Courier", fontSize=8.5, leading=12,
                          textColor=NAVY))
styles.add(ParagraphStyle("TableHead", fontName="Helvetica-Bold", fontSize=9, leading=12.5,
                          textColor=colors.white))

def P(text, style="Body"):
    return Paragraph(text, styles[style])

def h1(text):
    return P(text, "H1")

def h2(text):
    return P(text, "H2")

def rule():
    return HRFlowable(width="100%", thickness=0.6, color=LINE, spaceBefore=2, spaceAfter=12)

def bullets(items, style="Body"):
    return ListFlowable(
        [ListItem(P(i, style), spaceAfter=6) for i in items],
        bulletType="bullet", start="•", leftIndent=16, bulletFontSize=8,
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
        ("TOPPADDING", (0, 0), (-1, -1), 6),
        ("BOTTOMPADDING", (0, 0), (-1, -1), 6),
        ("LEFTPADDING", (0, 0), (-1, -1), 7),
        ("RIGHTPADDING", (0, 0), (-1, -1), 7),
    ]))
    return t

doc = SimpleDocTemplate(
    OUT, pagesize=A4,
    topMargin=1.8 * cm, bottomMargin=1.8 * cm, leftMargin=2 * cm, rightMargin=2 * cm,
    title="Apresentacao - SICAC",
)

story = []

# ---------- Capa ----------
story.append(Spacer(1, 6 * cm))
story.append(P("SICAC", "CoverTitle"))
story.append(P("Sistema Integrado de Comitês para Avaliação Científica", "CoverSubtitle"))
story.append(Spacer(1, 0.6 * cm))
story.append(P("Apresentação do sistema", "CoverSubtitle"))
story.append(Spacer(1, 0.6 * cm))
story.append(P(
    "<link href=\"https://github.com/EmilyRibeiro00/sistema-de-avaliacao-de-projetos-academicos\">"
    "github.com/EmilyRibeiro00/sistema-de-avaliacao-de-projetos-academicos</link>",
    "CoverMeta",
))
story.append(PageBreak())

# ---------- 1. Visão geral ----------
story.append(h1("1. Visão geral"))
story.append(rule())
story.append(P(
    "Mostras científicas universitárias (modelo real pesquisado: SEMITI/SEMIC da UFMA) recebem centenas "
    "de projetos de alunos todo ano, que precisam ser avaliados às cegas por professores organizados em "
    "comitês de avaliação, muitas vezes espalhados por vários campi da mesma instituição. Hoje esse "
    "processo tende a ser sustentado por planilhas soltas e e-mail — sem controle central de quem avalia "
    "o quê, sem garantia de que um avaliador não está julgando um projeto do seu próprio orientando, e sem "
    "consolidação automática das notas."
))
story.append(P(
    "O <b>SICAC</b> organiza esse ciclo inteiro num sistema único: cadastro de projetos e avaliadores, "
    "sorteio automático respeitando comitê, campus e conflito de interesse, avaliação em visão cega (o "
    "avaliador nunca vê quem são os autores ou orientadores) e consolidação do resultado final."
))
story.append(h2("Quem usa"))
story.append(bullets([
    "<b>Administrador</b> — organiza o evento: cria edições, define critérios de avaliação, cadastra "
    "avaliadores e projetos (um a um ou em lote por planilha), dispara o sorteio e acompanha a "
    "consolidação.",
    "<b>Avaliador</b> — só vê os projetos atribuídos a ele, em visão cega, e envia uma nota por critério "
    "configurado na edição.",
]))

# ---------- 2. Arquitetura e stack ----------
story.append(h1("2. Arquitetura e stack"))
story.append(rule())
story.append(P(
    "O sistema é dividido em dois módulos independentes: um <b>backend</b> em Spring Boot que expõe a API "
    "REST, e um <b>frontend</b> em React que consome essa API de verdade — não há dados simulados em "
    "nenhuma das duas pontas."
))
story.append(table(
    ["Camada", "Tecnologia", "Observações"],
    [
        ["Backend", "Java 21, Spring Boot 3, Spring Security (JWT), Spring Data JPA",
         "Autorização por papel (ADMIN / AVALIADOR) a cada rota da API"],
        ["Banco de dados", "PostgreSQL 16 + Flyway",
         "10 migrations versionadas, aplicadas automaticamente ao subir o backend"],
        ["Frontend", "React 19, TypeScript, Vite, TanStack Query",
         "Rotas protegidas por papel, visual próprio (sem biblioteca de componentes)"],
        ["Orquestração", "Docker Compose + Dockerfile multi-stage (Maven)",
         "Um único comando sobe banco, backend e frontend juntos"],
        ["Qualidade", "JUnit 5, Mockito, MockMvc",
         "228 testes automatizados cobrindo as regras de negócio"],
    ],
    [3.3 * cm, 6.8 * cm, 6.9 * cm],
))
story.append(h2("Modelo de dados (resumo)"))
story.append(P(
    "20 entidades (schema completo em <font face='Courier'>docs/modelagem-dados.md</font>), organizadas "
    "em cinco grupos:"
))
story.append(bullets([
    "<b>Pessoas e acesso</b> — <i>Pessoa</i> identifica qualquer humano (nome, CPF, e-mail), separada de "
    "<i>Usuario</i> (quem loga) de propósito: autor/orientador também é Pessoa mesmo sem conta, o que "
    "permite checar conflito de interesse mesmo para quem nunca logou no sistema.",
    "<b>Edição</b> — <i>Edicao</i> é o ciclo anual (uma só ativa por vez), com <i>Criterio</i>s de nota "
    "configuráveis e peso próprio; <i>EdicaoAvaliador</i> liga avaliador × edição, fixando o campus em "
    "que ele atua <i>naquele</i> ano.",
    "<b>Comitê e campus</b> — <i>Comite</i> é fixo no avaliador (FK direta em Usuario, vale pra todas as "
    "edições); <i>Campus</i> é por edição (muda a cada ano, mora em EdicaoAvaliador). Cada um tem um "
    "\"alias\" próprio (<i>ComiteAlias</i>/<i>CampusAlias</i>) pra resolver nomes digitados de forma "
    "diferente sem duplicar registro.",
    "<b>Projetos e autoria</b> — <i>Projeto</i> responde a um comitê e um campus; <i>ProjetoDiscente</i> "
    "(autor/coautor) e <i>ProjetoOrientador</i> ligam Pessoa ao projeto e alimentam o conflito de "
    "interesse do sorteio.",
    "<b>Atribuição, avaliação e importação</b> — <i>Atribuicao</i> liga avaliador a projeto; "
    "<i>Avaliacao</i> e <i>AvaliacaoNota</i> guardam o parecer por critério; <i>ImportacaoLote</i>/"
    "<i>ImportacaoItem</i> registram cada lote da importação por planilha (um item por trabalho, com "
    "status de sucesso/erro/duplicado).",
]))

# ---------- 3. Funcionalidades principais ----------
story.append(PageBreak())
story.append(h1("3. Funcionalidades principais"))
story.append(rule())
story.append(bullets([
    "<b>Autenticação e papéis</b> — login por e-mail/senha (JWT). Avaliador recém-cadastrado recebe uma "
    "senha padrão e é obrigado a trocá-la no primeiro acesso; pode trocar de novo quando quiser, pela "
    "barra lateral.",
    "<b>Edições e critérios</b> — o admin cria a edição do ano, ativa/encerra, e define os critérios de "
    "avaliação com peso próprio (a nota final é a média ponderada desses critérios).",
    "<b>Cadastro de avaliadores</b> — um por um, com vínculo a uma edição (fixando o comitê e o campus em "
    "que ele atua); ele só fica ativo numa edição por vez.",
    "<b>Cadastro de projetos</b> — manual, um de cada vez, <i>ou em lote</i>: o admin sobe uma planilha "
    "CSV de \"aluno x trabalho\" cujas colunas não precisam ter um nome fixo (não existe ainda um formato "
    "padrão vindo do Sigaa) — o sistema detecta as colunas do arquivo e deixa o admin escolher qual é "
    "qual, depois agrupa as linhas por um identificador do trabalho (autor/coautor do mesmo projeto) e "
    "cria um projeto por grupo.",
    "<b>Sorteio automático de avaliadores</b> — sorteia até o mínimo definido na edição, só entre "
    "avaliadores do mesmo comitê <i>e</i> campus do projeto, sem conflito de interesse (quem orienta ou "
    "assina o projeto fica de fora) e respeitando o limite de carga de cada avaliador; o admin também pode "
    "reatribuir manualmente, com motivo registrado.",
    "<b>Avaliação em visão cega</b> — o avaliador só vê título, comitê e conteúdo técnico do projeto, "
    "nunca autor, orientador ou instituição; salva rascunho e envia quando todos os critérios estiverem "
    "preenchidos dentro do prazo.",
    "<b>Consolidação</b> — nota final do projeto (calculada pelo servidor, nunca aceita como entrada "
    "direta), divergência entre avaliadores, e status do projeto atualizado automaticamente.",
]))

# ---------- 4. Instalação e execução ----------
story.append(PageBreak())
story.append(h1("4. Instalação e execução"))
story.append(rule())
story.append(h2("Pré-requisito"))
story.append(P(
    "Só o <b>Docker Desktop</b> (ou Docker Engine + Docker Compose) instalado e em execução. Não precisa "
    "instalar Java, Maven, Node ou Postgres na máquina — tudo isso já vem dentro dos containers."
))
story.append(h2("Passo a passo"))
story.append(bullets([
    "<b>Clonar o repositório</b> e entrar na pasta: <font face='Courier'>git clone &lt;url-do-repositório&gt;"
    "</font> e depois <font face='Courier'>cd projeto_lab_prog</font>.",
    "<b>Subir tudo com um único comando</b>: <font face='Courier'>docker compose up --build</font>. Na "
    "primeira vez demora um pouco mais (baixa as imagens base e builda o backend); nas próximas é bem "
    "mais rápido.",
    "<b>Aguardar os três serviços ficarem no ar</b> — o terminal mostra o Postgres, o backend e o "
    "frontend subindo, nessa ordem (o backend só inicia depois que o banco responde). O Flyway aplica o "
    "schema e semeia o administrador padrão automaticamente, sem nenhum passo manual.",
    "<b>Acessar o frontend</b> em <font face='Courier'>http://localhost:5173</font> e logar com o "
    "administrador padrão.",
    "<b>Encerrar</b> quando terminar: <font face='Courier'>docker compose down</font> (os dados do banco "
    "continuam salvos num volume do Docker pra próxima vez).",
]))
story.append(table(
    ["O quê", "Onde"],
    [
        ["Frontend", "http://localhost:5173"],
        ["Backend (API)", "http://localhost:8080"],
        ["Login padrão", "admin@instituicao.edu.br / admin123"],
        ["Dump do banco (schema + seed)", "docs/dump-sicac.sql"],
    ],
    [6 * cm, 11 * cm],
))
story.append(Spacer(1, 10))
story.append(P(
    "Não existe usuário avaliador por padrão — é cadastrado pelo admin em tempo de execução, pela tela "
    "\"Avaliadores\"."
))
story.append(h2("Alternativa pra quem está desenvolvendo"))
story.append(P(
    "Quem vai alterar o código e quer hot-reload nativo pode subir só o banco pelo Docker "
    "(<font face='Courier'>docker compose up -d db</font>) e rodar backend "
    "(<font face='Courier'>cd backend &amp;&amp; mvn spring-boot:run</font>) e frontend "
    "(<font face='Courier'>cd frontend &amp;&amp; npm install &amp;&amp; npm run dev</font>) direto na "
    "máquina, sem passar pelo build do Docker a cada mudança."
))

doc.build(story)
print("Gerado:", OUT)
