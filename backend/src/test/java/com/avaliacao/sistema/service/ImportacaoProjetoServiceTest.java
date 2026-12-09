package com.avaliacao.sistema.service;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.avaliacao.sistema.entity.Campus;
import com.avaliacao.sistema.entity.Comite;
import com.avaliacao.sistema.entity.Edicao;
import com.avaliacao.sistema.entity.ImportacaoItem;
import com.avaliacao.sistema.entity.ImportacaoLote;
import com.avaliacao.sistema.entity.Pessoa;
import com.avaliacao.sistema.entity.Projeto;
import com.avaliacao.sistema.entity.ProjetoDiscente;
import com.avaliacao.sistema.entity.ProjetoOrientador;
import com.avaliacao.sistema.entity.enums.EdicaoStatus;
import com.avaliacao.sistema.entity.enums.ImportacaoItemStatus;
import com.avaliacao.sistema.entity.enums.ImportacaoLoteStatus;
import com.avaliacao.sistema.entity.enums.ProjetoDiscentePapel;
import com.avaliacao.sistema.exception.RegraNegocioException;
import com.avaliacao.sistema.repository.ImportacaoItemRepository;
import com.avaliacao.sistema.repository.ImportacaoLoteRepository;
import com.avaliacao.sistema.repository.PessoaRepository;
import com.avaliacao.sistema.repository.ProjetoDiscenteRepository;
import com.avaliacao.sistema.repository.ProjetoOrientadorRepository;
import com.avaliacao.sistema.repository.ProjetoRepository;
import com.avaliacao.sistema.repository.UsuarioRepository;
import com.avaliacao.sistema.service.dto.ImportacaoProjetosMapeamentoCommand;
import java.util.Optional;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.mockito.junit.jupiter.MockitoSettings;
import org.mockito.quality.Strictness;

@ExtendWith(MockitoExtension.class)
@MockitoSettings(strictness = Strictness.LENIENT)
class ImportacaoProjetoServiceTest {

    @Mock ImportacaoLoteRepository loteRepository;
    @Mock ImportacaoItemRepository itemRepository;
    @Mock ProjetoRepository projetoRepository;
    @Mock ProjetoDiscenteRepository projetoDiscenteRepository;
    @Mock ProjetoOrientadorRepository projetoOrientadorRepository;
    @Mock UsuarioRepository usuarioRepository;
    @Mock PessoaRepository pessoaRepository;
    @Mock CatalogoService catalogoService;
    @Mock EdicaoService edicaoService;
    @Mock AuditoriaService auditoriaService;

    ProjetoService projetoService;
    ImportacaoProjetoService service;

    private static final String CSV = """
        chave,titulo,conteudo,aluno,email,cpf,papel,orientador,comite,campus,instituicao,sigaa
        T1,Projeto A,Resumo A,Joao Silva,joao@x.br,,AUTOR,Prof. Ana,Comite X,Campus Y,,SIGAA-1
        T1,Projeto A,,Maria Souza,,,COAUTOR,,,,,
        T2,Projeto B,Resumo B,Pedro Lima,,,,,,,,SIGAA-2
        """;

    @BeforeEach
    void setUp() {
        projetoService = new ProjetoService(projetoRepository, projetoDiscenteRepository, pessoaRepository,
            catalogoService, edicaoService, auditoriaService);
        service = new ImportacaoProjetoService(loteRepository, itemRepository, projetoRepository,
            projetoDiscenteRepository, projetoOrientadorRepository, usuarioRepository, projetoService,
            catalogoService, edicaoService, auditoriaService);

        when(edicaoService.buscar(1L)).thenReturn(TestData.edicao(1L, EdicaoStatus.ATIVA, 1));
        when(loteRepository.save(any(ImportacaoLote.class))).thenAnswer(i -> i.getArgument(0));
        when(projetoRepository.save(any(Projeto.class))).thenAnswer(i -> i.getArgument(0));
        when(projetoDiscenteRepository.save(any(ProjetoDiscente.class))).thenAnswer(i -> i.getArgument(0));
        when(projetoOrientadorRepository.save(any(ProjetoOrientador.class))).thenAnswer(i -> i.getArgument(0));
        when(pessoaRepository.save(any(Pessoa.class))).thenAnswer(i -> i.getArgument(0));
        when(itemRepository.saveAll(any())).thenAnswer(i -> i.getArgument(0));
        when(projetoRepository.findBySigaaIdAndEdicaoId(any(), any())).thenReturn(Optional.empty());
    }

