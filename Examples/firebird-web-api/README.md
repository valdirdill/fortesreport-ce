# API web com Firebird

Exemplo em Node.js/Express para conectar em banco Firebird, consultar dados e consumir uma API externa gravando o retorno no banco.

## Requisitos

- Node.js 18 ou superior
- Firebird Server 2.5 ou superior acessivel pela maquina da API
- Banco `.fdb` existente

## Configuracao

```bash
cp .env.example .env
npm install
```

Edite o arquivo `.env` com os dados do seu banco:

```env
FIREBIRD_HOST=127.0.0.1
FIREBIRD_PORT=3050
FIREBIRD_DATABASE=/caminho/para/seu-banco.fdb
FIREBIRD_USER=SYSDBA
FIREBIRD_PASSWORD=masterkey
```

Crie a tabela usada para registrar consumos de API:

```bash
isql-fb -user SYSDBA -password masterkey /caminho/para/seu-banco.fdb -i sql/schema.sql
```

## Executar

```bash
npm start
```

A API sobe por padrao em `http://localhost:3000`.

## Endpoints

### Testar conexao com Firebird

```bash
curl http://localhost:3000/health
```

Resposta esperada:

```json
{
  "status": "ok",
  "database": "connected"
}
```

### Consultar clientes

```bash
curl "http://localhost:3000/clientes?limit=10"
```

Este endpoint usa a tabela `CLIENTES` como exemplo:

```sql
SELECT FIRST 10 ID, NOME, EMAIL FROM CLIENTES ORDER BY ID;
```

Altere a query em `src/server.js` para refletir as tabelas reais do seu sistema.

### Consumir uma API externa e salvar o retorno

```bash
curl -X POST http://localhost:3000/consumir-api \
  -H "Content-Type: application/json" \
  -d '{
    "url": "https://jsonplaceholder.typicode.com/todos/1",
    "method": "GET"
  }'
```

O retorno e gravado na tabela `API_CONSUMOS` com URL, metodo, status HTTP, resposta e data/hora.

### Listar consumos registrados

```bash
curl "http://localhost:3000/consumos?limit=10"
```

## Estrutura

- `src/config.js`: leitura das variaveis de ambiente
- `src/db.js`: pool e helper de queries Firebird
- `src/apiConsumer.js`: consumo HTTP com timeout
- `src/server.js`: rotas Express
- `sql/schema.sql`: tabela de log de consumo
