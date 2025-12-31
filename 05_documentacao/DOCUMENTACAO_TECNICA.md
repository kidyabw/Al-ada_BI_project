# DOCUMENTAÇÃO TÉCNICA
# PROJETO BI - GRUPO ALÇADA EMPREENDIMENTOS

## 1. ARQUITETURA DO PROJETO

### 1.1 Visão Geral
O projeto de Business Intelligence do Grupo Alçada integra dados de 6 unidades de negócio em um Data Warehouse centralizado modelo ESTRELA, possibilitando análises corporativas consolidadas através de dashboards no Power BI.

### 1.2 Fluxo de Dados
```
FONTES → ETL → DATA WAREHOUSE → POWER BI → DASHBOARDS
 (6)      ↓         (Estrela)      ↓        (7)
        CSV      Dimensões + Fatos  DAX
```

## 2. ESTRUTURA DO DATA WAREHOUSE

### 2.1 Modelo Estrela (Star Schema)

#### Dimensões:
- **dim_tempo**: Calendário 2020-2025 (2.192 registros)
- **dim_cliente**: Master Data de clientes unificados
- **dim_produto**: Produtos do segmento Retail
- **dim_loja**: Lojas do segmento Retail
- **dim_regiao**: Regiões geográficas
- **dim_conta_bancaria**: Contas bancárias
- **dim_medico**: Profissionais da Saúde
- **dim_instrutor**: Professores e Instrutores
- **dim_veiculo**: Frota de Logística
- **dim_motorista**: Motoristas e Entregadores
- **dim_plano_telecom**: Planos de Serviços

#### Tabelas Fato:
1. **fato_vendas**: Transações de Retail
   - Campos: quantidade, valor_bruto, margem, ticket_médio
   - Agregação: Por loja, cliente, produto, tempo

2. **fato_transacoes_bancarias**: Movimentações Banco
   - Campos: valor, tipo, score_fraude, saldo
   - Agregação: Por conta, cliente, tempo

3. **fato_consultas_saude**: Atendimentos Saúde
   - Campos: tempo_espera, valor, reincidência, diagnóstico
   - Agregação: Por médico, paciente, especialidade

4. **fato_inscricoes_educacao**: Matrículas Educação
   - Campos: nota_final, taxa_conclusão, avaliação
   - Agregação: Por instrutor, curso, aluno

5. **fato_entregas_logistica**: Transportes
   - Campos: dias_atraso, distância, eficiência
   - Agregação: Por motorista, veículo, rota

6. **fato_consumo_telecom**: Uso de Serviços
   - Campos: minutos_chamadas, GB_consumido, valor
   - Agregação: Por cliente, plano, período

### 2.2 Integração Master Data

Cliente Unificado (dim_cliente) integra:
- Clientes Retail
- Correntistas Banco
- Pacientes Saúde
- Alunos Educação
- Assinantes Telecom

Matching por: Nome, Email, Telefone (com validação)

## 3. PIPELINE ETL

### 3.1 Fases do ETL

#### Fase 1: EXTRAÇÃO (E)
- Fonte: Arquivos CSV
- Frequência: Daily/Incremental
- Validação: Tipagem, Ranges

#### Fase 2: TRANSFORMAÇÃO (T)
- Limpeza: Duplicatas, Nulos, Formatos
- Enriquecimento: Cálculos, Agregações
- Validação: Regras de Negócio

#### Fase 3: CARGA (L)
- Destino: SQL Server (alcada_dw)
- Modo: Upsert (Update/Insert)
- Auditoria: Timestamp data_carga

### 3.2 Transformações Específicas por Segmento

#### RETAIL
✓ Remoção de duplicatas por id_venda
✓ Cálculo de margem bruta (venda_liquida - custo)
✓ Ticket médio por loja e período
✓ Segmentação RFM com 12 categorias:
  - Champions (R≥4, F≥4, M≥4)
  - Loyal Customers
  - Potential Loyalists
  - High Value
  - Recent Customers
  - At Risk
  - Need Attention

