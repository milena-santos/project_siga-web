require "socket"
require_relative "app/utils/erros"
require_relative "app/utils/validador"
require_relative "app/persistencia"
require_relative "app/cadastros/alunos"
require_relative "app/cadastros/disciplinas"
require_relative "app/cadastros/matriculas"
require_relative "app/http/rotas"

servidor = TCPServer.new(3000)
alunos, disciplinas = carregar_dados

loop do
  cliente = servidor.accept
  linha_request = cliente.gets
  unless linha_request
    cliente.close
    next
  end

  metodo, caminho, _versao = linha_request.split(" ")
  rotas(cliente, metodo, caminho, alunos, disciplinas)
end
