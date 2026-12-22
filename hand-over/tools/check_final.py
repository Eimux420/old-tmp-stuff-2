"""My own check of the Phase 1 plan: names, circles, one piece per person at a time, folders that clash."""
import json, sys, itertools, re
sys.stdout.reconfigure(encoding="utf-8")
plan = json.load(open(sys.argv[1], encoding="utf-8"))
plan = plan.get("final", plan)
pieces = {p["branch"]: p for p in plan["pieces"]}
done = {"save-test", "profilestore", "kettu-models-1", "docs-corrections", "light-settings"}
running = {"authority-test", "season-test", "seat-exit", "kettu-body"}
bad = []
if len(pieces) != len(plan["pieces"]):
    bad.append("two pieces share a branch name")
for p in plan["pieces"]:
    for n in p["needsFirst"]:
        if n not in pieces and n not in done | running:
            bad.append(f"{p['branch']} needs {n}, which does not exist")
        if n in pieces and pieces[n]["order"] > p["order"]:
            bad.append(f"{p['branch']} (order {p['order']}) needs {n} (order {pieces[n]['order']})")
        if n in pieces and pieces[n]["order"] == p["order"]:
            bad.append(f"same order: {p['branch']} needs {n} in order {p['order']}")
state = {}
def walk(b, path):
    if state.get(b) == 1:
        bad.append("circle: " + " > ".join(path + [b])); return
    if state.get(b) == 2 or b not in pieces: return
    state[b] = 1
    for n in pieces[b]["needsFirst"]: walk(n, path + [b])
    state[b] = 2
for b in pieces: walk(b, [])
def before(a, b, seen=None):
    """True when a has to be merged before b starts"""
    seen = seen or set()
    for n in pieces.get(b, {}).get("needsFirst", []):
        if n == a: return True
        if n not in seen:
            seen.add(n)
            if before(a, n, seen): return True
    return False
for a, b in itertools.combinations(plan["pieces"], 2):
    if a["order"] == b["order"] and a["who"] == b["who"]:
        bad.append(f"{a['who']} has two pieces in order {a['order']}: {a['branch']}, {b['branch']}")
    if a["who"] == b["who"]: continue
    if before(a["branch"], b["branch"]) or before(b["branch"], a["branch"]): continue
    for x in a.get("owns", []):
        for y in b.get("owns", []):
            x1, y1 = x.strip("/").lower(), y.strip("/").lower()
            if x1 == y1 or x1.startswith(y1 + "/") or y1.startswith(x1 + "/"):
                if abs(a["order"] - b["order"]) <= 1:
                    bad.append(f"same folder at the same time: {a['branch']} (order {a['order']}) and {b['branch']} (order {b['order']}): {x} | {y}")
print(len(pieces), "pieces, orders", sorted({p["order"] for p in plan["pieces"]}))
print("sizes", {s: sum(p["size"] == s for p in plan["pieces"]) for s in "SML"})
print("problems:", len(bad))
for b in bad: print(" -", b)
text = json.dumps(plan, ensure_ascii=False)
print("dashes:", len(re.findall("[\u2013\u2014]", text)), "| placeholders:", len(re.findall("PLACEHOLDER|TODO|TBD", text)))