#### BANCO
✓ Score de risco de fraude (0-100):
  - Valor alto: +25
  - Múltiplas transações: +20
  - Transferência: +15
  - Recusada: +30
  - Marked as suspicious: +35
✓ Classificação: Baixo (<25), Médio (25-50), Alto (50-75), Crítico (>75)
✓ Saldo diário incremental por conta

#### SAÚDE
✓ Tempo médio de espera por especialidade
✓ Períodos de pico identificados
✓ Reincidência de pacientes (consultas por paciente)
✓ Tipos: Novo, Ocasional, Regular, Frequente
✓ Periodicidade de atendimentos

#### EDUCAÇÃO
✓ Taxa de conclusão por curso
✓ Nota média por curso e instrutor
✓ Segmentação etária: 18-25, 26-35, 36-50, 50+
✓ Desempenho por faixa etária
✓ Avaliação de instrutores

#### LOGÍSTICA
✓ Dias de atraso vs data prevista
✓ Taxa de atraso por motorista
✓ KPI Eficiência = (1 - taxa_atraso%) × (frete/distância)
✓ Rotas ineficientes (Top 10)
✓ Consumo por categoria de entrega

#### TELECOM
✓ Score de churn (0-100):
  - Cancelado: +100
  - Sem uso: +40
  - Novo (<3 meses): +20
  - Uso baixo recente: +30
  - Cliente antigo (>24 meses): -10
✓ Rentabilidade por plano
✓ Margem de lucro por plano

## 4. DASHBOARDS POWER BI

### Dashboard 1: FINANCEIRO CONSOLIDADO
- **KPIs**: Receita Total, Crescimento YOY, Margem Média
- **Gráficos**: 
  - Receita por Negócio (% stacked)
  - Evolução Mensal (linha)
  - Comparação YoY (barras)
- **Filtros**: Período, Negócio, Região

### Dashboard 2: VENDAS (RETAIL)
- **KPIs**: Ticket Médio, Margem Bruta %, Lojas Ativas
- **Gráficos**:
  - Ticket Médio por Loja (mapa)
  - Top 10 Produtos (barras)
  - Margem por Categoria (pizza)
  - Análise RFM (scatter)
- **Filtros**: Data, Loja, Categoria

### Dashboard 3: BANCÁRIO
- **KPIs**: Volume de Transações, Taxa de Fraude %, Score Médio
- **Gráficos**:
  - Transações Normais vs Suspeitas (barras)
  - Score de Risco (gauge)
  - Evolução de Depósitos/Levantamentos (area)
  - Distribuição de Risco (pie chart)
- **Filtros**: Período, Agência, Tipo Conta

### Dashboard 4: MÉDICO/SAÚDE
- **KPIs**: Consultas Totais, Tempo Médio Espera, Pacientes
- **Gráficos**:
  - Tempo de Espera por Especialidade (barras)
  - Heatmap de Horários de Pico
  - Volume por Unidade (mapa)
  - Reincidência (gauge percentual)
- **Filtros**: Período, Especialidade, Unidade

### Dashboard 5: EDUCACIONAL
- **KPIs**: Taxa Conclusão %, Alunos Ativos, Nota Média
- **Gráficos**:
  - Taxa Conclusão por Curso (horizontal bars)
  - Desempenho por Faixa Etária (scatter)
  - Avaliação de Instrutores (estrelas)
  - Receita por Formação (pie)
- **Filtros**: Período, Curso, Instrutor

### Dashboard 6: LOGÍSTICA
- **KPIs**: Entregas Totais, Taxa Atraso %, Distância Média
- **Gráficos**:
  - Atrasos por Motorista (barras com threshold)
  - Mapa de Rotas (visual map)
  - Eficiência KPI por Motorista (gauge)
  - Top 10 Rotas Ineficientes (tabela)
