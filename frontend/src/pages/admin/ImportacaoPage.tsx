import { useRef, useState, type FormEvent, type ReactNode } from "react";
import { useMutation, useQuery } from "@tanstack/react-query";

import { edicoesApi } from "../../api/edicoes";
import { importacoesApi } from "../../api/importacoes";
import { ApiError } from "../../api/client";
import { Badge, type BadgeTone } from "../../components/ui/Badge";
import { Button } from "../../components/ui/Button";
import { Callout } from "../../components/ui/Callout";
import { SelectField } from "../../components/ui/Fields";
import { PageHeader } from "../../components/ui/PageHeader";
import { Title } from "../../components/ui/Title";
import type {
  ImportacaoMapeamentoCommand,
  ImportacaoPreviewResponse,
  ImportacaoResultadoResponse,
  StatusImportacaoItem,
} from "../../types/api";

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

export function ImportacaoPage() {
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
        title="Importação de projetos"
        description="Suba uma planilha (CSV) com aluno x trabalho — as colunas não precisam ter um nome fixo, você mapeia na próxima etapa."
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
