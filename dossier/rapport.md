# Laboratoire 4 — Du paquet capturé à la politique prouvée

## Objectif et périmètre

J’ai étudié la politique IPv4 d’un routeur entre le réseau interne `192.168.60.0/24` et le réseau externe de cours `10.9.0.0/24`. J’ai retenu TCP/443 comme seul service que l’interne peut ouvrir vers l’externe. Ce choix rend la liste blanche facile à vérifier et reste une hypothèse à confirmer avec la configuration fournie. Dans ce chapitre, je présente les résultats de la phase 1 ainsi que les observations qui restent à recueillir.

## Observation du réseau — R1 et R2

J’ai préparé trois filtres BPF couvrant le protocole (`tcp`), l’hôte (`ip and host 192.168.60.11`) et le sous-réseau (`ip and net 192.168.60.0/24`). J’ai vérifié que tcpdump compile les trois expressions. Pour T1, je dois encore comparer dans Wireshark les ports et drapeaux TCP du premier PCAP, les adresses IP du second et les préfixes réseau du troisième. La compilation des filtres vérifie leur syntaxe. Les captures du banc sont nécessaires pour juger leur effet sur le trafic observé.

Pour R2, je dois relever, pour chaque scénario Brightspace, la propriété supposée, l’événement observé et sa contre-mesure, avec le nom du PCAP et les numéros de trame. Les deux documents disponibles renvoient au dossier SEED distribué séparément. Je n’ai donc aucune trace de scénario à analyser ici.

## Investigation et détection (L4-B) — R3 et R4

J’ai retenu comme hypothèse de travail que des SYN répétés vers un port hors politique peuvent provenir soit des retransmissions d’une même connexion, soit de plusieurs ouvertures distinctes. Pour distinguer les deux, je comparerai les quadruplets adresse et port source/destination, les numéros de séquence, les réponses et les écarts d’horodatage. Je relèverai le nombre de SYN et de quadruplets distincts sur la trace étudiée et sur une trace normale comparable. Une capture à un seul point permet de décrire les paquets vus à cet endroit. L’intention de l’émetteur et la livraison finale nécessitent d’autres éléments.

J’ai préparé une règle Snort qui combine une signature de SYN vers un port autre que 443 avec un seuil par IP source sur dix secondes. Une retransmission ou une application mal configurée peut aussi contribuer au seuil. Pour conclure T2 et T3, je dois examiner les PCAP, vérifier que cette signature correspond à l’anomalie mesurée et conserver les deux sorties de rejeu. Le résultat du rejeu reste à mesurer sur les deux captures du cours.

## Politique de filtrage (L4-A) — R5 et R6

J’ai choisi une liste blanche, car une liste noire laisse passer les services encore inconnus de l’administrateur. J’ai choisi le suivi de connexions, car un filtre sans état devrait déduire le sens d’un échange uniquement de ses ports et drapeaux. Ma politique refuse par défaut (P1), autorise l’ouverture TCP/443 de l’interne vers l’externe (P2), permet les flux établis ou associés entre ces deux zones (P3) et journalise les refus (P4).

J’ai validé la configuration rendue avec `iptables-restore --test --noflush` dans un conteneur sans réseau. Sur le routeur SEED, je dois encore vérifier le journal et le compteur du refus par défaut (T4), puis comparer le retour d’une session existante à un flux non sollicité (T5). Les résultats dépendent du classement conntrack et du sens des interfaces.

## Décision SPARK et conformité — R7 et R8

J’ai vérifié 13 cas de décision avec GNAT et les contrats activés. GNATprove a prouvé la postcondition au niveau 2. La décision est vraie exactement pour les deux formes d’autorisation de la politique. Le rapport recense aussi la terminaison, zéro obligation ouverte et aucun contrôle d’exécution généré pour ces comparaisons de valeurs typées. La fonction suppose que les zones et états lui sont déjà correctement fournis.

J’ai préparé un tableau de 13 décisions attendues et un contre-exemple à mesurer. Dans la variante où le port 443 est omis de P2, une ouverture ordinaire vers le port 444 devrait atteindre la règle d’acceptation. Après rétablissement de P2, un nouvel échange vers ce port devrait atteindre le journal de refus. Je dois relever les compteurs avant et après, avec au moins dix décisions observées dans FORWARD. Cette comparaison vérifiera la traduction concrète des propriétés que le contrat exprime dans le modèle abstrait.

## Conclusion et traçabilité

J’ai vérifié le modèle, sa postcondition, la syntaxe des filtres et le chargement à blanc des règles. Les résultats du banc restent à recueillir pour T1 à T5 et T7. Je me réfère à l’énoncé du 16 novembre 2026 et à la présentation « Projet final — Laboratoires 4 et 5 ». J’ai utilisé Codex (GPT-6) pour analyser les exigences, préparer le code et les commandes, interpréter les résultats disponibles et rédiger ce chapitre. Le dépôt contient la politique, le dossier d’essais et la sortie de GNATprove.
