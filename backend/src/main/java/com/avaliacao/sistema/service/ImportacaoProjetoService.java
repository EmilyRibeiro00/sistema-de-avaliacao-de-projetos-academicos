package com.avaliacao.sistema.service;

import com.avaliacao.sistema.controller.dto.ImportacaoItemResponse;
import com.avaliacao.sistema.controller.dto.ImportacaoPreviewResponse;
import com.avaliacao.sistema.controller.dto.ImportacaoResultadoResponse;
import com.avaliacao.sistema.entity.ImportacaoItem;
import com.avaliacao.sistema.entity.ImportacaoLote;
import com.avaliacao.sistema.entity.Pessoa;
import com.avaliacao.sistema.entity.Projeto;
import com.avaliacao.sistema.entity.ProjetoDiscente;
import com.avaliacao.sistema.entity.ProjetoOrientador;
import com.avaliacao.sistema.entity.enums.ImportacaoItemStatus;
import com.avaliacao.sistema.entity.enums.ImportacaoLoteOrigem;
import com.avaliacao.sistema.entity.enums.ImportacaoLoteStatus;
import com.avaliacao.sistema.entity.enums.ImportacaoLoteTipo;
import com.avaliacao.sistema.entity.enums.ProjetoDiscentePapel;
import com.avaliacao.sistema.entity.enums.ProjetoStatus;
import com.avaliacao.sistema.exception.EntidadeNaoEncontradaException;
import com.avaliacao.sistema.exception.RegraNegocioException;
import com.avaliacao.sistema.repository.ImportacaoItemRepository;
import com.avaliacao.sistema.repository.ImportacaoLoteRepository;
import com.avaliacao.sistema.repository.ProjetoDiscenteRepository;
import com.avaliacao.sistema.repository.ProjetoOrientadorRepository;
import com.avaliacao.sistema.repository.ProjetoRepository;
import com.avaliacao.sistema.repository.UsuarioRepository;
import com.avaliacao.sistema.service.dto.ImportacaoProjetosMapeamentoCommand;
import java.io.IOException;
import java.io.StringReader;
import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import lombok.RequiredArgsConstructor;
import org.apache.commons.csv.CSVFormat;
import org.apache.commons.csv.CSVRecord;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Importa projetos a partir de uma planilha CSV cujas colunas não são conhecidas de antemão (não existe
 * uma planilha-padrão do Sigaa ainda): o admin sobe o arquivo, o backend devolve as colunas detectadas
 * no cabeçalho + uma prévia, o admin escolhe qual coluna é qual campo (ver
 * {@link ImportacaoProjetosMapeamentoCommand}) e só então o arquivo é processado de verdade.
 *
 * "Aluno x trabalho" normalmente é uma linha por aluno: linhas com o mesmo valor na coluna
 * chaveAgrupamento viram um único Projeto, com um ProjetoDiscente por linha do grupo.
 */
@Service
@RequiredArgsConstructor
public class ImportacaoProjetoService {

    private static final int LINHAS_PREVIEW = 5;

    private final ImportacaoLoteRepository loteRepository;
    private final ImportacaoItemRepository itemRepository;
    private final ProjetoRepository projetoRepository;
    private final ProjetoDiscenteRepository projetoDiscenteRepository;
    private final ProjetoOrientadorRepository projetoOrientadorRepository;
    private final UsuarioRepository usuarioRepository;
    private final ProjetoService projetoService;
    private final CatalogoService catalogoService;
    private final EdicaoService edicaoService;
    private final AuditoriaService auditoriaService;

    @Transactional
    public ImportacaoPreviewResponse iniciarPreview(Long edicaoId, String nomeArquivo, String conteudoCsv, Long adminId) {
        var edicao = edicaoService.buscar(edicaoId);
        edicaoService.garantirEditavel(edicao);

        CsvDocumento documento = parsear(conteudoCsv);
        if (documento.linhas().isEmpty()) {
            throw new RegraNegocioException("O arquivo não tem nenhuma linha de dados (só o cabeçalho, ou está vazio)");
        }

        ImportacaoLote lote = new ImportacaoLote();
        lote.setTipo(ImportacaoLoteTipo.PROJETOS_ARQUIVO);
        lote.setEdicao(edicao);
        lote.setOrigem(ImportacaoLoteOrigem.UPLOAD_MANUAL);
        lote.setStatus(ImportacaoLoteStatus.RECEBIDO);
        lote.setNomeArquivo(nomeArquivo);
        lote.setConteudoArquivo(conteudoCsv);
        lote.setTotalItens(documento.linhas().size());
        lote.setIniciadoEm(Instant.now());
        lote.setUsuario(usuarioRepository.getReferenceById(adminId));
        ImportacaoLote salvo = loteRepository.save(lote);

        List<Map<String, String>> preview = documento.linhas().stream().limit(LINHAS_PREVIEW).toList();
        return new ImportacaoPreviewResponse(salvo.getId(), nomeArquivo, documento.colunas(), preview, documento.linhas().size());
    }

