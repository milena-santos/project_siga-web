require "socket"
require "json"
require_relative "alunos"
require_relative "disciplinas"
require_relative "persistencia"
require_relative "matriculas"
require_relative "erros"

ROTAS = "SIGA-Web — rotas disponíveis:\n" \
        "GET /\n" \
        "GET /health\n" \
        "GET /alunos\n" \
        "GET /disciplinas\n" \
        "GET /alunos/<matricula>\n" \
        "GET /disciplinas/<codigo>\n" \
        "GET /alunos/relatorio\n" \
        "POST /alunos\n" \
        "POST /disciplinas\n" \
        "POST /matriculas\n"

def responder(cliente, corpo, status: "200 OK", tipo: "application/json")
  cliente.print "HTTP/1.1 #{status}\r\n"
  cliente.print "Content-Type: #{tipo}\r\n"
  cliente.print "Content-Length: #{corpo.bytesize}\r\n"
  cliente.print "\r\n"
  cliente.print corpo
  cliente.close
end

def ler_corpo_post(cliente)
  headers = {}
  while (linha = cliente.gets) && linha != "\r\n"
    chave, valor = linha.split(": ", 2)
    headers[chave] = valor.to_s.strip
  end
  begin
    JSON.parse(cliente.read(headers["Content-Length"].to_i))
  rescue JSON::ParserError
    responder(cliente, JSON.generate({ erro: "JSON inválido" }), status: "400 Bad Request")
    return
  end
end

def responder_encontrado(cliente, objeto, chave, mensagem_404)
  if objeto.nil?
    responder(cliente, JSON.generate({ erro: mensagem_404 }), status: "404 Not Found")
  else
    responder(cliente, JSON.generate({ chave => objeto.to_h }))
  end
end

def tratar_get(cliente, caminho, alunos, disciplinas)
  case caminho
  when "/"
    responder(cliente, ROTAS, tipo: "text/plain")
  when "/health"
    responder(cliente, JSON.generate({ status: "OK" }))
  when "/alunos"
    responder(cliente, listar_alunos(alunos))
  when "/disciplinas"
    responder(cliente, listar_disciplinas(disciplinas))
  when %r{\A/alunos/\d{10}\z}
    matricula = caminho.split("/").last
    responder_encontrado(cliente, procurar_aluno(alunos, matricula), :aluno, "Aluno não encontrado")
  when "/alunos/relatorio"
    responder(cliente, relatorio_alunos_por_curso(alunos))
  when %r{\A/disciplinas/\d{6}\z}
    codigo = caminho.split("/").last
    responder_encontrado(cliente, procurar_disciplina(disciplinas, codigo), :disciplina, "Disciplina não encontrada")
  else
    responder(cliente, JSON.generate({ erro: "Not Found" }), status: "404 Not Found")
  end
end

def tratar_post(cliente, caminho, alunos, disciplinas, dados)
  begin
    mensagem = executar_post(caminho, alunos, disciplinas, dados)
    responder(cliente, JSON.generate({ mensagem: mensagem }), status: "201 Created")
  rescue DadoInvalidoError => e
    responder(cliente, JSON.generate({ erro: e.message }), status: "400 Bad Request")
  rescue MatriculaDuplicadaError, CodigoDuplicadoError, TurmaCheiaError, AlunoJaMatriculadoError => e
    responder(cliente, JSON.generate({ erro: e.message }), status: "409 Conflict")
  rescue AlunoNaoEncontradoError, DisciplinaNaoEncontradaError, RotaNaoEncontradaError => e
    responder(cliente, JSON.generate({ erro: e.message }), status: "404 Not Found")
  end
end

def executar_post(caminho, alunos, disciplinas, dados)
  case caminho
  when "/alunos"
    cadastrar_aluno(alunos, disciplinas, dados["matricula"], dados["nome"], dados["curso"], dados["semestre_ingresso"])
  when "/disciplinas"
    cadastrar_disciplina(alunos, disciplinas, dados["codigo"], dados["nome"], dados["vagas"])
  when "/matriculas"
    cadastrar_matricula(alunos, disciplinas, dados["matricula"], dados["codigo"])
  else
    raise RotaNaoEncontradaError, "Not Found"
  end
end

servidor = TCPServer.new(3000)
alunos, disciplinas = carregar_dados()

loop do
  cliente = servidor.accept
  linha_request = cliente.gets
  unless linha_request
    cliente.close
    next
  end

  metodo, caminho, _versao = linha_request.split(" ")
  case metodo
  when "GET"
    tratar_get(cliente, caminho, alunos, disciplinas)
  when "POST"
    dados = ler_corpo_post(cliente)
    next if dados.nil?
    tratar_post(cliente, caminho, alunos, disciplinas, dados)
  else
    responder(cliente, JSON.generate({ erro: "Not Found" }), status: "404 Not Found")
  end
end
