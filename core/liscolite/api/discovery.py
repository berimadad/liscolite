from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from ..engines.nmap_engine import discover

router = APIRouter()


@router.websocket("/ws/discovery")
async def discovery_ws(ws: WebSocket):
    await ws.accept()
    try:
        await ws.send_json({"type": "started"})
        async for device in discover():
            await ws.send_json({"type": "device", "device": device})
        await ws.send_json({"type": "done"})
    except WebSocketDisconnect:
        pass
    except Exception as e:
        await ws.send_json({"type": "error", "message": str(e)})
    finally:
        try:
            await ws.close()
        except Exception:
            pass
