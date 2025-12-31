## 🚀 GUIA RÁPIDO DE EXECUÇÃO - 5 MINUTOS

### Seu Setup:
- ✅ WampServer (MySQL)
- ✅ MySQL Workbench
- ✅ Python
- ✅ Power BI Desktop

---

## ⚡ PASSO 1: Iniciar MySQL (2 min)

```
1. Clique no ícone WampServer na bandeja
2. Espere ficar VERDE (all services running)
3. MySQL deve estar na porta 3306
```

**Verificar:**
```powershell
netstat -ano | findstr :3306
```

---

## ⚡ PASSO 2: Criar Banco (2 min)

### Opção A: MySQL Workbench (Recomendado)

```
1. Abra MySQL Workbench
2. Conecte em localhost:3306
3. File → Open SQL Script
4. Selecione: 02_sql_scripts\00_criar_dw_mysql.sql
5. Execute (Ctrl+Enter ou ⚡ botão)
```

### Opção B: Linha de Comando

```powershell
# Abrir PowerShell e executar:

# 1. Conectar ao MySQL
mysql -u root -p

# 2. Executar script (dentro do MySQL):
mysql> SOURCE C:\Alcada_BI_Project\02_sql_scripts\00_criar_dw_mysql.sql;

# 3. Verificar banco criado:
mysql> USE alcada_dw;
mysql> SHOW TABLES;
```

---

## ⚡ PASSO 3: Instalar Dependências Python (1 min)

```powershell
# PowerShell como Administrador

pip install pandas numpy mysql-connector-python PyMySQL openpyxl faker
```

---

## ⚡ PASSO 4: Testar Ambiente (1 min)

```powershell
# Navegar até a pasta
cd C:\Alcada_BI_Project\00_SETUP

# Executar teste
python teste_ambiente.py
```

**Resultado esperado:**
```
✅ WampServer
✅ Pacotes Python
✅ MySQL
✅ Power BI
✅ Arquivos
```

---

## ⚡ PASSO 5: Executar ETL (5-10 min)

```powershell
cd C:\Alcada_BI_Project\03_etl_python

# 1. Gerar dados
python 01_gerar_dados_origem.py

# 2. Executar pipeline
python 02_etl_pipeline.py

# 3. Transformações (opcional)
python 03_transformacoes_especificas.py
```

**Aguarde pelos logs:**
```
✓ Retail: XXX vendas extraídas
✓ Banco: XXX transações extraídas
✓ Saúde: XXX consultas extraídas
... (continua)
✓ ETL CONCLUÍDO COM SUCESSO
```

---

## ⚡ PASSO 6: Conectar Power BI (2 min)

```
1. Abra Power BI Desktop
2. Home → Get Data → MySQL Database
3. Preencha:
   - Server: localhost
   - Database: alcada_dw
   - Username: root
   - Password: (deixe em branco)
4. Load
```

**Tabelas a importar:**
- ✅ dim_cliente_unificado
- ✅ dim_produto
- ✅ dim_loja
- ✅ dim_regiao
- ✅ dim_medico
- ✅ fato_vendas
- ✅ fato_transacoes_bancarias
- ✅ fato_consultas_saude
- ✅ fato_entregas_logistica
- ✅ fato_consumo_telecom

---

## ⚡ PASSO 7: Criar Dashboard (5 min)

### Dashboard 1: Vendas Retail
```
Visualizations → Card
- Total de Vendas
- Ticket Médio
- Margem Bruta

Visualizations → Bar Chart
- Vendas por Loja
- Vendas por Categoria

Visualizations → Line Chart
- Tendência de Vendas (por mês)
```

### Dashboard 2: Fraude Bancária
```
Visualizations → Card
- Total de Transações
- % Transações Suspeitas

Visualizations → Table
- Cliente, Score, Risco

Visualizations → Gauge
- Score Médio de Risco
```

### Dashboard 3: Saúde
```
Visualizations → Card
- Média de Espera (minutos)
- Taxa de Reincidência

Visualizations → Pie Chart
- Especialidades (% consultas)

Visualizations → Bar Chart
- Tempo Espera por Especialidade
```

---

## ❌ PROBLEMAS COMUNS

### Erro: "MySQL not found"
```powershell
# Solução:
# 1. Certifique-se WampServer está VERDE
# 2. Abra Services (Win+R → services.msc)
# 3. Procure "MySQL" e certifique status = Started
```

### Erro: "Connection refused"
```powershell
# Solução:
# 1. netstat -ano | findstr :3306
# 2. Se não aparecer, reinicie WampServer
# 3. Tente MySQL Workbench Test Connection
```

### Erro: "Python module not found"
```powershell
# Solução:
pip install --upgrade pip
pip install pandas numpy mysql-connector-python
```

### Power BI não conecta ao MySQL
```
1. Certifique que MySQL está rodando
2. Teste em MySQL Workbench primeiro
3. Verifique username/password
4. Tente host: 127.0.0.1 em vez de localhost
```

---

## 📊 ESTRUTURA FINAL

```
C:\Alcada_BI_Project\
├── 00_SETUP\
│   ├── 01_configurar_ambiente.md (você está aqui)
│   └── teste_ambiente.py
├── 01_dados_origem\
│   ├── retail\
│   ├── banco\
│   ├── saude\
│   └── ... (outros)
├── 02_sql_scripts\
│   ├── 00_criar_dw_mysql.sql
│   ├── 02_carregar_dim_tempo.sql
│   └── 03_carregar_dados_dw.sql
├── 03_etl_python\
│   ├── 01_gerar_dados_origem.py
│   ├── 02_etl_pipeline.py
│   └── 03_transformacoes_especificas.py
└── 04_dashboards\
    ├── dashboard_vendas.pbix
    ├── dashboard_fraude.pbix
    └── dashboard_saude.pbix
```

---

## ✅ VERIFICAÇÃO FINAL

Depois de tudo pronto, você terá:

- ✅ Banco MySQL com 11 dimensões e 6 fatos
- ✅ 764K+ registros de dados
- ✅ ETL pipeline funcional
- ✅ Dashboards Power BI conectados
- ✅ Sistema pronto para apresentação

---

## 🎯 TEMPO TOTAL ESTIMADO

| Etapa | Tempo |
|-------|-------|
| 1. MySQL Setup | 2 min |
| 2. Criar Banco | 2 min |
| 3. Python Deps | 1 min |
| 4. Teste | 1 min |
| 5. ETL | 10 min |
| 6. Power BI | 2 min |
| 7. Dashboard | 5 min |
| **TOTAL** | **~23 minutos** |

---

## 📞 SUPORTE RÁPIDO

| Situação | Ação |
|----------|------|
| Tudo funcionando | Parabéns! Está pronto para apresentar! |
| Só MySQL com problema | Reinicie WampServer |
| Só Python com problema | `pip install --upgrade pip` |
| Power BI não conecta | Teste MySQL Workbench antes |
| Dúvida no código | Veja documentação em 01_configurar_ambiente.md |

---

**Status: 🟢 PRONTO PARA APRESENTAÇÃO**

Você tem tudo que precisa para fazer uma apresentação profissional do sistema BI!
