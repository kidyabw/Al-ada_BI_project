# 📊 GUIA COMPLETO: CRIAR 7 DASHBOARDS NO POWER BI

## ⚡ PRÉ-REQUISITOS
✅ Dados carregados no MySQL
✅ Power BI Desktop aberto
✅ Conexão estabelecida com banco `alcada_dw`
✅ Arquivo `01_MEDIDAS_DAX_PRONTAS.md` salvo para copiar fórmulas

---

## 🎯 DASHBOARD 1: VENDAS RETAIL
**Tempo: ~15 minutos**

### Passo 1: Criar Página
1. Click em **+** na aba de páginas
2. Renomear para: `Vendas Retail`
3. Ajustar altura para: 720px

### Passo 2: Adicionar Medidas (Cards)
**Posição: Linha 1, colunas 1-4**

#### Card 1: Total de Vendas
1. Drag & Drop: **Card** visual
2. Arrastar para posição (1,1)
3. Em **Fields**, adicionar:
   - Valores: `Total_Vendas_Liquido`
4. Em **Format**, configurar:
   - Data labels: ON
   - Background color: #0078D4 (azul)
   - Text size: 20pt

#### Card 2: Ticket Médio
1. Novo **Card** visual
2. Posição (1,2)
3. Valores: `Ticket_Medio`
4. Formato: Moeda (€)
5. Background: #107C10 (verde)

#### Card 3: Clientes Únicos
1. Novo **Card**
2. Posição (1,3)
3. Valores: `Clientes_Unicos`
4. Background: #FFB900 (amarelo)

#### Card 4: Margem Bruta (%)
1. Novo **Card**
2. Posição (1,4)
3. Valores: `Margem_Bruta_Pct`
4. Formato: Percentual (%)
5. Background: #D13438 (vermelho)

### Passo 3: Gráfico de Vendas por Loja
**Posição: Linha 2, coluna 1-2**

1. Adicionar visual **Stacked Bar Chart**
2. Posição (2,1)
3. Configuração:
   - Axis: `dim_loja[nome_loja]`
   - Value: `Total_Vendas_Liquido`
   - Legend: OFF
4. Sort by: `Total_Vendas_Liquido` (DESC)
5. Título: "Vendas por Loja"

### Passo 4: Gráfico de Desconto vs Vendas
**Posição: Linha 2, coluna 3-4**

1. Adicionar **Combo Chart**
2. Configuração:
   - Shared axis: `dim_produto[nome_produto]`
   - Column values: `Total_Vendas_Liquido`
   - Line values: `Desconto_Medio_Pct`
3. Título: "Vendas x Desconto (% médio)"

### Passo 5: Tendência Temporal
**Posição: Linha 3, coluna 1-4**

1. Adicionar **Area Chart**
2. Configuração:
   - X-axis: `dim_tempo[data]` (por mês)
   - Y-axis: `Total_Vendas_Liquido`
   - Legend: OFF
3. Adicionar trend line
4. Título: "Tendência de Vendas (2020-2025)"

### Passo 6: Slicer (Filtro por Região)
**Posição: Canto superior direito**

1. Adicionar visual **Slicer**
2. Campo: `dim_regiao[nome_regiao]`
3. Estilo: Vertical list
4. Sincronizar com todos os visuais

**✅ Dashboard 1 Concluído!**

---

## 🏦 DASHBOARD 2: FRAUDE BANCÁRIA
**Tempo: ~12 minutos**

### Passo 1: Criar Página
1. Novo **+** na aba de páginas
2. Renomear para: `Fraude Bancária`

### Passo 2: Cards de Status
**Posição: Linha 1**

#### Card 1: % Fraude
```
Valores: Pct_Fraude
Formato: Percentual com 1 decimal
Background: #D13438 (vermelho)
Tamanho: 22pt
```

#### Card 2: Transações Suspeitas
```
Valores: Transacoes_Suspeitas
Formato: Número inteiro
Background: #FFB900 (amarelo)
```

#### Card 3: Score Máximo
```
Valores: Score_Maximo_Fraude
Formato: Número inteiro (0-100)
Background: #A4373A (vermelho escuro)
```

#### Card 4: Clientes em Risco
```
Valores: Clientes_Risco
Formato: Número inteiro
Background: #107C10 (verde)
```

### Passo 3: Distribuição de Fraude
**Posição: Linha 2, coluna 1-2**

1. Adicionar **Donut Chart**
2. Legend: `fato_transacoes_bancarias[eh_suspeita_fraude]`
   - Renomear labels: FALSE → "Legítima" | TRUE → "Suspeita"
3. Values: `Total_Transacoes_Banco`
4. Cores: Verde (Legítima) | Vermelho (Suspeita)

