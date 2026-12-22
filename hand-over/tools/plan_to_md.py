"""Writes the Phase 1 plan as a Markdown file for the repository. Usage: plan_to_md.py plan.json out.md"""
import json, sys

plan = json.load(open(sys.argv[1], encoding="utf-8"))
SIZE = {"S": "half a day", "M": "a day", "L": "two days"}
out = ["# Phase 1: the first 30 minutes", ""]
out += [plan["why"], "", "## The table", "", "| Order | Branch | Who | Size | After |", "|---|---|---|---|---|"]
for p in plan["pieces"]:
    needs = ", ".join(f"`{n}`" for n in p["needsFirst"]) or "nothing"
    out.append(f"| {p['order']} | `{p['branch']}` | {p['who']} | {p['size']} | {needs} |")
out += ["", "S is half a day, M a day and L two days for one chat.", "", "## The pieces"]
last = None
for p in plan["pieces"]:
    if p["order"] != last:
        out += ["", f"### Order {p['order']}"]
        last = p["order"]
    out += ["", f"#### `{p['branch']}` ({p['who']}, {SIZE.get(p['size'], p['size'])})", "", p["what"], ""]
    out.append(f"- **The player can:** {p['playerCan']}")
    if p.get("needsFirst"):
        out.append("- **Merged first:** " + ", ".join(f"`{n}`" for n in p["needsFirst"]))
    if p.get("owns"):
        out.append("- **Owns:** " + ", ".join(f"`{o}`" for o in p["owns"]))
    if p.get("sharedChange"):
        out.append(f"- **Shared files:** {p['sharedChange']}")
    if p.get("tryIt"):
        out.append(f"- **How the developer tries it:** {p['tryIt']}")
out += ["", "## Questions for the developer", ""]
for i, d in enumerate(plan["decisions"], 1):
    out += [f"{i}. **{d['question']}**", "", f"   Recommended: {d['recommended']}", "", f"   Why: {d['why']}", ""]
out += ["## What can make it late", ""]
out += [f"- {r if isinstance(r, str) else json.dumps(r, ensure_ascii=False)}" for r in plan["risks"]]
open(sys.argv[2], "w", encoding="utf-8", newline="\n").write("\n".join(out) + "\n")
print(len(plan["pieces"]), "pieces,", len("\n".join(out)), "characters")
