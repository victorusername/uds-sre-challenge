#Diagnóstico de Incidente (RCA)#

#Timeline do Incidente#

10:14 - Início da instabilidade. Logs mostram saturação de conexões no banco de dados com erro de HikariPool-1 - Connection is not available.
10:15 - Alarme RDS-HighConnections disparado (batendo 390 de 400 conexões). A latência de escrita subiu para 35ms, cerca de 7 vezes acima do esperado.
10:15:05 - A aplicação registrou erro de java.lang.OutOfMemoryError e o Kubernetes matou o pod com status OOMKilled (Exit Code 137).
10:16 - O pod entrou em CrashLoopBackOff (Restart Count: 3) já que o gargalo no RDS persistia.

#Hipóteses e Evidências#

Hipótese 1 - Gargalo no RDS:
Ocupação de 390 conexões e latência de leitura em 28ms (baseline é 4ms). - Confirmado

Hipótese 2 - Memória insuficiente:
Erro de Heap Space e limite de 256Mi atingido conforme o kubectl describe. - Confirmado

Hipótese 3 - Falta de Nodes:
Snapshot de métricas mostrava zero pods em Pending, confirmando que havia espaço no cluster. - Errado

Causa Raiz:
A falha foi provocada por uma exaustão de conexões no RDS, o que gerou um efeito de retenção de requisições. Com o banco travado, a aplicação não conseguiu liberar as threads de requisição, acumulando objetos no Heap até estourar o limite de 256Mi do container, resultando no OOMKilled.

#Plano de Ação:#

Mitigação (Curto Prazo):

Ajustei do limite de memória para 512Mi no deployment.yaml para estabilizar o ambiente.
Limpeza de processos/conexões ociosas e análise de Scale-up vertical temporário no RDS.

Correção Definitiva (Médio/Longo Prazo):

AWS RDS Proxy: Implementar para gerenciar o pool de conexões e evitar que o app esgote o banco diretamente.

Ajuste de Probes: Configurar readinessProbe para que o pod pare de receber tráfego se a conexão com o banco cair.

Karpenter: Substituir o Cluster Autoscaler para agilizar o provisionamento de novos nós durante picos repentinos.

Obs:
Talvez você pense por que eu foquei tanto em banco sendo que o erro foi de memória. Eu encontrei pelo OOMKilled. O banco lento "segurou" as requisições, o que fez o uso de memória subir até o limite. Sem resolver o banco, fazer resizing apenas vai adiar a queda.

#Observabilidade: 
- Alertas de criticidade para RDS (>85%) implementados em prometheus_alerts.rules.yml
- Consultas LogQL focadas em erros de Heap Space e status HTTP adicionadas em loki_queries.md

#Kubernetes:
- Adicionadas readinessProbes e livenessProbes para evitar erros 5xx e garantir auto-recuperação
- HPA configurado para escalar por CPU (70%) e Memória (80%). A métrica de memória é vital para detectar represamento de threads em Java antes da exaustão de CPU
- Capacity Planning: Sugiro revisão trimestral de quotas baseada em picos históricos para evitar saturação de recursos.

#Terraform:
- S3 implementado com versionamento, criptografia e Public Access Block
- Lifecycle policy de 30 dias protegendo o prefixo releases/

Comandos de Validação: A integridade do código foi validada através dos comandos:

terraform fmt
terraform validate

conforme exigido.

#AWS SSM:
- Uso de Maintenance Windows e Patch Baselines em ssm_patch_and_restart.yaml
- Segurança: Aplicação em massa utilizando tags, janelas de manutenção e estratégia de Canary para validar patches em pequenos grupos

Docker/Containerização:

Segurança: Rodando como usuário non-root (appuser). 
Eficiência: Base python:3.9-slim. Tamanho da imagem: ~125MB
Configuração: Porta configurável via env PORT (default 8080)
Shutdown: Log de encerramento implementado para SIGTERM/SIGINT (limite 10s)
Validação: Executar docker compose up --build -d na pasta docker/

Como executar:
# Acessar a pasta docker/
docker compose up --build -d

# Validar Healthcheck
curl http://localhost:8080/health

# Validar Info e Versão
curl http://localhost:8080/info

# Validar que NÃO roda como root
docker exec regdrive-docker-app id

CI/CD:

Validate/Plan: Verificação estática e plano do Terraform
Apply: Execução manual para segurança da infraestrutura
Build Docker: Geração da imagem do app
Security Scan: Integração com Trivy para escanear vulnerabilidades na imagem gerada, gerando um relatório de artefatos
