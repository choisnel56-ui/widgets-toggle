"""Ouvre ou ferme tous les widgets de bureau d'un coup.

- Si au moins un widget tourne : ferme tous ceux qui tournent.
- Sinon : les relance tous.

Lancer avec pythonw.exe pour ne pas ouvrir de console.
Pour ajouter un widget : ajouter une entrée dans WIDGETS.
"""
import ctypes
import ctypes.wintypes as wt
import os
import subprocess
import sys

try:
    import psutil
except Exception as exc:  # trace pour diagnostic
    with open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "basculer.log"), "a", encoding="utf-8") as _f:
        _f.write(f"ERREUR import psutil : {exc!r}\n  exe={sys.executable}\n  path={sys.path}\n"
                 f"  APPDATA={os.environ.get('APPDATA')} USERPROFILE={os.environ.get('USERPROFILE')}\n")
    raise

STARTUP = os.path.expandvars(r"%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup")
CLAUDE = os.path.join(os.path.expanduser("~"), "claude")
NO_WINDOW = 0x08000000  # CREATE_NO_WINDOW

# match  : texte cherché dans la ligne de commande du processus (insensible à la casse)
# close  : "window" = fermeture propre de sa fenêtre ; "task:<nom>" = arrêt de la tâche planifiée ;
#          "kill"   = arrêt du processus et de la console qui l'a lancé
# launch : fichier à ouvrir (raccourci, .bat) ou "task:<nom>" pour lancer la tâche planifiée
WIDGETS = [
    {"name": "Bitcoin", "match": "bitcoinwidget.ps1", "close": "window",
     "launch": os.path.join(STARTUP, "Widget Bitcoin.lnk")},
    {"name": "Réseau", "match": "reseauwidget.ps1", "close": "window",
     "launch": os.path.join(STARTUP, "Widget Réseau.lnk")},
    {"name": "Nettoyage", "match": "nettoyagewidget.ps1", "close": "window",
     "launch": os.path.join(STARTUP, "Widget Nettoyage.lnk")},
    {"name": "Moniteur PC", "match": "moniteurpc.exe", "close": "task:MoniteurPC",
     "launch": "task:MoniteurPC"},
    {"name": "Sonde Réseau", "match": "sondereseau.exe", "close": "window",
     "launch": os.path.join(CLAUDE, "SondeReseauWin", "bin", "Release", "net10.0-windows", "SondeReseau.exe")},
]

user32 = ctypes.windll.user32
WM_CLOSE = 0x0010


def cmdline(p):
    try:
        return " ".join(p.cmdline()).lower()
    except (psutil.Error, OSError):
        return ""


def running(widget):
    m = widget["match"]
    # nom du programme d'abord (lisible même pour un processus administrateur), sinon ligne de commande
    return [p for p in psutil.process_iter(["name"])
            if (p.info["name"] or "").lower() == m or m in cmdline(p)]


def windows_of(pids):
    found = []

    @ctypes.WINFUNCTYPE(wt.BOOL, wt.HWND, wt.LPARAM)
    def on_window(hwnd, _):
        pid = wt.DWORD()
        user32.GetWindowThreadProcessId(hwnd, ctypes.byref(pid))
        if pid.value in pids and user32.IsWindowVisible(hwnd) and user32.GetWindowTextLengthW(hwnd):
            found.append(hwnd)
        return True

    user32.EnumWindows(on_window, 0)
    return found


def close(widget, procs):
    how = widget["close"]
    if how.startswith("task:"):
        subprocess.run(["schtasks", "/end", "/tn", how[5:]], creationflags=NO_WINDOW,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    elif how == "window":
        for h in windows_of({p.pid for p in procs}):
            user32.PostMessageW(h, WM_CLOSE, 0, 0)
    elif how == "kill":
        victims = list(procs)
        for p in procs:  # la console (cmd) qui l'a lancé, sinon elle reste sur « pause »
            try:
                parent = p.parent()
                if parent and parent.name().lower() == "cmd.exe":
                    victims.append(parent)
            except psutil.Error:
                pass
        for v in victims:
            try:
                v.terminate()
            except psutil.Error:
                pass


def launch(widget):
    target = widget["launch"]
    if target.startswith("task:"):
        subprocess.run(["schtasks", "/run", "/tn", target[5:]], creationflags=NO_WINDOW,
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    elif os.path.exists(target):
        os.startfile(target)


LOG = os.path.join(os.path.dirname(os.path.abspath(__file__)), "basculer.log")


def log(msg):
    import datetime
    try:
        with open(LOG, "a", encoding="utf-8") as f:
            f.write(f"{datetime.datetime.now():%Y-%m-%d %H:%M:%S} {msg}\n")
    except OSError:
        pass


def main():
    state = [(w, running(w)) for w in WIDGETS]
    ouverts = [w["name"] for w, procs in state if procs]
    if ouverts:
        log("fermeture : " + ", ".join(ouverts))
        for w, procs in state:
            if procs:
                close(w, procs)
    else:
        log("ouverture de tous les widgets")
        for w, _ in state:
            launch(w)


if __name__ == "__main__":
    try:
        main()
    except Exception:
        import traceback
        log("ERREUR\n" + traceback.format_exc())
