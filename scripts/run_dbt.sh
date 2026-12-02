#!/usr/bin/env bash

# Se placer à la racine du projet (dossier parent de scripts/) | Move to the project root (parent folder of scripts/)
cd "$(dirname "$0")/.." || exit 1

# Créer le dossier de logs s'il n'existe pas | Create the logs folder if it does not exist
mkdir -p logs

# Activer l'environnement Python de dbt | Activate the dbt Python environment
# ATTENTION : modifier le chemin ci-dessous pour qu'il corresponde à l'emplacement de votre environnement virtuel | WARNING: change the path below to match the location of your virtual environment
source /home/fabrice-agbo/Documents/projects/istic/M2/edd/end_to_end/dbt/dbt/bin/activate

# Installer les packages dbt listés dans packages.yml | Install the dbt packages listed in packages.yml
dbt deps

# Exécuter les modèles, tests, seeds et snapshots dans l'ordre des dépendances, | Run models, tests, seeds and snapshots in dependency order,
# et ajouter toute la sortie (stdout et stderr) au fichier de log | and append all output (stdout and stderr) to the log file
# >>  ajoute la sortie à la fin du fichier au lieu de l'écraser | appends the output to the file instead of overwriting it
# 2>&1 envoie les messages d'erreur (stderr) au même endroit que la sortie normale (stdout) | sends error messages (stderr) to the same place as normal output (stdout)
dbt build >> logs/run_dbt.log 2>&1