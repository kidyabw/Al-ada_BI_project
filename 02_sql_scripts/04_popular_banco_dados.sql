-- =====================================================
-- POPULAR DATA WAREHOUSE - ALCADA BI
-- Dados de exemplo para todas as 6 unidades de negócio
-- =====================================================

USE alcada_dw;

-- Limpar procedures anteriores se existirem
DROP PROCEDURE IF EXISTS sp_popular_dim_tempo;
DROP PROCEDURE IF EXISTS sp_popular_dim_cliente;
DROP PROCEDURE IF EXISTS sp_popular_dim_produto;
DROP PROCEDURE IF EXISTS sp_popular_dim_loja;
DROP PROCEDURE IF EXISTS sp_popular_dim_medico;
DROP PROCEDURE IF EXISTS sp_popular_dim_instrutor;
DROP PROCEDURE IF EXISTS sp_popular_dim_curso;
DROP PROCEDURE IF EXISTS sp_popular_dim_motorista;
DROP PROCEDURE IF EXISTS sp_popular_dim_veiculo;
DROP PROCEDURE IF EXISTS sp_popular_dim_conta_bancaria;
DROP PROCEDURE IF EXISTS sp_popular_fato_vendas;
DROP PROCEDURE IF EXISTS sp_popular_fato_transacoes_bancarias;
DROP PROCEDURE IF EXISTS sp_popular_fato_consultas_saude;
DROP PROCEDURE IF EXISTS sp_popular_fato_inscricoes_educacao;
DROP PROCEDURE IF EXISTS sp_popular_fato_entregas_logistica;
DROP PROCEDURE IF EXISTS sp_popular_fato_consumo_telecom;

-- =====================================================
-- 1. POPULAR DIM_TEMPO (Calendário 2024-2025)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_tempo()
BEGIN
    DECLARE v_data DATE;
    DECLARE v_ano INT;
    DECLARE v_mes INT;
    DECLARE v_dia INT;
    DECLARE v_dia_semana INT;
    DECLARE v_semana_ano INT;
    DECLARE v_dia_ano INT;
    
    SET v_data = '2024-01-01';
    
    WHILE v_data <= '2025-12-31' DO
        SET v_ano = YEAR(v_data);
        SET v_mes = MONTH(v_data);
        SET v_dia = DAY(v_data);
        SET v_dia_semana = DAYOFWEEK(v_data);
        SET v_semana_ano = WEEK(v_data, 1);
        SET v_dia_ano = DAYOFYEAR(v_data);
        
        INSERT IGNORE INTO dim_tempo (
            data, ano, trimestre, quadrimestre, bimestre, mes, nome_mes,
            dia, dia_semana, nome_dia_semana, eh_fim_semana, eh_feriado,
            semana_ano, dia_ano, dias_restantes_ano
        ) VALUES (
            v_data,
            v_ano,
            QUARTER(v_data),
            CEIL(v_mes / 4),
            CEIL(v_mes / 2),
            v_mes,
            MONTHNAME(v_data),
            v_dia,
            v_dia_semana,
            DAYNAME(v_data),
            IF(v_dia_semana IN (1,7), 1, 0),
            0,
            v_semana_ano,
            v_dia_ano,
            365 - v_dia_ano
        );
        
        SET v_data = DATE_ADD(v_data, INTERVAL 1 DAY);
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_tempo();
SELECT 'dim_tempo populada com sucesso!' as status;

-- =====================================================
-- 2. POPULAR DIM_REGIAO
-- =====================================================

INSERT INTO dim_regiao (codigo_regiao, pais, provincia, estado, municipio, zona, macrorregiao, 
                        pib_regional, potencial_consumo, nivel_desenvolvimento, 
                        taxa_crescimento_anual, cobertura_operacional) VALUES
('REG001', 'Angola', 'Luanda', 'Luanda', 'Distrito Urbano 1', 'Norte', 'Litoral Urbano', 850000000, 'MUITO_ALTO', 'ALTO', 5.2, 'COMPLETA'),
('REG002', 'Angola', 'Huíla', 'Huila', 'Lubango', 'Sul', 'Interior', 320000000, 'ALTO', 'MEDIO', 3.8, 'COMPLETA'),
('REG003', 'Angola', 'Benguela', 'Benguela', 'Benguela', 'Centro', 'Litoral', 180000000, 'MEDIO', 'MEDIO', 2.5, 'PARCIAL'),
('REG004', 'Angola', 'Cabinda', 'Cabinda', 'Cabinda', 'Norte', 'Enclave', 420000000, 'ALTO', 'ALTO', 4.1, 'COMPLETA'),
('REG005', 'Angola', 'Zaire', 'Zaire', 'Soyo', 'Nordeste', 'Fronteiriço', 95000000, 'BAIXO', 'BAIXO', 1.2, 'PARCIAL');

SELECT 'dim_regiao populada com sucesso!' as status;

