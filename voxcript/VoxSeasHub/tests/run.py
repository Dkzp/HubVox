"""Compile sources and execute tests with the official Luau CLI."""
import argparse
import json
import os
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools"))
import build
import loader


def run(command):
    result = subprocess.run(command, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, encoding="utf-8", errors="replace")
    if result.returncode:
        raise SystemExit(result.stdout)
    return result.stdout


def modular_test(xml):
    """Walk the exported model and run original script bodies against its actual hierarchy."""
    code = [
        "local nodes, factories, cache = {}, {}, {}",
        "local function require(target)",
        "  assert(target and target.ClassName == 'ModuleScript', 'Missing ModuleScript')",
        "  if not cache[target] then cache[target] = factories[target](target) end",
        "  return cache[target]",
        "end",
    ]
    def visit(item, parent=None):
        index = len(code)
        ref = f"nodes[{index}]"
        name = item.findtext("Properties/string[@name='Name']")
        code.extend([f"{ref} = Instance.new({json.dumps(item.attrib['class'])})",
                     f"{ref}.Name = {json.dumps(name)}"])
        if parent:
            code.append(f"{ref}.Parent = {parent}")
        source = item.findtext("Properties/ProtectedString[@name='Source']")
        if source:
            code.extend([f"factories[{ref}] = function(script)", source, "end"])
        for child in item.findall("Item"):
            visit(child, ref)
        return ref
    root = visit(xml.find("Item"))
    code.extend([f"local folder = {root}", "factories[folder.Start](folder.Start)",
                 "local hub, state = require(folder.Main).start()", "assert(state == 'active')",
                 "for _,tab in ipairs(hub.tabs) do assert(hub:navigate(tab[1]) and hub.status[tab[1]] == 'ready') end",
                 "folder:Destroy()", "assert(counts.connections == 0 and not gui:FindFirstChild('VoxSeasHubJournal'))",
                 'print("PASS exported modular model entry, imports, navigation and teardown")'])
    return "\n".join(code)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--bin", type=Path, help="directory containing luau and luau-compile")
    args = parser.parse_args()
    def cli(name):
        name += ".exe" if os.name == "nt" else ""
        return str(args.bin / name) if args.bin else name

    sources = build.read_sources()
    sample_url = "https://api.luarmor.net/files/v4/loaders/" + "a" * 32 + ".lua"
    assert loader.loader(sample_url) == 'loadstring(game:HttpGet("' + sample_url + '"))()\n'
    for bad in ["SEU_LOADER_ID", sample_url.replace("https:", "http:"), sample_url.replace("api.luarmor.net", "example.com")]:
        try:
            loader.loader(bad)
        except ValueError:
            pass
        else:
            raise AssertionError("Invalid loader URL accepted")
    for name, data in build.products().items():
        assert (build.DIST / name).read_bytes() == data, f"Rebuild {name}"
    xml = ET.parse(build.DIST / "VoxSeasHub.rbxmx")
    scripts = xml.findall(".//ProtectedString[@name='Source']")
    assert sorted(x.text for x in scripts) == sorted(sources.values())
    source_files = sorted(build.SRC.rglob("*.luau")) + list(build.DIST.glob("*.luau")) + list(build.DIST.glob("*.lua")) + sorted((build.ROOT / "tests").glob("*.luau"))
    for path in source_files:
        run([cli("luau-compile"), "--null", str(path)])
    print(f"Compiled {len(source_files)} files; verified model and bundle.", flush=True)
    with tempfile.TemporaryDirectory() as temp:
        tests = build.ROOT / "tests"
        entry = (tests / "spec.luau").read_text(encoding="utf-8")
        engine = (tests / "engine.luau").read_text(encoding="utf-8")
        target = Path(temp) / "suite.luau"
        target.write_text(engine + "\n" + build.bundle(sources, entry), encoding="utf-8")
        print(run([cli("luau"), str(target)]), end="")
        companion = (tests / "companion.luau").read_text(encoding="utf-8")
        target.write_text(engine + "\n" + build.bundle(sources, companion), encoding="utf-8")
        print(run([cli("luau"), str(target)]), end="")
        remote = (build.DIST / "VoxSeasHub.lua").read_text(encoding="utf-8")
        target.write_text(engine + "\nscript:Destroy()\nscript = nil\nlocal hub = (function()\n" + remote +
                          "\nend)()\nassert(hub and hub.scope.alive)\nhub:stop()\n"
                          "assert(counts.connections==0 and counts.timers==0)\n"
                          'print("PASS remote artifact with script=nil")', encoding="utf-8")
        print(run([cli("luau"), str(target)]), end="")
        target.write_text(engine + "\n" + modular_test(xml), encoding="utf-8")
        print(run([cli("luau"), str(target)]), end="")
        target.write_text(engine + "\n" + build.bundle(sources) +
                          '\nassert(gui:FindFirstChild("VoxSeasHubJournal"))\nscript:Destroy()\n'
                          'assert(not gui:FindFirstChild("VoxSeasHubJournal") and counts.connections == 0 and counts.timers == 0)\n'
                          'print("PASS standalone LocalScript entry and teardown")', encoding="utf-8")
        print(run([cli("luau"), str(target)]), end="")
