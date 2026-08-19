require "json"

def listar_disciplinas(disciplinas)
  lista = disciplinas.map { |disciplina| disciplina.to_h }
  JSON.generate(lista)
end

def cadastrar_disciplina(alunos, disciplinas, codigo, nome, vagas)
  raise DadoInvalidoError, "Codigo inválido" unless validar_codigo?(codigo)
  raise CodigoDuplicadoError, "Codigo duplicado" if codigo_duplicado?(disciplinas, codigo)
  disciplinas << Disciplina.new(codigo, nome, vagas)
  salvar_dados(alunos, disciplinas)
  "Disciplina cadastrada com sucesso"
end

def procurar_disciplina(disciplinas, codigo)
  disciplinas.find { |disciplina| disciplina.codigo == codigo }
end
