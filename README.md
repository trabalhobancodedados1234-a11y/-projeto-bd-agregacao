# Projeto BD — Agregação, Entidade Fraca e Autorelacionamento

##  Alunos
- Carlos Eduardo Passos Silva
- Eduardo Micael Saraiva Maia
- Joaquim Camillo pereira neto
- Lucas Gabriel Barreto Oliveira

--

Projeto desenvolvido para a disciplina de Banco de Dados, demonstrando na prática três conceitos avançados de modelagem relacional usando **PostgreSQL**.

---

## 📊 Diagrama do Modelo (Mermaid)

```mermaid
erDiagram
    FUNCIONARIO ||--o{ FUNCIONARIO : "gerencia"
    FUNCIONARIO ||--o{ DEPENDENTE : "possui"
    FUNCIONARIO }|--|{ ALOCACAO_EQUIPAMENTO : "participa"
    PROJETO }|--|{ ALOCACAO_EQUIPAMENTO : "recebe"

    FUNCIONARIO {
        int id PK
        string nome
        int supervisor_id FK
    }
    DEPENDENTE {
        int id PK
        string nome
        int funcionario_id FK
    }
    PROJETO {
        int id PK
        string nome_projeto
    }
    ALOCACAO_EQUIPAMENTO {
        int id PK
        int funcionario_id FK
        int projeto_id FK
        string nome_equipamento
    }
```

---

## 🧠 Conceitos Aplicados

### 1. Autorelacionamento — Hierarquia de Funcionários

A tabela `funcionario` possui a coluna `supervisor_id`, que é uma **chave estrangeira que aponta para a própria tabela**. Isso permite representar hierarquias como:

```
Carlos Silva (Diretor)
├── Ana Souza (Gerente)
│   ├── Maria Oliveira (Analista)
│   └── Pedro Costa (Analista)
└── João Lima (Gerente)
```

Para consultar a hierarquia, usamos um `LEFT JOIN` da tabela com ela mesma:

```sql
SELECT
    f.nome AS funcionario,
    COALESCE(s.nome, 'Sem Supervisor') AS supervisor
FROM funcionario f
LEFT JOIN funcionario s ON f.supervisor_id = s.id;
```

---

### 2. Dependência de Existência — Entidade Fraca

A tabela `dependente` representa uma **entidade fraca**: um dependente **não pode existir sem um funcionário**. Isso é garantido por:

- `funcionario_id NOT NULL` — o vínculo é obrigatório
- `ON DELETE CASCADE` — se o funcionário for excluído, **todos os seus dependentes são removidos automaticamente**

```sql
CONSTRAINT fk_funcionario
    FOREIGN KEY (funcionario_id)
    REFERENCES funcionario(id)
    ON DELETE CASCADE
```

---

### 3. Agregação — Equipamento vinculado ao par (Funcionário + Projeto)

O conceito de **Agregação** resolve um problema que o modelo ER simples não consegue: precisamos registrar que um equipamento é usado por um funcionário **em um projeto específico**. Não basta ligar o equipamento só ao funcionário ou só ao projeto.

A solução foi criar a tabela `alocacao_equipamento`, que armazena o **par (funcionario_id, projeto_id)** e o equipamento usado nesse contexto:

```sql
CREATE TABLE alocacao_equipamento (
    id SERIAL PRIMARY KEY,
    funcionario_id INTEGER NOT NULL,
    projeto_id INTEGER NOT NULL,
    nome_equipamento VARCHAR(100) NOT NULL,
    FOREIGN KEY (funcionario_id) REFERENCES funcionario(id),
    FOREIGN KEY (projeto_id) REFERENCES projeto(id)
);
```

Consulta que demonstra a Agregação:

```sql
SELECT
    f.nome AS funcionario,
    p.nome_projeto AS projeto,
    ae.nome_equipamento AS equipamento
FROM alocacao_equipamento ae
JOIN funcionario f ON ae.funcionario_id = f.id
JOIN projeto p ON ae.projeto_id = p.id;
```

---

## 🚀 Como Executar

1. Tenha o **PostgreSQL** instalado.
2. Crie um banco de dados:
   ```bash
   createdb projeto_bd
   ```
3. Execute o schema:
   ```bash
   psql -d projeto_bd -f schema.sql
   ```
4. Ou abra o arquivo `schema.sql` no **PGAdmin** e execute.

---

## 📁 Estrutura do Repositório

```
projeto-bd-agregacao/
├── schema.sql    # Criação das tabelas, INSERTs e SELECTs
└── README.md     # Documentação com diagrama e explicações
```
