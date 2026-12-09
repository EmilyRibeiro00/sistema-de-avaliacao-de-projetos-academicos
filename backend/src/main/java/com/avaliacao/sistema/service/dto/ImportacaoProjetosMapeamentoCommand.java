package com.avaliacao.sistema.service.dto;

import jakarta.validation.constraints.NotBlank;

/**
 * Nome das colunas do arquivo (como vieram no cabeçalho do CSV) que correspondem a cada campo do
 * sistema. {@code chaveAgrupamento} é a coluna que identifica o trabalho (ex.: um ID do Sigaa, ou o
 * próprio título) — várias linhas com o mesmo valor nessa coluna viram um único Projeto, uma por aluno.
 */
public record ImportacaoProjetosMapeamentoCommand(
    @NotBlank String chaveAgrupamento,
    @NotBlank String titulo,
    @NotBlank String alunoNome,
    String conteudoTecnico,
    String alunoEmail,
    String alunoCpf,
    String alunoPapel,
    String orientadorNome,
    String comiteNome,
    String campusNome,
    String instituicaoNome,
    String sigaaId
) {
}
