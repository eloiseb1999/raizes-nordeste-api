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