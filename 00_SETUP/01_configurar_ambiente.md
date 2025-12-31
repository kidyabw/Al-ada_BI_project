# 🚀 GUIA DE CONFIGURAÇÃO - AMBIENTE LOCAL

## Seu Ambiente
- ✅ **WampServer** (Apache + MySQL)
- ✅ **MySQL Workbench** (Gerenciador)
- ✅ **Python** (ETL)
- ✅ **Power BI Desktop** (Visualização)

---

## PASSO 1: Iniciar WampServer

1. Clique no ícone do WampServer na bandeja do sistema
2. Certifique-se de que está **VERDE** (all services running)
3. MySQL deve estar rodando na porta **3306**

```
WampServer → MySQL → Start/Resume
```

---

## PASSO 2: Criar Banco de Dados no MySQL

### Opção A: Usando MySQL Workbench (Recomendado)

1. Abra **MySQL Workbench**
2. Conecte ao servidor local (localhost:3306)
3. Execute o script de criação:

```sql
-- Criar banco de dados
CREATE DATABASE alcada_dw;
USE alcada_dw;

-- Criar schema
CREATE SCHEMA dw;

-- Executar arquivo: 01_criar_dw.sql
-- Executar arquivo: 02_carregar_dim_tempo.sql
-- Executar arquivo: 03_carregar_dados_dw.sql
```

### Opção B: Linha de Comando

```powershell
# Abrir MySQL
cd C:\wamp64\bin\mysql\mysql8.0.0\bin

# Conectar ao servidor
mysql -u root -p

# Dentro do MySQL
mysql> CREATE DATABASE alcada_dw;
mysql> USE alcada_dw;
mysql> SOURCE C:\Alcada_BI_Project\02_sql_scripts\01_criar_dw.sql;
mysql> SOURCE C:\Alcada_BI_Project\02_sql_scripts\02_carregar_dim_tempo.sql;
mysql> SOURCE C:\Alcada_BI_Project\02_sql_scripts\03_carregar_dados_dw.sql;
```

---

## PASSO 3: Instalar Dependências Python

```powershell
# Abrir PowerShell como Administrador
cd C:\Alcada_BI_Project\03_etl_python

# Instalar bibliotecas necessárias
pip install pandas numpy pyodbc faker openpyxl

# Para MySQL específicamente
pip install mysql-connector-python PyMySQL
```

---

## PASSO 4: Executar ETL Pipeline

```powershell
# Navegar até a pasta
cd C:\Alcada_BI_Project\03_etl_python

# Executar geração de dados
python 01_gerar_dados_origem.py

# Executar ETL
python 02_etl_pipeline.py

# Executar transformações
python 03_transformacoes_especificas.py
```

---

## PASSO 5: Conectar Power BI ao MySQL

### No Power BI Desktop:

1. **File → Get Data → MySQL Database**
2. **Server:** localhost
3. **Database:** alcada_dw
4. **Username:** root
5. **Password:** (se houver)
6. **Load** os dados

### Tabelas para importar:
- ✅ dim_tempo
- ✅ dim_cliente_unificado
- ✅ dim_produto
- ✅ dim_loja
- ✅ dim_regiao
- ✅ dim_conta_bancaria
- ✅ dim_medico
- ✅ dim_instrutor
- ✅ dim_motorista
- ✅ dim_veiculo
- ✅ dim_plano_telecom
- ✅ fato_vendas
- ✅ fato_transacoes_bancarias
- ✅ fato_consultas_saude
- ✅ fato_inscricoes_educacao
- ✅ fato_entregas_logistica
- ✅ fato_consumo_telecom

---

## PASSO 6: Criar Dashboards no Power BI

Veja o arquivo: `ESPECIFICACAO_DASHBOARDS_DAX.txt`

As medidas DAX estão prontas para copiar/colar!

---

## ⚠️ POSSÍVEIS PROBLEMAS

### Erro: "Não consegue conectar ao MySQL"
```powershell
# Verificar se MySQL está rodando
netstat -ano | findstr :3306

# Se não estiver, abrir MySQL Workbench
# Server → Server Status (deve estar com check verde)
```

### Erro: "MySQL driver not found"
```powershell
# Instalar driver ODBC
pip install mysql-connector-python
```

### Erro ao rodar Python
```powershell
# Verificar versão do Python
python --version

# Deve ser 3.7+
```

### Power BI não conecta
1. Certifique-se que MySQL está rodando
2. Verifique se o banco alcada_dw existe
3. Teste a conexão em MySQL Workbench primeiro

---

## 📊 PRÓXIMOS PASSOS

1. ✅ Banco criado
2. ✅ Dados carregados
3. ✅ ETL executado
4. ✅ Power BI conectado
5. ✅ Dashboards criados
6. 📊 Apresentar relatórios!

---

## 📞 SUPORTE RÁPIDO

| Problema | Solução |
|----------|---------|
| WampServer não inicia | Reinicie o PC ou desabilite antivírus |
| MySQL Workbench erro de conexão | Host: 127.0.0.1, Port: 3306, User: root |
| Python erro de módulo | `pip install pandas numpy` |
| Power BI sem dados | Verifique se as tabelas existem no MySQL |

---

**Status Final:** 🟢 Tudo pronto para apresentação!
