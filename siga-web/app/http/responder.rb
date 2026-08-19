require "json"

ROTAS = "SIGA-Web — rotas disponíveis:\n" \
        "GET /\n" \
        "GET /health\n" \
        "GET /alunos\n" \
        "GET /disciplinas\n" \
        "GET /alunos/<matricula>\n" \
        "GET /disciplinas/<codigo>\n" \
        "GET /alunos/relatorio\n" \
        "POST /alunos\n" \
        "POST /disciplinas\n" \
        "POST /matriculas\n"

def responder(cliente, corpo, status: "200 OK", tipo: "application/json")
  cliente.print "HTTP/1.1 #{status}\r\n"
  cliente.print "Content-Type: #{tipo}\r\n"
  cliente.print "Content-Length: #{corpo.bytesize}\r\n"
  cliente.print "\r\n"
  cliente.print corpo
  cliente.close
end

def responder_encontrado(cliente, objeto, chave, mensagem_404)
  if objeto.nil?
    responder(cliente, JSON.generate({ erro: mensagem_404 }), status: "404 Not Found")
  else
    responder(cliente, JSON.generate({ chave => objeto.to_h }))
  end
end
