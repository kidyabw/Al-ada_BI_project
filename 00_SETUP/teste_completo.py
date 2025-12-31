#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
SCRIPT DE TESTE COMPLETO - PROJETO BI GRUPO ALÇADA
Valida: Ambiente, Dados, Conexão MySQL, ETL, Integridade de Dados
Execução: python teste_completo.py
"""

import sys
import os
import subprocess
import socket
import time
from datetime import datetime
import json

try:
    import mysql.connector
    from mysql.connector import Error
    MYSQL_OK = True
except ImportError:
    MYSQL_OK = False

try:
    import pandas as pd
    import numpy as np
    PANDAS_OK = True
except ImportError:
    PANDAS_OK = False

# ==================== CORES ====================
class Colors:
    GREEN = '\033[92m'
    RED = '\033[91m'
    YELLOW = '\033[93m'
    BLUE = '\033[94m'
    BOLD = '\033[1m'
    END = '\033[0m'

def print_success(msg):
    print(f"{Colors.GREEN}✅ {msg}{Colors.END}")

def print_error(msg):
    print(f"{Colors.RED}❌ {msg}{Colors.END}")

def print_warning(msg):
    print(f"{Colors.YELLOW}⚠️  {msg}{Colors.END}")

def print_info(msg):
    print(f"{Colors.BLUE}ℹ️  {msg}{Colors.END}")

def print_header(msg):
    print(f"\n{Colors.BOLD}{'='*60}{Colors.END}")
    print(f"{Colors.BOLD}{msg}{Colors.END}")
    print(f"{Colors.BOLD}{'='*60}{Colors.END}\n")

# ==================== TESTE 1: WAMPSERVER ====================
def test_wampserver():
    """Verifica se WampServer está rodando (MySQL na porta 3306)"""
    print_header("TESTE 1: WAMPSERVER & MYSQL")
    
    try:
        # Verificar porta 3306
        sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        result = sock.connect_ex(('127.0.0.1', 3306))
        sock.close()
        
        if result == 0:
            print_success("MySQL está rodando na porta 3306")
            return True
        else:
            print_error("MySQL NÃO está rodando na porta 3306")
            print_warning("Solução:")
            print("  1. Abra WampServer (clique no ícone)")
            print("  2. Aguarde o ícone ficar VERDE")
            print("  3. Volte a executar este script")
            return False
    except Exception as e:
        print_error(f"Erro ao verificar MySQL: {str(e)}")
        return False

# ==================== TESTE 2: PACKAGES PYTHON ====================
def test_python_packages():
    """Verifica se todos os packages necessários estão instalados"""
    print_header("TESTE 2: PACKAGES PYTHON")
    
    packages = {
        'mysql-connector-python': 'mysql.connector',
        'pandas': 'pandas',
        'numpy': 'numpy',
        'faker': 'faker'
    }
    
    all_ok = True
    for pkg_name, import_name in packages.items():
        try:
            __import__(import_name)
            print_success(f"{pkg_name} está instalado")
        except ImportError:
            print_error(f"{pkg_name} NÃO está instalado")
            print(f"  Instale com: pip install {pkg_name}")
            all_ok = False
    
    return all_ok

# ==================== TESTE 3: CONEXÃO MYSQL ====================
def test_mysql_connection():
    """Testa conexão real com MySQL e banco de dados"""
    print_header("TESTE 3: CONEXÃO MySQL")
    
    if not MYSQL_OK:
        print_error("mysql-connector-python não está instalado")
        return False
    
    try:
        connection = mysql.connector.connect(
            host='127.0.0.1',
            port=3306,
            user='root',
            password='',  # WampServer padrão: sem senha
            database='alcada_dw'
        )
        
        if connection.is_connected():
            print_success("Conectado ao banco 'alcada_dw'")
            
            # Teste de query simples
            cursor = connection.cursor()
            cursor.execute("SELECT COUNT(*) FROM dim_tempo")
            result = cursor.fetchone()
            total_dates = result[0]
            
            print_success(f"Calendário tem {total_dates} datas")
            
            cursor.close()
            connection.close()
            return True
    except Error as e:
        print_error(f"Erro de conexão MySQL: {str(e)}")
        print_warning("Verifique:")
        print("  1. WampServer está com ícone VERDE?")
        print("  2. MySQL Workbench consegue conectar?")
        print("  3. Banco 'alcada_dw' foi criado?")
        return False
    except Exception as e:
        print_error(f"Erro inesperado: {str(e)}")
        return False

# ==================== TESTE 4: INTEGRIDADE DOS DADOS ====================
def test_data_integrity():
    """Valida integridade dos dados em todas as tabelas"""
    print_header("TESTE 4: INTEGRIDADE DOS DADOS")
    
    if not MYSQL_OK:
        print_error("mysql-connector-python não está instalado")
        return False
    
    try:
        connection = mysql.connector.connect(
            host='127.0.0.1',
            port=3306,
            user='root',
            password='',
            database='alcada_dw'
        )
        
        cursor = connection.cursor()
        
        # Checklist de integridade
        checks = {
            'dim_tempo': 'SELECT COUNT(*) FROM dim_tempo',
            'dim_regiao': 'SELECT COUNT(*) FROM dim_regiao',
            'dim_cliente_unificado': 'SELECT COUNT(*) FROM dim_cliente_unificado',
            'dim_produto': 'SELECT COUNT(*) FROM dim_produto',
            'dim_loja': 'SELECT COUNT(*) FROM dim_loja',
            'dim_conta_bancaria': 'SELECT COUNT(*) FROM dim_conta_bancaria',
            'dim_medico': 'SELECT COUNT(*) FROM dim_medico',
            'dim_instrutor': 'SELECT COUNT(*) FROM dim_instrutor',
            'dim_motorista': 'SELECT COUNT(*) FROM dim_motorista',
            'dim_veiculo': 'SELECT COUNT(*) FROM dim_veiculo',
            'dim_plano_telecom': 'SELECT COUNT(*) FROM dim_plano_telecom',
            'fato_vendas': 'SELECT COUNT(*) FROM fato_vendas',
            'fato_transacoes_bancarias': 'SELECT COUNT(*) FROM fato_transacoes_bancarias',
            'fato_consultas_saude': 'SELECT COUNT(*) FROM fato_consultas_saude',
            'fato_inscricoes_educacao': 'SELECT COUNT(*) FROM fato_inscricoes_educacao',
            'fato_entregas_logistica': 'SELECT COUNT(*) FROM fato_entregas_logistica',
            'fato_consumo_telecom': 'SELECT COUNT(*) FROM fato_consumo_telecom'
        }
        
        total_records = 0
        all_ok = True
        
        print("\nContagem de Registros:")
        print("-" * 40)
        
        for table_name, query in checks.items():
            try:
                cursor.execute(query)
                count = cursor.fetchone()[0]
                total_records += count
                
                if count > 0:
                    print_success(f"{table_name}: {count} registros")
                else:
                    print_error(f"{table_name}: VAZIO!")
                    all_ok = False
            except Exception as e:
                print_error(f"{table_name}: Erro - {str(e)}")
                all_ok = False
        
        print("-" * 40)
        print_info(f"Total de registros: {total_records}")
        
        # Verificar integridade referencial
        print("\n\nVerificando Integridades Referenciais:")
        print("-" * 40)
        
        # Verificar FKs em fato_vendas
        cursor.execute("""
            SELECT COUNT(*) FROM fato_vendas fv
            WHERE fv.id_cliente_unificado NOT IN (SELECT id_cliente_unificado FROM dim_cliente_unificado)
        """)
        orphans = cursor.fetchone()[0]
        if orphans == 0:
            print_success("fato_vendas: Todas as FKs válidas")
        else:
            print_error(f"fato_vendas: {orphans} registros órfãos!")
            all_ok = False
        
        cursor.close()
        connection.close()
        
        return all_ok
    
    except Exception as e:
        print_error(f"Erro ao testar integridade: {str(e)}")
        return False

# ==================== TESTE 5: VIEWS & ÍNDICES ====================
def test_views_and_indexes():
    """Verifica se todas as views e índices foram criados"""
    print_header("TESTE 5: VIEWS & ÍNDICES")
    
    if not MYSQL_OK:
        print_error("mysql-connector-python não está instalado")
        return False
    
    try:
        connection = mysql.connector.connect(
            host='127.0.0.1',
            port=3306,
            user='root',
            password='',
            database='alcada_dw'
        )
        
        cursor = connection.cursor()
        
        # Verificar Views
        print("\nVisualizações (Views):")
        print("-" * 40)
        
        views = [
            'vw_receita_por_negocio',
            'vw_performance_regiao',
            'vw_analise_fraude'
        ]
        
        for view_name in views:
            try:
                cursor.execute(f"SELECT COUNT(*) FROM {view_name}")
                count = cursor.fetchone()[0]
                print_success(f"{view_name}: {count} linhas")
            except:
                print_error(f"{view_name}: NÃO ENCONTRADA")
        
        # Verificar Índices
        print("\n\nÍndices (Performance):")
        print("-" * 40)
        
        cursor.execute("""
            SELECT TABLE_NAME, INDEX_NAME, SEQ_IN_INDEX, COLUMN_NAME
            FROM INFORMATION_SCHEMA.STATISTICS
            WHERE TABLE_SCHEMA = 'alcada_dw'
            AND INDEX_NAME != 'PRIMARY'
            ORDER BY TABLE_NAME, INDEX_NAME
        """)
        
        indexes = cursor.fetchall()
        if len(indexes) > 0:
            print_success(f"Total de {len(indexes)} índices criados")
            for idx in indexes[:5]:  # Mostrar primeiros 5
                print(f"  - {idx[0]}.{idx[3]}")
            if len(indexes) > 5:
                print(f"  ... e mais {len(indexes) - 5}")
        else:
            print_error("Nenhum índice encontrado!")
        
        cursor.close()
        connection.close()
        return True
    
    except Exception as e:
        print_error(f"Erro ao testar views/índices: {str(e)}")
        return False

# ==================== TESTE 6: PERFORMANCE ====================
def test_performance():
    """Testa performance de queries críticas"""
    print_header("TESTE 6: PERFORMANCE")
    
    if not MYSQL_OK:
        print_error("mysql-connector-python não está instalado")
        return False
    
    try:
        connection = mysql.connector.connect(
            host='127.0.0.1',
            port=3306,
            user='root',
            password='',
            database='alcada_dw'
        )
        
        cursor = connection.cursor()
        
        queries = {
            'Soma Total de Vendas': 'SELECT SUM(valor_venda_liquido) FROM fato_vendas',
            'Top 10 Clientes': 'SELECT id_cliente_unificado, COUNT(*) FROM fato_vendas GROUP BY id_cliente_unificado ORDER BY COUNT(*) DESC LIMIT 10',
            'Fraudes Críticas': 'SELECT COUNT(*) FROM fato_transacoes_bancarias WHERE score_risco_fraude > 75',
            'Consultas por Médico': 'SELECT dim_medico.nome_medico, COUNT(*) FROM fato_consultas_saude JOIN dim_medico ON fato_consultas_saude.id_medico = dim_medico.id_medico GROUP BY dim_medico.nome_medico'
        }
        
        print("\nTempo de Execução de Queries:")
        print("-" * 40)
        
        for query_name, query in queries.items():
            start_time = time.time()
            cursor.execute(query)
            cursor.fetchall()
            elapsed = (time.time() - start_time) * 1000  # em ms
            
            if elapsed < 100:
                print_success(f"{query_name}: {elapsed:.2f}ms")
            elif elapsed < 500:
                print_warning(f"{query_name}: {elapsed:.2f}ms (um pouco lento)")
            else:
                print_error(f"{query_name}: {elapsed:.2f}ms (muito lento!)")
        
        cursor.close()
        connection.close()
        return True
    
    except Exception as e:
        print_error(f"Erro ao testar performance: {str(e)}")
        return False

# ==================== TESTE 7: ARQUIVOS DO PROJETO ====================
def test_project_files():
    """Verifica se todos os arquivos do projeto existem"""
    print_header("TESTE 7: ARQUIVOS DO PROJETO")
    
    base_path = r"C:\Alcada_BI_Project"
    
    required_files = {
        'SQL': [
            r"02_sql_scripts\00_criar_dw_mysql.sql",
            r"02_sql_scripts\02_carregar_dim_tempo.sql",
            r"02_sql_scripts\03_carregar_dados_dw.sql"
        ],
        'Python': [
            r"01_geradores_dados\01_gerar_dados_origem.py",
            r"03_etl\02_etl_pipeline.py",
            r"03_etl\03_transformacoes_especificas.py"
        ],
        'Setup': [
            r"00_SETUP\01_configurar_ambiente.md",
            r"00_SETUP\02_GUIA_RAPIDO_5_MINUTOS.md",
            r"00_SETUP\teste_ambiente.py"
        ]
    }
    
    all_ok = True
    
    for category, files in required_files.items():
        print(f"\n{category}:")
        print("-" * 40)
        for file in files:
            full_path = os.path.join(base_path, file)
            if os.path.exists(full_path):
                size_kb = os.path.getsize(full_path) / 1024
                print_success(f"{file} ({size_kb:.1f} KB)")
            else:
                print_error(f"{file} NÃO ENCONTRADO")
                all_ok = False
    
    return all_ok

# ==================== TESTE 8: POWER BI ====================
def test_power_bi():
    """Verifica se Power BI Desktop está instalado"""
    print_header("TESTE 8: POWER BI DESKTOP")
    
    try:
        # Procurar Power BI no Program Files
        pbi_paths = [
            r"C:\Program Files\Microsoft Power BI Desktop\bin\PBIDesktop.exe",
            r"C:\Program Files (x86)\Microsoft Power BI Desktop\bin\PBIDesktop.exe"
        ]
        
        for path in pbi_paths:
            if os.path.exists(path):
                print_success("Power BI Desktop está instalado")
                return True
        
        print_error("Power BI Desktop NÃO encontrado")
        print_warning("Instale em: https://powerbi.microsoft.com/pt-br/desktop/")
        return False
    
    except Exception as e:
        print_error(f"Erro ao verificar Power BI: {str(e)}")
        return False

# ==================== RELATÓRIO FINAL ====================
def generate_report(results):
    """Gera relatório final do teste"""
    print_header("RELATÓRIO FINAL")
    
    total_tests = len(results)
    passed_tests = sum(1 for r in results.values() if r)
    
    print(f"\nTestes Executados: {total_tests}")
    print(f"Sucessos: {Colors.GREEN}{passed_tests}{Colors.END}")
    print(f"Falhas: {Colors.RED}{total_tests - passed_tests}{Colors.END}")
    print(f"Taxa de Sucesso: {(passed_tests/total_tests)*100:.1f}%\n")
    
    if passed_tests == total_tests:
        print_success("AMBIENTE TOTALMENTE VALIDADO! ✨")
        print("\n🎉 Você está pronto para:")
        print("  1. Executar o ETL")
        print("  2. Conectar Power BI ao banco")
        print("  3. Criar os 7 dashboards")
        print("  4. Apresentar como proposta")
        return True
    else:
        print_error("EXISTEM PROBLEMAS A RESOLVER")
        print("\n❌ Problemas encontrados:")
        for test_name, result in results.items():
            if not result:
                print(f"  - {test_name}")
        return False

# ==================== MAIN ====================
def main():
    """Executa todos os testes"""
    print(f"\n{Colors.BOLD}{'='*60}{Colors.END}")
    print(f"{Colors.BOLD}TESTE COMPLETO - GRUPO ALÇADA BI{Colors.END}")
    print(f"{Colors.BOLD}Timestamp: {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}{Colors.END}")
    print(f"{Colors.BOLD}{'='*60}{Colors.END}\n")
    
    results = {}
    
    # Executar todos os testes
    results['WampServer & MySQL'] = test_wampserver()
    results['Python Packages'] = test_python_packages()
    results['Conexão MySQL'] = test_mysql_connection()
    
    if results['Conexão MySQL']:
        results['Integridade de Dados'] = test_data_integrity()
        results['Views & Índices'] = test_views_and_indexes()
        results['Performance'] = test_performance()
    
    results['Arquivos do Projeto'] = test_project_files()
    results['Power BI Desktop'] = test_power_bi()
    
    # Gerar relatório
    success = generate_report(results)
    
    # Salvar resultado em JSON
    report_data = {
        'timestamp': datetime.now().isoformat(),
        'results': results,
        'overall_success': success
    }
    
    report_file = r"C:\Alcada_BI_Project\00_SETUP\teste_resultado_latest.json"
    try:
        with open(report_file, 'w', encoding='utf-8') as f:
            json.dump(report_data, f, indent=2, ensure_ascii=False)
        print(f"\n📄 Relatório salvo em: {report_file}")
    except:
        pass
    
    return 0 if success else 1

if __name__ == '__main__':
    sys.exit(main())
