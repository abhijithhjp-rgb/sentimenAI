import { openDB } from "idb";

const DB_NAME = "sentimentai-history";
const DB_VERSION = 1;
const STORE_NAME = "analyses";
const PAGE_LIMIT = 10;

let dbPromise;

export function getDB() {
  if (!dbPromise) {
    dbPromise = openDB(DB_NAME, DB_VERSION, {
      upgrade(db) {
        if (!db.objectStoreNames.contains(STORE_NAME)) {
          const store = db.createObjectStore(STORE_NAME, {
            keyPath: "id",
            autoIncrement: true
          });

          store.createIndex("createdAt", "createdAt");
        }
      }
    });
  }

  return dbPromise;
}

export async function saveAnalysis(record) {
  const db = await getDB();

  return db.add(STORE_NAME, {
    ...record,
    createdAt: new Date().toISOString()
  });
}

export async function getHistoryPage(limit = PAGE_LIMIT, lastId = null) {
  const db = await getDB();

  const tx = db.transaction("analyses", "readonly");

  const range = lastId === null
    ? undefined
    : IDBKeyRange.upperBound(lastId, true);

  let cursor = await tx.store.openCursor(range, "prev");

  const records = [];

  // Fetch one extra record to determine whether another page exists
  while (cursor && records.length < limit + 1) {
    records.push(cursor.value);
    cursor = await cursor.continue();
  }

  const hasMore = records.length > limit;

  await tx.done;

  return {
    records: records.slice(0, limit),
    hasMore
  };
}

export async function deleteAnalysis(id) {
    const db = await getDB();

    return db.delete("analyses", id);
}

export async function clearHistory() {
    const db = await getDB();

    return db.clear("analyses");
}

export async function countHistory() {
  const db = await getDB();

  return db.count("analyses");
}