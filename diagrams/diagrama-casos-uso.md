# Diagrama de Casos de Uso — SICAC

Mermaid não tem um tipo nativo de diagrama de casos de uso UML; a notação abaixo usa `flowchart` para aproximar a mesma leitura (atores à esquerda, casos de uso agrupados no sistema, relações `include` tracejadas).

```mermaid
flowchart LR
    Avaliador(["Avaliador"])
    Administrador(["Administrador"])

    subgraph SICAC
        UC1(Fazer login)
        UC2(Trocar senha no 1º acesso)
        UC3(Visualizar projetos atribuídos)
        UC4(Preencher avaliação / salvar rascunho)
        UC5(Enviar avaliação final)

        UC6(Gerenciar edições)
        UC7(Gerenciar critérios de avaliação)
        UC8(Cadastrar avaliador)
        UC9(Cadastrar projeto manualmente)
        UC9b(Importar projetos via planilha)
        UC10(Disparar atribuição automática)
        UC11(Reatribuir avaliador manualmente)
        UC12(Reabrir avaliação enviada)
        UC13(Comparar notas entre avaliadores)
        UC14(Gerar relatórios consolidados)
        UC15(Consultar log de auditoria)

        UC16{{Verificar conflito de interesse e elegibilidade por comitê/campus}}
        UC17{{Calcular nota final}}
        UC18{{Resolver comitê/campus não mapeado}}
    end

    Avaliador --> UC1
    Avaliador --> UC2
    Avaliador --> UC3
    Avaliador --> UC4
    Avaliador --> UC5

    Administrador --> UC1
    Administrador --> UC2
    Administrador --> UC6
    Administrador --> UC7
    Administrador --> UC8
    Administrador --> UC9
    Administrador --> UC9b
    Administrador --> UC10
    Administrador --> UC11
    Administrador --> UC12
    Administrador --> UC13
    Administrador --> UC14
    Administrador --> UC15

    UC10 -. include .-> UC16
    UC11 -. include .-> UC16
    UC5 -. include .-> UC17
    UC9 -. include .-> UC18
    UC9b -. include .-> UC18
```

## Notas sobre os casos de uso

- **UC1/UC2 (login e troca de senha)**: avaliador cadastrado pelo admin nasce com senha padrão (`precisaTrocarSenha=true`); `UC2` acontece de forma obrigatória no primeiro acesso e fica disponível de novo depois, por vontade do usuário, pela barra lateral (não é um link de ativação por e-mail; ver [../docs/modelagem-dados.md](../docs/modelagem-dados.md), entidade `Usuario`).
- **UC3 (visualizar projetos atribuídos)**: nunca lista todos os projetos da edição — só os que têm `Atribuicao` ativa para aquele avaliador, e sem dados de autoria (avaliação às cegas).
- **UC4/UC5**: `UC4` pode ser repetido várias vezes (rascunho); `UC5` é definitivo e bloqueia edição posterior pelo avaliador.
- **UC8 (cadastrar avaliador)**: feito um por um pelo admin (`POST /api/admin/avaliadores`), já vinculado a uma edição (fixando o comitê do avaliador e o campus em que atua naquela edição) — não existe importação de avaliadores por arquivo nem por integração externa.
- **UC9/UC9b (cadastro de projeto)**: o admin cadastra manualmente, um de cada vez, **ou** importa em lote a partir de uma planilha CSV de "aluno x trabalho", mapeando as colunas na hora (não existe formato fixo vindo do Sigaa, nem integração direta com ele). Os dois caminhos passam pelo mesmo resolvedor de comitê/campus por nome.
- **UC10/UC11 → UC16**: tanto a atribuição automática quanto a reatribuição manual passam pela checagem de conflito de interesse (avaliador não pode ser orientador nem coautor do projeto) e pela elegibilidade por comitê **e** campus do projeto.
- **UC9/UC9b → UC18**: quando o comitê ou o campus do projeto (nome digitado manualmente, ou vindo da planilha) não bate com nenhum `ComiteAlias`/`CampusAlias` existente, o sistema cria/resolve o registro via `CatalogoService` — no caso da importação, o item correspondente fica com status pendente até o admin mapear.