    private ImportacaoLote lote(String conteudo) {
        ImportacaoLote lote = new ImportacaoLote();
        lote.setId(10L);
        lote.setEdicao(TestData.edicao(1L, EdicaoStatus.ATIVA, 1));
        lote.setStatus(ImportacaoLoteStatus.RECEBIDO);
        lote.setConteudoArquivo(conteudo);
        when(loteRepository.findById(10L)).thenReturn(Optional.of(lote));
        return lote;
    }

    private ImportacaoProjetosMapeamentoCommand mapaCompleto() {
        return new ImportacaoProjetosMapeamentoCommand("chave", "titulo", "aluno", "conteudo", "email", "cpf",
            "papel", "orientador", "comite", "campus", "instituicao", "sigaa");
    }

    @Test
    void previewLeCabecalhoEContaLinhas() {
        var resposta = service.iniciarPreview(1L, "projetos.csv", CSV, 1L);

        assertThat(resposta.colunas()).containsExactly("chave", "titulo", "conteudo", "aluno", "email", "cpf",
            "papel", "orientador", "comite", "campus", "instituicao", "sigaa");
        assertThat(resposta.totalLinhas()).isEqualTo(3);
        assertThat(resposta.linhasPreview()).hasSize(3);
    }

    @Test
    void previewRejeitaArquivoSoComCabecalho() {
        assertThatThrownBy(() -> service.iniciarPreview(1L, "vazio.csv", "chave,titulo\n", 1L))
            .isInstanceOf(RegraNegocioException.class);
    }

    @Test
    void previewRejeitaEdicaoEncerrada() {
        org.mockito.Mockito.doThrow(new RegraNegocioException("Edição encerrada é somente leitura"))
            .when(edicaoService).garantirEditavel(any());

        assertThatThrownBy(() -> service.iniciarPreview(1L, "projetos.csv", CSV, 1L))
            .isInstanceOf(RegraNegocioException.class)
            .hasMessageContaining("encerrada");
    }

    @Test
    void confirmarAgrupaLinhasPelaChaveECriaUmProjetoPorGrupo() {
        lote(CSV);
        Comite comite = TestData.comite(1L);
        Campus campus = TestData.campus(1L);
        when(catalogoService.resolverComite("Comite X")).thenReturn(comite);
        when(catalogoService.resolverCampus("Campus Y")).thenReturn(campus);

        var resultado = service.confirmar(10L, mapaCompleto(), 7L);

        assertThat(resultado.totalItens()).isEqualTo(2);
        assertThat(resultado.totalSucesso()).isEqualTo(2);
        assertThat(resultado.totalErro()).isZero();
        assertThat(resultado.status()).isEqualTo("CONCLUIDO");

        var captor = ArgumentCaptor.forClass(Projeto.class);
        verify(projetoRepository, org.mockito.Mockito.times(2)).save(captor.capture());
        Projeto projetoA = captor.getAllValues().stream().filter(p -> "SIGAA-1".equals(p.getSigaaId())).findFirst().orElseThrow();
        assertThat(projetoA.getTitulo()).isEqualTo("Projeto A");
        assertThat(projetoA.getComite()).isSameAs(comite);
        assertThat(projetoA.getCampus()).isSameAs(campus);
    }

    @Test
    void confirmarAtribuiAutorNaPrimeiraLinhaECoautorNoResto() {
        lote(CSV);

        service.confirmar(10L, mapaCompleto(), 7L);

        var captor = ArgumentCaptor.forClass(ProjetoDiscente.class);
        verify(projetoDiscenteRepository, org.mockito.Mockito.times(3)).save(captor.capture());
        var discentesProjetoA = captor.getAllValues().stream()
            .filter(d -> d.getPessoa().getNome().equals("Joao Silva") || d.getPessoa().getNome().equals("Maria Souza"))
            .toList();
        assertThat(discentesProjetoA).extracting(d -> d.getPessoa().getNome(), ProjetoDiscente::getPapel)
            .containsExactlyInAnyOrder(
                org.assertj.core.groups.Tuple.tuple("Joao Silva", ProjetoDiscentePapel.AUTOR),
                org.assertj.core.groups.Tuple.tuple("Maria Souza", ProjetoDiscentePapel.COAUTOR));
    }

