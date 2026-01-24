"""
ETL Pipeline - Grupo Alçada Empreendimentos
Extrai, transforma e carrega dados de múltiplas fontes
para o Data Warehouse unificado.

Versão: 1.0
Autor: BI Team
Data: Dezembro 2024
"""
#!/usr/bin/env python3
"""
etl_load_dw.py

ETL loader para o Data Warehouse `alcada_dw` (MySQL 8.0).
Lê CSVs gerados pelo generator_compatible_dw.py e:
 - resolve natural keys -> surrogate keys
 - popula dim_tempo automaticamente
 - faz UPSERT em dimensões
 - carrega fatos em batches

Configurar:
 - BASE_PATH para a pasta onde os CSVs estão
 - DB_CONFIG com credenciais MySQL
"""

import os
import sys
import logging
from datetime import datetime, date
import math
import time
import pandas as pd
import numpy as np
import mysql.connector
from mysql.connector import errorcode
from dotenv import load_dotenv

load_dotenv()

# ---------- CONFIGURAÇÃO ----------
BASE_PATH = os.getenv("ALCADA_BASE_PATH", r"C:\Alcada_BI_Project\01_dados_origem")
DB_CONFIG = {
    'host': os.getenv("ALCADA_DB_HOST", "localhost"),
    'user': os.getenv("ALCADA_DB_USER", "root"),
    'password': os.getenv("ALCADA_DB_PASSWORD", "dede2420++//"),
    'database': os.getenv("ALCADA_DB_NAME", "alcada_dw"),
    'raise_on_warnings': True
}
BATCH_SIZE = int(os.getenv("ALCADA_BATCH_SIZE", "1000"))

# ---------- LOGGING ----------
logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s | %(levelname)s | %(message)s",
    handlers=[logging.StreamHandler(sys.stdout), logging.FileHandler("etl_load_dw.log")]
)
logger = logging.getLogger("ETL_LOAD_DW")

# ---------- UTILITÁRIOS DE BD ----------
class MySQLDB:
    def __init__(self, cfg):
        self.cfg = cfg
        self.conn = None

    def connect(self):
        try:
            self.conn = mysql.connector.connect(**self.cfg)
            logger.info(" Conectado ao MySQL")
        except mysql.connector.Error as err:
            logger.error(" Erro conexão MySQL: %s", err)
            raise

    def close(self):
        try:
            if self.conn:
                self.conn.close()
                logger.info(" Conexão encerrada")
        except Exception:
            pass

    def cursor(self):
        return self.conn.cursor(buffered=True)

    def execute(self, query, params=None, commit=False):
        cur = self.cursor()
        try:
            cur.execute(query, params or ())
            if commit:
                self.conn.commit()
            return cur
        except Exception as e:
            logger.exception(" Query error: %s\nQuery: %s\nParams: %s", e, query, str(params))
            self.conn.rollback()
            raise

    def executemany(self, query, seq_of_params, commit=False):
        cur = self.cursor()
        try:
            cur.executemany(query, seq_of_params)
            if commit:
                self.conn.commit()
            return cur
        except Exception as e:
            logger.exception(" Executemany error: %s\nQuery: %s", e, query)
            self.conn.rollback()
            raise

# ---------- DIM_TEMPO ----------
def get_or_create_tempo(db: MySQLDB, dt: date):
    """
    Recebe uma date (ou string 'YYYY-MM-DD') e retorna tempo_id (surrogate).
    Se não existir, insere a linha em dim_tempo.
    """
    if pd.isna(dt):
        return None
    if isinstance(dt, str):
        dt = datetime.strptime(dt[:10], "%Y-%m-%d").date()
    sql_select = "SELECT tempo_id FROM dim_tempo WHERE data = %s"
    cur = db.execute(sql_select, (dt,))
    row = cur.fetchone()
    if row:
        return int(row[0])
    # inserir
    ano = dt.year
    mes = dt.month
    dia = dt.day
    trimestre = (mes - 1) // 3 + 1
    semana_ano = dt.isocalendar()[1]
    nome_mes = dt.strftime("%B")
    dia_semana = dt.isoweekday()
    eh_fim_semana = 1 if dia_semana in (6,7) else 0
    sql_insert = """
        INSERT INTO dim_tempo
        (`data`, ano, trimestre, mes, nome_mes, dia, dia_semana, semana_ano, eh_fim_semana, data_criacao)
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    """
    db.execute(sql_insert, (dt, ano, trimestre, mes, nome_mes, dia, dia_semana, semana_ano, eh_fim_semana, datetime.now()), commit=True)
    return get_or_create_tempo(db, dt)

