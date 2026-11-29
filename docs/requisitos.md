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

## Requisitos não funcionais

### Segurança

- RNF01 (I) Senhas guardadas com hash BCrypt, nunca em texto puro.
- RNF02 (I) Autenticação por token JWT com tempo de expiração.
- RNF03 (I) Autorização por perfil em cada endpoint, com 401 sem token e 403 sem permissão.
- RNF04 (I) Respostas sem dados sensíveis: nenhum hash de senha, e dados do cliente só para quem precisa.

### LGPD

- RNF05 (I) Coletar só o necessário. Data de nascimento e telefone são opcionais.
- RNF06 (I) Consentimento registrado com finalidade, versão do termo e data, e revogável.
- RNF07 (P) Anonimização dos dados do cliente quando ele pedir a exclusão, preservando os pedidos para fins fiscais.
- RNF08 (P) Retenção: dados pessoais de contas inativas apagados ou anonimizados após prazo definido.

### Rastreabilidade

- RNF09 (I) Ações sensíveis registradas com usuário, ação, entidade e data.

### Integração de pagamento

- RNF10 (I) O pagamento fica atrás de uma interface, para trocar o mock por um gateway real sem mexer no resto.
- RNF11 (I) Falha ou timeout do gateway não derruba o pedido: ele continua em AGUARDANDO_PAGAMENTO e o erro é devolvido de forma padronizada.
- RNF12 (P) Idempotência no pagamento por chave enviada pelo cliente, para não cobrar duas vezes em caso de repetição.

### Desempenho e disponibilidade

- RNF13 (I) Listagens paginadas e índices nas consultas mais usadas (pedidos por unidade, canal e status).
- RNF14 (I) Criação de pedido e baixa de estoque em uma única transação, com proteção contra venda simultânea do último item.
- RNF15 (P) Para o horário de pico: várias instâncias da API atrás de um balanceador, cache do cardápio e fila para eventos como pontos e auditoria.
- RNF16 (P) Disponibilidade: banco com réplica e backup automático.

### Qualidade e manutenção

- RNF17 (I) Erros em um único formato JSON, com status code coerente.
- RNF18 (I) Documentação OpenAPI/Swagger gerada a partir do código.
- RNF19 (I) Código em camadas (domain, application, infrastructure, api).
- RNF20 (I) Execução reproduzível: banco no Docker, migrations versionadas e README passo a passo.