    @Transactional
    public ImportacaoResultadoResponse confirmar(Long loteId, ImportacaoProjetosMapeamentoCommand mapa, Long adminId) {
        ImportacaoLote lote = buscarLote(loteId);
        if (lote.getStatus() != ImportacaoLoteStatus.RECEBIDO) {
            throw new RegraNegocioException("Este lote já foi processado (status atual: " + lote.getStatus() + ")");
        }

        CsvDocumento documento = parsear(lote.getConteudoArquivo());
        validarMapeamento(documento.colunas(), mapa);

        Agrupamento agrupamento = agrupar(documento.linhas(), mapa.chaveAgrupamento());

        int sucesso = 0;
        int erro = agrupamento.linhasSemChave();
        List<ImportacaoItem> itens = new ArrayList<>();
        for (int i = 0; i < agrupamento.linhasSemChave(); i++) {
            ImportacaoItem semChave = new ImportacaoItem();
            semChave.setLote(lote);
            semChave.setReferenciaExterna("(linha sem valor em \"" + mapa.chaveAgrupamento() + "\")");
            semChave.setStatus(ImportacaoItemStatus.ERRO);
            semChave.setMensagemErro("Coluna de agrupamento \"" + mapa.chaveAgrupamento() + "\" vazia nesta linha");
            itens.add(semChave);
        }
        for (var grupo : agrupamento.grupos().entrySet()) {
            ImportacaoItem item = new ImportacaoItem();
            item.setLote(lote);
            item.setReferenciaExterna(grupo.getKey());
            try {
                Projeto projeto = criarProjetoDoGrupo(lote, grupo.getValue(), mapa, adminId);
                item.setStatus(ImportacaoItemStatus.SUCESSO);
                item.setEntidadeResultanteId(projeto.getId());
                sucesso++;
            } catch (DuplicadoException e) {
                item.setStatus(ImportacaoItemStatus.IGNORADO_DUPLICADO);
                item.setMensagemErro(e.getMessage());
            } catch (RegraNegocioException e) {
                item.setStatus(ImportacaoItemStatus.ERRO);
                item.setMensagemErro(e.getMessage());
                erro++;
            }
            itens.add(item);
        }
        itemRepository.saveAll(itens);

        lote.setTotalItens(itens.size());
        lote.setTotalSucesso(sucesso);
        lote.setTotalErro(erro);
        lote.setStatus(erro == 0 ? ImportacaoLoteStatus.CONCLUIDO
            : (sucesso == 0 ? ImportacaoLoteStatus.FALHOU : ImportacaoLoteStatus.CONCLUIDO_COM_ERROS));
        lote.setConcluidoEm(Instant.now());
        loteRepository.save(lote);

        auditoriaService.registrar(adminId, "PROJETOS_IMPORTADOS_DE_ARQUIVO", "ImportacaoLote", lote.getId(),
            sucesso + " projeto(s) importado(s), " + erro + " erro(s) de " + itens.size() + " linha(s)/grupo(s)");

        return ImportacaoResultadoResponse.de(lote, itens.stream().map(ImportacaoItemResponse::de).toList());
    }

    @Transactional(readOnly = true)
    public ImportacaoResultadoResponse buscarResultado(Long loteId) {
        ImportacaoLote lote = buscarLote(loteId);
        List<ImportacaoItemResponse> itens = itemRepository.findByLoteId(loteId).stream()
            .map(ImportacaoItemResponse::de).toList();
        return ImportacaoResultadoResponse.de(lote, itens);
    }

    private ImportacaoLote buscarLote(Long loteId) {
        return loteRepository.findById(loteId)
            .orElseThrow(() -> new EntidadeNaoEncontradaException("Lote de importação", loteId));
    }