- **Filtros**: Período, Motorista, Rota

### Dashboard 7: TELECOM
- **KPIs**: GB Consumido, Clientes Churn Alto %, Receita
- **Gráficos**:
  - Propensão a Churn (gauge)
  - Consumo Internet por Plano (barras)
  - Tipos de Chamada (pie)
  - Rentabilidade por Plano (tabela)
- **Filtros**: Período, Plano, Status

## 5. MEDIDAS DAX (Exemplos)

```dax
// Receita Total
Receita Total = SUM(fato_vendas[valor_venda_liquido])

// Ticket Médio
Ticket Médio = AVERAGE(fato_vendas[valor_venda_liquido])

// Taxa de Fraude
Taxa Fraude % = DIVIDE(
    CALCULATE(COUNT(fato_transacoes[id_transacao]), 
              fato_transacoes[score_fraude] > 50),
    COUNT(fato_transacoes[id_transacao]),
    0) * 100

// Crescimento YoY
Crescimento YoY % = VAR PriorYear = CALCULATE([Receita Total], 
                                       DATEADD(dim_tempo[data], -12, MONTH))
                      RETURN DIVIDE([Receita Total] - PriorYear, 
                                   PriorYear, 0) * 100

// Taxa Conclusão
Taxa Conclusão % = DIVIDE(
    CALCULATE(COUNTIF(fato_inscricoes[status], "Concluída")),
    COUNTA(fato_inscricoes[id_inscricao]),
    0) * 100
```

## 6. REQUISITOS TÉCNICOS

### Servidor SQL Server:
- Database: alcada_dw
- Schema: dw
- Collation: SQL_Latin1_General_CP1_CI_AS
- Tamanho estimado: 500 MB - 2 GB (conforme volume dados)

### Power BI:
- Versão: Desktop 2.113+
- Modo Conexão: Import (Desktop), DirectQuery (Server)
- Atualização: Diária (Daily refresh)
- DAX Functions: Básicas + Avançadas (CALCULATE, FILTER, etc)

### Python ETL:
- Versão: 3.9+
- Bibliotecas: pandas, numpy, pyodbc, faker
- Scheduler: Windows Task Scheduler / Cron Linux

## 7. FREQUÊNCIA DE CARGA

| Negócio | Tabela | Frequência | SLA |
|---------|--------|-----------|-----|
| Retail | fato_vendas | Daily 22:00 | 23:59 |
| Banco | fato_transacoes | Real-time | Imediato |
| Saúde | fato_consultas | Daily 20:00 | 23:00 |
| Educação | fato_inscricoes | Weekly | Domingo 03:00 |
| Logística | fato_entregas | Daily 09:00 | 11:00 |
| Telecom | fato_consumo | Daily 02:00 | 04:00 |

## 8. SEGURANÇA

- Row-Level Security (RLS) habilitado por unidade de negócio
- Credenciais SQL Server com menos privilégios (read-only)
- Dados sensíveis (SSN, Telefone) com mascaramento
- Backup: Diário (Full + Incremental)
- Audit: Todas operações registradas em [audit_log]

## 9. PERFORMANCE

### Índices Críticos:
- idx_fato_vendas_loja
- idx_fato_vendas_tempo
- idx_fato_transacoes_fraude
- idx_fato_entregas_atraso

### Particionamento:
- Fato Vendas: Por ano
- Fato Transações: Por trimestre
- Fato Consultas: Por mês

### Tempo de Query Alvo:
- Simples (1 dimensão): <500ms
- Complexa (3+ dimensões): <2s
- Relatório completo: <5s

## 10. CONTATOS E SUPORTE

- Administrador BD: dba@alcada.pt
- Analista BI: analytics@alcada.pt
- Suporte Técnico: ti-support@alcada.pt

---

**Versão**: 1.0
**Data**: Dezembro 2024
**Status**: Produção
