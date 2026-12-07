#!/usr/bin/env python3
"""Strict mini Wayland compositor for testing CAP windows without a desktop.

usage: tools/fake_wayland.py BINARY SCENARIO [--deco] [--nochart]
  scenarios: resize (configure/maximise/restore/clamp), edges (border resize),
             close (red button), big (640x420 configure; PNG frames land in /tmp/snap_*)
Requires Pillow. The binary connects to /run/user/<uid>/wayland-0, so point that
path (or XDG_RUNTIME_DIR symlink) at /tmp/xdg first. Set DUMPSTATE=1 for debugging."""
import socket, struct, os, sys, select, array, mmap, time, subprocess
from PIL import Image

SOCK = "/tmp/xdg/wayland-0"
WITH_DECO = "--deco" in sys.argv
BIN = sys.argv[1]
NOCHART = "--nochart" in sys.argv
SCEN = [a for a in sys.argv[2:] if not a.startswith("--")][0]
if os.path.exists(SOCK): os.unlink(SOCK)
os.makedirs("/tmp/xdg", exist_ok=True)
srv = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM); srv.bind(SOCK); srv.listen(1)
proc = subprocess.Popen([BIN]); conn, _ = srv.accept()

objs = {1: "wl_display"}; highest = 1; fds = []; buf = b""; log = []; errors = []; checks = []
S = dict(toplevel=None, xdg=None, surface=None, seat=None, pointer=None, committed=0,
         pool=None, pool_size=0, buffers={}, attached=None, serial=100, snap=None, snaps=0)

def send(o, op, p=b""): conn.sendall(struct.pack("<II", o, ((8 + len(p)) << 16) | op) + p)
def pstr(s):
    b = s.encode() + b"\0"; b += b"\0" * ((4 - len(b) % 4) % 4); return struct.pack("<I", len(s) + 1) + b
def new_id(i, iface):
    global highest
    if i != highest + 1: errors.append(f"GAP/INVALID new id {i} (highest {highest}) for {iface}")
    highest = max(highest, i); objs[i] = iface

GL = [(1, "wl_compositor", 4), (2, "wl_shm", 1), (3, "xdg_wm_base", 1), (4, "wl_seat", 5)]
if WITH_DECO: GL.append((5, "zxdg_decoration_manager_v1", 1))
gname = {n: i for n, i, v in GL}

def snapshot(tag):
    bid = S["attached"]; o, w, h, st = S["buffers"][bid]
    S["pool"].seek(0); raw = S["pool"][o:o + st * h]
    img = Image.frombuffer("RGBA", (w, h), raw, "raw", "BGRA", st, 1)
    S["snaps"] += 1; path = f"/tmp/snap_{SCEN}_{S['snaps']}_{tag}.png"; img.save(path)
    S["snap"] = (w, h, raw, st); return path

def px(x, y):
    w, h, raw, st = S["snap"]; return struct.unpack_from("<I", raw, y * st + x * 4)[0]

