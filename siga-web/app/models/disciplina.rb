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