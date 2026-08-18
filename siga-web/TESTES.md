# TESTES.md — SIGA-Web

Subir o servidor:

```bash
ruby siga_web.rb
```

Em outro terminal - ou envie a requisição utilizando qualquer ferramenta cliente de sua preferência:

## GET /

```bash
curl -i http://localhost:3000/
```

## GET /health

```bash
curl -i http://localhost:3000/health
```

## GET /alunos e GET /disciplinas

```bash
curl -i http://localhost:3000/alunos
curl -i http://localhost:3000/disciplinas
```

## GET inexistente (404)

```bash
curl -i http://localhost:3000/naoexiste
```

## JSON inválido (400)

```bash
curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{quebrado'
```

## POST /alunos (201)

Matrícula com 10 dígitos:

```bash
curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184321","nome":"Maria Silva","curso":"Sistemas","semestre_ingresso":"2026/1"}'

curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184322","nome":"Joao Lima","curso":"Engenharia","semestre_ingresso":"2025/2"}'
```

Duplicada → 409; inválida → 400:

```bash
curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184321","nome":"Outra","curso":"Sistemas","semestre_ingresso":"2026/1"}'

curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{"matricula":"12","nome":"X","curso":"Y","semestre_ingresso":"2026/1"}'
```

## Busca por matrícula

```bash
curl -i http://localhost:3000/alunos/2026184321
```

Deve responder 200 se o aluno existir.

## POST /disciplinas

```bash
curl -i -X POST http://localhost:3000/disciplinas \
  -H "Content-Type: application/json" \
  -d '{"codigo":"888888","nome":"Circuitos","vagas":1}'

curl -i http://localhost:3000/disciplinas/888888
```

## Relatório

```bash
curl -i http://localhost:3000/alunos/relatorio
```

## POST /matriculas

```bash
curl -i -X POST http://localhost:3000/matriculas \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184321","codigo":"888888"}'
```

Segunda matrícula na mesma disciplina (1 vaga) → 409:

```bash
curl -i -X POST http://localhost:3000/matriculas \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184322","codigo":"888888"}'
```

Aluno inexistente → 404:

```bash
curl -i -X POST http://localhost:3000/matriculas \
  -H "Content-Type: application/json" \
  -d '{"matricula":"0000000000","codigo":"888888"}'
```

## Persistência (fluxo do enunciado)

1. Cadastrar aluno e disciplina (comandos acima).
2. Parar o servidor (Ctrl+C).
3. `ruby siga_web.rb` de novo.
4. `curl -i http://localhost:3000/alunos` e `curl -i http://localhost:3000/disciplinas`

Alunos, disciplinas e códigos de matrícula devem continuar iguais.