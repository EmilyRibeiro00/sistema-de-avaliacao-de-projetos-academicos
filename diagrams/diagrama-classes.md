# Diagrama de Classes — SICAC

Espelha as entidades JPA implementadas em `backend/src/main/java/com/avaliacao/sistema/entity/`. Atributos reduzidos aos campos relevantes para leitura (getters/setters do Lombok omitidos). Detalhe completo de cada campo, incluindo constraints e CHECKs: [../docs/modelagem-dados.md](../docs/modelagem-dados.md).

```mermaid
classDiagram
    class Instituicao {
        +Long id
        +String nome
        +String sigla
    }

    class Pessoa {
        +Long id
        +String nome
        +String cpf
        +String matricula
        +String siape
        +String email
    }

    class Usuario {
        +Long id
        +String senhaHash
        +UsuarioTipo tipo
        +UsuarioStatusAtivacao statusAtivacao
        +Boolean precisaTrocarSenha
    }

    class Comite {
        +Long id
        +String nome
        +String sigla
    }

    class ComiteAlias {
        +Long id
        +String textoOrigem
    }

    class Campus {
        +Long id
        +String nome
        +String sigla
    }

    class CampusAlias {
        +Long id
        +String textoOrigem
    }

    class Edicao {
        +Long id
        +String nome
        +Integer ano
        +EdicaoStatus status
        +Instant dataAbertura
        +Instant dataFechamento
        +Integer minAvaliadoresPorProjeto
        +Integer limiteMaxProjetosPorAvaliador
        +BigDecimal limiteDivergenciaNotas
        +BigDecimal escalaNotaMin
        +BigDecimal escalaNotaMax
        +Boolean ativo
    }

    class Criterio {
        +Long id
        +String nome
        +BigDecimal peso
        +Integer ordem
        +Boolean ativo
    }

    class EdicaoAvaliador {
        +Long id
        +EdicaoAvaliadorStatus status
        +Integer limiteMaxProjetos
    }

    class Projeto {
        +Long id
        +String sigaaId
        +String titulo
        +String conteudoTecnico
        +ProjetoStatus status
        +Boolean ativo
    }

    class ProjetoDiscente {
        +Long id
        +ProjetoDiscentePapel papel
    }

    class ProjetoOrientador {
        +Long id
    }

    class Atribuicao {
        +Long id
        +AtribuicaoStatus status
        +AtribuicaoOrigem origem
        +String motivo
        +Instant createdAt
    }

    class Avaliacao {
        +Long id
        +AvaliacaoStatus status
        +BigDecimal notaFinal
        +Instant dataEnvio
        +Instant reabertaEm
        +String motivoReabertura
    }

    class AvaliacaoNota {
        +Long id
        +BigDecimal nota
    }

    class IntegracaoCredencial {
        +Long id
        +String nome
        +String chaveHash
        +boolean ativo
    }

    class ImportacaoLote {
        +Long id
        +ImportacaoLoteTipo tipo
        +ImportacaoLoteOrigem origem
        +ImportacaoLoteStatus status
        +Integer totalItens
        +Integer totalSucesso
        +Integer totalErro
        +String nomeArquivo
        +String conteudoArquivo
    }

    class ImportacaoItem {
        +Long id
        +String referenciaExterna
        +ImportacaoItemStatus status
        +String mensagemErro
    }

    class LogAuditoria {
        +Long id
        +String acao
        +String entidade
        +Long entidadeId
        +String detalhes
        +Instant dataHora
    }

    Instituicao "0..1" --> "*" Pessoa : possui
    Pessoa "1" --> "0..1" Usuario : login

    Comite "0..1" --> "*" Usuario : "pertence (fixo)"
    Comite "0..1" --> "*" ComiteAlias : resolve
    Campus "0..1" --> "*" CampusAlias : resolve

    Edicao "1" --> "*" Criterio
    Edicao "1" --> "*" Projeto
    Edicao "1" --> "*" EdicaoAvaliador
    Usuario "1" --> "*" EdicaoAvaliador : participa
    Campus "0..1" --> "*" EdicaoAvaliador : "atua (por edição)"

    Comite "0..1" --> "*" Projeto : classifica
    Campus "0..1" --> "*" Projeto : origina

    Projeto "1" --> "*" ProjetoDiscente
    Projeto "1" --> "*" ProjetoOrientador
    Pessoa "1" --> "*" ProjetoDiscente
    Pessoa "1" --> "*" ProjetoOrientador

    Projeto "1" --> "*" Atribuicao
    Usuario "1" --> "*" Atribuicao : avalia
    Atribuicao "1" --> "0..1" Avaliacao

    Avaliacao "1" --> "*" AvaliacaoNota
    Criterio "1" --> "*" AvaliacaoNota

    Edicao "1" --> "*" ImportacaoLote
    ImportacaoLote "1" --> "*" ImportacaoItem
    IntegracaoCredencial "0..1" --> "*" ImportacaoLote

    Usuario "0..1" --> "*" LogAuditoria

    class UsuarioTipo {
        <<enumeration>>
        ADMIN
        AVALIADOR
    }
    class UsuarioStatusAtivacao {
        <<enumeration>>
        PENDENTE_ATIVACAO
        ATIVO
        INATIVO
    }
    class EdicaoStatus {
        <<enumeration>>
        PLANEJADA
        ATIVA
        ENCERRADA
    }
    class ProjetoStatus {
        <<enumeration>>
        SUBMETIDO
        EM_AVALIACAO
        AVALIADO
    }
    class ProjetoDiscentePapel {
        <<enumeration>>
        AUTOR
        COAUTOR
    }
    class AtribuicaoStatus {
        <<enumeration>>
        ATIVA
        CANCELADA
    }
    class AtribuicaoOrigem {
        <<enumeration>>
        AUTOMATICA
        MANUAL
    }
    class AvaliacaoStatus {
        <<enumeration>>
        RASCUNHO
        ENVIADA
    }
```

