# 🧪 GUIA DE VALIDAÇÃO - DATA WAREHOUSE ENRIQUECIDO

## ✅ Validação da Sintaxe SQL

```sql
-- 1. VERIFICAR SE O ARQUIVO ESTÁ SEM ERROS DE SINTAXE
-- Execute o script completo:
SOURCE 02_sql_scripts/01_criar_dw.sql;

-- Se aparecer ✓ no final, a criação foi bem-sucedida
```

---

## 📊 Validação das Dimensões

```sql
-- 1. Contar registros em cada dimensão
SELECT 'dim_tempo' as tabela, COUNT(*) as registros FROM dim_tempo
UNION ALL
SELECT 'dim_cliente', COUNT(*) FROM dim_cliente
UNION ALL
SELECT 'dim_produto', COUNT(*) FROM dim_produto
UNION ALL
SELECT 'dim_loja', COUNT(*) FROM dim_loja
UNION ALL
SELECT 'dim_regiao', COUNT(*) FROM dim_regiao
UNION ALL
SELECT 'dim_conta_bancaria', COUNT(*) FROM dim_conta_bancaria
UNION ALL
SELECT 'dim_medico', COUNT(*) FROM dim_medico
UNION ALL
SELECT 'dim_instrutor', COUNT(*) FROM dim_instrutor
UNION ALL
SELECT 'dim_curso', COUNT(*) FROM dim_curso
UNION ALL
SELECT 'dim_motorista', COUNT(*) FROM dim_motorista
UNION ALL
SELECT 'dim_veiculo', COUNT(*) FROM dim_veiculo
UNION ALL
SELECT 'dim_plano_telecom', COUNT(*) FROM dim_plano_telecom;

-- 2. Verificar estrutura de uma dimensão enriquecida
DESCRIBE dim_cliente;
-- Verificar se tem campos como: churn_risk_score, lifetime_value, segmento_rfm, idade (GENERATED)

-- 3. Verificar GENERATED COLUMN funcionando
SELECT cliente_id, data_nascimento, idade 
FROM dim_cliente 
LIMIT 5;
-- idade deve ser calculada automaticamente

-- 4. Verificar índices
SHOW INDEXES FROM dim_cliente;
-- Deve mostrar 15+ índices (UK, FK, status, data_criacao, etc)

-- 5. Verificar campos de auditoria
SELECT cliente_id, data_criacao, data_atualizacao, data_inativacao 
FROM dim_cliente 
LIMIT 5;
```

---

## 📊 Validação dos Fatos

```sql
-- 1. Contar registros em cada fato
SELECT 'fato_vendas' as tabela, COUNT(*) as registros FROM fato_vendas
UNION ALL
SELECT 'fato_transacoes_bancarias', COUNT(*) FROM fato_transacoes_bancarias
UNION ALL
SELECT 'fato_consultas_saude', COUNT(*) FROM fato_consultas_saude
UNION ALL
SELECT 'fato_inscricoes_educacao', COUNT(*) FROM fato_inscricoes_educacao
UNION ALL
SELECT 'fato_entregas_logistica', COUNT(*) FROM fato_entregas_logistica
UNION ALL
SELECT 'fato_consumo_telecom', COUNT(*) FROM fato_consumo_telecom;

-- 2. Verificar estrutura de um fato enriquecido
DESCRIBE fato_vendas;
-- Verificar se tem campos como: 
-- numero_venda (UNIQUE), desconto_valor, desconto_percentual, 
-- margem_bruta, tipo_pagamento, custo_frete, etc

-- 3. Verificar integridade referencial (Foreign Keys)
-- Deve retornar 0 (sem registros órfãos)
SELECT COUNT(*) AS orfaos
FROM fato_vendas
WHERE cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
  OR produto_id NOT IN (SELECT produto_id FROM dim_produto)
  OR loja_id NOT IN (SELECT loja_id FROM dim_loja)
  OR tempo_id NOT IN (SELECT tempo_id FROM dim_tempo);

-- 4. Verificar campos de negócio
SELECT 
  venda_id, numero_venda, preco_total, desconto_percentual, 
  valor_liquido, margem_bruta, tipo_pagamento, devolvido
FROM fato_vendas 
LIMIT 5;
```

---

## 🔍 Validação das Views

```sql
-- 1. Listar todas as views criadas
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.VIEWS 
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY TABLE_NAME;

-- Deve mostrar 8 views: vw_resumo_clientes, vw_performance_regiao, vw_analise_fraude, 
-- vw_analise_rfm, vw_analise_saude, vw_analise_educacao, vw_analise_logistica, vw_analise_telecom

-- 2. Testar cada view
SELECT * FROM vw_resumo_clientes LIMIT 5;
SELECT * FROM vw_performance_regiao LIMIT 5;
SELECT * FROM vw_analise_fraude LIMIT 5;
SELECT * FROM vw_analise_rfm LIMIT 5;
SELECT * FROM vw_analise_saude LIMIT 5;
SELECT * FROM vw_analise_educacao LIMIT 5;
SELECT * FROM vw_analise_logistica LIMIT 5;
SELECT * FROM vw_analise_telecom LIMIT 5;

-- Se todas retornarem resultados sem erro, as views estão funcionando
```

