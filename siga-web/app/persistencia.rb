require "json"
require_relative "models/alunos"
require_relative "models/disciplina"

ARQUIVO = File.expand_path("dados.json", File.dirname(__dir__))

def salvar_dados(alunos, disciplinas)
  dados = {
    alunos: alunos.map { |aluno| aluno.to_h },
    disciplinas: disciplinas.map { |disciplina| disciplina.to_h }
  }
  File.write(ARQUIVO, JSON.generate(dados))
end

def montar_alunos(lista)
  (lista || []).map do |h|
    Aluno.new(h["matricula"], h["nome"], h["curso"], h["semestre_ingresso"])
  end
end

def montar_disciplinas(lista)
  (lista || []).map do |h|
    Disciplina.new(h["codigo"], h["nome"], h["vagas"].to_i)
  end
end

def religar_matriculas(alunos, disciplinas, bruto_alunos)
  (bruto_alunos || []).each_with_index do |h, indice|
    (h["matriculas"] || []).each do |codigo|
      disciplina = disciplinas.find { |d| d.codigo == codigo }
      alunos[indice].matriculas << disciplina if disciplina
    end
  end
end

def carregar_dados
  alunos = []
  disciplinas = []
  return alunos, disciplinas unless File.exist?(ARQUIVO)

  begin
    bruto = JSON.parse(File.read(ARQUIVO))
    alunos = montar_alunos(bruto["alunos"])
    disciplinas = montar_disciplinas(bruto["disciplinas"])
    religar_matriculas(alunos, disciplinas, bruto["alunos"])
  rescue JSON::ParserError
    alunos = []
    disciplinas = []
  ensure
  end

  return alunos, disciplinas
end
