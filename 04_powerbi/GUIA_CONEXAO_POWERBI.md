# 🔌 GUIA DE CONEXÃO - POWER BI + ALCADA DW

## ✅ PRÉ-REQUISITOS

- ✓ MySQL 8.0.44 rodando (verificado)
- ✓ Banco alcada_dw populado com 18.115 registros (verificado)
- ✓ Power BI Desktop instalado ([baixar aqui](https://powerbi.microsoft.com/pt-br/desktop/))
- ✓ MySQL ODBC Driver (será instalado automaticamente)

---

## 📋 CREDENCIAIS DE CONEXÃO

```
Host/Servidor: localhost
Porta: 3306
Banco de Dados: alcada_dw
Usuário: root
Senha: dede2420++//
```

---

## 🚀 PASSO A PASSO - POWER BI DESKTOP

### **Passo 1: Abrir Power BI**
1. Inicie o **Power BI Desktop**
2. Clique em **"Obter Dados"** (na página inicial)

### **Passo 2: Selecionar MySQL Database**
1. Na caixa de pesquisa, digite: **MySQL Database**
2. Selecione e clique em **"Conectar"**

### **Passo 3: Configurar Conexão**
```
Nome do servidor: localhost
Banco de dados: alcada_dw
Modo de conectividade de dados: Importar
```
Clique em **OK**

### **Passo 4: Credenciais**
```
Usuário: root
Senha: dede2420++//
```
Clique em **"Conectar"**

### **Passo 5: Selecionar Tabelas/Views**
**SELECIONE APENAS AS 8 VIEWS** (não as tabelas brutas):
- ✅ vw_resumo_clientes
- ✅ vw_analise_rfm
- ✅ vw_analise_fraude
- ✅ vw_analise_saude
- ✅ vw_analise_educacao
- ✅ vw_analise_telecom
- ✅ vw_analise_logistica
- ✅ vw_performance_regiao

Clique em **"Carregar"**

### **Passo 6: Criar Relações (se necessário)**
Power BI detectará automaticamente as chaves estrangeiras!

---

## 📊 IDEIAS DE DASHBOARDS PRONTOS

### **Dashboard 1: Vendas (Retail)**
- Faturamento total por região
- Top 10 produtos
- Vendas por período (mês)
- Média de ticket

### **Dashboard 2: Operacional (Logística)**
- Taxa de entregas no prazo
- Distância média por motorista
- Custo de frete por região
- Horas de atraso por causa

### **Dashboard 3: Risco (Telecom)**
- Score de churn por cliente
- Consumo de dados vs. plano
- Clientes em risco
- Recomendações de upsell

### **Dashboard 4: Performance (Multi-unidade)**
- Comparativo entre 6 negócios
- KPIs por período
- Tendências

---

## ⚙️ DICAS IMPORTANTES

### **Performance**
- Use **Importação** (não DirectQuery) para melhor performance
- Comprima os dados com Ctrl+Shift+X após carregar

### **Atualizações**
Para atualizar dados automaticamente:
1. **Power BI Service** → Configure atualização agendada
2. **Localmente** → Crie um script PowerShell agendado

### **Segurança**
⚠️ **Nunca compartilhe a senha com o arquivo .pbix**
- Use **Power BI Service** com Gateway para distribuir
- Implemente RLS (Row-Level Security) por unidade de negócio

---

## 🔧 TESTANDO A CONEXÃO (SEM POWER BI)

Execute em PowerShell para testar:
```powershell
# Verificar conectividade MySQL
$query = @"
SELECT 'Conexão OK!' as Status, 
       (SELECT COUNT(*) FROM fato_vendas) as Vendas,
       (SELECT COUNT(*) FROM dim_cliente) as Clientes;
"@

$query | C:\'Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe' `
  -h localhost -u root -p'dede2420++//' alcada_dw
```

---

## 📞 TROUBLESHOOTING

| Erro | Solução |
|------|---------|
| "Servidor não encontrado" | Verifique se MySQL está rodando: `net start MySQL80` |
| "Acesso negado para usuário root" | Verifique a senha (copie exatamente: `dede2420++//`) |
| "Banco de dados não existe" | Execute: `SHOW DATABASES;` no MySQL |
| "Sem dados nas views" | Execute validação em `11_validar_integridade.sql` |

---

## ✨ PRÓXIMO PASSO

Após importar os dados no Power BI:

1. **Criar medidas DAX** para KPIs
2. **Aplicar formatação** condicional
3. **Publicar no Power BI Service** (online)
4. **Compartilhar com stakeholders**

---

**Seu banco está 100% pronto! 🚀**
