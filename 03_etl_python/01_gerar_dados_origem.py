"""
GERADOR DE DADOS - GRUPO ALÇADA
Cria dados realistas para todas as 6 unidades de negócio
Autor: Sistema ETL Alçada
Data: 2024
"""
"""
Generator de dados compatível com o Data Warehouse (MySQL alcada_dw)
Gera CSVs com nomes de colunas idênticos às tabelas do DW (dimensões + fatos).
Requer: faker, pandas, numpy
pip install faker pandas numpy
Ajuste BASE_PATH para a pasta onde quer salvar os CSVs.
"""

import pandas as pd
import numpy as np
import uuid
import random
import json
from faker import Faker
from datetime import datetime, timedelta
import os

fake = Faker('pt_PT')
np.random.seed(42)
random.seed(42)

# Ajuste aqui o caminho base onde os CSVs serão gravados
BASE_PATH = r"C:\Alcada_BI_Project\01_dados_origem"

# Volumes (você pode alterar)
NUM_RECORDS_RETAIL = 150000
NUM_RECORDS_BANCO = 200000
NUM_RECORDS_SAUDE = 100000
NUM_RECORDS_EDUCACAO = 50000
NUM_RECORDS_LOGISTICA = 120000
NUM_RECORDS_TELECOM = 180000

# Cria pastas se não existirem
subfolders = ['retail', 'banco', 'saude', 'educacao', 'logistica', 'telecom']
for sf in subfolders:
    os.makedirs(os.path.join(BASE_PATH, sf), exist_ok=True)

def gen_uuid():
    return str(uuid.uuid4())

def normalize_phone(p):
    if pd.isna(p):
        return None
    s = str(p).replace(" ", "").replace("-", "").replace("(", "").replace(")", "")
    return s if len(s) >= 9 else None

