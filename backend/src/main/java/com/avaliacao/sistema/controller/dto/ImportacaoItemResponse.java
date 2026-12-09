package com.avaliacao.sistema.controller.dto;

import com.avaliacao.sistema.entity.ImportacaoItem;

public record ImportacaoItemResponse(
    Long id, String referenciaExterna, String status, String mensagemErro, Long entidadeResultanteId
) {

    public static ImportacaoItemResponse de(ImportacaoItem item) {
        return new ImportacaoItemResponse(item.getId(), item.getReferenciaExterna(), item.getStatus().name(),
            item.getMensagemErro(), item.getEntidadeResultanteId());
    }
}
