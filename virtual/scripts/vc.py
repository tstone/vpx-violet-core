# /// script
# requires-python = ">=3.11"
# dependencies = ["numpy", "pillow", "scipy", "soundfile"]
# ///
"""Build, test and release Violet Core.

Run it with uv, which fetches Python and the libraries by itself:

    uv run virtual/scripts/vc.py setup
    uv run virtual/scripts/vc.py build

`uv run virtual/scripts/vc.py -h` lists the commands. With plain Python, only `capture`, `render-art` and `sounds` need the libraries.
"""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, urllib.request, zipfile
from pathlib import Path

VIRTUAL = Path(__file__).resolve().parents[1]     # everything of the virtual table
ROOT = VIRTUAL.parent                             # the repo
NAME = "Violet Core"
TABLE, BACKGLASS, DMD, ART = VIRTUAL / "table", VIRTUAL / "backglass", VIRTUAL / "dmd", ROOT / "art" / "playfield"
GLF = VIRTUAL / "scripts" / "vpx-glf.vbs"     # the game library; VPX looks next to the table, then in a scripts folder there
WORK = ROOT / ".work"      # scratch space, not checked in
DIST = ROOT / "dist"       # built files, not checked in
BUILT = DIST / f"{NAME}.vpx"
BUILT_MARK, VPX_PATH = WORK / "built.sha256", WORK / "vpx-path.txt"

# The VPX build this table is made with
VPX_ZIP = "VPinballX-10.9.0-7328-01908a0fb-windows-x64-Release.zip"
VPX_URL = f"https://github.com/vpinball/vpinball/releases/download/v10.9.0-7328-01908a0fb/{VPX_ZIP}"
VPX_SHA256 = "bd078e4e521caf45343747c940f2b003a9378ebe70f330904987cadacdfc1430"

# VPX's web player for the browser version (web/ holds what this table adds to it)
WEB = VIRTUAL / "web"
VPX_WEB_ZIP = "VPinballX-10.9.0-7447-53174468b-wasm-Release.zip"
VPX_WEB_URL = f"https://github.com/vpinball/vpinball/releases/download/v10.9.0-7447-53174468b/{VPX_WEB_ZIP}"
VPX_WEB_SHA256 = "dd98fda576588831999d4242f48d9f6cd33e0f6094ba36c2fa0993f32c7097fa"
VPX_WEB_SOURCE = "https://github.com/vpinball/vpinball/tree/53174468b7eeef3379f481c8f95400d735660e51"

# Highest ball position (maxZ) each ball test should reach, in order
EXPECTED = {"plunge": [65, 80, 80], "reverse-ramp": [80, 80]}


class Stop(Exception):
    """A problem to show the user without a traceback."""


# ---- helpers

def sha256(path):
    with open(path, "rb") as f:
        return hashlib.file_digest(f, "sha256").hexdigest()

def read(path):
    with open(path, encoding="utf-8", newline="") as f:
        return f.read()

def write(path, text):
    with open(path, "w", encoding="utf-8", newline="") as f:
        f.write(text)

def mb(path):
    return f"{path.stat().st_size / 2**20:.1f} MB"

def remove(path):
    if path.is_dir():
        shutil.rmtree(path)
    else:
        path.unlink(missing_ok=True)

def fresh_copy(name):
    """A throwaway copy of the table folder to change for one run."""
    to = WORK / name
    remove(to)
    shutil.copytree(TABLE, to)
    return to

def git(*args):
    r = subprocess.run(["git", "-C", str(ROOT), *args], capture_output=True, text=True, encoding="utf-8")
    if r.returncode:
        raise Stop(f"git {args[0]} failed: {r.stderr.strip()}")
    return r.stdout.rstrip()


# ---- running VPX

def find_vpx():
    exe = os.environ.get("VPX_EXE") or (read(VPX_PATH).strip() if VPX_PATH.exists() else None)
    if not exe:
        raise Stop("VPX is not set up yet: run the setup command first")
    if not Path(exe).exists():
        raise Stop(f"VPX not found at {exe}: run the setup command again")
    return Path(exe)