# ---------------- RETAIL ----------------
def generate_retail():
    print("Gerando RETAIL (compatível DW)...")
    num_clientes = 15000
    clientes = pd.DataFrame({
        'uuid_global': [gen_uuid() for _ in range(num_clientes)],
        'nome': [fake.name() for _ in range(num_clientes)],
        'genero': [random.choice(['M','F']) for _ in range(num_clientes)],
        'data_nascimento': [fake.date_of_birth(minimum_age=18, maximum_age=80) for _ in range(num_clientes)],
        'telefone': [normalize_phone(fake.phone_number()) for _ in range(num_clientes)],
        'email': [fake.email() for _ in range(num_clientes)],
        'tipo_cliente': [random.choice(['Pessoa Física','Pessoa Jurídica']) for _ in range(num_clientes)],
        'status_cliente': [random.choice(['ATIVO','INATIVO']) for _ in range(num_clientes)],
        'documento_id': [str(np.random.randint(100000000,999999999)) for _ in range(num_clientes)],
        'endereco': [fake.address().replace("\n", ", ") for _ in range(num_clientes)],
        'cidade': [fake.city() for _ in range(num_clientes)],
        'estado': [fake.state() for _ in range(num_clientes)],
        'cep': [fake.postcode() for _ in range(num_clientes)],
        'origem_sources': [json.dumps({'canal': random.choice(['web','loja','callcenter']), 'campanha': fake.word()}) for _ in range(num_clientes)],
        'unidade_negocio': ['Retail' for _ in range(num_clientes)],
        'segmento_negocio': [random.choice(['Retail','Atacado']) for _ in range(num_clientes)],
        'cliente_vip': [1 if random.random() < 0.02 else 0 for _ in range(num_clientes)],
        'rfm_recencia': [None for _ in range(num_clientes)],
        'rfm_frequencia': [None for _ in range(num_clientes)],
        'rfm_monetario': [None for _ in range(num_clientes)],
        'segmento_rfm': [None for _ in range(num_clientes)],
        'data_primeira_compra': [None for _ in range(num_clientes)],
        'data_ultima_compra': [None for _ in range(num_clientes)],
        'lifetime_value': [0.0 for _ in range(num_clientes)],
        'numero_transacoes': [0 for _ in range(num_clientes)],
        'churn_risk_score': [None for _ in range(num_clientes)],
        'data_cadastro': [fake.date_between(start_date='-5y') for _ in range(num_clientes)]
    })
    clientes.to_csv(os.path.join(BASE_PATH, 'retail', 'dim_cliente.csv'), index=False)
    print("  -> dim_cliente.csv")

    # lojas (dim_loja)
    num_lojas = 45
    lojas = pd.DataFrame({
        'codigo_loja': [f"LOJ_{str(i).zfill(3)}" for i in range(1, num_lojas+1)],
        'nome_loja': [f"Alçada Retail - {fake.city()}" for _ in range(num_lojas)],
        'nome_fantasia': [fake.company() for _ in range(num_lojas)],
        'tipo_loja': [random.choice(['Física','Outlet','Hiper']) for _ in range(num_lojas)],
        'formato_loja': [random.choice(['Pequeno','Médio','Grande']) for _ in range(num_lojas)],
        'endereco': [fake.address().replace("\n", ", ") for _ in range(num_lojas)],
        'cidade': [fake.city() for _ in range(num_lojas)],
        'estado': [fake.state() for _ in range(num_lojas)],
        'cep': [fake.postcode() for _ in range(num_lojas)],
        'latitude': [round(random.uniform(-34.0, 38.0),6) for _ in range(num_lojas)],
        'longitude': [round(random.uniform(-9.0, 40.0),6) for _ in range(num_lojas)],
        'regiao_id': [None for _ in range(num_lojas)],  # ETL fará o mapeamento para dim_regiao
        'area_m2': [random.randint(50,5000) for _ in range(num_lojas)],
        'capacidade_pdv': [random.randint(1,50) for _ in range(num_lojas)],
        'numero_funcionarios': [random.randint(5,200) for _ in range(num_lojas)],
        'gerente_responsavel': [fake.name() for _ in range(num_lojas)],
        'telefone_loja': [normalize_phone(fake.phone_number()) for _ in range(num_lojas)],
        'email_loja': [fake.company_email() for _ in range(num_lojas)],
        'status_loja': [random.choice(['OPERACIONAL','FECHADA']) for _ in range(num_lojas)],
        'data_abertura': [fake.date_between(start_date='-10y') for _ in range(num_lojas)],
        'performance_score': [random.randint(40,100) for _ in range(num_lojas)]
    })
    lojas.to_csv(os.path.join(BASE_PATH, 'retail', 'dim_loja.csv'), index=False)
    print("  -> dim_loja.csv")

    # produtos (dim_produto)
    num_produtos = 5000
    categorias = ['Alimentos','Bebidas','Higiene','Eletrónica','Têxteis','Desporto']
    produtos = pd.DataFrame({
        'codigo_produto': [f"PRD_{str(i).zfill(6)}" for i in range(1, num_produtos+1)],
        'codigo_ean': [str(np.random.randint(1000000000000,9999999999999)) for _ in range(num_produtos)],
        'nome_produto': [fake.word().title() + f" {i}" for i in range(1,num_produtos+1)],
        'categoria': [random.choice(categorias) for _ in range(num_produtos)],
        'subcategoria': [None for _ in range(num_produtos)],
        'marca': [fake.company() for _ in range(num_produtos)],
        'preco_unitario': np.round(np.random.uniform(5,300,num_produtos),2),
        'preco_custo': np.round(np.random.uniform(2,150,num_produtos),2),
        'estoque_atual': np.random.randint(0,1000,num_produtos),
        'status_produto': ['ATIVO' for _ in range(num_produtos)],
        'data_lancamento': [fake.date_between(start_date='-5y') for _ in range(num_produtos)]
    })
    produtos.to_csv(os.path.join(BASE_PATH, 'retail', 'dim_produto.csv'), index=False)
    print("  -> dim_produto.csv")

    # fato_vendas (gera vendas com colunas compatíveis com fato_vendas)
    vendas = []
    for _ in range(NUM_RECORDS_RETAIL):
        loja = lojas.sample(1).iloc[0]
        prod = produtos.sample(1).iloc[0]
        cliente = clientes.sample(1).iloc[0] if random.random() > 0.1 else None
        data_venda = fake.date_between(start_date='-3y')
        preco_unit = float(prod['preco_unitario'])
        quantidade = random.randint(1,5)
        desconto_valor = round(preco_unit * quantidade * random.uniform(0,0.25),2)
        valor_total = round(preco_unit * quantidade - desconto_valor,2)

        vendas.append({
            'numero_venda': f"VND_{gen_uuid()}",
            'data_venda': data_venda,                # usado pelo ETL para mapear dim_tempo
            'tempo_id': None,                        # ETL deve resolver (mapear data_venda -> tempo_id)
            'cliente_id_natural': cliente['uuid_global'] if cliente is not None else None,  # natural key
            'produto_codigo': prod['codigo_produto'],
            'loja_codigo': loja['codigo_loja'],
            'quantidade': quantidade,
            'preco_unitario_venda': preco_unit,
            'preco_total': round(preco_unit * quantidade,2),
            'desconto_valor': desconto_valor,
            'desconto_percentual': round(desconto_valor / (preco_unit * quantidade) * 100,2) if preco_unit*quantidade>0 else 0,
            'valor_liquido': valor_total,
            'margem_bruta': round((valor_total - prod['preco_custo']*quantidade),2),
            'imposto_cobrado': round(valor_total * 0.15,2),
            'tipo_pagamento': random.choice(['Dinheiro','Cartão','Transferência']),
            'status_venda': random.choice(['CONCLUIDA','CANCELADA']),
            'data_entrega_prevista': data_venda + timedelta(days=random.randint(0,7)),
            'data_entrega_real': data_venda + timedelta(days=random.randint(0,10)),
            'custo_frete': round(random.uniform(1,20),2),
            'devolvido': 1 if random.random() < 0.01 else 0,
            'observacoes': None,
            'data_criacao': datetime.now()
        })
    vendas_df = pd.DataFrame(vendas)
    vendas_df.to_csv(os.path.join(BASE_PATH, 'retail', 'fato_vendas.csv'), index=False)
    print(f"  -> fato_vendas.csv ({len(vendas_df)} linhas)")

