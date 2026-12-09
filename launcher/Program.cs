// Bouton de barre des tâches : lance basculer_widgets.py (ouvrir / fermer tous les widgets)
// sans fenêtre. Le script se trouve dans le dossier parent de l'exe publié.
using System.Diagnostics;

var dir = AppContext.BaseDirectory;
var script = Path.GetFullPath(Path.Combine(dir, "..", "basculer_widgets.py"));
if (!File.Exists(script))
    script = Path.GetFullPath(Path.Combine(dir, "basculer_widgets.py"));

// Environnement Python dédié (avec psutil) à côté du script, sinon Python système
var pythonw = Path.Combine(Path.GetDirectoryName(script)!, ".venv", "Scripts", "pythonw.exe");
if (!File.Exists(pythonw)) pythonw = @"C:\Program Files\Python314\pythonw.exe";
if (!File.Exists(pythonw)) pythonw = "pythonw.exe";

var psi = new ProcessStartInfo(pythonw)
{
    UseShellExecute = false,
    CreateNoWindow = true,
    WorkingDirectory = Path.GetDirectoryName(script)!,
};
psi.ArgumentList.Add(script);

var log = Path.Combine(Path.GetDirectoryName(script)!, "basculer.log");
try
{
    File.AppendAllText(log, $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} exe lancé ({pythonw} {script})\n");
    using var p = Process.Start(psi);
    p?.WaitForExit(30_000);
}
catch (Exception e)
{
    try { File.AppendAllText(log, $"{DateTime.Now:yyyy-MM-dd HH:mm:ss} ERREUR exe : {e}\n"); } catch { }
}
