create table unidade (
    id bigint generated always as identity primary key,
    nome varchar(100) not null,
    cidade varchar(80) not null,
    uf char(2) not null,
    tipo_cozinha varchar(10) not null check (tipo_cozinha in ('COMPLETA', 'REDUZIDA')),
    ativa boolean not null default true
);

create table usuario (
    id bigint generated always as identity primary key,
    unidade_id bigint references unidade (id),
    nome varchar(100) not null,
    email varchar(120) not null unique,
    senha_hash varchar(100) not null,
    perfil varchar(15) not null check (perfil in ('CLIENTE', 'ATENDENTE', 'COZINHA', 'GERENTE', 'ADMIN')),
    ativo boolean not null default true
);

create table cliente (
    usuario_id bigint primary key references usuario (id),
    telefone varchar(20),
    data_nascimento date
);

create table consentimento (
    id bigint generated always as identity primary key,
    cliente_id bigint not null references cliente (usuario_id),
    finalidade varchar(40) not null,
    aceito boolean not null,
    versao_termo varchar(10) not null,
    registrado_em timestamp not null default now()
);

create table conta_fidelidade (
    cliente_id bigint primary key references cliente (usuario_id),
    saldo_pontos int not null default 0 check (saldo_pontos >= 0)
);

create table produto (
    id bigint generated always as identity primary key,
    nome varchar(100) not null,
    descricao varchar(255),
    preco numeric(10, 2) not null check (preco >= 0),
    categoria varchar(30) not null,
    sazonal boolean not null default false,
    inicio_venda date,
    fim_venda date,
    ativo boolean not null default true,
    check (not sazonal or (inicio_venda is not null and fim_venda is not null and fim_venda >= inicio_venda))
);

create table estoque (
    unidade_id bigint not null references unidade (id),
    produto_id bigint not null references produto (id),
    quantidade int not null default 0 check (quantidade >= 0),
    versao int not null default 0,
    primary key (unidade_id, produto_id)
);

create table pedido (
    id bigint generated always as identity primary key,
    cliente_id bigint references cliente (usuario_id),
    unidade_id bigint not null references unidade (id),
    canal_pedido varchar(10) not null check (canal_pedido in ('APP', 'TOTEM', 'BALCAO', 'PICKUP', 'WEB')),
    status varchar(25) not null check (status in (
        'AGUARDANDO_PAGAMENTO', 'PAGO', 'EM_PREPARO', 'PRONTO',
        'ENTREGUE', 'CANCELADO', 'PAGAMENTO_RECUSADO')),
    forma_pagamento varchar(20) not null,
    total numeric(10, 2) not null check (total >= 0),
    criado_em timestamp not null default now(),
    atualizado_em timestamp not null default now()
);

create table item_pedido (
    id bigint generated always as identity primary key,
    pedido_id bigint not null references pedido (id),
    produto_id bigint not null references produto (id),
    quantidade int not null check (quantidade > 0),
    preco_unitario numeric(10, 2) not null check (preco_unitario >= 0)
);

create table pagamento (
    id bigint generated always as identity primary key,
    pedido_id bigint not null references pedido (id),
    forma_pagamento varchar(20) not null,
    status varchar(10) not null check (status in ('PENDENTE', 'APROVADO', 'RECUSADO', 'ERRO')),
    valor numeric(10, 2) not null check (valor >= 0),
    id_transacao_externa varchar(60),
    mensagem varchar(255),
    criado_em timestamp not null default now()
);

create table movimento_estoque (
    id bigint generated always as identity primary key,
    unidade_id bigint not null,
    produto_id bigint not null,
    pedido_id bigint references pedido (id),
    usuario_id bigint references usuario (id),
    tipo varchar(10) not null check (tipo in ('ENTRADA', 'SAIDA', 'AJUSTE')),
    quantidade int not null,
    criado_em timestamp not null default now(),
    foreign key (unidade_id, produto_id) references estoque (unidade_id, produto_id),
    -- ajuste carrega a diferença com sinal; entrada e saída são sempre positivas
    check ((tipo in ('ENTRADA', 'SAIDA') and quantidade > 0) or (tipo = 'AJUSTE' and quantidade <> 0))
);

create table movimento_pontos (
    id bigint generated always as identity primary key,
    cliente_id bigint not null references cliente (usuario_id),
    pedido_id bigint references pedido (id),
    tipo varchar(10) not null check (tipo in ('ACUMULO', 'RESGATE')),
    pontos int not null check (pontos > 0),
    criado_em timestamp not null default now()
);

create table log_auditoria (
    id bigint generated always as identity primary key,
    usuario_id bigint references usuario (id),
    acao varchar(40) not null,
    entidade varchar(30) not null,
    entidade_id bigint not null,
    detalhes varchar(500),
    criado_em timestamp not null default now()
);

create index idx_pedido_unidade_canal_status on pedido (unidade_id, canal_pedido, status);
create index idx_pedido_cliente on pedido (cliente_id);
create index idx_item_pedido_pedido on item_pedido (pedido_id);
create index idx_pagamento_pedido on pagamento (pedido_id);
create index idx_movimento_estoque_estoque on movimento_estoque (unidade_id, produto_id);
create index idx_auditoria_entidade on log_auditoria (entidade, entidade_id);

-- impede dois pagamentos aprovados para o mesmo pedido
create unique index uq_pagamento_aprovado on pagamento (pedido_id) where status = 'APROVADO';