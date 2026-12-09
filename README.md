# Basculer widgets

Un seul clic pour **ouvrir ou fermer d'un coup tous les widgets de bureau** :
- si au moins un widget est ouvert, ils sont tous fermés proprement ;
- sinon, ils sont tous relancés.

Il gère les widgets suivants :

- [Bitcoin](https://github.com/choisnel56-ui/bitcoin-widget)
- [Réseau](https://github.com/choisnel56-ui/reseau-widget)
- [Nettoyage](https://github.com/choisnel56-ui/nettoyage-widget)
- [Moniteur PC](https://github.com/choisnel56-ui/MoniteurPC)
- [Sonde Réseau](https://github.com/choisnel56-ui/SondeReseauWin)

> Capture à ajouter.

## Fonctionnement

- `basculer_widgets.py` repère chaque widget par le nom de son programme ou par sa ligne de commande (avec `psutil`).
- Pour fermer, il envoie à la fenêtre une demande de fermeture normale. Le widget peut ainsi enregistrer sa position et ses réglages.
- Moniteur PC est lancé et arrêté par sa tâche planifiée (`MoniteurPC`).
- Les autres widgets sont relancés par leur raccourci du dossier Démarrage (`%APPDATA%\Microsoft\Windows\Start Menu\Programs\Startup`), ou par leur exécutable.
- Le petit programme `launcher` (C#) sert de **bouton pour la barre des tâches** : il lance le script sans ouvrir de fenêtre de console.

Pour ajouter ou retirer un widget, modifiez la liste `WIDGETS` dans `basculer_widgets.py`.

## Prérequis

- Windows 10 ou 11.
- [Python 3](https://www.python.org/downloads/) avec `psutil` : `python -m pip install psutil`. Un environnement `.venv` placé à côté du script est utilisé en priorité s'il existe.
- Pour le bouton de barre des tâches : le [SDK .NET 10](https://dotnet.microsoft.com/download).

## Installation

```powershell
# 1. Dépendance Python (dans un environnement dédié, conseillé)
python -m venv .venv
.\.venv\Scripts\python -m pip install psutil

# 2. Bouton de barre des tâches (l'exe doit être dans le sous-dossier app\)
dotnet publish launcher -c Release -o app
```

Ensuite, faites un clic droit sur `app\BasculerWidgets.exe`, puis choisissez **Épingler à la barre des tâches**.

Pour un essai sans le bouton : `.venv\Scripts\pythonw.exe basculer_widgets.py`

Les événements sont notés dans `basculer.log`, à côté du script.

## Icônes

`make_icons.ps1` génère les icônes (.ico en plusieurs tailles) des widgets Bitcoin, Réseau et Nettoyage. Il les écrit dans le dossier de chaque widget, sous `%USERPROFILE%\claude\` par défaut : modifiez `$root` au début de la liste pour changer ce dossier.

## Technologies

- Python 3, `psutil`, API Windows via `ctypes`
- C# / .NET 10, pour le lanceur

## Licence

Distribué sous licence [MIT](LICENSE) : vous pouvez utiliser, copier, modifier et redistribuer ce code librement, à condition de conserver la mention de copyright et le texte de la licence. Le logiciel est fourni « tel quel », sans garantie.