# ---------- UPSERT GENERICO PARA DIMENSÕES (exemplo dim_cliente, dim_produto, dim_loja, etc.) ----------
def upsert_dim_cliente(db: MySQLDB, df: pd.DataFrame, natural_key_col='uuid_global'):
    """
    Faz UPSERT em dim_cliente. Assume que tabela tem UNIQUE(uuid_global).
    Recebe dataframe com colunas compatíveis com dim_cliente.
    Retorna mapping natural_key -> surrogate cliente_id.
    """
    map_natural_to_id = {}
    insert_sql = """
      INSERT INTO dim_cliente
      (uuid_global, nome, genero, data_nascimento, telefone, email, tipo_cliente, status_cliente, documento_id,
       endereco, cidade, estado, cep, origem_sources, unidade_negocio, segmento_negocio, cliente_vip,
       rfm_recencia, rfm_frequencia, rfm_monetario, segmento_rfm, data_primeira_compra, data_ultima_compra,
       lifetime_value, numero_transacoes, churn_risk_score, data_cadastro, data_atualizacao)
      VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE
        nome=VALUES(nome),
        telefone=VALUES(telefone),
        email=VALUES(email),
        tipo_cliente=VALUES(tipo_cliente),
        status_cliente=VALUES(status_cliente),
        endereco=VALUES(endereco),
        cidade=VALUES(cidade),
        data_atualizacao=VALUES(data_atualizacao)
    """
    rows = []
    for _, r in df.iterrows():
        rows.append((
            r.get('uuid_global'),
            r.get('nome'),
            r.get('genero'),
            r.get('data_nascimento'),
            r.get('telefone'),
            r.get('email'),
            r.get('tipo_cliente'),
            r.get('status_cliente', 'ATIVO'),
            r.get('documento_id'),
            r.get('endereco'),
            r.get('cidade'),
            r.get('estado'),
            r.get('cep'),
            r.get('origem_sources'),
            r.get('unidade_negocio'),
            r.get('segmento_negocio'),
            int(r.get('cliente_vip') or 0),
            r.get('rfm_recencia'),
            r.get('rfm_frequencia'),
            r.get('rfm_monetario'),
            r.get('segmento_rfm'),
            r.get('data_primeira_compra'),
            r.get('data_ultima_compra'),
            float(r.get('lifetime_value') or 0.0),
            int(r.get('numero_transacoes') or 0),
            r.get('churn_risk_score'),
            r.get('data_cadastro') or datetime.now(),
            r.get('data_atualizacao') or datetime.now()
        ))
    # insert batch in chunks
    for i in range(0, len(rows), BATCH_SIZE):
        batch = rows[i:i+BATCH_SIZE]
        db.executemany(insert_sql, batch, commit=True)
    # Now build mapping by selecting all uuid_global present
    uuids = tuple(df[natural_key_col].dropna().unique())
    if len(uuids) == 0:
        return map_natural_to_id
    select_sql = "SELECT cliente_id, uuid_global FROM dim_cliente WHERE uuid_global IN ({})".format(",".join(["%s"]*len(uuids)))
    cur = db.execute(select_sql, uuids)
    for cliente_id, uuidg in cur.fetchall():
        map_natural_to_id[uuidg] = int(cliente_id)
    logger.info(" upsert_dim_cliente: %d chaves mapeadas", len(map_natural_to_id))
    return map_natural_to_id

