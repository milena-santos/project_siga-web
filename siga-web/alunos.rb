require "json"
require_relative "validador"
require_relative "persistencia"
require_relative "erros"

class Aluno
    attr_reader :matricula, :nome, :curso, :semestre_ingresso, :matriculas
    def initialize(matricula, nome, curso, semestre_ingresso)
        @matricula = matricula
        @nome = nome
        @curso = curso
        @semestre_ingresso = semestre_ingresso
        @matriculas = []
    end

    def to_s
        return "Nome: #{@nome}\nMatricula: #{@matricula}\nCurso: #{@curso}\nSemestre de Ingresso: #{@semestre_ingresso}\nMatriculas: #{@matriculas}"
    end

    def to_h
        {
            matricula: @matricula,
            nome: @nome,
            curso: @curso,
            semestre_ingresso: @semestre_ingresso,
            matriculas: @matriculas.map { |disciplina| disciplina.codigo }
        }
    end
end

def listar_alunos(alunos)
    lista = alunos.map { |aluno| aluno.to_h }
    return JSON.generate(lista)
  end

def cadastrar_aluno(alunos, disciplinas, matricula, nome, curso, semestre_ingresso)
    raise DadoInvalidoError, "Matricula inválida" unless validar_matricula?(matricula)
    raise MatriculaDuplicadaError, "Matricula duplicada" if matricula_duplicada?(alunos, matricula)
    alunos << Aluno.new(matricula, nome, curso, semestre_ingresso)
    salvar_dados(alunos, disciplinas)
    "Aluno cadastrado com sucesso"
end

def procurar_aluno(alunos, matricula)
    alunos.find { |aluno| aluno.matricula == matricula }
end

def relatorio_alunos_por_curso(alunos)
  agrupados = alunos.group_by { |aluno| aluno.curso }
  ordenados = agrupados.sort_by { |_curso, lista| lista.length }.reverse.to_h
  contagem = ordenados.transform_values { |lista| lista.length }
  JSON.generate(contagem)
end