const { apiTimeoutMs } = require('./config');

const BODY_METHODS = new Set(['POST', 'PUT', 'PATCH', 'DELETE']);

function assertHttpUrl(value) {
  let parsed;

  try {
    parsed = new URL(value);
  } catch (error) {
    throw new Error('Informe uma URL valida para consumo da API.');
  }

  if (!['http:', 'https:'].includes(parsed.protocol)) {
    throw new Error('A URL deve usar http ou https.');
  }

  return parsed.toString();
}

async function parseResponse(response) {
  const contentType = response.headers.get('content-type') || '';
  const text = await response.text();

  if (!text) {
    return null;
  }

  if (contentType.includes('application/json')) {
    try {
      return JSON.parse(text);
    } catch (error) {
      return text;
    }
  }

  return text;
}

async function consumeApi({ url, method = 'GET', headers = {}, body }) {
  const normalizedUrl = assertHttpUrl(url);
  const normalizedMethod = method.toUpperCase();
  const controller = new AbortController();
  const timeout = setTimeout(() => controller.abort(), apiTimeoutMs);

  const request = {
    method: normalizedMethod,
    headers: {
      Accept: 'application/json',
      ...headers,
    },
    signal: controller.signal,
  };

  if (BODY_METHODS.has(normalizedMethod) && body !== undefined) {
    request.headers['Content-Type'] = request.headers['Content-Type'] || 'application/json';
    request.body = typeof body === 'string' ? body : JSON.stringify(body);
  }

  try {
    const response = await fetch(normalizedUrl, request);
    const responseBody = await parseResponse(response);

    return {
      ok: response.ok,
      status: response.status,
      statusText: response.statusText,
      body: responseBody,
    };
  } finally {
    clearTimeout(timeout);
  }
}

function toDatabaseText(value) {
  const text = typeof value === 'string' ? value : JSON.stringify(value);

  if (!text) {
    return null;
  }

  return text.slice(0, 8191);
}

module.exports = {
  consumeApi,
  toDatabaseText,
};