def upsert_dim_generic(db: MySQLDB, df: pd.DataFrame, table: str, natural_col: str, insert_cols: list, unique_col: str):
    """
    Upsert genérico para dimensões que tenham UNIQUE(natural_col).
    - table: nome da tabela dim (ex: dim_produto)
    - natural_col: nome da coluna natural (ex: codigo_produto)
    - insert_cols: lista ordenada de colunas para inserir (inclui natural_col)
    - unique_col: a coluna única usada no WHERE de fetch (normalmente a mesma que natural_col)
    Retorna mapping natural -> surrogate id (assume PK se chama <table>_id ou tabela tem primeiro PK)
    """
    cols_sql = ", ".join(["`{}`".format(c) for c in insert_cols])
    vals_sql = ", ".join(["%s"]*len(insert_cols))
    upd_sql = ", ".join([f"{c}=VALUES({c})" for c in insert_cols if c != natural_col and c != 'data_criacao'])
    insert_sql = f"INSERT INTO {table} ({cols_sql}) VALUES ({vals_sql}) ON DUPLICATE KEY UPDATE {upd_sql}"
    rows = []
    for _, r in df.iterrows():
        rows.append(tuple(r.get(c) for c in insert_cols))
    for i in range(0, len(rows), BATCH_SIZE):
        batch = rows[i:i+BATCH_SIZE]
        db.executemany(insert_sql, batch, commit=True)
    # select mapping: assume PK named <table>id (try patterns)
    # Try to find PK column name dynamically via information_schema
    cur = db.execute("SELECT COLUMN_NAME FROM INFORMATION_SCHEMA.COLUMNS WHERE TABLE_SCHEMA=%s AND TABLE_NAME=%s AND COLUMN_KEY='PRI'", (db.cfg['database'], table))
    pk_row = cur.fetchone()
    if not pk_row:
        logger.warning("! Não foi possível determinar PK de %s", table)
        return {}
    pk_col = pk_row[0]
    naturals = tuple(df[natural_col].dropna().unique())
    if len(naturals) == 0:
        return {}
    select_sql = f"SELECT {pk_col}, {natural_col} FROM {table} WHERE {natural_col} IN ({','.join(['%s']*len(naturals))})"
    cur = db.execute(select_sql, naturals)
    mapping = {nat: int(pk) for pk, nat in cur.fetchall()}
    logger.info(" upsert %s: %d chaves mapeadas", table, len(mapping))
    return mapping

