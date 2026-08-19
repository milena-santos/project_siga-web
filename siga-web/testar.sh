set -euo pipefail

BASE="${BASE:-http://localhost:3000}"
ok=0
falha=0

checar() {
  local nome="$1"
  local esperado="$2"
  local metodo="$3"
  local caminho="$4"
  local corpo="${5:-}"

  local tmp
  tmp="$(mktemp)"
  local args=(-sS -o "$tmp" -w "%{http_code}" -X "$metodo" "$BASE$caminho")
  if [[ -n "$corpo" ]]; then
    args+=(-H "Content-Type: application/json" -d "$corpo")
  fi

  local status
  status="$(curl "${args[@]}")" || status="000"
  local corpo_resposta
  corpo_resposta="$(cat "$tmp")"
  rm -f "$tmp"

  echo "$nome"
  echo "  request  $metodo $BASE$caminho"
  if [[ -n "$corpo" ]]; then
    echo "  body     $corpo"
  fi
  echo "  esperado HTTP $esperado"
  echo "  veio     HTTP $status"
  if [[ -n "$corpo_resposta" ]]; then
    echo "  resposta"
    echo "$corpo_resposta" | sed 's/^/           /'
  else
    echo "  resposta (vazia)"
  fi

  if [[ "$status" == "$esperado" ]]; then
    echo "  resultado OK"
    ok=$((ok + 1))
  else
    echo "  resultado FALHA"
    falha=$((falha + 1))
  fi
  echo
}

if ! curl -sS -o /dev/null --connect-timeout 1 "$BASE/health"; then
  echo "O servidor não está em $BASE"
  echo "Em outro terminal: ruby siga_web.rb"
  exit 1
fi

ts="$(date +%s)"
mat1="$ts"
mat2="$((ts + 1))"
cod="$(printf '%06d' $((RANDOM % 900000 + 100000)))"

echo "SIGA-Web — bateria de testes"
echo "Servidor    $BASE"
echo "Alunos      $mat1  e  $mat2"
echo "Disciplina  $cod"
echo

checar "Listar rotas"              "200" GET  "/"
checar "Health check"              "200" GET  "/health"
checar "Rota inexistente"          "404" GET  "/naoexiste"
checar "POST com JSON inválido"    "400" POST "/alunos" '{quebrado'

checar "Cadastrar aluno Maria"     "201" POST "/alunos" \
  "{\"matricula\":\"$mat1\",\"nome\":\"Maria Silva\",\"curso\":\"Sistemas\",\"semestre_ingresso\":\"2026/1\"}"
checar "Cadastrar aluno João"      "201" POST "/alunos" \
  "{\"matricula\":\"$mat2\",\"nome\":\"Joao Lima\",\"curso\":\"Engenharia\",\"semestre_ingresso\":\"2025/2\"}"
checar "Aluno com matrícula duplicada" "409" POST "/alunos" \
  "{\"matricula\":\"$mat1\",\"nome\":\"Outra\",\"curso\":\"Sistemas\",\"semestre_ingresso\":\"2026/1\"}"
checar "Aluno com matrícula inválida"  "400" POST "/alunos" \
  "{\"matricula\":\"12\",\"nome\":\"X\",\"curso\":\"Y\",\"semestre_ingresso\":\"2026/1\"}"

checar "Listar alunos"             "200" GET  "/alunos"
checar "Buscar aluno por matrícula" "200" GET  "/alunos/$mat1"
checar "Buscar aluno inexistente"  "404" GET  "/alunos/0000000000"
checar "Relatório por curso"       "200" GET  "/alunos/relatorio"

checar "Cadastrar disciplina (1 vaga)" "201" POST "/disciplinas" \
  "{\"codigo\":\"$cod\",\"nome\":\"Circuitos\",\"vagas\":1}"
checar "Buscar disciplina por código"  "200" GET  "/disciplinas/$cod"

checar "Matricular Maria"          "201" POST "/matriculas" \
  "{\"matricula\":\"$mat1\",\"codigo\":\"$cod\"}"
checar "Matricular João (turma cheia)" "409" POST "/matriculas" \
  "{\"matricula\":\"$mat2\",\"codigo\":\"$cod\"}"
checar "Matricular aluno inexistente"  "404" POST "/matriculas" \
  "{\"matricula\":\"0000000000\",\"codigo\":\"$cod\"}"

echo "Passou: $ok"
echo "Falhou: $falha"
[[ "$falha" -eq 0 ]]
