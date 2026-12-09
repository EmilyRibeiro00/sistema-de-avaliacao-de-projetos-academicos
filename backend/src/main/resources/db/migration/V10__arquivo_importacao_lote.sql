-- Suporta a importação de projetos a partir de uma planilha (CSV) enviada pelo admin, guardando o
-- conteúdo bruto no próprio lote até a confirmação do mapeamento de colunas (ver ImportacaoProjetoService).
ALTER TABLE importacao_lote
    ADD COLUMN nome_arquivo VARCHAR(255),
    ADD COLUMN conteudo_arquivo TEXT;
