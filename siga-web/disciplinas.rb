require "json"
require_relative "validador"
require_relative "erros"

class Disciplina
    attr_reader :codigo, :nome, :vagas
    def initialize(codigo, nome, vagas)
        @codigo = codigo
        @nome = nome
        @vagas = vagas
    end

    def to_s
        return "Nome: #{@nome}\nCodigo: #{@codigo}\nVagas: #{@vagas}"
    end
    def to_h
    {
        codigo: @codigo,
        nome: @nome,
        vagas: @vagas
    }
    end

    def ocupar_vaga
        @vagas -= 1
    end
end


def listar_disciplinas(disciplinas)
    lista = disciplinas.map { |disciplina| disciplina.to_h }
    return JSON.generate(lista)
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