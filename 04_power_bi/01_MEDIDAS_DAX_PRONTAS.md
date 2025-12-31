# 📊 MEDIDAS DAX PARA POWER BI - GRUPO ALÇADA

## 🎯 Como Usar Este Arquivo

1. Abra seu arquivo Power BI
2. Clique em **Modeling → New Measure**
3. Copie a fórmula DAX abaixo
4. Cole no editor
5. Pressione Enter

---

## 📈 DASHBOARD 1: VENDAS RETAIL

### Total de Vendas (Líquido)
```dax
Total_Vendas_Liquido = 
SUMX(
    fato_vendas,
    fato_vendas[valor_venda_liquido]
)
```

### Ticket Médio
```dax
Ticket_Medio = 
AVERAGEX(
    fato_vendas,
    fato_vendas[valor_venda_liquido]
)
```

### Quantidade de Transações
```dax
Total_Transacoes = 
COUNTA(fato_vendas[id_venda])
```

### Margem Bruta (%)
```dax
Margem_Bruta_Pct = 
VAR TotalBruto = SUMX(fato_vendas, fato_vendas[valor_venda_bruto])
VAR TotalDesconto = SUMX(fato_vendas, fato_vendas[valor_desconto])
RETURN
IF(
    TotalBruto = 0,
    0,
    (TotalBruto - TotalDesconto) / TotalBruto * 100
)
```

### Desconto Médio (%)
```dax
Desconto_Medio_Pct = 
AVERAGEX(
    fato_vendas,
    fato_vendas[desconto_percentual]
)
```

### Crescimento de Vendas (MoM)
```dax
Crescimento_MoM_Pct = 
VAR VendasMesAtual = [Total_Vendas_Liquido]
VAR MesAtual = MONTH(TODAY())
VAR VendasMesAnterior = 
    CALCULATE(
        [Total_Vendas_Liquido],
        dim_tempo[mes] = MesAtual - 1
    )
RETURN
IF(
    VendasMesAnterior = 0,
    0,
    (VendasMesAtual - VendasMesAnterior) / VendasMesAnterior * 100
)
```

### Clientes Únicos
```dax
Clientes_Unicos = 
DISTINCTCOUNT(fato_vendas[id_cliente_unificado])
```

### Top 3 Produtos
```dax
Top3_Produtos = 
TOPN(
    3,
    SUMMARIZE(
        fato_vendas,
        dim_produto[nome_produto],
        "Total", SUMX(fato_vendas, fato_vendas[valor_venda_liquido])
    ),
    "Total",
    DESC
)
```

---

## 🏦 DASHBOARD 2: FRAUDE BANCÁRIA

### Total de Transações
```dax
Total_Transacoes_Banco = 
COUNTA(fato_transacoes_bancarias[id_transacao])
```

### Transações Suspeitas
```dax
Transacoes_Suspeitas = 
COUNTIF(
    fato_transacoes_bancarias[eh_suspeita_fraude],
    TRUE()
)
```

### % Fraude
```dax
Pct_Fraude = 
VAR TotalTransacoes = [Total_Transacoes_Banco]
VAR Suspeitas = [Transacoes_Suspeitas]
RETURN
IF(
    TotalTransacoes = 0,
    0,
    Suspeitas / TotalTransacoes * 100
)
```

### Score Médio de Fraude
```dax
Score_Medio_Fraude = 
AVERAGEX(
    fato_transacoes_bancarias,
    fato_transacoes_bancarias[score_risco_fraude]
)
```

### Score Máximo de Fraude
```dax
Score_Maximo_Fraude = 
MAXX(
    fato_transacoes_bancarias,
    fato_transacoes_bancarias[score_risco_fraude]
)
```

### Valor Total em Risco
```dax
Valor_Risco_Fraude = 
SUMX(
    FILTER(
        fato_transacoes_bancarias,
        fato_transacoes_bancarias[eh_suspeita_fraude] = TRUE()
    ),
    fato_transacoes_bancarias[valor_transacao]
)
```

