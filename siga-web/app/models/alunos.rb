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