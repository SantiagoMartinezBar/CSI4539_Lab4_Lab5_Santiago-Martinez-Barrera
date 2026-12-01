# CSI4539 — Laboratoire 4

Le volet réseau couvre R1 à R8. La [politique numérotée](dossier/politique.md) décrit les propriétés que traduisent le pare-feu et la décision SPARK. Le [dossier d’essais](dossier/essais.md) indique les résultats attendus, les traces exigées et les validations disponibles.

Le [rapport en français](dossier/rapport.md) présente les résultats et les limites de la phase 1. Le [guide de présentation sur Mac](dossier/presentation-mac.md) décrit la préparation et l’ordre des essais en direct.

## Banc du cours

Dans la VM SEED, utiliser le fichier Compose distribué sur Brightspace et exécuter `docker compose up -d` depuis son répertoire. Repérer le routeur avec `docker compose ps`, puis y vérifier les interfaces avec `ip -4 -br addr`. Rendre le dépôt accessible depuis les conteneurs qui exécutent les scripts, et conserver les captures sur un volume partagé ou les copier vers la VM.

### Captures et détection (T1–T3)

Dans le routeur ou le point de capture du banc, lancer le script pour chacun des trois modes, substituer le vrai nom de l’interface à `eth1` et arrêter chaque capture avec Ctrl+C après le trafic de cours prévu.

```bash
./reseau/capturer.sh eth1 captures protocole
./reseau/capturer.sh eth1 captures hote
./reseau/capturer.sh eth1 captures sous-reseau
```

Ouvrir chaque fichier dans Wireshark sur la VM et relever les champs indiqués dans le dossier d’essais. Conserver les captures des scénarios du cours séparément.

La règle Snort 3 fournie vise l’hypothèse d’ouvertures TCP répétées vers des ports hors politique. Elle est à valider contre les captures choisies pour l’investigation. Avec la configuration Snort 3 du banc, sans autre règle portant le SID 1000001, rejouer hors ligne chaque PCAP et comparer les résultats pour ce SID.

```bash
snort -c /chemin/snort.lua -R reseau/detection.rules -r captures/fautive.pcap -A alert_fast
snort -c /chemin/snort.lua -R reseau/detection.rules -r captures/normale.pcap -A alert_fast
```

### Pare-feu (T4, T5, T7)

Dans le routeur SEED uniquement, avec les privilèges prévus par le banc, substituer les noms réels des interfaces. Le premier argument d’interface doit porter `192.168.60.11/24`, le second `10.9.0.11/24`.

```bash
./reseau/charger.sh --test eth1 eth0
./reseau/charger.sh --apply eth1 eth0
iptables -L FORWARD -n -v -x --line-numbers
```

Le chargement remplace les règles IPv4 de FORWARD. Comparer les compteurs avant et après chaque essai et recueillir les refus `L4 P1 DROP` dans le journal noyau de la VM SEED.

### Décision SPARK (T6)

Depuis la racine, avec GNAT, gprbuild et GNATprove sur le PATH.

```bash
gprbuild -p -P spark/decision.gpr
./spark/bin/test_decision
gnatprove -P spark/decision.gpr -u politique.adb --mode=flow --level=2 --report=all
gnatprove -P spark/decision.gpr -u politique.adb --mode=prove --level=2 --report=all
```

Les 13 cas exécutables vérifient la décision abstraite. Le tableau T7 demande en plus les décisions mesurées sur le routeur. Pour la démo, préparer T1, T3, T4, T5, T6 et T7. Poser le tag `phase1` sur la révision de gel après collecte et vérification des traces.

## Sources et déclaration d’IA

Sources utilisées : énoncé du projet final CEG4799/CSI4539A, version 1.0 du 16 novembre 2026, et présentation « Projet final — Laboratoires 4 et 5 ». Les commandes s’appuient sur les interfaces de tcpdump, Snort 3, iptables et GNATprove.

Codex (GPT-6) a servi à lire les exigences, rédiger la politique, les scripts et le modèle SPARK, préparer les essais et vérifier les résultats consignés. Le dossier final doit refléter la validation et les contributions réelles de l’équipe.
