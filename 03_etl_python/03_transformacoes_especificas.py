"""
TRANSFORMAÇÕES ESPECÍFICAS AVANÇADAS - GRUPO ALÇADA
Implementação completa de todas as transformações por segmento
Versão: 1.0
Author: BI Team
Data: Dezembro 2024
"""

import pandas as pd
import numpy as np
from datetime import datetime, timedelta
import logging

logger = logging.getLogger(__name__)

# ==================== RETAIL: ANÁLISE RFM AVANÇADA ====================

class RetailAnalytics:
    """Análise avançada do segmento Retail"""
    
    @staticmethod
    def calculate_ticket_metrics(vendas_df, produtos_df=None):
        """
        Calcula métricas de ticket e margem bruta
        """
        try:
            logger.info("Calculando métricas de ticket Retail...")
            
            vendas_copy = vendas_df.copy()
            
            # Criar colunas de valor se não existirem
            if 'valor_bruto' not in vendas_copy.columns:
                vendas_copy['valor_bruto'] = vendas_copy['valor_venda']
            
            if 'valor_liquido' not in vendas_copy.columns:
                vendas_copy['valor_liquido'] = vendas_copy['valor_venda']
            
            # Calcular margem
            vendas_copy['margem_bruta'] = vendas_copy['valor_bruto'] - vendas_copy['valor_liquido']
            vendas_copy['margem_percentual'] = (
                (vendas_copy['margem_bruta'] / vendas_copy['valor_bruto'] * 100)
                .round(2).fillna(0)
            )
            
            # Ticket médio
            vendas_copy['ticket_medio'] = vendas_copy['valor_liquido']
            
            # Estatísticas por loja
            loja_stats = vendas_copy.groupby('id_loja').agg({
                'valor_liquido': ['sum', 'mean', 'count'],
                'margem_percentual': 'mean'
            }).round(2)
            
            logger.info(f"✓ Métricas de ticket calculadas para {len(vendas_copy)} transações")
            return vendas_copy
        except Exception as e:
            logger.error(f"✗ Erro ao calcular métricas de ticket: {str(e)}")
            return vendas_df
    
    @staticmethod
    def advanced_rfm_segmentation(vendas_df):
        """
        Segmentação RFM avançada com 12 categorias
        R = Recency (dias desde última compra)
        F = Frequency (número de compras)
        M = Monetary (valor gasto)
        """
        try:
            logger.info("Executando segmentação RFM avançada...")
            
            vendas_copy = vendas_df.copy()
            
            # Converter data se necessário
            if 'data_venda' in vendas_copy.columns:
                vendas_copy['data_venda'] = pd.to_datetime(vendas_copy['data_venda'], errors='coerce')
            
            # Data de referência
            data_ref = vendas_copy['data_venda'].max() if 'data_venda' in vendas_copy.columns else datetime.now()
            
            # Agrupar por cliente
            if 'id_cliente' in vendas_copy.columns:
                rfm = vendas_copy.groupby('id_cliente').agg({
                    'data_venda': lambda x: (data_ref - x.max()).days if pd.notna(x.max()) else 0,
                    'id_venda': 'count',
                    'valor_venda': 'sum'
                }).reset_index()
                
                rfm.columns = ['id_cliente', 'recency', 'frequency', 'monetary']
                
                # Calcular quintis
                rfm['r_score'] = pd.qcut(rfm['recency'].rank(method='first'), 5, labels=[5,4,3,2,1], duplicates='drop')
                rfm['f_score'] = pd.qcut(rfm['frequency'].rank(method='first'), 5, labels=[1,2,3,4,5], duplicates='drop')
                rfm['m_score'] = pd.qcut(rfm['monetary'].rank(method='first'), 5, labels=[1,2,3,4,5], duplicates='drop')
                
                # Função de segmentação
                def segment_rfm(row):
                    r = int(row['r_score']) if pd.notna(row['r_score']) else 3
                    f = int(row['f_score']) if pd.notna(row['f_score']) else 3
                    m = int(row['m_score']) if pd.notna(row['m_score']) else 3
                    
                    if r >= 4 and f >= 4 and m >= 4:
                        return 'Champions'
                    elif r >= 3 and f >= 3 and m >= 3:
                        return 'Loyal'
                    elif r >= 4 and f >= 2:
                        return 'Potential'
                    elif r < 2 and f >= 3:
                        return 'At Risk'
                    elif r < 2 and f < 2:
                        return 'Lost'
                    elif r >= 4 and f == 1:
                        return 'New'
                    elif m >= 4:
                        return 'VIP'
                    elif r >= 3 and f >= 2:
                        return 'Engaged'
                    elif r < 3 and f >= 3:
                        return 'Need Attention'
                    elif r < 2 and m < 2:
                        return 'Dormant'
                    else:
                        return 'Recent'
                
                rfm['segmento'] = rfm.apply(segment_rfm, axis=1)
                
                # Merge com vendas
                vendas_copy = vendas_copy.merge(rfm[['id_cliente', 'segmento']], on='id_cliente', how='left')
            
            logger.info(f"✓ Segmentação RFM concluída - {vendas_copy['segmento'].nunique()} segmentos")
            return vendas_copy
        except Exception as e:
            logger.error(f"✗ Erro na segmentação RFM: {str(e)}")
            vendas_df['segmento'] = 'Não Classificado'
            return vendas_df

