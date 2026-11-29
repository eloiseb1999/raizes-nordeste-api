# Requisitos

## Decisões de projeto

O estudo de caso não define algumas regras. Onde faltou, adotei o seguinte.

### D01 - Estoque

A baixa acontece na criação do pedido, na mesma transação. Se o pagamento for recusado ou o pedido cancelado, a quantidade volta. Assim o mesmo item não é vendido duas vezes e a API já responde 409 na criação.

### D02 - Pontos

1 ponto por R$ 1 pago, só para quem deu consentimento, creditado quando o pagamento é aprovado. Resgate: 100 pontos valem R$ 5 de desconto. A expiração em 12 meses fica só documentada.

### D03 - Cancelamento

O cliente cancela até o início do preparo. Atendente e gerente cancelam até o pedido ficar pronto. Todo cancelamento gera registro de auditoria.

### D04 - Pedido sem cliente

O clienteId é opcional, porque totem e balcão vendem sem cadastro. Nesse caso não há pontos, e a coleta de dados fica mínima (LGPD).

### D05 - Pagamento recusado

O pedido vai para PAGAMENTO_RECUSADO e o estoque volta. O cliente pode fazer um novo pedido.

### D06 - Perfis

CLIENTE, ATENDENTE, COZINHA, GERENTE e ADMIN, um para cada ator do caso de uso.

## Status do pedido

AGUARDANDO_PAGAMENTO, PAGO, EM_PREPARO, PRONTO, ENTREGUE.

Saídas: CANCELADO (até PRONTO) e PAGAMENTO_RECUSADO (a partir de AGUARDANDO_PAGAMENTO).

## Requisitos funcionais

(I) implementado, (P) só proposto e documentado.

### Acesso

- RF01 (I) Cadastrar cliente.
- RF02 (I) Login com e-mail e senha, devolvendo token JWT.
- RF03 (I) Restringir endpoints por perfil.

### Unidades e cardápio

- RF04 (I) Cadastrar e listar unidades.
- RF05 (I) Cadastrar e consultar produtos, inclusive sazonais.
- RF06 (I) Consultar o cardápio de uma unidade: só produtos ativos, com saldo e dentro da época de venda.

### Estoque

- RF07 (I) Registrar entrada, saída e ajuste de estoque por unidade.
- RF08 (I) Consultar o saldo de um produto por unidade.
- RF09 (I) Bloquear a venda de item sem saldo suficiente.

### Pedidos

- RF10 (I) Criar pedido com unidade, itens e canalPedido (APP, TOTEM, BALCAO, PICKUP ou WEB), que é obrigatório.
- RF11 (I) Calcular o total pelo preço vigente do produto.
- RF12 (I) Consultar um pedido e listar pedidos com paginação e filtro por canalPedido e status.
- RF13 (I) Atualizar o status seguindo o fluxo definido, com a cozinha marcando preparo e pronto.
- RF14 (I) Cancelar pedido conforme a D03, devolvendo o estoque.

### Pagamento

- RF15 (I) Solicitar o pagamento ao gateway mock e registrar o resultado.
- RF16 (I) Atualizar o pedido conforme a resposta: aprovado vira PAGO, recusado vira PAGAMENTO_RECUSADO.
- RF17 (I) Devolver ao canal o status e o payload do pagamento.

### Fidelidade e LGPD

- RF18 (I) Registrar e revogar consentimento do cliente.
- RF19 (I) Creditar pontos quando o pagamento é aprovado, só com consentimento ativo.
- RF20 (I) Consultar saldo e histórico de pontos.
- RF21 (P) Resgatar pontos como desconto.

### Auditoria

- RF22 (I) Registrar em log a criação e o cancelamento de pedido, a mudança de status e os ajustes de estoque.
- RF23 (I) Permitir que gerente e admin consultem o log.

### Matriz

- RF24 (P) Promoções e campanhas, descritas como regra.
- RF25 (P) Relatórios de vendas por unidade e produtos mais vendidos.