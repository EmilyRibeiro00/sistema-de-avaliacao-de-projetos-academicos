import { useRef, useState, type FormEvent, type ReactNode } from "react";
import { useMutation, useQuery, useQueryClient } from "@tanstack/react-query";

import { edicoesApi } from "../../api/edicoes";
import { projetosApi } from "../../api/projetos";
import { importacoesApi } from "../../api/importacoes";
import { ApiError } from "../../api/client";
import { Badge, type BadgeTone } from "../../components/ui/Badge";
import { Button } from "../../components/ui/Button";
import { Callout } from "../../components/ui/Callout";
import { Modal } from "../../components/ui/Modal";
import { SelectField, TextArea, TextField } from "../../components/ui/Fields";
import { PageHeader } from "../../components/ui/PageHeader";
import { Title } from "../../components/ui/Title";
import type {
  CadastroProjetoCommand,
  EditarProjetoCommand,
  ImportacaoMapeamentoCommand,
  ImportacaoPreviewResponse,
  ImportacaoResultadoResponse,
  ProjetoResponse,
  StatusImportacaoItem,
  StatusProjeto,
} from "../../types/api";

const STATUS_LABEL: Record<StatusProjeto, string> = {
  SUBMETIDO: "Submetido",
  EM_AVALIACAO: "Em avaliação",
  AVALIADO: "Avaliado",
};
const STATUS_TONE: Record<StatusProjeto, BadgeTone> = {
  SUBMETIDO: "neutral",
  EM_AVALIACAO: "info",
  AVALIADO: "success",
};