    private void validarMapeamento(List<String> colunas, ImportacaoProjetosMapeamentoCommand mapa) {
        List<String> mapeadas = List.of(mapa.chaveAgrupamento(), mapa.titulo(), mapa.alunoNome());
        for (String coluna : mapeadas) {
            if (!colunas.contains(coluna)) {
                throw new RegraNegocioException("Coluna mapeada não existe no arquivo: \"" + coluna + "\"");
            }
        }
        for (String opcional : java.util.Arrays.asList(mapa.conteudoTecnico(), mapa.alunoEmail(), mapa.alunoCpf(),
            mapa.alunoPapel(), mapa.orientadorNome(), mapa.comiteNome(), mapa.campusNome(), mapa.instituicaoNome(), mapa.sigaaId())) {
            if (opcional != null && !opcional.isBlank() && !colunas.contains(opcional)) {
                throw new RegraNegocioException("Coluna mapeada não existe no arquivo: \"" + opcional + "\"");
            }
        }
    }

    // LinkedHashMap para preservar a ordem de primeira aparição de cada grupo (mais previsível no relatório final).
    // Linha sem valor na coluna de agrupamento não entra em grupo nenhum — sem isso não dá pra saber a
    // qual trabalho ela pertence, então vira erro individual (ver linhasSemChave) em vez de virar um
    // projeto órfão de uma linha só.
    private Agrupamento agrupar(List<Map<String, String>> linhas, String colunaChave) {
        Map<String, List<Map<String, String>>> grupos = new LinkedHashMap<>();
        int semChave = 0;
        for (Map<String, String> linha : linhas) {
            String chave = valor(linha, colunaChave);
            if (chave.isBlank()) {
                semChave++;
                continue;
            }
            grupos.computeIfAbsent(chave, k -> new ArrayList<>()).add(linha);
        }
        return new Agrupamento(grupos, semChave);
    }

    private record Agrupamento(Map<String, List<Map<String, String>>> grupos, int linhasSemChave) {
    }

    private Projeto criarProjetoDoGrupo(ImportacaoLote lote, List<Map<String, String>> linhasDoGrupo,
                                         ImportacaoProjetosMapeamentoCommand mapa, Long adminId) {
        String titulo = primeiroNaoBranco(linhasDoGrupo, mapa.titulo());
        if (titulo == null) {
            throw new RegraNegocioException("Trabalho sem título (coluna \"" + mapa.titulo() + "\" vazia em todas as linhas)");
        }

        String sigaaIdColuna = mapa.sigaaId();
        String sigaaId = sigaaIdColuna == null || sigaaIdColuna.isBlank() ? null : primeiroNaoBranco(linhasDoGrupo, sigaaIdColuna);
        String sigaaIdFinal = sigaaId == null ? "MANUAL-" + UUID.randomUUID() : sigaaId;

        var edicao = lote.getEdicao();
        if (sigaaId != null && projetoRepository.findBySigaaIdAndEdicaoId(sigaaId, edicao.getId()).isPresent()) {
            throw new DuplicadoException("Já existe um projeto com o identificador \"" + sigaaId + "\" nesta edição");
        }

        Projeto projeto = new Projeto();
        projeto.setEdicao(edicao);
        projeto.setSigaaId(sigaaIdFinal);
        projeto.setTitulo(titulo);
        projeto.setConteudoTecnico(campoOpcional(linhasDoGrupo, mapa.conteudoTecnico()));
        projeto.setComite(catalogoService.resolverComite(campoOpcional(linhasDoGrupo, mapa.comiteNome())));
        projeto.setCampus(catalogoService.resolverCampus(campoOpcional(linhasDoGrupo, mapa.campusNome())));
        projeto.setInstituicao(catalogoService.resolverInstituicao(campoOpcional(linhasDoGrupo, mapa.instituicaoNome())));
        projeto.setStatus(ProjetoStatus.SUBMETIDO);
        projeto.setImportadoDe(lote);
        Projeto salvo = projetoRepository.save(projeto);

        for (int i = 0; i < linhasDoGrupo.size(); i++) {
            Map<String, String> linha = linhasDoGrupo.get(i);
            String nomeAluno = valor(linha, mapa.alunoNome());
            if (nomeAluno.isBlank()) {
                continue; // linha do grupo sem nome de aluno: ignora só essa linha, não o trabalho inteiro
            }
            Pessoa aluno = projetoService.buscarOuCriarPessoa(nomeAluno,
                campoOpcional(List.of(linha), mapa.alunoEmail()), campoOpcional(List.of(linha), mapa.alunoCpf()));

            ProjetoDiscente discente = new ProjetoDiscente();
            discente.setProjeto(salvo);
            discente.setPessoa(aluno);
            discente.setPapel(papelDoAluno(linha, mapa.alunoPapel(), i));
            projetoDiscenteRepository.save(discente);
        }

        String nomeOrientador = campoOpcional(linhasDoGrupo, mapa.orientadorNome());
        if (nomeOrientador != null) {
            Pessoa orientador = projetoService.buscarOuCriarPessoa(nomeOrientador, null, null);
            ProjetoOrientador vinculo = new ProjetoOrientador();
            vinculo.setProjeto(salvo);
            vinculo.setPessoa(orientador);
            projetoOrientadorRepository.save(vinculo);
        }

        return salvo;
    }