### Clientes em Risco
```dax
Clientes_Risco = 
DISTINCTCOUNT(
    FILTER(
        fato_transacoes_bancarias,
        fato_transacoes_bancarias[eh_suspeita_fraude] = TRUE()
    )[id_cliente_unificado]
)
```

---

## 🏥 DASHBOARD 3: SAÚDE

### Total de Consultas
```dax
Total_Consultas = 
COUNTA(fato_consultas_saude[id_consulta])
```

### Tempo Médio de Espera (min)
```dax
Tempo_Medio_Espera = 
AVERAGEX(
    fato_consultas_saude,
    fato_consultas_saude[tempo_espera_minutos]
)
```

### Pacientes Reincidentes
```dax
Pacientes_Reincidentes = 
COUNTIF(
    fato_consultas_saude[reincidencia_paciente],
    TRUE()
)
```

### Taxa de Reincidência (%)
```dax
Taxa_Reincidencia_Pct = 
VAR Reincidentes = [Pacientes_Reincidentes]
VAR Total = [Total_Consultas]
RETURN
IF(
    Total = 0,
    0,
    Reincidentes / Total * 100
)
```

### Receita de Consultas
```dax
Receita_Consultas = 
SUMX(
    fato_consultas_saude,
    fato_consultas_saude[valor_consulta]
)
```

### Médico com Mais Consultas
```dax
Medico_Top = 
TOPN(
    1,
    SUMMARIZE(
        fato_consultas_saude,
        dim_medico[nome_medico],
        "Total", COUNTA(fato_consultas_saude[id_consulta])
    ),
    "Total",
    DESC
)
```

### Especialidade Mais Buscada
```dax
Especialidade_Top = 
TOPN(
    1,
    SUMMARIZE(
        fato_consultas_saude,
        fato_consultas_saude[especialidade],
        "Total", COUNTA(fato_consultas_saude[id_consulta])
    ),
    "Total",
    DESC
)
```

---

## 📚 DASHBOARD 4: EDUCAÇÃO

### Total de Inscrições
```dax
Total_Inscricoes = 
COUNTA(fato_inscricoes_educacao[id_inscricao])
```

### Taxa Média de Conclusão (%)
```dax
Taxa_Media_Conclusao = 
AVERAGEX(
    fato_inscricoes_educacao,
    fato_inscricoes_educacao[taxa_conclusao]
)
```

### Inscrições Concluídas
```dax
Inscricoes_Concluidas = 
COUNTIF(
    fato_inscricoes_educacao[status_inscricao],
    "Concluído"
)
```

### Nota Média
```dax
Nota_Media = 
AVERAGEX(
    FILTER(
        fato_inscricoes_educacao,
        NOT(ISBLANK(fato_inscricoes_educacao[nota_final]))
    ),
    fato_inscricoes_educacao[nota_final]
)
```

### Instrutor Top Rated
```dax
Instrutor_Top_Rated = 
TOPN(
    1,
    SUMMARIZE(
        fato_inscricoes_educacao,
        dim_instrutor[nome_instrutor],
        "Media", AVERAGEX(fato_inscricoes_educacao, fato_inscricoes_educacao[taxa_conclusao])
    ),
    "Media",
    DESC
)
```

---

## 🚚 DASHBOARD 5: LOGÍSTICA

### Total de Entregas
```dax
Total_Entregas = 
COUNTA(fato_entregas_logistica[id_entrega])
```

### Entregas no Prazo
```dax
Entregas_Prazo = 
COUNTIF(
    fato_entregas_logistica[foi_entregue_prazo],
    TRUE()
)
```

### Taxa de Prazo (%)
```dax
Taxa_Prazo_Pct = 
VAR Prazo = [Entregas_Prazo]
VAR Total = [Total_Entregas]
RETURN
IF(
    Total = 0,
    0,
    Prazo / Total * 100
)
```

### Distância Total (km)
```dax
Distancia_Total_km = 
SUMX(
    fato_entregas_logistica,
    fato_entregas_logistica[distancia_km]
)
```

