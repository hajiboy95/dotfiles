#!/usr/bin/env python3
"""Tailscale for StableBar, after sketchybar/items/tailscale.lua.

tailscale.py status       widget output: state, active exit node,
                          `lists.nodes` (exit-node peers)
tailscale.py toggle       connect / disconnect
tailscale.py exit IP      route through IP; "" routes directly
"""

import json
import os
import shutil
import subprocess
import sys

SELF = os.path.abspath(__file__)


def tailscale(*args, timeout=8):
    return subprocess.run(
        ["tailscale", *args], capture_output=True, text=True, timeout=timeout
    )


def status():
    if not shutil.which("tailscale"):
        return {"text": "", "hidden": True}
    try:
        data = json.loads(tailscale("status", "--json").stdout)
    except (ValueError, subprocess.SubprocessError, OSError):
        return {"text": "", "hidden": True}
    up = data.get("BackendState") == "Running"
    peers = list((data.get("Peer") or {}).values())
    active = (
        next((p.get("HostName", "") for p in peers if p.get("ExitNode")), "")
        if up
        else ""
    )
    nodes = []
    for peer in peers:
        if not (up and peer.get("ExitNodeOption")):
            continue
        host = peer.get("HostName", "")
        ip = (peer.get("TailscaleIPs") or [""])[0]
        # The ticked node again: route directly instead.
        target = "" if host == active else ip
        nodes.append(
            {
                "host": host,
                "tick": "✓" if host == active else "",
                "online": "1" if peer.get("Online") else "",
                "command": f"'{SELF}' exit '{target}'",
            }
        )
    return {
        "text": active,
        "state": "active" if up else "muted",
        "fields": {
            "exit": active,
            "toggleTitle": "Disconnect" if up else "Connect",
            "exitHeader": "Exit node" if nodes else "",
        },
        "lists": {"nodes": nodes},
    }


def main():
    verb = sys.argv[1] if len(sys.argv) > 1 else "status"
    if verb == "status":
        print(json.dumps(status()))
    elif verb == "toggle":
        if status().get("state") == "active":
            tailscale("down")
        # `up` refuses when the last `up` used flags it doesn't repeat;
        # the app then takes over.
        elif tailscale("up", timeout=15).returncode != 0:
            subprocess.run(["open", "-a", "Tailscale"])
    elif verb == "exit":
        target = sys.argv[2] if len(sys.argv) > 2 else ""
        tailscale("set", f"--exit-node={target}")
    else:
        sys.exit(1)


if __name__ == "__main__":
    main()