# ---------------- BANCO ----------------
def generate_banco():
    print("Gerando BANCO (compatível DW)...")
    num_clientes = 20000
    clientes = pd.DataFrame({
        'uuid_global': [gen_uuid() for _ in range(num_clientes)],
        'nome': [fake.name() for _ in range(num_clientes)],
        'email': [fake.email() for _ in range(num_clientes)],
        'telefone': [normalize_phone(fake.phone_number()) for _ in range(num_clientes)],
        'data_criacao_conta': [fake.date_between(start_date='-8y') for _ in range(num_clientes)]
    })
    clientes.to_csv(os.path.join(BASE_PATH, 'banco', 'dim_cliente_banco.csv'), index=False)
    print("  -> dim_cliente_banco.csv")

    # contas (dim_conta_bancaria natural)
    num_contas = 25000
    contas = pd.DataFrame({
        'numero_conta': [f"ACC_{gen_uuid()}" for _ in range(num_contas)],
        'tipo_conta': [random.choice(['Conta Corrente','Poupança']) for _ in range(num_contas)],
        'agencia': [f"AG{random.randint(1,999)}" for _ in range(num_contas)],
        'banco': [fake.company() for _ in range(num_contas)],
        'saldo_inicial': np.round(np.random.uniform(0,1000000,num_contas),2),
        'data_abertura': [fake.date_between(start_date='-8y') for _ in range(num_contas)],
        'status_conta': [random.choice(['ATIVA','INATIVA']) for _ in range(num_contas)]
    })
    contas.to_csv(os.path.join(BASE_PATH, 'banco', 'dim_conta_bancaria_natural.csv'), index=False)
    print("  -> dim_conta_bancaria_natural.csv")

    # fato_transacoes_bancarias
    transacoes = []
    for _ in range(NUM_RECORDS_BANCO):
        conta = contas.sample(1).iloc[0]
        data = fake.date_between(start_date='-2y')
        valor = round(np.random.exponential(200),2) + 1
        transacoes.append({
            'numero_transacao': f"TRX_{gen_uuid()}",
            'data_transacao': data,
            'tempo_id': None,
            'conta_numero': conta['numero_conta'],
            'cliente_uuid': None,
            'tipo_transacao': random.choice(['Depósito','Levantamento','Transferência','Pagamento']),
            'valor_transacao': valor,
            'saldo_anterior': round(max(0, valor + np.random.uniform(0,1000)),2),
            'saldo_posterior': round(np.random.uniform(0,100000),2),
            'status_transacao': random.choice(['PROCESSADA','PENDENTE','RECUSADA']),
            'eh_transacao_internacional': 1 if random.random() < 0.01 else 0,
            'eh_transacao_suspeita': 1 if random.random() < 0.02 else 0,
            'risco_score': round(min(100, np.random.normal(30,15)),2),
            'fraude_confirmada': 1 if random.random() < 0.001 else 0,
            'observacoes': None,
            'data_criacao': datetime.now()
        })
    transacoes_df = pd.DataFrame(transacoes)
    transacoes_df.to_csv(os.path.join(BASE_PATH, 'banco', 'fato_transacoes_bancarias.csv'), index=False)
    print(f"  -> fato_transacoes_bancarias.csv ({len(transacoes_df)} linhas)")