---

## 🎯 Validação de Campos Específicos

### dim_cliente - RFM Segmentation
```sql
-- Verificar distribuição RFM
SELECT segmento_rfm, COUNT(*) as total_clientes
FROM dim_cliente
GROUP BY segmento_rfm
ORDER BY total_clientes DESC;
```

### dim_cliente - Churn Risk
```sql
-- Verificar distribuição de risco de churn
SELECT 
  CASE 
    WHEN churn_risk_score IS NULL THEN 'Não Calculado'
    WHEN churn_risk_score < 0.3 THEN 'Baixo'
    WHEN churn_risk_score < 0.7 THEN 'Médio'
    ELSE 'Alto'
  END as risco_churn,
  COUNT(*) as total_clientes
FROM dim_cliente
GROUP BY risco_churn;
```

### fato_vendas - Margens
```sql
-- Verificar cálculo de margens
SELECT 
  COUNT(*) as total_vendas,
  AVG(margem_bruta_perc) as margem_media,
  MIN(margem_bruta_perc) as margem_minima,
  MAX(margem_bruta_perc) as margem_maxima
FROM fato_vendas
WHERE margem_bruta_perc IS NOT NULL;
```

### fato_transacoes_bancarias - Fraude
```sql
-- Verificar detecção de fraude
SELECT 
  status_transacao,
  COUNT(*) as total,
  SUM(CASE WHEN eh_transacao_suspeita = 1 THEN 1 ELSE 0 END) as suspeitas,
  SUM(CASE WHEN fraude_confirmada = 1 THEN 1 ELSE 0 END) as fraudes
FROM fato_transacoes_bancarias
GROUP BY status_transacao;
```

### fato_inscricoes_educacao - Conclusão
```sql
-- Verificar taxa de conclusão de cursos
SELECT 
  COUNT(*) as total_inscricoes,
  SUM(CASE WHEN concluido = 1 THEN 1 ELSE 0 END) as concluidas,
  ROUND(100.0 * SUM(CASE WHEN concluido = 1 THEN 1 ELSE 0 END) / COUNT(*), 2) as taxa_conclusao_pct
FROM fato_inscricoes_educacao;
```

### fato_entregas_logistica - SLA
```sql
-- Verificar cumprimento de SLA
SELECT 
  sla_status,
  COUNT(*) as total,
  AVG(horas_atraso) as atraso_medio_horas,
  AVG(distancia_km) as distancia_media_km
FROM fato_entregas_logistica
GROUP BY sla_status;
```

### fato_consumo_telecom - Churn Risk
```sql
-- Verificar propensão de churn em telecom
SELECT 
  CASE 
    WHEN propensao_churn_score < 0.3 THEN 'Baixo'
    WHEN propensao_churn_score < 0.7 THEN 'Médio'
    ELSE 'Alto'
  END as risco_churn,
  COUNT(*) as periodos,
  AVG(receita_mensal) as receita_media
FROM fato_consumo_telecom
WHERE propensao_churn_score IS NOT NULL
GROUP BY risco_churn;
```

---

## 📈 Validação de Performance

```sql
-- 1. Tamanho total do banco de dados
SELECT 
  SUM(ROUND(((data_length + index_length) / 1024 / 1024), 2)) AS size_mb
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE();

-- 2. Tamanho por tabela
SELECT 
  TABLE_NAME, 
  ROUND(((data_length + index_length) / 1024 / 1024), 2) AS size_mb
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = DATABASE()
ORDER BY (data_length + index_length) DESC;

-- 3. Número de campos por tabela
SELECT 
  TABLE_NAME,
  COUNT(*) as num_fields
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
GROUP BY TABLE_NAME
ORDER BY num_fields DESC;

-- 4. Verificar integridade das FOREIGN KEYS
SELECT 
  CONSTRAINT_NAME,
  TABLE_NAME,
  COLUMN_NAME,
  REFERENCED_TABLE_NAME,
  REFERENCED_COLUMN_NAME
FROM INFORMATION_SCHEMA.KEY_COLUMN_USAGE
WHERE TABLE_SCHEMA = DATABASE()
  AND REFERENCED_TABLE_NAME IS NOT NULL
ORDER BY TABLE_NAME;
```

---

## 🔄 Validação de Relacionamentos