def vpx_command(*args):
    """VPX with its own settings folder, so your VPX settings are never read or changed."""
    prefs = WORK / "prefs"
    prefs.mkdir(parents=True, exist_ok=True)
    shutil.copyfile(VIRTUAL / "scripts" / "test-prefs.ini", prefs / "VPinballX.ini")
    return [str(find_vpx()), "-PrefPath", str(prefs), *map(str, args)]

def convert(source, to):
    """VPX turns a table folder into a .vpx and back."""
    cmd = vpx_command("-Convert", source, to)
    log = WORK / "prefs" / "vpinball.log"
    remove(to)
    remove(log)
    if to.suffix != ".vpx":
        to.mkdir(parents=True)      # VPX unpacks only into a folder that exists
    hide = {}
    if sys.platform == "win32":
        hide["startupinfo"] = subprocess.STARTUPINFO(dwFlags=subprocess.STARTF_USESHOWWINDOW, wShowWindow=0)
    try:
        subprocess.run(cmd, cwd=Path(cmd[0]).parent, timeout=180, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, **hide)
    except subprocess.TimeoutExpired:
        raise Stop("VPX took too long to convert the table")
    made = to if to.suffix == ".vpx" else to / "table.json"
    if not made.exists():
        raise Stop(f"VPX did not write {made}")
    # a part whose mesh VPX cannot read is there, but invisible and without collision: VPX only says so in its log
    if log.exists() and (bad := re.findall(r"Failed to load the mesh of .*", log.read_text(encoding="utf-8", errors="replace"))):
        raise Stop("\n  ".join(bad))

def play(args, seconds, done=lambda: False):
    """Runs VPX until it exits, done() is true, or time is up. On Windows it runs on a hidden desktop,
    so it never takes the screen or the keyboard; elsewhere a normal window opens."""
    cmd = vpx_command(*args)
    end = time.monotonic() + seconds
    if sys.platform != "win32":
        p = subprocess.Popen(cmd, cwd=Path(cmd[0]).parent)
        while time.monotonic() < end and p.poll() is None and not done():
            time.sleep(.5)
        if p.poll() is None:
            p.kill()
        p.wait()
        return

    import ctypes as C
    from ctypes import wintypes as W
    class StartupInfo(C.Structure):
        _fields_ = [("cb", W.DWORD), ("reserved", W.LPWSTR), ("desktop", W.LPWSTR), ("title", W.LPWSTR),
                    *[(n, W.DWORD) for n in ("x", "y", "w", "h", "cw", "ch", "fill", "flags")],
                    ("show", W.WORD), ("cb2", W.WORD), ("reserved2", C.c_void_p), ("stdin", W.HANDLE), ("stdout", W.HANDLE), ("stderr", W.HANDLE)]
    class ProcessInfo(C.Structure):
        _fields_ = [("process", W.HANDLE), ("thread", W.HANDLE), ("pid", W.DWORD), ("tid", W.DWORD)]
    user32, kernel32 = C.WinDLL("user32", use_last_error=True), C.WinDLL("kernel32", use_last_error=True)
    user32.CreateDesktopW.restype = W.HANDLE
    user32.CreateDesktopW.argtypes = [W.LPCWSTR, C.c_void_p, C.c_void_p, W.DWORD, W.DWORD, C.c_void_p]
    user32.CloseDesktop.argtypes = [W.HANDLE]
    kernel32.CreateProcessW.argtypes = [W.LPCWSTR, W.LPWSTR, C.c_void_p, C.c_void_p, W.BOOL, W.DWORD, C.c_void_p, W.LPCWSTR,
                                        C.POINTER(StartupInfo), C.POINTER(ProcessInfo)]
    kernel32.WaitForSingleObject.argtypes = [W.HANDLE, W.DWORD]
    kernel32.TerminateProcess.argtypes = [W.HANDLE, W.UINT]
    kernel32.CloseHandle.argtypes = [W.HANDLE]
    desktop = user32.CreateDesktopW("vpxtest", None, None, 0, 0x10000000, None)     # GENERIC_ALL
    if not desktop:
        raise C.WinError(C.get_last_error())
    try:
        si, pi = StartupInfo(desktop="vpxtest"), ProcessInfo()
        si.cb = C.sizeof(si)
        line = C.create_unicode_buffer(subprocess.list2cmdline(cmd))
        if not kernel32.CreateProcessW(None, line, None, None, False, 0, None, str(Path(cmd[0]).parent), C.byref(si), C.byref(pi)):
            raise C.WinError(C.get_last_error())
        try:
            while kernel32.WaitForSingleObject(pi.process, 500) and time.monotonic() < end and not done():
                pass
        finally:
            if kernel32.WaitForSingleObject(pi.process, 0):
                kernel32.TerminateProcess(pi.process, 1)
                kernel32.WaitForSingleObject(pi.process, 10000)
            kernel32.CloseHandle(pi.thread)
            kernel32.CloseHandle(pi.process)
    finally:
        user32.CloseDesktop(desktop)


