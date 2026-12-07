# Laboratoire 5 — Moniteur de politique

## Architecture

J’ai ajouté au projet réseau un moniteur local en Ada/SPARK. Une décision associe une requête, un client, un rôle et un instant. Je reçois ces métadonnées d’un appelant de confiance, je contrôle le quota, puis je valide la requête avant d’appliquer la liste blanche. Le moniteur rend un verdict et le journal associe à ce verdict le client, le rôle et l’instant. Le banc transmet des octets au moniteur et compare le résultat au modèle C. Une décision d’accord reste une donnée de sortie.

## Validation et décision (L5-B)

J’ai repris les contrats et l’implémentation du validateur du Lab 3. La borne d’origine était de 100 octets. J’ai porté la constante à 256 conformément à M1 et j’ai relancé les preuves. Le jeu de caractères reste composé des lettres ASCII, des chiffres, du point, du tiret et du soulignement. La validité syntaxique ouvre seulement l’étape suivante. Les requêtes de 255 ou 256 caractères bien formés mais inconnues sont refusées par la liste blanche, tandis que celles de 257 octets sont refusées par le validateur.

| Commande et option | Lecteur | Opérateur | Administrateur |
| --- | --- | --- | --- |
| STATUS | Oui | Oui | Oui |
| PROBE.HTTPS | Refus | Oui | Oui |
| RETURN.HTTPS | Refus | Refus | Oui |

J’ai utilisé la clarification de l’enseignant sur R7/M2 pour conserver la fonction réseau et ajouter une couche d’adaptation. PROBE.HTTPS représente l’ouverture TCP/443 de l’interne vers l’externe. RETURN.HTTPS représente un retour déjà établi. La décision réseau de la phase 1 est appelée pour ces deux commandes. STATUS est une décision locale. Cette matrice concrète est un choix de conception. Le courriel confirme l’adaptation permise, mais le détail du changement M6 annoncé en séance reste à confirmer.

## Quota et horloge (L5-B)

J’ai réservé à chacun des quatre clients une fenêtre circulaire de dix instants, exprimés en millisecondes monotones. Quand dix requêtes ont été comptées, la prochaine est refusée si son instant est à moins de 1 000 ms de la plus ancienne. À exactement 1 000 ms, l’ancienne occurrence sort de la fenêtre et la nouvelle peut être évaluée. Une entrée syntaxiquement invalide consomme un créneau si elle atteint la validation. Un dépassement est journalisé sans prolonger la fenêtre. Un recul d’horloge est refusé et journalisé. Les essais sur 999, 1 000 et 1 001 ms vérifient la frontière glissante et distinguent les quotas des clients et des instances.

## Audit circulaire (L5-A)

J’ai choisi un tableau statique de 256 entrées, une tête et un compteur. L’ajout et le retrait prennent un nombre constant d’opérations. Tant que le tableau a une place libre, l’ajout va à la fin logique. Quand il est plein, le nouvel événement remplace le plus ancien, la tête avance, et le moniteur renvoie le signal `Ecrase`. L’appelant doit traiter ce signal si l’historique doit être conservé en dehors de la mémoire du moniteur. Le retrait conserve l’ordre FIFO des événements retenus. J’ai injecté 260 événements et vérifié les quatre signaux, puis la lecture des 256 événements restants dans l’ordre exact. Une réinitialisation remet le quota, l’horloge et le journal à zéro.

## Contrats, preuve et diagnostic (L5-B)

J’ai prouvé au niveau 2 la postcondition de refus hors liste blanche, la cohérence des verdicts de quota et d’horloge avec l’état d’entrée, la taille et le signal d’écrasement après chaque ajout, l’identité du dernier événement et le retrait de l’événement de tête. L’analyse Linux porte sur le moniteur, le validateur et la politique réseau. Elle décharge 55 obligations, dont 21 contrôles d’exécution et 11 contrats fonctionnels. Le projet SPARK emploie `No_Allocators`, sans `pragma Assume` ni suppression de contrôle.

