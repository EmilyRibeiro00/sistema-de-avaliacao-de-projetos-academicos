package com.avaliacao.sistema.controller;

import com.avaliacao.sistema.controller.dto.ImportacaoPreviewResponse;
import com.avaliacao.sistema.controller.dto.ImportacaoResultadoResponse;
import com.avaliacao.sistema.exception.RegraNegocioException;
import com.avaliacao.sistema.security.UsuarioPrincipal;
import com.avaliacao.sistema.service.ImportacaoProjetoService;
import com.avaliacao.sistema.service.dto.ImportacaoProjetosMapeamentoCommand;
import jakarta.validation.Valid;
import java.io.IOException;
import java.nio.charset.StandardCharsets;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.multipart.MultipartFile;

@RestController
@RequestMapping("/api/importacoes/projetos")
@RequiredArgsConstructor
public class ImportacaoProjetoController {

    private final ImportacaoProjetoService service;

    @PostMapping(value = "/preview", consumes = MediaType.MULTIPART_FORM_DATA_VALUE)
    public ImportacaoPreviewResponse preview(@RequestParam Long edicaoId,
                                              @RequestParam MultipartFile arquivo,
                                              @AuthenticationPrincipal UsuarioPrincipal admin) throws IOException {
        String conteudo = lerConteudoTexto(arquivo);
        return service.iniciarPreview(edicaoId, arquivo.getOriginalFilename(), conteudo, admin.getId());
    }

    @PostMapping("/{loteId}/confirmar")
    public ImportacaoResultadoResponse confirmar(@PathVariable Long loteId,
                                                  @Valid @RequestBody ImportacaoProjetosMapeamentoCommand mapeamento,
                                                  @AuthenticationPrincipal UsuarioPrincipal admin) {
        return service.confirmar(loteId, mapeamento, admin.getId());
    }

    @GetMapping("/{loteId}")
    public ImportacaoResultadoResponse buscar(@PathVariable Long loteId) {
        return service.buscarResultado(loteId);
    }

    // Tenta UTF-8 primeiro; se virar caractere de substituição (sinal de que não era UTF-8), cai para
    // Latin-1 — comum em CSV exportado do Excel em pt-BR sem escolher "CSV UTF-8" explicitamente.
    private String lerConteudoTexto(MultipartFile arquivo) throws IOException {
        if (arquivo.isEmpty()) {
            throw new RegraNegocioException("Arquivo vazio");
        }
        String nome = arquivo.getOriginalFilename();
        if (nome != null && (nome.toLowerCase().endsWith(".xlsx") || nome.toLowerCase().endsWith(".xls"))) {
            throw new RegraNegocioException("Formato .xlsx/.xls ainda não é suportado — exporte a planilha como CSV antes de enviar");
        }
        byte[] bytes = arquivo.getBytes();
        String utf8 = new String(bytes, StandardCharsets.UTF_8);
        String conteudo = utf8.indexOf('�') >= 0 ? new String(bytes, StandardCharsets.ISO_8859_1) : utf8;
        return conteudo.startsWith("﻿") ? conteudo.substring(1) : conteudo;
    }
}
