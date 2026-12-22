#!/usr/bin/env bash
# Checa disponibilidade dos enderecos publicos da M.Lima e abre/fecha issue sozinho.
# So mexe no proprio repo: cria/comenta/fecha issue e grava linha no status.csv.
set -uo pipefail

URLS=(
  "https://v2.mlimacontrol.com"
  "https://infra.mlimacontrol.com"
  "https://m.mlimacontrol.com"
  "https://mlimabiogas.com.br"
  "https://loja.mlimabiogas.com.br"
)

CSV="status.csv"
TS="$(date -u +"%Y-%m-%dT%H:%M:%SZ")"

if [ ! -f "$CSV" ]; then
  echo "timestamp,url,http_code,resultado" > "$CSV"
fi

for url in "${URLS[@]}"; do
  http_code="$(curl -sS -o /dev/null -w '%{http_code}' --max-time 20 "$url" 2>/dev/null)"
  if [ -z "$http_code" ]; then
    http_code="000"
  fi

  # 401/403 contam como "no ar" (e autenticacao, nao queda) - mesmo criterio do mlima-vigia
  case "$http_code" in
    200|201|204|301|302|401|403) resultado="ok" ;;
    *) resultado="falha" ;;
  esac

  # ultimo resultado conhecido desta url ANTES da linha de agora
  anterior="$(grep ",${url}," "$CSV" | tail -n 1 | cut -d, -f4)"

  echo "${TS},${url},${http_code},${resultado}" >> "$CSV"

  titulo="Fora do ar: ${url}"
  titulo_escapado="$(printf '%s' "$titulo" | sed 's/\\/\\\\/g; s/"/\\"/g')"
  issue_aberta="$(gh issue list --repo "$GITHUB_REPOSITORY" --state open --json number,title \
    --jq ".[] | select(.title==\"${titulo_escapado}\") | .number" | head -n1)"

  if [ "$resultado" = "falha" ] && [ "$anterior" = "falha" ]; then
    if [ -z "$issue_aberta" ]; then
      gh issue create --repo "$GITHUB_REPOSITORY" \
        --title "$titulo" \
        --body "Duas checagens seguidas (intervalo de ~30 min) falharam.
Ultimo codigo HTTP: ${http_code}
Horario (UTC): ${TS}

Esta issue fecha sozinha quando o endereco voltar a responder OK."
      echo "aviso: issue criada para ${url}"
    else
      gh issue comment "$issue_aberta" --repo "$GITHUB_REPOSITORY" \
        --body "Continua fora do ar. Codigo HTTP: ${http_code}. Horario (UTC): ${TS}."
    fi
  elif [ "$resultado" = "ok" ] && [ -n "$issue_aberta" ]; then
    gh issue comment "$issue_aberta" --repo "$GITHUB_REPOSITORY" \
      --body "Voltou ao ar. Codigo HTTP: ${http_code}. Horario (UTC): ${TS}."
    gh issue close "$issue_aberta" --repo "$GITHUB_REPOSITORY"
    echo "aviso: issue fechada para ${url}"
  fi

  echo "${url} -> ${http_code} (${resultado})"
done
