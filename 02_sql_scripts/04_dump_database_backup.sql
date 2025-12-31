CREATE DATABASE  IF NOT EXISTS `alcada_dw` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `alcada_dw`;
-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: alcada_dw
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `dim_cliente`
--

DROP TABLE IF EXISTS `dim_cliente`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_cliente` (
  `cliente_id` int NOT NULL AUTO_INCREMENT,
  `uuid_global` varchar(100) NOT NULL,
  `nome` varchar(150) DEFAULT NULL,
  `genero` varchar(20) DEFAULT NULL,
  `data_nascimento` date DEFAULT NULL,
  `telefone` varchar(50) DEFAULT NULL,
  `email` varchar(150) DEFAULT NULL,
  `tipo_cliente` varchar(50) DEFAULT NULL,
  `origem_sources` json DEFAULT NULL,
  `rfm_recencia` int DEFAULT NULL,
  `rfm_frequencia` int DEFAULT NULL,
  `rfm_monetario` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`cliente_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_cliente`
--

LOCK TABLES `dim_cliente` WRITE;
/*!40000 ALTER TABLE `dim_cliente` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_cliente` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_conta_bancaria`
--

DROP TABLE IF EXISTS `dim_conta_bancaria`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_conta_bancaria` (
  `conta_id` int NOT NULL AUTO_INCREMENT,
  `numero_conta` varchar(50) DEFAULT NULL,
  `tipo_conta` varchar(50) DEFAULT NULL,
  `agencia` varchar(100) DEFAULT NULL,
  `saldo_inicial` decimal(15,2) DEFAULT NULL,
  PRIMARY KEY (`conta_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_conta_bancaria`
--

LOCK TABLES `dim_conta_bancaria` WRITE;
/*!40000 ALTER TABLE `dim_conta_bancaria` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_conta_bancaria` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_curso`
--

DROP TABLE IF EXISTS `dim_curso`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_curso` (
  `curso_id` int NOT NULL AUTO_INCREMENT,
  `nome_curso` varchar(150) DEFAULT NULL,
  `categoria` varchar(100) DEFAULT NULL,
  `carga_horaria` int DEFAULT NULL,
  `preco` decimal(10,2) DEFAULT NULL,
  `regiao_id` int DEFAULT NULL,
  PRIMARY KEY (`curso_id`),
  KEY `idx_dim_curso_regiao` (`regiao_id`),
  CONSTRAINT `fk_dim_curso_regiao` FOREIGN KEY (`regiao_id`) REFERENCES `dim_regiao` (`regiao_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_character_set */;

--
-- Dumping data for table `dim_curso`
--

LOCK TABLES `dim_curso` WRITE;
/*!40000 ALTER TABLE `dim_curso` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_curso` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_instrutor`
--

DROP TABLE IF EXISTS `dim_instrutor`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_instrutor` (
  `instrutor_id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) DEFAULT NULL,
  `area_formacao` varchar(100) DEFAULT NULL,
  `certificacao` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`instrutor_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_instrutor`
--

LOCK TABLES `dim_instrutor` WRITE;
/*!40000 ALTER TABLE `dim_instrutor` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_instrutor` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_loja`
--

DROP TABLE IF EXISTS `dim_loja`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_loja` (
  `loja_id` int NOT NULL AUTO_INCREMENT,
  `nome_loja` varchar(100) DEFAULT NULL,
  `codigo_loja` varchar(100) DEFAULT NULL,
  `latitude` decimal(10,6) DEFAULT NULL,
  `longitude` decimal(10,6) DEFAULT NULL,
  `regiao_id` int DEFAULT NULL,
  PRIMARY KEY (`loja_id`),
  KEY `idx_dim_loja_regiao` (`regiao_id`),
  CONSTRAINT `fk_dim_loja_regiao` FOREIGN KEY (`regiao_id`) REFERENCES `dim_regiao` (`regiao_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_loja`
--

LOCK TABLES `dim_loja` WRITE;
/*!40000 ALTER TABLE `dim_loja` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_loja` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_medico`
--

DROP TABLE IF EXISTS `dim_medico`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_medico` (
  `medico_id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) DEFAULT NULL,
  `especialidade` varchar(100) DEFAULT NULL,
  `numero_de_ordem` varchar(50) DEFAULT NULL,
  `unidade` varchar(100) DEFAULT NULL,
  `regiao_id` int DEFAULT NULL,
  PRIMARY KEY (`medico_id`),
  KEY `idx_dim_medico_regiao` (`regiao_id`),
  CONSTRAINT `fk_dim_medico_regiao` FOREIGN KEY (`regiao_id`) REFERENCES `dim_regiao` (`regiao_id`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_medico`
--

LOCK TABLES `dim_medico` WRITE;
/*!40000 ALTER TABLE `dim_medico` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_medico` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_motorista`
--

DROP TABLE IF EXISTS `dim_motorista`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_motorista` (
  `motorista_id` int NOT NULL AUTO_INCREMENT,
  `nome` varchar(150) DEFAULT NULL,
  `categoria_carta` varchar(50) DEFAULT NULL,
  `experiencia_anos` int DEFAULT NULL,
  PRIMARY KEY (`motorista_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_motorista`
--

LOCK TABLES `dim_motorista` WRITE;
/*!40000 ALTER TABLE `dim_motorista` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_motorista` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_plano_telecom`
--

DROP TABLE IF EXISTS `dim_plano_telecom`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_plano_telecom` (
  `plano_id` int NOT NULL AUTO_INCREMENT,
  `nome_plano` varchar(100) DEFAULT NULL,
  `tipo` varchar(50) DEFAULT NULL,
  `franquia_internet_gb` int DEFAULT NULL,
  `minutos_incluidos` int DEFAULT NULL,
  `preco` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`plano_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_plano_telecom`
--

LOCK TABLES `dim_plano_telecom` WRITE;
/*!40000 ALTER TABLE `dim_plano_telecom` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_plano_telecom` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_produto`
--

DROP TABLE IF EXISTS `dim_produto`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_produto` (
  `produto_id` int NOT NULL AUTO_INCREMENT,
  `codigo_produto` varchar(50) DEFAULT NULL,
  `nome_produto` varchar(150) DEFAULT NULL,
  `categoria` varchar(100) DEFAULT NULL,
  `subcategoria` varchar(100) DEFAULT NULL,
  `marca` varchar(100) DEFAULT NULL,
  `preco_unitario` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`produto_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_produto`
--

LOCK TABLES `dim_produto` WRITE;
/*!40000 ALTER TABLE `dim_produto` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_produto` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_regiao`
--

DROP TABLE IF EXISTS `dim_regiao`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_regiao` (
  `regiao_id` int NOT NULL AUTO_INCREMENT,
  `pais` varchar(50) DEFAULT NULL,
  `provincia` varchar(50) DEFAULT NULL,
  `municipio` varchar(50) DEFAULT NULL,
  `zona` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`regiao_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_regiao`
--

LOCK TABLES `dim_regiao` WRITE;
/*!40000 ALTER TABLE `dim_regiao` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_regiao` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_tempo`
--

DROP TABLE IF EXISTS `dim_tempo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_tempo` (
  `tempo_id` int NOT NULL AUTO_INCREMENT,
  `data` date NOT NULL,
  `ano` int DEFAULT NULL,
  `trimestre` int DEFAULT NULL,
  `mes` int DEFAULT NULL,
  `nome_mes` varchar(20) DEFAULT NULL,
  `dia` int DEFAULT NULL,
  `dia_semana` varchar(20) DEFAULT NULL,
  `semana_ano` int DEFAULT NULL,
  `feriado` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`tempo_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_tempo`
--

LOCK TABLES `dim_tempo` WRITE;
/*!40000 ALTER TABLE `dim_tempo` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_tempo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dim_veiculo`
--

DROP TABLE IF EXISTS `dim_veiculo`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `dim_veiculo` (
  `veiculo_id` int NOT NULL AUTO_INCREMENT,
  `matricula` varchar(50) DEFAULT NULL,
  `modelo` varchar(100) DEFAULT NULL,
  `tipo` varchar(50) DEFAULT NULL,
  `ano` int DEFAULT NULL,
  PRIMARY KEY (`veiculo_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dim_veiculo`
--

LOCK TABLES `dim_veiculo` WRITE;
/*!40000 ALTER TABLE `dim_veiculo` DISABLE KEYS */;
/*!40000 ALTER TABLE `dim_veiculo` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fato_consultas_saude`
--

DROP TABLE IF EXISTS `fato_consultas_saude`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fato_consultas_saude` (
  `consulta_id` bigint NOT NULL AUTO_INCREMENT,
  `tempo_id` int DEFAULT NULL,
  `cliente_id` int DEFAULT NULL,
  `medico_id` int DEFAULT NULL,
  `tipo_consulta` varchar(100) DEFAULT NULL,
  `tempo_espera_min` int DEFAULT NULL,
  `custo` decimal(10,2) DEFAULT NULL,
  `reincidente` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`consulta_id`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `medico_id_idx` (`medico_id`),
  CONSTRAINT `cliente_id` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `medico_id` FOREIGN KEY (`medico_id`) REFERENCES `dim_medico` (`medico_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `tempo_id` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fato_consultas_saude`
--

LOCK TABLES `fato_consultas_saude` WRITE;
/*!40000 ALTER TABLE `fato_consultas_saude` DISABLE KEYS */;
/*!40000 ALTER TABLE `fato_consultas_saude` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fato_consumo_telecom`
--

DROP TABLE IF EXISTS `fato_consumo_telecom`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fato_consumo_telecom` (
  `consumo_id` bigint NOT NULL AUTO_INCREMENT,
  `tempo_id` int DEFAULT NULL,
  `cliente_id` int DEFAULT NULL,
  `plano_id` int DEFAULT NULL,
  `minutos_usados` int DEFAULT NULL,
  `dados_consumidos_gb` decimal(10,2) DEFAULT NULL,
  `chamadas` int DEFAULT NULL,
  `churn_probabilidades` decimal(5,2) DEFAULT NULL,
  `receita_mensal` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`consumo_id`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `plano_id_idx` (`plano_id`),
  CONSTRAINT `fato_consumo_telecom_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_consumo_telecom_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `plano_id` FOREIGN KEY (`plano_id`) REFERENCES `dim_plano_telecom` (`plano_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fato_consumo_telecom`
--

LOCK TABLES `fato_consumo_telecom` WRITE;
/*!40000 ALTER TABLE `fato_consumo_telecom` DISABLE KEYS */;
/*!40000 ALTER TABLE `fato_consumo_telecom` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fato_entregas_logistica`
--

DROP TABLE IF EXISTS `fato_entregas_logistica`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fato_entregas_logistica` (
  `entrega_id` bigint NOT NULL AUTO_INCREMENT,
  `tempo_id` int DEFAULT NULL,
  `cliente_id` int DEFAULT NULL,
  `veiculo_id` int DEFAULT NULL,
  `motorista_id` int DEFAULT NULL,
  `distancia_km` decimal(10,2) DEFAULT NULL,
  `tempo_previsto_min` int DEFAULT NULL,
  `tempo_real_min` int DEFAULT NULL,
  `atrasado` tinyint(1) DEFAULT '0',
  `custo` decimal(10,2) DEFAULT NULL,
  PRIMARY KEY (`entrega_id`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `veiculo_id_idx` (`veiculo_id`),
  KEY `motorista_id_idx` (`motorista_id`),
  CONSTRAINT `fato_entregas_logistica_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_entregas_logistica_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `motorista_id` FOREIGN KEY (`motorista_id`) REFERENCES `dim_motorista` (`motorista_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `veiculo_id` FOREIGN KEY (`veiculo_id`) REFERENCES `dim_veiculo` (`veiculo_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fato_entregas_logistica`
--

LOCK TABLES `fato_entregas_logistica` WRITE;
/*!40000 ALTER TABLE `fato_entregas_logistica` DISABLE KEYS */;
/*!40000 ALTER TABLE `fato_entregas_logistica` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fato_inscricoes_educacao`
--

DROP TABLE IF EXISTS `fato_inscricoes_educacao`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fato_inscricoes_educacao` (
  `inscricao_id` bigint NOT NULL AUTO_INCREMENT,
  `tempo_id` int DEFAULT NULL,
  `cliente_id` int DEFAULT NULL,
  `curso_id` int DEFAULT NULL,
  `instrutor_id` int DEFAULT NULL,
  `valor_pago` decimal(10,2) DEFAULT NULL,
  `concluido` tinyint(1) DEFAULT '0',
  `nota_final` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`inscricao_id`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `curso_id_idx` (`curso_id`),
  KEY `instrutor_id_idx` (`instrutor_id`),
  CONSTRAINT `curso_id` FOREIGN KEY (`curso_id`) REFERENCES `dim_curso` (`curso_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_inscricoes_educacao_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_inscricoes_educacao_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `instrutor_id` FOREIGN KEY (`instrutor_id`) REFERENCES `dim_instrutor` (`instrutor_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fato_inscricoes_educacao`
--

LOCK TABLES `fato_inscricoes_educacao` WRITE;
/*!40000 ALTER TABLE `fato_inscricoes_educacao` DISABLE KEYS */;
/*!40000 ALTER TABLE `fato_inscricoes_educacao` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fato_transacoes_bancarias`
--

DROP TABLE IF EXISTS `fato_transacoes_bancarias`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fato_transacoes_bancarias` (
  `transacoes_id` bigint NOT NULL AUTO_INCREMENT,
  `tempo_id` int DEFAULT NULL,
  `cliente_id` int DEFAULT NULL,
  `conta_id` int DEFAULT NULL,
  `tipo_transacao` varchar(50) DEFAULT NULL,
  `valor` decimal(15,2) DEFAULT NULL,
  `saldo_apos` decimal(15,2) DEFAULT NULL,
  `risco_score` int DEFAULT NULL,
  `suspeita` tinyint(1) DEFAULT '0',
  PRIMARY KEY (`transacoes_id`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `conta_id_idx` (`conta_id`),
  CONSTRAINT `conta_id` FOREIGN KEY (`conta_id`) REFERENCES `dim_conta_bancaria` (`conta_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_transacoes_bancarias_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_transacoes_bancarias_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fato_transacoes_bancarias`
--

LOCK TABLES `fato_transacoes_bancarias` WRITE;
/*!40000 ALTER TABLE `fato_transacoes_bancarias` DISABLE KEYS */;
/*!40000 ALTER TABLE `fato_transacoes_bancarias` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `fato_vendas`
--

DROP TABLE IF EXISTS `fato_vendas`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `fato_vendas` (
  `venda_id` bigint NOT NULL AUTO_INCREMENT,
  `tempo_id` int DEFAULT NULL,
  `cliente_id` int DEFAULT NULL,
  `produto_id` int DEFAULT NULL,
  `loja_id` int DEFAULT NULL,
  `quantidade` int DEFAULT NULL,
  `preco_total` decimal(12,2) DEFAULT NULL,
  `margem` decimal(12,2) DEFAULT NULL,
  PRIMARY KEY (`venda_id`),
  KEY `tempo_id_idx` (`tempo_id`),
  KEY `cliente_id_idx` (`cliente_id`),
  KEY `produto_id_idx` (`produto_id`),
  KEY `loja_id_idx` (`loja_id`),
  CONSTRAINT `fato_vendas_ibfk_1` FOREIGN KEY (`tempo_id`) REFERENCES `dim_tempo` (`tempo_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fato_vendas_ibfk_2` FOREIGN KEY (`cliente_id`) REFERENCES `dim_cliente` (`cliente_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `loja_id` FOREIGN KEY (`loja_id`) REFERENCES `dim_loja` (`loja_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `produto_id` FOREIGN KEY (`produto_id`) REFERENCES `dim_produto` (`produto_id`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `fato_vendas`
--

LOCK TABLES `fato_vendas` WRITE;
/*!40000 ALTER TABLE `fato_vendas` DISABLE KEYS */;
/*!40000 ALTER TABLE `fato_vendas` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-12-11  8:43:16
