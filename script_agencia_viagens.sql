-- Banco de Dados - Agencia de Viagens
-- Autor: Vinicius Junior
-- Objetivo: validar a modelagem logica e demonstrar rastreabilidade financeira.

CREATE DATABASE IF NOT EXISTS agencia_viagens;
USE agencia_viagens;

CREATE TABLE Cliente (
  id_cliente INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  cpf CHAR(11) NOT NULL UNIQUE,
  telefone VARCHAR(20),
  email VARCHAR(120) UNIQUE,
  data_cadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Vendedor (
  matricula INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  cpf CHAR(11) NOT NULL UNIQUE,
  email VARCHAR(120) NOT NULL UNIQUE,
  percentual_comissao DECIMAL(5,2) NOT NULL CHECK (percentual_comissao >= 0),
  ativo BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE Fornecedor (
  id_fornecedor INT PRIMARY KEY AUTO_INCREMENT,
  razao_social VARCHAR(150) NOT NULL,
  cnpj CHAR(14) NOT NULL UNIQUE,
  telefone VARCHAR(20),
  email VARCHAR(120),
  tipo_fornecedor VARCHAR(40) NOT NULL
);

CREATE TABLE Servico (
  id_servico INT PRIMARY KEY AUTO_INCREMENT,
  id_fornecedor INT NOT NULL,
  tipo_servico VARCHAR(40) NOT NULL,
  descricao VARCHAR(255) NOT NULL,
  valor_custo DECIMAL(10,2) NOT NULL CHECK (valor_custo >= 0),
  valor_venda DECIMAL(10,2) NOT NULL CHECK (valor_venda >= 0),
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  CONSTRAINT FK_Servico_Fornecedor FOREIGN KEY (id_fornecedor)
    REFERENCES Fornecedor(id_fornecedor) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Pacote (
  id_pacote INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  descricao VARCHAR(255),
  valor_total DECIMAL(10,2) NOT NULL CHECK (valor_total >= 0),
  data_inicio DATE NOT NULL,
  data_fim DATE NOT NULL,
  status_pacote VARCHAR(20) NOT NULL DEFAULT 'ATIVO',
  CHECK (data_fim >= data_inicio)
);

CREATE TABLE Pacote_Servico (
  id_pacote INT NOT NULL,
  id_servico INT NOT NULL,
  quantidade INT NOT NULL DEFAULT 1 CHECK (quantidade > 0),
  observacao VARCHAR(255),
  PRIMARY KEY (id_pacote, id_servico),
  CONSTRAINT FK_PacoteServico_Pacote FOREIGN KEY (id_pacote)
    REFERENCES Pacote(id_pacote) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT FK_PacoteServico_Servico FOREIGN KEY (id_servico)
    REFERENCES Servico(id_servico) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Venda (
  id_venda INT PRIMARY KEY AUTO_INCREMENT,
  id_cliente INT NOT NULL,
  matricula_vendedor INT NOT NULL,
  id_pacote INT NOT NULL,
  data_venda DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  valor_total DECIMAL(10,2) NOT NULL CHECK (valor_total >= 0),
  status_venda VARCHAR(20) NOT NULL DEFAULT 'CONFIRMADA',
  CONSTRAINT FK_Venda_Cliente FOREIGN KEY (id_cliente)
    REFERENCES Cliente(id_cliente) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT FK_Venda_Vendedor FOREIGN KEY (matricula_vendedor)
    REFERENCES Vendedor(matricula) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT FK_Venda_Pacote FOREIGN KEY (id_pacote)
    REFERENCES Pacote(id_pacote) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Recebimento (
  id_recebimento INT PRIMARY KEY AUTO_INCREMENT,
  id_venda INT NOT NULL,
  data_recebimento DATE NOT NULL,
  forma_pagamento VARCHAR(30) NOT NULL,
  valor_recebido DECIMAL(10,2) NOT NULL CHECK (valor_recebido > 0),
  status_recebimento VARCHAR(20) NOT NULL DEFAULT 'PAGO',
  CONSTRAINT FK_Recebimento_Venda FOREIGN KEY (id_venda)
    REFERENCES Venda(id_venda) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Pagamento_Fornecedor (
  id_pagamento_fornecedor INT PRIMARY KEY AUTO_INCREMENT,
  id_venda INT NOT NULL,
  id_fornecedor INT NOT NULL,
  data_pagamento DATE NOT NULL,
  valor_custo DECIMAL(10,2) NOT NULL CHECK (valor_custo >= 0),
  status_pagamento VARCHAR(20) NOT NULL DEFAULT 'PAGO',
  CONSTRAINT FK_PagamentoFornecedor_Venda FOREIGN KEY (id_venda)
    REFERENCES Venda(id_venda) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT FK_PagamentoFornecedor_Fornecedor FOREIGN KEY (id_fornecedor)
    REFERENCES Fornecedor(id_fornecedor) ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE Comissao (
  id_comissao INT PRIMARY KEY AUTO_INCREMENT,
  id_venda INT NOT NULL UNIQUE,
  matricula_vendedor INT NOT NULL,
  percentual DECIMAL(5,2) NOT NULL CHECK (percentual >= 0),
  valor_comissao DECIMAL(10,2) NOT NULL CHECK (valor_comissao >= 0),
  status_comissao VARCHAR(20) NOT NULL DEFAULT 'PENDENTE',
  CONSTRAINT FK_Comissao_Venda FOREIGN KEY (id_venda)
    REFERENCES Venda(id_venda) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT FK_Comissao_Vendedor FOREIGN KEY (matricula_vendedor)
    REFERENCES Vendedor(matricula) ON DELETE RESTRICT ON UPDATE CASCADE
);

INSERT INTO Cliente (nome, cpf, telefone, email) VALUES
('Mariana Souza', '12345678901', '(11)99999-1111', 'mariana@email.com');

INSERT INTO Vendedor (nome, cpf, email, percentual_comissao) VALUES
('Carlos Lima', '98765432100', 'carlos@agencia.com', 8.00);

INSERT INTO Fornecedor (razao_social, cnpj, telefone, email, tipo_fornecedor) VALUES
('Hotel Praia Azul Ltda', '11222333000144', '(85)3333-1111', 'hotel@praiaazul.com', 'HOTEL'),
('AeroBrasil Viagens S.A.', '55666777000188', '(11)2222-9999', 'vendas@aerobrasil.com', 'TRANSPORTE'),
('Passeios Nordeste ME', '99888777000166', '(85)98888-1234', 'contato@passeios.com', 'PASSEIO');

INSERT INTO Servico (id_fornecedor, tipo_servico, descricao, valor_custo, valor_venda) VALUES
(1, 'HOSPEDAGEM', '3 diarias em hotel categoria turistico', 900.00, 1200.00),
(2, 'TRANSPORTE', 'Passagem aerea ida e volta', 700.00, 950.00),
(3, 'PASSEIO', 'City tour guiado', 180.00, 250.00);

INSERT INTO Pacote (nome, descricao, valor_total, data_inicio, data_fim) VALUES
('Fortaleza Completa', 'Pacote com hospedagem, voo e passeio local', 2400.00, '2026-07-10', '2026-07-13');

INSERT INTO Pacote_Servico (id_pacote, id_servico, quantidade, observacao) VALUES
(1, 1, 1, 'Hotel principal do pacote'),
(1, 2, 1, 'Bilhete aereo do cliente'),
(1, 3, 1, 'Passeio incluso no segundo dia');

INSERT INTO Venda (id_cliente, matricula_vendedor, id_pacote, data_venda, valor_total) VALUES
(1, 1, 1, '2026-06-05 10:30:00', 2400.00);

INSERT INTO Recebimento (id_venda, data_recebimento, forma_pagamento, valor_recebido, status_recebimento) VALUES
(1, '2026-06-05', 'PIX', 2400.00, 'PAGO');

INSERT INTO Pagamento_Fornecedor (id_venda, id_fornecedor, data_pagamento, valor_custo, status_pagamento) VALUES
(1, 1, '2026-06-06', 900.00, 'PAGO'),
(1, 2, '2026-06-06', 700.00, 'PAGO'),
(1, 3, '2026-06-06', 180.00, 'PAGO');

INSERT INTO Comissao (id_venda, matricula_vendedor, percentual, valor_comissao, status_comissao) VALUES
(1, 1, 8.00, 192.00, 'PENDENTE');

-- Consulta DQL de rastreabilidade financeira
SELECT
  v.data_venda AS Data_da_Venda,
  ven.nome AS Nome_do_Vendedor,
  c.nome AS Nome_do_Cliente,
  SUM(DISTINCT r.valor_recebido) AS Valor_Total_Pago_pelo_Cliente,
  SUM(pf.valor_custo) AS Valor_de_Custo_do_Fornecedor,
  com.valor_comissao AS Valor_da_Comissao_do_Consultor
FROM Venda v
JOIN Cliente c ON c.id_cliente = v.id_cliente
JOIN Vendedor ven ON ven.matricula = v.matricula_vendedor
JOIN Recebimento r ON r.id_venda = v.id_venda
JOIN Pagamento_Fornecedor pf ON pf.id_venda = v.id_venda
JOIN Comissao com ON com.id_venda = v.id_venda
GROUP BY v.id_venda, v.data_venda, ven.nome, c.nome, com.valor_comissao;