# ---- commands

def setup(a):
    WORK.mkdir(exist_ok=True)
    if a.vpx:
        exe = Path(a.vpx).expanduser().resolve()
        if not exe.is_file():
            raise Stop(f"{exe} is not a file")
    else:
        if sys.platform != "win32":
            raise Stop("the automatic download is for Windows: get VPX 10.9 from https://github.com/vpinball/vpinball/releases "
                       "and run setup --vpx <path to the program>")
        zip_path, folder = WORK / VPX_ZIP, WORK / "vpx"
        if not zip_path.exists() or sha256(zip_path) != VPX_SHA256:
            print(f"downloading {VPX_ZIP} (118 MB)")
            with urllib.request.urlopen(VPX_URL) as r, open(zip_path, "wb") as f:
                shutil.copyfileobj(r, f, 2**20)
        if sha256(zip_path) != VPX_SHA256:
            remove(zip_path)
            raise Stop("the download does not match the expected checksum")
        remove(folder)
        with zipfile.ZipFile(zip_path) as z:
            z.extractall(folder)
        exe = next(folder.rglob("VPinballX_BGFX64.exe"), None)
        if not exe:
            raise Stop("VPinballX_BGFX64.exe is not in the download")
        remove(zip_path)
    write(VPX_PATH, str(exe))
    print(f"using {exe}")

def companions(to):
    """The game library and the score panel go next to the table."""
    remove(to / "dmd")
    shutil.copytree(DMD, to / "dmd")
    return [Path(shutil.copy2(GLF, to)), *sorted((to / "dmd").iterdir())]

def check_script(path):
    """Compiles a script with Windows' own VBScript, without running it. That one is stricter than the script engine of some VPX versions:
    a line that only those take would stop the whole table for everybody else."""
    cscript = shutil.which("cscript")
    if not cscript:
        print("the script was not checked: that needs the cscript of Windows")
        return
    text = path.read_text(encoding="utf-8-sig")
    # it compiles everything first and then quits at the first line. Option Explicit has to come before that; the line numbers stay the same
    text, found = re.subn(r"^Option Explicit[ \t]*$", "Option Explicit : WScript.Quit", text, count=1, flags=re.M | re.I)
    copy = WORK / "check.vbs"
    WORK.mkdir(exist_ok=True)
    copy.write_text(text if found else "WScript.Quit : " + text, encoding="utf-16", newline="\r\n")
    r = subprocess.run([cscript, "//nologo", str(copy)], capture_output=True, text=True, errors="replace", timeout=60)
    said = (r.stdout + r.stderr).strip()
    if r.returncode or said:
        where = re.search(r"\((\d+), (\d+)\) (.*)", said)
        if not where:
            raise Stop(f"the script check failed: {said}")
        n = int(where[1])
        raise Stop(f"{path.name}, line {n}, column {where[2]}: {where[3].strip()}\n  {text.splitlines()[n - 1].strip()}")

