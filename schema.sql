-- ============================================================
-- PROJETO BANCO DE DADOS: AGREGAÇÃO, ENTIDADE FRACA E AUTORELACIONAMENTO
-- ============================================================

-- -------------------------------------------------------
-- 1. TABELA FUNCIONARIO (com Autorelacionamento)
-- supervisor_id aponta para outro funcionário da mesma tabela
-- -------------------------------------------------------
CREATE TABLE funcionario (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    supervisor_id INTEGER REFERENCES funcionario(id)
);

-- -------------------------------------------------------
-- 2. TABELA DEPENDENTE (Entidade Fraca - Dependência de Existência)
-- ON DELETE CASCADE: se o funcionário for excluído, seus dependentes também são
-- -------------------------------------------------------
CREATE TABLE dependente (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    funcionario_id INTEGER NOT NULL,
    CONSTRAINT fk_funcionario
        FOREIGN KEY (funcionario_id)
        REFERENCES funcionario(id)
        ON DELETE CASCADE
);

-- -------------------------------------------------------
-- 3. TABELA PROJETO
-- -------------------------------------------------------
CREATE TABLE projeto (
    id SERIAL PRIMARY KEY,
    nome_projeto VARCHAR(100) NOT NULL
);

-- -------------------------------------------------------
-- 4. TABELA ALOCACAO_EQUIPAMENTO (Implementação da Agregação)
-- Representa o relacionamento entre Funcionário + Projeto + Equipamento
-- O equipamento está ligado ao PAR (funcionário, projeto) — isso é Agregação
-- -------------------------------------------------------
CREATE TABLE alocacao_equipamento (
    id SERIAL PRIMARY KEY,
    funcionario_id INTEGER NOT NULL,
    projeto_id INTEGER NOT NULL,
    nome_equipamento VARCHAR(100) NOT NULL,
    FOREIGN KEY (funcionario_id) REFERENCES funcionario(id),
    FOREIGN KEY (projeto_id) REFERENCES projeto(id)
);

-- ============================================================
-- INSERÇÃO DE DADOS (INSERTs para demonstração)
-- ============================================================

-- Funcionários (supervisor_id NULL = sem supervisor / é o chefe)
INSERT INTO funcionario (nome, supervisor_id) VALUES
    ('Carlos Silva', NULL),       -- id=1, diretor, sem supervisor
    ('Ana Souza', 1),             -- id=2, supervisionada por Carlos
    ('João Lima', 1),             -- id=3, supervisionado por Carlos
    ('Maria Oliveira', 2),        -- id=4, supervisionada por Ana
    ('Pedro Costa', 2);           -- id=5, supervisionado por Ana

-- Dependentes (vinculados a funcionários existentes)
INSERT INTO dependente (nome, funcionario_id) VALUES
    ('Lucas Silva', 1),           -- filho de Carlos
    ('Beatriz Silva', 1),         -- filha de Carlos
    ('Gabriel Souza', 2),         -- filho de Ana
    ('Sofia Lima', 3);            -- filha de João

-- Projetos
INSERT INTO projeto (nome_projeto) VALUES
    ('Sistema de RH'),            -- id=1
    ('App Mobile'),               -- id=2
    ('Portal Corporativo');       -- id=3

-- Alocações com Equipamentos (Agregação)
-- O equipamento está associado ao PAR funcionário+projeto
INSERT INTO alocacao_equipamento (funcionario_id, projeto_id, nome_equipamento) VALUES
    (2, 1, 'Notebook Dell'),      -- Ana no projeto RH usa Notebook Dell
    (2, 2, 'Monitor Ultrawide'),  -- Ana no App Mobile usa Monitor
    (3, 1, 'Workstation HP'),     -- João no projeto RH usa Workstation
    (4, 3, 'Tablet Surface'),     -- Maria no Portal usa Tablet
    (5, 2, 'MacBook Pro');        -- Pedro no App Mobile usa MacBook

-- ============================================================
-- CONSULTAS (SELECTs para demonstração)
-- ============================================================

-- CONSULTA 1: Autorelacionamento - Funcionário ao lado do seu Supervisor
-- Dica do professor: LEFT JOIN da tabela com ela mesma
SELECT
    f.nome AS funcionario,
    COALESCE(s.nome, 'Sem Supervisor') AS supervisor
FROM funcionario f
LEFT JOIN funcionario s ON f.supervisor_id = s.id
ORDER BY f.id;

-- CONSULTA 2: Listar funcionários com seus dependentes
SELECT
    f.nome AS funcionario,
    d.nome AS dependente
FROM funcionario f
LEFT JOIN dependente d ON d.funcionario_id = f.id
ORDER BY f.nome;

-- CONSULTA 3: Agregação - Funcionário, Projeto e Equipamento utilizados
SELECT
    f.nome AS funcionario,
    p.nome_projeto AS projeto,
    ae.nome_equipamento AS equipamento
FROM alocacao_equipamento ae
JOIN funcionario f ON ae.funcionario_id = f.id
JOIN projeto p ON ae.projeto_id = p.id
ORDER BY f.nome, p.nome_projeto;

-- CONSULTA 4 (BÔNUS): Hierarquia completa com supervisor e projeto
SELECT
    f.nome AS funcionario,
    COALESCE(s.nome, 'Sem Supervisor') AS supervisor,
    p.nome_projeto AS projeto,
    ae.nome_equipamento AS equipamento
FROM funcionario f
LEFT JOIN funcionario s ON f.supervisor_id = s.id
LEFT JOIN alocacao_equipamento ae ON ae.funcionario_id = f.id
LEFT JOIN projeto p ON ae.projeto_id = p.id
ORDER BY f.nome;

-- TESTE do ON DELETE CASCADE
-- Execute este bloco para ver o CASCADE em ação:
-- DELETE FROM funcionario WHERE id = 1;
-- SELECT * FROM dependente; -- Os dependentes de Carlos foram deletados automaticamente!
