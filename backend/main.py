import os
from contextlib import contextmanager
import psycopg
from fastapi import FastAPI, HTTPException

DB = dict(
    host=os.getenv("DATABASE_HOST", "database"),
    port=int(os.getenv("DATABASE_PORT", "5432")),
    dbname=os.getenv("DATABASE_NAME", "easypanel_demo"),
    user=os.getenv("DATABASE_USER", "demo"),
    password=os.environ["DATABASE_PASSWORD"],
    connect_timeout=5,
)
app = FastAPI(title="EasyPanel Demo API")

@contextmanager
def connection():
    conn = psycopg.connect(**DB)
    try:
        yield conn
    finally:
        conn.close()

@app.on_event("startup")
def startup():
    print("[STARTUP] EasyPanel Demo API iniciada.", flush=True)
    print(f"[STARTUP] PostgreSQL configurado em {DB['host']}:{DB['port']}.", flush=True)

@app.get("/health")
def health():
    try:
        with connection() as conn:
            conn.execute("SELECT 1")
        return {"status": "healthy", "database": "connected"}
    except Exception as exc:
        raise HTTPException(status_code=503, detail=f"Database unavailable: {exc}")

@app.get("/api/records")
def records():
    try:
        with connection() as conn:
            rows = conn.execute(
                "SELECT id, name, department, city, created_at FROM demo_records ORDER BY id"
            ).fetchall()
        return [
            {"id": r[0], "name": r[1], "department": r[2], "city": r[3],
             "created_at": r[4].isoformat()}
            for r in rows
        ]
    except Exception as exc:
        print(f"[ERROR] Falha consultando registros: {exc}", flush=True)
        raise HTTPException(status_code=500, detail="Could not fetch records")

@app.get("/api/stats")
def stats():
    with connection() as conn:
        count = conn.execute("SELECT COUNT(*) FROM demo_records").fetchone()[0]
    return {"records": count}