    @Test
    void confirmarCriaOrientadorQuandoColunaMapeada() {
        lote(CSV);

        service.confirmar(10L, mapaCompleto(), 7L);

        var captor = ArgumentCaptor.forClass(ProjetoOrientador.class);
        verify(projetoOrientadorRepository).save(captor.capture());
        assertThat(captor.getValue().getPessoa().getNome()).isEqualTo("Prof. Ana");
    }

    @Test
    void confirmarMarcaDuplicadoQuandoSigaaIdJaExisteNaEdicao() {
        lote(CSV);
        when(projetoRepository.findBySigaaIdAndEdicaoId("SIGAA-1", 1L)).thenReturn(Optional.of(new Projeto()));

        var resultado = service.confirmar(10L, mapaCompleto(), 7L);

        assertThat(resultado.totalSucesso()).isEqualTo(1);
        assertThat(resultado.totalErro()).isZero();
        assertThat(resultado.status()).isEqualTo("CONCLUIDO");
        var itemDuplicado = resultado.itens().stream().filter(i -> "SIGAA-1".equals(i.referenciaExterna()) || "T1".equals(i.referenciaExterna())).findFirst();
        // referenciaExterna é a chave de agrupamento (T1), não o sigaaId
        assertThat(resultado.itens()).anyMatch(i -> i.status().equals("IGNORADO_DUPLICADO"));
    }

    @Test
    void confirmarRegistraErroQuandoLinhaSemChaveDeAgrupamento() {
        String csvComLinhaSemChave = """
            chave,titulo,aluno
            T1,Projeto A,Joao Silva
            ,Projeto Sem Chave,Alguem
            """;
        lote(csvComLinhaSemChave);
        var mapa = new ImportacaoProjetosMapeamentoCommand("chave", "titulo", "aluno", null, null, null, null, null, null, null, null, null);

        var resultado = service.confirmar(10L, mapa, 7L);

        assertThat(resultado.totalItens()).isEqualTo(2);
        assertThat(resultado.totalSucesso()).isEqualTo(1);
        assertThat(resultado.totalErro()).isEqualTo(1);
        assertThat(resultado.status()).isEqualTo("CONCLUIDO_COM_ERROS");
    }

    @Test
    void confirmarRejeitaColunaMapeadaQueNaoExisteNoArquivo() {
        lote(CSV);
        var mapaInvalido = new ImportacaoProjetosMapeamentoCommand("coluna-inexistente", "titulo", "aluno",
            null, null, null, null, null, null, null, null, null);

        assertThatThrownBy(() -> service.confirmar(10L, mapaInvalido, 7L))
            .isInstanceOf(RegraNegocioException.class)
            .hasMessageContaining("coluna-inexistente");
    }

    @Test
    void confirmarRejeitaLoteJaProcessado() {
        ImportacaoLote lote = lote(CSV);
        lote.setStatus(ImportacaoLoteStatus.CONCLUIDO);

        assertThatThrownBy(() -> service.confirmar(10L, mapaCompleto(), 7L))
            .isInstanceOf(RegraNegocioException.class)
            .hasMessageContaining("já foi processado");
    }

    @Test
    void confirmarGravaAuditoria() {
        lote(CSV);

        service.confirmar(10L, mapaCompleto(), 7L);

        verify(auditoriaService).registrar(org.mockito.ArgumentMatchers.eq(7L),
            org.mockito.ArgumentMatchers.eq("PROJETOS_IMPORTADOS_DE_ARQUIVO"),
            org.mockito.ArgumentMatchers.eq("ImportacaoLote"), any(), any());
    }

    @Test
    void buscarResultadoDevolveItensDoLote() {
        ImportacaoLote lote = lote(CSV);
        ImportacaoItem item = new ImportacaoItem();
        item.setId(1L);
        item.setStatus(ImportacaoItemStatus.SUCESSO);
        when(itemRepository.findByLoteId(10L)).thenReturn(java.util.List.of(item));

        var resultado = service.buscarResultado(10L);

        assertThat(resultado.itens()).hasSize(1);
        assertThat(lote.getId()).isEqualTo(10L);
    }
}
