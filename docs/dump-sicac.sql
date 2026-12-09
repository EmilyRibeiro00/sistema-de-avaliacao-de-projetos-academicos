--
-- PostgreSQL database dump
--


-- Dumped from database version 16.14
-- Dumped by pg_dump version 16.14

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: atribuicao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.atribuicao (
    id bigint NOT NULL,
    projeto_id bigint NOT NULL,
    avaliador_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    origem character varying(20) NOT NULL,
    motivo text,
    criado_por bigint,
    created_at timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: atribuicao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.atribuicao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: atribuicao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.atribuicao_id_seq OWNED BY public.atribuicao.id;


--
-- Name: avaliacao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.avaliacao (
    id bigint NOT NULL,
    atribuicao_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    nota_final numeric(5,2),
    data_envio timestamp with time zone,
    reaberta_em timestamp with time zone,
    reaberta_por bigint,
    motivo_reabertura text
);


--
-- Name: avaliacao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.avaliacao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: avaliacao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.avaliacao_id_seq OWNED BY public.avaliacao.id;


--
-- Name: avaliacao_nota; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.avaliacao_nota (
    id bigint NOT NULL,
    avaliacao_id bigint NOT NULL,
    criterio_id bigint NOT NULL,
    nota numeric(5,2) NOT NULL
);


--
-- Name: avaliacao_nota_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.avaliacao_nota_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: avaliacao_nota_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.avaliacao_nota_id_seq OWNED BY public.avaliacao_nota.id;


--
-- Name: campus; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campus (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    sigla character varying(50)
);


--
-- Name: campus_alias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.campus_alias (
    id bigint NOT NULL,
    texto_origem character varying(255) NOT NULL,
    campus_id bigint
);


--
-- Name: campus_alias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.campus_alias_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: campus_alias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.campus_alias_id_seq OWNED BY public.campus_alias.id;


--
-- Name: campus_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.campus_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: campus_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.campus_id_seq OWNED BY public.campus.id;


--
-- Name: comite; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comite (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    sigla character varying(50)
);


--
-- Name: comite_alias; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.comite_alias (
    id bigint NOT NULL,
    texto_origem character varying(255) NOT NULL,
    comite_id bigint
);


--
-- Name: comite_alias_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.comite_alias_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: comite_alias_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.comite_alias_id_seq OWNED BY public.comite_alias.id;


--
-- Name: comite_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.comite_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: comite_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.comite_id_seq OWNED BY public.comite.id;


--
-- Name: criterio; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.criterio (
    id bigint NOT NULL,
    edicao_id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    peso numeric(5,2) NOT NULL,
    ordem integer DEFAULT 0 NOT NULL,
    ativo boolean DEFAULT true NOT NULL
);


--
-- Name: criterio_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.criterio_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: criterio_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.criterio_id_seq OWNED BY public.criterio.id;


--
-- Name: edicao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.edicao (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    ano integer NOT NULL,
    status character varying(20) NOT NULL,
    data_abertura timestamp with time zone,
    data_fechamento timestamp with time zone,
    min_avaliadores_por_projeto integer DEFAULT 3 NOT NULL,
    limite_max_projetos_por_avaliador integer,
    limite_divergencia_notas numeric(4,2),
    escala_nota_min numeric(4,2) DEFAULT 0 NOT NULL,
    escala_nota_max numeric(4,2) DEFAULT 10 NOT NULL,
    ativo boolean DEFAULT true NOT NULL
);


--
-- Name: edicao_avaliador; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.edicao_avaliador (
    id bigint NOT NULL,
    edicao_id bigint NOT NULL,
    avaliador_id bigint NOT NULL,
    status character varying(20) NOT NULL,
    limite_max_projetos integer,
    importado_de bigint,
    campus_id bigint,
    CONSTRAINT chk_edicao_avaliador_ativo_campus CHECK ((((status)::text <> 'ATIVO'::text) OR (campus_id IS NOT NULL)))
);


--
-- Name: edicao_avaliador_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.edicao_avaliador_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: edicao_avaliador_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.edicao_avaliador_id_seq OWNED BY public.edicao_avaliador.id;


--
-- Name: edicao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.edicao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: edicao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.edicao_id_seq OWNED BY public.edicao.id;


--
-- Name: flyway_schema_history; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.flyway_schema_history (
    installed_rank integer NOT NULL,
    version character varying(50),
    description character varying(200) NOT NULL,
    type character varying(20) NOT NULL,
    script character varying(1000) NOT NULL,
    checksum integer,
    installed_by character varying(100) NOT NULL,
    installed_on timestamp without time zone DEFAULT now() NOT NULL,
    execution_time integer NOT NULL,
    success boolean NOT NULL
);


--
-- Name: importacao_item; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.importacao_item (
    id bigint NOT NULL,
    lote_id bigint NOT NULL,
    referencia_externa character varying(255),
    status character varying(30) NOT NULL,
    mensagem_erro text,
    entidade_resultante_id bigint
);


--
-- Name: importacao_item_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.importacao_item_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: importacao_item_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.importacao_item_id_seq OWNED BY public.importacao_item.id;


--
-- Name: importacao_lote; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.importacao_lote (
    id bigint NOT NULL,
    tipo character varying(30) NOT NULL,
    edicao_id bigint NOT NULL,
    origem character varying(20) NOT NULL,
    payload_bruto_ref character varying(500),
    status character varying(30) NOT NULL,
    total_itens integer DEFAULT 0 NOT NULL,
    total_sucesso integer DEFAULT 0 NOT NULL,
    total_erro integer DEFAULT 0 NOT NULL,
    iniciado_em timestamp with time zone DEFAULT now() NOT NULL,
    concluido_em timestamp with time zone,
    usuario_id bigint,
    credencial_id bigint
);


--
-- Name: importacao_lote_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.importacao_lote_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: importacao_lote_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.importacao_lote_id_seq OWNED BY public.importacao_lote.id;


--
-- Name: instituicao; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.instituicao (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    sigla character varying(50)
);


--
-- Name: instituicao_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.instituicao_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: instituicao_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.instituicao_id_seq OWNED BY public.instituicao.id;


--
-- Name: integracao_credencial; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.integracao_credencial (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    chave_hash character varying(255) NOT NULL,
    ativo boolean DEFAULT true NOT NULL,
    criado_em timestamp with time zone DEFAULT now() NOT NULL,
    ultimo_uso_em timestamp with time zone
);


--
-- Name: integracao_credencial_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.integracao_credencial_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: integracao_credencial_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.integracao_credencial_id_seq OWNED BY public.integracao_credencial.id;


--
-- Name: log_auditoria; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.log_auditoria (
    id bigint NOT NULL,
    usuario_id bigint,
    acao character varying(100) NOT NULL,
    entidade character varying(100) NOT NULL,
    entidade_id bigint,
    detalhes text,
    data_hora timestamp with time zone DEFAULT now() NOT NULL
);


--
-- Name: log_auditoria_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.log_auditoria_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: log_auditoria_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.log_auditoria_id_seq OWNED BY public.log_auditoria.id;


--
-- Name: pessoa; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.pessoa (
    id bigint NOT NULL,
    nome character varying(255) NOT NULL,
    cpf character varying(14),
    matricula character varying(50),
    siape character varying(50),
    email character varying(255),
    instituicao_id bigint
);


--
-- Name: pessoa_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.pessoa_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: pessoa_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.pessoa_id_seq OWNED BY public.pessoa.id;


--
-- Name: projeto; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.projeto (
    id bigint NOT NULL,
    edicao_id bigint NOT NULL,
    sigaa_id character varying(100) NOT NULL,
    titulo character varying(500) NOT NULL,
    conteudo_tecnico text,
    comite_id bigint,
    instituicao_id bigint,
    status character varying(20) NOT NULL,
    importado_de bigint,
    campus_id bigint,
    ativo boolean DEFAULT true NOT NULL
);


--
-- Name: projeto_discente; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.projeto_discente (
    id bigint NOT NULL,
    projeto_id bigint NOT NULL,
    pessoa_id bigint NOT NULL,
    papel character varying(20) NOT NULL
);


--
-- Name: projeto_discente_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.projeto_discente_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: projeto_discente_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.projeto_discente_id_seq OWNED BY public.projeto_discente.id;


--
-- Name: projeto_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.projeto_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: projeto_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.projeto_id_seq OWNED BY public.projeto.id;


--
-- Name: projeto_orientador; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.projeto_orientador (
    id bigint NOT NULL,
    projeto_id bigint NOT NULL,
    pessoa_id bigint NOT NULL
);


--
-- Name: projeto_orientador_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.projeto_orientador_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: projeto_orientador_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.projeto_orientador_id_seq OWNED BY public.projeto_orientador.id;


--
-- Name: usuario; Type: TABLE; Schema: public; Owner: -
--

CREATE TABLE public.usuario (
    id bigint NOT NULL,
    pessoa_id bigint NOT NULL,
    senha_hash character varying(255),
    tipo character varying(20) NOT NULL,
    status_ativacao character varying(20) NOT NULL,
    created_at timestamp with time zone DEFAULT now() NOT NULL,
    updated_at timestamp with time zone DEFAULT now() NOT NULL,
    comite_id bigint,
    precisa_trocar_senha boolean DEFAULT false NOT NULL,
    CONSTRAINT chk_usuario_avaliador_comite CHECK ((((tipo)::text <> 'AVALIADOR'::text) OR ((status_ativacao)::text <> 'ATIVO'::text) OR (comite_id IS NOT NULL)))
);


--
-- Name: usuario_id_seq; Type: SEQUENCE; Schema: public; Owner: -
--

CREATE SEQUENCE public.usuario_id_seq
    START WITH 1
    INCREMENT BY 1
    NO MINVALUE
    NO MAXVALUE
    CACHE 1;


--
-- Name: usuario_id_seq; Type: SEQUENCE OWNED BY; Schema: public; Owner: -
--

ALTER SEQUENCE public.usuario_id_seq OWNED BY public.usuario.id;


--
-- Name: atribuicao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atribuicao ALTER COLUMN id SET DEFAULT nextval('public.atribuicao_id_seq'::regclass);


--
-- Name: avaliacao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao ALTER COLUMN id SET DEFAULT nextval('public.avaliacao_id_seq'::regclass);


--
-- Name: avaliacao_nota id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao_nota ALTER COLUMN id SET DEFAULT nextval('public.avaliacao_nota_id_seq'::regclass);


--
-- Name: campus id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus ALTER COLUMN id SET DEFAULT nextval('public.campus_id_seq'::regclass);


--
-- Name: campus_alias id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_alias ALTER COLUMN id SET DEFAULT nextval('public.campus_alias_id_seq'::regclass);


--
-- Name: comite id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comite ALTER COLUMN id SET DEFAULT nextval('public.comite_id_seq'::regclass);


--
-- Name: comite_alias id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comite_alias ALTER COLUMN id SET DEFAULT nextval('public.comite_alias_id_seq'::regclass);


--
-- Name: criterio id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criterio ALTER COLUMN id SET DEFAULT nextval('public.criterio_id_seq'::regclass);


--
-- Name: edicao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao ALTER COLUMN id SET DEFAULT nextval('public.edicao_id_seq'::regclass);


--
-- Name: edicao_avaliador id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador ALTER COLUMN id SET DEFAULT nextval('public.edicao_avaliador_id_seq'::regclass);


--
-- Name: importacao_item id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_item ALTER COLUMN id SET DEFAULT nextval('public.importacao_item_id_seq'::regclass);


--
-- Name: importacao_lote id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_lote ALTER COLUMN id SET DEFAULT nextval('public.importacao_lote_id_seq'::regclass);


--
-- Name: instituicao id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instituicao ALTER COLUMN id SET DEFAULT nextval('public.instituicao_id_seq'::regclass);


--
-- Name: integracao_credencial id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integracao_credencial ALTER COLUMN id SET DEFAULT nextval('public.integracao_credencial_id_seq'::regclass);


--
-- Name: log_auditoria id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_auditoria ALTER COLUMN id SET DEFAULT nextval('public.log_auditoria_id_seq'::regclass);


--
-- Name: pessoa id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa ALTER COLUMN id SET DEFAULT nextval('public.pessoa_id_seq'::regclass);


--
-- Name: projeto id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto ALTER COLUMN id SET DEFAULT nextval('public.projeto_id_seq'::regclass);


--
-- Name: projeto_discente id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_discente ALTER COLUMN id SET DEFAULT nextval('public.projeto_discente_id_seq'::regclass);


--
-- Name: projeto_orientador id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_orientador ALTER COLUMN id SET DEFAULT nextval('public.projeto_orientador_id_seq'::regclass);


--
-- Name: usuario id; Type: DEFAULT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario ALTER COLUMN id SET DEFAULT nextval('public.usuario_id_seq'::regclass);


--
-- Data for Name: atribuicao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.atribuicao (id, projeto_id, avaliador_id, status, origem, motivo, criado_por, created_at) FROM stdin;
\.


--
-- Data for Name: avaliacao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.avaliacao (id, atribuicao_id, status, nota_final, data_envio, reaberta_em, reaberta_por, motivo_reabertura) FROM stdin;
\.


--
-- Data for Name: avaliacao_nota; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.avaliacao_nota (id, avaliacao_id, criterio_id, nota) FROM stdin;
\.


--
-- Data for Name: campus; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campus (id, nome, sigla) FROM stdin;
\.


--
-- Data for Name: campus_alias; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.campus_alias (id, texto_origem, campus_id) FROM stdin;
\.


--
-- Data for Name: comite; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.comite (id, nome, sigla) FROM stdin;
\.


--
-- Data for Name: comite_alias; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.comite_alias (id, texto_origem, comite_id) FROM stdin;
\.


--
-- Data for Name: criterio; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.criterio (id, edicao_id, nome, peso, ordem, ativo) FROM stdin;
\.


--
-- Data for Name: edicao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.edicao (id, nome, ano, status, data_abertura, data_fechamento, min_avaliadores_por_projeto, limite_max_projetos_por_avaliador, limite_divergencia_notas, escala_nota_min, escala_nota_max, ativo) FROM stdin;
\.


--
-- Data for Name: edicao_avaliador; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.edicao_avaliador (id, edicao_id, avaliador_id, status, limite_max_projetos, importado_de, campus_id) FROM stdin;
\.


--
-- Data for Name: flyway_schema_history; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.flyway_schema_history (installed_rank, version, description, type, script, checksum, installed_by, installed_on, execution_time, success) FROM stdin;
1	1	schema inicial	SQL	V1__schema_inicial.sql	1559649261	avaliacao	2026-12-09 08:59:31.582386	171	t
2	2	seed admin	SQL	V2__seed_admin.sql	-1032711369	avaliacao	2026-12-09 08:59:31.77709	11	t
3	3	comite e local	SQL	V3__comite_e_local.sql	1064165237	avaliacao	2026-12-09 08:59:31.804597	16	t
4	4	renomeia local para campus	SQL	V4__renomeia_local_para_campus.sql	-951625469	avaliacao	2026-12-09 08:59:31.831339	4	t
5	5	comite unico e uniques	SQL	V5__comite_unico_e_uniques.sql	-252237813	avaliacao	2026-12-09 08:59:31.845866	30	t
6	6	fecha inconsistencias comite campus	SQL	V6__fecha_inconsistencias_comite_campus.sql	-462059331	avaliacao	2026-12-09 08:59:31.885972	26	t
7	7	exige campus avaliador ativo	SQL	V7__exige_campus_avaliador_ativo.sql	-1771616374	avaliacao	2026-12-09 08:59:31.921504	3	t
8	8	ativo para remocao logica	SQL	V8__ativo_para_remocao_logica.sql	-1203307948	avaliacao	2026-12-09 08:59:31.933695	5	t
9	9	senha padrao e troca de senha	SQL	V9__senha_padrao_e_troca_de_senha.sql	805567960	avaliacao	2026-12-09 08:59:31.948076	5	t
\.


--
-- Data for Name: importacao_item; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.importacao_item (id, lote_id, referencia_externa, status, mensagem_erro, entidade_resultante_id) FROM stdin;
\.


--
-- Data for Name: importacao_lote; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.importacao_lote (id, tipo, edicao_id, origem, payload_bruto_ref, status, total_itens, total_sucesso, total_erro, iniciado_em, concluido_em, usuario_id, credencial_id) FROM stdin;
\.


--
-- Data for Name: instituicao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.instituicao (id, nome, sigla) FROM stdin;
\.


--
-- Data for Name: integracao_credencial; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.integracao_credencial (id, nome, chave_hash, ativo, criado_em, ultimo_uso_em) FROM stdin;
\.


--
-- Data for Name: log_auditoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_auditoria (id, usuario_id, acao, entidade, entidade_id, detalhes, data_hora) FROM stdin;
\.


--
-- Data for Name: pessoa; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pessoa (id, nome, cpf, matricula, siape, email, instituicao_id) FROM stdin;
1	Coordenação Geral	00000000000	\N	\N	admin@instituicao.edu.br	\N
\.


--
-- Data for Name: projeto; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.projeto (id, edicao_id, sigaa_id, titulo, conteudo_tecnico, comite_id, instituicao_id, status, importado_de, campus_id, ativo) FROM stdin;
\.


--
-- Data for Name: projeto_discente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.projeto_discente (id, projeto_id, pessoa_id, papel) FROM stdin;
\.


--
-- Data for Name: projeto_orientador; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.projeto_orientador (id, projeto_id, pessoa_id) FROM stdin;
\.


--
-- Data for Name: usuario; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.usuario (id, pessoa_id, senha_hash, tipo, status_ativacao, created_at, updated_at, comite_id, precisa_trocar_senha) FROM stdin;
1	1	$2b$10$yD.8sUzARYVfU1CHfJ8fveNFPXiPYnBNUMzCkxZeQTmbzcmopPhpa	ADMIN	ATIVO	2026-12-09 11:59:31.787721+00	2026-12-09 11:59:31.787721+00	\N	f
\.


--
-- Name: atribuicao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.atribuicao_id_seq', 1, false);


--
-- Name: avaliacao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.avaliacao_id_seq', 1, false);


--
-- Name: avaliacao_nota_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.avaliacao_nota_id_seq', 1, false);


--
-- Name: campus_alias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.campus_alias_id_seq', 1, false);


--
-- Name: campus_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.campus_id_seq', 1, false);


--
-- Name: comite_alias_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.comite_alias_id_seq', 1, false);


--
-- Name: comite_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.comite_id_seq', 1, false);


--
-- Name: criterio_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.criterio_id_seq', 1, false);


--
-- Name: edicao_avaliador_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.edicao_avaliador_id_seq', 1, false);


--
-- Name: edicao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.edicao_id_seq', 1, false);


--
-- Name: importacao_item_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.importacao_item_id_seq', 1, false);


--
-- Name: importacao_lote_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.importacao_lote_id_seq', 1, false);


--
-- Name: instituicao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.instituicao_id_seq', 1, false);


--
-- Name: integracao_credencial_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.integracao_credencial_id_seq', 1, false);


--
-- Name: log_auditoria_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_auditoria_id_seq', 1, false);


--
-- Name: pessoa_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pessoa_id_seq', 1, true);


--
-- Name: projeto_discente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.projeto_discente_id_seq', 1, false);


--
-- Name: projeto_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.projeto_id_seq', 1, false);


--
-- Name: projeto_orientador_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.projeto_orientador_id_seq', 1, false);


--
-- Name: usuario_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.usuario_id_seq', 1, true);


--
-- Name: atribuicao atribuicao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atribuicao
    ADD CONSTRAINT atribuicao_pkey PRIMARY KEY (id);


--
-- Name: avaliacao avaliacao_atribuicao_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_atribuicao_id_key UNIQUE (atribuicao_id);


--
-- Name: avaliacao_nota avaliacao_nota_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao_nota
    ADD CONSTRAINT avaliacao_nota_pkey PRIMARY KEY (id);


--
-- Name: avaliacao avaliacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_pkey PRIMARY KEY (id);


--
-- Name: campus_alias campus_alias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_alias
    ADD CONSTRAINT campus_alias_pkey PRIMARY KEY (id);


--
-- Name: campus campus_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus
    ADD CONSTRAINT campus_pkey PRIMARY KEY (id);


--
-- Name: comite_alias comite_alias_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comite_alias
    ADD CONSTRAINT comite_alias_pkey PRIMARY KEY (id);


--
-- Name: comite comite_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comite
    ADD CONSTRAINT comite_pkey PRIMARY KEY (id);


--
-- Name: criterio criterio_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criterio
    ADD CONSTRAINT criterio_pkey PRIMARY KEY (id);


--
-- Name: edicao_avaliador edicao_avaliador_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador
    ADD CONSTRAINT edicao_avaliador_pkey PRIMARY KEY (id);


--
-- Name: edicao edicao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao
    ADD CONSTRAINT edicao_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history flyway_schema_history_pk; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.flyway_schema_history
    ADD CONSTRAINT flyway_schema_history_pk PRIMARY KEY (installed_rank);


--
-- Name: importacao_item importacao_item_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_item
    ADD CONSTRAINT importacao_item_pkey PRIMARY KEY (id);


--
-- Name: importacao_lote importacao_lote_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_lote
    ADD CONSTRAINT importacao_lote_pkey PRIMARY KEY (id);


--
-- Name: instituicao instituicao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.instituicao
    ADD CONSTRAINT instituicao_pkey PRIMARY KEY (id);


--
-- Name: integracao_credencial integracao_credencial_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.integracao_credencial
    ADD CONSTRAINT integracao_credencial_pkey PRIMARY KEY (id);


--
-- Name: log_auditoria log_auditoria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_auditoria
    ADD CONSTRAINT log_auditoria_pkey PRIMARY KEY (id);


--
-- Name: pessoa pessoa_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT pessoa_pkey PRIMARY KEY (id);


--
-- Name: projeto_discente projeto_discente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_discente
    ADD CONSTRAINT projeto_discente_pkey PRIMARY KEY (id);


--
-- Name: projeto_orientador projeto_orientador_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_orientador
    ADD CONSTRAINT projeto_orientador_pkey PRIMARY KEY (id);


--
-- Name: projeto projeto_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT projeto_pkey PRIMARY KEY (id);


--
-- Name: avaliacao_nota uk_avaliacao_criterio; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao_nota
    ADD CONSTRAINT uk_avaliacao_criterio UNIQUE (avaliacao_id, criterio_id);


--
-- Name: campus_alias uk_campus_alias_texto_origem; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_alias
    ADD CONSTRAINT uk_campus_alias_texto_origem UNIQUE (texto_origem);


--
-- Name: comite_alias uk_comite_alias_texto_origem; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comite_alias
    ADD CONSTRAINT uk_comite_alias_texto_origem UNIQUE (texto_origem);


--
-- Name: edicao_avaliador uk_edicao_avaliador; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador
    ADD CONSTRAINT uk_edicao_avaliador UNIQUE (edicao_id, avaliador_id);


--
-- Name: pessoa uk_pessoa_cpf; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT uk_pessoa_cpf UNIQUE (cpf);


--
-- Name: pessoa uk_pessoa_email; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT uk_pessoa_email UNIQUE (email);


--
-- Name: projeto uk_projeto_sigaa_id_edicao; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT uk_projeto_sigaa_id_edicao UNIQUE (sigaa_id, edicao_id);


--
-- Name: usuario usuario_pessoa_id_key; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pessoa_id_key UNIQUE (pessoa_id);


--
-- Name: usuario usuario_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pkey PRIMARY KEY (id);


--
-- Name: flyway_schema_history_s_idx; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX flyway_schema_history_s_idx ON public.flyway_schema_history USING btree (success);


--
-- Name: idx_atribuicao_avaliador; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_atribuicao_avaliador ON public.atribuicao USING btree (avaliador_id);


--
-- Name: idx_atribuicao_projeto; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_atribuicao_projeto ON public.atribuicao USING btree (projeto_id);


--
-- Name: idx_edicao_avaliador_edicao; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_edicao_avaliador_edicao ON public.edicao_avaliador USING btree (edicao_id);


--
-- Name: idx_importacao_item_lote; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_importacao_item_lote ON public.importacao_item USING btree (lote_id);


--
-- Name: idx_log_auditoria_usuario; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_log_auditoria_usuario ON public.log_auditoria USING btree (usuario_id);


--
-- Name: idx_projeto_edicao; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_projeto_edicao ON public.projeto USING btree (edicao_id);


--
-- Name: uk_atribuicao_ativa; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_atribuicao_ativa ON public.atribuicao USING btree (projeto_id, avaliador_id) WHERE ((status)::text = 'ATIVA'::text);


--
-- Name: uk_campus_nome; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_campus_nome ON public.campus USING btree (lower((nome)::text));


--
-- Name: uk_comite_nome; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_comite_nome ON public.comite USING btree (lower((nome)::text));


--
-- Name: uk_instituicao_nome; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_instituicao_nome ON public.instituicao USING btree (lower((nome)::text));


--
-- Name: uk_projeto_discente_um_autor; Type: INDEX; Schema: public; Owner: -
--

CREATE UNIQUE INDEX uk_projeto_discente_um_autor ON public.projeto_discente USING btree (projeto_id) WHERE ((papel)::text = 'AUTOR'::text);


--
-- Name: atribuicao atribuicao_avaliador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atribuicao
    ADD CONSTRAINT atribuicao_avaliador_id_fkey FOREIGN KEY (avaliador_id) REFERENCES public.usuario(id);


--
-- Name: atribuicao atribuicao_criado_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atribuicao
    ADD CONSTRAINT atribuicao_criado_por_fkey FOREIGN KEY (criado_por) REFERENCES public.usuario(id);


--
-- Name: atribuicao atribuicao_projeto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.atribuicao
    ADD CONSTRAINT atribuicao_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES public.projeto(id);


--
-- Name: avaliacao avaliacao_atribuicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_atribuicao_id_fkey FOREIGN KEY (atribuicao_id) REFERENCES public.atribuicao(id);


--
-- Name: avaliacao_nota avaliacao_nota_avaliacao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao_nota
    ADD CONSTRAINT avaliacao_nota_avaliacao_id_fkey FOREIGN KEY (avaliacao_id) REFERENCES public.avaliacao(id);


--
-- Name: avaliacao_nota avaliacao_nota_criterio_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao_nota
    ADD CONSTRAINT avaliacao_nota_criterio_id_fkey FOREIGN KEY (criterio_id) REFERENCES public.criterio(id);


--
-- Name: avaliacao avaliacao_reaberta_por_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.avaliacao
    ADD CONSTRAINT avaliacao_reaberta_por_fkey FOREIGN KEY (reaberta_por) REFERENCES public.usuario(id);


--
-- Name: campus_alias campus_alias_campus_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.campus_alias
    ADD CONSTRAINT campus_alias_campus_id_fkey FOREIGN KEY (campus_id) REFERENCES public.campus(id);


--
-- Name: comite_alias comite_alias_comite_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.comite_alias
    ADD CONSTRAINT comite_alias_comite_id_fkey FOREIGN KEY (comite_id) REFERENCES public.comite(id);


--
-- Name: criterio criterio_edicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.criterio
    ADD CONSTRAINT criterio_edicao_id_fkey FOREIGN KEY (edicao_id) REFERENCES public.edicao(id);


--
-- Name: edicao_avaliador edicao_avaliador_avaliador_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador
    ADD CONSTRAINT edicao_avaliador_avaliador_id_fkey FOREIGN KEY (avaliador_id) REFERENCES public.usuario(id);


--
-- Name: edicao_avaliador edicao_avaliador_campus_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador
    ADD CONSTRAINT edicao_avaliador_campus_id_fkey FOREIGN KEY (campus_id) REFERENCES public.campus(id);


--
-- Name: edicao_avaliador edicao_avaliador_edicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador
    ADD CONSTRAINT edicao_avaliador_edicao_id_fkey FOREIGN KEY (edicao_id) REFERENCES public.edicao(id);


--
-- Name: edicao_avaliador edicao_avaliador_importado_de_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.edicao_avaliador
    ADD CONSTRAINT edicao_avaliador_importado_de_fkey FOREIGN KEY (importado_de) REFERENCES public.importacao_lote(id);


--
-- Name: importacao_item importacao_item_lote_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_item
    ADD CONSTRAINT importacao_item_lote_id_fkey FOREIGN KEY (lote_id) REFERENCES public.importacao_lote(id);


--
-- Name: importacao_lote importacao_lote_credencial_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_lote
    ADD CONSTRAINT importacao_lote_credencial_id_fkey FOREIGN KEY (credencial_id) REFERENCES public.integracao_credencial(id);


--
-- Name: importacao_lote importacao_lote_edicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_lote
    ADD CONSTRAINT importacao_lote_edicao_id_fkey FOREIGN KEY (edicao_id) REFERENCES public.edicao(id);


--
-- Name: importacao_lote importacao_lote_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.importacao_lote
    ADD CONSTRAINT importacao_lote_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuario(id);


--
-- Name: log_auditoria log_auditoria_usuario_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_auditoria
    ADD CONSTRAINT log_auditoria_usuario_id_fkey FOREIGN KEY (usuario_id) REFERENCES public.usuario(id);


--
-- Name: pessoa pessoa_instituicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pessoa
    ADD CONSTRAINT pessoa_instituicao_id_fkey FOREIGN KEY (instituicao_id) REFERENCES public.instituicao(id);


--
-- Name: projeto projeto_campus_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT projeto_campus_id_fkey FOREIGN KEY (campus_id) REFERENCES public.campus(id);


--
-- Name: projeto projeto_comite_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT projeto_comite_id_fkey FOREIGN KEY (comite_id) REFERENCES public.comite(id);


--
-- Name: projeto_discente projeto_discente_pessoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_discente
    ADD CONSTRAINT projeto_discente_pessoa_id_fkey FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- Name: projeto_discente projeto_discente_projeto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_discente
    ADD CONSTRAINT projeto_discente_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES public.projeto(id);


--
-- Name: projeto projeto_edicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT projeto_edicao_id_fkey FOREIGN KEY (edicao_id) REFERENCES public.edicao(id);


--
-- Name: projeto projeto_importado_de_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT projeto_importado_de_fkey FOREIGN KEY (importado_de) REFERENCES public.importacao_lote(id);


--
-- Name: projeto projeto_instituicao_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto
    ADD CONSTRAINT projeto_instituicao_id_fkey FOREIGN KEY (instituicao_id) REFERENCES public.instituicao(id);


--
-- Name: projeto_orientador projeto_orientador_pessoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_orientador
    ADD CONSTRAINT projeto_orientador_pessoa_id_fkey FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- Name: projeto_orientador projeto_orientador_projeto_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.projeto_orientador
    ADD CONSTRAINT projeto_orientador_projeto_id_fkey FOREIGN KEY (projeto_id) REFERENCES public.projeto(id);


--
-- Name: usuario usuario_comite_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_comite_id_fkey FOREIGN KEY (comite_id) REFERENCES public.comite(id);


--
-- Name: usuario usuario_pessoa_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.usuario
    ADD CONSTRAINT usuario_pessoa_id_fkey FOREIGN KEY (pessoa_id) REFERENCES public.pessoa(id);


--
-- PostgreSQL database dump complete
--


