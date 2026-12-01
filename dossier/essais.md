# Dossier d’essais — phase 1

| Essai | Exigence | Critère et preuve à conserver | État |
| --- | --- | --- | --- |
| T1 | R1 | Trois PCAP BPF et captures Wireshark annotées | Filtres compilés avec tcpdump, capture SEED à faire |
| T2 | R2, R3 (L4-B) | Une PCAP par scénario, tableau d’observation, enquête mesurée | Matériel Brightspace requis |
| T3 | R4 | Rejeu de deux PCAP, SID 1000001 sur la fautive et aucun sur la normale | Règle proposée, rejeu à faire |
| T4 | R5, R6 (L4-A) | Refus journalisé et compteur FORWARD | Vérification sur routeur à faire |
| T5 | R6 | Retour de session autorisé et retour non sollicité refusé | Vérification sur routeur à faire |
| T6 | R7 | Contrat SPARK, absence d’erreur d’exécution et refus hors politique | Postcondition prouvée, aucune obligation ouverte |
| T7 | R8 | Tableau des décisions attendues/mesurées et écart avant/après | 13 cas du modèle réussis, mesures routeur à faire |

## R1 — Annotation à relever en relisant les captures

| Filtre BPF | Couche et champs | Question à vérifier |
| --- | --- | --- |
| `tcp` | Transport, ports et drapeaux | Les trames retenues transportent-elles toutes du TCP ? |
| `ip and host 192.168.60.11` | Réseau, IPv4 source et destination | De quel côté apparaît l’adresse du routeur interne ? |
| `ip and net 192.168.60.0/24` | Réseau, IPv4 source et destination | Quels échanges impliquent le réseau interne ? |

## R2–R4 — Observation et enquête L4-B

Pour chaque scénario SEED, consigner le nom du scénario, la PCAP, les numéros de trame, la propriété supposée, l’événement observé et la contre-mesure. L’énoncé et les diapositives renvoient aux scénarios Brightspace sans en fournir la liste ni les captures.

Hypothèse de travail pour R3 : si la trace choisie montre plusieurs tentatives de connexion hors politique, déterminer si le compteur est surtout alimenté par des réémissions d’un même SYN ou par des ouvertures distinctes. Comparer les horodatages, quadruplets IPv4/ports, numéros de séquence et réponses TCP sur la PCAP fautive et sur une PCAP normale comparable. Consigner le nombre de SYN, le nombre de quadruplets distincts et l’intervalle temporel. Une capture prise à un seul point ne prouve ni l’intention de l’émetteur ni la réception des paquets au-delà de ce point.

La règle R4 combine une signature de SYN de l’interne vers un port TCP externe autre que 443, avec un seuil par adresse source de cinq occurrences sur dix secondes. Les réémissions, un logiciel mal configuré et les connexions légitimes vers des ports fermés peuvent contribuer au déclenchement. Vérifier la règle contre la cause réellement retenue en R3 et adapter sa signature si les captures montrent une autre anomalie.

## R8 — Tableau de conformité

Les cas suivent l’ordre de `spark/test_decision.adb`. Relever séparément, sur le routeur, l’état conntrack, le compteur de la règle touchée et la trace. Pour un refus, conserver le compteur de refus et la ligne de journal correspondante.

| Cas | Source → destination | État | Paquet | Attendu | Observé sur le banc |
| --- | --- | --- | --- | --- | --- |
| 1 | Int. → Ext. | NEW | TCP 443 SYN | Accepter | À mesurer |
| 2 | Int. → Ext. | NEW | TCP 442 SYN | Refuser | À mesurer |
| 3 | Int. → Ext. | NEW | TCP 444 SYN | Refuser | À mesurer |
| 4 | Int. → Ext. | NEW | UDP 443 | Refuser | À mesurer |
| 5 | Ext. → Int. | NEW | TCP 443 SYN | Refuser | À mesurer |
| 6 | Int. → Ext. | NEW | TCP 443 sans ouverture SYN | Refuser | À mesurer |
| 7 | Ext. → Int. | ESTABLISHED | TCP retour 49152 | Accepter | À mesurer |
| 8 | Int. → Ext. | ESTABLISHED | TCP 443 suite | Accepter | À mesurer |
| 9 | Ext. → Int. | RELATED | ICMP associé | Accepter | À mesurer |
| 10 | Ext. → Int. | INVALID | TCP vers 49152 | Refuser | À mesurer |
| 11 | Int. → Ext. | UNTRACKED | TCP 443 SYN | Refuser | À mesurer |
| 12 | Hors zone → Ext. | NEW | TCP 443 SYN | Refuser | À mesurer si routable |
| 13 | Int. → Int. | ESTABLISHED | TCP 443 | Refuser | À mesurer si traversée FORWARD |

Sélectionner au moins dix paquets qui traversent réellement FORWARD et consigner tout remplacement de cas. Pour T7, omettre temporairement le critère de port de P2 sur le routeur de cours, utiliser une connexion ordinaire de test vers le port 444 d’un conteneur du banc et noter le compteur de P2 avant/après. Recharger ensuite le fichier versionné et répéter avec une nouvelle connexion, sans état résiduel de l’essai précédent. L’écart attendu est un SYN compté comme accepté par P2 dans la version défectueuse puis journalisé et refusé par P1 dans la version corrigée. Cette comparaison reste à mesurer.

## Résultats vérifiés dans le cloud

- GNAT 14 et gprbuild ont compilé et lié le projet. Les 13 cas exécutables ont réussi avec les contrats activés.
- tcpdump a compilé les trois expressions BPF. Les deux scripts Bash passent `bash -n`.
- `iptables-restore --test --noflush` a validé le rendu dans un conteneur sans réseau. Ce test de configuration ne génère aucun flux.
- GNATprove a analysé la seule unité `Politique` en modes `flow` et `prove` (niveau 2). La postcondition a été prouvée par CVC5, la terminaison par l’analyse de flux. Aucune obligation n’est ouverte. Le rapport ne recense aucun contrôle d’exécution pour cette fonction, qui compare des valeurs déjà typées sans calcul arithmétique ni indexation. Aucun `pragma Assume` n’a été utilisé. [Rapport GNATprove](gnatprove.txt)
