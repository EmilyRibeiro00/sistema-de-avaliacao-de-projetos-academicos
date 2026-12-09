package com.avaliacao.sistema.controller;

import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.multipart;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.avaliacao.sistema.controller.dto.ImportacaoPreviewResponse;
import com.avaliacao.sistema.controller.dto.ImportacaoResultadoResponse;
import com.avaliacao.sistema.entity.enums.UsuarioTipo;
import com.avaliacao.sistema.service.ImportacaoProjetoService;
import com.avaliacao.sistema.service.dto.ImportacaoProjetosMapeamentoCommand;
import com.fasterxml.jackson.databind.ObjectMapper;
import java.util.List;
import java.util.Map;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.mock.web.MockMultipartFile;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.RequestPostProcessor;

@WebMvcTest(controllers = ImportacaoProjetoController.class)
@Import(WebSecurityTestConfig.class)
class ImportacaoProjetoControllerTest {

    static final String API = "/api/importacoes/projetos";

    @Autowired MockMvc mvc;
    @Autowired ObjectMapper objectMapper;
    @MockBean ImportacaoProjetoService service;

    RequestPostProcessor comoAdmin;
    RequestPostProcessor comoAvaliador;

    @BeforeEach
    void setUp() {
        comoAdmin = ControllerTestSupport.como(ControllerTestSupport.usuario(1, UsuarioTipo.ADMIN));
        comoAvaliador = ControllerTestSupport.como(ControllerTestSupport.usuario(2, UsuarioTipo.AVALIADOR));
    }

    private MockMultipartFile arquivoCsv() {
        return new MockMultipartFile("arquivo", "projetos.csv", "text/csv",
            "chave,titulo,aluno\nT1,Projeto A,Fulano\n".getBytes());
    }

    @Test
    void previewComoAdminRetorna200ComColunas() throws Exception {
        when(service.iniciarPreview(eq(10L), eq("projetos.csv"), any(), eq(1L)))
            .thenReturn(new ImportacaoPreviewResponse(5L, "projetos.csv", List.of("chave", "titulo", "aluno"),
                List.of(Map.of("chave", "T1", "titulo", "Projeto A", "aluno", "Fulano")), 1));

        mvc.perform(multipart(API + "/preview").file(arquivoCsv()).param("edicaoId", "10").with(comoAdmin))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.loteId").value(5))
            .andExpect(jsonPath("$.colunas[0]").value("chave"))
            .andExpect(jsonPath("$.totalLinhas").value(1));
    }

    @Test
    void previewComoAvaliadorRetorna403() throws Exception {
        mvc.perform(multipart(API + "/preview").file(arquivoCsv()).param("edicaoId", "10").with(comoAvaliador))
            .andExpect(status().isForbidden());
    }

    @Test
    void previewSemAutenticacaoRetorna401() throws Exception {
        mvc.perform(multipart(API + "/preview").file(arquivoCsv()).param("edicaoId", "10"))
            .andExpect(status().isUnauthorized());
    }

    @Test
    void previewRejeitaXlsxComMensagemClara() throws Exception {
        MockMultipartFile xlsx = new MockMultipartFile("arquivo", "projetos.xlsx",
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet", new byte[]{1, 2, 3});

        mvc.perform(multipart(API + "/preview").file(xlsx).param("edicaoId", "10").with(comoAdmin))
            .andExpect(status().isUnprocessableEntity())
            .andExpect(jsonPath("$.erro").value(org.hamcrest.Matchers.containsString("CSV")));
    }

    @Test
    void confirmarComoAdminRetorna200ComResultado() throws Exception {
        when(service.confirmar(eq(5L), any(ImportacaoProjetosMapeamentoCommand.class), eq(1L)))
            .thenReturn(new ImportacaoResultadoResponse(5L, "projetos.csv", "CONCLUIDO", 1, 1, 0, List.of()));

        String json = objectMapper.writeValueAsString(Map.of(
            "chaveAgrupamento", "chave", "titulo", "titulo", "alunoNome", "aluno"));

        mvc.perform(post(API + "/5/confirmar").with(comoAdmin).contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.status").value("CONCLUIDO"))
            .andExpect(jsonPath("$.totalSucesso").value(1));
    }

    @Test
    void confirmarSemCamposObrigatoriosRetorna400() throws Exception {
        String json = objectMapper.writeValueAsString(Map.of("chaveAgrupamento", "chave"));

        mvc.perform(post(API + "/5/confirmar").with(comoAdmin).contentType(MediaType.APPLICATION_JSON).content(json))
            .andExpect(status().isBadRequest());
    }

    @Test
    void buscarResultadoComoAdminRetorna200() throws Exception {
        when(service.buscarResultado(5L))
            .thenReturn(new ImportacaoResultadoResponse(5L, "projetos.csv", "CONCLUIDO", 1, 1, 0, List.of()));

        mvc.perform(get(API + "/5").with(comoAdmin))
            .andExpect(status().isOk())
            .andExpect(jsonPath("$.loteId").value(5));
    }
}
