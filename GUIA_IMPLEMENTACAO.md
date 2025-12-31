# GUIA DE IMPLEMENTAÇÃO - PROJETO BI ALÇADA

## 📋 ÍNDICE
1. [Pré-requisitos](#pré-requisitos)
2. [Instalação](#instalação)
3. [Execução do ETL](#execução-do-etl)
4. [Validação de Dados](#validação-de-dados)
5. [Implementação Power BI](#implementação-power-bi)
6. [Testes](#testes)
7. [Troubleshooting](#troubleshooting)

---

## 🔧 Pré-requisitos

### Software Necessário:
```
- SQL Server 2019+ (Developer Edition ou Express)
- Python 3.9+
- Power BI Desktop (versão 2.113+)
- Git (opcional)
- VS Code ou SQL Server Management Studio (SSMS)
```

### Bibliotecas Python:
```bash
pip install pandas numpy pyodbc faker
pip install openpyxl xlrd  # Para leitura de Excel (opcional)
```

### Conectividade:
- SQL Server ODBC Driver 17
- Acesso network ao servidor SQL Server
- Porta 1433 (SQL Server default)

---

## 📦 Instalação

### Passo 1: Clonar/Copiar Projeto
```bash
# Copiar para local desejado (já está em C:\Alcada_BI_Project)
mkdir C:\Alcada_BI_Project
# Estrutura já criada nos passos anteriores
```

### Passo 2: Criar Database SQL Server
```sql
-- Abrir SQL Server Management Studio
-- Executar como Administrador

-- 1. Criar database
CREATE DATABASE alcada_dw
COLLATE SQL_Latin1_General_CP1_CI_AS;

-- 2. Criar schema
USE alcada_dw;
CREATE SCHEMA dw;

-- 3. Configurar proprietário
ALTER AUTHORIZATION ON DATABASE::alcada_dw TO sa;
```

### Passo 3: Executar Scripts SQL
```bash
# Opção A: Via SSMS (GUI)
# 1. Abrir SSMS → Connect → Executar cada arquivo .sql

# Opção B: Via sqlcmd (linha de comando)
sqlcmd -S localhost -U sa -P <password> -i C:\Alcada_BI_Project\02_sql_scripts\01_criar_dw.sql
sqlcmd -S localhost -U sa -P <password> -i C:\Alcada_BI_Project\02_sql_scripts\02_carregar_dim_tempo.sql
```

### Passo 4: Gerar Dados de Origem
```bash
# Terminal PowerShell / CMD
cd C:\Alcada_BI_Project\03_etl_python

# Executar gerador de dados
python 01_gerar_dados_origem.py

# Resultado esperado:
# ✓ Retail: 15000 clientes, 45 lojas, 5000 produtos, 150000 vendas
# ✓ Banco: 20000 clientes, 30 agências, 25000 contas, 200000 transações
# ✓ Saúde: 18000 pacientes, 20 unidades, 250 médicos, 100000 consultas
# ✓ Educação: 80 instrutores, 120 cursos, 5000 alunos, 50000 inscrições
# ✓ Logística: 200 motoristas, 150 veículos, 120000 entregas
# ✓ Telecom: 25000 clientes, 30 planos, 30000 assinaturas, 180000 chamadas
```

### Passo 5: Validar Arquivos CSV
```bash
# Verificar geração bem-sucedida
ls -la C:\Alcada_BI_Project\01_dados_origem\*\*.csv

# Cada pasta deve ter:
# retail/: clientes_retail.csv, lojas.csv, produtos.csv, vendas_retail.csv
# banco/: clientes_banco.csv, agencias.csv, contas.csv, transacoes.csv
# saude/: pacientes.csv, unidades.csv, medicos.csv, consultas.csv, exames.csv
# educacao/: alunos.csv, cursos.csv, instrutores.csv, inscricoes.csv
# logistica/: motoristas.csv, veiculos.csv, entregas.csv, rastreio.csv
# telecom/: clientes_telecom.csv, planos.csv, assinaturas.csv, chamadas.csv, consumo_internet.csv
```

---

## 🚀 Execução do ETL

### Passo 1: Preparar Variáveis de Conexão
```python
# Editar 03_etl_python\02_etl_pipeline.py

SERVER = 'localhost'  # ou seu servidor SQL
DATABASE = 'alcada_dw'
USERNAME = 'sa'
PASSWORD = 'sua_senha_aqui'  # ← ATUALIZAR
```

### Passo 2: Executar Pipeline ETL
```bash
cd C:\Alcada_BI_Project\03_etl_python
python 02_etl_pipeline.py
```

### Passo 3: Verificar Logs
```bash
# Ver arquivo de log
type C:\Alcada_BI_Project\etl_process.log

# Saída esperada:
# ✓ Conexão com banco de dados estabelecida
# >>> ETAPA 1: PROCESSAMENTO RETAIL
# ✓ Retail: 150000 registros de vendas transformados
# >>> ETAPA 2: PROCESSAMENTO BANCO
# ✓ Banco: 200000 transações classificadas
# [etc...]
# ✓ PIPELINE ETL CONCLUÍDO COM SUCESSO!
```

### Passo 4: Carregar Dados no DW
```sql
-- Executar via SSMS
USE alcada_dw;
GO

EXEC sp_carregar_fato_vendas;
EXEC sp_carregar_fato_transacoes;
EXEC sp_carregar_fato_consultas;
EXEC sp_carregar_fato_inscricoes;
EXEC sp_carregar_fato_entregas;
EXEC sp_carregar_fato_consumo;

-- Verificar carregamento
SELECT 'Vendas' AS Tabela, COUNT(*) AS Registros FROM dw.fato_vendas
UNION ALL
SELECT 'Transações', COUNT(*) FROM dw.fato_transacoes_bancarias
UNION ALL
SELECT 'Consultas', COUNT(*) FROM dw.fato_consultas_saude
UNION ALL
SELECT 'Inscrições', COUNT(*) FROM dw.fato_inscricoes_educacao
UNION ALL
SELECT 'Entregas', COUNT(*) FROM dw.fato_entregas_logistica
UNION ALL
SELECT 'Consumo Telecom', COUNT(*) FROM dw.fato_consumo_telecom;
```

---

## ✅ Validação de Dados

### Verificação de Integridade
```sql
-- Dimensões completas?
SELECT COUNT(*) as total_datas FROM dw.dim_tempo;  -- 2192
SELECT COUNT(*) as total_clientes FROM dw.dim_cliente;
SELECT COUNT(*) as total_produtos FROM dw.dim_produto;  -- 5000

-- Fatos com dados?
SELECT COUNT(*) as vendas FROM dw.fato_vendas;
SELECT COUNT(*) as transacoes FROM dw.fato_transacoes_bancarias;

-- Sem valores nulos em FKs?
SELECT COUNT(*) FROM dw.fato_vendas WHERE id_tempo IS NULL;  -- Deve ser 0
SELECT COUNT(*) FROM dw.fato_vendas WHERE id_cliente_unificado IS NULL;

-- Datas válidas?
SELECT MIN(data), MAX(data) FROM dw.dim_tempo;  -- 2020-01-01 a 2025-12-31
```

### Verificação de Qualidade
```sql
-- Margem bruta > 0?
SELECT COUNT(*) FROM dw.fato_vendas WHERE margem_bruta <= 0;

-- Score fraude entre 0-100?
SELECT MIN(score_risco_fraude), MAX(score_risco_fraude) 
FROM dw.fato_transacoes_bancarias;

-- Taxa conclusão entre 0-100%?
SELECT MIN(taxa_conclusao), MAX(taxa_conclusao) 
FROM dw.fato_inscricoes_educacao;

-- Dias atraso razoáveis?
SELECT MIN(dias_atraso), MAX(dias_atraso) 
FROM dw.fato_entregas_logistica;
```

---

## 📊 Implementação Power BI

### Passo 1: Criar Arquivo Power BI
```bash
1. Abrir Power BI Desktop
2. Novo Projeto → Conectar ao SQL Server
   Server: localhost
   Database: alcada_dw
   (Marcar: Import mode para melhor performance)
3. Autenticar com credenciais SQL Server
```

### Passo 2: Importar Dimensões e Fatos
```
Selecionar tabelas:
☑ dim_tempo
☑ dim_cliente
☑ dim_produto
☑ dim_loja
☑ dim_regiao
☑ dim_conta_bancaria
☑ dim_medico
☑ dim_instrutor
☑ dim_veiculo
☑ dim_motorista
☑ dim_plano_telecom
☑ fato_vendas
☑ fato_transacoes_bancarias
☑ fato_consultas_saude
☑ fato_inscricoes_educacao
☑ fato_entregas_logistica
☑ fato_consumo_telecom

Carregar Dados (File > Load)
```

### Passo 3: Criar Modelo de Dados
```
No Power BI:
1. Abra a aba "Model"
2. Configure as relações (elas devem ser auto-detectadas):
   - dim_tempo.id_tempo → fato_vendas.id_tempo
   - dim_cliente.id_cliente_unificado → fato_vendas.id_cliente_unificado
   - [etc para todos os FKs]
3. Marque dimensões como "Hide from reporting"
4. Crie hierarchias em dim_tempo: Ano → Mês → Dia
```

### Passo 4: Criar Medidas DAX
```
Ir para tabela dim_tempo e criar grupo de medidas:

Medida: Receita Total
=SUM(fato_vendas[valor_venda_liquido])

Medida: Ticket Médio
=AVERAGE(fato_vendas[valor_venda_liquido])

[Copiar todas as medidas do arquivo ESPECIFICACAO_DASHBOARDS_DAX.txt]
```

### Passo 5: Criar Dashboards (7 páginas)
```
Página 1: FINANCEIRO CONSOLIDADO
- Cartão KPI: Receita Total
- Cartão KPI: Crescimento YoY %
- Cartão KPI: Margem Média %
- Gráfico Pizza: Receita por Negócio
- Gráfico Linha: Evolução Mensal
- Gráfico Coluna: Comparação YoY

Página 2: RETAIL
[Ver especificação completa em ESPECIFICACAO_DASHBOARDS_DAX.txt]

[Repetir para as 5 páginas restantes]
```

### Passo 6: Adicionar Filtros
```
Em cada página:
1. Slicer: Data (dim_tempo[data])
2. Slicer: Negócio (ou não aplicável)
3. Slicer: Região (dim_regiao[nome_regiao])
```

### Passo 7: Publicar no Power BI Service (opcional)
```
1. File → Publish
2. Selecionar Workspace
3. Configurar atualização diária:
   - Settings → Refresh Schedule
   - Hora: 22:00
   - Frequência: Diária
```

---

## 🧪 Testes

### Teste 1: Validação de Métricas
```sql
-- Ticket médio deve estar entre 50-300
SELECT AVG(valor_venda_liquido) FROM dw.fato_vendas;

-- Taxa de fraude deve estar entre 2-5%
SELECT COUNT(*)*100.0/NULLIF((SELECT COUNT(*) FROM dw.fato_transacoes_bancarias),0) 
FROM dw.fato_transacoes_bancarias WHERE score_risco_fraude > 50;

-- Taxa de atraso deve estar entre 10-20%
SELECT COUNT(*)*100.0/NULLIF((SELECT COUNT(*) FROM dw.fato_entregas_logistica),0)
FROM dw.fato_entregas_logistica WHERE eh_atrasada = 1;
```

### Teste 2: Performance de Query
```
Executar no Power BI Query Editor:

1. Simples (deve <500ms):
   SELECT COUNT(*) FROM dw.fato_vendas

2. Média (deve <2s):
   SELECT dim_loja.nome_loja, SUM(valor_venda_liquido)
   FROM dw.fato_vendas
   JOIN dim_loja ON ...
   GROUP BY dim_loja.nome_loja

3. Complexa (deve <5s):
   [Query com 3+ joins e agregações]
```

### Teste 3: Navegação em Power BI
```
Verificar:
☑ Todos os 7 dashboards carregam
☑ Gráficos mostram dados
☑ Filtros funcionam corretamente
☑ Cliques em visuais fazem drill-down
☑ Carga inicial <10 segundos
```

### Teste 4: Segurança
```
SQL Server:
☑ Usuário ETL com permissões SELECT only
☑ Usuários de BI sem acesso a dados sensíveis
☑ Backup automático habilitado

Power BI:
☑ RLS configurada por unidade de negócio
☑ Senha compartilhada com hash (nunca em texto)
```

---

## 🔍 Troubleshooting

### Erro 1: "Falha ao conectar ao SQL Server"
```
Solução:
1. Verificar se SQL Server está running:
   Services > SQL Server (MSSQLSERVER)
2. Testar conexão:
   sqlcmd -S localhost -U sa -P <password>
3. Verificar firewall porta 1433
4. Verificar credenciais
```

### Erro 2: "Arquivo CSV não encontrado"
```
Solução:
1. Verificar caminho exato
2. Executar gerador novamente: python 01_gerar_dados_origem.py
3. Verificar permissões de pasta
```

### Erro 3: "Constraint violation" na carga
```
Solução:
1. Verificar integridade referencial:
   SELECT * FROM dw.fato_vendas WHERE id_loja NOT IN 
   (SELECT id_loja FROM dw.dim_loja)
2. Limpar dados problemas
3. Re-executar carga
```

### Erro 4: "Power BI trava ao abrir"
```
Solução:
1. Modo Import vs DirectQuery
2. Verificar tamanho do arquivo
3. Desabilitar certos visuais
4. Aumentar RAM do computador
5. Reimportar dados (File > Refresh)
```

### Erro 5: "RLS não funciona"
```
Solução:
1. Verificar usuários AD criados
2. Role configurada corretamente
3. DAX formula correta no RLS
4. Publicar novamente no Power BI Service
```

---

## 📞 Suporte

**Documentação Adicional:**
- Documentação Técnica: `05_documentacao/DOCUMENTACAO_TECNICA.md`
- Diagrama ER: `05_documentacao/DIAGRAMA_ER.txt`
- Especificação Dashboards: `04_powerbi/ESPECIFICACAO_DASHBOARDS_DAX.txt`
- Scripts SQL: `02_sql_scripts/`
- Código Python: `03_etl_python/`

**Contatos:**
- Email: analytics@alcada.pt
- Chat: Teams/Slack (channel: #bi-support)
- Repositório Git: https://gitlab.com/alcada/bi-project

**Versões e Changelog:**
- v1.0 (Dec 2024): Versão inicial - 6 negócios, 7 dashboards
- [Futuras updates aqui]

---

**Última atualização: Dezembro 2024**
**Status: PRONTO PARA PRODUÇÃO**
