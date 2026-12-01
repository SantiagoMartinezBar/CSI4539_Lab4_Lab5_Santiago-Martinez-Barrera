# Démonstration de la phase 1 depuis un Mac

Le Mac sert à présenter le terminal et à lire les PCAP dans Wireshark. Le réseau SEED, Netfilter et conntrack s’exécutent dans la machine Linux du cours. Sur un Mac Intel, utiliser la VM fournie si elle est compatible avec l’hyperviseur installé. Sur Apple Silicon, utiliser l’image ARM du cours si elle existe, ou accéder à une machine Linux x86-64 du cours depuis le Mac si l’image fournie est x86-64. Docker Desktop sur le Mac ne remplace pas la topologie ni le routeur fournis.

## Avant la démonstration

1. Installer Wireshark sur macOS pour la lecture des fichiers. Ouvrir la console de la VM ou se connecter à la machine Linux du cours par le moyen autorisé. Vérifier que les deux fenêtres sont lisibles en partage d’écran.
2. Placer la révision à démontrer et le dossier Compose de Brightspace sur Linux. Vérifier `docker compose version`, `tcpdump --version`, `snort -V`, `gnatprove --version` et `gprbuild --version` aux endroits où ils seront utilisés. Démarrer le banc avec `docker compose up -d` depuis le dossier fourni. Noter le nom du routeur ainsi que les interfaces associées à `192.168.60.11/24` et `10.9.0.11/24`.
3. Copier les PCAP déjà recueillis vers le Mac avec le dossier partagé de la VM ou le transfert de fichiers de la machine de cours. Les ouvrir avec **Fichier → Ouvrir** dans Wireshark. Préparer une trace fautive et une trace normale pour Snort.
4. Sur Linux, lancer à blanc le chargement du jeu complet et préparer les captures, états conntrack, compteurs et sorties avant/après correspondant à la révision présentée. Répéter les commandes du README depuis les mêmes répertoires, avec les véritables interfaces et le fichier `snort.lua` du banc.
5. Depuis le dépôt Linux, vérifier la construction et la preuve. Vérifier que les commandes de version et le premier passage complet réussissent.

```bash
gprbuild -p -P spark/decision.gpr
./spark/bin/test_decision
gnatprove -P spark/decision.gpr -u politique.adb --mode=prove --level=2 --report=all
```

## Séquence de 10 minutes

| Temps | Essai | À montrer |
| --- | --- | --- |
| 0–2 min | T1 | Lancer une capture filtrée sur Linux. Ouvrir le PCAP côté Mac et désigner le champ correspondant au filtre. |
| 2–3 min | T3 | Rejouer les PCAP fautive et normale dans Snort sur Linux. Montrer le SID de la règle et comparer les deux sorties. |
| 3–5 min | T4, T5 | Montrer un refus journalisé, puis le compteur qui augmente pour un retour de connexion autorisé. Comparer avec le retour non sollicité. |
| 5–7 min | T6 | Relancer GNATprove, montrer la postcondition et expliquer la portée du modèle. |
| 7–10 min | T7 | Montrer le cas TCP/444 avec et sans le critère de port sur le banc, puis recharger les règles versionnées et vérifier leurs compteurs. |

Réserver ensuite cinq minutes aux questions individuelles. Savoir expliquer les filtres, le classement des zones, les états de connexion et le contrat SPARK. Les commandes détaillées et les vérifications incomplètes sont citées dans le [README](../README.md) et le [dossier d’essais](essais.md).
