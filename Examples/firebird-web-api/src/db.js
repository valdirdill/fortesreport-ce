const Firebird = require('node-firebird');
const { firebird } = require('./config');

const { poolSize, ...connectionOptions } = firebird;
const pool = Firebird.pool(poolSize, connectionOptions);

function getConnection() {
  return new Promise((resolve, reject) => {
    pool.get((error, database) => {
      if (error) {
        reject(error);
        return;
      }

      resolve(database);
    });
  });
}

async function query(sql, params = []) {
  const database = await getConnection();

  try {
    return await new Promise((resolve, reject) => {
      database.query(sql, params, (error, result) => {
        if (error) {
          reject(error);
          return;
        }

        resolve(result);
      });
    });
  } finally {
    database.detach();
  }
}

async function ping() {
  const [row] = await query('SELECT 1 AS OK FROM RDB$DATABASE');
  return row;
}

function closePool() {
  return new Promise((resolve, reject) => {
    pool.destroy((error) => {
      if (error) {
        reject(error);
        return;
      }

      resolve();
    });
  });
}

module.exports = {
  closePool,
  ping,
  query,
};
