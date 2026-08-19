require "json"

def listar_alunos(alunos)
  lista = alunos.map { |aluno| aluno.to_h }
  JSON.generate(lista)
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
