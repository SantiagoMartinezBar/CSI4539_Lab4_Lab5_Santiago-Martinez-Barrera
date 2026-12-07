# Laboratoire 5 — Moniteur Ada/SPARK

La phase 2 ajoute la validation, les rôles, le quota par client et l’audit circulaire à la décision de la phase 1. Le moniteur retourne une décision à son appelant. Le banc traite les requêtes comme des données.

## Construire, tester et prouver

Depuis la racine du dépôt, avec GNAT, GPRbuild, GNATprove et Python 3.10 ou ultérieur sur le PATH.

```text
python moniteur/banc/valider.py traces-linux
```

Sous Windows, utiliser PowerShell et remplacer `traces-linux` par `traces-windows`. Sous Linux, remplacer `python` par `python3` si nécessaire. Le script enregistre la plateforme, les versions, les temps, les résultats du banc et les rapports `flow` et `prove`. Le workflow GitHub Actions « Phase 2 - GNAT Windows » télécharge les outils GNAT FSF vérifiés et exécute le même script sur Windows.

Commandes séparées pour la démonstration.

```text
gprbuild -p -P moniteur/moniteur.gpr
python moniteur/banc/test_moniteur.py
gnatprove -P moniteur/moniteur.gpr -u moniteur.adb -u input_validator.adb -u politique.adb --mode=prove --level=2 --report=all --checks-as-errors=on
```

## Banc interactif

Lancer `./moniteur/bin/demo` sur Linux (ou `.\moniteur\bin\demo.exe` dans PowerShell). Sur Mac, ouvrir le terminal de la machine Linux du cours ou la session Windows de démonstration et y lancer le binaire de cette plateforme. Les caractères après le dernier espace de `Q` représentent les octets de la requête en hexadécimal. Un tiret représente une requête vide.

| Commande | Effet |
| --- | --- |
| `R 0` | Réinitialiser l’instance 0 |
| `S 0` | Lire sa taille de journal |
| `Q 0 0 0 100 535441545553` | Soumettre STATUS à l’instance 0 pour le client 0, rôle Lecteur, à 100 ms |
| `P 0` | Dépiler le plus ancien événement |

Pour `Q`, le résultat contient le verdict et le signal d’écrasement. Les verdicts 0 à 4 sont accord, invalide, interdit, débit et horloge. Pour `P`, les colonnes sont client, rôle, instant et verdict. Les deux implémentations sont comparées à chaque opération. Les identités, rôles et instants donnés au moniteur par ce banc sont contrôlés localement. En intégration, ils doivent provenir de l’appelant de confiance.

## Six scénarios pour la démonstration du 8 décembre

| Temps | Montrer |
| --- | --- |
| 0–2 min | `S 0`, une requête et `R 0` pour illustrer le démarrage et le retour à l’état initial. |
| 2–4 min | Exécuter le scénario des rôles. Comparer Lecteur et Opérateur pour PROBE.HTTPS et afficher une entrée d’audit. |
| 4–6 min | Relancer le banc et montrer les résultats corpus, notamment NUL, 256 et 257 octets. |
| 6–9 min | Relancer GNATprove et montrer le contrat de refus. Comparer le diagnostic d’audit à la version corrigée. |
| 9–12 min | Montrer la 11e requête refusée, la frontière à 1 000 ms et les quatre écrasements signalés sur 260 insertions. |
| 12–15 min | Construire, prouver et exécuter sur Linux et Windows. Présenter les sorties T10 et leurs durées. |

Réserver ensuite cinq minutes aux questions individuelles. Savoir expliquer l’origine du rôle, l’interprétation de la fenêtre glissante, le déplacement de la tête et les limites de la preuve. [Rapport Phase 2](../dossier/phase2/rapport.md)

Dans une copie de travail de démonstration, appliquer temporairement
`git apply -p1 --directory=moniteur/src dossier/phase2/contre-exemple.diff`.
Relancer GNATprove et le banc pour reproduire le défaut d’audit. Rétablir la
version corrigée avec
`git apply -R -p1 --directory=moniteur/src dossier/phase2/contre-exemple.diff`,
puis répéter les deux vérifications.