# ---------- FUNÇÕES DE LOAD DE CADA DOMÍNIO ----------
def load_retail(db: MySQLDB):
    import os
    import pandas as pd
    from datetime import datetime

    retail_path = os.path.join(BASE_PATH, 'retail')
    logger.info("Iniciando load RETAIL desde %s", retail_path)

    # =====================================================
    # FUNÇÃO AUXILIAR: NaN -> NULL (MySQL-safe)
    # =====================================================
    def sql_null(v):
        if pd.isna(v):
            return None
        return v

    # =====================================================
    # DIM CLIENTE
    # =====================================================
    cliente_file = os.path.join(retail_path, 'dim_cliente.csv')
    if os.path.exists(cliente_file):
        df_cliente = pd.read_csv(cliente_file, keep_default_na=False, na_values=[""])
        for col in ['data_nascimento', 'data_cadastro']:
            if col in df_cliente.columns:
                df_cliente[col] = pd.to_datetime(df_cliente[col], errors='coerce')
            else:
                df_cliente[col] = pd.NaT
        mapping_cliente = upsert_dim_cliente(db, df_cliente, natural_key_col='uuid_global')
    else:
        mapping_cliente = {}

    # =====================================================
    # DIM PRODUTO
    # =====================================================
    produto_file = os.path.join(retail_path, 'dim_produto.csv')
    if os.path.exists(produto_file):
        df_produto = pd.read_csv(produto_file, keep_default_na=False, na_values=[""])
        if 'data_lancamento' in df_produto.columns:
            df_produto['data_lancamento'] = pd.to_datetime(df_produto['data_lancamento'], errors='coerce')
        else:
            df_produto['data_lancamento'] = pd.NaT

        prod_map = upsert_dim_generic(
            db,
            df_produto,
            table='dim_produto',
            natural_col='codigo_produto',
            insert_cols=[
                'codigo_produto','codigo_ean','nome_produto','categoria','subcategoria',
                'marca','preco_unitario','preco_custo','estoque_atual',
                'status_produto','data_lancamento'
            ],
            unique_col='codigo_produto'
        )
    else:
        prod_map = {}

    # =====================================================
    # DIM LOJA
    # =====================================================
    loja_file = os.path.join(retail_path, 'dim_loja.csv')
    if os.path.exists(loja_file):
        df_loja = pd.read_csv(loja_file, keep_default_na=False, na_values=[""])
        if 'data_abertura' in df_loja.columns:
            df_loja['data_abertura'] = pd.to_datetime(df_loja['data_abertura'], errors='coerce')
        else:
            df_loja['data_abertura'] = pd.NaT

        loja_map = upsert_dim_generic(
            db,
            df_loja,
            table='dim_loja',
            natural_col='codigo_loja',
            insert_cols=[
                'codigo_loja','nome_loja','nome_fantasia','tipo_loja','formato_loja',
                'endereco','cidade','estado','cep','latitude','longitude',
                'regiao_id','area_m2','capacidade_pdv','numero_funcionarios',
                'gerente_responsavel','telefone_loja','email_loja',
                'status_loja','data_abertura','performance_score'
            ],
            unique_col='codigo_loja'
        )
    else:
        loja_map = {}

    # =====================================================
    # FATO VENDAS
    # =====================================================
    vendas_file = os.path.join(retail_path, 'fato_vendas.csv')
    if not os.path.exists(vendas_file):
        logger.warning("fato_vendas.csv não encontrado. RETAIL ignorado.")
        return

    logger.info("Carregando fato_vendas desde %s", vendas_file)
    df_vendas = pd.read_csv(vendas_file, keep_default_na=False, na_values=[""])

    # -------- datas opcionais --------
    for col in ['data_venda', 'data_entrega_prevista', 'data_entrega_real', 'data_criacao']:
        if col in df_vendas.columns:
            df_vendas[col] = pd.to_datetime(df_vendas[col], errors='coerce')
        else:
            df_vendas[col] = datetime.now() if col == 'data_criacao' else pd.NaT

    # -------- resolver tempo_id --------
    tempo_cache = {}
    def resolve_tempo(dt):
        if pd.isna(dt):
            return None
        d = pd.to_datetime(dt).date()
        if d not in tempo_cache:
            tempo_cache[d] = get_or_create_tempo(db, d)
        return tempo_cache[d]

    # =====================================================
    # PREPARAR LINHAS
    # =====================================================
    rows = []

    for _, r in df_vendas.iterrows():
        rows.append((
            sql_null(r.get('numero_venda')),
            resolve_tempo(r.get('data_venda')),
            sql_null(mapping_cliente.get(r.get('cliente_id_natural'))),
            sql_null(prod_map.get(r.get('produto_codigo'))),
            sql_null(loja_map.get(r.get('loja_codigo'))),
            int(r.get('quantidade') or 0),
            float(r.get('preco_unitario_venda') or 0),
            float(r.get('preco_total') or 0),
            float(r.get('desconto_valor') or 0),
            float(r.get('desconto_percentual') or 0),
            float(r.get('valor_liquido') or 0),
            float(r.get('margem_bruta') or 0),
            float(r.get('imposto_cobrado') or 0),
            sql_null(r.get('tipo_pagamento')),
            sql_null(r.get('status_venda')),
            sql_null(r.get('data_entrega_prevista')),
            sql_null(r.get('data_entrega_real')),
            float(r.get('custo_frete') or 0),
            int(r.get('devolvido') or 0),
            sql_null(r.get('observacoes')),
            sql_null(r.get('data_criacao'))
        ))

    # =====================================================
    # INSERT EM LOTE
    # =====================================================
    insert_sql = """
    INSERT INTO fato_vendas
      (numero_venda, tempo_id, cliente_id, produto_id, loja_id, quantidade,
       preco_unitario_venda, preco_total, desconto_valor, desconto_percentual,
       valor_liquido, margem_bruta, imposto_cobrado, tipo_pagamento, status_venda,
       data_entrega_prevista, data_entrega_real, custo_frete, devolvido,
       observacoes, data_criacao)
    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    ON DUPLICATE KEY UPDATE
        preco_total = VALUES(preco_total),
        valor_liquido = VALUES(valor_liquido),
        status_venda = VALUES(status_venda)
    """

    logger.info("Inserindo %d vendas em lote(s) de %d", len(rows), BATCH_SIZE)
    for i in range(0, len(rows), BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)

    logger.info("fato_vendas carregado com sucesso")



    # -------------------- INSERT --------------------
    insert_sql = """
    INSERT INTO fato_vendas (
        numero_venda, tempo_id, cliente_id, produto_id, loja_id,
        quantidade, preco_unitario_venda, preco_total,
        desconto_valor, desconto_percentual, valor_liquido,
        margem_bruta, imposto_cobrado, tipo_pagamento, status_venda,
        data_entrega_prevista, data_entrega_real, custo_frete,
        devolvido, observacoes, data_criacao
    )
    VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
    ON DUPLICATE KEY UPDATE
        preco_total = VALUES(preco_total),
        valor_liquido = VALUES(valor_liquido),
        status_venda = VALUES(status_venda)
    """

    logger.info("Inserindo %d vendas em lote(s) de %d", len(rows), BATCH_SIZE)

    for i in range(0, len(rows), BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)

    logger.info("fato_vendas carregado com sucesso")





