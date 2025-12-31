-- =====================================================
-- VALIDACAO SIMPLIFICADA - ALCADA DW
-- =====================================================

-- 1. CONTAGEM TOTAL DE REGISTROS
SELECT '=== RESUMO GERAL ===' as secao;
SELECT 
  'TOTAL GERAL' as tipo,
  (SELECT COUNT(*) FROM dim_tempo) +
  (SELECT COUNT(*) FROM dim_cliente) +
  (SELECT COUNT(*) FROM dim_produto) +
  (SELECT COUNT(*) FROM dim_loja) +
  (SELECT COUNT(*) FROM dim_regiao) +
  (SELECT COUNT(*) FROM dim_medico) +
  (SELECT COUNT(*) FROM dim_instrutor) +
  (SELECT COUNT(*) FROM dim_curso) +
  (SELECT COUNT(*) FROM dim_motorista) +
  (SELECT COUNT(*) FROM dim_veiculo) +
  (SELECT COUNT(*) FROM dim_conta_bancaria) +
  (SELECT COUNT(*) FROM dim_plano_telecom) +
  (SELECT COUNT(*) FROM fato_vendas) +
  (SELECT COUNT(*) FROM fato_transacoes_bancarias) +
  (SELECT COUNT(*) FROM fato_consultas_saude) +
  (SELECT COUNT(*) FROM fato_inscricoes_educacao) +
  (SELECT COUNT(*) FROM fato_entregas_logistica) +
  (SELECT COUNT(*) FROM fato_consumo_telecom) as total;

-- 3. VALIDAR DADOS NULOS CRÍTICOS
SELECT '=== VALIDACAO DE NULOS ===' as secao;
