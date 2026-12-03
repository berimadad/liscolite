from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from ..engines.nmap_engine import inspect_services

router = APIRouter()


@router.websocket("/ws/services")
async def services_ws(ws: WebSocket, target: str, ports: str = "1-1000"):
    await ws.accept()
    try:
        await ws.send_json({"type": "started", "target": target})
        count = 0
        async for svc in inspect_services(target, ports=ports):
            await ws.send_json({"type": "service", "service": svc})
            count += 1
        await ws.send_json({"type": "done", "count": count})
    except WebSocketDisconnect:
        pass
    except Exception as e:
        await ws.send_json({"type": "error", "message": str(e)})
    finally:
        try:
            await ws.close()
        except Exception:
            pass