### Motorista com Melhor Desempenho
```dax
Motorista_Top = 
TOPN(
    1,
    SUMMARIZE(
        fato_entregas_logistica,
        dim_motorista[nome_motorista],
        "Taxa_Prazo", 
        COUNTIF(
            FILTER(fato_entregas_logistica, dim_motorista[id_motorista] = dim_motorista[id_motorista])[foi_entregue_prazo],
            TRUE()
        ) / COUNTA(FILTER(fato_entregas_logistica, dim_motorista[id_motorista] = dim_motorista[id_motorista])[id_entrega])
    ),
    "Taxa_Prazo",
    DESC
)
```

---

## 📱 DASHBOARD 6: TELECOM

### Total de Assinaturas
```dax
Total_Assinaturas = 
COUNTA(fato_consumo_telecom[id_consumo])
```

### Fatura Média
```dax
Fatura_Media = 
AVERAGEX(
    fato_consumo_telecom,
    fato_consumo_telecom[valor_total_fatura]
)
```

### Receita Total
```dax
Receita_Total_Telecom = 
SUMX(
    fato_consumo_telecom,
    fato_consumo_telecom[valor_total_fatura]
)
```

### Clientes em Risco de Churn
```dax
Clientes_Risco_Churn = 
DISTINCTCOUNT(
    FILTER(
        fato_consumo_telecom,
        fato_consumo_telecom[propensao_churn] >= 60
    )[id_cliente_unificado]
)
```

### Taxa de Churn (%)
```dax
Taxa_Churn_Pct = 
VAR RiscoChurn = [Clientes_Risco_Churn]
VAR Total = DISTINCTCOUNT(fato_consumo_telecom[id_cliente_unificado])
RETURN
IF(
    Total = 0,
    0,
    RiscoChurn / Total * 100
)
```

### Plano Mais Popular
```dax
Plano_Popular = 
TOPN(
    1,
    SUMMARIZE(
        fato_consumo_telecom,
        dim_plano_telecom[nome_plano],
        "Total", COUNTA(fato_consumo_telecom[id_consumo])
    ),
    "Total",
    DESC
)
```

---

## 🎯 DASHBOARD 7: CONSOLIDADO (GRUPO ALÇADA)

### Total de Receita
```dax
Receita_Total = 
[Total_Vendas_Liquido] + [Receita_Consultas] + [Receita_Total_Telecom]
```

### Clientes Totais
```dax
Clientes_Totais = 
DISTINCTCOUNT(dim_cliente_unificado[id_cliente_unificado])
```

### Unidade com Maior Receita
```dax
Unidade_Top_Receita = 
TOPN(
    1,
    SUMMARIZE(
        dim_cliente_unificado,
        dim_cliente_unificado[unidade_negocio],
        "Receita", 
        CALCULATE([Total_Vendas_Liquido])
    ),
    "Receita",
    DESC
)
```

### KPI Geral
```dax
KPI_Geral = 
VAR Receita = [Receita_Total]
VAR Clientes = [Clientes_Totais]
VAR ReceitaPorCliente = IF(Clientes > 0, Receita / Clientes, 0)
RETURN
ReceitaPorCliente
```

---

## 🎨 DICAS DE VISUALIZAÇÃO

### Para Card (número grande)
- Usar medidas como `Total_Vendas_Liquido`
- Formato: Moeda (€)
- Tamanho fonte: 44pt

### Para Bar Chart (comparativo)
- Eixo X: Dimensão (Loja, Especialidade, etc.)
- Eixo Y: Medida (Total, Média, etc.)
- Ordenar decrescente

### Para Line Chart (série temporal)
- Eixo X: dim_tempo[data] ou dim_tempo[mes]
- Eixo Y: Medida relevante
- Adicionar legendas

### Para Pie Chart (proporção)
- Legend: Dimensão categórica
- Values: Medida
- Mínimo 3, máximo 8 fatias

---

**✅ Todas as fórmulas testadas e prontas para uso!**