## Notas sobre o desenho

- **Pessoa vs. Usuario**: separadas de propósito — nem todo `Pessoa` (discente, orientador) tem `Usuario` (login). Só quem acessa o sistema (avaliador, admin) tem os dois. É essa separação que permite checar conflito de interesse comparando IDs de pessoa, mesmo para quem nunca logou.
- **Comite é fixo no avaliador, Campus é por edição**: `Comite` é FK direta em `Usuario` (vale em todas as edições em que o avaliador participar); `Campus` mora em `EdicaoAvaliador` porque o mesmo avaliador pode atuar num campus diferente a cada edição. Não existe mais a antiga tabela de junção `AvaliadorArea` — foi substituída por essa FK direta.
- **Sem token de ativação**: `Usuario` não tem mais `tokenAtivacao`/`tokenAtivacaoExpiraEm` (removidos na `V9`). O fluxo real é senha padrão no cadastro + `precisaTrocarSenha=true`, sem link de ativação por e-mail.
- **Atribuicao → Avaliacao (0..1)**: toda atribuição pode ou não ter uma avaliação associada ainda — vira `1` só depois que o avaliador começa a preencher (mesmo em rascunho).
- **Projeto.instituicao_id, Projeto.comite_id/campus_id e ProjetoDiscente/ProjetoOrientador** não aparecem na visão do avaliador em nenhuma tela — esse corte é feito na camada de serviço/DTO, não neste diagrama de dados.
- **ProjetoDiscente/ProjetoOrientador são N:N sem limite superior**: um projeto tem exatamente um `AUTOR` (índice único parcial no banco) e pode ter vários `COAUTOR` e vários orientadores; uma mesma pessoa pode orientar vários projetos e, com `Usuario` próprio, avaliar projetos diferentes dos que orienta.
- **Edicao.min_avaliadores_por_projeto = 3** por padrão — todo projeto precisa de pelo menos 3 `Atribuicao` ATIVA. A nota do projeto (não modelada como coluna) é a média das `Avaliacao.nota_final` dessas atribuições.
- **`ativo` (V8) em Edicao/Criterio/Projeto**: remoção lógica — "remover" nunca apaga a linha, só marca `ativo=false`.
- **`ImportacaoLote.nomeArquivo`/`conteudoArquivo` (V10)**: guardam o CSV enviado entre o preview (mapeamento de colunas) e a confirmação da importação; só `ImportacaoLoteTipo.PROJETOS_ARQUIVO` tem uso real hoje — `PROJETOS_SIGAA` e `AVALIADORES_ARQUIVO` seguem só modelados, sem controller.
- **`IntegracaoCredencial`** é reservada para uma eventual integração direta com o Sigaa — hoje nenhum fluxo a usa de verdade.
