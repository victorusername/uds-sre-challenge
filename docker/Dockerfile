# Usei a versão 'slim' por ser menor e ter menos vulnerabilidades
FROM python:3.9-slim

# Definindo diretório de trabalho
WORKDIR /app

# Copiando apenas o arquivo de dependências primeiro (otimização de cache)
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copiando o código do app
COPY app.py .

# Requisito Segurança: Rodar como usuário não-root (appuser)
RUN useradd -m appuser
USER appuser

# Requisito: Porta configurável
EXPOSE 8080

# Requisito: Healthcheck para o Docker monitorar o status do app
HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
  CMD curl -f http://localhost:8080/health || exit 1

ENTRYPOINT ["python", "app.py"]