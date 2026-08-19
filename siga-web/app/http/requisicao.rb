require "json"
require_relative "responder"

def ler_corpo_post(cliente)
  headers = {}
  while (linha = cliente.gets) && linha != "\r\n"
    chave, valor = linha.split(": ", 2)
    headers[chave] = valor.to_s.strip
  end
  begin
    JSON.parse(cliente.read(headers["Content-Length"].to_i))
  rescue JSON::ParserError
    responder(cliente, JSON.generate({ erro: "JSON inválido" }), status: "400 Bad Request")
    return
  end
end
