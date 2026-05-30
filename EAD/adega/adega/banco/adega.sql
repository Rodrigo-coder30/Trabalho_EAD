-- =========================================
-- CRIAÇÃO DO BANCO
-- =========================================
CREATE DATABASE adega;
USE adega;

-- =========================================
-- USUÁRIO (LOGIN)
-- =========================================
CREATE TABLE usuario (
    id_user INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha_hash VARCHAR(255) NOT NULL
);

INSERT INTO usuario (nome, email, senha_hash)
VALUES (
    'admin',
    'admin@gmail.com',
    '$2a$10$QfhMepVP897trhvCGmDYSOvRCrx32LeBo9WhNdC8.NYdnQI/KqtrC'
);

-- =========================================
-- PRODUTO (ESTOQUE)
-- =========================================
CREATE TABLE produto (
    id_produto INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    tipo VARCHAR(100),
    valor_unit DECIMAL(10,2) NOT NULL,
    quantidade INT DEFAULT 0
);

-- =========================================
-- VENDA (CABECALHO)
-- =========================================
CREATE TABLE venda (
    id_venda INT AUTO_INCREMENT PRIMARY KEY,
    data_venda DATETIME DEFAULT CURRENT_TIMESTAMP,
    valor_total DECIMAL(10,2) NOT NULL
);

-- Adiciona a coluna para guardar quem vendeu
ALTER TABLE venda ADD COLUMN id_user INT;

-- Define o admin (id 1) para as vendas que já foram feitas antes dessa alteração
UPDATE venda SET id_user = 1 WHERE id_user IS NULL;

-- Cria a chave estrangeira conectando a venda ao usuário
ALTER TABLE venda ADD CONSTRAINT fk_venda_usuario FOREIGN KEY (id_user) REFERENCES usuario(id_user);

-- =========================================
-- ITENS DA VENDA (DETALHES)
-- =========================================
CREATE TABLE item_venda (
    id_item INT AUTO_INCREMENT PRIMARY KEY,
    id_venda INT NOT NULL,
    id_produto INT NOT NULL,
    quantidade INT NOT NULL,
    valor_unit DECIMAL(10,2) NOT NULL,

    FOREIGN KEY (id_venda) REFERENCES venda(id_venda),
    FOREIGN KEY (id_produto) REFERENCES produto(id_produto)
);

-- =========================================
-- CONSULTAS DE RELATÓRIO (TESTE)
-- =========================================

-- 💰 Total geral vendido
SELECT COALESCE(SUM(valor_total),0) AS total FROM venda;

-- 📅 Vendas por mês
SELECT 
    MONTH(data_venda) AS mes,
    SUM(valor_total) AS total
FROM venda
GROUP BY MONTH(data_venda)
ORDER BY mes;

-- 🏆 Produtos mais vendidos
SELECT 
    p.nome,
    SUM(i.quantidade) AS total_vendido
FROM item_venda i
JOIN produto p ON p.id_produto = i.id_produto
GROUP BY p.nome
ORDER BY total_vendido DESC;

-- 📦 Ver produtos
SELECT * FROM produto;

-- ver usuarios
SELECT * FROM usuario;