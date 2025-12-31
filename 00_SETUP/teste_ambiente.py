"""
TESTE DE CONEXÃO - MySQL + Power BI
Script para validar seu ambiente antes de rodar o projeto completo
"""

import sys
import subprocess

def test_wampserver():
    """Verifica se WampServer está rodando"""
    print("\n" + "="*60)
    print("🔍 VERIFICANDO WAMPSERVER")
    print("="*60)
    
    try:
        result = subprocess.run(['netstat', '-ano'], capture_output=True, text=True)
        if '3306' in result.stdout:
            print("✅ MySQL está rodando na porta 3306")
            return True
        else:
            print("❌ MySQL NÃO está rodando")
            print("   → Abra WampServer e certifique-se de que está VERDE")
            return False
    except Exception as e:
        print(f"⚠️  Erro ao verificar: {e}")
        return False

def test_python_packages():
    """Verifica se os pacotes Python estão instalados"""
    print("\n" + "="*60)
    print("🔍 VERIFICANDO PACOTES PYTHON")
    print("="*60)
    
    packages = {
        'pandas': 'Manipulação de dados',
        'numpy': 'Computação numérica',
        'mysql': 'Conector MySQL'
    }
    
    all_ok = True
    for package, description in packages.items():
        try:
            __import__(package)
            print(f"✅ {package:15} - {description}")
        except ImportError:
            print(f"❌ {package:15} - NÃO INSTALADO")
            all_ok = False
    
    if not all_ok:
        print("\n📦 Instale com:")
        print("   pip install pandas numpy mysql-connector-python")
    
    return all_ok

def test_mysql_connection():
    """Testa conexão com MySQL"""
    print("\n" + "="*60)
    print("🔍 TESTANDO CONEXÃO MYSQL")
    print("="*60)
    
    try:
        import mysql.connector
        
        try:
            conexao = mysql.connector.connect(
                host='localhost',
                user='root',
                password='',  # WampServer padrão: sem senha
                port=3306
            )
            
            print("✅ Conectado ao MySQL com sucesso!")
            print(f"   Host: localhost:3306")
            print(f"   User: root")
            
            # Verificar se banco alcada_dw existe
            cursor = conexao.cursor()
            cursor.execute("SHOW DATABASES LIKE 'alcada_dw'")
            
            if cursor.fetchone():
                print("✅ Banco 'alcada_dw' ENCONTRADO")
            else:
                print("⚠️  Banco 'alcada_dw' NÃO ENCONTRADO")
                print("   → Você precisa rodar os scripts SQL primeiro")
            
            cursor.close()
            conexao.close()
            return True
            
        except mysql.connector.Error as err:
            print(f"❌ Erro ao conectar: {err}")
            print("\n   Dicas:")
            print("   1. Certifique-se que WampServer está VERDE")
            print("   2. Verifique se MySQL está rodando")
            print("   3. Tente em MySQL Workbench com:")
            print("      Host: 127.0.0.1")
            print("      Port: 3306")
            print("      User: root")
            print("      Password: (deixe em branco)")
            return False
            
    except ImportError:
        print("❌ Pacote mysql-connector-python não instalado")
        print("   → Execute: pip install mysql-connector-python")
        return False

def test_power_bi():
    """Verifica se Power BI está instalado"""
    print("\n" + "="*60)
    print("🔍 VERIFICANDO POWER BI")
    print("="*60)
    
    try:
        import os
        power_bi_paths = [
            r"C:\Program Files\Microsoft Power BI Desktop\bin\PBIDesktop.exe",
            r"C:\Program Files (x86)\Microsoft Power BI Desktop\bin\PBIDesktop.exe"
        ]
        
        for path in power_bi_paths:
            if os.path.exists(path):
                print("✅ Power BI Desktop ENCONTRADO")
                print(f"   Localização: {path}")
                return True
        
        print("⚠️  Power BI Desktop não encontrado")
        print("   → Baixe em: https://powerbi.microsoft.com/pt-br/desktop/")
        return False
        
    except Exception as e:
        print(f"⚠️  Erro ao verificar Power BI: {e}")
        return False

def test_data_files():
    """Verifica se arquivos de dados existem"""
    print("\n" + "="*60)
    print("🔍 VERIFICANDO ARQUIVOS DO PROJETO")
    print("="*60)
    
    import os
    
    arquivos = {
        r'C:\Alcada_BI_Project\01_dados_origem': 'Dados de origem',
        r'C:\Alcada_BI_Project\02_sql_scripts\01_criar_dw.sql': 'Script criação DW',
        r'C:\Alcada_BI_Project\03_etl_python\01_gerar_dados_origem.py': 'Script geração dados',
        r'C:\Alcada_BI_Project\03_etl_python\02_etl_pipeline.py': 'Pipeline ETL',
    }
    
    all_ok = True
    for caminho, descricao in arquivos.items():
        if os.path.exists(caminho):
            print(f"✅ {descricao}")
        else:
            print(f"❌ {descricao} - NÃO ENCONTRADO")
            all_ok = False
    
    return all_ok

def main():
    """Executa todos os testes"""
    print("\n")
    print("╔" + "="*58 + "╗")
    print("║" + " "*10 + "TESTE DE AMBIENTE - PROJETO ALÇADA" + " "*14 + "║")
    print("╚" + "="*58 + "╝")
    
    resultados = {
        "WampServer": test_wampserver(),
        "Pacotes Python": test_python_packages(),
        "MySQL": test_mysql_connection(),
        "Power BI": test_power_bi(),
        "Arquivos": test_data_files()
    }
    
    # Resumo
    print("\n" + "="*60)
    print("📋 RESUMO DOS TESTES")
    print("="*60)
    
    for teste, resultado in resultados.items():
        status = "✅ OK" if resultado else "❌ PROBLEMA"
        print(f"{teste:20} {status}")
    
    # Recomendações
    print("\n" + "="*60)
    print("📌 PRÓXIMOS PASSOS")
    print("="*60)
    
    if resultados["MySQL"]:
        print("✅ Ambiente pronto! Execute:")
        print("   1. cd C:\\Alcada_BI_Project\\03_etl_python")
        print("   2. python 01_gerar_dados_origem.py")
        print("   3. python 02_etl_pipeline.py")
        print("   4. Abra Power BI e conecte ao MySQL")
    else:
        print("⚠️  Resolva os problemas acima antes de continuar")
        print("\n   Instruções de configuração:")
        print("   → Abra: C:\\Alcada_BI_Project\\00_SETUP\\01_configurar_ambiente.md")
    
    print("\n" + "="*60 + "\n")

if __name__ == "__main__":
    main()
