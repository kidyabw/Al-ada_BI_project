/*=====================================================
   DATA WAREHOUSE - STAR SCHEMA (MySQL 8.0+)
   Grupo Alçada Empreendimentos
   Compatível com Dump existente
   Versão: 1.0
=====================================================*/

-- Usar o banco de dados
USE `alcada_dw`;

/*=====================================================
   TABELAS DE DIMENSÃO
=====================================================*/

-- DIM_TEMPO (Calendário - Enriquecido)
DROP TABLE IF EXISTS `dim_tempo`;
CREATE TABLE `dim_tempo` (
  `tempo_id` INT NOT NULL AUTO_INCREMENT,
  `data` DATE NOT NULL UNIQUE,
  `ano` INT DEFAULT NULL,
  `trimestre` INT DEFAULT NULL,
  `quadrimestre` INT DEFAULT NULL,
  `bimestre` INT DEFAULT NULL,
  `mes` INT DEFAULT NULL,
  `nome_mes` VARCHAR(20) DEFAULT NULL,
  `dia` INT DEFAULT NULL,
  `dia_semana` INT DEFAULT NULL,
  `nome_dia_semana` VARCHAR(20) DEFAULT NULL,
  `eh_fim_semana` TINYINT(1) DEFAULT '0',
  `eh_feriado` TINYINT(1) DEFAULT '0',
  `eh_verao` TINYINT(1) DEFAULT '0',
  `eh_inverno` TINYINT(1) DEFAULT '0',
  `semana_ano` INT DEFAULT NULL,
  `dia_ano` INT DEFAULT NULL,
  `dias_restantes_ano` INT DEFAULT NULL,
  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`tempo_id`),
  UNIQUE KEY `uk_data` (`data`),
  KEY `idx_ano_mes` (`ano`, `mes`),
  KEY `idx_trimestre` (`ano`, `trimestre`),
  KEY `idx_dia_semana` (`dia_semana`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_CLIENTE (Unificado - Todas as unidades de negócio - Enriquecido)
DROP TABLE IF EXISTS `dim_cliente`;
CREATE TABLE `dim_cliente` (
  `cliente_id` INT NOT NULL AUTO_INCREMENT,
  `uuid_global` VARCHAR(100) NOT NULL UNIQUE,
  `nome` VARCHAR(150) NOT NULL,
  `genero` VARCHAR(20) DEFAULT NULL,
  `data_nascimento` DATE DEFAULT NULL,
  `idade` INT DEFAULT NULL,
  `telefone` VARCHAR(50) DEFAULT NULL,
  `email` VARCHAR(150) DEFAULT NULL,
  `tipo_cliente` VARCHAR(50) DEFAULT NULL,
  `status_cliente` VARCHAR(50) DEFAULT 'ATIVO',
  `documento_id` VARCHAR(50) UNIQUE,
  `endereco` VARCHAR(255) DEFAULT NULL,
  `cidade` VARCHAR(100) DEFAULT NULL,
  `estado` VARCHAR(50) DEFAULT NULL,
  `cep` VARCHAR(20) DEFAULT NULL,
  `origem_sources` JSON DEFAULT NULL,
  `unidade_negocio` VARCHAR(100) DEFAULT NULL,
  `segmento_negocio` VARCHAR(100) DEFAULT NULL,
  `cliente_vip` TINYINT(1) DEFAULT '0',
  `rfm_recencia` INT DEFAULT NULL,
  `rfm_frequencia` INT DEFAULT NULL,
  `rfm_monetario` DECIMAL(15,2) DEFAULT NULL,
  `segmento_rfm` VARCHAR(50) DEFAULT NULL,
  `data_primeira_compra` DATE DEFAULT NULL,
  `data_ultima_compra` DATE DEFAULT NULL,
  `lifetime_value` DECIMAL(15,2) DEFAULT '0',
  `numero_transacoes` INT DEFAULT '0',
  `churn_risk_score` INT DEFAULT NULL,
  `data_cadastro` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  `data_atualizacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  `data_inativacao` DATE DEFAULT NULL,
  PRIMARY KEY (`cliente_id`),
  UNIQUE KEY `uk_uuid` (`uuid_global`),
  UNIQUE KEY `uk_email` (`email`),
  KEY `idx_tipo_cliente` (`tipo_cliente`),
  KEY `idx_status` (`status_cliente`),
  KEY `idx_unidade` (`unidade_negocio`),
  KEY `idx_segmento_rfm` (`segmento_rfm`),
  KEY `idx_churn` (`churn_risk_score`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE utf8mb4_unicode_ci;

-- DIM_PRODUTO (Retail - Enriquecido)
DROP TABLE IF EXISTS `dim_produto`;
CREATE TABLE `dim_produto` (
  `produto_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_produto` VARCHAR(50) NOT NULL UNIQUE,
  `codigo_ean` VARCHAR(50) DEFAULT NULL,
  `nome_produto` VARCHAR(150) NOT NULL,
  `descricao` VARCHAR(500) DEFAULT NULL,
  `categoria` VARCHAR(100) NOT NULL,
  `subcategoria` VARCHAR(100) DEFAULT NULL,
  `marca` VARCHAR(100) DEFAULT NULL,
  `fabricante` VARCHAR(150) DEFAULT NULL,
  `preco_custo` DECIMAL(10,2) DEFAULT NULL,
  `preco_unitario` DECIMAL(10,2) DEFAULT NULL,
  `preco_desconto` DECIMAL(10,2) DEFAULT NULL,
  `margem_lucro_perc` DECIMAL(5,2) DEFAULT NULL,
  `estoque_atual` INT DEFAULT '0',
  `estoque_minimo` INT DEFAULT '0',
  `estoque_maximo` INT DEFAULT '0',
  `peso_kg` DECIMAL(8,2) DEFAULT NULL,
  `dimensoes` VARCHAR(100) DEFAULT NULL,
  `status_produto` VARCHAR(50) DEFAULT 'ATIVO',
  `data_lancamento` DATE DEFAULT NULL,
  `data_descontinuacao` DATE DEFAULT NULL,
  `tempo_entrega_dias` INT DEFAULT NULL,
  `taxa_devolucao_perc` DECIMAL(5,2) DEFAULT NULL,
  `rotatividade_vendas` DECIMAL(8,2) DEFAULT NULL,
  `score_vendabilidade` INT DEFAULT NULL,
  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`produto_id`),
  UNIQUE KEY `uk_codigo` (`codigo_produto`),
  KEY `idx_categoria` (`categoria`),
  KEY `idx_marca` (`marca`),
  KEY `idx_status` (`status_produto`),
  KEY `idx_estoque` (`estoque_atual`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_LOJA (Retail - Enriquecido)
DROP TABLE IF EXISTS `dim_loja`;
CREATE TABLE `dim_loja` (
  `loja_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_loja` VARCHAR(100) NOT NULL UNIQUE,
  `nome_loja` VARCHAR(100) NOT NULL,
  `nome_fantasia` VARCHAR(150) DEFAULT NULL,
  `tipo_loja` VARCHAR(50) DEFAULT NULL,
  `formato_loja` VARCHAR(50) DEFAULT NULL,
  `endereco` VARCHAR(255) DEFAULT NULL,
  `numero` VARCHAR(20) DEFAULT NULL,
  `complemento` VARCHAR(150) DEFAULT NULL,
  `cidade` VARCHAR(100) DEFAULT NULL,
  `estado` VARCHAR(50) DEFAULT NULL,
  `cep` VARCHAR(20) DEFAULT NULL,
  `latitude` DECIMAL(10,6) DEFAULT NULL,
  `longitude` DECIMAL(10,6) DEFAULT NULL,
  `regiao_id` INT DEFAULT NULL,
  `area_m2` INT DEFAULT NULL,
  `capacidade_pdv` INT DEFAULT NULL,
  `numero_funcionarios` INT DEFAULT NULL,
  `gerente_responsavel` VARCHAR(150) DEFAULT NULL,
  `telefone_loja` VARCHAR(50) DEFAULT NULL,
  `email_loja` VARCHAR(150) DEFAULT NULL,
  `horario_funcionamento` VARCHAR(100) DEFAULT NULL,
  `status_loja` VARCHAR(50) DEFAULT 'OPERACIONAL',
  `data_abertura` DATE DEFAULT NULL,
  `data_fechamento` DATE DEFAULT NULL,
  `performance_score` INT DEFAULT NULL,
  `volume_mensal_medio` DECIMAL(15,2) DEFAULT NULL,
  `ticket_medio_loja` DECIMAL(10,2) DEFAULT NULL,
  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`loja_id`),
  UNIQUE KEY `uk_codigo_loja` (`codigo_loja`),
  KEY `idx_loja_regiao` (`regiao_id`),
  KEY `idx_status_loja` (`status_loja`),
  KEY `idx_cidade` (`cidade`),
  CONSTRAINT `fk_dim_loja_regiao` FOREIGN KEY (`regiao_id`) REFERENCES `dim_regiao` (`regiao_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_REGIÃO (Enriquecida)
DROP TABLE IF EXISTS `dim_regiao`;
CREATE TABLE `dim_regiao` (
  `regiao_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_regiao` VARCHAR(50) NOT NULL UNIQUE,
  `pais` VARCHAR(50) NOT NULL,
  `provincia` VARCHAR(50) DEFAULT NULL,
  `estado` VARCHAR(50) DEFAULT NULL,
  `municipio` VARCHAR(50) DEFAULT NULL,
  `zona` VARCHAR(50) DEFAULT NULL,
  `macrorregiao` VARCHAR(100) DEFAULT NULL,
  `latitude_central` DECIMAL(10,6) DEFAULT NULL,
  `longitude_central` DECIMAL(10,6) DEFAULT NULL,
  `populacao` INT DEFAULT NULL,
  `pib_regional` DECIMAL(15,2) DEFAULT NULL,
  `potencial_consumo` VARCHAR(50) DEFAULT NULL,
  `nivel_desenvolvimento` VARCHAR(50) DEFAULT NULL,
  `atividade_economica_principal` VARCHAR(150) DEFAULT NULL,
  `taxa_crescimento_anual` DECIMAL(5,2) DEFAULT NULL,
  `indice_competitividade` INT DEFAULT NULL,
  `cobertura_operacional` VARCHAR(50) DEFAULT NULL,
  `distancia_sede_km` INT DEFAULT NULL,
  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`regiao_id`),
  UNIQUE KEY `uk_codigo_regiao` (`codigo_regiao`),
  KEY `idx_pais_provincia` (`pais`, `provincia`),
  KEY `idx_potencial` (`potencial_consumo`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_CONTA_BANCÁRIA (Banco - Enriquecida)
DROP TABLE IF EXISTS `dim_conta_bancaria`;
CREATE TABLE `dim_conta_bancaria` (
  `conta_id` INT NOT NULL AUTO_INCREMENT,
  `numero_conta` VARCHAR(50) NOT NULL UNIQUE,
  `tipo_conta` VARCHAR(50) DEFAULT NULL,
  `subtipo_conta` VARCHAR(50) DEFAULT NULL,
  `agencia` VARCHAR(100) DEFAULT NULL,
  `banco` VARCHAR(100) DEFAULT NULL,
  `codigo_banco` VARCHAR(10) DEFAULT NULL,
  `saldo_inicial` DECIMAL(15,2) DEFAULT NULL,
  `saldo_atual` DECIMAL(15,2) DEFAULT NULL,
  `limite_credito` DECIMAL(15,2) DEFAULT NULL,
  `status_conta` VARCHAR(50) DEFAULT 'ATIVA',
  `pessoa_titular` VARCHAR(150) DEFAULT NULL,
  `documento_titular` VARCHAR(50) DEFAULT NULL,
  `data_abertura` DATE DEFAULT NULL,
  `data_fechamento` DATE DEFAULT NULL,
  `moeda` VARCHAR(10) DEFAULT 'AOA',
  `taxa_juros_anual` DECIMAL(5,2) DEFAULT NULL,
  `fluxo_medio_mensal` DECIMAL(15,2) DEFAULT NULL,
  `volume_total_movimentado` DECIMAL(15,2) DEFAULT NULL,
  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`conta_id`),
  UNIQUE KEY `uk_numero_conta` (`numero_conta`),
  KEY `idx_status_conta` (`status_conta`),
  KEY `idx_banco` (`banco`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_MÉDICO (Saúde - Enriquecido)
DROP TABLE IF EXISTS `dim_medico`;
CREATE TABLE `dim_medico` (
  `medico_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_medico` VARCHAR(50) NOT NULL UNIQUE,
  `nome` VARCHAR(150) NOT NULL,
  `genero` VARCHAR(20) DEFAULT NULL,
  `data_nascimento` DATE DEFAULT NULL,
  `idade` INT DEFAULT NULL,
  `especialidade` VARCHAR(100) DEFAULT NULL,
  `subespecialidade` VARCHAR(100) DEFAULT NULL,
  `numero_de_ordem` VARCHAR(50) NOT NULL UNIQUE,
  `numero_registro_nacional` VARCHAR(50) DEFAULT NULL,
  `unidade` VARCHAR(100) DEFAULT NULL,
  `regiao_id` INT DEFAULT NULL,
  `email` VARCHAR(150) DEFAULT NULL,
  `telefone` VARCHAR(50) DEFAULT NULL,
  `data_formacao` DATE DEFAULT NULL,
  `anos_experiencia` INT DEFAULT NULL,
  `especialista` TINYINT(1) DEFAULT '0',\n  `orientador_docente` TINYINT(1) DEFAULT '0',\n  `status_medico` VARCHAR(50) DEFAULT 'ATIVO',\n  `avaliacao_media` DECIMAL(3,2) DEFAULT NULL,\n  `total_consultas` INT DEFAULT '0',\n  `tempo_medio_consulta_min` INT DEFAULT NULL,\n  `taxa_reincidencia` DECIMAL(5,2) DEFAULT NULL,\n  `certificacoes` JSON DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`medico_id`),\n  UNIQUE KEY `uk_numero_ordem` (`numero_de_ordem`),\n  KEY `idx_especialidade` (`especialidade`),\n  KEY `idx_regiao` (`regiao_id`),\n  KEY `idx_status_medico` (`status_medico`),\n  CONSTRAINT `fk_dim_medico_regiao` FOREIGN KEY (`regiao_id`) REFERENCES `dim_regiao` (`regiao_id`) ON DELETE RESTRICT ON UPDATE CASCADE\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_INSTRUTOR (Educação - Enriquecido)
DROP TABLE IF EXISTS `dim_instrutor`;
CREATE TABLE `dim_instrutor` (
  `instrutor_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_instrutor` VARCHAR(50) NOT NULL UNIQUE,
  `nome` VARCHAR(150) NOT NULL,
  `genero` VARCHAR(20) DEFAULT NULL,
  `data_nascimento` DATE DEFAULT NULL,
  `email` VARCHAR(150) DEFAULT NULL,
  `telefone` VARCHAR(50) DEFAULT NULL,
  `area_formacao` VARCHAR(100) DEFAULT NULL,
  `certificacao` VARCHAR(100) DEFAULT NULL,
  `certificacoes_adicionais` JSON DEFAULT NULL,
  `data_formacao` DATE DEFAULT NULL,
  `anos_experiencia` INT DEFAULT NULL,
  `nivel_academico` VARCHAR(50) DEFAULT NULL,
  `especializacoes` VARCHAR(500) DEFAULT NULL,
  `status_instrutor` VARCHAR(50) DEFAULT 'ATIVO',\n  `avaliacao_media` DECIMAL(3,2) DEFAULT NULL,\n  `total_alunos` INT DEFAULT '0',\n  `total_cursos_ministrados` INT DEFAULT '0',\n  `taxa_conclusao_alunos` DECIMAL(5,2) DEFAULT NULL,\n  `idiomas_ensina` JSON DEFAULT NULL,\n  `disponibilidade_horaria` VARCHAR(100) DEFAULT NULL,\n  `modalidade_ensino` JSON DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`instrutor_id`),\n  UNIQUE KEY `uk_codigo_instrutor` (`codigo_instrutor`),\n  KEY `idx_area_formacao` (`area_formacao`),\n  KEY `idx_status_instrutor` (`status_instrutor`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_CURSO (Educação - Enriquecido)
DROP TABLE IF EXISTS `dim_curso`;
CREATE TABLE `dim_curso` (
  `curso_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_curso` VARCHAR(50) NOT NULL UNIQUE,
  `nome_curso` VARCHAR(150) NOT NULL,
  `descricao` VARCHAR(500) DEFAULT NULL,
  `categoria` VARCHAR(100) DEFAULT NULL,
  `subcategoria` VARCHAR(100) DEFAULT NULL,
  `nivel_dificuldade` VARCHAR(50) DEFAULT NULL,
  `publico_alvo` VARCHAR(150) DEFAULT NULL,
  `carga_horaria` INT DEFAULT NULL,
  `numero_aulas` INT DEFAULT NULL,
  `preco` DECIMAL(10,2) DEFAULT NULL,
  `preco_promocional` DECIMAL(10,2) DEFAULT NULL,
  `regiao_id` INT DEFAULT NULL,
  `modalidade` VARCHAR(50) DEFAULT NULL,
  `periodo_oferecimento` VARCHAR(100) DEFAULT NULL,
  `data_inicio_previsto` DATE DEFAULT NULL,
  `data_fim_previsto` DATE DEFAULT NULL,
  `vagas_disponibles` INT DEFAULT NULL,
  `vagas_preenchidas` INT DEFAULT NULL,
  `status_curso` VARCHAR(50) DEFAULT 'ATIVO',
  `avaliacao_media` DECIMAL(3,2) DEFAULT NULL,
  `taxa_aprovacao` DECIMAL(5,2) DEFAULT NULL,
  `demanda_mercado` VARCHAR(50) DEFAULT NULL,\n  `certificacao_incluida` TINYINT(1) DEFAULT '0',\n  `recurso_didatico` JSON DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`curso_id`),\n  UNIQUE KEY `uk_codigo_curso` (`codigo_curso`),\n  KEY `idx_categoria` (`categoria`),\n  KEY `idx_regiao` (`regiao_id`),\n  KEY `idx_status_curso` (`status_curso`),\n  CONSTRAINT `fk_dim_curso_regiao` FOREIGN KEY (`regiao_id`) REFERENCES `dim_regiao` (`regiao_id`) ON DELETE RESTRICT ON UPDATE CASCADE\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_MOTORISTA (Logística - Enriquecido)
DROP TABLE IF EXISTS `dim_motorista`;
CREATE TABLE `dim_motorista` (
  `motorista_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_motorista` VARCHAR(50) NOT NULL UNIQUE,
  `nome` VARCHAR(150) NOT NULL,
  `genero` VARCHAR(20) DEFAULT NULL,
  `data_nascimento` DATE DEFAULT NULL,
  `idade` INT DEFAULT NULL,
  `documento_id` VARCHAR(50) UNIQUE,
  `email` VARCHAR(150) DEFAULT NULL,
  `telefone` VARCHAR(50) DEFAULT NULL,
  `categoria_carta` VARCHAR(50) DEFAULT NULL,
  `numero_cnh` VARCHAR(50) UNIQUE,\n  `validade_cnh` DATE DEFAULT NULL,\n  `experiencia_anos` INT DEFAULT NULL,\n  `data_admissao` DATE DEFAULT NULL,\n  `salario_base` DECIMAL(10,2) DEFAULT NULL,\n  `status_motorista` VARCHAR(50) DEFAULT 'ATIVO',\n  `endereco` VARCHAR(255) DEFAULT NULL,\n  `cidade` VARCHAR(100) DEFAULT NULL,\n  `estado` VARCHAR(50) DEFAULT NULL,\n  `velocidade_media_kmh` DECIMAL(5,2) DEFAULT NULL,\n  `total_entregas` INT DEFAULT '0',\n  `entregas_no_prazo_perc` DECIMAL(5,2) DEFAULT NULL,\n  `acidentes_registrados` INT DEFAULT '0',\n  `multas_transito` INT DEFAULT '0',\n  `avaliacao_media` DECIMAL(3,2) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`motorista_id`),\n  UNIQUE KEY `uk_codigo_motorista` (`codigo_motorista`),\n  KEY `idx_status_motorista` (`status_motorista`),\n  KEY `idx_categoria_carta` (`categoria_carta`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_VEÍCULO (Logística - Enriquecido)
DROP TABLE IF EXISTS `dim_veiculo`;
CREATE TABLE `dim_veiculo` (
  `veiculo_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_veiculo` VARCHAR(50) NOT NULL UNIQUE,
  `matricula` VARCHAR(50) NOT NULL UNIQUE,
  `modelo` VARCHAR(100) DEFAULT NULL,
  `marca` VARCHAR(100) DEFAULT NULL,
  `tipo` VARCHAR(50) DEFAULT NULL,
  `ano` INT DEFAULT NULL,\n  `chassis` VARCHAR(50) UNIQUE,\n  `motor` VARCHAR(100) DEFAULT NULL,\n  `combustivel` VARCHAR(50) DEFAULT NULL,\n  `capacidade_carga_kg` INT DEFAULT NULL,\n  `capacidade_volume_m3` DECIMAL(10,2) DEFAULT NULL,\n  `numero_eixos` INT DEFAULT NULL,\n  `status_veiculo` VARCHAR(50) DEFAULT 'OPERACIONAL',\n  `data_aquisicao` DATE DEFAULT NULL,\n  `data_ultima_revisao` DATE DEFAULT NULL,\n  `proxima_revisao` DATE DEFAULT NULL,\n  `segurado_ate` DATE DEFAULT NULL,\n  `quilometragem_atual` INT DEFAULT NULL,\n  `quilometragem_anual_media` INT DEFAULT NULL,\n  `consumo_combustivel_medio_km` DECIMAL(5,2) DEFAULT NULL,\n  `custo_manutencao_mensal_medio` DECIMAL(10,2) DEFAULT NULL,\n  `acidentes_registrados` INT DEFAULT '0',\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`veiculo_id`),\n  UNIQUE KEY `uk_matricula_veiculo` (`matricula`),\n  KEY `idx_status_veiculo` (`status_veiculo`),\n  KEY `idx_tipo_veiculo` (`tipo`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- DIM_PLANO_TELECOM (Telecom - Enriquecido)
DROP TABLE IF EXISTS `dim_plano_telecom`;
CREATE TABLE `dim_plano_telecom` (
  `plano_id` INT NOT NULL AUTO_INCREMENT,
  `codigo_plano` VARCHAR(50) NOT NULL UNIQUE,
  `nome_plano` VARCHAR(100) NOT NULL,
  `descricao` VARCHAR(500) DEFAULT NULL,
  `tipo` VARCHAR(50) DEFAULT NULL,
  `categoria` VARCHAR(50) DEFAULT NULL,
  `franquia_internet_gb` INT DEFAULT NULL,
  `franquia_internet_ilimitada` TINYINT(1) DEFAULT '0',
  `minutos_incluidos` INT DEFAULT NULL,
  `minutos_ilimitados` TINYINT(1) DEFAULT '0',\n  `sms_incluidos` INT DEFAULT NULL,\n  `sms_ilimitados` TINYINT(1) DEFAULT '0',\n  `preco` DECIMAL(10,2) DEFAULT NULL,\n  `preco_instalacao` DECIMAL(10,2) DEFAULT NULL,\n  `valor_minuto_excedente` DECIMAL(5,2) DEFAULT NULL,\n  `valor_mb_excedente` DECIMAL(5,2) DEFAULT NULL,\n  `velocidade_internet_mbps` INT DEFAULT NULL,\n  `status_plano` VARCHAR(50) DEFAULT 'ATIVO',\n  `data_lancamento` DATE DEFAULT NULL,\n  `data_descontinuacao` DATE DEFAULT NULL,\n  `beneficios_adicionais` JSON DEFAULT NULL,\n  `restricoes` JSON DEFAULT NULL,\n  `tempo_minimo_contrato_meses` INT DEFAULT NULL,\n  `multa_rescisao` DECIMAL(10,2) DEFAULT NULL,\n  `demanda_mercado` VARCHAR(50) DEFAULT NULL,\n  `numero_clientes_ativos` INT DEFAULT '0',\n  `taxa_churn_mensal` DECIMAL(5,2) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`plano_id`),\n  UNIQUE KEY `uk_codigo_plano` (`codigo_plano`),\n  KEY `idx_tipo_plano` (`tipo`),\n  KEY `idx_status_plano` (`status_plano`)\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

/*=====================================================
   TABELAS DE FATO
=====================================================*/

-- FATO_VENDAS (Retail - Enriquecido)
DROP TABLE IF EXISTS `fato_vendas`;
CREATE TABLE `fato_vendas` (
  `venda_id` BIGINT NOT NULL AUTO_INCREMENT,
  `numero_venda` VARCHAR(50) NOT NULL UNIQUE,
  `tempo_id` INT DEFAULT NULL,
  `cliente_id` INT DEFAULT NULL,
  `produto_id` INT DEFAULT NULL,
  `loja_id` INT DEFAULT NULL,
  `quantidade` INT DEFAULT NULL,
  `preco_unitario_venda` DECIMAL(10,2) DEFAULT NULL,
  `preco_total` DECIMAL(12,2) DEFAULT NULL,
  `desconto_valor` DECIMAL(10,2) DEFAULT NULL,
  `desconto_percentual` DECIMAL(5,2) DEFAULT NULL,
  `valor_liquido` DECIMAL(12,2) DEFAULT NULL,
  `margem_bruta` DECIMAL(10,2) DEFAULT NULL,
  `margem_bruta_perc` DECIMAL(5,2) DEFAULT NULL,
  `imposto_cobrado` DECIMAL(10,2) DEFAULT NULL,
  `tipo_pagamento` VARCHAR(50) DEFAULT NULL,
  `status_venda` VARCHAR(50) DEFAULT 'CONCLUIDA',\n  `motivo_cancelamento` VARCHAR(255) DEFAULT NULL,\n  `forma_entrega` VARCHAR(50) DEFAULT NULL,\n  `data_entrega_prevista` DATE DEFAULT NULL,\n  `data_entrega_real` DATE DEFAULT NULL,\n  `custo_frete` DECIMAL(10,2) DEFAULT NULL,\n  `devolvido` TINYINT(1) DEFAULT '0',\n  `motivo_devolucao` VARCHAR(255) DEFAULT NULL,\n  `cliente_repetido` TINYINT(1) DEFAULT '0',\n  `campanha_id` VARCHAR(50) DEFAULT NULL,\n  `voucher_usado` VARCHAR(100) DEFAULT NULL,\n  `observacoes` VARCHAR(500) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`venda_id`),\n  UNIQUE KEY `uk_numero_venda` (`numero_venda`),\n  KEY `tempo_id_idx` (`tempo_id`),\n  KEY `cliente_id_idx` (`cliente_id`),\n  KEY `produto_id_idx` (`produto_id`),\n  KEY `loja_id_idx` (`loja_id`),\n  KEY `idx_status_venda` (`status_venda`),\n  KEY `idx_devolvido` (`devolvido`),\n  CONSTRAINT `fato_vendas_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_vendas_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_vendas_ibfk_3` FOREIGN KEY (`produto_id`) REFERENCES `dim_produto` (`produto_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_vendas_ibfk_4` FOREIGN KEY (`loja_id`) REFERENCES `dim_loja` (`loja_id`) ON DELETE CASCADE ON UPDATE CASCADE\n) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- FATO_TRANSAÇÕES_BANCÁRIAS (Banco)
DROP TABLE IF EXISTS `fato_transacoes_bancarias`;
CREATE TABLE `fato_transacoes_bancarias` (
  `transacao_id` BIGINT NOT NULL AUTO_INCREMENT,
  `numero_transacao` VARCHAR(50) NOT NULL UNIQUE,
  `tempo_id` INT DEFAULT NULL,
  `cliente_id` INT DEFAULT NULL,
  `conta_id` INT DEFAULT NULL,
  `tipo_transacao` VARCHAR(50) DEFAULT NULL,
  `subtipo_transacao` VARCHAR(50) DEFAULT NULL,
  `valor_transacao` DECIMAL(15,2) DEFAULT NULL,
  `saldo_anterior` DECIMAL(15,2) DEFAULT NULL,
  `saldo_posterior` DECIMAL(15,2) DEFAULT NULL,
  `taxa_transacao` DECIMAL(10,2) DEFAULT NULL,
  `valor_liquido` DECIMAL(15,2) DEFAULT NULL,
  `moeda_original` VARCHAR(10) DEFAULT 'AOA',
  `taxa_cambio` DECIMAL(10,4) DEFAULT '1.0000',
  `banco_destino` VARCHAR(100) DEFAULT NULL,
  `agencia_destino` VARCHAR(20) DEFAULT NULL,
  `conta_destino` VARCHAR(50) DEFAULT NULL,
  `tipo_operacao_detalhado` VARCHAR(100) DEFAULT NULL,
  `status_transacao` VARCHAR(50) DEFAULT 'PROCESSADA',
  `motivo_rejeicao` VARCHAR(255) DEFAULT NULL,
  `eh_transacao_internacional` TINYINT(1) DEFAULT '0',
  `eh_transacao_suspeita` TINYINT(1) DEFAULT '0',
  `risco_score` DECIMAL(3,2) DEFAULT NULL,
  `fraude_confirmada` TINYINT(1) DEFAULT '0',
  `compliance_flag` TINYINT(1) DEFAULT '0',
  `regulacao_aplicavel` VARCHAR(50) DEFAULT NULL,
  `origem_sistema` VARCHAR(50) DEFAULT 'ONLINE',
  `ip_origem` VARCHAR(50) DEFAULT NULL,
  `device_id` VARCHAR(100) DEFAULT NULL,
  `confirmacao_biometria` TINYINT(1) DEFAULT '0',
  `observacoes` VARCHAR(500) DEFAULT NULL,
  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`transacao_id`),
  UNIQUE KEY `uk_numero_transacao` (`numero_transacao`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `conta_id_idx` (`conta_id`),
  KEY `idx_status_transacao` (`status_transacao`),
  KEY `idx_suspeita` (`eh_transacao_suspeita`),
  KEY `idx_fraude` (`fraude_confirmada`),
  CONSTRAINT `fato_transacoes_bancarias_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_transacoes_bancarias_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_transacoes_bancarias_ibfk_3` FOREIGN KEY (`conta_id`) REFERENCES `dim_conta_bancaria` (`conta_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- FATO_CONSULTAS_SAUDE (Saúde - Enriquecido)
DROP TABLE IF EXISTS `fato_consultas_saude`;
CREATE TABLE `fato_consultas_saude` (
  `consulta_id` BIGINT NOT NULL AUTO_INCREMENT,
  `numero_consulta` VARCHAR(50) NOT NULL UNIQUE,
  `tempo_id` INT DEFAULT NULL,
  `cliente_id` INT DEFAULT NULL,
  `medico_id` INT DEFAULT NULL,
  `tipo_consulta` VARCHAR(100) DEFAULT NULL,
  `subtipo_consulta` VARCHAR(100) DEFAULT NULL,
  `tempo_espera_min` INT DEFAULT NULL,
  `tempo_duracao_min` INT DEFAULT NULL,
  `custo_consulta` DECIMAL(10,2) DEFAULT NULL,
  `valor_pago` DECIMAL(10,2) DEFAULT NULL,
  `tipo_pagamento` VARCHAR(50) DEFAULT NULL,
  `cobertura_seguro` TINYINT(1) DEFAULT '0',\n  `percentual_cobertura` DECIMAL(5,2) DEFAULT NULL,\n  `resultado_consulta` VARCHAR(255) DEFAULT NULL,\n  `prescricao_emitida` TINYINT(1) DEFAULT '0',\n  `numero_medicamentos` INT DEFAULT '0',\n  `data_proxima_consulta` DATE DEFAULT NULL,\n  `paciente_nova` TINYINT(1) DEFAULT '0',\n  `reincidente` TINYINT(1) DEFAULT '0',\n  `taxa_reincidencia_paciente` DECIMAL(5,2) DEFAULT NULL,\n  `observacoes_clinicas` VARCHAR(500) DEFAULT NULL,\n  `complicacoes_reportadas` VARCHAR(255) DEFAULT NULL,\n  `satisfacao_paciente` DECIMAL(3,2) DEFAULT NULL,\n  `avaliacao_medico` DECIMAL(3,2) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`consulta_id`),\n  UNIQUE KEY `uk_numero_consulta` (`numero_consulta`),\n  KEY `tempo_id_idx` (`tempo_id`),\n  KEY `cliente_id_idx` (`cliente_id`),\n  KEY `medico_id_idx` (`medico_id`),\n  KEY `idx_resultado_consulta` (`resultado_consulta`),\n  KEY `idx_prescricao` (`prescricao_emitida`),\n  CONSTRAINT `fato_consultas_saude_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_consultas_saude_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_consultas_saude_ibfk_3` FOREIGN KEY (`medico_id`) REFERENCES `dim_medico` (`medico_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- FATO_INSCRICOES_EDUCACAO (Educação - Enriquecido)
DROP TABLE IF EXISTS `fato_inscricoes_educacao`;
CREATE TABLE `fato_inscricoes_educacao` (
  `inscricao_id` BIGINT NOT NULL AUTO_INCREMENT,
  `numero_inscricao` VARCHAR(50) NOT NULL UNIQUE,
  `tempo_id` INT DEFAULT NULL,
  `cliente_id` INT DEFAULT NULL,
  `curso_id` INT DEFAULT NULL,
  `instrutor_id` INT DEFAULT NULL,
  `valor_total_curso` DECIMAL(10,2) DEFAULT NULL,
  `valor_pago` DECIMAL(10,2) DEFAULT NULL,
  `valor_pendente` DECIMAL(10,2) DEFAULT NULL,
  `tipo_pagamento` VARCHAR(50) DEFAULT NULL,
  `data_inscricao` DATE DEFAULT NULL,
  `data_inicio` DATE DEFAULT NULL,
  `data_conclusao` DATE DEFAULT NULL,
  `data_conclusao_prevista` DATE DEFAULT NULL,
  `horas_assistidas` INT DEFAULT NULL,
  `horas_totais_curso` INT DEFAULT NULL,\n  `progresso_percentual` DECIMAL(5,2) DEFAULT NULL,\n  `atividades_realizadas` INT DEFAULT '0',\n  `atividades_pendentes` INT DEFAULT '0',\n  `concluido` TINYINT(1) DEFAULT '0',\n  `motivo_desistencia` VARCHAR(255) DEFAULT NULL,\n  `nota_final` DECIMAL(5,2) DEFAULT NULL,\n  `certificacao_emitida` TINYINT(1) DEFAULT '0',\n  `data_certificacao` DATE DEFAULT NULL,\n  `avaliacao_instrutor` DECIMAL(3,2) DEFAULT NULL,\n  `avaliacao_curso` DECIMAL(3,2) DEFAULT NULL,\n  `avaliacao_aluno_pelo_instrutor` DECIMAL(3,2) DEFAULT NULL,\n  `taxa_conclusao_prevista` DECIMAL(5,2) DEFAULT NULL,\n  `envolvimento_aluno` VARCHAR(50) DEFAULT 'MODERADO',\n  `recomendacao_proximos_cursos` VARCHAR(500) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`inscricao_id`),\n  UNIQUE KEY `uk_numero_inscricao` (`numero_inscricao`),\n  KEY `tempo_id_idx` (`tempo_id`),\n  KEY `cliente_id_idx` (`cliente_id`),\n  KEY `curso_id_idx` (`curso_id`),\n  KEY `instrutor_id_idx` (`instrutor_id`),\n  KEY `idx_concluido` (`concluido`),\n  KEY `idx_certificacao` (`certificacao_emitida`),\n  CONSTRAINT `fato_inscricoes_educacao_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_inscricoes_educacao_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_inscricoes_educacao_ibfk_3` FOREIGN KEY (`curso_id`) REFERENCES `dim_curso` (`curso_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_inscricoes_educacao_ibfk_4` FOREIGN KEY (`instrutor_id`) REFERENCES `dim_instrutor` (`instrutor_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- FATO_ENTREGAS_LOGISTICA (Logística - Enriquecido)
DROP TABLE IF EXISTS `fato_entregas_logistica`;
CREATE TABLE `fato_entregas_logistica` (
  `entrega_id` BIGINT NOT NULL AUTO_INCREMENT,
  `numero_entrega` VARCHAR(50) NOT NULL UNIQUE,
  `tempo_id` INT DEFAULT NULL,
  `cliente_id` INT DEFAULT NULL,
  `veiculo_id` INT DEFAULT NULL,
  `motorista_id` INT DEFAULT NULL,
  `distancia_km` DECIMAL(10,2) DEFAULT NULL,
  `tempo_previsto_min` INT DEFAULT NULL,
  `tempo_real_min` INT DEFAULT NULL,
  `tempo_paradas_min` INT DEFAULT NULL,
  `data_coleta` DATETIME DEFAULT NULL,
  `data_entrega_prevista` DATE DEFAULT NULL,
  `data_entrega_real` DATE DEFAULT NULL,\n  `entrega_atrasada` TINYINT(1) DEFAULT '0',\n  `horas_atraso` DECIMAL(5,2) DEFAULT NULL,\n  `motivo_atraso` VARCHAR(255) DEFAULT NULL,\n  `numero_paradas` INT DEFAULT '0',\n  `numero_pacotes` INT DEFAULT NULL,\n  `peso_total_kg` DECIMAL(10,2) DEFAULT NULL,\n  `volume_m3` DECIMAL(10,3) DEFAULT NULL,\n  `rota_id` VARCHAR(50) DEFAULT NULL,\n  `otimizacao_rota` VARCHAR(50) DEFAULT NULL,\n  `combustivel_gasto_litros` DECIMAL(10,2) DEFAULT NULL,\n  `custo_combustivel` DECIMAL(10,2) DEFAULT NULL,\n  `custo_entrega` DECIMAL(10,2) DEFAULT NULL,\n  `status_entrega` VARCHAR(50) DEFAULT 'PLANEJADA',\n  `assinatura_cliente` TINYINT(1) DEFAULT '0',\n  `foto_entrega` TINYINT(1) DEFAULT '0',\n  `incidentes_reportados` VARCHAR(255) DEFAULT NULL,\n  `avaliacao_motorista` DECIMAL(3,2) DEFAULT NULL,\n  `avaliacao_cliente` DECIMAL(3,2) DEFAULT NULL,\n  `sla_status` VARCHAR(50) DEFAULT 'OK',\n  `observacoes` VARCHAR(500) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`entrega_id`),\n  UNIQUE KEY `uk_numero_entrega` (`numero_entrega`),\n  KEY `tempo_id_idx` (`tempo_id`),\n  KEY `cliente_id_idx` (`cliente_id`),\n  KEY `veiculo_id_idx` (`veiculo_id`),\n  KEY `motorista_id_idx` (`motorista_id`),\n  KEY `idx_status_entrega` (`status_entrega`),\n  KEY `idx_sla` (`sla_status`),\n  CONSTRAINT `fato_entregas_logistica_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_entregas_logistica_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_entregas_logistica_ibfk_3` FOREIGN KEY (`veiculo_id`) REFERENCES `dim_veiculo` (`veiculo_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_entregas_logistica_ibfk_4` FOREIGN KEY (`motorista_id`) REFERENCES `dim_motorista` (`motorista_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

-- FATO_CONSUMO_TELECOM (Telecom - Enriquecido)
DROP TABLE IF EXISTS `fato_consumo_telecom`;
CREATE TABLE `fato_consumo_telecom` (
  `consumo_id` BIGINT NOT NULL AUTO_INCREMENT,
  `numero_consumo` VARCHAR(50) NOT NULL UNIQUE,
  `tempo_id` INT DEFAULT NULL,
  `cliente_id` INT DEFAULT NULL,
  `plano_id` INT DEFAULT NULL,
  `periodo_mes` INT DEFAULT NULL,
  `periodo_ano` INT DEFAULT NULL,
  `minutos_usados` INT DEFAULT NULL,
  `minutos_franquia` INT DEFAULT NULL,\n  `minutos_excedentes` INT DEFAULT '0',\n  `dados_consumidos_gb` DECIMAL(10,2) DEFAULT NULL,\n  `dados_franquia_gb` DECIMAL(10,2) DEFAULT NULL,\n  `dados_restantes_gb` DECIMAL(10,2) DEFAULT NULL,\n  `chamadas_entrada` INT DEFAULT NULL,\n  `chamadas_saida` INT DEFAULT NULL,\n  `chamadas_total` INT DEFAULT NULL,\n  `sms_enviados` INT DEFAULT NULL,\n  `sms_franquia` INT DEFAULT NULL,\n  `sms_excedentes` INT DEFAULT '0',\n  `chamadas_roaming` INT DEFAULT NULL,\n  `dados_roaming_gb` DECIMAL(10,2) DEFAULT NULL,\n  `excedentes_utilizados` DECIMAL(10,2) DEFAULT NULL,\n  `penalidade_excedente` DECIMAL(10,2) DEFAULT NULL,\n  `valor_base_plano` DECIMAL(10,2) DEFAULT NULL,\n  `valor_excedentes` DECIMAL(10,2) DEFAULT NULL,\n  `valor_roaming` DECIMAL(10,2) DEFAULT NULL,\n  `receita_mensal` DECIMAL(10,2) DEFAULT NULL,\n  `variacao_consumo` DECIMAL(5,2) DEFAULT NULL,\n  `propensao_churn_score` DECIMAL(3,2) DEFAULT NULL,\n  `volume_alto` TINYINT(1) DEFAULT '0',\n  `volume_baixo` TINYINT(1) DEFAULT '0',\n  `comportamento_incomum` TINYINT(1) DEFAULT '0',\n  `status_servico` VARCHAR(50) DEFAULT 'ATIVO',\n  `motivo_suspenso` VARCHAR(255) DEFAULT NULL,\n  `recomendacao_plano_alternativo` VARCHAR(100) DEFAULT NULL,\n  `observacoes` VARCHAR(500) DEFAULT NULL,\n  `data_criacao` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,\n  PRIMARY KEY (`consumo_id`),\n  UNIQUE KEY `uk_numero_consumo` (`numero_consumo`),\n  KEY `tempo_id_idx` (`tempo_id`),\n  KEY `cliente_id_idx` (`cliente_id`),\n  KEY `plano_id_idx` (`plano_id`),\n  KEY `idx_status_servico` (`status_servico`),\n  KEY `idx_churn_risk` (`propensao_churn_score`),\n  CONSTRAINT `fato_consumo_telecom_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_consumo_telecom_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,\n  CONSTRAINT `fato_consumo_telecom_ibfk_3` FOREIGN KEY (`plano_id`) REFERENCES `dim_plano_telecom` (`plano_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;

/*=====================================================
   VIEWS ANALÍTICAS
=====================================================*/

-- View: Resumo de Clientes com RFM e Churn
DROP VIEW IF EXISTS `vw_resumo_clientes`;
CREATE VIEW `vw_resumo_clientes` AS
SELECT 
  c.cliente_id,
  c.uuid_global,
  c.nome,
  c.genero,
  c.data_nascimento,
  c.idade,
  c.email,
  c.segmento_rfm,
  c.churn_risk_score,
  c.unidade_negocio,
  c.cliente_vip,
  c.lifetime_value,
  c.numero_transacoes,
  c.data_cadastro,
  COUNT(DISTINCT fv.venda_id) AS total_vendas_retail,
  COUNT(DISTINCT ftb.transacao_id) AS total_transacoes_bancarias,
  COUNT(DISTINCT fc.consulta_id) AS total_consultas_saude,
  COUNT(DISTINCT fi.inscricao_id) AS total_inscricoes_educacao,
  COUNT(DISTINCT fe.entrega_id) AS total_entregas_logistica,
  COUNT(DISTINCT ft.consumo_id) AS total_periodos_telecom
FROM dim_cliente c
LEFT JOIN fato_vendas fv ON c.cliente_id = fv.cliente_id
LEFT JOIN fato_transacoes_bancarias ftb ON c.cliente_id = ftb.cliente_id
LEFT JOIN fato_consultas_saude fc ON c.cliente_id = fc.cliente_id
LEFT JOIN fato_inscricoes_educacao fi ON c.cliente_id = fi.cliente_id
LEFT JOIN fato_entregas_logistica fe ON c.cliente_id = fe.cliente_id
LEFT JOIN fato_consumo_telecom ft ON c.cliente_id = ft.cliente_id
GROUP BY c.cliente_id;

-- View: Performance por Região
DROP VIEW IF EXISTS `vw_performance_regiao`;
CREATE VIEW `vw_performance_regiao` AS
SELECT 
  r.regiao_id,
  r.codigo_regiao,
  r.pais,
  r.provincia,
  r.municipio,
  r.macrorregiao,
  r.pib_regional,
  r.potencial_consumo,
  r.nivel_desenvolvimento,
  COUNT(DISTINCT l.loja_id) AS total_lojas,
  COUNT(DISTINCT l.nome_loja) AS total_gerentes,
  SUM(l.area_m2) AS area_total_m2,
  AVG(l.performance_score) AS performance_media_lojas,
  COUNT(DISTINCT fv.venda_id) AS total_vendas,
  SUM(fv.valor_liquido) AS receita_total,
  AVG(fv.valor_liquido) AS ticket_medio
FROM dim_regiao r
LEFT JOIN dim_loja l ON r.regiao_id = l.regiao_id
LEFT JOIN fato_vendas fv ON l.loja_id = fv.loja_id
GROUP BY r.regiao_id;

-- View: Análise de Fraude e Risco Bancário
DROP VIEW IF EXISTS `vw_analise_fraude`;
CREATE VIEW `vw_analise_fraude` AS
SELECT 
  c.cliente_id,
  c.uuid_global,
  c.nome,
  c.email,
  COUNT(ftb.transacao_id) AS total_transacoes,
  SUM(CASE WHEN ftb.eh_transacao_suspeita = 1 THEN 1 ELSE 0 END) AS transacoes_suspeitas,
  SUM(CASE WHEN ftb.fraude_confirmada = 1 THEN 1 ELSE 0 END) AS fraudes_confirmadas,
  AVG(ftb.risco_score) AS score_risco_medio,
  MAX(ftb.risco_score) AS score_risco_maximo,
  SUM(ftb.valor_transacao) AS valor_total_movimentado,
  COUNT(DISTINCT ftb.banco_destino) AS numero_bancos_destino,
  COUNT(DISTINCT CASE WHEN ftb.eh_transacao_internacional = 1 THEN ftb.transacao_id END) AS transacoes_internacionais
FROM dim_cliente c
LEFT JOIN fato_transacoes_bancarias ftb ON c.cliente_id = ftb.cliente_id
GROUP BY c.cliente_id;

-- View: Análise RFM Segmentado
DROP VIEW IF EXISTS `vw_analise_rfm`;
CREATE VIEW `vw_analise_rfm` AS
SELECT 
  c.segmento_rfm,
  COUNT(DISTINCT c.cliente_id) AS total_clientes,
  COUNT(DISTINCT CASE WHEN c.status_cliente = 'ATIVO' THEN c.cliente_id END) AS clientes_ativos,
  AVG(c.lifetime_value) AS lifetime_value_medio,
  AVG(c.churn_risk_score) AS risco_churn_medio,
  SUM(fv.valor_liquido) AS receita_total_retail,
  AVG(fv.valor_liquido) AS ticket_medio,
  COUNT(DISTINCT fv.venda_id) AS total_transacoes_retail,
  AVG(c.numero_transacoes) AS numero_transacoes_medio
FROM dim_cliente c
LEFT JOIN fato_vendas fv ON c.cliente_id = fv.cliente_id
GROUP BY c.segmento_rfm;

-- View: Saúde - Análise de Consultas e Médicos
DROP VIEW IF EXISTS `vw_analise_saude`;
CREATE VIEW `vw_analise_saude` AS
SELECT 
  m.medico_id,
  m.codigo_medico,
  m.nome AS medico_nome,
  m.especialidade,
  m.anos_experiencia,
  m.avaliacao_media,
  COUNT(fc.consulta_id) AS total_consultas,
  COUNT(DISTINCT fc.cliente_id) AS pacientes_unicos,
  AVG(fc.tempo_duracao_min) AS tempo_medio_consulta,
  AVG(fc.satisfacao_paciente) AS satisfacao_media,
  SUM(CASE WHEN fc.prescricao_emitida = 1 THEN 1 ELSE 0 END) AS prescricoes_emitidas,
  SUM(fc.valor_pago) AS receita_consultas
FROM dim_medico m
LEFT JOIN fato_consultas_saude fc ON m.medico_id = fc.medico_id
GROUP BY m.medico_id;

-- View: Educação - Análise de Cursos e Instrutores
DROP VIEW IF EXISTS `vw_analise_educacao`;
CREATE VIEW `vw_analise_educacao` AS
SELECT 
  c.curso_id,
  c.codigo_curso,
  c.nome_curso AS curso_nome,
  c.categoria,
  c.nivel_dificuldade,
  c.carga_horaria,
  i.instrutor_id,
  i.codigo_instrutor,
  i.nome AS instrutor_nome,
  i.nivel_academico,
  i.avaliacao_media AS avaliacao_instrutor,
  COUNT(fi.inscricao_id) AS total_inscricoes,
  COUNT(DISTINCT fi.cliente_id) AS alunos_unicos,
  SUM(CASE WHEN fi.concluido = 1 THEN 1 ELSE 0 END) AS alunos_conluidos,
  ROUND(100.0 * SUM(CASE WHEN fi.concluido = 1 THEN 1 ELSE 0 END) / COUNT(fi.inscricao_id), 2) AS taxa_conclusao_percentual,
  AVG(fi.avaliacao_curso) AS avaliacao_media_curso,
  SUM(fi.valor_pago) AS receita_curso
FROM dim_curso c
LEFT JOIN fato_inscricoes_educacao fi ON c.curso_id = fi.curso_id
LEFT JOIN dim_instrutor i ON fi.instrutor_id = i.instrutor_id
GROUP BY c.curso_id;

-- View: Logística - Análise de Entregas
DROP VIEW IF EXISTS `vw_analise_logistica`;
CREATE VIEW `vw_analise_logistica` AS
SELECT 
  m.motorista_id,
  m.codigo_motorista,
  m.nome AS motorista_nome,
  COUNT(DISTINCT fe.veiculo_id) AS total_veiculos_utilizados,
  COUNT(fe.entrega_id) AS total_entregas,
  AVG(fe.distancia_km) AS distancia_media_km,
  AVG(fe.tempo_real_min) AS tempo_medio_entrega_min,
  SUM(CASE WHEN fe.entrega_atrasada = 1 THEN 1 ELSE 0 END) AS entregas_atrasadas,
  ROUND(100.0 * SUM(CASE WHEN fe.entrega_atrasada = 1 THEN 1 ELSE 0 END) / COUNT(fe.entrega_id), 2) AS percentual_atrasos,
  COUNT(DISTINCT CASE WHEN fe.sla_status = 'OK' THEN fe.entrega_id END) AS entregas_dentro_sla,
  AVG(fe.combustivel_gasto_litros) AS consumo_combustivel_medio_litros,
  AVG(fe.avaliacao_motorista) AS avaliacao_media_motorista,
  AVG(fe.avaliacao_cliente) AS avaliacao_media_cliente,
  SUM(fe.custo_entrega) AS custo_total_entregas
FROM dim_motorista m
LEFT JOIN fato_entregas_logistica fe ON m.motorista_id = fe.motorista_id
GROUP BY m.motorista_id;

-- View: Telecom - Análise de Consumo e Churn
DROP VIEW IF EXISTS `vw_analise_telecom`;
CREATE VIEW `vw_analise_telecom` AS
SELECT 
  c.cliente_id,
  c.uuid_global,
  c.nome AS cliente_nome,
  p.plano_id,
  p.codigo_plano,
  p.nome_plano,
  p.categoria,
  p.preco,
  COUNT(ft.consumo_id) AS periodos_consumo,
  AVG(ft.minutos_usados) AS minutos_usados_medio,
  AVG(ft.dados_consumidos_gb) AS dados_consumidos_medio_gb,
  AVG(ft.chamadas_total) AS chamadas_media,
  SUM(CASE WHEN ft.volume_alto = 1 THEN 1 ELSE 0 END) AS periodos_alto_consumo,
  SUM(CASE WHEN ft.propensao_churn_score > 0.7 THEN 1 ELSE 0 END) AS periodos_alto_risco_churn,
  AVG(ft.propensao_churn_score) AS score_churn_medio,
  AVG(ft.receita_mensal) AS receita_media_mensal,
  SUM(ft.penalidade_excedente) AS penalidades_totais_excedente
FROM dim_cliente c
LEFT JOIN fato_consumo_telecom ft ON c.cliente_id = ft.cliente_id
LEFT JOIN dim_plano_telecom p ON ft.plano_id = p.plano_id
GROUP BY c.cliente_id;

SELECT '═══════════════════════════════════════════════════════════' AS status;
SELECT '✓ DATA WAREHOUSE ENRIQUECIDO CRIADO COM SUCESSO!' AS status;
SELECT '✓ Dimensões: 12 tabelas com 20-30 campos cada' AS status;
SELECT '✓ Fatos: 6 tabelas enriquecidas com métricas de negócio' AS status;
SELECT '✓ Views: 8 vistas analíticas prontas para BI' AS status;
SELECT '═══════════════════════════════════════════════════════════' AS status;
