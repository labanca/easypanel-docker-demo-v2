# EasyPanel Docker Compose Demo

O Nginx serve uma tabela HTML. Ao carregar a página ou clicar em **Atualizar dados**, o navegador chama `/api/records`. O Nginx encaminha a requisição ao FastAPI, que consulta a tabela `demo_records` no PostgreSQL.

| Container | Porta interna | Dockerfile | Função |
| --- | --- | --- | --- |
| frontend | 80 | `frontend/Dockerfile` | Serve o HTML e encaminha as chamadas à API |
| backend | 8000 | `Dockerfile` | Consulta registros e verifica a conexão com o banco |
| database | 5432 | `database/Dockerfile` | Persiste os dados e imprime métricas a cada 30 segundos |

## Runbook do EasyPanel

1. **Crie o serviço.** Abra ou crie um projeto no EasyPanel. Clique em **New Service → Compose** e dê o nome `demo` ao serviço.
2. **Autorize a leitura do repositório.** Escolha **Git** como origem e copie a chave SSH pública exibida pelo serviço. No GitHub, abra [as deploy keys do repositório](https://github.com/labanca/easypanel-docker-demo-v2/settings/keys), clique em **Add deploy key**, dê um nome à chave, cole seu conteúdo e salve com **Allow write access** desmarcado.
3. **Configure a origem.** Preencha os campos abaixo e salve. O contexto na raiz permite construir as três imagens, inclusive as que usam Dockerfiles em subpastas.

   | Campo | Valor |
   | --- | --- |
   | Repository URL | `git@github.com:labanca/easypanel-docker-demo-v2.git` |
   | Branch | `main` |
   | Build Path | `/` |
   | Docker Compose File | `docker-compose.yml` |

4. **Defina a senha.** Em **Environment**, adicione `POSTGRES_PASSWORD=...`, substituindo as reticências por uma senha aleatória longa. Uma sequência alfanumérica evita caracteres especiais na leitura do arquivo. Ative **Create .env file** e salve. A API e o banco usam essa mesma senha.
5. **Implante os containers.** Clique em **Deploy**. Acompanhe o build e aguarde a inicialização de `database`, `backend` e `frontend`, nessa ordem. No primeiro deploy, o PostgreSQL executa `database/init.sql` no volume vazio e insere seis linhas.
6. **Configure o domínio.** Em **Domains**, adicione o domínio fornecido pelo painel ou um domínio seu com DNS apontado ao servidor. Selecione o serviço interno `frontend`, protocolo interno **HTTP**, porta **80** e caminho `/`. Salve e abra o endereço HTTPS. A API e o banco usam a rede interna.
7. **Confira a tabela.** Em um volume novo, a página indica **API conectada** e mostra seis registros, de Ana Souza a Gabriel Rocha. Abra `/api/stats` no mesmo domínio e confira `{"records":6}`. Abra `/health` e confira `{"status":"healthy","database":"connected"}`.
8. **Confira os logs.** Em **Logs**, filtre pelo serviço `database` e procure `[DB-HEALTH]`. Aguarde até 30 segundos após a inicialização. Exemplo de um banco em repouso, com a sessão do próprio monitor excluída da contagem de conexões ativas:

   ```text
   [DB-HEALTH] database=easypanel_demo rows=6 active_connections=0 checked_at=2026-12-16 12:00:00+00
   ```

### Demonstre uma atualização e a persistência

Abra um shell no container `database` (localmente, use `docker compose exec database sh`). Inicie o cliente SQL:

```sh
psql -U "$POSTGRES_USER" -d "$POSTGRES_DB"
```

Confira os dados e a contagem. Para demonstrar uma mudança na tabela, execute também o INSERT uma vez.

```sql
SELECT id, name, department, city FROM demo_records ORDER BY id;
SELECT COUNT(*) FROM demo_records;
INSERT INTO demo_records (name, department, city)
VALUES ('Pessoa de teste', 'Demonstração', 'Salvador');
```

Clique em **Atualizar dados**. Partindo de seis registros, a página mostrará sete e o próximo log indicará `rows=7`. Saia do cliente com `\q`. Use **Restart** e confira que a sétima linha continua na tabela. O volume `postgres-data` conserva os dados entre reinicializações e deploys do mesmo serviço.

### Diagnóstico

| Sintoma | O que verificar |
| --- | --- |
| Clone falha com `Permission denied (publickey)` | Confira a URL SSH e a deploy key deste serviço no repositório privado. |
| O deploy pede `POSTGRES_PASSWORD` | Salve a variável em **Environment**, marque **Create .env file** e faça o deploy novamente. |
| A autenticação falha após trocar a senha | Um volume existente mantém a senha do usuário do banco. Restaure a variável anterior ou altere a senha do usuário no PostgreSQL e sincronize o painel. |
| O domínio retorna 502 | Confira o destino `frontend` com HTTP na porta 80 e a saúde dos três serviços. Veja a saída do deploy e os logs do backend. |
| O total inicial difere de seis | O seed roda uma vez por volume vazio. Consulte a tabela para conferir os dados já existentes. |

[Documentação oficial do serviço Compose](https://easypanel.io/docs/services/compose)

## Teste local com Docker Compose

Na raiz do clone, crie um arquivo `.env` com `POSTGRES_PASSWORD` conforme o passo 4 e execute:

```sh
docker compose -f docker-compose.yml -f compose.local.yml up --build -d --wait
docker compose ps
docker compose logs -f database
```

Abra [o frontend local](http://localhost:8080). O arquivo adicional publica a porta 8080 apenas na máquina local. Pressione Ctrl+C para sair dos logs.

Para parar mantendo o volume, use `docker compose down`. Se quiser **apagar os dados locais da demonstração**, execute `docker compose down -v` e repita o comando de inicialização. O volume novo começará com seis registros.
