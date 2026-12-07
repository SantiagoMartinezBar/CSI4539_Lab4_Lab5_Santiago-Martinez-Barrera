# Fiches et matrice des exigences

| Exigence et objectif | Contrat ou invariant | Cas et trace | Preuve et composante |
| --- | --- | --- | --- |
| M1, n’évaluer que les octets permis | Validateur Lab 3, 1 à 256 octets ASCII autorisés. `Decide` arrête la décision sur le verdict invalide. | T8, T9. Vide, 255/256/257 octets, NUL, UTF-8 dans `tests.txt`. | Contrats du validateur prouvés, L5-B. |
| M2, décider par liste blanche et rôle | `Traiter` n’accorde que si `Permission`. R7 est appelée par l’adaptation réseau. | T8, T9. Matrice des neuf combinaisons rôle/commande. | Postcondition de refus hors liste prouvée, L5-B. |
| M3, auditer chaque verdict | Taille 0 à 256, dernier événement ajouté, signal en cas d’écrasement et retrait à la tête. | T9. 260 événements, quatre signaux et 256 lectures FIFO. | Postconditions d’ajout et de retrait prouvées, L5-A. |
| M4, limiter par client | Verdict débit si quota atteint dans une fenêtre glissante de 1 000 ms. | T8, T9. 11e refus, échéance exacte, horloge et clients indépendants. | Verdicts débit et horloge prouvés par rapport à l’état précédent, L5-B. |
| M5, prouver le moniteur | `No_Allocators` et contrats, zéro hypothèse introduite par pragma. | T8. Rapports `flow-rapport.txt`, `prove-rapport.txt`, diagnostic avant/après. | 55 obligations Linux closes au niveau 2, L5-B. |
| M6, encapsuler et comparer | Type privé limité, initialisation explicite, référence C par instance. | T9. Deux instances, réinitialisation isolée. | Contrat du journal vide après remise à zéro. Détail du changement annoncé en séance à confirmer, L5-C. |
| M7, exercer l’interface | Le C compare deux implémentations. Python vérifie le verdict, l’audit et le signal attendus. | T9. 33 refus audités, charge et saturation, `tests.txt` et `audit-extrait.txt`. | Résultats dynamiques. Corpus Lab 1 et complémentaire et PCAP à intégrer, L5-D. |
| M8, reproduire sur deux systèmes | Même projet GPR et même procédure de validation. | T10. Traces Linux et Windows et tableau de portage. | Analyse et essais selon les relevés de chaque système, L5-D. |
| M9, rendre le dossier traçable | Chaque exigence est reliée au contrat ou à l’invariant, à un essai et à une trace. | Dossier et `JOURNAL.md`. | Bilan individuel, rotations et contributions à déclarer par leurs auteurs, L5-E. |
