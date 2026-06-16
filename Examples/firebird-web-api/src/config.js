require('dotenv').config();

function readInteger(name, defaultValue) {
  const value = process.env[name];

  if (value === undefined || value === '') {
    return defaultValue;
  }

  const parsed = Number.parseInt(value, 10);

  if (Number.isNaN(parsed)) {
    throw new Error(`A variavel ${name} deve ser um numero inteiro.`);
  }

  return parsed;
}

function required(name) {
  const value = process.env[name];

  if (!value) {
    throw new Error(`Configure a variavel obrigatoria ${name}.`);
  }

  return value;
}

const firebird = {
  host: process.env.FIREBIRD_HOST || '127.0.0.1',
  port: readInteger('FIREBIRD_PORT', 3050),
  database: required('FIREBIRD_DATABASE'),
  user: process.env.FIREBIRD_USER || 'SYSDBA',
  password: process.env.FIREBIRD_PASSWORD || 'masterkey',
  role: process.env.FIREBIRD_ROLE || undefined,
  pageSize: readInteger('FIREBIRD_PAGE_SIZE', 4096),
  encoding: process.env.FIREBIRD_ENCODING || 'UTF8',
  lowercase_keys: process.env.FIREBIRD_LOWERCASE_KEYS === 'true',
  poolSize: readInteger('FIREBIRD_POOL_SIZE', 5),
};

module.exports = {
  port: readInteger('PORT', 3000),
  apiTimeoutMs: readInteger('API_TIMEOUT_MS', 15000),
  firebird,
};
