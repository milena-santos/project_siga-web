require "json"
require_relative "responder"
require_relative "requisicao"

def rotas(cliente, metodo, caminho, alunos, disciplinas)
  case metodo
  when "GET"
    tratar_get(cliente, caminho, alunos, disciplinas)
  when "POST"
    dados = ler_corpo_post(cliente)
    return if dados.nil?
    tratar_post(cliente, caminho, alunos, disciplinas, dados)
  else
    responder(cliente, JSON.generate({ erro: "Not Found" }), status: "404 Not Found")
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