### Passo 4: Score de Fraude por Range
**Posição: Linha 2, coluna 3-4**

1. Adicionar **Clustered Bar Chart**
2. Axis: Criar coluna de range no Power BI:
   ```
   Score_Range = 
   IF(fato_transacoes_bancarias[score_risco_fraude] < 25, "Baixo (0-25)",
      IF(fato_transacoes_bancarias[score_risco_fraude] < 50, "Médio (25-50)",
         IF(fato_transacoes_bancarias[score_risco_fraude] < 75, "Alto (50-75)", "Crítico (75-100)")
      )
   )
   ```
3. Value: Count
4. Ordenar: Baixo → Médio → Alto → Crítico

### Passo 5: Timeline de Fraude
**Posição: Linha 3, coluna 1-4**

1. Adicionar **Line Chart**
2. X-axis: `dim_tempo[data]` (por dia)
3. Y-axis: `Transacoes_Suspeitas`
4. Trend line: ON
5. Título: "Evolução de Fraudes (2020-2025)"

### Passo 6: Alertas (Tabela)
**Posição: Linha 4, coluna 1-4**

1. Adicionar **Table**
2. Colunas:
   - `dim_cliente_unificado[nome_cliente]`
   - `fato_transacoes_bancarias[valor_transacao]`
   - `fato_transacoes_bancarias[score_risco_fraude]`
3. Filtrar: Score > 75
4. Ordenar: Score (DESC)
5. Título: "TOP 10 Transações de Alto Risco"

**✅ Dashboard 2 Concluído!**

---

## 🏥 DASHBOARD 3: SAÚDE
**Tempo: ~12 minutos**

### Passo 1: Criar Página
1. Novo **+** página
2. Renomear para: `Saúde`

### Passo 2: Cards Principais
**Posição: Linha 1**

| Card | Campo | Formato | Cor |
|------|-------|---------|-----|
| Consultas | `Total_Consultas` | Número | Azul |
| Tempo Espera | `Tempo_Medio_Espera` | "X min" | Verde |
| Taxa Reincidência | `Taxa_Reincidencia_Pct` | Percentual | Amarelo |
| Receita | `Receita_Consultas` | Moeda | Roxo |

### Passo 3: Top Médicos
**Posição: Linha 2, coluna 1-2**

1. Adicionar **Horizontal Bar Chart**
2. Axis: `dim_medico[nome_medico]`
3. Value: `Total_Consultas`
4. Top N: 5
5. Título: "Médicos com Mais Consultas"

### Passo 4: Especialidades
**Posição: Linha 2, coluna 3-4**

1. Adicionar **Pie Chart**
2. Legend: `fato_consultas_saude[especialidade]`
3. Values: `Total_Consultas`
4. Título: "Distribuição por Especialidade"

### Passo 5: Tempo de Espera
**Posição: Linha 3, coluna 1-2**

1. Adicionar **Scatter Chart**
2. X-axis: `dim_medico[nome_medico]`
3. Y-axis: `Tempo_Medio_Espera`
4. Size: `Total_Consultas`
5. Título: "Eficiência por Médico"

### Passo 6: Reincidência ao Longo do Tempo
**Posição: Linha 3, coluna 3-4**

1. Adicionar **Line Chart**
2. X-axis: `dim_tempo[mes]`
3. Y-axis: `Taxa_Reincidencia_Pct`
4. Título: "Tendência de Reincidência"

**✅ Dashboard 3 Concluído!**

---

## 📚 DASHBOARD 4: EDUCAÇÃO
**Tempo: ~10 minutos**

### Passo 1: Criar Página
1. Nova página: `Educação`

### Passo 2: Cards de Desempenho
**Posição: Linha 1**

| Card | Campo | Formato |
|------|-------|---------|
| Inscrições | `Total_Inscricoes` | Número |
| Taxa Conclusão | `Taxa_Media_Conclusao` | Percentual |
| Nota Média | `Nota_Media` | 0.0 (decimal) |
| Concluídas | `Inscricoes_Concluidas` | Número |

### Passo 3: Performance por Instrutor
**Posição: Linha 2, coluna 1-2**

1. **Clustered Bar Chart**
2. Axis: `dim_instrutor[nome_instrutor]`
3. Values: 
   - `Total_Inscricoes` (azul)
   - `Inscricoes_Concluidas` (verde)
4. Título: "Inscrições vs Conclusões"

### Passo 4: Taxa de Conclusão vs Nota
**Posição: Linha 2, coluna 3-4**

1. **Combo Chart**
2. Axis: `dim_instrutor[nome_instrutor]`
3. Column: `Taxa_Media_Conclusao`
4. Line: `Nota_Media`
5. Título: "Qualidade vs Conclusão"