# ---------------- SAÚDE ----------------
def generate_saude():
    print("Gerando SAÚDE (compatível DW)...")
    num_pacientes = 18000
    pacientes = pd.DataFrame({
        'uuid_global': [gen_uuid() for _ in range(num_pacientes)],
        'nome': [fake.name() for _ in range(num_pacientes)],
        'data_nascimento': [fake.date_of_birth(minimum_age=0, maximum_age=95) for _ in range(num_pacientes)],
        'genero': [random.choice(['M','F']) for _ in range(num_pacientes)],
        'telefone': [normalize_phone(fake.phone_number()) for _ in range(num_pacientes)],
        'email': [fake.email() for _ in range(num_pacientes)],
        'data_inscricao': [fake.date_between(start_date='-5y') for _ in range(num_pacientes)]
    })
    pacientes.to_csv(os.path.join(BASE_PATH, 'saude', 'dim_paciente.csv'), index=False)
    print("  -> dim_paciente.csv")

    # medicos (dim_medico)
    num_medicos = 250
    especialidades = ['Cardiologia','Neurologia','Ortopedia','Dermatologia','Pediatria','Ginecologia']
    medicos = pd.DataFrame({
        'codigo_medico': [f"MED_{str(i).zfill(5)}" for i in range(1, num_medicos+1)],
        'nome': [fake.name() for _ in range(num_medicos)],
        'especialidade': [random.choice(especialidades) for _ in range(num_medicos)],
        'numero_de_ordem': [str(np.random.randint(10000,99999)) for _ in range(num_medicos)],
        'unidade': [fake.city() for _ in range(num_medicos)],
        'email': [fake.email() for _ in range(num_medicos)],
        'telefone': [normalize_phone(fake.phone_number()) for _ in range(num_medicos)]
    })
    medicos.to_csv(os.path.join(BASE_PATH, 'saude', 'dim_medico.csv'), index=False)
    print("  -> dim_medico.csv")

    # fato_consultas_saude
    consultas = []
    for _ in range(NUM_RECORDS_SAUDE):
        paciente = pacientes.sample(1).iloc[0]
        medico = medicos.sample(1).iloc[0]
        data = fake.date_between(start_date='-2y')
        espera = random.randint(0,180)
        valor = round(np.random.uniform(20,300),2)
        consultas.append({
            'numero_consulta': f"CNS_{gen_uuid()}",
            'data_consulta': data,
            'tempo_id': None,
            'cliente_uuid': paciente['uuid_global'],
            'medico_codigo': medico['codigo_medico'],
            'tipo_consulta': random.choice(['Consulta','Emergência','Retorno']),
            'tempo_espera_min': espera,
            'tempo_duracao_min': random.randint(5,120),
            'custo_consulta': valor,
            'valor_pago': valor if random.random() > 0.05 else 0,
            'prescricao_emitida': 1 if random.random() > 0.3 else 0,
            'reincidente': 1 if random.random() < 0.05 else 0,
            'satisfacao_paciente': round(np.random.uniform(1,5),2),
            'observacoes_clinicas': None,
            'data_criacao': datetime.now()
        })
    consultas_df = pd.DataFrame(consultas)
    consultas_df.to_csv(os.path.join(BASE_PATH, 'saude', 'fato_consultas_saude.csv'), index=False)
    print(f"  -> fato_consultas_saude.csv ({len(consultas_df)} linhas)")

