# Casos de uso
Criar o pedido e pagar. As decisões D01 a D06 estão em requisitos.md.

## UC01 - Realizar pedido

Descrição: registra um pedido de uma unidade, validando os itens e o estoque, e deixa o pedido aguardando pagamento.

Ator principal: Cliente (App, Web) ou Atendente (Balcão, Totem, Pickup).

Demais atores: nenhum.

### Pré-condições

1. Requisição autenticada com perfil CLIENTE ou ATENDENTE.
2. A unidade existe e está ativa.

### Fluxo base

1. O ator envia unidadeId, canalPedido, a lista de itens (produtoId e quantidade), formaPagamento e, se houver, clienteId.
2. O sistema valida os campos obrigatórios e o canalPedido [RN01].
3. O sistema confirma que a unidade existe.
4. Para cada item, o sistema confirma que o produto existe e pode ser vendido na unidade [RN02].
5. O sistema verifica o saldo de cada item (inclui Validar estoque) [RN03].
6. Em uma única transação, o sistema baixa o estoque, calcula o total e grava o pedido com status AGUARDANDO_PAGAMENTO [RN04, RN05].
7. O sistema registra a criação do pedido na auditoria.
8. O sistema responde 201 com pedidoId, status, total e itens.

### Fluxos alternativos e exceções

- E1. Campo obrigatório ausente, canalPedido inválido ou quantidade menor ou igual a zero: 422 com o erro padrão, listando os campos em details.
- E2. Unidade ou produto inexistente: 404.
- E3. Produto inativo, sem registro de estoque na unidade ou sazonal fora de época: 409 PRODUTO_INDISPONIVEL.
- E4. Saldo insuficiente em qualquer item: 409 ESTOQUE_INSUFICIENTE, com o saldo disponível em details. Nada é baixado e nenhum pedido é criado.
- E5. Requisição sem token: 401. Perfil sem permissão: 403.

### Pós-condições

1. Pedido gravado como AGUARDANDO_PAGAMENTO, com o preço unitário de cada item.
2. Movimento de saída registrado no estoque da unidade.
3. Registro de auditoria da criação.
4. Nas exceções, nada é gravado.

### Regras de negócio

- RN01. canalPedido é obrigatório e aceita APP, TOTEM, BALCAO, PICKUP ou WEB.
- RN02. O produto só entra no pedido se estiver ativo, tiver registro de estoque na unidade e, sendo sazonal, estiver dentro do período de venda.
- RN03. Se um item não tem saldo, o pedido inteiro é recusado.
- RN04. A baixa de estoque acontece na mesma transação da criação do pedido (D01), com proteção contra a venda simultânea do último item.
- RN05. O total é a soma de quantidade vezes o preço vigente. O preço fica gravado no item e não muda depois.
- RN06. clienteId é opcional (D04).
- RN07. Totem, balcão e pickup operam com credencial de ATENDENTE. App e Web usam o próprio CLIENTE.

## UC02 - Solicitar pagamento

Descrição: pede o pagamento do pedido ao gateway, registra o resultado e atualiza o pedido.

Ator principal: o mesmo ator que fez o pedido.

Demais atores: Gateway de Pagamento (mock).

### Pré-condições

1. Requisição autenticada. O cliente só paga pedido próprio, e o atendente, pedido da sua unidade.
2. O pedido existe e está AGUARDANDO_PAGAMENTO.
3. O pedido não tem pagamento aprovado.

### Fluxo base

1. O ator solicita o pagamento do pedido, informando a forma de pagamento.
2. O sistema confere o status do pedido.
3. O sistema cria o registro de pagamento com status PENDENTE.
4. O sistema envia ao gateway o valor e a forma de pagamento [RN08].
5. O gateway responde APROVADO, com o identificador da transação.
6. O sistema marca o pagamento como APROVADO e o pedido como PAGO.
7. Se o pedido tem clienteId com consentimento ativo, o sistema credita os pontos [RN10].
8. O sistema registra a mudança de status na auditoria.
9. O sistema responde 200 com o status do pagamento, o identificador da transação e o status do pedido.

### Fluxos alternativos e exceções

- B1. Gateway responde RECUSADO: o pagamento fica RECUSADO, o pedido vai para PAGAMENTO_RECUSADO e o estoque é devolvido [RN11]. A resposta é 200, com o status RECUSADO e a mensagem do gateway, porque a recusa é um resultado do negócio e não um erro da requisição.
- B2. Pedido fora de AGUARDANDO_PAGAMENTO: 409 PEDIDO_STATUS_INVALIDO.
- B3. Pedido inexistente: 404.
- B4. Pedido de outro cliente ou de outra unidade: 403.
- B5. Gateway indisponível ou com timeout: o pagamento fica com status ERRO, o pedido continua AGUARDANDO_PAGAMENTO e a API responde 503 GATEWAY_INDISPONIVEL. O ator pode tentar de novo.
- B6. Requisição sem token: 401.

### Pós-condições

1. Aprovado: pagamento APROVADO, pedido PAGO, pontos creditados quando couber e auditoria registrada.
2. Recusado: pagamento RECUSADO, pedido PAGAMENTO_RECUSADO e estoque devolvido.
3. Falha do gateway: pagamento ERRO e pedido sem mudança.

### Regras de negócio

- RN08. O sistema não processa pagamento. Ele solicita, recebe a resposta e registra.
- RN09. O gateway fica atrás de uma interface (PagamentoGateway), e o mock é uma implementação dela. O mock é determinístico, para os testes conseguirem forçar cada resultado. A regra exata será definida na implementação.
- RN10. Pontos: 1 por R$ 1,00 do valor pago, só a parte inteira, e só com clienteId e consentimento ativo (D02).
- RN11. Pagamento recusado devolve o estoque do pedido (D01, D05).
- RN12. Status do pagamento: PENDENTE, APROVADO, RECUSADO ou ERRO.

## Pendências

- Pedidos que ficam AGUARDANDO_PAGAMENTO por muito tempo seguram estoque. A solução seria expirar o pedido e devolver o estoque após um prazo. Fica só proposta.
- Idempotência do pagamento (chave enviada pelo cliente) fica só proposta, como no RNF12.
