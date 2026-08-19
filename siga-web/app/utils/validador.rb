def validar_matricula?(matricula)
    return matricula.match?(/\A\d{10}\z/)
end

def validar_codigo?(codigo)
    return codigo.match?(/\A\d{6}\z/)
end

def matricula_duplicada?(alunos, matricula)
    alunos.any? do |aluno|
        aluno.matricula == matricula
    end
end

def codigo_duplicado?(disciplinas, codigo)
    disciplinas.any? do |disciplina|
        disciplina.codigo == codigo
    end
end

def limite_vagas?(disciplinas, codigo)
    disciplina = disciplinas.find { |d| d.codigo == codigo }
    return false if disciplina.nil?
    disciplina.vagas > 0
end