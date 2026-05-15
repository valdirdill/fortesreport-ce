# Dext + FireDAC + Firebird (Delphi)

Exemplo de servidor REST em Delphi usando:

- Dext Framework (Minimal APIs)
- FireDAC
- Firebird

## Endpoints

- `GET /health`
- `GET /api/clientes`
- `GET /api/clientes/{id}`

## Estrutura esperada da tabela

O exemplo usa a consulta:

```sql
select ID, NOME, EMAIL from CLIENTES
```

Crie/adapte a tabela conforme seu banco.

## Configuracao

Edite o arquivo `appsettings.json`:

```json
{
  "firebird": {
    "host": "127.0.0.1",
    "port": 3050,
    "database": "C:/dados/EXEMPLO.FDB",
    "username": "SYSDBA",
    "password": "masterkey",
    "charset": "UTF8"
  }
}
```

## Como usar no Delphi

1. Adicione as units do Dext no `Library Path`.
2. Garanta que os pacotes FireDAC e driver Firebird estejam disponiveis.
3. Compile o arquivo `DextFirebirdServer.dpr`.
4. Execute e teste os endpoints.

## Testes rapidos com curl

```bash
curl http://localhost:8080/health
curl http://localhost:8080/api/clientes
curl http://localhost:8080/api/clientes/1
```

## Observacoes

- As queries usam parametro no endpoint por ID para evitar SQL injection.
- Troque nome de tabela/campos conforme seu schema real.
- Para producao, adicione autenticacao, log e tratamento de erros mais detalhado.