def load_banco(db: MySQLDB):
    path = os.path.join(BASE_PATH, 'banco')
    logger.info("Iniciando load BANCO desde %s", path)

    # contas naturais -> upsert dim_conta_bancaria (natural numero_conta)
    contas_file = os.path.join(path, 'dim_conta_bancaria_natural.csv')
    if os.path.exists(contas_file):
        df_contas = pd.read_csv(contas_file, keep_default_na=False, na_values=[""])
        contas_map = upsert_dim_generic(db, df_contas, table='dim_conta_bancaria',
                                       natural_col='numero_conta',
                                       insert_cols=['numero_conta','tipo_conta','agencia','banco','saldo_inicial','data_abertura','status_conta'],
                                       unique_col='numero_conta')
    else:
        contas_map = {}

    trans_file = os.path.join(path, 'fato_transacoes_bancarias.csv')
    if not os.path.exists(trans_file):
        logger.warning("! fato_transacoes_bancarias.csv não encontrado")
        return
    df_trx = pd.read_csv(trans_file, parse_dates=['data_transacao','data_criacao'], keep_default_na=False, na_values=[""])

    tempo_cache = {}
    def rt(dt):
        if pd.isna(dt): return None
        d = pd.to_datetime(dt).date()
        if d not in tempo_cache: tempo_cache[d] = get_or_create_tempo(db, d)
        return tempo_cache[d]

    insert_sql = """
      INSERT INTO fato_transacoes_bancarias
      (numero_transacao, tempo_id, cliente_id, conta_id, tipo_transacao, valor_transacao, saldo_anterior, saldo_posterior,
       status_transacao, eh_transacao_internacional, eh_transacao_suspeita, risco_score, fraude_confirmada, data_criacao)
      VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE valor_transacao=VALUES(valor_transacao), status_transacao=VALUES(status_transacao)
    """
    rows = []
    for _, r in df_trx.iterrows():
        tempo_id = rt(r.get('data_transacao'))
        conta_sk = contas_map.get(r.get('conta_numero'))
        rows.append((
            r.get('numero_transacao'),
            tempo_id,
            None,                # cliente_id será resolvido no ETL por relação com conta (pode implementar mapping por documento)
            conta_sk,
            r.get('tipo_transacao'),
            float(r.get('valor_transacao') or 0),
            float(r.get('saldo_anterior') or 0),
            float(r.get('saldo_posterior') or 0),
            r.get('status_transacao'),
            int(r.get('eh_transacao_internacional') or 0),
            int(r.get('eh_transacao_suspeita') or 0),
            float(r.get('risco_score') or 0),
            int(r.get('fraude_confirmada') or 0),
            r.get('data_criacao') or datetime.now()
        ))
    for i in range(0, len(rows), BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)
    logger.info(" fato_transacoes_bancarias carregado")

