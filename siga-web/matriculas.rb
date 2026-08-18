require_relative "persistencia"
require_relative "validador"
require_relative "erros"

def listar_matriculas(alunos, disciplinas)
    matriculas = alunos.map do |aluno|
        aluno.matriculas.map do |disciplina|
            {
                aluno: aluno.nome,
                disciplina: disciplina.nome
            }
        end
    end
    return matriculas
end

def cadastrar_matricula(alunos, disciplinas, matricula, codigo)
    aluno = alunos.find { |a| a.matricula == matricula }
    raise AlunoNaoEncontradoError, "Aluno não encontrado" if aluno.nil?

    disciplina = disciplinas.find { |d| d.codigo == codigo }
    raise DisciplinaNaoEncontradaError, "Disciplina não encontrada" if disciplina.nil?

    raise AlunoJaMatriculadoError, "Aluno já matriculado" if aluno.matriculas.include?(disciplina)
    raise TurmaCheiaError, "Disciplina sem vagas" unless limite_vagas?(disciplinas, codigo)

    aluno.matriculas << disciplina
    disciplina.ocupar_vaga
    salvar_dados(alunos, disciplinas)
    "Matrícula realizada com sucesso"
end