### Passo 5: Distribuição de Notas
**Posição: Linha 3, coluna 1-4**

1. **Histogram**
2. Campo: `fato_inscricoes_educacao[nota_final]`
3. Bins: 10 (0-10, 10-20, etc.)
4. Título: "Distribuição de Desempenho"

### Passo 6: Status de Inscrição
**Posição: Linha 4, coluna 1-4**

1. **Pie Chart**
2. Legend: `fato_inscricoes_educacao[status_inscricao]`
3. Values: `Total_Inscricoes`
4. Cores: Verde (Concluído) | Amarelo (Em Progresso) | Vermelho (Cancelado)

**✅ Dashboard 4 Concluído!**

---

## 🚚 DASHBOARD 5: LOGÍSTICA
**Tempo: ~12 minutos**

### Passo 1: Criar Página
1. Nova página: `Logística`

### Passo 2: KPIs Principais
**Posição: Linha 1**

| KPI | Campo | Formato |
|-----|-------|---------|
| Total Entregas | `Total_Entregas` | Número |
| Taxa Prazo | `Taxa_Prazo_Pct` | Percentual |
| Distância | `Distancia_Total_km` | "X km" |
| Eficiência | `Entregas_Prazo / Total_Entregas` | Percentual |

### Passo 3: Performance por Motorista
**Posição: Linha 2, coluna 1-2**

1. **Horizontal Bar Chart**
2. Axis: `dim_motorista[nome_motorista]`
3. Value: `Taxa_Prazo_Pct`
4. Cores: Verde (>90%) | Amarelo (70-90%) | Vermelho (<70%)
5. Título: "Taxa de Pontualidade"

### Passo 4: Uso de Frotas
**Posição: Linha 2, coluna 3-4**

1. **Pie Chart**
2. Legend: `dim_veiculo[modelo_veiculo]`
3. Values: Count de entregas
4. Título: "Distribuição de Frotas"

### Passo 5: Distância Média por Rota
**Posição: Linha 3, coluna 1-2**

1. **Scatter Chart**
2. X-axis: `dim_motorista[nome_motorista]`
3. Y-axis: `Distancia_Total_km`
4. Size: `Total_Entregas`
5. Título: "Carga de Trabalho"

### Passo 6: Timeline de Entregas
**Posição: Linha 3, coluna 3-4**

1. **Line Chart**
2. X-axis: `dim_tempo[data]` (por semana)
3. Y-axis: `Total_Entregas`
4. Legend: `fato_entregas_logistica[foi_entregue_prazo]`
5. Título: "Entregas (No Prazo vs Atrasadas)"

**✅ Dashboard 5 Concluído!**

---

## 📱 DASHBOARD 6: TELECOM
**Tempo: ~10 minutos**

### Passo 1: Criar Página
1. Nova página: `Telecom`

### Passo 2: Receita & Churn
**Posição: Linha 1**

| Card | Campo | Formato |
|------|-------|---------|
| Receita | `Receita_Total_Telecom` | Moeda |
| Fatura Média | `Fatura_Media` | Moeda |
| Clientes Risco | `Clientes_Risco_Churn` | Número |
| Taxa Churn | `Taxa_Churn_Pct` | Percentual |

### Passo 3: Receita por Plano
**Posição: Linha 2, coluna 1-2**

1. **Pie Chart**
2. Legend: `dim_plano_telecom[nome_plano]`
3. Values: `Receita_Total_Telecom`
4. Título: "Receita por Plano"

### Passo 4: Propensão de Churn
**Posição: Linha 2, coluna 3-4**

1. **Histogram**
2. Campo: `fato_consumo_telecom[propensao_churn]`
3. Bins: 5 (0-20, 20-40, 40-60, 60-80, 80-100)
4. Título: "Distribuição de Risco"

### Passo 5: Clientes por Plano
**Posição: Linha 3, coluna 1-2**

1. **Bar Chart**
2. Axis: `dim_plano_telecom[nome_plano]`
3. Value: `DISTINCTCOUNT(id_cliente_unificado)`
4. Título: "Clientes por Plano"

### Passo 6: Fatura ao Longo do Tempo
**Posição: Linha 3, coluna 3-4**

1. **Area Chart**
2. X-axis: `dim_tempo[data]` (por mês)
3. Y-axis: `Receita_Total_Telecom`
4. Trend line: ON
5. Título: "Evolução de Receita"

**✅ Dashboard 6 Concluído!**

---

## 🎯 DASHBOARD 7: CONSOLIDADO (EXECUTIVO)
**Tempo: ~15 minutos**