def load_saude(db: MySQLDB):
    path = os.path.join(BASE_PATH, 'saude')
    logger.info("Iniciando load SAUDE desde %s", path)
    paciente_file = os.path.join(path, 'dim_paciente.csv')
    if os.path.exists(paciente_file):
        df_pac = pd.read_csv(paciente_file, parse_dates=['data_nascimento','data_inscricao'], keep_default_na=False, na_values=[""])
        map_pac = upsert_dim_generic(db, df_pac, table='dim_cliente', natural_col='uuid_global',
                                    insert_cols=['uuid_global','nome','data_nascimento','genero','telefone','email','data_criacao'],
                                    unique_col='uuid_global')
    else:
        map_pac = {}
    med_file = os.path.join(path, 'dim_medico.csv')
    if os.path.exists(med_file):
        df_med = pd.read_csv(med_file, keep_default_na=False, na_values=[""])
        map_med = upsert_dim_generic(db, df_med, table='dim_medico', natural_col='codigo_medico',
                                    insert_cols=['codigo_medico','nome','especialidade','numero_de_ordem','unidade','email','telefone'],
                                    unique_col='codigo_medico')
    else:
        map_med = {}
    fact_file = os.path.join(path, 'fato_consultas_saude.csv')
    if not os.path.exists(fact_file):
        logger.warning("! fato_consultas_saude.csv não encontrado")
        return
    df = pd.read_csv(fact_file, parse_dates=['data_consulta','data_criacao'], keep_default_na=False, na_values=[""])
    tempo_cache = {}
    def rt(dt):
        if pd.isna(dt): return None
        d = pd.to_datetime(dt).date()
        if d not in tempo_cache: tempo_cache[d] = get_or_create_tempo(db, d)
        return tempo_cache[d]

    insert_sql = """
      INSERT INTO fato_consultas_saude
      (numero_consulta, tempo_id, cliente_id, medico_id, tipo_consulta, tempo_espera_min, tempo_duracao_min, custo_consulta, valor_pago, prescricao_emitida, reincidente, satisfacao_paciente, observacoes_clinicas, data_criacao)
      VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE valor_pago=VALUES(valor_pago)
    """
    rows = []
    for _, r in df.iterrows():
        tempo_id = rt(r.get('data_consulta'))
        cliente_sk = map_pac.get(r.get('cliente_uuid'))
        medico_sk = map_med.get(r.get('medico_codigo'))
        rows.append((
            r.get('numero_consulta'),
            tempo_id,
            cliente_sk,
            medico_sk,
            r.get('tipo_consulta'),
            int(r.get('tempo_espera_min') or 0),
            int(r.get('tempo_duracao_min') or 0),
            float(r.get('custo_consulta') or 0),
            float(r.get('valor_pago') or 0),
            int(r.get('prescricao_emitida') or 0),
            int(r.get('reincidente') or 0),
            float(r.get('satisfacao_paciente') or 0),
            r.get('observacoes_clinicas'),
            r.get('data_criacao') or datetime.now()
        ))
    for i in range(0, len(rows), BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)
    logger.info(" fato_consultas_saude carregado")

