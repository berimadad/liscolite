import uvicorn
from fastapi import FastAPI, HTTPException, Request
from fastapi.middleware.cors import CORSMiddleware

from .config import HOST, PORT, TOKEN
from .api import discovery as discovery_api
from .api import scan as scan_api
from .api import services as services_api
from .api import exploits as exploits_api
from .api import crack as crack_api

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


def _stub_response():
    return {
        "ok": False,
        "data": None,
        "error": {"code": "NOT_IMPLEMENTED", "message": "Coming in a later Part"},
    }


_STUB_PATHS = [
    "/trace",
    "/sessions",
    "/mitm/start",
    "/forge",
]

for _path in _STUB_PATHS:
    app.post(_path)(_stub_response)


app.include_router(discovery_api.router)
app.include_router(scan_api.router)
app.include_router(services_api.router)
app.include_router(exploits_api.router)
app.include_router(crack_api.router)


if __name__ == "__main__":
    print(f"\n🔑 Liscolite token: {TOKEN}\n")
    uvicorn.run(app, host=HOST, port=PORT)