# ---------------- EDUCACAO ----------------
def generate_educacao():
    print("Gerando EDUCACAO (compatível DW)...")
    num_cursos = 120
    cursos = pd.DataFrame({
        'codigo_curso': [f"CRS_{str(i).zfill(4)}" for i in range(1, num_cursos+1)],
        'nome_curso': [fake.sentence(nb_words=3) for _ in range(num_cursos)],
        'categoria': [random.choice(['Programação','Design','Marketing','Contabilidade','Gestão']) for _ in range(num_cursos)],
        'carga_horaria': np.random.randint(10,200,num_cursos),
        'preco': np.round(np.random.uniform(50,2000,num_cursos),2)
    })
    cursos.to_csv(os.path.join(BASE_PATH, 'educacao', 'dim_curso.csv'), index=False)
    print("  -> dim_curso.csv")

    num_instrutores = 80
    instrutores = pd.DataFrame({
        'codigo_instrutor': [f"INS_{str(i).zfill(3)}" for i in range(1, num_instrutores+1)],
        'nome': [fake.name() for _ in range(num_instrutores)],
        'area_formacao': [random.choice(['TI','Design','Marketing','Finanças']) for _ in range(num_instrutores)],
        'email': [fake.email() for _ in range(num_instrutores)],
        'telefone': [normalize_phone(fake.phone_number()) for _ in range(num_instrutores)]
    })
    instrutores.to_csv(os.path.join(BASE_PATH, 'educacao', 'dim_instrutor.csv'), index=False)
    print("  -> dim_instrutor.csv")

    inscricoes = []
    for _ in range(NUM_RECORDS_EDUCACAO):
        aluno_id = gen_uuid()
        curso = cursos.sample(1).iloc[0]
        instr = instrutores.sample(1).iloc[0]
        data_insc = fake.date_between(start_date='-2y')
        valor_pago = round(np.random.uniform(0, curso['preco']),2)
        concluido = 1 if random.random() < 0.6 else 0
        inscricoes.append({
            'numero_inscricao': f"INS_{gen_uuid()}",
            'data_inscricao': data_insc,
            'tempo_id': None,
            'cliente_uuid': gen_uuid(),   # natural key cliente (ETL mapeia com dim_cliente)
            'curso_codigo': curso['codigo_curso'],
            'instrutor_codigo': instr['codigo_instrutor'],
            'valor_total_curso': curso['preco'],
            'valor_pago': valor_pago,
            'concluido': concluido,
            'nota_final': round(np.random.uniform(0,20),2) if concluido==1 else None,
            'data_conclusao': data_insc + timedelta(days=random.randint(30,400)) if concluido==1 else None,
            'data_criacao': datetime.now()
        })
    inscricoes_df = pd.DataFrame(inscricoes)
    inscricoes_df.to_csv(os.path.join(BASE_PATH, 'educacao', 'fato_inscricoes_educacao.csv'), index=False)
    print(f"  -> fato_inscricoes_educacao.csv ({len(inscricoes_df)} linhas)")

# ---------------- LOGISTICA ----------------
def generate_logistica():
    print("Gerando LOGÍSTICA (compatível DW)...")
    num_motoristas = 200
    motoristas = pd.DataFrame({
        'codigo_motorista': [f"MOT_{str(i).zfill(4)}" for i in range(1, num_motoristas+1)],
        'nome': [fake.name() for _ in range(num_motoristas)],
        'categoria_carta': [random.choice(['B','C','D']) for _ in range(num_motoristas)],
        'experiencia_anos': np.random.randint(0,30,num_motoristas),
        'telefone': [normalize_phone(fake.phone_number()) for _ in range(num_motoristas)]
    })
    motoristas.to_csv(os.path.join(BASE_PATH, 'logistica', 'dim_motorista.csv'), index=False)
    print("  -> dim_motorista.csv")

    num_veiculos = 150
    veiculos = pd.DataFrame({
        'codigo_veiculo': [f"VEC_{str(i).zfill(4)}" for i in range(1, num_veiculos+1)],
        'matricula': [f"{chr(random.randint(65,90))}{chr(random.randint(65,90))}{random.randint(10,99)}{chr(random.randint(65,90))}{chr(random.randint(65,90))}" for _ in range(num_veiculos)],
        'modelo': [fake.word().title() for _ in range(num_veiculos)],
        'tipo': [random.choice(['Carrinha','Camião','Moto','Carro']) for _ in range(num_veiculos)],
        'ano': np.random.randint(2000,2023,num_veiculos)
    })
    veiculos.to_csv(os.path.join(BASE_PATH, 'logistica', 'dim_veiculo.csv'), index=False)
    print("  -> dim_veiculo.csv")

    entregas = []
    for _ in range(NUM_RECORDS_LOGISTICA):
        moto = motoristas.sample(1).iloc[0]
        vec = veiculos.sample(1).iloc[0]
        dt_prev = fake.date_between(start_date='-2y')
        dias = random.randint(-3,8)
        dt_real = dt_prev + timedelta(days=dias)
        entregas.append({
            'numero_entrega': f"ENT_{gen_uuid()}",
            'data_coleta': dt_prev,
            'tempo_id': None,
            'cliente_uuid': gen_uuid(),
            'veiculo_codigo': vec['codigo_veiculo'],
            'motorista_codigo': moto['codigo_motorista'],
            'distancia_km': round(np.random.uniform(1,800),2),
            'tempo_previsto_min': random.randint(10,600),
            'tempo_real_min': random.randint(5,1000),
            'entrega_atrasada': 1 if dias>0 else 0,
            'custo_entrega': round(np.random.uniform(10,200),2),
            'status_entrega': random.choice(['PLANEJADA','EM_TRANSITO','ENTREGUE','ATRASADA']),
            'sla_status': 'OK' if random.random()>0.1 else 'NOK',
            'avaliacao_motorista': round(np.random.uniform(1,5),2),
            'avaliacao_cliente': round(np.random.uniform(1,5),2),
            'data_criacao': datetime.now()
        })
    entregas_df = pd.DataFrame(entregas)
    entregas_df.to_csv(os.path.join(BASE_PATH, 'logistica', 'fato_entregas_logistica.csv'), index=False)
    print(f"  -> fato_entregas_logistica.csv ({len(entregas_df)} linhas)")

