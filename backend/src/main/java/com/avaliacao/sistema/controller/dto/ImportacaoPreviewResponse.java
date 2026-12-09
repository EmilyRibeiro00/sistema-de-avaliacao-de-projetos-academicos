package com.avaliacao.sistema.controller.dto;

import java.util.List;
import java.util.Map;

/** Devolvido depois do upload: colunas detectadas no cabeçalho e as primeiras linhas, para o admin mapear os campos. */
public record ImportacaoPreviewResponse(
    Long loteId,
    String nomeArquivo,
    List<String> colunas,
    List<Map<String, String>> linhasPreview,
    int totalLinhas
) {
}
