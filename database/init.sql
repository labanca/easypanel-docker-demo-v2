CREATE TABLE IF NOT EXISTS demo_records (
    id SERIAL PRIMARY KEY,
    name VARCHAR(120) NOT NULL,
    department VARCHAR(120) NOT NULL,
    city VARCHAR(120) NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);
INSERT INTO demo_records (name, department, city) VALUES
    ('Ana Souza', 'Tecnologia', 'Belo Horizonte'),
    ('Bruno Lima', 'Financeiro', 'Brasília'),
    ('Carla Mendes', 'Recursos Humanos', 'São Paulo'),
    ('Diego Alves', 'Engenharia', 'Curitiba'),
    ('Fernanda Costa', 'Operações', 'Recife'),
    ('Gabriel Rocha', 'Tecnologia', 'Rio de Janeiro');
SELECT 'Seed concluído. Total de registros: ' || COUNT(*) FROM demo_records;
