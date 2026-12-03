import os
import secrets
from pathlib import Path

TOKEN_DIR = Path.home() / ".liscolite"
TOKEN_FILE = TOKEN_DIR / "token"


def get_token() -> str:
    TOKEN_DIR.mkdir(exist_ok=True)
    if TOKEN_FILE.exists():
        return TOKEN_FILE.read_text().strip()
    token = secrets.token_urlsafe(32)
    TOKEN_FILE.write_text(token)
    return token


TOKEN = get_token()
HOST = os.getenv("LISCOLITE_HOST", "127.0.0.1")
PORT = int(os.getenv("LISCOLITE_PORT", "8765"))