### Passo 1: Criar Página
1. Nova página: `Consolidado - Executivo`
2. Cor de fundo: Branco (profissional)

### Passo 2: Headline KPIs
**Posição: Linha 1 (5 cards grandes)**

```
Card 1: Receita Total (€)
Valor: [Receita_Total]
Cor: Azul escuro
Tamanho: 40pt

Card 2: Clientes Totais
Valor: [Clientes_Totais]
Cor: Verde
Tamanho: 40pt

Card 3: % Fraude
Valor: [Pct_Fraude]
Cor: Vermelho
Tamanho: 40pt

Card 4: Taxa Prazo (%)
Valor: [Taxa_Prazo_Pct]
Cor: Laranja
Tamanho: 40pt

Card 5: Taxa Churn (%)
Valor: [Taxa_Churn_Pct]
Cor: Roxo
Tamanho: 40pt
```

### Passo 3: Receita por Unidade de Negócio
**Posição: Linha 2, coluna 1-3**

1. **Stacked Bar Chart**
2. Axis: `dim_tempo[ano]` (agrupado por ano)
3. Values:
   - `Receita_Vendas`
   - `Receita_Transacoes_Bancarias`
   - `Receita_Consultas`
   - `Receita_Inscricoes` (se tiver receita)
   - `Receita_Entregas` (se tiver receita)
   - `Receita_Telecom`
4. Legend: ON (nomes das unidades)
5. Título: "Receita por Unidade de Negócio (2020-2025)"

### Passo 4: Mapa de Calor Regional
**Posição: Linha 2, coluna 4-4**

1. **Table Visual**
2. Rows: `dim_regiao[nome_regiao]`
3. Values: `Receita_Total`
4. Formatação: Background color data bars
5. Título: "Desempenho Regional"

### Passo 5: Comparativo de Métricas
**Posição: Linha 3, coluna 1-4**

1. **Table Visual com 6 colunas:**
   - Unidade de Negócio
   - Total Receita
   - Clientes Ativos
   - Taxa de Sucesso (inversão de Fraude/Churn)
   - KPI 1 (melhor métrica da unidade)
   - KPI 2 (segunda melhor)

2. Formatação:
   - Cores alternadas por linha
   - Data bars para comparação visual
   - Totais em negrito

### Passo 6: Indicadores de Saúde
**Posição: Linha 4, coluna 1-4**

1. **Gauge Charts (3 visuais lado a lado):**

**Gauge 1: Saúde Geral**
- Min: 0
- Max: 100
- Target: 80
- Value: `(Pct_Fraude_Inversa + Taxa_Prazo + (100-Taxa_Churn)) / 3`
- Cores: Verde (80-100) | Amarelo (50-80) | Vermelho (0-50)

**Gauge 2: Satisfação do Cliente**
- Baseado em: Taxa_Prazo + (100-Pct_Fraude) + Taxa_Conclusao

**Gauge 3: Eficiência Operacional**
- Baseado em: (Taxa_Prazo + Taxa_Conclusao + (100-Taxa_Churn)) / 3

---

## 🎨 PALETA DE CORES RECOMENDADA

```
Principal: #0078D4 (Azul Microsoft)
Sucesso: #107C10 (Verde)
Aviso: #FFB900 (Amarelo)
Crítico: #D13438 (Vermelho)
Neutro: #8661C5 (Roxo)
Fundo: #F3F2F1 (Cinza claro)
```

---

## ✅ CHECKLIST FINAL

- [ ] Dashboard 1: Vendas Retail (6 visuais)
- [ ] Dashboard 2: Fraude Bancária (6 visuais)
- [ ] Dashboard 3: Saúde (6 visuais)
- [ ] Dashboard 4: Educação (5 visuais)
- [ ] Dashboard 5: Logística (6 visuais)
- [ ] Dashboard 6: Telecom (6 visuais)
- [ ] Dashboard 7: Consolidado (8 visuais + indicadores)
- [ ] **Total: 43 visuais**

---

## 🚀 PRÓXIMAS ETAPAS

1. **Publicar no Power BI Service**
   - File → Publish
   - Selecionar workspace
   - Share link com stakeholders

2. **Configurar Refresh Automático**
   - Power BI Service → Dataset settings
   - Scheduled refresh: Diário às 6h

3. **Criar Alertas**
   - % Fraude > 5% → Alert
   - Taxa Churn > 8% → Alert
   - Taxa Prazo < 85% → Alert

4. **Compartilhar Relatórios**
   - Gerentes: Dashboard específico de seu negócio
   - Executivos: Dashboard Consolidado
   - Operacional: Dashboard Detalhado

---

**🎉 Dashboards 100% Funcionais e Prontos para Apresentação!**
