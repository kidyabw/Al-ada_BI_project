# 🔌 GUIA POWER BI - CONEXÃO E USO

## Pré-requisitos
- MySQL 8.0.44 rodando
- Banco alcada_dw populado
- Power BI Desktop instalado ([baixar aqui](https://powerbi.microsoft.com/pt-br/desktop/))
- MySQL ODBC Driver (instalado automaticamente)

---

## Credenciais de Conexão
```
Host/Servidor: localhost
Porta: 3306
Banco de Dados: alcada_dw
Usuário: root
Senha: dede2420++//
```

---

## Passo a Passo - Power BI Desktop

### 1. Abrir Power BI Desktop
- Inicie o Power BI Desktop
- Clique em "Obter Dados" (ou "Get Data")
- Pesquise e selecione "MySQL Database"
- Clique em "Conectar"

### 2. Configurar Conexão
```
Nome do servidor: localhost
Banco de dados: alcada_dw
Modo de conectividade: Importar
```
Clique em OK

### 3. Autenticação
```
Usuário: root
Senha: dede2420++//
```
Clique em "Conectar"

### 4. Selecionar Tabelas/Views
- Recomenda-se selecionar apenas as 8 views analíticas:
  - vw_resumo_clientes
  - vw_analise_rfm
  - vw_analise_fraude
  - vw_analise_saude
  - vw_analise_educacao
  - vw_analise_telecom
  - vw_analise_logistica
  - vw_performance_regiao

- Também é possível selecionar tabelas fato e dimensão, se necessário:
  - dim_cliente, dim_tempo, dim_regiao, dim_loja, dim_produto, etc.
  - fato_vendas, fato_transacoes_bancarias, fato_consultas_saude, fato_inscricoes_educacao, fato_entregas_logistica, fato_consumo_telecom

Clique em "Carregar" para importar os dados.

---

## Dicas e Recomendações
- Use as views como fonte principal para análises otimizadas.
- Configure Row-Level Security (RLS) conforme necessidade.
- Utilize as medidas DAX já especificadas para acelerar a criação dos dashboards.
- Consulte o README.md e o RESUMO_EXECUTIVO.md para mais detalhes sobre o modelo de dados e indicadores.
