# Loki - consultas sugeridas (complete/ajuste)

1) Erros 5xx por rota:
   {app="regdrive-api"} | json | status >= 500 | line_format "{{.method}} {{.path}} - {{.status}}"

2) Timeouts de banco (Hikari):
   {app="regdrive-api"} |= "HikariPool" |~ "Connection is not available|timeout"

3) OOM / heap:
   {app="regdrive-api"} |~ "java.lang.OutOfMemoryError|OOMKilled|Exit Code 137"