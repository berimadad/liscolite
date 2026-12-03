from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from ..engines.nmap_engine import scan_ports

router = APIRouter()


@router.websocket("/ws/scan")
async def scan_ws(ws: WebSocket, target: str, ports: str = "1-1000", syn: bool = True):
    await ws.accept()
    try:
        await ws.send_json({"type": "started", "target": target})
        count = 0
        async for port in scan_ports(target, ports=ports, syn=syn):
            await ws.send_json({"type": "port", "port": port})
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