export function ProjetosAdminPage() {
  const queryClient = useQueryClient();
  const { data: edicoes } = useQuery({ queryKey: ["edicoes"], queryFn: edicoesApi.listar });
  const { data: projetos, isLoading: carregandoLista } = useQuery({
    queryKey: ["projetos"],
    queryFn: () => projetosApi.listar(),
  });

  const [importando, setImportando] = useState(false);
  const [modalCadastroAberto, setModalCadastroAberto] = useState(false);

  const [erro, setErro] = useState<string | null>(null);
  const formRef = useRef<HTMLFormElement>(null);
  const cadastrar = useMutation({
    mutationFn: (comando: CadastroProjetoCommand) => projetosApi.cadastrar(comando),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["projetos"] });
      formRef.current?.reset();
    },
    onError: (e) => setErro(e instanceof ApiError ? e.message : "Não foi possível cadastrar o projeto."),
  });

  function fecharModalCadastro() {
    setModalCadastroAberto(false);
    setErro(null);
    cadastrar.reset();
    formRef.current?.reset();
  }

  const [projetoEmEdicao, setProjetoEmEdicao] = useState<ProjetoResponse | null>(null);
  const [erroEdicao, setErroEdicao] = useState<string | null>(null);
  const atualizar = useMutation({
    mutationFn: (vars: { id: number; comando: EditarProjetoCommand }) => projetosApi.atualizar(vars.id, vars.comando),
    onSuccess: () => {
      queryClient.invalidateQueries({ queryKey: ["projetos"] });
      setProjetoEmEdicao(null);
    },
    onError: (e) => setErroEdicao(e instanceof ApiError ? e.message : "Não foi possível salvar as alterações."),
  });

  const remover = useMutation({
    mutationFn: (id: number) => projetosApi.remover(id),
    onSuccess: () => queryClient.invalidateQueries({ queryKey: ["projetos"] }),
    onError: (e) => window.alert(e instanceof ApiError ? e.message : "Não foi possível remover o projeto."),
  });

  function onSubmit(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErro(null);
    const dados = new FormData(event.currentTarget);
    cadastrar.mutate({
      edicaoId: Number(dados.get("edicaoId")),
      sigaaId: String(dados.get("sigaaId") || "") || undefined,
      titulo: String(dados.get("titulo")),
      conteudoTecnico: String(dados.get("conteudoTecnico")),
      comiteNome: String(dados.get("comiteNome") || "") || undefined,
      campusNome: String(dados.get("campusNome") || "") || undefined,
      instituicaoNome: String(dados.get("instituicao") || "") || undefined,
      autorNome: String(dados.get("autorNome")),
      autorEmail: String(dados.get("autorEmail") || "") || undefined,
      autorCpf: String(dados.get("autorCpf") || "") || undefined,
    });
  }

  function onSubmitEditar(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroEdicao(null);
    if (!projetoEmEdicao) return;
    const dados = new FormData(event.currentTarget);
    atualizar.mutate({
      id: projetoEmEdicao.id,
      comando: {
        titulo: String(dados.get("titulo")),
        conteudoTecnico: String(dados.get("conteudoTecnico")),
        comiteNome: String(dados.get("comiteNome") || "") || undefined,
        campusNome: String(dados.get("campusNome") || "") || undefined,
        instituicaoNome: String(dados.get("instituicao") || "") || undefined,
      },
    });
  }

  if (importando) {
    return <ImportacaoWizard onVoltar={() => setImportando(false)} />;
  }

  return (
    <>
      <PageHeader
        eyebrow="GESTÃO"
        title="Projetos"
        description="Cadastre manualmente um projeto numa edição, ou importe vários de uma vez por planilha."
        action={
          <div style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
            <Button variant="success" icon="plus" onClick={() => setModalCadastroAberto(true)}>
              Cadastrar projeto
            </Button>
            <Button variant="secondary" icon="upload" onClick={() => setImportando(true)}>
              Importar planilha
            </Button>
          </div>
        }
      />

      <Callout tone="info" title="Isto não é a importação do Sigaa">
        Não existe integração direta com o Sigaa ainda. "Cadastrar projeto" cria um projeto de cada vez, direto no
        banco; "Importar planilha" cria vários de uma vez a partir de um CSV (aluno x trabalho) exportado
        manualmente.
      </Callout>

      <section className="card" style={{ marginTop: 18 }}>
        <div className="card-head">
          <div>
            <Title level={2}>Todos os projetos</Title>
            <p>Edite os dados ou remova um projeto (removido fica inativo, os dados não são apagados).</p>
          </div>
          <Badge tone="neutral">{projetos?.length ?? 0} projetos</Badge>
        </div>
        <div className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Projeto</th>
                <th>Comitê</th>
                <th>Campus</th>
                <th>Status</th>
                <th>Ações</th>
              </tr>
            </thead>
            <tbody>
              {carregandoLista && (
                <tr>
                  <td colSpan={5}>Carregando...</td>
                </tr>
              )}
              {projetos?.length === 0 && (
                <tr>
                  <td colSpan={5}>Nenhum projeto cadastrado ainda.</td>
                </tr>
              )}
              {projetos?.map((p) => (
                <tr key={p.id}>
                  <td>
                    <strong>{p.titulo}</strong>
                    <small>#{p.id} · {p.sigaaId}</small>
                  </td>
                  <td>{p.comite ?? "—"}</td>
                  <td>{p.campus ?? "—"}</td>
                  <td>
                    <Badge tone={STATUS_TONE[p.status]}>{STATUS_LABEL[p.status]}</Badge>
                  </td>
                  <td style={{ display: "flex", gap: 8, flexWrap: "wrap" }}>
                    <Button
                      variant="ghost"
                      icon="edit"
                      onClick={() => {
                        setErroEdicao(null);
                        setProjetoEmEdicao(p);
                      }}
                    >
                      Editar
                    </Button>
                    <Button
                      variant="ghost"
                      icon="trash"
                      disabled={remover.isPending}
                      onClick={() => {
                        if (window.confirm(`Remover o projeto "${p.titulo}"? Ele fica inativo, mas os dados são mantidos.`)) {
                          remover.mutate(p.id);
                        }
                      }}
                    >
                      Remover
                    </Button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      {modalCadastroAberto && (
        <Modal
          title="Cadastrar projeto"
          onClose={fecharModalCadastro}
          actionLabel={cadastrar.isPending ? "Cadastrando..." : "Cadastrar projeto"}
          submitFormId="form-cadastro-projeto"
          actionDisabled={cadastrar.isPending}
        >
          <form id="form-cadastro-projeto" ref={formRef} onSubmit={onSubmit} className="form-stack">
            <div className="form-grid">
              <SelectField label="Edição" name="edicaoId" required>
                <option value="">Selecione...</option>
                {edicoes?.map((e) => (
                  <option key={e.id} value={e.id}>
                    {e.nome} · {e.ano}
                  </option>
                ))}
              </SelectField>
              <TextField label="Identificador (opcional)" name="sigaaId" placeholder="Gerado automaticamente se vazio" />
            </div>
            <TextField label="Título" name="titulo" placeholder="Título do projeto" required />
            <TextArea label="Conteúdo técnico" name="conteudoTecnico" placeholder="Resumo técnico do projeto" required />
            <div className="form-grid">
              <TextField label="Comitê" name="comiteNome" placeholder="Ex.: Comitê de Tecnologia (opcional)" />
              <TextField label="Campus" name="campusNome" placeholder="Ex.: Campus Bacanga (opcional)" />
            </div>
            <TextField label="Instituição" name="instituicao" placeholder="Ex.: UFMA (opcional)" />
            <div className="form-grid">
              <TextField label="Nome do autor" name="autorNome" placeholder="Ex.: Maria Autora" required />
              <TextField label="E-mail do autor" name="autorEmail" type="email" placeholder="Opcional" />
            </div>
            <TextField label="CPF do autor" name="autorCpf" placeholder="Opcional — reaproveita a pessoa se já existir" />
            {erro && <Callout tone="danger" title={erro} />}
            {cadastrar.isSuccess && (
              <Callout tone="success" title={`Projeto #${cadastrar.data.id} cadastrado`}>
                Status: {cadastrar.data.status}. Use o ID <code>{cadastrar.data.id}</code> em Atribuições ou Consolidação.
              </Callout>
            )}
          </form>
        </Modal>
      )}

      {projetoEmEdicao && (
        <Modal
          title={`Editar "${projetoEmEdicao.titulo}"`}
          onClose={() => setProjetoEmEdicao(null)}
          actionLabel={atualizar.isPending ? "Salvando..." : "Salvar alterações"}
          submitFormId="form-editar-projeto"
          actionDisabled={atualizar.isPending}
        >
          <form id="form-editar-projeto" onSubmit={onSubmitEditar} className="form-stack">
            <TextField label="Título" name="titulo" defaultValue={projetoEmEdicao.titulo} required />
            <TextArea label="Conteúdo técnico" name="conteudoTecnico" defaultValue={projetoEmEdicao.conteudoTecnico} required />
            <div className="form-grid">
              <TextField label="Comitê" name="comiteNome" defaultValue={projetoEmEdicao.comite ?? ""} />
              <TextField label="Campus" name="campusNome" defaultValue={projetoEmEdicao.campus ?? ""} />
            </div>
            <TextField label="Instituição" name="instituicao" defaultValue={projetoEmEdicao.instituicao ?? ""} />
            {erroEdicao && <Callout tone="danger" title={erroEdicao} />}
            {projetoEmEdicao.status === "AVALIADO" && (
              <Callout tone="warning" title="Este projeto já tem avaliações enviadas">
                Editar o comitê ou o campus não muda atribuições já feitas.
              </Callout>
            )}
          </form>
        </Modal>
      )}
    </>
  );
}

type Etapa = "upload" | "mapear" | "resultado";

const STATUS_ITEM_LABEL: Record<StatusImportacaoItem, string> = {
  SUCESSO: "Importado",
  ERRO: "Erro",
  IGNORADO_DUPLICADO: "Duplicado (ignorado)",
  PENDENTE_MAPEAMENTO: "Pendente",
};
const STATUS_ITEM_TONE: Record<StatusImportacaoItem, BadgeTone> = {
  SUCESSO: "success",
  ERRO: "danger",
  IGNORADO_DUPLICADO: "warning",
  PENDENTE_MAPEAMENTO: "neutral",
};

// Campos que o sistema precisa pra montar um Projeto + seus alunos a partir da planilha — cada um vira
// um <select> na etapa de mapeamento, com as colunas detectadas no arquivo como opções.
const CAMPOS_OBRIGATORIOS: { campo: keyof ImportacaoMapeamentoCommand; label: string; hint?: string }[] = [
  { campo: "chaveAgrupamento", label: "Identificador do trabalho", hint: "Linhas com o mesmo valor viram um único projeto (ex.: ID do Sigaa, ou o próprio título)" },
  { campo: "titulo", label: "Título do trabalho" },
  { campo: "alunoNome", label: "Nome do aluno" },
];
const CAMPOS_OPCIONAIS: { campo: keyof ImportacaoMapeamentoCommand; label: string; hint?: string }[] = [
  { campo: "conteudoTecnico", label: "Resumo / conteúdo técnico" },
  { campo: "alunoEmail", label: "E-mail do aluno" },
  { campo: "alunoCpf", label: "CPF do aluno" },
  { campo: "alunoPapel", label: "Papel do aluno", hint: "Valores tipo \"autor\"/\"coautor\" na própria coluna; sem isso, a 1ª linha do grupo vira autor e o resto coautor" },
  { campo: "orientadorNome", label: "Nome do orientador" },
  { campo: "comiteNome", label: "Comitê" },
  { campo: "campusNome", label: "Campus" },
  { campo: "instituicaoNome", label: "Instituição" },
  { campo: "sigaaId", label: "ID do Sigaa", hint: "Evita duplicar se reimportar o mesmo arquivo" },
];

function ImportacaoWizard({ onVoltar }: { onVoltar: () => void }) {
  const queryClient = useQueryClient();
  const { data: edicoes } = useQuery({ queryKey: ["edicoes"], queryFn: edicoesApi.listar });
  const [etapa, setEtapa] = useState<Etapa>("upload");
  const [preview, setPreview] = useState<ImportacaoPreviewResponse | null>(null);
  const [resultado, setResultado] = useState<ImportacaoResultadoResponse | null>(null);
  const uploadFormRef = useRef<HTMLFormElement>(null);

  const [erroUpload, setErroUpload] = useState<string | null>(null);
  const enviarArquivo = useMutation({
    mutationFn: (vars: { edicaoId: number; arquivo: File }) => importacoesApi.preview(vars.edicaoId, vars.arquivo),
    onSuccess: (resposta) => {
      setPreview(resposta);
      setEtapa("mapear");
    },
    onError: (e) => setErroUpload(e instanceof ApiError ? e.message : "Não foi possível ler o arquivo."),
  });

  const [erroMapeamento, setErroMapeamento] = useState<string | null>(null);
  const confirmarMapeamento = useMutation({
    mutationFn: (mapeamento: ImportacaoMapeamentoCommand) => importacoesApi.confirmar(preview!.loteId, mapeamento),
    onSuccess: (resposta) => {
      queryClient.invalidateQueries({ queryKey: ["projetos"] });
      setResultado(resposta);
      setEtapa("resultado");
    },
    onError: (e) => setErroMapeamento(e instanceof ApiError ? e.message : "Não foi possível confirmar a importação."),
  });

  function onSubmitUpload(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroUpload(null);
    const dados = new FormData(event.currentTarget);
    const edicaoId = Number(dados.get("edicaoId"));
    const arquivo = dados.get("arquivo");
    if (!(arquivo instanceof File) || arquivo.size === 0) {
      setErroUpload("Selecione um arquivo CSV.");
      return;
    }
    enviarArquivo.mutate({ edicaoId, arquivo });
  }

  function onSubmitMapeamento(event: FormEvent<HTMLFormElement>) {
    event.preventDefault();
    setErroMapeamento(null);
    const dados = new FormData(event.currentTarget);
    const valor = (campo: string) => String(dados.get(campo) || "") || undefined;
    confirmarMapeamento.mutate({
      chaveAgrupamento: String(dados.get("chaveAgrupamento")),
      titulo: String(dados.get("titulo")),
      alunoNome: String(dados.get("alunoNome")),
      conteudoTecnico: valor("conteudoTecnico"),
      alunoEmail: valor("alunoEmail"),
      alunoCpf: valor("alunoCpf"),
      alunoPapel: valor("alunoPapel"),
      orientadorNome: valor("orientadorNome"),
      comiteNome: valor("comiteNome"),
      campusNome: valor("campusNome"),
      instituicaoNome: valor("instituicaoNome"),
      sigaaId: valor("sigaaId"),
    });
  }

  function recomecar() {
    setEtapa("upload");
    setPreview(null);
    setResultado(null);
    setErroUpload(null);
    setErroMapeamento(null);
    enviarArquivo.reset();
    confirmarMapeamento.reset();
    uploadFormRef.current?.reset();
  }

  return (
    <>
      <PageHeader
        eyebrow="GESTÃO"
        title="Importar projetos por planilha"
        description="Suba uma planilha (CSV) com aluno x trabalho — as colunas não precisam ter um nome fixo, você mapeia na próxima etapa."
        action={
          <Button variant="ghost" icon="arrow" onClick={onVoltar}>
            Voltar aos projetos
          </Button>
        }
      />

      {etapa === "upload" && (
        <section className="card">
          <div className="card-head">
            <div>
              <Title level={2}>1. Enviar arquivo</Title>
              <p>Uma linha por aluno. O sistema detecta as colunas do cabeçalho e deixa você escolher qual é qual.</p>
            </div>
          </div>
          <form ref={uploadFormRef} onSubmit={onSubmitUpload} className="modal-body">
            <div className="form-grid">
              <SelectField label="Edição de destino" name="edicaoId" required>
                <option value="">Selecione...</option>
                {edicoes?.map((e) => (
                  <option key={e.id} value={e.id}>
                    {e.nome} · {e.ano}
                  </option>
                ))}
              </SelectField>
              <div className="br-input">
                <label htmlFor="arquivo">
                  Arquivo CSV
                  <span className="required-mark"> *</span>
                </label>
                <input id="arquivo" name="arquivo" type="file" accept=".csv,text/csv" required />
                <small className="field-hint">Excel/Google Sheets: exporte como "CSV" antes de enviar (.xlsx ainda não é suportado).</small>
              </div>
            </div>
            <Button type="submit" icon="upload" disabled={enviarArquivo.isPending}>
              {enviarArquivo.isPending ? "Lendo arquivo..." : "Continuar"}
            </Button>
            {erroUpload && <Callout tone="danger" title={erroUpload} />}
          </form>
        </section>
      )}

      {etapa === "mapear" && preview && (
        <section className="card">
          <div className="card-head">
            <div>
              <Title level={2}>2. Mapear colunas</Title>
              <p>
                <code>{preview.nomeArquivo}</code> · {preview.totalLinhas} linha(s) detectada(s). Escolha qual coluna do
                arquivo corresponde a cada campo abaixo.
              </p>
            </div>
            <Button variant="ghost" icon="arrow" onClick={recomecar}>
              Trocar arquivo
            </Button>
          </div>

          <div className="table-wrap" style={{ marginBottom: 18 }}>
            <table>
              <thead>
                <tr>
                  {preview.colunas.map((coluna) => (
                    <th key={coluna}>{coluna}</th>
                  ))}
                </tr>
              </thead>
              <tbody>
                {preview.linhasPreview.map((linha, i) => (
                  <tr key={i}>
                    {preview.colunas.map((coluna) => (
                      <td key={coluna}>{linha[coluna] || "—"}</td>
                    ))}
                  </tr>
                ))}
              </tbody>
            </table>
          </div>

          <form onSubmit={onSubmitMapeamento} className="modal-body">
            <Title level={3}>Campos obrigatórios</Title>
            <div className="form-grid">
              {CAMPOS_OBRIGATORIOS.map(({ campo, label, hint }) => (
                <ColunaSelect key={campo} campo={campo} label={label} hint={hint} colunas={preview.colunas} required />
              ))}
            </div>
            <Title level={3}>Campos opcionais</Title>
            <div className="form-grid">
              {CAMPOS_OPCIONAIS.map(({ campo, label, hint }) => (
                <ColunaSelect key={campo} campo={campo} label={label} hint={hint} colunas={preview.colunas} />
              ))}
            </div>
            <Button type="submit" icon="check" disabled={confirmarMapeamento.isPending}>
              {confirmarMapeamento.isPending ? "Importando..." : "Confirmar e importar"}
            </Button>
            {erroMapeamento && <Callout tone="danger" title={erroMapeamento} />}
          </form>
        </section>
      )}

      {etapa === "resultado" && resultado && (
        <section className="card">
          <div className="card-head">
            <div>
              <Title level={2}>3. Resultado</Title>
              <p><code>{resultado.nomeArquivo}</code> · lote #{resultado.loteId}</p>
            </div>
            <Button icon="upload" onClick={recomecar}>
              Nova importação
            </Button>
          </div>
          <div style={{ display: "flex", gap: 12, marginBottom: 18, flexWrap: "wrap" }}>
            <Badge tone="neutral">{resultado.totalItens} linha(s)/grupo(s)</Badge>
            <Badge tone="success">{resultado.totalSucesso} importado(s)</Badge>
            <Badge tone={resultado.totalErro > 0 ? "danger" : "neutral"}>{resultado.totalErro} erro(s)</Badge>
          </div>
          <div className="table-wrap">
            <table>
              <thead>
                <tr>
                  <th>Trabalho (chave)</th>
                  <th>Status</th>
                  <th>Detalhe</th>
                </tr>
              </thead>
              <tbody>
                {resultado.itens.map((item) => (
                  <tr key={item.id}>
                    <td>{item.referenciaExterna}</td>
                    <td>
                      <Badge tone={STATUS_ITEM_TONE[item.status]}>{STATUS_ITEM_LABEL[item.status]}</Badge>
                    </td>
                    <td>{item.mensagemErro ?? (item.entidadeResultanteId ? `Projeto #${item.entidadeResultanteId}` : "—")}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        </section>
      )}
    </>
  );
}

function ColunaSelect({
  campo,
  label,
  hint,
  colunas,
  required,
}: {
  campo: string;
  label: string;
  hint?: ReactNode;
  colunas: string[];
  required?: boolean;
}) {
  return (
    <div className="br-select-native">
      <SelectField label={label} name={campo} required={required}>
        <option value="">{required ? "Selecione..." : "(não mapeado)"}</option>
        {colunas.map((coluna) => (
          <option key={coluna} value={coluna}>
            {coluna}
          </option>
        ))}
      </SelectField>
      {hint && <small className="field-hint">{hint}</small>}
    </div>
  );
}