    // Se a planilha tiver uma coluna indicando o papel (autor/coautor), usa ela; senão, a primeira linha
    // do grupo (ordem em que aparece no arquivo) é o autor e o resto coautor.
    private ProjetoDiscentePapel papelDoAluno(Map<String, String> linha, String colunaPapel, int indiceNoGrupo) {
        if (colunaPapel != null && !colunaPapel.isBlank()) {
            String valor = valor(linha, colunaPapel).trim().toUpperCase();
            if (valor.startsWith("CO")) {
                return ProjetoDiscentePapel.COAUTOR;
            }
            if (!valor.isBlank()) {
                return ProjetoDiscentePapel.AUTOR;
            }
        }
        return indiceNoGrupo == 0 ? ProjetoDiscentePapel.AUTOR : ProjetoDiscentePapel.COAUTOR;
    }

    private String primeiroNaoBranco(List<Map<String, String>> linhas, String coluna) {
        return campoOpcional(linhas, coluna);
    }

    private String campoOpcional(List<Map<String, String>> linhas, String coluna) {
        if (coluna == null || coluna.isBlank()) {
            return null;
        }
        for (Map<String, String> linha : linhas) {
            String valor = valor(linha, coluna);
            if (!valor.isBlank()) {
                return valor;
            }
        }
        return null;
    }

    private String valor(Map<String, String> linha, String coluna) {
        String valor = linha.get(coluna);
        return valor == null ? "" : valor.trim();
    }

    private CsvDocumento parsear(String conteudo) {
        try (var reader = new StringReader(conteudo);
             var parser = CSVFormat.DEFAULT.builder()
                 .setHeader()
                 .setSkipHeaderRecord(true)
                 .setIgnoreSurroundingSpaces(true)
                 .setTrim(true)
                 .setDelimiter(detectarDelimitador(conteudo))
                 .build()
                 .parse(reader)) {
            List<String> colunas = new ArrayList<>(parser.getHeaderNames());
            List<Map<String, String>> linhas = new ArrayList<>();
            for (CSVRecord registro : parser) {
                linhas.add(registro.toMap());
            }
            return new CsvDocumento(colunas, linhas);
        } catch (IOException e) {
            throw new RegraNegocioException("Não foi possível ler o arquivo como CSV: " + e.getMessage());
        }
    }

    // Excel em pt-BR costuma exportar CSV com ; (porque , é separador decimal); detecta pela primeira linha.
    private char detectarDelimitador(String conteudo) {
        String primeiraLinha = conteudo.lines().findFirst().orElse("");
        long virgulas = primeiraLinha.chars().filter(c -> c == ',').count();
        long pontoVirgulas = primeiraLinha.chars().filter(c -> c == ';').count();
        long tabs = primeiraLinha.chars().filter(c -> c == '\t').count();
        if (pontoVirgulas > virgulas && pontoVirgulas > tabs) {
            return ';';
        }
        if (tabs > virgulas && tabs > pontoVirgulas) {
            return '\t';
        }
        return ',';
    }

    private record CsvDocumento(List<String> colunas, List<Map<String, String>> linhas) {
    }

    private static class DuplicadoException extends RegraNegocioException {
        DuplicadoException(String message) {
            super(message);
        }
    }
}
