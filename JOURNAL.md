# Journal de la phase 2

Dépôt d’équipe [CSI4539 Lab 4–5](https://github.com/SantiagoMartinezBar/CSI4539_Lab4_Lab5_Santiago-Martinez-Barrera).

| Date | Travail vérifiable | Trace |
| --- | --- | --- |
| 7 décembre 2026 | Audit des exigences, reprise du validateur et de R7, mise en œuvre Ada/C, tests et preuves Linux. | Historique Git et dossier de la phase 2. |
| 8 décembre 2026 | Démonstration prévue et questions individuelles. | Préparation dans `moniteur/README.md`. |
| 9 décembre 2026 | Remise prévue du dossier et des bilans individuels séparés. | Selon la procédure Brightspace de l’énoncé. |

## Arbitrages techniques

- Garder l’API R7, dont les garanties s’appliquent aux cas réseau typés, et ajouter un adaptateur pour les commandes exactes et les rôles. Le changement de borne 100 → 256 est vérifié par une nouvelle preuve.
- À la saturation de l’audit, conserver les événements récents et signaler chaque écrasement. Le rejet des nouveaux événements aurait conservé l’historique initial au prix de la trace de la décision courante. Le contrat et les essais vérifient le comportement retenu.
- Choisir dix instants par client, ce qui évite le double quota autour d’une seconde civile.

Ces arbitrages présentent les options techniques. Les membres doivent renseigner la répartition, la rotation et tout désaccord réellement discuté, avec leur décision commune et les contributions Git correspondantes. Chaque membre rédige et remet son propre bilan confidentiel.

Les obligations réglementaires couvrent l’usage autorisé et le règlement A-4 avec les sources et l’IA déclarées. Les consignes de réalisation couvrent la reproductibilité, la présence en démonstration et le format de remise. Les décisions de fonctionnement de l’équipe comprennent l’alternance des tâches de conception, preuve et validation.
