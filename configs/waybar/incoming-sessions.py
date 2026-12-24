"""Report active and recently closed TCP peers whose local endpoint matches a listener."""

import ipaddress
import select
import time
import socket
import sys
from collections import deque
from pathlib import Path

HISTORY_LIMIT = 100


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
    connections = []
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
            elif state in ("01", "06"):  # ESTABLISHED or TIME_WAIT
                connections.append((table, endpoint(local), endpoint(peer), state))

    active = []
    recent = []
    for table, (ip, port), (peer, peer_port), state in connections:
        if peer.is_loopback:
            continue
        if (table, ip, port) not in listeners and (table, None, port) not in listeners:
            continue
        try:
            service = f" ({socket.getservbyport(port, 'tcp')})"
        except OSError:
            service = ""
        lines = active if state == "01" else recent
        lines.append(f"{display(peer, peer_port)} → {display(ip, port)}{service}")
    return sorted(active), sorted(recent)


def history_section(title, history, start, end):
    """Render the events in (start, end], including a count for evicted rows."""
    rows = [row for number, row in history if start < number <= end]
    omitted = end - start - len(rows)
    if omitted:
        rows.insert(0, f"{omitted} older record(s) omitted")
    return "\n".join([title, *rows])


def monitor():
    previous = set()
    history = deque(maxlen=HISTORY_LIMIT)
    generation = 0
    previous_ack = 0
    acknowledged = 0
    while True:
        try:
            active, recent = sessions()
            visible = set(active + recent)
            for peer in sorted(visible - previous):
                generation += 1
                history.append((generation, f"{time.strftime('%H:%M:%S')}  {peer}"))
            previous = visible
            sections = []
            if active:
                sections.append("Active incoming TCP sessions\n" + "\n".join(active))
            if generation > acknowledged:
                sections.append(history_section("Unread activity", history, acknowledged, generation))
            if acknowledged > previous_ack:
                sections.append(history_section("Last acknowledged", history, previous_ack, acknowledged))
            tooltip = "\n\n".join(sections) or "No incoming TCP sessions"
            state = "active" if generation > acknowledged else "idle"
        except OSError as error:
            state = "unavailable"
            tooltip = f"Cannot read TCP sessions: {error.strerror}"
        # One line per update. Endpoint text contains no backslash escapes.
        print(f"{state}\t{generation}\t" + tooltip.replace("\n", r"\n"), flush=True)
        ready, _, _ = select.select([sys.stdin], [], [], 1)
        if ready:
            reply = sys.stdin.readline()
            if not reply:
                return
            # A hover can refer to an older tooltip while new activity arrives.
            number = int(reply)
            if acknowledged < number <= generation:
                previous_ack, acknowledged = acknowledged, number


if __name__ == "__main__":
    monitor()