-- =====================================================
-- 3. POPULAR DIM_CLIENTE (Clientes unificados)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_cliente()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_uuid VARCHAR(100);
    DECLARE v_unidade VARCHAR(50);
    DECLARE v_segmento VARCHAR(50);
    
    WHILE i <= 500 DO
        SET v_uuid = CONCAT('CLI-', LPAD(i, 6, '0'), '-', UUID());
        SET v_unidade = ELT(CEIL(RAND()*6), 'RETAIL', 'BANCO', 'SAUDE', 'EDUCACAO', 'LOGISTICA', 'TELECOM');
        SET v_segmento = ELT(CEIL(RAND()*5), 'CAMPEOES', 'LEAIS', 'RISCO', 'POTENCIAL', 'EM_RISCO');
        
        INSERT INTO dim_cliente (
            uuid_global, nome, genero, data_nascimento, idade,
            telefone, email, tipo_cliente, status_cliente,
            documento_id, cidade, estado,
            unidade_negocio, segmento_negocio, cliente_vip,
            rfm_recencia, rfm_frequencia, rfm_monetario, segmento_rfm,
            data_primeira_compra, data_ultima_compra,
            lifetime_value, numero_transacoes, churn_risk_score
        ) VALUES (
            v_uuid,
            CONCAT('Cliente ', i),
            IF(RAND() > 0.5, 'M', 'F'),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*50*365) DAY),
            FLOOR(RAND()*60) + 18,
            CONCAT('244', FLOOR(RAND()*900000000)),
            CONCAT('cliente', i, '@email.com'),
            IF(RAND() > 0.7, 'PF', 'PJ'),
            IF(RAND() > 0.05, 'ATIVO', 'INATIVO'),
            CONCAT('DOC', LPAD(i, 8, '0')),
            ELT(CEIL(RAND()*5), 'Luanda', 'Benguela', 'Lubango', 'Soyo', 'Cabinda'),
            ELT(CEIL(RAND()*3), 'Luanda', 'Benguela', 'Huila'),
            v_unidade,
            ELT(CEIL(RAND()*6), 'RETAIL', 'FINANCEIRO', 'SAUDE', 'EDUCACAO', 'LOGISTICA', 'TELECOM'),
            IF(RAND() > 0.9, 1, 0),
            FLOOR(RAND()*90) + 1,
            FLOOR(RAND()*20) + 1,
            ROUND(RAND()*100000, 2),
            v_segmento,
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*1000) DAY),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*90) DAY),
            ROUND(RAND()*500000, 2),
            FLOOR(RAND()*50) + 1,
            FLOOR(RAND()*100)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_cliente();
SELECT 'dim_cliente populada com sucesso!' as status;

-- =====================================================
-- 4. POPULAR DIM_PRODUTO (RETAIL)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_produto()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_categoria VARCHAR(50);
    
    WHILE i <= 200 DO
        SET v_categoria = ELT(CEIL(RAND()*5), 'ELETRONICO', 'VESTUARIO', 'ALIMENTACAO', 'HIGIENE', 'OUTROS');
        
        INSERT INTO dim_produto (
            codigo_produto, codigo_ean, nome_produto, descricao, categoria, subcategoria,
            marca, preco_custo, preco_unitario, margem_lucro_perc,
            estoque_atual, estoque_minimo, estoque_maximo,
            status_produto, score_vendabilidade
        ) VALUES (
            CONCAT('PROD', LPAD(i, 5, '0')),
            CONCAT('EAN', LPAD(FLOOR(RAND()*999999999), 10, '0')),
            CONCAT('Produto ', i),
            CONCAT('Descrição do produto ', i),
            v_categoria,
            CONCAT('Sub-', v_categoria),
            ELT(CEIL(RAND()*10), 'MARCA_A', 'MARCA_B', 'MARCA_C', 'MARCA_D', 'MARCA_E', 
                'MARCA_F', 'MARCA_G', 'MARCA_H', 'MARCA_I', 'MARCA_J'),
            ROUND(RAND()*50 + 10, 2),
            ROUND(RAND()*200 + 50, 2),
            ROUND(RAND()*60 + 20, 2),
            FLOOR(RAND()*500) + 100,
            FLOOR(RAND()*50) + 20,
            FLOOR(RAND()*500) + 300,
            IF(RAND() > 0.05, 'ATIVO', 'DESCONTINUADO'),
            FLOOR(RAND()*100)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_produto();
SELECT 'dim_produto populada com sucesso!' as status;

-- =====================================================
-- 5. POPULAR DIM_LOJA (RETAIL)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_loja()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_cidade VARCHAR(50);
    DECLARE v_formato VARCHAR(50);
    
    WHILE i <= 15 DO
        SET v_cidade = ELT(MOD(i, 5) + 1, 'Luanda', 'Benguela', 'Lubango', 'Soyo', 'Cabinda');
        SET v_formato = ELT(MOD(i, 3) + 1, 'SHOPPING', 'RUA', 'HIPERMERCADO');
        
        INSERT INTO dim_loja (
            codigo_loja, nome_loja, nome_fantasia, tipo_loja, formato_loja,
            endereco, cidade, estado, regiao_id, area_m2,
            numero_funcionarios, gerente_responsavel, status_loja,
            data_abertura, performance_score, volume_mensal_medio, ticket_medio_loja
        ) VALUES (
            CONCAT('LOJA', LPAD(i, 3, '0')),
            CONCAT('Loja ', i),
            CONCAT('Loja Premium ', i),
            'VAREJO',
            v_formato,
            CONCAT('Rua ', i),
            v_cidade,
            'Angola',
            MOD(i, 5) + 1,
            FLOOR(RAND()*5000) + 1000,
            FLOOR(RAND()*50) + 10,
            CONCAT('Gerente ', i),
            'OPERACIONAL',
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*1000) DAY),
            FLOOR(RAND()*100),
            ROUND(RAND()*500000, 2),
            ROUND(RAND()*5000 + 1000, 2)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_loja();
SELECT 'dim_loja populada com sucesso!' as status;