# ---------------- TELECOM ----------------
def generate_telecom():
    print("Gerando TELECOM (compatível DW)...")
    num_clientes = 25000
    clientes = pd.DataFrame({
        'uuid_global': [gen_uuid() for _ in range(num_clientes)],
        'nome': [fake.name() for _ in range(num_clientes)],
        'email': [fake.email() for _ in range(num_clientes)],
        'telefone': [f"+351{np.random.randint(910000000,969999999)}" for _ in range(num_clientes)],
        'data_inscricao': [fake.date_between(start_date='-6y') for _ in range(num_clientes)]
    })
    clientes.to_csv(os.path.join(BASE_PATH, 'telecom', 'dim_cliente_telecom.csv'), index=False)
    print("  -> dim_cliente_telecom.csv")

    # planos (dim_plano_telecom)
    planos = pd.DataFrame({
        'codigo_plano': [f"PLN_{str(i).zfill(3)}" for i in range(1,31)],
        'nome_plano': [f"Plano {random.choice(['Basic','Standard','Premium'])}" for _ in range(30)],
        'tipo': [random.choice(['Voz','Internet','Combo']) for _ in range(30)],
        'franquia_internet_gb': np.random.randint(0,200,30),
        'minutos_incluidos': np.random.randint(0,5000,30),
        'preco': np.round(np.random.uniform(5,100,30),2)
    })
    planos.to_csv(os.path.join(BASE_PATH, 'telecom', 'dim_plano_telecom.csv'), index=False)
    print("  -> dim_plano_telecom.csv")

    # consumo (fato_consumo_telecom)
    consumos = []
    for _ in range(int(NUM_RECORDS_TELECOM*0.8)):
        assinatura = gen_uuid()
        data = fake.date_between(start_date='-1y')
        gb = round(np.random.uniform(0,50),2)
        consumos.append({
            'numero_consumo': f"CON_{gen_uuid()}",
            'data_consumo': data,
            'tempo_id': None,
            'cliente_uuid': gen_uuid(),
            'plano_codigo': random.choice(planos['codigo_plano'].values),
            'periodo_mes': data.month,
            'periodo_ano': data.year,
            'minutos_usados': np.random.randint(0,2000),
            'dados_consumidos_gb': gb,
            'receita_mensal': round(np.random.uniform(0,100),2),
            'propensao_churn_score': round(np.random.uniform(0,1),2),
            'volume_alto': 1 if gb>20 else 0,
            'data_criacao': datetime.now()
        })
    consumos_df = pd.DataFrame(consumos)
    consumos_df.to_csv(os.path.join(BASE_PATH, 'telecom', 'fato_consumo_telecom.csv'), index=False)
    print(f"  -> fato_consumo_telecom.csv ({len(consumos_df)} linhas)")

# ---------------- RUN ALL ----------------
if __name__ == "__main__":
    print("Iniciando geração de dados compatíveis com o DW...")
    generate_retail()
    generate_banco()
    generate_saude()
    generate_educacao()
    generate_logistica()
    generate_telecom()
    print("Geração concluída. CSVs gravados em:", BASE_PATH)