def load_educacao(db: MySQLDB):
    path = os.path.join(BASE_PATH, 'educacao')
    logger.info("Iniciando load EDUCACAO desde %s", path)
    # dim_curso, dim_instrutor, fato_inscricoes_educacao
    curso_file = os.path.join(path, 'dim_curso.csv')
    if os.path.exists(curso_file):
        df_curso = pd.read_csv(curso_file, keep_default_na=False, na_values=[""])
        curso_map = upsert_dim_generic(db, df_curso, table='dim_curso', natural_col='codigo_curso',
                                      insert_cols=['codigo_curso','nome_curso','categoria','carga_horaria','preco'],
                                      unique_col='codigo_curso')
    else:
        curso_map = {}
    instr_file = os.path.join(path, 'dim_instrutor.csv')
    if os.path.exists(instr_file):
        df_ins = pd.read_csv(instr_file, keep_default_na=False, na_values=[""])
        instr_map = upsert_dim_generic(db, df_ins, table='dim_instrutor', natural_col='codigo_instrutor',
                                       insert_cols=['codigo_instrutor','nome','area_formacao','email','telefone'],
                                       unique_col='codigo_instrutor')
    else:
        instr_map = {}
    fact_file = os.path.join(path, 'fato_inscricoes_educacao.csv')
    if not os.path.exists(fact_file):
        logger.warning("! fato_inscricoes_educacao.csv não encontrado")
        return
    df = pd.read_csv(fact_file, parse_dates=['data_inscricao','data_conclusao','data_criacao'], keep_default_na=False, na_values=[""])
    tempo_cache = {}
    def rt(dt):
        if pd.isna(dt): return None
        d = pd.to_datetime(dt).date()
        if d not in tempo_cache: tempo_cache[d] = get_or_create_tempo(db, d)
        return tempo_cache[d]
    insert_sql = """
      INSERT INTO fato_inscricoes_educacao
      (numero_inscricao, tempo_id, cliente_id, curso_id, instrutor_id, valor_total_curso, valor_pago, valor_pendente, tipo_pagamento, data_inscricao, data_inicio, data_conclusao, horas_assistidas, horas_totais_curso, progresso_percentual, concluido, nota_final, data_criacao)
      VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE valor_pago=VALUES(valor_pago)
    """
    rows=[]
    for _, r in df.iterrows():
        tempo_id = rt(r.get('data_inscricao'))
        cliente_sk = None  # generator used cliente_uuid random - mapping can be implemented
        curso_sk = curso_map.get(r.get('curso_codigo'))
        instr_sk = instr_map.get(r.get('instrutor_codigo'))
        rows.append((
            r.get('numero_inscricao'),
            tempo_id,
            cliente_sk,
            curso_sk,
            instr_sk,
            float(r.get('valor_total_curso') or 0),
            float(r.get('valor_pago') or 0),
            float(r.get('valor_pendente') or 0),
            r.get('tipo_pagamento'),
            r.get('data_inscricao'),
            None,
            r.get('data_conclusao'),
            None,
            None,
            None,
            int(r.get('concluido') or 0),
            float(r.get('nota_final') or 0),
            r.get('data_criacao') or datetime.now()
        ))
    for i in range(0,len(rows),BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)
    logger.info(" fato_inscricoes_educacao carregado")

def load_logistica(db: MySQLDB):
    path = os.path.join(BASE_PATH, 'logistica')
    logger.info("Iniciando load LOGISTICA desde %s", path)
    mot_file = os.path.join(path, 'dim_motorista.csv')
    if os.path.exists(mot_file):
        df_mot = pd.read_csv(mot_file, keep_default_na=False, na_values=[""])
        mot_map = upsert_dim_generic(db, df_mot, table='dim_motorista', natural_col='codigo_motorista',
                                    insert_cols=['codigo_motorista','nome','categoria_carta','experiencia_anos','telefone'],
                                    unique_col='codigo_motorista')
    else:
        mot_map = {}
    vec_file = os.path.join(path, 'dim_veiculo.csv')
    if os.path.exists(vec_file):
        df_vec = pd.read_csv(vec_file, keep_default_na=False, na_values=[""])
        vec_map = upsert_dim_generic(db, df_vec, table='dim_veiculo', natural_col='codigo_veiculo',
                                    insert_cols=['codigo_veiculo','matricula','modelo','tipo','ano'],
                                    unique_col='codigo_veiculo')
    else:
        vec_map = {}
    fact_file = os.path.join(path, 'fato_entregas_logistica.csv')
    if not os.path.exists(fact_file):
        logger.warning("! fato_entregas_logistica.csv não encontrado")
        return
    df = pd.read_csv(fact_file, parse_dates=['data_coleta','data_criacao'], keep_default_na=False, na_values=[""])
    tempo_cache = {}
    def rt(dt):
        if pd.isna(dt): return None
        d = pd.to_datetime(dt).date()
        if d not in tempo_cache: tempo_cache[d] = get_or_create_tempo(db, d)
        return tempo_cache[d]
    insert_sql = """
      INSERT INTO fato_entregas_logistica
      (numero_entrega, tempo_id, cliente_id, veiculo_id, motorista_id, distancia_km, tempo_previsto_min, tempo_real_min,
       entrega_atrasada, custo_entrega, status_entrega, sla_status, avaliacao_motorista, avaliacao_cliente, data_criacao)
      VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE custo_entrega=VALUES(custo_entrega)
    """
    rows=[]
    for _, r in df.iterrows():
        tempo_id = rt(r.get('data_coleta'))
        cliente_sk = None
        veiculo_sk = vec_map.get(r.get('veiculo_codigo'))
        motorista_sk = mot_map.get(r.get('motorista_codigo'))
        rows.append((
            r.get('numero_entrega'),
            tempo_id,
            cliente_sk,
            veiculo_sk,
            motorista_sk,
            float(r.get('distancia_km') or 0),
            int(r.get('tempo_previsto_min') or 0),
            int(r.get('tempo_real_min') or 0),
            int(r.get('entrega_atrasada') or 0),
            float(r.get('custo_entrega') or 0),
            r.get('status_entrega'),
            r.get('sla_status'),
            float(r.get('avaliacao_motorista') or 0),
            float(r.get('avaliacao_cliente') or 0),
            r.get('data_criacao') or datetime.now()
        ))
    for i in range(0,len(rows),BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)
    logger.info(" fato_entregas_logistica carregado")