-- =====================================================
-- 6. POPULAR DIM_MEDICO (SAUDE)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_medico()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_especialidade VARCHAR(50);
    
    WHILE i <= 100 DO
        SET v_especialidade = ELT(CEIL(RAND()*8), 'CARDIOLOGIA', 'PEDIATRIA', 'OFTALMOLOGIA', 
                                   'DERMATOLOGIA', 'PNEUMOLOGIA', 'ORTOPEDIA', 'NEUROLOGIA', 'GASTROENTEROLOGIA');
        
        INSERT INTO dim_medico (
            codigo_medico, nome, genero, data_nascimento, idade,
            especialidade, subespecialidade, numero_de_ordem,
            numero_registro_nacional, unidade, regiao_id,
            email, telefone, data_formacao, anos_experiencia,
            especialista, orientador_docente, status_medico,
            avaliacao_media, total_consultas, taxa_reincidencia
        ) VALUES (
            CONCAT('MED', LPAD(i, 5, '0')),
            CONCAT('Dr. Medico ', i),
            IF(RAND() > 0.4, 'M', 'F'),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*30*365 + 25*365) DAY),
            FLOOR(RAND()*30) + 30,
            v_especialidade,
            CONCAT('Sub-', v_especialidade),
            CONCAT('ORD', LPAD(i, 6, '0')),
            CONCAT('REG', LPAD(i, 6, '0')),
            'Hospital Central',
            FLOOR(RAND()*5) + 1,
            CONCAT('medico', i, '@hospital.com'),
            CONCAT('244', FLOOR(RAND()*900000000)),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*15) YEAR),
            FLOOR(RAND()*30) + 5,
            IF(RAND() > 0.6, 1, 0),
            IF(RAND() > 0.8, 1, 0),
            'ATIVO',
            ROUND(RAND()*2 + 3, 2),
            FLOOR(RAND()*500) + 50,
            ROUND(RAND()*20, 2)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_medico();
SELECT 'dim_medico populada com sucesso!' as status;

-- =====================================================
-- 7. POPULAR DIM_INSTRUTOR (EDUCACAO)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_instrutor()
BEGIN
    DECLARE i INT DEFAULT 1;
    
    WHILE i <= 80 DO
        INSERT INTO dim_instrutor (
            codigo_instrutor, nome, genero, data_nascimento,
            email, telefone, area_formacao, certificacao,
            data_formacao, anos_experiencia, nivel_academico,
            status_instrutor, avaliacao_media, total_alunos,
            total_cursos_ministrados, taxa_conclusao_alunos
        ) VALUES (
            CONCAT('INST', LPAD(i, 5, '0')),
            CONCAT('Prof. Instrutor ', i),
            IF(RAND() > 0.5, 'M', 'F'),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*20*365 + 22*365) DAY),
            CONCAT('instrutor', i, '@escola.com'),
            CONCAT('244', FLOOR(RAND()*900000000)),
            ELT(CEIL(RAND()*6), 'TECNOLOGIA', 'NEGÓCIOS', 'IDIOMAS', 'ARTE', 'CIENCIA', 'HUMANIDADES'),
            ELT(CEIL(RAND()*4), 'CERTIFIED_TRAINER', 'MASTER_INSTRUCTOR', 'ADVANCED_TRAINER', 'SPECIALIST'),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*12) YEAR),
            FLOOR(RAND()*20) + 3,
            ELT(CEIL(RAND()*4), 'DOUTORADO', 'MESTRADO', 'GRADUACAO', 'TECNICO'),
            'ATIVO',
            ROUND(RAND()*2 + 3.5, 2),
            FLOOR(RAND()*200) + 50,
            FLOOR(RAND()*20) + 5,
            ROUND(RAND()*30 + 60, 2)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_instrutor();
SELECT 'dim_instrutor populada com sucesso!' as status;

-- =====================================================
-- 8. POPULAR DIM_CURSO (EDUCACAO)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_curso()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_categoria VARCHAR(50);
    
    WHILE i <= 50 DO
        SET v_categoria = ELT(CEIL(RAND()*6), 'TECNOLOGIA', 'NEGÓCIOS', 'IDIOMAS', 'ARTE', 'CIENCIA', 'HUMANIDADES');
        
        INSERT INTO dim_curso (
            codigo_curso, nome_curso, descricao, categoria, subcategoria,
            nivel_dificuldade, publico_alvo, carga_horaria, numero_aulas,
            preco, regiao_id, modalidade, status_curso,
            avaliacao_media, taxa_aprovacao, certificacao_incluida
        ) VALUES (
            CONCAT('CUR', LPAD(i, 5, '0')),
            CONCAT('Curso ', i, ' - ', v_categoria),
            CONCAT('Descrição do curso ', i),
            v_categoria,
            CONCAT('Sub-', v_categoria),
            ELT(CEIL(RAND()*3), 'INICIANTE', 'INTERMEDIARIO', 'AVANCADO'),
            'Geral',
            FLOOR(RAND()*200) + 20,
            FLOOR(RAND()*30) + 5,
            ROUND(RAND()*500 + 100, 2),
            FLOOR(RAND()*5) + 1,
            ELT(CEIL(RAND()*3), 'PRESENCIAL', 'ONLINE', 'HIBRIDO'),
            'ATIVO',
            ROUND(RAND()*2 + 3.5, 2),
            ROUND(RAND()*30 + 60, 2),
            IF(RAND() > 0.3, 1, 0)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_curso();
SELECT 'dim_curso populada com sucesso!' as status;

-- =====================================================
-- 9. POPULAR DIM_MOTORISTA (LOGISTICA)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_motorista()
BEGIN
    DECLARE i INT DEFAULT 1;
    
    WHILE i <= 150 DO
        INSERT INTO dim_motorista (
            codigo_motorista, nome, genero, data_nascimento, idade,
            documento_id, email, telefone, categoria_carta,
            numero_cnh, validade_cnh, experiencia_anos,
            data_admissao, salario_base, status_motorista,
            cidade, estado, velocidade_media_kmh, total_entregas,
            entregas_no_prazo_perc, acidentes_registrados,
            multas_transito, avaliacao_media
        ) VALUES (
            CONCAT('MOT', LPAD(i, 5, '0')),
            CONCAT('Motorista ', i),
            IF(RAND() > 0.05, 'M', 'F'),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*25*365 + 18*365) DAY),
            FLOOR(RAND()*25) + 22,
            CONCAT('DOC', LPAD(i, 8, '0')),
            CONCAT('motorista', i, '@empresa.com'),
            CONCAT('244', FLOOR(RAND()*900000000)),
            ELT(CEIL(RAND()*3), 'C', 'D', 'E'),
            CONCAT('CNH', LPAD(i, 8, '0')),
            DATE_ADD(CURDATE(), INTERVAL FLOOR(RAND()*3) YEAR),
            FLOOR(RAND()*15) + 3,
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*8*365) DAY),
            ROUND(RAND()*2000 + 500, 2),
            IF(RAND() > 0.1, 'ATIVO', 'AFASTADO'),
            ELT(CEIL(RAND()*5), 'Luanda', 'Benguela', 'Lubango', 'Soyo', 'Cabinda'),
            'Angola',
            ROUND(RAND()*20 + 40, 2),
            FLOOR(RAND()*500) + 50,
            ROUND(RAND()*30 + 60, 2),
            FLOOR(RAND()*3),
            FLOOR(RAND()*5),
            ROUND(RAND()*2 + 3.5, 2)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_motorista();
