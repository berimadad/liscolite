import json
import socket
from fastapi import APIRouter, WebSocket, WebSocketDisconnect
from ..engines.cracker_engine import crack_login

router = APIRouter()


@router.websocket("/ws/crack/check")
async def check_ws(ws: WebSocket, target: str, port: int = 22):
    await ws.accept()
    try:
        result = await _probe_port(target, port)
        await ws.send_json(
            {
                "type": "result",
                "target": target,
                "port": port,
                "open": result["open"],
                "error": result.get("error"),
            }
        )
    except Exception as e:
        await ws.send_json({"type": "error", "message": str(e)})
    finally:
        try:
            await ws.close()
        except Exception:
            pass


async def _probe_port(host: str, port: int, timeout: float = 2.0):
    import asyncio

    loop = asyncio.get_event_loop()

    def _blocking():
        try:
            s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
            s.settimeout(timeout)
            s.connect((host, port))
            s.close()
            return {"open": True}
        except socket.timeout:
            return {"open": False, "error": "timeout"}
        except ConnectionRefusedError:
            return {"open": False, "error": "refused"}
        except Exception as e:
            return {"open": False, "error": str(e)}

    return await loop.run_in_executor(None, _blocking)


@router.websocket("/ws/crack")
async def crack_ws(
    ws: WebSocket,
    target: str,
    service: str = "ssh",
    port: int | None = None,
    url: str | None = None,
    template: str | None = None,
):
    """Brute-force endpoint.

    `template` is a JSON string for HTTP-Form mode:
      {
        "user_field": "username",
        "pass_field": "password",
        "success_type": "contains",   # contains | status | redirect
        "success_value": "dashboard"
      }
    """
    await ws.accept()
    try:
        check_port = port or {
            "ssh": 22,
            "ftp": 21,
            "smb": 445,
            "http": 80,
            "rdp": 3389,
        }.get(service, 22)

        await ws.send_json(
            {
                "type": "started",
                "target": target,
                "service": service,
                "port": check_port,
            }
        )

        probe = await _probe_port(target, check_port)
        if not probe["open"]:
            await ws.send_json(
                {
                    "type": "error",
                    "message": f"Port {check_port} ({service.upper()}) is not open "
                    f"on {target}. Reason: {probe.get('error', 'unknown')}. "
                    f"Try a different service or run Port Scan.",
                }
            )
            return

        await ws.send_json({"type": "port_open", "port": check_port})

        tmpl = None
        if template:
            try:
                tmpl = json.loads(template)
            except Exception:
                await ws.send_json(
                    {
                        "type": "error",
                        "message": "Invalid template JSON",
                    }
                )
                return

        count = 0
        found = False
        async for attempt in crack_login(
            target, service, port=check_port, url=url, template=tmpl
        ):
            await ws.send_json({"type": "attempt", "attempt": attempt})
            count += 1
            if attempt.get("success"):
                found = True
                break
        await ws.send_json(
            {
                "type": "done",
                "count": count,
                "found": found,
            }
        )
    except WebSocketDisconnect:
        pass
    except Exception as e:
        await ws.send_json({"type": "error", "message": str(e)})
    finally:
        try:
            await ws.close()
        except Exception:
            pass
