#!/usr/bin/env python3
"""Build + test the Studio installers.

  python3 installers/build.py <extracted_scripts_dir>

For every installer folder (manifest.json):
  1. applies the patches on the extracted v100 sources exactly like _Core.lua does
     (every anchor must appear exactly once), 2. checks Luau syntax of the result,
  3. checks that "uninstall" (reverse patches) gives back the original byte-for-byte,
  4. generates the ModuleScript source, then packs everything into one .rbxmx file.
"""
import json, os, re, subprocess, sys, html

HERE = os.path.dirname(os.path.abspath(__file__))
CHECKER = os.environ.get("LUAU_CHECK")  # node check.js
VERSION = "v102"

def rd(p):
    s = open(p, encoding="utf-8").read().replace("\r\n", "\n")
    return s[:-1] if s.endswith("\n") else s

def long_str(s):
    n = 1
    while ("]" + "=" * n + "]") in s or s.endswith("]" + "=" * (n - 1)):
        n += 1
    eq = "=" * n
    return "[" + eq + "[\n" + s + "]" + eq + "]"

def count(s, sub):
    return s.count(sub) if sub else 0

def apply(src, edits, reverse=False):
    seq = list(reversed(edits)) if reverse else edits
    for i, e in enumerate(seq):
        a, b = (e["replace"], e["find"]) if reverse else (e["find"], e["replace"])
        n = count(src, a)
        if n != 1:
            raise SystemExit(f"   ❌ anchor {e['name']} found {n}x (reverse={reverse})")
        src = src.replace(a, b, 1)
    return src

def syntax_ok(path):
    if not CHECKER:
        return True
    r = subprocess.run(CHECKER.split() + [path], capture_output=True, text=True)
    if r.returncode != 0:
        print(r.stdout, r.stderr)
    return r.returncode == 0

GLOBALS = os.environ.get("LUAU_GLOBALS")  # node globals.js original patched
def globals_ok(orig, patched):
    if not GLOBALS:
        return True
    r = subprocess.run(GLOBALS.split() + [orig, patched], capture_output=True, text=True)
    if r.returncode != 0:
        print("   ", r.stdout.strip(), r.stderr.strip())
    return r.returncode == 0

def load(folder):
    m = json.load(open(os.path.join(folder, "manifest.json"), encoding="utf-8"))
    for t in m["targets"]:
        t["edits"] = [{"name": n, "find": rd(os.path.join(folder, n + ".find.lua")),
                       "replace": rd(os.path.join(folder, n + ".replace.lua"))} for n in t["edits"]]
        for e in t["edits"]:
            assert m["marker"] in "".join(x["replace"] for x in t["edits"]), "marker missing in replaces"
    for c in m.get("creates", []):
        c["source"] = rd(os.path.join(folder, c["file"]))
    if m.get("hook"):
        m["hook_source"] = rd(os.path.join(folder, m["hook"]))
    return m

def test(m, extracted, outdir):
    print(f"== {m['id']}")
    for t in m["targets"]:
        base = m.get("testroot") or extracted   # version du jeu à utiliser pour ce test
        p = os.path.join(base, *[re.sub(r'[^A-Za-z0-9_./ -]', '_', x) for x in (t.get("testfile") or t["path"])]) + ".lua"
        if t.get("testsource"):   # script créé par un installeur précédent (pas dans le .rbxl)
            p = os.path.join(HERE, t["testsource"])
        orig = rd(p)
        # état de départ attendu = script d'origine + installeurs précédents (ex. v1 → v2)
        for bl in m.get("baseline", []):
            if bl["path"] == t["path"]:
                eds = [{"name": n, "find": rd(os.path.join(HERE, bl["folder"], n + ".find.lua")),
                        "replace": rd(os.path.join(HERE, bl["folder"], n + ".replace.lua"))} for n in bl["edits"]]
                orig = apply(orig, eds)
                p = os.path.join(outdir, m["id"] + "__baseline.lua")
                open(p, "w", encoding="utf-8").write(orig)
        assert m["marker"] not in orig
        new = apply(orig, t["edits"])
        back = apply(new, t["edits"], reverse=True)
        assert back == orig, "uninstall does not restore original"
        assert m["marker"] in new
        op = os.path.join(outdir, m["id"] + "__" + "_".join(t["path"]).replace("/", "_") + ".lua")
        open(op, "w", encoding="utf-8").write(new)
        ok = syntax_ok(op) and globals_ok(p, op)
        print(f"   {'✅' if ok else '❌'} {' > '.join(t['path'])}: {len(t['edits'])} edits, syntax {'OK' if ok else 'FAIL'}, uninstall OK")
        if not ok: raise SystemExit(1)
    for c in m.get("creates", []):
        op = os.path.join(outdir, m["id"] + "__new__" + c["name"] + ".lua")
        open(op, "w", encoding="utf-8").write(c["source"])
        empty = os.path.join(outdir, "_empty.lua"); open(empty, "w").write("")
        ok = syntax_ok(op) and globals_ok(empty, op)
        print(f"   {'✅' if ok else '❌'} new {c['class']} {c['name']}: syntax {'OK' if ok else 'FAIL'}")
        if not ok: raise SystemExit(1)
    if m.get("hook_source"):
        op = os.path.join(outdir, m["id"] + "__hook.lua")
        open(op, "w", encoding="utf-8").write(m["hook_source"])
        empty = os.path.join(outdir, "_empty.lua"); open(empty, "w").write("")
        ok = syntax_ok(op) and globals_ok(empty, op)
        print(f"   {'✅' if ok else '❌'} hook {m['hook']}: syntax {'OK' if ok else 'FAIL'}")
        if not ok: raise SystemExit(1)

