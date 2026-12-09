import { api } from "./client";
import type { ImportacaoMapeamentoCommand, ImportacaoPreviewResponse, ImportacaoResultadoResponse } from "../types/api";

export const importacoesApi = {
  preview: (edicaoId: number, arquivo: File) => {
    const formData = new FormData();
    formData.append("arquivo", arquivo);
    return api.postForm<ImportacaoPreviewResponse>(`/api/importacoes/projetos/preview?edicaoId=${edicaoId}`, formData);
  },
  confirmar: (loteId: number, mapeamento: ImportacaoMapeamentoCommand) =>
    api.post<ImportacaoResultadoResponse>(`/api/importacoes/projetos/${loteId}/confirmar`, mapeamento),
  buscar: (loteId: number) => api.get<ImportacaoResultadoResponse>(`/api/importacoes/projetos/${loteId}`),
};
