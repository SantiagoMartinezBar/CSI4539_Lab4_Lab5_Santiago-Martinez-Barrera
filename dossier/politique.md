# L4-A — Politique du routeur

Le banc de l’énoncé relie le réseau interne `192.168.60.0/24` au réseau externe de cours `10.9.0.0/24`. Le service retenu pour cette configuration est TCP/443 vers le réseau externe. Le choix du service est une hypothèse de conception à confirmer avec le banc fourni. Cette politique s’applique à IPv4 dans FORWARD.

| Propriété | Décision |
| --- | --- |
| P1 | Refuser tout trafic non explicitement autorisé. Une zone est reconnue par son interface et son préfixe IPv4. |
| P2 | Autoriser une nouvelle connexion TCP de l’interne vers l’externe si le port destination est 443 et si les drapeaux SYN, ACK, FIN et RST correspondent à une ouverture SYN seule. |
| P3 | Autoriser ESTABLISHED et RELATED entre les deux zones, dans les deux sens. Les états sont fournis par conntrack. |
| P4 | Journaliser les refus avec le préfixe `L4 P1 DROP` dans le journal noyau, puis appliquer le refus par défaut. |

Une liste noire permettrait de maintenir les services existants avec peu de règles, mais ouvrirait aussi tout nouveau service jusqu’à son ajout à la liste. La liste blanche borne les ouvertures à TCP/443 et rend l’ajout d’un service explicite.

Un filtre sans état devrait accepter les réponses selon leurs ports et drapeaux, que des paquets non sollicités peuvent aussi présenter. Le filtre à états s’appuie sur le suivi des sessions. Il dépend toutefois de l’état conntrack, des délais d’expiration et de la configuration des helpers. Les essais doivent partir d’un banc dédié sans flux résiduels lorsque les règles changent.

P4 relève du déploiement. Le modèle SPARK reçoit des zones et états déjà classifiés et retourne une décision booléenne. La livraison des messages du noyau dépend de la configuration de journalisation. Le banc doit vérifier les interfaces, les règles concurrentes, IPv6 et la correspondance entre les états observés et le modèle.