def build(a):
    for script in (TABLE / "script.vbs", GLF):
        check_script(script)
    if BUILT.exists() and not a.force and (not BUILT_MARK.exists() or sha256(BUILT) != read(BUILT_MARK).strip()):
        raise Stop(f"{BUILT} has edits that are not in virtual/table/. Run unpack to keep them, or build --force to drop them.")
    source = TABLE
    if a.version:       # stamp a copy, so the checked-in table stays as it is
        source = fresh_copy("build-table")
        stamped = re.sub(r'("table_version": ")[^"]*', lambda m: m[1] + a.version, read(source / "table.json"))
        write(source / "table.json", stamped)
    DIST.mkdir(exist_ok=True)
    ini = BUILT.with_suffix(".ini")     # VPX copies your own table.ini here: keep what was there instead
    kept = ini.read_bytes() if ini.exists() else None
    convert(source, BUILT)
    if kept is None:
        ini.unlink(missing_ok=True)
    else:
        ini.write_bytes(kept)
    write(BUILT_MARK, sha256(BUILT))
    files = [BUILT, *[Path(shutil.copy2(f, DIST)) for f in sorted(BACKGLASS.iterdir())], *companions(DIST)]
    print(f"built {BUILT}  {mb(BUILT)}")
    if a.zip:
        out = DIST / f"{NAME.replace(' ', '-')}{'-' + a.version if a.version else ''}.zip"
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
            for f in files:
                z.write(f, f.relative_to(DIST))
            for f in [ROOT / "LICENSE.md", *sorted((ROOT / "LICENSES").iterdir())]:
                z.write(f, f.relative_to(ROOT))
        print(f"zipped {out}  {mb(out)}")
        return out

def unpack(a):
    source = Path(a.source).expanduser().resolve() if a.source else BUILT
    if not source.exists():
        raise Stop(f"{source} does not exist")
    if not a.force and git("status", "--porcelain", "--", "virtual/table"):
        raise Stop("virtual/table/ has uncommitted changes: commit them first, or use --force")
    new = WORK / "unpacked"
    convert(source, new)
    # Keep commits clean: leave out the save date, save counter and version stamp...
    for name in ("table.json", "manifest.json"):
        text, old = read(new / name), read(TABLE / name)
        for key in ("date_saved", "save_date", "save_rev", "table_version", "version"):
            line = re.compile(rf'^  "{key}": [^\r\n]*', re.M)
            if was := line.search(old):
                text = line.sub(lambda m: was[0], text, count=1)
        write(new / name, text)
    # ...and the folders on your computer that pictures and sounds were imported from
    for f in [*(new / "images").glob("*.json"), *(new / "sounds").glob("*.json")]:
        text = read(f)
        clean = re.sub(r'("import_path": ")[^"]*[\\/]([^\\/"]+")', r"\1\2", text)
        if clean != text:
            write(f, clean)
    # copy only what changed
    wanted = {f.relative_to(new) for f in new.rglob("*") if f.is_file()}
    for f in [f for f in TABLE.rglob("*") if f.is_file()]:
        if f.relative_to(TABLE) not in wanted:
            f.unlink()
    for rel in wanted:
        to = TABLE / rel
        if not to.exists() or to.read_bytes() != (new / rel).read_bytes():
            to.parent.mkdir(parents=True, exist_ok=True)
            shutil.copyfile(new / rel, to)
    remove(new)
    if source == BUILT:
        write(BUILT_MARK, sha256(BUILT))
    print(git("status", "--short", "--", "virtual/table") or "nothing changed in virtual/table/")

def test(a):
    rig = VIRTUAL / "scripts" / "rigs" / f"{a.rig}.vbs"
    if not rig.exists():
        raise Stop(f"no ball test called {a.rig} in virtual/scripts/rigs")
    # a ball test is VBScript added to a copy of the table script; its PT sub runs on a fast timer and prints "PT ..." lines
    table = fresh_copy("test-table")
    script = (table / "script.vbs").read_bytes()
    hook = b"Cor.Update: End Sub"
    if hook not in script:
        raise Stop(f"script.vbs no longer has the line the ball tests hook into ({hook.decode()})")
    (table / "script.vbs").write_bytes(script.replace(hook, b"Cor.Update: PT: End Sub") + b"\r\n"
                                       + (rig.parent / "_start.vbs").read_bytes() + b"\r\n" + rig.read_bytes())
    check_script(table / "script.vbs")
    vpx, log = WORK / "test.vpx", WORK / "prefs" / "vpinball.log"
    convert(table, vpx)
    companions(WORK)
    remove(log)
    lines = lambda: log.read_text(encoding="utf-8", errors="replace").splitlines() if log.exists() else []
    play(["-Play", vpx], a.seconds, done=lambda: any(re.search("PT DONE|(Compile|Runtime) error", x) for x in lines()))
    found, failed, heights, errors = False, False, [], set()
    for line in lines():
        if m := re.search(r"(?<![A-Za-z])PT [^\r\n]*", line):
            print(m[0])
            found |= "PT DONE" in line
            failed |= "PT FAIL" in line
            if h := re.search(r"PT test \d+ maxZ=(-?\d+)", line):
                heights.append(int(h[1]))
        elif m := re.search(r"(script|runtime|compile) error.*", line, re.I):
            if m[0] not in errors:      # an error in a timer repeats all the time
                errors.add(m[0])
                print(line)
    if not found:
        raise Stop(f"the test did not finish; see {log}")
    if failed:
        raise Stop("see the PT FAIL lines above")
    if errors:
        raise Stop("see the script errors above")
    want = EXPECTED.get(a.rig)
    if want and (len(want) != len(heights) or any(abs(w - h) > 2 for w, h in zip(want, heights))):
        raise Stop(f"ball heights {heights}, expected about {want}")
    print(f"passed: ball heights {heights}" if want else "finished")