# ==================== BANCO: ANÁLISE DE RISCO E FRAUDE ====================

class BancoAnalytics:
    """Análise avançada do segmento Banco"""
    
    @staticmethod
    def fraud_risk_scoring(transacoes_df, contas_df):
        """
        Score de risco de fraude baseado em múltiplas regras
        """
        logger.info("Calculando score de fraude...")
        
        # Merge com dados de conta
        transacoes_merged = transacoes_df.merge(
            contas_df[['id_conta', 'saldo_inicial', 'tipo_conta']],
            on='id_conta',
            how='left'
        )
        
        score_fraude = np.zeros(len(transacoes_merged))
        
        # Regra 1: Valor alto
        alto_valor = transacoes_merged['valor'] > transacoes_merged['valor'].quantile(0.95)
        score_fraude += alto_valor * 25
        
        # Regra 2: Múltiplas transações em curto período
        transacoes_merged['data_hora'] = (
            pd.to_datetime(transacoes_merged['data_transacao'].astype(str) + ' ' + 
                          transacoes_merged['hora_transacao'].astype(str), errors='coerce')
        )
        
        # Agrupamento temporal
        for idx, row in transacoes_merged.iterrows():
            transacoes_proximas = transacoes_merged[
                (transacoes_merged['id_conta'] == row['id_conta']) &
                (transacoes_merged['data_hora'] != row['data_hora'])
            ]
            
            if len(transacoes_proximas) > 3:
                score_fraude[idx] += 20
        
        # Regra 3: Tipo de transação
        transferencia = transacoes_merged['tipo_transacao'] == 'Transferência'
        score_fraude += transferencia * 15
        
        # Regra 4: Status recusada
        recusada = transacoes_merged['status_transacao'] == 'Recusada'
        score_fraude += recusada * 30
        
        # Regra 5: Marcação prévia de suspeita
        suspeita_previa = transacoes_merged['suspeita_fraude'] == True
        score_fraude += suspeita_previa * 35
        
        # Classificação
        transacoes_merged['score_fraude'] = score_fraude
        transacoes_merged['nivel_risco'] = pd.cut(
            score_fraude,
            bins=[0, 25, 50, 75, 100],
            labels=['Baixo', 'Médio', 'Alto', 'Crítico']
        )
        
        logger.info(f"\nDistribuição de risco:\n{transacoes_merged['nivel_risco'].value_counts()}")
        logger.info(f"Transações suspeitas: {(score_fraude >= 50).sum()} ({(score_fraude >= 50).sum()/len(score_fraude)*100:.1f}%)")
        
        return transacoes_merged
    
    @staticmethod
    def daily_balance_calculation(contas_df, transacoes_df):
        """
        Calcula saldo diário incremental
        """
        logger.info("Calculando saldos diários...")
        
        transacoes_df['data_transacao'] = pd.to_datetime(transacoes_df['data_transacao'])
        
        daily_balances = []
        
        for conta_id in contas_df['id_conta'].unique():
            conta_transacoes = transacoes_df[
                transacoes_df['id_conta'] == conta_id
            ].sort_values('data_transacao')
            
            saldo_atual = contas_df[contas_df['id_conta'] == conta_id]['saldo_inicial'].values[0]
            
            for _, trans in conta_transacoes.iterrows():
                if trans['tipo_transacao'] in ['Depósito', 'Transferência para']:
                    saldo_atual += trans['valor']
                else:
                    saldo_atual -= trans['valor']
                
                daily_balances.append({
                    'id_conta': conta_id,
                    'data': trans['data_transacao'],
                    'saldo_final': saldo_atual
                })
        
        balances_df = pd.DataFrame(daily_balances)
        logger.info(f"✓ {len(balances_df)} saldos diários calculados")
        
        return balances_df