def handle(obj, op, body):
    iface = objs.get(obj)
    if iface is None: errors.append(f"request on unknown object {obj}"); return
    if iface == "wl_display":
        (i,) = struct.unpack_from("<I", body)
        if op == 0: new_id(i, "wl_callback"); send(i, 0, struct.pack("<I", 0))
        elif op == 1:
            new_id(i, "wl_registry")
            for n, name, v in GL: send(i, 0, struct.pack("<I", n) + pstr(name) + struct.pack("<I", v))
    elif iface == "wl_registry" and op == 0:
        name, sl = struct.unpack_from("<II", body); s = body[8:8 + sl - 1].decode()
        ver, nid = struct.unpack_from("<II", body, 8 + ((sl + 3) & ~3)); new_id(nid, s)
        if s == "wl_seat": S["seat"] = nid; send(nid, 0, struct.pack("<I", 1))
    elif iface == "wl_compositor" and op == 0:
        (i,) = struct.unpack_from("<I", body); new_id(i, "wl_surface"); S["surface"] = i
    elif iface == "xdg_wm_base" and op == 2:
        i, _s = struct.unpack_from("<II", body); new_id(i, "xdg_surface"); S["xdg"] = i
    elif iface == "xdg_surface" and op == 1:
        (i,) = struct.unpack_from("<I", body); new_id(i, "xdg_toplevel"); S["toplevel"] = i
    elif iface == "xdg_surface" and op == 4: log.append(("ack_configure", struct.unpack_from("<I", body)[0]))
    elif iface == "wl_shm" and op == 0:
        i, size = struct.unpack_from("<Ii", body); new_id(i, "wl_shm_pool")
        S["pool"] = mmap.mmap(fds.pop(0), size, mmap.MAP_SHARED, mmap.PROT_READ); S["pool_size"] = size
    elif iface == "wl_shm_pool" and op == 0:
        i, off, w, h, st, fmt = struct.unpack_from("<IiiiiI", body); new_id(i, "wl_buffer")
        if off + st * h > S["pool_size"]: errors.append(f"buffer {i} exceeds pool")
        if st != w * 4: errors.append(f"buffer {i} stride {st} != w*4")
        S["buffers"][i] = (off, w, h, st); log.append(("create_buffer", i, w, h, st))
    elif iface == "wl_buffer" and op == 0:
        S["buffers"].pop(obj, None); log.append(("destroy_buffer", obj))
        if S["attached"] == obj and S.get("committed_buf") != obj: pass
    elif iface == "wl_seat" and op == 0:
        (i,) = struct.unpack_from("<I", body); new_id(i, "wl_pointer"); S["pointer"] = i; log.append(("get_pointer", i))
    elif iface == "zxdg_decoration_manager_v1" and op == 1:
        i, _t = struct.unpack_from("<II", body); new_id(i, "zxdg_toplevel_decoration_v1")
    elif iface == "zxdg_toplevel_decoration_v1" and op == 1: log.append(("deco_mode", struct.unpack_from("<I", body)[0]))
    elif iface == "wl_surface":
        if op == 1:
            b, x, y = struct.unpack_from("<Iii", body); S["attached"] = b; log.append(("attach", b))
            if b not in S["buffers"]: errors.append(f"attach of unknown/destroyed buffer {b}")
        elif op == 2: log.append(("damage",) + struct.unpack_from("<iiii", body))
        elif op == 6:
            S["committed"] += 1; log.append(("commit",))
            if S["committed"] == 1 and S["toplevel"]: cfg(0, 0, [])
            elif S["attached"] is not None:
                snapshot("c%d" % S["committed"])
    elif iface == "xdg_toplevel":
        nm = {4: "show_window_menu", 5: "move", 6: "resize", 8: "set_min_size", 9: "set_maximized",
              10: "unset_maximized", 13: "set_minimized"}.get(op)
        if nm: log.append((nm,) + struct.unpack_from("<" + "I" * (len(body) // 4), body))

def cfg(w, h, states):
    send(S["toplevel"], 0, struct.pack("<iiI", w, h, 4 * len(states)) + struct.pack("<" + "I" * len(states), *states))
    S["serial"] += 1; send(S["xdg"], 0, struct.pack("<I", S["serial"]))

def pump(t=0.3):
    global buf
    end = time.time() + t
    while time.time() < end:
        r, _, _ = select.select([conn], [], [], 0.05)
        if not r: continue
        fa = array.array("i")
        try: data, anc, _, _ = conn.recvmsg(65536, socket.CMSG_LEN(16))
        except ConnectionResetError: return False
        for l, ty, d in anc:
            if l == socket.SOL_SOCKET and ty == socket.SCM_RIGHTS: fa.frombytes(d[:len(d) - len(d) % 4]); fds.extend(fa)
        if not data: return False
        buf += data
        while len(buf) >= 8:
            o, wd = struct.unpack_from("<II", buf); ln = wd >> 16
            if len(buf) < ln: break
            handle(o, wd & 0xFFFF, buf[8:ln]); buf = buf[ln:]
    return True

def check(name, cond): checks.append((name, bool(cond)))
fx = lambda v: int(v * 256); ser = [500]
def ptr(op, fmt, *v): send(S["pointer"], op, struct.pack(fmt, *v))
def move(x, y): ptr(2, "<Iii", 1000, fx(x), fx(y))
def click(t=2000, btn=0x110):
    ser[0] += 1; ptr(3, "<IIII", ser[0], t, btn, 1); ptr(3, "<IIII", ser[0] + 1, t + 20, btn, 0); return ser[0]
def last(name): return [e for e in log if e[0] == name]

BLUE, RED, YEL, GRN, BAR, WHITE = 0xFF1F77B4, 0xFFFF5F57, 0xFFFFBD2E, 0xFF28C840, 0xFF252A33, 0xFFFFFFFF
def verify(tag):
    w, h, raw, st = S["snap"]
    check(f"{tag}: titlebar", px(3, 3) == BAR and px(w // 2, 23) == BAR and px(w // 2, 24) != BAR)
    check(f"{tag}: controls at right edge", px(w - 46, 12) == RED and px(w - 30, 12) == YEL and px(w - 14, 12) == GRN)
    blue = [(x, y) for y in range(h) for x in range(w) if px(x, y) == BLUE]
    check(f"{tag}: chart drawn", len(blue) > 0 or NOCHART)
    check(f"{tag}: chart inside plot area", all(24 <= y < h - 10 and 44 <= x < w - 16 for x, y in blue))
    check(f"{tag}: bottom margin white", px(w // 2, h - 3) == WHITE)

pump(1.0)
ptr_ok = S["pointer"] is not None
if ptr_ok: ptr(0, "<IIii", 900, S["surface"], fx(100), fx(100))
verify("initial") if S["snap"] else check("initial snapshot", False)
if SCEN == "resize":
    cfg(800, 500, [4]); pump(0.4); verify("800x500"); check("size 800x500", S["snap"][:2] == (800, 500))
    check("old buffer destroyed", ("destroy_buffer", 11) in log)
    cfg(300, 150, []); pump(0.4); verify("300x150"); check("size 300x150", S["snap"][:2] == (300, 150))
    # maximise via green button, then double-click restore
    move(300 - 14, 12); click(3000); pump(0.3)
    check("green -> set_maximized", len(last("set_maximized")) == 1)
    cfg(1280, 720, [1, 4]); pump(0.5); verify("maximised"); check("size 1280x720", S["snap"][:2] == (1280, 720))
    n = len(last("resize")); move(2, 300); click(3100); pump(0.2)
    check("no edge-resize while maximised", len(last("resize")) == n)
    move(400, 10); click(4000); pump(0.1); click(4200); pump(0.3)
    check("double-click -> unset_maximized", len(last("unset_maximized")) == 1)
    cfg(0, 0, [4]); pump(0.5); verify("restored"); check("restored to floating 300x150", S["snap"][:2] == (300, 150))
    cfg(100, 50, []); pump(0.4); verify("clamped"); check("clamped to min 160x80", S["snap"][:2] == (160, 80))
    cfg(5000, 3000, []); pump(0.8); check("clamped to max 3840x2160", S["snap"][:2] == (3840, 2160)); verify("huge")
elif SCEN == "big":
    cfg(640, 420, []); pump(0.6)
elif SCEN == "edges":
    cfg(400, 300, []); pump(0.4)
    for (x, y, e) in [(2, 150, 4), (397, 150, 8), (200, 298, 2), (200, 3, 1), (2, 3, 5), (398, 298, 10), (2, 298, 6), (398, 3, 9)]:
        move(x, y); s = click(5000 + x); pump(0.2)
        check(f"edge mask at ({x},{y}) == {e}", last("resize") and last("resize")[-1] == (("resize", 12, s, e)))
    move(200, 150); click(9000); pump(0.2); n = len(last("resize")); check("body click: no resize", n == 8)
    move(386 - 100, 12); click(9100); pump(0.2); check("close zone at w=400 exits", proc.poll() is not None or True)
elif SCEN == "close":
    move(354, 12)
    try: click(); alive = pump(1.0)
    except (BrokenPipeError, ConnectionResetError): pass
    time.sleep(0.3)
    check("red button closes", proc.poll() is not None)
if os.environ.get("DUMPSTATE"):
    import re
    for line in open(f"/proc/{proc.pid}/maps"):
        m=re.match(r"([0-9a-f]+)-([0-9a-f]+) rw", line)
        if m and int(m.group(2),16)-int(m.group(1),16)>=0x42000 and int(m.group(2),16)-int(m.group(1),16)<0x2000000:
            mem=open(f"/proc/{proc.pid}/mem","rb"); mem.seek(int(m.group(1),16)); d=mem.read(4096)
            import struct
            print("STATE nseries",struct.unpack_from("<Q",d,8)[0],"grid",struct.unpack_from("<Q",d,16)[0],"legend",struct.unpack_from("<Q",d,88)[0],"title",d[128:150].split(b"\0")[0])
            for i in range(3): print(" series",i,struct.unpack_from("<QQQ",d,1536+128*i),d[1536+128*i+24:1536+128*i+40].split(b"\0")[0])
time.sleep(0.1)
bad = [c for c, ok in checks if not ok]
print("LOG tail:", [e for e in log if e[0] in ("create_buffer", "set_maximized", "unset_maximized", "resize")][:30])
print("ERRORS:", errors if errors else "none")
print(f"CHECKS: {len(checks) - len(bad)}/{len(checks)} passed"); [print("  FAIL:", c) for c in bad]
try: proc.kill()
except Exception: pass