SELECT 'dim_motorista populada com sucesso!' as status;

-- =====================================================
-- 10. POPULAR DIM_VEICULO (LOGISTICA)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_veiculo()
BEGIN
    DECLARE i INT DEFAULT 1;
    
    WHILE i <= 80 DO
        INSERT INTO dim_veiculo (
            codigo_veiculo, matricula, modelo, marca, tipo, ano,
            combustivel, capacidade_carga_kg, capacidade_volume_m3,
            numero_eixos, status_veiculo, data_aquisicao,
            data_ultima_revisao, proxima_revisao, segurado_ate,
            quilometragem_atual, quilometragem_anual_media,
            consumo_combustivel_medio_km, custo_manutencao_mensal_medio,
            acidentes_registrados
        ) VALUES (
            CONCAT('VEI', LPAD(i, 5, '0')),
            CONCAT(ELT(CEIL(RAND()*2), 'LA', 'CD'), '-', LPAD(FLOOR(RAND()*99999), 5, '0')),
            CONCAT('Modelo ', i),
            ELT(CEIL(RAND()*5), 'VOLVO', 'SCANIA', 'MERCEDES', 'MAN', 'HYUNDAI'),
            ELT(CEIL(RAND()*4), 'CAMINHAO', 'VEICULO_LEVE', 'BICICLETA', 'MOTO'),
            FLOOR(RAND()*5) + 2020,
            ELT(CEIL(RAND()*3), 'DIESEL', 'GASOLINA', 'GNV'),
            FLOOR(RAND()*5000) + 1000,
            ROUND(RAND()*20 + 5, 2),
            FLOOR(RAND()*3) + 2,
            IF(RAND() > 0.1, 'OPERACIONAL', 'MANUTENCAO'),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*4) YEAR),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*30) DAY),
            DATE_ADD(CURDATE(), INTERVAL FLOOR(RAND()*60) DAY),
            DATE_ADD(CURDATE(), INTERVAL FLOOR(RAND()*365) DAY),
            FLOOR(RAND()*100000) + 10000,
            FLOOR(RAND()*30000) + 5000,
            ROUND(RAND()*0.2 + 0.05, 2),
            ROUND(RAND()*3000 + 500, 2),
            FLOOR(RAND()*3)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_veiculo();
SELECT 'dim_veiculo populada com sucesso!' as status;

-- =====================================================
-- 11. POPULAR DIM_PLANO_TELECOM (TELECOM)
-- =====================================================

INSERT INTO dim_plano_telecom (codigo_plano, nome_plano, descricao, tipo, categoria,
                               franquia_internet_gb, franquia_internet_ilimitada, minutos_incluidos,
                               minutos_ilimitados, sms_incluidos, sms_ilimitados,
                               preco, preco_instalacao, valor_minuto_excedente, valor_mb_excedente,
                               velocidade_internet_mbps, status_plano, tempo_minimo_contrato_meses,
                               multa_rescisao, numero_clientes_ativos) VALUES
('PLANO001', 'Basico', 'Plano básico para iniciantes', 'POS', 'POPULAR', 5, 0, 100, 0, 50, 0, 5.99, 2.00, 0.15, 0.05, 4, 'ATIVO', 12, 50.00, 5000),
('PLANO002', 'Intermediario', 'Plano intermediário com mais benefícios', 'POS', 'POPULAR', 15, 0, 500, 0, 200, 0, 12.99, 2.00, 0.10, 0.03, 8, 'ATIVO', 12, 75.00, 8000),
('PLANO003', 'Premium', 'Plano premium ilimitado', 'POS', 'PREMIUM', 0, 1, 0, 1, 0, 1, 25.99, 0.00, 0.00, 0.00, 20, 'ATIVO', 12, 100.00, 12000),
('PLANO004', 'Business', 'Plano para empresas', 'POS', 'BUSINESS', 50, 0, 2000, 0, 1000, 0, 79.99, 5.00, 0.05, 0.01, 20, 'ATIVO', 24, 200.00, 3000),
('PLANO005', 'Corporativo', 'Plano corporativo premium', 'POS', 'BUSINESS', 0, 1, 0, 1, 0, 1, 149.99, 10.00, 0.00, 0.00, 50, 'ATIVO', 24, 300.00, 1500);

