@echo off
:: Se placer à la racine du projet (dossier parent de scripts\) | Move to the project root (parent folder of scripts\)
:: /d permet aussi de changer de lecteur (ex. C: vers D:) | /d also allows switching drives (e.g. C: to D:)
:: %~dp0 = dossier où se trouve ce script | %~dp0 = folder where this script is located
cd /d "%~dp0.."

:: Créer le dossier de logs s'il n'existe pas | Create the logs folder if it does not exist
if not exist logs mkdir logs

:: Activer l'environnement Python de dbt | Activate the dbt Python environment
:: call est nécessaire pour que le script continue après l'activation | call is required so the script continues after the activation
:: ATTENTION : modifier le chemin ci-dessous pour qu'il corresponde à l'emplacement de votre environnement virtuel | WARNING: change the path below to match the location of your virtual environment
call D:\DEV_DBT\IPRETV2\dbt-env\Scripts\activate

:: Installer les packages dbt listés dans packages.yml | Install the dbt packages listed in packages.yml
dbt deps

:: Exécuter les modèles, tests, seeds et snapshots dans l'ordre des dépendances, | Run models, tests, seeds and snapshots in dependency order,
:: et ajouter toute la sortie (stdout et stderr) au fichier de log | and append all output (stdout and stderr) to the log file
:: >>   ajoute la sortie à la fin du fichier au lieu de l'écraser | >>   appends the output to the end of the file instead of overwriting it
:: 2>&1 envoie les messages d'erreur (stderr) au même endroit que la sortie normale (stdout) | 2>&1 sends error messages (stderr) to the same place as normal output (stdout)
dbt build >> logs\run_dbt.log 2>&1