# ==================== SAÚDE: ANÁLISE DE TEMPOS E PADRÕES ====================

class SaudeAnalytics:
    """Análise avançada do segmento Saúde"""
    
    @staticmethod
    def wait_time_analytics(consultas_df, medicos_df):
        """
        Análise detalhada de tempos de espera por especialidade
        """
        logger.info("Analisando tempos de espera...")
        
        consultas_merged = consultas_df.merge(
            medicos_df[['id_medico', 'especialidade']],
            on='id_medico',
            how='left'
        )
        
        # Estatísticas por especialidade
        wait_by_specialty = consultas_merged.groupby('especialidade').agg({
            'tempo_espera_minutos': ['mean', 'median', 'std', 'min', 'max', 'count'],
            'id_consulta': 'count'
        }).round(2)
        
        # Períodos de pico
        consultas_merged['hora'] = pd.to_datetime(
            consultas_merged['hora_consulta'], 
            format='%H:%M:%S',
            errors='coerce'
        ).dt.hour
        
        peak_hours = consultas_merged.groupby('hora').agg({
            'id_consulta': 'count',
            'tempo_espera_minutos': 'mean'
        }).round(2)
        
        logger.info(f"\nTempo médio de espera por especialidade:\n{wait_by_specialty}")
        logger.info(f"\nHorários de pico:\n{peak_hours}")
        
        return consultas_merged, wait_by_specialty, peak_hours
    
    @staticmethod
    def patient_recurrence_analysis(consultas_df, pacientes_df):
        """
        Análise de reincidência de pacientes
        """
        logger.info("Analisando reincidência de pacientes...")
        
        # Frequência de consultas
        consultas_por_paciente = consultas_df.groupby('id_paciente').agg({
            'id_consulta': 'count',
            'data_consulta': ['min', 'max']
        }).round(0)
        
        consultas_por_paciente.columns = ['num_consultas', 'primeira_consulta', 'ultima_consulta']
        
        # Dias entre consultas
        dias_entre = (
            pd.to_datetime(consultas_por_paciente['ultima_consulta']) -
            pd.to_datetime(consultas_por_paciente['primeira_consulta'])
        ).dt.days
        
        consultas_por_paciente['dias_entre_primeira_ultima'] = dias_entre
        consultas_por_paciente['periodicidade_dias'] = (
            dias_entre / (consultas_por_paciente['num_consultas'] - 1)
        ).round(0)
        
        # Classificar reincidência
        consultas_por_paciente['tipo_reincidencia'] = pd.cut(
            consultas_por_paciente['num_consultas'],
            bins=[1, 2, 5, 10, 1000],
            labels=['Novo', 'Ocasional', 'Regular', 'Frequente']
        )
        
        logger.info(f"\nDistribuição de reincidência:\n{consultas_por_paciente['tipo_reincidencia'].value_counts()}")
        
        return consultas_por_paciente

# ==================== EDUCAÇÃO: ANÁLISE DE DESEMPENHO ====================

