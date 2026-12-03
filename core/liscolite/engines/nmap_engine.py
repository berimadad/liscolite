"""nmap wrapper for discovery and port scanning (python-nmap 0.7.x compatible)."""

import ipaddress
import nmap
import socket
from datetime import datetime, timezone
from typing import AsyncIterator


def local_subnet() -> str:
    """Return this machine's primary LAN subnet in CIDR form."""
    try:
        s = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
        s.connect(("8.8.8.8", 80))
        local_ip = s.getsockname()[0]
        s.close()
        net = ipaddress.ip_network(f"{local_ip}/24", strict=False)
        return str(net)
    except Exception:
        return "192.168.1.0/24"


def _now_iso() -> str:
    return datetime.now(timezone.utc).isoformat()


async def discover(subnet: str | None = None) -> AsyncIterator[dict]:
    """Yield one device dict per host found on the subnet."""
    target = subnet or local_subnet()
    nm = nmap.PortScanner()
    nm.scan(hosts=target, arguments="-sn -PE -n")

    for host in nm.all_hosts():
        try:
            info = nm[host]
            addrs = info.get("addresses", {})
            hostnames = info.get("hostnames", [])
            primary_name = ""
            if hostnames:
                primary_name = hostnames[0].get("name", "") or ""
            yield {
                "ip": host,
                "mac": addrs.get("mac", ""),
                "hostname": primary_name,
                "vendor": info.get("vendor", {}).get(addrs.get("mac", ""), ""),
                "os_guess": "",
                "last_seen": _now_iso(),
            }
        except Exception:
            continue


async def scan_ports(
    target: str,
    ports: str = "1-1000",
    syn: bool = True,
) -> AsyncIterator[dict]:
    """Yield one dict per open port on the target."""
    nm = nmap.PortScanner()
    args = f"{'-sS' if syn else '-sT'} -Pn -n --open -p {ports}"
    try:
        nm.scan(hosts=target, arguments=args)
    except nmap.PortScannerError as e:
        if "requires root" in str(e).lower() or "requires admin" in str(e).lower():
            args = f"-sT -Pn -n --open -p {ports}"
            nm.scan(hosts=target, arguments=args)
        else:
            raise

    if target not in nm.all_hosts():
        return

    for proto in nm[target].all_protocols():
        if proto != "tcp":
            continue
        for port in sorted(nm[target][proto].keys()):
            info = nm[target][proto][port]
            if info.get("state") != "open":
                continue
            yield {
                "port": port,
                "state": info.get("state", "unknown"),
                "service": info.get("name", ""),
                "version": f"{info.get('product', '')} {info.get('version', '')}".strip(),
            }


async def inspect_services(
    target: str,
    ports: str = "1-1000",
) -> AsyncIterator[dict]:
    """Yield per-port service detection results using nmap -sV -O -sC.

    Each yielded dict matches the ServiceResult model:
    { port, service, version, os_guess, scripts: [..] }
    """
    nm = nmap.PortScanner()
    args = f"-sV -O -sC -Pn -n --open -p {ports}"
    try:
        nm.scan(hosts=target, arguments=args)
    except nmap.PortScannerError as e:
        msg = str(e).lower()
        if "requires root" in msg or "requires admin" in msg:
            # OS detection requires admin; retry without -O
            args = f"-sV -sC -Pn -n --open -p {ports}"
            nm.scan(hosts=target, arguments=args)
        else:
            raise

    if target not in nm.all_hosts():
        return

    host_os = ""
    try:
        osmatch = nm[target].get("osmatch", [])
        if osmatch:
            host_os = osmatch[0].get("name", "")
    except Exception:
        pass

    for proto in nm[target].all_protocols():
        if proto != "tcp":
            continue
        for port in sorted(nm[target][proto].keys()):
            info = nm[target][proto][port]
            if info.get("state") != "open":
                continue

            service = info.get("name", "") or ""
            product = info.get("product", "") or ""
            version = info.get("version", "") or ""
            extra = info.get("extrainfo", "") or ""
            version_str = " ".join(p for p in [product, version, extra] if p).strip()

            scripts: list[str] = []
            for script_name, script_out in (info.get("script") or {}).items():
                short = script_out.replace("\n", " ").strip()
                if len(short) > 160:
                    short = short[:157] + "..."
                scripts.append(f"{script_name}: {short}")

            yield {
                "port": port,
                "service": service,
                "version": version_str,
                "os_guess": host_os or None,
                "scripts": scripts,
            }