def capture(a):
    from PIL import Image
    table = fresh_copy("capture-table")
    text = read(table / "table.json")
    for key in ("view_z", "view_y", "fov", "inclination"):      # the first view in table.json is the desktop camera
        if (value := getattr(a, key)) is not None:
            text = re.sub(rf'("{key}": )-?[0-9.]+', lambda m: m[1] + str(value), text, count=1)
    write(table / "table.json", text)
    vpx, shots = WORK / "capture.vpx", WORK / "Capture"
    convert(table, vpx)
    companions(WORK)
    remove(shots)
    play(["-CaptureAttract", 3, 10, vpx, "noloop"], 60)
    frames = sorted(shots.glob("VPX_Capture_Playfield_*.qoi"))
    if not frames:
        raise Stop("VPX did not save a picture")
    out = DIST / "shots" / f"{a.name}.png"
    out.parent.mkdir(parents=True, exist_ok=True)
    Image.open(frames[-1]).convert("RGB").save(out)
    print(f"saved {out}")

def find_browser():
    for name in ("msedge", "chrome", "google-chrome", "chromium", "microsoft-edge"):
        if path := shutil.which(name):
            return path
    if sys.platform == "win32":
        import winreg
        for name in ("msedge.exe", "chrome.exe"):
            for hive in (winreg.HKEY_LOCAL_MACHINE, winreg.HKEY_CURRENT_USER):
                try:
                    path = winreg.QueryValue(hive, rf"SOFTWARE\Microsoft\Windows\CurrentVersion\App Paths\{name}")
                except OSError:
                    continue
                if path and Path(path).exists():
                    return path
    for path in ("/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", "/Applications/Microsoft Edge.app/Contents/MacOS/Microsoft Edge"):
        if Path(path).exists():
            return path
    raise Stop("needs Microsoft Edge or Google Chrome")