class EducacaoAnalytics:
    """Análise avançada do segmento Educação"""
    
    @staticmethod
    def completion_and_performance(inscricoes_df, alunos_df):
        """
        Taxa de conclusão e análise de desempenho
        """
        logger.info("Analisando desempenho educacional...")
        
        inscricoes_merged = inscricoes_df.merge(
            alunos_df[['id_aluno', 'idade', 'profissao']],
            on='id_aluno',
            how='left'
        )
        
        # Taxa de conclusão por curso
        completion_by_course = inscricoes_merged.groupby('id_curso').agg({
            'status': lambda x: (x == 'Concluída').sum() / len(x) * 100,
            'id_inscricao': 'count',
            'nota_final': 'mean'
        }).round(2)
        
        completion_by_course.columns = ['taxa_conclusao_%', 'total_alunos', 'nota_media']
        
        # Desempenho por faixa etária
        inscricoes_merged['faixa_etaria'] = pd.cut(
            inscricoes_merged['idade'],
            bins=[0, 25, 35, 50, 100],
            labels=['18-25', '26-35', '36-50', '50+']
        )
        
        performance_by_age = inscricoes_merged.groupby('faixa_etaria').agg({
            'nota_final': 'mean',
            'status': lambda x: (x == 'Concluída').sum() / len(x) * 100,
            'avaliacao_instrutor': 'mean'
        }).round(2)
        
        logger.info(f"\nTaxa de conclusão por curso:\n{completion_by_course}")
        logger.info(f"\nDesempenho por idade:\n{performance_by_age}")
        
        return inscricoes_merged, completion_by_course, performance_by_age
    
    @staticmethod
    def instructor_performance(inscricoes_df, instrutores_df):
        """
        Avaliação de instrutores
        """
        logger.info("Avaliando desempenho de instrutores...")
        
        instructor_stats = inscricoes_df.groupby('id_instrutor').agg({
            'avaliacao_instrutor': ['mean', 'count', 'std'],
            'status': lambda x: (x == 'Concluída').sum() / len(x) * 100
        }).round(2)
        
        instructor_stats.columns = ['avaliacao_media', 'total_avaliacoes', 'desvio_padrao', 'taxa_conclusao_%']
        
        logger.info(f"\n✓ {len(instructor_stats)} instrutores avaliados")
        
        return instructor_stats

# ==================== LOGÍSTICA: KPI E EFICIÊNCIA ====================

class LogisticaAnalytics:
    """Análise avançada do segmento Logística"""
    
    @staticmethod
    def delivery_efficiency_kpi(entregas_df, motoristas_df):
        """
        Calcula KPIs de eficiência de entrega
        """
        logger.info("Calculando KPIs de eficiência...")
        
        entregas_df['data_entrega_prevista'] = pd.to_datetime(entregas_df['data_entrega_prevista'])
        entregas_df['data_entrega_real'] = pd.to_datetime(entregas_df['data_entrega_real'])
        
        # Métricas por motorista
        driver_kpis = entregas_df.groupby('id_motorista').agg({
            'id_entrega': 'count',
            'valor_frete': 'sum',
            'peso_kg': 'sum',
            'distancia_km': 'sum'
        }).rename(columns={'id_entrega': 'total_entregas'})
        
        # Taxa de atraso
        entregas_df['eh_atrasada'] = (
            entregas_df['data_entrega_real'] > entregas_df['data_entrega_prevista']
        ).astype(int)
        
        atrasos_por_motorista = entregas_df.groupby('id_motorista').agg({
            'eh_atrasada': lambda x: (x == 1).sum() / len(x) * 100
        }).round(2)
        
        atrasos_por_motorista.columns = ['taxa_atraso_%']
        
        # Combinar
        driver_performance = driver_kpis.join(atrasos_por_motorista)
        
        # KPI Eficiência = (1 - taxa_atraso%) * (valor_frete / distancia)
        driver_performance['kpi_eficiencia'] = (
            (100 - driver_performance['taxa_atraso_%']) / 100 * 
            (driver_performance['valor_frete'] / driver_performance['distancia_km'])
        ).round(2)
        
        logger.info(f"\nDesempenho de motoristas:\n{driver_performance}")
        
        return entregas_df, driver_performance
    
    @staticmethod
    def route_inefficiency_analysis(entregas_df):
        """
        Identifica rotas mais ineficientes
        """
        logger.info("Analisando eficiência de rotas...")
        
        # Agrupar por origem-destino
        rotas = entregas_df.groupby(['origem', 'destino']).agg({
            'id_entrega': 'count',
            'distancia_km': 'mean',
            'valor_frete': 'mean',
            'eh_atrasada': lambda x: (x > 0).sum() / len(x) * 100
        }).round(2)
        
        rotas.columns = ['num_entregas', 'distancia_media_km', 'frete_medio', 'taxa_atraso_%']
        
        # Score de ineficiência
        rotas['score_ineficiencia'] = (
            rotas['taxa_atraso_%'] * 0.5 + 
            (rotas['frete_medio'] / rotas['distancia_media_km'] * 10) * 0.5
        ).round(2)
        
        rotas_ineficientes = rotas.nlargest(10, 'score_ineficiencia')
        
        logger.info(f"\nRoças mais ineficientes:\n{rotas_ineficientes}")
        
        return rotas, rotas_ineficientes