J’ai reproduit un défaut sur une variante de diagnostic où la tête n’avance pas après un écrasement. Avec une file pleine, cette omission place la nouvelle entrée à l’ancienne tête et viole le contrat qui la situe à la fin logique. J’ai conservé la modification et le résultat de GNATprove. Le banc du mutant échoue également à la 257e insertion, avec une erreur de postcondition. La version corrigée avance la tête, ce qui place l’ancienne case de tête à la fin logique. Le test FIFO confirme l’ordre sur l’ensemble des entrées, au-delà des propriétés ciblées par les contrats.

## État privé et référence C (L5-C)

J’ai utilisé un type Ada privé limité pour que le client ne puisse ni modifier directement la tête, ni copier l’état, ni réécrire les compteurs. La référence C utilise une structure et des fonctions avec un pointeur sur l’instance. Ses limites et conventions sont exprimées dans le code et vérifiées par comparaison dynamique. Le harnais entrelace les opérations sur deux instances et réinitialise l’une pendant que l’autre conserve sa trace. Les résultats montrent aussi que l’horloge et le quota d’une instance n’affectent pas l’autre.

## Corpus et portage (L5-D)

J’ai vérifié 33 entrées refusées et relu leur trace d’audit. J’ai réutilisé huit fichiers du Lab 2, encodé cinq cas textuels dérivés de la politique réseau et ajouté vingt cas de syntaxe, de bornes ou de contrôle d’accès. J’ai déduit les cinq cas réseau des propriétés P1 à P3. Le corpus du Lab 1, la capture d’anomalie et le corpus complémentaire n’étaient pas joints. Le total du banc est de 654 opérations concordantes avec les résultats prévus.

Le même script lance la construction, les essais et les analyses sur chaque plateforme. L’exécutable porte l’extension `.exe` sur Windows. Les octets sont transportés en hexadécimal, ce qui évite une dépendance aux fins de ligne ou à l’encodage de la console. Une machine virtuelle ne constitue pas une plateforme matérielle distincte.

| Vérification | Linux/GNAT | Windows/GNAT |
| --- | --- | --- |
| Construction Ada/C | Réussie (0,617 s) | Réussie |
| Banc C/Python | 654 opérations concordantes (0,056 s) | 654 opérations concordantes |
| GNATprove niveau 2 | 55 obligations déchargées (9,015 s) | 55 obligations déchargées (8,875 s) |
| Versions, messages et temps | GNAT 14.2, GNATprove FSF 15.0, flow 0,555 s | GNAT 15.1 et GNATprove FSF 15.0, flow 1,562 s |

Sous Windows, j’ai utilisé GPRbuild 26 pour la configuration Ada/C et un nom de workflow ASCII pour le passage de l’environnement à GNATprove. Les deux systèmes ont déchargé les mêmes obligations. Le temps varie selon la machine, la version du compilateur et la charge du runner. [Exécution et artefact Windows](https://github.com/SantiagoMartinezBar/CSI4539_Lab4_Lab5_Santiago-Martinez-Barrera/actions/runs/47912505179)

## Projet, limites et sources (L5-E)

J’ai relié les neuf exigences à leurs contrats, essais et traces dans les fiches. Le journal distingue les arbitrages techniques documentés et les informations propres à l’équipe. Le modèle suppose des appels sérialisés, une horloge et des rôles de confiance. La preuve couvre les unités SPARK. L’interface C, l’authentification de l’appelant, le temps réel, et l’écriture externe du journal restent à vérifier dans le système d’intégration.

J’ai utilisé l’énoncé du projet du 16 novembre 2026, ses diapositives, le courriel de clarification transmis par l’équipe enseignante, les deux fichiers source du validateur Lab 3 à la révision `02ac2be`, le corpus Lab 2 à la révision `b269bbc` et la politique réseau de ce dépôt. J’ai utilisé Codex (GPT-6) pour préparer le code et les essais, relancer les outils, analyser les résultats et rédiger le dossier.

Sources versionnées. [Validateur Lab 3](https://github.com/SantiagoMartinezBar/CSI4539_Lab3_Santiago-Martinez-Barrera/tree/02ac2be1dd696978d9856ec712cd64184302cedf/src) · [Corpus Lab 2](https://github.com/SantiagoMartinezBar/CSI4539_Lab2_Santiago-Martinez-Barrera/tree/b269bbc61e7286913a8ea9f8ef873cc2bea95359/corpus)
