import uvicorn
from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware

from .config import HOST, PORT, TOKEN

app = FastAPI(title="Liscolite Core", version="0.1.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.middleware("http")
async def auth(request: Request, call_next):
    if request.url.path == "/health":
        return await call_next(request)
    if request.headers.get("Authorization") != f"Bearer {TOKEN}":
        raise HTTPException(status_code=401, detail="Invalid token")
    return await call_next(request)


@app.get("/health")
def health():
    return {"ok": True, "data": {"status": "ok", "version": "0.1.0"}, "error": None}


def _stub(*args, **kwargs):
    return {
        "ok": False,
        "data": None,
        "error": {"code": "NOT_IMPLEMENTED", "message": "Coming in a later Part"},
    }


for _path in [
    "/discovery/devices",
    "/trace",
    "/scan",
    "/services",
    "/exploits",
    "/crack",
    "/sessions",
    "/mitm/start",
    "/forge",
]:
    app.post(_path)(_stub)


if __name__ == "__main__":
    print(f"\n🔑 Liscolite token: {TOKEN}\n")
    uvicorn.run(app, host=HOST, port=PORT)