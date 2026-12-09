package com.avaliacao.sistema.controller.dto;

import com.avaliacao.sistema.entity.ImportacaoLote;
import java.util.List;

public record ImportacaoResultadoResponse(
    Long loteId,
    String nomeArquivo,
    String status,
    int totalItens,
    int totalSucesso,
    int totalErro,
    List<ImportacaoItemResponse> itens
) {

    public static ImportacaoResultadoResponse de(ImportacaoLote lote, List<ImportacaoItemResponse> itens) {
        return new ImportacaoResultadoResponse(lote.getId(), lote.getNomeArquivo(), lote.getStatus().name(),
            lote.getTotalItens(), lote.getTotalSucesso(), lote.getTotalErro(), itens);
    }
}