def load_telecom(db: MySQLDB):
    path = os.path.join(BASE_PATH, 'telecom')
    logger.info("Iniciando load TELECOM desde %s", path)
    planos_file = os.path.join(path, 'dim_plano_telecom.csv')
    if os.path.exists(planos_file):
        df_planos = pd.read_csv(planos_file, keep_default_na=False, na_values=[""])
        plano_map = upsert_dim_generic(db, df_planos, table='dim_plano_telecom', natural_col='codigo_plano',
                                      insert_cols=['codigo_plano','nome_plano','tipo','franquia_internet_gb','minutos_incluidos','preco'],
                                      unique_col='codigo_plano')
    else:
        plano_map = {}
    consumo_file = os.path.join(path, 'fato_consumo_telecom.csv')
    if not os.path.exists(consumo_file):
        logger.warning("! fato_consumo_telecom.csv não encontrado")
        return
    df = pd.read_csv(consumo_file, parse_dates=['data_consumo','data_criacao'], keep_default_na=False, na_values=[""])
    tempo_cache = {}
    def rt(dt):
        if pd.isna(dt): return None
        d = pd.to_datetime(dt).date()
        if d not in tempo_cache: tempo_cache[d] = get_or_create_tempo(db, d)
        return tempo_cache[d]
    insert_sql = """
      INSERT INTO fato_consumo_telecom
      (numero_consumo, tempo_id, cliente_id, plano_id, periodo_mes, periodo_ano, minutos_usados, dados_consumidos_gb, receita_mensal, propensao_churn_score, volume_alto, data_criacao)
      VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
      ON DUPLICATE KEY UPDATE receita_mensal=VALUES(receita_mensal)
    """
    rows=[]
    for _, r in df.iterrows():
        tempo_id = rt(r.get('data_consumo'))
        cliente_sk = None
        plano_sk = plano_map.get(r.get('plano_codigo'))
        rows.append((
            r.get('numero_consumo'),
            tempo_id,
            cliente_sk,
            plano_sk,
            int(r.get('periodo_mes') or 0),
            int(r.get('periodo_ano') or 0),
            int(r.get('minutos_usados') or 0),
            float(r.get('dados_consumidos_gb') or 0),
            float(r.get('receita_mensal') or 0),
            float(r.get('propensao_churn_score') or 0),
            int(r.get('volume_alto') or 0),
            r.get('data_criacao') or datetime.now()
        ))
    for i in range(0,len(rows),BATCH_SIZE):
        db.executemany(insert_sql, rows[i:i+BATCH_SIZE], commit=True)
    logger.info(" fato_consumo_telecom carregado")

# ---------- MAIN ----------
def main():
    t0 = time.time()
    db = MySQLDB(DB_CONFIG)
    try:
        db.connect()
        load_retail(db)
        load_banco(db)
        load_saude(db)
        load_educacao(db)
        load_logistica(db)
        load_telecom(db)
        elapsed = time.time() - t0
        logger.info("ETL load concluído em %.1f segundos", elapsed)
    except Exception as e:
        logger.exception(" Erro crítico no ETL load: %s", e)
    finally:
        db.close()

if __name__ == "__main__":
    main()