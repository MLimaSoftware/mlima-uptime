# mlima-uptime

Monitor de disponibilidade, de graca, rodando no GitHub Actions da conta `MLimaSoftware`.

Repositorio publico de proposito: Actions e gratis e ilimitado em repo publico (em repo
privado ha cota mensal de minutos). Aqui so ha enderecos publicos (sem token, sem IP de
tailnet, sem dado de cliente), entao nao ha risco em deixar aberto.

## O que ele faz

A cada 30 minutos (e tambem sob demanda, aba Actions > Uptime M.Lima > Run workflow), o
workflow `.github/workflows/uptime.yml` faz um `curl` com timeout de 20s nestes enderecos:

- https://v2.mlimacontrol.com
- https://infra.mlimacontrol.com
- https://m.mlimacontrol.com
- https://mlimabiogas.com.br
- https://loja.mlimabiogas.com.br

Codigo HTTP 2xx/3xx conta como "no ar". 401/403 tambem contam como "no ar" (e
autenticacao pedida pelo site, nao queda). Qualquer outra coisa (timeout, erro de
conexao, 5xx) conta como falha.

Se um endereco falhar duas checagens seguidas (~30 min de intervalo), o workflow abre
uma issue neste repo (o GitHub avisa por e-mail o dono da conta). Quando o endereco volta
a responder OK, a mesma issue recebe um comentario e e fechada sozinha.

O historico de cada checagem fica em [`status.csv`](status.csv), commitado pelo proprio
workflow a cada execucao.

## Custo

Zero. Repo publico nao gasta minuto de Actions (cota e ilimitada). Cada execucao leva
poucos segundos.

## Como desfazer

- Desligar sem apagar nada: Settings > Actions > Disable actions, ou comentar a linha
  `schedule:` do workflow.
- Apagar tudo: `gh repo delete MLimaSoftware/mlima-uptime --yes`.