# ==================== TELECOM: CHURN E RENTABILIDADE ====================

class TelecomAnalytics:
    """Análise avançada do segmento Telecom"""
    
    @staticmethod
    def churn_propensity_scoring(assinaturas_df, consumo_df, clientes_telecom_df):
        """
        Score de propensão a churn
        """
        logger.info("Calculando propensão a churn...")
        
        # Merge dados
        assinaturas_consumo = assinaturas_df.merge(
            consumo_df.groupby('id_assinatura').agg({'gb_utilizado': 'mean'}),
            on='id_assinatura',
            how='left'
        )
        
        score_churn = np.zeros(len(assinaturas_consumo))
        
        # Regra 1: Cliente cancelado
        cancelado = assinaturas_consumo['status_assinatura'] == 'Cancelada'
        score_churn += cancelado * 100
        
        # Regra 2: Sem uso
        sem_uso = assinaturas_consumo['gb_utilizado'] == 0
        score_churn += sem_uso * 40
        
        # Regra 3: Tempo de assinatura
        assinaturas_consumo['data_inicio'] = pd.to_datetime(assinaturas_consumo['data_inicio'])
        assinaturas_consumo['meses_assinatura'] = (
            (datetime.now() - assinaturas_consumo['data_inicio']).dt.days / 30
        ).round(0)
        
        novo_cliente = assinaturas_consumo['meses_assinatura'] < 3
        score_churn += novo_cliente * 20
        
        cliente_antigo = assinaturas_consumo['meses_assinatura'] > 24
        score_churn -= cliente_antigo * 10
        
        # Regra 4: Uso baixo nos últimos 30 dias
        consumo_recente = assinaturas_consumo['gb_utilizado'] < 2
        score_churn += consumo_recente * 30
        
        assinaturas_consumo['score_churn'] = np.clip(score_churn, 0, 100)
        
        assinaturas_consumo['propensao_churn'] = pd.cut(
            assinaturas_consumo['score_churn'],
            bins=[0, 30, 60, 100],
            labels=['Baixa', 'Média', 'Alta']
        )
        
        logger.info(f"\nDistribuição de churn:\n{assinaturas_consumo['propensao_churn'].value_counts()}")
        
        return assinaturas_consumo
    
    @staticmethod
    def plan_profitability_analysis(assinaturas_df, planos_df, consumo_df):
        """
        Análise de rentabilidade por plano
        """
        logger.info("Analisando rentabilidade de planos...")
        
        assinaturas_planos = assinaturas_df.merge(
            planos_df,
            on='id_plano',
            how='left'
        )
        
        profitability = assinaturas_planos.groupby('id_plano').agg({
            'preco_mensal': 'first',
            'id_assinatura': 'count'
        }).rename(columns={'id_assinatura': 'total_clientes'})
        
        profitability['receita_mensal'] = (
            profitability['preco_mensal'] * profitability['total_clientes']
        )
        
        # Estimar custo (simplificado: 30% do preço)
        profitability['custo_estimado'] = profitability['receita_mensal'] * 0.3
        profitability['lucro'] = profitability['receita_mensal'] - profitability['custo_estimado']
        profitability['margem_%'] = (
            (profitability['lucro'] / profitability['receita_mensal'] * 100)
        ).round(2)
        
        logger.info(f"\nRentabilidade por plano:\n{profitability}")
        
        return profitability

# ==================== EXECUÇÃO ====================

if __name__ == "__main__":
    print("Módulo de transformações específicas carregado com sucesso!")
