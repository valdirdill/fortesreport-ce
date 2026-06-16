const express = require('express');
const { port } = require('./config');
const { closePool, ping, query } = require('./db');
const { consumeApi, toDatabaseText } = require('./apiConsumer');

const app = express();

app.use(express.json({ limit: '1mb' }));

app.get('/health', async (request, response, next) => {
  try {
    await ping();
    response.json({ status: 'ok', database: 'connected' });
  } catch (error) {
    next(error);
  }
});

app.get('/clientes', async (request, response, next) => {
  const limit = Math.min(Number.parseInt(request.query.limit || '50', 10), 500);
  const safeLimit = Number.isNaN(limit) || limit <= 0 ? 50 : limit;

  try {
    const rows = await query(
      `SELECT FIRST ${safeLimit} ID, NOME, EMAIL FROM CLIENTES ORDER BY ID`,
    );

    response.json({ data: rows });
  } catch (error) {
    next(error);
  }
});

app.get('/consumos', async (request, response, next) => {
  const limit = Math.min(Number.parseInt(request.query.limit || '50', 10), 500);
  const safeLimit = Number.isNaN(limit) || limit <= 0 ? 50 : limit;

  try {
    const rows = await query(
      `SELECT FIRST ${safeLimit} ID, URL, METODO, STATUS_HTTP, CRIADO_EM
       FROM API_CONSUMOS
       ORDER BY ID DESC`,
    );

    response.json({ data: rows });
  } catch (error) {
    next(error);
  }
});

app.post('/consumir-api', async (request, response, next) => {
  const { url, method = 'GET', headers, body } = request.body || {};

  try {
    const apiResponse = await consumeApi({ url, method, headers, body });

    await query(
      `INSERT INTO API_CONSUMOS (URL, METODO, STATUS_HTTP, RESPOSTA, CRIADO_EM)
       VALUES (?, ?, ?, ?, CURRENT_TIMESTAMP)`,
      [
        url,
        method.toUpperCase(),
        apiResponse.status,
        toDatabaseText(apiResponse.body),
      ],
    );

    response.status(apiResponse.ok ? 200 : 502).json({
      consumed: apiResponse.ok,
      status: apiResponse.status,
      statusText: apiResponse.statusText,
      body: apiResponse.body,
    });
  } catch (error) {
    next(error);
  }
});

app.use((error, request, response, next) => {
  const statusCode = error.message && error.message.includes('URL') ? 400 : 500;

  response.status(statusCode).json({
    error: error.message || 'Erro interno no servidor.',
  });
});

const server = app.listen(port, () => {
  console.log(`API Firebird ouvindo na porta ${port}`);
});

async function shutdown() {
  server.close(async () => {
    await closePool();
    process.exit(0);
  });
}

process.on('SIGINT', shutdown);
process.on('SIGTERM', shutdown);