SELECT 'dim_plano_telecom populada com sucesso!' as status;

-- =====================================================
-- 12. POPULAR DIM_CONTA_BANCARIA (BANCO)
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_dim_conta_bancaria()
BEGIN
    DECLARE i INT DEFAULT 1;
    
    WHILE i <= 100 DO
        INSERT INTO dim_conta_bancaria (
            numero_conta, tipo_conta, subtipo_conta, agencia, banco,
            codigo_banco, saldo_inicial, saldo_atual, limite_credito,
            status_conta, pessoa_titular, documento_titular,
            data_abertura, moeda, taxa_juros_anual,
            fluxo_medio_mensal, volume_total_movimentado
        ) VALUES (
            CONCAT('ACC', LPAD(i, 8, '0')),
            ELT(CEIL(RAND()*3), 'CORRENTE', 'POUPANCA', 'INVESTIMENTO'),
            CONCAT('SUB-', ELT(CEIL(RAND()*5), 'PESSOA_FISICA', 'PESSOA_JURIDICA', 'MEI', 'COOPERATIVA', 'ONGS')),
            CONCAT('AG', LPAD(FLOOR(RAND()*9999), 4, '0')),
            ELT(CEIL(RAND()*5), 'BANCO_A', 'BANCO_B', 'BANCO_C', 'BANCO_D', 'BANCO_E'),
            LPAD(FLOOR(RAND()*999), 3, '0'),
            ROUND(RAND()*100000, 2),
            ROUND(RAND()*100000, 2),
            ROUND(RAND()*50000, 2),
            IF(RAND() > 0.05, 'ATIVA', 'INATIVA'),
            CONCAT('Titular ', i),
            CONCAT('DOC', LPAD(i, 8, '0')),
            DATE_SUB(CURDATE(), INTERVAL FLOOR(RAND()*5*365) DAY),
            'AOA',
            ROUND(RAND()*12, 2),
            ROUND(RAND()*50000, 2),
            ROUND(RAND()*1000000, 2)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_dim_conta_bancaria();
SELECT 'dim_conta_bancaria populada com sucesso!' as status;

-- =====================================================
-- 13. POPULAR TABELAS DE FATO - FATO_VENDAS
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_fato_vendas()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_tempo_id INT;
    DECLARE v_cliente_id INT;
    DECLARE v_produto_id INT;
    DECLARE v_loja_id INT;
    DECLARE v_quantidade INT;
    DECLARE v_preco_unitario DECIMAL(10,2);
    DECLARE v_preco_total DECIMAL(12,2);
    DECLARE v_desconto DECIMAL(10,2);
    
    WHILE i <= 5000 DO
        SELECT tempo_id INTO v_tempo_id FROM dim_tempo ORDER BY RAND() LIMIT 1;
        SELECT cliente_id INTO v_cliente_id FROM dim_cliente WHERE unidade_negocio = 'RETAIL' ORDER BY RAND() LIMIT 1;
        SELECT produto_id INTO v_produto_id FROM dim_produto ORDER BY RAND() LIMIT 1;
        SELECT loja_id INTO v_loja_id FROM dim_loja ORDER BY RAND() LIMIT 1;
        
        SET v_quantidade = FLOOR(RAND()*20) + 1;
        SET v_preco_unitario = ROUND(RAND()*200 + 50, 2);
        SET v_preco_total = v_quantidade * v_preco_unitario;
        SET v_desconto = ROUND(v_preco_total * (RAND()*0.15), 2);
        
        INSERT INTO fato_vendas (
            numero_venda, tempo_id, cliente_id, produto_id, loja_id,
            quantidade, preco_unitario_venda, preco_total,
            desconto_valor, desconto_percentual, valor_liquido,
            margem_bruta, margem_bruta_perc, imposto_cobrado,
            tipo_pagamento, status_venda, forma_entrega,
            devolvido, cliente_repetido, campanha_id
        ) VALUES (
            CONCAT('VND', LPAD(i, 8, '0')),
            v_tempo_id,
            v_cliente_id,
            v_produto_id,
            v_loja_id,
            v_quantidade,
            v_preco_unitario,
            v_preco_total,
            v_desconto,
            ROUND((v_desconto / v_preco_total) * 100, 2),
            v_preco_total - v_desconto,
            ROUND((v_preco_total - v_desconto) * 0.3, 2),
            30,
            ROUND((v_preco_total - v_desconto) * 0.05, 2),
            ELT(CEIL(RAND()*4), 'DINHEIRO', 'CARTAO', 'CHEQUE', 'TRANSFERENCIA'),
            IF(RAND() > 0.95, 'CANCELADA', 'CONCLUIDA'),
            ELT(CEIL(RAND()*3), 'ENTREGA', 'RETIRADA', 'ENVIO'),
            IF(RAND() > 0.9, 1, 0),
            IF(RAND() > 0.6, 1, 0),
            CONCAT('CAMP', LPAD(FLOOR(RAND()*100), 3, '0'))
        );
        
        SET i = i + 1;
        
        IF i % 500 = 0 THEN
            SELECT CONCAT(i, ' registros inseridos em fato_vendas') as progress;
        END IF;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_fato_vendas();
SELECT 'fato_vendas populada com sucesso!' as status;

-- =====================================================
-- 14. POPULAR FATO_TRANSACOES_BANCARIAS
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_fato_transacoes_bancarias()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_tempo_id INT;
    DECLARE v_cliente_id INT;
    DECLARE v_conta_id INT;
    DECLARE v_valor DECIMAL(15,2);
    
    WHILE i <= 3000 DO
        SELECT tempo_id INTO v_tempo_id FROM dim_tempo ORDER BY RAND() LIMIT 1;
        SELECT cliente_id INTO v_cliente_id FROM dim_cliente WHERE unidade_negocio = 'BANCO' ORDER BY RAND() LIMIT 1;
        SELECT conta_id INTO v_conta_id FROM dim_conta_bancaria ORDER BY RAND() LIMIT 1;
        
        SET v_valor = ROUND(RAND()*10000 + 100, 2);
        
        INSERT INTO fato_transacoes_bancarias (
            numero_transacao, tempo_id, cliente_id, conta_id,
            tipo_transacao, subtipo_transacao, valor_transacao,
            saldo_anterior, saldo_posterior, taxa_transacao, valor_liquido,
            moeda_original, taxa_cambio,
            tipo_operacao_detalhado, status_transacao,
            eh_transacao_internacional, eh_transacao_suspeita,
            risco_score, fraude_confirmada, compliance_flag,
            origem_sistema, confirmacao_biometria
        ) VALUES (
            CONCAT('TRX', LPAD(i, 10, '0')),
            v_tempo_id,
            v_cliente_id,
            v_conta_id,
            ELT(CEIL(RAND()*5), 'DEPOSITO', 'SAQUE', 'TRANSFERENCIA', 'PAGAMENTO', 'INVESTIMENTO'),
            ELT(CEIL(RAND()*3), 'PRESENCIAL', 'ATM', 'ONLINE'),
            v_valor,
            ROUND(RAND()*100000, 2),
            ROUND(RAND()*100000, 2),
            ROUND(v_valor * 0.005, 2),
            v_valor - ROUND(v_valor * 0.005, 2),
            'AOA',
            1.0,
            CONCAT('OP-', LPAD(FLOOR(RAND()*999), 3, '0')),
            IF(RAND() > 0.95, 'REJEITADA', 'PROCESSADA'),
            IF(RAND() > 0.9, 1, 0),
            IF(RAND() > 0.95, 1, 0),
            ROUND(RAND()*100, 2),
            IF(RAND() > 0.99, 1, 0),
            IF(RAND() > 0.97, 1, 0),
            ELT(CEIL(RAND()*3), 'ONLINE', 'ATM', 'MOBILE'),
            IF(RAND() > 0.7, 1, 0)
        );
        
        SET i = i + 1;
        
        IF i % 500 = 0 THEN
            SELECT CONCAT(i, ' registros inseridos em fato_transacoes_bancarias') as progress;
        END IF;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_fato_transacoes_bancarias();
SELECT 'fato_transacoes_bancarias populada com sucesso!' as status;

-- =====================================================
-- 15. POPULAR FATO_CONSULTAS_SAUDE
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_fato_consultas_saude()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_tempo_id INT;
    DECLARE v_cliente_id INT;
    DECLARE v_medico_id INT;
    DECLARE v_custo DECIMAL(10,2);
    
    WHILE i <= 2000 DO
        SELECT tempo_id INTO v_tempo_id FROM dim_tempo ORDER BY RAND() LIMIT 1;
        SELECT cliente_id INTO v_cliente_id FROM dim_cliente WHERE unidade_negocio = 'SAUDE' ORDER BY RAND() LIMIT 1;
        SELECT medico_id INTO v_medico_id FROM dim_medico ORDER BY RAND() LIMIT 1;
        
        SET v_custo = ROUND(RAND()*300 + 50, 2);
        
        INSERT INTO fato_consultas_saude (
            numero_consulta, tempo_id, cliente_id, medico_id,
            tipo_consulta, subtipo_consulta, tempo_espera_min, tempo_duracao_min,
            custo_consulta, valor_pago, tipo_pagamento,
            cobertura_seguro, percentual_cobertura,
            prescricao_emitida, numero_medicamentos,
            paciente_nova, reincidente, taxa_reincidencia_paciente,
            satisfacao_paciente, avaliacao_medico
        ) VALUES (
            CONCAT('CONS', LPAD(i, 8, '0')),
            v_tempo_id,
            v_cliente_id,
            v_medico_id,
            ELT(CEIL(RAND()*4), 'CLINICA', 'CIRURGIA', 'DIAGNOSTICO', 'ACOMPANHAMENTO'),
            ELT(CEIL(RAND()*3), 'ROTINA', 'URGENCIA', 'RETORNO'),
            FLOOR(RAND()*60) + 5,
            FLOOR(RAND()*30) + 10,
            v_custo,
            ROUND(v_custo * 0.9, 2),
            ELT(CEIL(RAND()*3), 'DINHEIRO', 'CARTAO', 'SEGURO'),
            IF(RAND() > 0.3, 1, 0),
            ROUND(RAND()*100, 2),
            IF(RAND() > 0.4, 1, 0),
            FLOOR(RAND()*5),
            IF(RAND() > 0.6, 1, 0),
            IF(RAND() > 0.7, 1, 0),
            ROUND(RAND()*20, 2),
            ROUND(RAND()*2 + 3, 2),
            ROUND(RAND()*2 + 3.5, 2)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_fato_consultas_saude();
SELECT 'fato_consultas_saude populada com sucesso!' as status;

-- =====================================================
-- 16. POPULAR FATO_INSCRICOES_EDUCACAO
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_fato_inscricoes_educacao()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_tempo_id INT;
    DECLARE v_cliente_id INT;
    DECLARE v_curso_id INT;
    DECLARE v_instrutor_id INT;
    DECLARE v_valor DECIMAL(10,2);
    
    WHILE i <= 1500 DO
        SELECT tempo_id INTO v_tempo_id FROM dim_tempo ORDER BY RAND() LIMIT 1;
        SELECT cliente_id INTO v_cliente_id FROM dim_cliente WHERE unidade_negocio = 'EDUCACAO' ORDER BY RAND() LIMIT 1;
        SELECT curso_id INTO v_curso_id FROM dim_curso ORDER BY RAND() LIMIT 1;
        SELECT instrutor_id INTO v_instrutor_id FROM dim_instrutor ORDER BY RAND() LIMIT 1;
        
        SET v_valor = ROUND(RAND()*500 + 100, 2);
        
        INSERT INTO fato_inscricoes_educacao (
            numero_inscricao, tempo_id, cliente_id, curso_id, instrutor_id,
            valor_total_curso, valor_pago, tipo_pagamento,
            data_inscricao, data_inicio, horas_assistidas,
            concluido, nota_final, certificacao_emitida,
            avaliacao_instrutor, avaliacao_curso,
            envolvimento_aluno
        ) VALUES (
            CONCAT('INS', LPAD(i, 8, '0')),
            v_tempo_id,
            v_cliente_id,
            v_curso_id,
            v_instrutor_id,
            v_valor,
            ROUND(v_valor * 0.95, 2),
            ELT(CEIL(RAND()*3), 'DINHEIRO', 'CARTAO', 'PARCELADO'),
            CURDATE(),
            DATE_ADD(CURDATE(), INTERVAL FLOOR(RAND()*7) DAY),
            FLOOR(RAND()*100),
            IF(RAND() > 0.2, 1, 0),
            ROUND(RAND()*10, 2),
            IF(RAND() > 0.3, 1, 0),
            ROUND(RAND()*2 + 3, 2),
            ROUND(RAND()*2 + 3.5, 2),
            ELT(CEIL(RAND()*3), 'ALTO', 'MODERADO', 'BAIXO')
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_fato_inscricoes_educacao();
SELECT 'fato_inscricoes_educacao populada com sucesso!' as status;

-- =====================================================
-- 17. POPULAR FATO_ENTREGAS_LOGISTICA
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_fato_entregas_logistica()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_tempo_id INT;
    DECLARE v_cliente_id INT;
    DECLARE v_veiculo_id INT;
    DECLARE v_motorista_id INT;
    DECLARE v_distancia DECIMAL(10,2);
    DECLARE v_tempo_real INT;
    
    WHILE i <= 2500 DO
        SELECT tempo_id INTO v_tempo_id FROM dim_tempo ORDER BY RAND() LIMIT 1;
        SELECT cliente_id INTO v_cliente_id FROM dim_cliente WHERE unidade_negocio = 'LOGISTICA' ORDER BY RAND() LIMIT 1;
        SELECT veiculo_id INTO v_veiculo_id FROM dim_veiculo ORDER BY RAND() LIMIT 1;
        SELECT motorista_id INTO v_motorista_id FROM dim_motorista ORDER BY RAND() LIMIT 1;
        
        SET v_distancia = ROUND(RAND()*200 + 10, 2);
        SET v_tempo_real = FLOOR(RAND()*300) + 30;
        
        INSERT INTO fato_entregas_logistica (
            numero_entrega, tempo_id, cliente_id, veiculo_id, motorista_id,
            distancia_km, tempo_previsto_min, tempo_real_min, numero_paradas,
            data_coleta, data_entrega_prevista, data_entrega_real,
            entrega_atrasada, numero_pacotes, peso_total_kg,
            combustivel_gasto_litros, custo_combustivel, custo_entrega,
            status_entrega, assinatura_cliente, foto_entrega,
            avaliacao_motorista, avaliacao_cliente, sla_status
        ) VALUES (
            CONCAT('ENT', LPAD(i, 8, '0')),
            v_tempo_id,
            v_cliente_id,
            v_veiculo_id,
            v_motorista_id,
            v_distancia,
            FLOOR(v_distancia * 1.5),
            v_tempo_real,
            FLOOR(RAND()*5) + 1,
            CURDATE(),
            DATE_ADD(CURDATE(), INTERVAL 1 DAY),
            CURDATE(),
            IF(v_tempo_real > FLOOR(v_distancia * 1.5) * 1.1, 1, 0),
            FLOOR(RAND()*20) + 1,
            ROUND(RAND()*50 + 5, 2),
            ROUND(v_distancia * 0.08, 2),
            ROUND(v_distancia * 0.08 * 30, 2),
            ROUND(RAND()*50 + 20, 2),
            IF(RAND() > 0.95, 'CANCELADA', 'ENTREGUE'),
            IF(RAND() > 0.1, 1, 0),
            IF(RAND() > 0.5, 1, 0),
            ROUND(RAND()*2 + 3.5, 2),
            ROUND(RAND()*2 + 3.5, 2),
            IF(v_tempo_real > FLOOR(v_distancia * 1.5) * 1.1, 'ATRASADO', 'OK')
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_fato_entregas_logistica();
SELECT 'fato_entregas_logistica populada com sucesso!' as status;

-- =====================================================
-- 18. POPULAR FATO_CONSUMO_TELECOM
-- =====================================================

DELIMITER //
CREATE PROCEDURE sp_popular_fato_consumo_telecom()
BEGIN
    DECLARE i INT DEFAULT 1;
    DECLARE v_tempo_id INT;
    DECLARE v_cliente_id INT;
    DECLARE v_plano_id INT;
    DECLARE v_mes INT;
    DECLARE v_ano INT;
    
    WHILE i <= 3000 DO
        SELECT tempo_id INTO v_tempo_id FROM dim_tempo ORDER BY RAND() LIMIT 1;
        SELECT cliente_id INTO v_cliente_id FROM dim_cliente WHERE unidade_negocio = 'TELECOM' ORDER BY RAND() LIMIT 1;
        SELECT plano_id INTO v_plano_id FROM dim_plano_telecom ORDER BY RAND() LIMIT 1;
        SELECT mes, ano INTO v_mes, v_ano FROM dim_tempo WHERE tempo_id = v_tempo_id;
        
        INSERT INTO fato_consumo_telecom (
            numero_consumo, tempo_id, cliente_id, plano_id,
            periodo_mes, periodo_ano,
            minutos_usados, minutos_franquia, minutos_excedentes,
            dados_consumidos_gb, dados_franquia_gb, dados_restantes_gb,
            chamadas_entrada, chamadas_saida, chamadas_total,
            sms_enviados, sms_franquia, sms_excedentes,
            chamadas_roaming, dados_roaming_gb,
            valor_base_plano, valor_excedentes, receita_mensal,
            propensao_churn_score, volume_alto, volume_baixo,
            status_servico, recomendacao_plano_alternativo
        ) VALUES (
            CONCAT('CON', LPAD(i, 8, '0')),
            v_tempo_id,
            v_cliente_id,
            v_plano_id,
            v_mes,
            v_ano,
            FLOOR(RAND()*2000),
            FLOOR(RAND()*1000),
            FLOOR(RAND()*500),
            ROUND(RAND()*100, 2),
            ROUND(RAND()*50, 2),
            ROUND(RAND()*50, 2),
            FLOOR(RAND()*500),
            FLOOR(RAND()*500),
            FLOOR(RAND()*1000),
            FLOOR(RAND()*200),
            FLOOR(RAND()*100),
            FLOOR(RAND()*50),
            FLOOR(RAND()*50),
            ROUND(RAND()*5, 2),
            ROUND(RAND()*150 + 10, 2),
            ROUND(RAND()*50, 2),
            ROUND(RAND()*150 + 10, 2),
            ROUND(RAND()*100, 2),
            IF(RAND() > 0.7, 1, 0),
            IF(RAND() > 0.8, 1, 0),
            'ATIVO',
            IF(RAND() > 0.8, ELT(CEIL(RAND()*3), 'PLANO002', 'PLANO003', 'PLANO004'), NULL)
        );
        
        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL sp_popular_fato_consumo_telecom();
SELECT 'fato_consumo_telecom populada com sucesso!' as status;

-- =====================================================
-- RESUMO FINAL
-- =====================================================

SELECT '═══════════════════════════════════════════════════════════' AS Status;
SELECT '✓ DATA WAREHOUSE POPULADO COM SUCESSO!' AS Status;
SELECT '═══════════════════════════════════════════════════════════' AS Status;

-- Estatísticas finais
SELECT 'RESUMO DE DADOS CARREGADOS:' as resultado;
SELECT CONCAT('dim_tempo: ', COUNT(*)) as tabela FROM dim_tempo UNION ALL
SELECT CONCAT('dim_cliente: ', COUNT(*)) FROM dim_cliente UNION ALL
SELECT CONCAT('dim_produto: ', COUNT(*)) FROM dim_produto UNION ALL
SELECT CONCAT('dim_loja: ', COUNT(*)) FROM dim_loja UNION ALL
SELECT CONCAT('dim_regiao: ', COUNT(*)) FROM dim_regiao UNION ALL
SELECT CONCAT('dim_medico: ', COUNT(*)) FROM dim_medico UNION ALL
SELECT CONCAT('dim_instrutor: ', COUNT(*)) FROM dim_instrutor UNION ALL
SELECT CONCAT('dim_curso: ', COUNT(*)) FROM dim_curso UNION ALL
SELECT CONCAT('dim_motorista: ', COUNT(*)) FROM dim_motorista UNION ALL
SELECT CONCAT('dim_veiculo: ', COUNT(*)) FROM dim_veiculo UNION ALL
SELECT CONCAT('dim_conta_bancaria: ', COUNT(*)) FROM dim_conta_bancaria UNION ALL
SELECT CONCAT('dim_plano_telecom: ', COUNT(*)) FROM dim_plano_telecom UNION ALL
SELECT CONCAT('fato_vendas: ', COUNT(*)) FROM fato_vendas UNION ALL
SELECT CONCAT('fato_transacoes_bancarias: ', COUNT(*)) FROM fato_transacoes_bancarias UNION ALL
SELECT CONCAT('fato_consultas_saude: ', COUNT(*)) FROM fato_consultas_saude UNION ALL
SELECT CONCAT('fato_inscricoes_educacao: ', COUNT(*)) FROM fato_inscricoes_educacao UNION ALL
SELECT CONCAT('fato_entregas_logistica: ', COUNT(*)) FROM fato_entregas_logistica UNION ALL
SELECT CONCAT('fato_consumo_telecom: ', COUNT(*)) FROM fato_consumo_telecom;

SELECT '═══════════════════════════════════════════════════════════' AS Status;
SELECT 'Próximo passo: Conectar ao Power BI e criar dashboards' AS Orientacao;
SELECT '═══════════════════════════════════════════════════════════' AS Status;