def lua_list(xs):
    return "{ " + ", ".join(json.dumps(x, ensure_ascii=False) for x in xs) + " }"

def module_source(m, VERSION=VERSION):
    o = []
    o.append("--[[")
    o.append(f"\t{m['title']}  —  installeur {VERSION}")
    o.append("")
    o.append("\tBarre de commande (Affichage ▸ Barre de commande), colle UNE de ces lignes puis Entrée :")
    o.append(f"\t\trequire(game.ServerStorage.INSTALLERS_{VERSION}.{m['id']})(\"check\")      -- vérifie sans rien changer")
    o.append(f"\t\trequire(game.ServerStorage.INSTALLERS_{VERSION}.{m['id']})()               -- installe")
    o.append(f"\t\trequire(game.ServerStorage.INSTALLERS_{VERSION}.{m['id']})(\"uninstall\")  -- retire")
    o.append("]]")
    o.append("local Core = require(script.Parent._Core)")
    o.append("local SPEC = {")
    o.append(f"\tid = {json.dumps(m['id'])}, title = {json.dumps(m['title'], ensure_ascii=False)},")
    o.append(f"\tversion = {m['version']}, marker = {json.dumps(m['marker'], ensure_ascii=False)},")
    o.append("\ttargets = {")
    for t in m["targets"]:
        srch = ""
        if t.get("search"):
            sp = t["search"]
            srch = (f" search = {{ root = {lua_list(sp['root'])}, name = {json.dumps(sp['name'], ensure_ascii=False)},"
                    f" class = {json.dumps(sp.get('class', 'LuaSourceContainer'))}, contains = {json.dumps(sp['contains'], ensure_ascii=False)} }},")
        o.append(f"\t\t{{ path = {lua_list(t['path'])}, class = {json.dumps(t['class'])},{srch} edits = {{")
        for e in t["edits"]:
            o.append(f"\t\t\t{{ -- {e['name']}")
            o.append("\t\t\t\tfind = " + long_str(e["find"]) + ",")
            o.append("\t\t\t\treplace = " + long_str(e["replace"]) + ",")
            o.append("\t\t\t},")
        o.append("\t\t} },")
    o.append("\t},")
    o.append("\tcreates = {")
    for c in m.get("creates", []):
        o.append(f"\t\t{{ parent = {lua_list(c['parent'])}, name = {json.dumps(c['name'], ensure_ascii=False)}, class = {json.dumps(c['class'])},")
        o.append("\t\t\tsource = " + long_str(c["source"]) + " },")
    o.append("\t},")
    if m.get("hook_source"):
        o.append("\thook = (function()\n" + m["hook_source"] + "\nend)(),")
    o.append("}")
    o.append("return function(mode) return Core.run(SPEC, mode) end")
    return "\n".join(o) + "\n"

def cdata(s):
    return "<![CDATA[" + s.replace("]]>", "]]]]><![CDATA[>") + "]]>"

def item(cls, name, source, ref):
    return (f'\t\t<Item class="{cls}" referent="RBX{ref}">\n\t\t\t<Properties>\n'
            f'\t\t\t\t<string name="Name">{html.escape(name)}</string>\n'
            f'\t\t\t\t<ProtectedString name="Source">{cdata(source)}</ProtectedString>\n'
            f'\t\t\t</Properties>\n\t\t</Item>\n')

def main():
    extracted = sys.argv[1]
    outdir = os.path.join(os.environ.get("TMPDIR", "/tmp"), "installer_test")
    os.makedirs(outdir, exist_ok=True)
    folders = sorted(d for d in os.listdir(HERE) if os.path.isfile(os.path.join(HERE, d, "manifest.json")))
    only = sys.argv[2:]
    mods = []
    for d in folders:
        if only and d not in only: continue
        m = load(os.path.join(HERE, d))
        test(m, extracted, outdir)
        ver = m.get("bundle", VERSION)
        src = module_source(m, ver)
        op = os.path.join(outdir, "module__" + m["id"] + ".lua")
        open(op, "w", encoding="utf-8").write(src)
        assert syntax_ok(op), "generated module syntax"
        mods.append((m["id"], src, ver))
    core = rd(os.path.join(HERE, "core", "_Core.lua"))
    cp = os.path.join(outdir, "core.lua"); open(cp, "w").write(core); assert syntax_ok(cp)
    # Un fichier par paquet : INSTALLERS_v102 (anciens) et INSTALLERS_<bundle> (manifest "bundle").
    # Build partiel (ids donnés) : écrit dans le dossier de test, ne touche pas aux fichiers livrés.
    for ver in sorted(set(v for _, _, v in mods)):
        part = [(mid, src) for mid, src, v in mods if v == ver]
        x = ['<roblox xmlns:xmime="http://www.w3.org/2005/05/xmlmime" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" '
             'xsi:noNamespaceSchemaLocation="http://www.roblox.com/roblox.xsd" version="4">\n',
             '\t<Item class="Folder" referent="RBX0">\n\t\t<Properties>\n'
             f'\t\t\t<string name="Name">INSTALLERS_{ver}</string>\n\t\t</Properties>\n']
        x.append(item("ModuleScript", "_Core", core, 1))
        for i, (mid, src) in enumerate(part):
            x.append(item("ModuleScript", mid, src, i + 2))
        x.append("\t</Item>\n</roblox>\n")
        out = os.path.join(outdir if only else HERE, f"INSTALLERS_{ver}.rbxmx")
        open(out, "w", encoding="utf-8").write("".join(x))
        print(f"📦 {out} ({os.path.getsize(out)//1024} KB, {len(part)} installeur(s))")

if __name__ == "__main__":
    main()
