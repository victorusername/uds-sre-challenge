# Incidente simulado - Regdrive API (EKS)

Data/hora (BRT): 16/12/2025 10:15 - 10:15
Severidade: SEV-2 (degradacao perceptivel para usuarios)
Impacto observado:
- Aumento de erros HTTP 5xx na API publica.
- Lentidao (p95 acima do esperado) e timeouts intermitentes.
- Aumento de reinicios de pods do servico `regdrive-api`.

Contexto:
- Ambiente: AWS / EKS (cluster `rgd-prod-eks` - simulado).
- Observabilidade: Grafana (Prometheus + Loki) e CloudWatch.
- Banco de dados: RDS PostgreSQL (simulado).
- Deploy via GitLab CI/CD.

Objetivo do exercicio:
Com base nos anexos desta pasta, elaborar:
1) Uma analise de causa raiz (RCA) com evidencias.
2) Um plano de mitigacao imediata (0-2h) e correcoes definitivas (ate 7 dias).
3) Alertas/regras de observabilidade para evitar recorrencia.
