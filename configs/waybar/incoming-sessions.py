"""Report established TCP peers whose local endpoint matches a listener."""

import ipaddress
import json
import socket
import sys
from pathlib import Path


def endpoint(field):
    address, port = field.split(":")
    # procfs prints each 32-bit address word in host byte order.
    packed = b"".join(
        int(address[i:i + 8], 16).to_bytes(4, sys.byteorder)
        for i in range(0, len(address), 8)
    )
    ip = ipaddress.ip_address(packed)
    if isinstance(ip, ipaddress.IPv6Address) and ip.ipv4_mapped:
        ip = ip.ipv4_mapped
    return ip, int(port, 16)


def display(ip, port):
    return f"[{ip}]:{port}" if ip.version == 6 else f"{ip}:{port}"


def sessions():
    listeners = set()
    established = []
    for table in ("tcp", "tcp6"):
        try:
            rows = Path("/proc/net", table).read_text().splitlines()[1:]
        except FileNotFoundError:
            if table == "tcp6":
                continue
            raise
        for row in rows:
            _, local, peer, state, *_ = row.split()
            if state == "0A":  # LISTEN
                ip, port = endpoint(local)
                listeners.add((table, None if ip.is_unspecified else ip, port))
            elif state == "01":  # ESTABLISHED
                established.append((table, endpoint(local), endpoint(peer)))

    lines = []
    for table, (ip, port), (peer, peer_port) in established:
        if peer.is_loopback:
            continue
        if (table, ip, port) not in listeners and (table, None, port) not in listeners:
            continue
        try:
            service = f" ({socket.getservbyport(port, 'tcp')})"
        except OSError:
            service = ""
        lines.append(f"{display(peer, peer_port)} → {display(ip, port)}{service}")
    return sorted(lines)


if __name__ == "__main__":
    try:
        peers = sessions()
        state = "active" if peers else "idle"
        tooltip = "Incoming TCP sessions\n" + "\n".join(peers) if peers else "No incoming TCP sessions"
    except OSError as error:
        state = "unavailable"
        tooltip = f"Cannot read TCP sessions: {error.strerror}"
    print(json.dumps({"text": "", "class": state, "tooltip": tooltip}))