def render_art(a):
    from PIL import Image
    browser = find_browser()
    page, png = ART / "playfield.html", ART / "out" / "playfield.png"
    png.parent.mkdir(exist_ok=True)
    WORK.mkdir(exist_ok=True)
    remove(png)
    subprocess.run([sys.executable, str(ART / "comp.py")], env={**os.environ, "OUT": "playfield"}, check=True, stdout=subprocess.DEVNULL)
    try:
        subprocess.run([browser, "--headless=new", "--disable-gpu", "--allow-file-access-from-files", "--no-first-run",
                        f"--user-data-dir={WORK / 'browser'}", "--force-device-scale-factor=2", "--window-size=952,2162", "--hide-scrollbars",
                        "--virtual-time-budget=15000", f"--screenshot={png}", page.as_uri()],
                       timeout=90, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        for _ in range(80):     # the browser can return before the picture is written
            if png.exists():
                break
            time.sleep(.5)
        else:
            raise Stop("the browser did not save a picture")
    except subprocess.TimeoutExpired:
        raise Stop("the browser took too long")
    finally:
        remove(page)
    print(f"rendered {png}")
    if a.apply:
        to = TABLE / "images" / "Playfield_Art.jpg"
        before = Image.open(to).convert("RGB")
        Image.open(png).convert("RGB").save(to, quality=93)
        sys.path.insert(0, str(ART))
        from relight import floor_area, relight
        from geode_light import floor_light
        print(f"updated the baked light in {relight(TABLE, before, Image.open(to))} pictures")
        floor_light(TABLE, Image.open(to), floor_area(TABLE / "meshes" / "ScoopLED_Floor.glb"))
        print(f"put it in the table: {to}")

def make_sounds(a):
    import sounds
    folder, target = ROOT / "sounds", TABLE / "sounds"
    recipe = folder / "clips.toml"
    missing = sorted({r for r in re.findall(r'^raw = "(.*)"', read(recipe), re.M) if not (folder / "raw" / r).exists()})
    if missing:
        raise Stop("these recordings are not in sounds/raw/ (sounds/SOURCES.md says where they come from): " + ", ".join(missing))
    new = WORK / "sounds"
    remove(new)
    new.mkdir(parents=True)
    made = sounds.make(folder / "raw", recipe, new)
    prefixes = tuple({re.sub(r"\d+$", "", n) for n in made})
    for f in target.iterdir():      # clips taken out of the recipe
        if re.sub(r"\d+$", "", f.stem) in prefixes and not (new / f.name).exists():
            f.unlink()
    for f in new.iterdir():
        if f.suffix == ".json" or not sounds.same(f, target / f.name):
            shutil.copyfile(f, target / f.name)
    for name, seconds in made.items():
        print(f"{name:<16}{seconds:5.2f} s")

def release(a):
    if not re.fullmatch(r"\d+\.\d+\.\d+(-[0-9A-Za-z.]+)?", a.version):
        raise Stop("the version should look like 0.1.0 or 0.1.0-beta.1")
    tag, title = f"v{a.version}", f"{NAME} {a.version}"
    if git("status", "--porcelain"):
        if not a.dry_run:
            raise Stop("there are uncommitted changes: commit them first")
        print("note: there are uncommitted changes; a real release would stop here")
    if not a.dry_run:
        # gh can be missing from PATH in windows that were open while it was installed
        gh = shutil.which("gh") or str(Path(os.environ.get("ProgramFiles", "")) / "GitHub CLI" / "gh.exe")
        if not Path(gh).exists():
            raise Stop("needs the GitHub command line tool: https://cli.github.com")
        if subprocess.run([gh, "auth", "status"], capture_output=True).returncode:
            raise Stop("gh is not logged in: run gh auth login")
        sha = git("rev-parse", "HEAD")
        git("fetch", "--quiet", "origin")
        if not git("branch", "--remotes", "--contains", sha):
            raise Stop("this commit is not on GitHub yet: git push first")
        r = subprocess.run([gh, "release", "list", "--limit", "200", "--json", "tagName"], cwd=ROOT, capture_output=True, text=True, encoding="utf-8")
        if r.returncode:
            raise Stop(f"could not list the releases: {r.stderr.strip()}")
        if tag in [x["tagName"] for x in json.loads(r.stdout)]:
            raise Stop(f"release {tag} already exists")
    out = build(argparse.Namespace(version=a.version, zip=True, force=False))
    if a.dry_run:
        print(f"dry run: would create {'public' if a.publish else 'draft'} release {tag} and upload {out.name}")
        return
    cmd = [gh, "release", "create", tag, str(out), "--target", sha, "--title", title, "--generate-notes"]
    cmd += ([] if a.publish else ["--draft"]) + (["--prerelease"] if "-" in a.version else [])
    if subprocess.run(cmd, cwd=ROOT).returncode:
        raise Stop("gh could not create the release")

def web(a):
    """VPX's web player with the table zip next to it and web/violet-core.js, which opens it, added to the page."""
    if a.table:
        table = Path(a.table).expanduser().resolve()
        if not table.is_file():
            raise Stop(f"{table} is not a file")
    else:
        table = build(argparse.Namespace(version=None, zip=True, force=False))
    WORK.mkdir(exist_ok=True)
    player = WORK / VPX_WEB_ZIP
    if not player.exists() or sha256(player) != VPX_WEB_SHA256:
        print(f"downloading {VPX_WEB_ZIP} (57 MB)")
        with urllib.request.urlopen(VPX_WEB_URL) as r, open(player, "wb") as f:
            shutil.copyfileobj(r, f, 2**20)
        if sha256(player) != VPX_WEB_SHA256:
            remove(player)
            raise Stop("the download does not match the expected checksum")
    site = DIST / "web"
    remove(site)
    with zipfile.ZipFile(player) as z:
        z.extractall(site)
    page = site / "vpinball.html"
    html = read(page)
    for old, new in (("<title>Visual Pinball X</title>", f"<title>{NAME}</title>"),
                     ("</body>", f'<script src="violet-core.js" data-source="{VPX_WEB_SOURCE}"></script></body>')):
        if html.count(old) != 1:
            raise Stop(f"VPX's page has changed: {old} is not in it once. Check web/violet-core.js against the new page.")
        html = html.replace(old, new)
    write(site / "index.html", html)
    page.unlink()
    shutil.copy2(WEB / "violet-core.js", site)
    shutil.copy2(table, site / "violet-core.zip")
    size = sum(f.stat().st_size for f in site.rglob("*") if f.is_file())
    print(f"made {site}  {size / 2**20:.0f} MB")
    if a.serve:
        from functools import partial
        from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
        print(f"open http://localhost:{a.serve}/ in Chrome, Edge or Firefox (Ctrl+C stops it)")
        ThreadingHTTPServer(("127.0.0.1", a.serve), partial(SimpleHTTPRequestHandler, directory=site)).serve_forever()


def main():
    p = argparse.ArgumentParser(prog="vc.py", description="Build, test and release Violet Core.")
    sub = p.add_subparsers(dest="command", required=True, metavar="command")
    def add(name, run, text):
        s = sub.add_parser(name, help=text, description=text)
        s.set_defaults(run=run)
        return s
    s = add("setup", setup, "get the VPX build this table is made with (once)")
    s.add_argument("--vpx", metavar="PATH", help="use a VPX 10.9 program you already have instead of downloading")
    s = add("build", build, "build the playable table into dist/")
    s.add_argument("--version", help="stamp this version into the built table")
    s.add_argument("--zip", action="store_true", help="also zip the table with its backglass")
    s.add_argument("--force", action="store_true", help="drop edits in the built table that were not unpacked")
    s = add("unpack", unpack, "bring edits made in the VPX editor back into virtual/table/")
    s.add_argument("source", nargs="?", metavar="FILE", help="the .vpx to read (default: the one in dist/)")
    s.add_argument("--force", action="store_true", help="go ahead even if virtual/table/ has uncommitted changes")
    s = add("test", test, "play a copy with a scripted ball and check where it went")
    s.add_argument("rig", nargs="?", default="plunge", help="a ball test from virtual/scripts/rigs (default: plunge)")
    s.add_argument("--seconds", type=int, default=160, help="give up after this long")
    s = add("capture", capture, "save a picture of the table to dist/shots/")
    s.add_argument("name", nargs="?", default="table", help="file name for the picture")
    for key in ("view-z", "view-y", "fov", "inclination"):
        s.add_argument(f"--{key}", type=float, help="change the camera for this picture")
    s = add("render-art", render_art, "render the playfield print from art/playfield")
    s.add_argument("--apply", action="store_true", help="also put it into the table")
    add("sounds", make_sounds, "cut the recordings in sounds/raw into table sounds, as listed in sounds/clips.toml")
    s = add("release", release, "build a version and upload it to GitHub as a draft release")
    s.add_argument("version", help="for example 0.1.0")
    s.add_argument("--publish", action="store_true", help="make the release public right away")
    s.add_argument("--dry-run", action="store_true", help="build the zip but upload nothing")
    s = add("web", web, "make the browser version in dist/web/: VPX's web player that opens the table by itself")
    s.add_argument("--table", metavar="ZIP", help="use this release zip instead of building one")
    s.add_argument("--serve", type=int, nargs="?", const=8000, metavar="PORT", help="then serve it on localhost to try it (default port 8000)")
    a = p.parse_args()
    try:
        a.run(a)
    except Stop as e:
        sys.exit(f"stopped: {e}")
    except ModuleNotFoundError as e:
        sys.exit(f"stopped: {a.command} needs {e.name}. Run it with uv (uv run virtual/scripts/vc.py {a.command}), or pip install numpy pillow soundfile")


if __name__ == "__main__":
    main()
