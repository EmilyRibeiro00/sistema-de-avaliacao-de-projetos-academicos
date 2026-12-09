-- H2 não aceita múltiplas cláusulas ADD COLUMN separadas por vírgula no mesmo ALTER TABLE (Postgres aceita) —
-- por isso essa cópia usa um ALTER TABLE por coluna. Ver a versão Postgres para o comentário completo.
ALTER TABLE importacao_lote ADD COLUMN nome_arquivo VARCHAR(255);
ALTER TABLE importacao_lote ADD COLUMN conteudo_arquivo TEXT;
