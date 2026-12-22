# Reads the reason of a crash out of a Windows minidump: exception, thread, module, crashpad notes.
import struct, sys
data = open(sys.argv[1], "rb").read()
sig, ver, count, rva, *_ = struct.unpack_from("<IIIIII", data, 0)
streams = {}
for i in range(count):
    kind, size, at = struct.unpack_from("<III", data, rva + 12 * i)
    streams.setdefault(kind, (size, at))
print("streams", sorted(streams))
def text(at):
    n = struct.unpack_from("<I", data, at)[0]
    return data[at + 4:at + 4 + n].decode("utf-16-le", "replace")
def utf8(at):
    n = struct.unpack_from("<I", data, at)[0]
    return data[at + 4:at + 4 + n].decode("utf-8", "replace")
mods = []
if 4 in streams:
    at = streams[4][1]
    n = struct.unpack_from("<I", data, at)[0]
    for i in range(n):
        base, size, chk, stamp, name = struct.unpack_from("<QIIII", data, at + 4 + 108 * i)
        mods.append((base, size, text(name)))
def where(address):
    for base, size, name in mods:
        if base <= address < base + size:
            return "%s+0x%x" % (name.split("\\")[-1], address - base)
    return hex(address)
names = {}
if 24 in streams:
    at = streams[24][1]
    n = struct.unpack_from("<I", data, at)[0]
    for i in range(n):
        tid, name = struct.unpack_from("<IQ", data, at + 4 + 12 * i)
        names[tid] = text(name)
if 6 in streams:
    at = streams[6][1]
    tid = struct.unpack_from("<I", data, at)[0]
    code, flags, rec, address, n = struct.unpack_from("<IIQQI", data, at + 8)
    info = struct.unpack_from("<%dQ" % min(n, 15), data, at + 8 + 32)
    print("exception 0x%08x in thread %d %r at %s" % (code, tid, names.get(tid), where(address)))
    print("  info", [hex(x) for x in info])
    size, ctx = struct.unpack_from("<II", data, at + 8 + 152)
    rsp = struct.unpack_from("<Q", data, ctx + 0x98)[0]
    rip = struct.unpack_from("<Q", data, ctx + 0xF8)[0]
    print("  rip", where(rip))
    # Return addresses on the stack of that thread: which modules it came through
    tat = streams[3][1]
    n = struct.unpack_from("<I", data, tat)[0]
    for i in range(n):
        t = struct.unpack_from("<IIIIQQIIII"[0:0] + "<IIIIQQIIII", data, tat + 4 + 48 * i)
        if t[0] == tid:
            start, size, loc = t[5], t[6], t[7]
            stack = data[loc:loc + size]
            seen = []
            for off in range(max(0, rsp - start) & ~7, len(stack) - 8, 8):
                w = where(struct.unpack_from("<Q", stack, off)[0])
                if "+" in w:
                    seen.append(w)
            print("  stack modules:", seen[:45])
CP = 0x43500001
if CP in streams:
    size, at = streams[CP]
    ver = struct.unpack_from("<I", data, at)[0]
    simple_size, simple_at = struct.unpack_from("<II", data, at + 36)
    if simple_size:
        n = struct.unpack_from("<I", data, simple_at)[0]
        for i in range(n):
            k, v = struct.unpack_from("<II", data, simple_at + 4 + 8 * i)
            key, value = utf8(k), utf8(v)
            if any(w in key.lower() for w in ("user", "token", "cookie", "name", "id")):
                value = "(left out)"
            print("  note", key, "=", value[:200])
    msize, mat = struct.unpack_from("<II", data, at + 44)
    if msize:
        n = struct.unpack_from("<I", data, mat)[0]
        for i in range(n):
            idx, lsize, lat = struct.unpack_from("<III", data, mat + 4 + 12 * i)
            v, lssz, lsat, ssz, sat, osz, oat = struct.unpack_from("<IIIIIII", data, lat)
            if lssz:
                m = struct.unpack_from("<I", data, lsat)[0]
                for j in range(m):
                    print("  list", utf8(struct.unpack_from("<I", data, lsat + 4 + 4 * j)[0])[:300])
            if osz:
                m = struct.unpack_from("<I", data, oat)[0]
                for j in range(m):
                    k, ty, res, val = struct.unpack_from("<IHHI", data, oat + 4 + 12 * j)
                    key = utf8(k)
                    if ty == 1:
                        n2 = struct.unpack_from("<I", data, val)[0]
                        value = data[val + 4:val + 4 + n2].decode("utf-8", "replace")
                        if any(w in key.lower() for w in ("user", "token", "cookie")):
                            value = "(left out)"
                        print("  object", key, "=", value[:300])
print(len(names), "named threads")