```sql
-- Verificar se todas as FK estão válidas (sem órfãos)
-- Todas as queries abaixo devem retornar 0

-- fato_vendas
SELECT COUNT(*) AS orfaos FROM fato_vendas 
WHERE tempo_id NOT IN (SELECT tempo_id FROM dim_tempo) 
   OR cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
   OR produto_id NOT IN (SELECT produto_id FROM dim_produto)
   OR loja_id NOT IN (SELECT loja_id FROM dim_loja);

-- fato_transacoes_bancarias
SELECT COUNT(*) FROM fato_transacoes_bancarias
WHERE tempo_id NOT IN (SELECT tempo_id FROM dim_tempo)
   OR cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
   OR conta_id NOT IN (SELECT conta_id FROM dim_conta_bancaria);

-- fato_consultas_saude
SELECT COUNT(*) FROM fato_consultas_saude
WHERE tempo_id NOT IN (SELECT tempo_id FROM dim_tempo)
   OR cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
   OR medico_id NOT IN (SELECT medico_id FROM dim_medico);

-- fato_inscricoes_educacao
SELECT COUNT(*) FROM fato_inscricoes_educacao
WHERE tempo_id NOT IN (SELECT tempo_id FROM dim_tempo)
   OR cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
   OR curso_id NOT IN (SELECT curso_id FROM dim_curso)
   OR instrutor_id NOT IN (SELECT instrutor_id FROM dim_instrutor);

-- fato_entregas_logistica
SELECT COUNT(*) FROM fato_entregas_logistica
WHERE tempo_id NOT IN (SELECT tempo_id FROM dim_tempo)
   OR cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
   OR veiculo_id NOT IN (SELECT veiculo_id FROM dim_veiculo)
   OR motorista_id NOT IN (SELECT motorista_id FROM dim_motorista);

-- fato_consumo_telecom
SELECT COUNT(*) FROM fato_consumo_telecom
WHERE tempo_id NOT IN (SELECT tempo_id FROM dim_tempo)
   OR cliente_id NOT IN (SELECT cliente_id FROM dim_cliente)
   OR plano_id NOT IN (SELECT plano_id FROM dim_plano_telecom);
```

---

## 🎓 Validação de Dados Enriquecidos

```sql
-- 1. Campos de auditoria preenchidos
SELECT 
  TABLE_NAME,
  SUM(CASE WHEN COLUMN_NAME = 'data_criacao' THEN 1 ELSE 0 END) as tem_data_criacao,
  SUM(CASE WHEN COLUMN_NAME = 'data_atualizacao' THEN 1 ELSE 0 END) as tem_data_atualizacao
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
GROUP BY TABLE_NAME
HAVING SUM(CASE WHEN COLUMN_NAME IN ('data_criacao', 'data_atualizacao') THEN 1 ELSE 0 END) > 0
ORDER BY TABLE_NAME;

-- 2. Campos JSON funcionando
SELECT 
  TABLE_NAME,
  COLUMN_NAME,
  COLUMN_TYPE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND COLUMN_TYPE = 'json'
ORDER BY TABLE_NAME;

-- 3. GENERATED COLUMNS funcionando
SELECT 
  TABLE_NAME,
  COLUMN_NAME,
  GENERATION_EXPRESSION
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = DATABASE()
  AND GENERATION_EXPRESSION IS NOT NULL
ORDER BY TABLE_NAME;

-- 4. Índices criados (mínimo 35)
SELECT COUNT(*) as total_indices
FROM INFORMATION_SCHEMA.STATISTICS
WHERE TABLE_SCHEMA = DATABASE()
  AND INDEX_NAME != 'PRIMARY';
-- Deve retornar >= 35
```

---

## 📋 Checklist de Validação

- [ ] Script `01_criar_dw.sql` executou sem erros
- [ ] 12 dimensões criadas com sucesso
- [ ] 6 tabelas de fato criadas com sucesso  
- [ ] 8 views analíticas criadas com sucesso
- [ ] Todas as foreign keys validadas (0 órfãos)
- [ ] Campos de auditoria em todas as tabelas
- [ ] Campos de risco/churn calculáveis
- [ ] JSON fields funcionando (certificacoes, idiomas, etc)
- [ ] GENERATED COLUMNS calculando idade automaticamente
- [ ] Índices criados (mínimo 35)
- [ ] 500+ campos total no DW
- [ ] Views retornam dados sem erro

---

## 🚀 Próximos Passos

Após validar tudo com sucesso:

1. **Conectar ao Power BI**
   - Use: MySQL ODBC Driver ou MySQL Connector/NET
   - Connection String: `Server=localhost;Database=alcada_dw;Uid=root;Pwd=****;`

2. **Criar Medidas DAX**
   - Usar campos pré-calculados (lifetime_value, churn_risk_score, margem_bruta)
   - Criar medidas de contagem/soma nos fatos

3. **Configurar Dashboards**
   - Usar as 8 views como fonte de dados
   - Criar visualizações por unidade de negócio

4. **Monitorar Crescimento**
   - Executar queries de tamanho mensal
   - Otimizar índices conforme crescimento

---

✅ **Data Warehouse Enriquecido Validado e Pronto para Produção!**

