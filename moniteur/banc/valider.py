"""Construit, exécute T9 et conserve les traces T8/T10 sur la plateforme courante."""

import argparse
import os
from pathlib import Path
import platform
import shutil
import subprocess
import sys
import time

RACINE = Path(__file__).resolve().parents[2]
PROJET = "moniteur/moniteur.gpr"


def lancer(trace, nom, commande):
    debut = time.monotonic()
    ligne = f"> {' '.join(commande)}"
    print(ligne, flush=True)
    with (trace / nom).open("w", encoding="utf-8") as sortie:
        sortie.write(ligne + "\n")
        sortie.flush()
        resultat = subprocess.run(
            commande, cwd=RACINE, stdout=sortie, stderr=subprocess.STDOUT,
            env={**os.environ, "PYTHONIOENCODING": "utf-8"}, check=False,
        )
        duree = time.monotonic() - debut
        sortie.write(f"\nSortie : {resultat.returncode} | Durée : {duree:.3f} s\n")
    print(f"{nom}: code {resultat.returncode}, {duree:.3f} s", flush=True)
    resultat.check_returncode()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("traces", type=Path)
    args = parser.parse_args()
    trace = args.traces.resolve()
    trace.mkdir(parents=True, exist_ok=True)
    (trace / "plateforme.txt").write_text(
        f"{platform.platform()}\nPython {platform.python_version()}\n", encoding="utf-8"
    )
    for outil in ("gprbuild", "gnatls", "gnatprove"):
        lancer(trace, f"{outil}-version.txt", [outil, "--version"])
    lancer(trace, "build.txt", ["gprbuild", "-p", "-P", PROJET])
    lancer(trace, "tests.txt", [sys.executable, "moniteur/banc/test_moniteur.py"])
    for mode in ("flow", "prove"):
        rapport = RACINE / "moniteur/obj/gnatprove/gnatprove.out"
        rapport.unlink(missing_ok=True)
        try:
            lancer(trace, f"{mode}.txt", [
                "gnatprove", "-P", PROJET, "-u", "moniteur.adb",
                "-u", "input_validator.adb", "-u", "politique.adb",
                f"--mode={mode}", "--level=2", "--report=all", "--checks-as-errors=on",
            ])
        finally:
            if rapport.exists():
                shutil.copyfile(rapport, trace / f"{mode}-rapport.txt")
