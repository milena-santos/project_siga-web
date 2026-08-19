# SIGA-Web

Servidor HTTP de gestão acadêmica em Ruby, sem qualquer framework, já que o seu objetivo é o aprendizado da linguagem em questão. Dito isso, a aplicação gerencia alunos, disciplinas e matrículas via `TCPServer` na porta 3000.

## Requisitos

- Ruby 3.x (`ruby --version`)

## Como rodar

Na pasta do projeto:

```bash
ruby siga_web.rb
```

O processo fica escutando `http://localhost:3000`. Pare com `Ctrl+C`.

## Como testar

Com o servidor no ar, em outro terminal:

```bash
chmod +x testar.sh
./testar.sh
```

O script cobre GET, POST, 400, 404 e 409. Matrícula e código são gerados na hora para poder rodar de novo.

## Rotas

| Método | Caminho | Resposta |
|--------|---------|----------|
| GET | `/` | Texto com as rotas |
| GET | `/health` | `{"status":"OK"}` |
| GET | `/alunos` | Lista em JSON |
| GET | `/alunos/<matricula>` | Um aluno (matrícula com 10 dígitos) |
| GET | `/alunos/relatorio` | Contagem de alunos por curso |
| GET | `/disciplinas` | Lista em JSON |
| GET | `/disciplinas/<codigo>` | Uma disciplina (código com 6 dígitos) |
| POST | `/alunos` | Cadastra aluno (`201`) |
| POST | `/disciplinas` | Cadastra disciplina (`201`) |
| POST | `/matriculas` | Matricula aluno em disciplina (`201`) |

## Exemplos com curl

```bash
curl -i http://localhost:3000/
curl -i http://localhost:3000/health
curl -i http://localhost:3000/alunos
```

Cadastrar aluno (matrícula com **10 dígitos**):

```bash
curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184321","nome":"Maria Silva","curso":"Sistemas","semestre_ingresso":"2026/1"}'
```

Cadastrar disciplina e matricular:

```bash
curl -i -X POST http://localhost:3000/disciplinas \
  -H "Content-Type: application/json" \
  -d '{"codigo":"888888","nome":"Circuitos","vagas":40}'

curl -i -X POST http://localhost:3000/matriculas \
  -H "Content-Type: application/json" \
  -d '{"matricula":"2026184321","codigo":"888888"}'
```

Busca e relatório:

```bash
curl -i http://localhost:3000/alunos/2026184321
curl -i http://localhost:3000/alunos/relatorio
```

JSON quebrado deve responder `400` **sem** derrubar o servidor:

```bash
curl -i -X POST http://localhost:3000/alunos \
  -H "Content-Type: application/json" \
  -d '{quebrado'
```

Persistência: cadastre, dê `Ctrl+C`, rode `ruby siga_web.rb` de novo. `GET /alunos` e `GET /disciplinas` devem manter os dados (`dados.json`).

## Estrutura

```text
siga_web.rb              # TCPServer e o loop
app/
  http/                  # request, response, rotas
  models/                # Aluno, Disciplina
  cadastros/             # regras de cadastro e matrícula
  persistencia.rb        # leitura/gravação do JSON
  utils/                 # validações e exceções
dados.json               # gerado em runtime (não versionado)
```
