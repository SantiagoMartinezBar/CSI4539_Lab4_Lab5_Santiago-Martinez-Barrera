#include "modele_c.h"

#include <errno.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

enum { OCTETS = 4096 };
extern void ada_init(int i);
extern int ada_count(int i);
extern int ada_query(int i, int client, int role, long long date,
                     const unsigned char *octets, int longueur);
extern void ada_pop(int i, int *trouve, int *client, int *role,
                    long long *date, int *decision);

static bool nombre(const char *texte, long long maximum, long long *resultat)
{
    if (texte == NULL || texte[0] < '0' || texte[0] > '9')
        return false;
    char *fin;
    errno = 0;
    *resultat = strtoll(texte, &fin, 10);
    return errno == 0 && *fin == '\0' && *resultat <= maximum;
}

static int nibble(char code)
{
    if (code >= '0' && code <= '9')
        return code - '0';
    if (code >= 'a' && code <= 'f')
        return code - 'a' + 10;
    return -1;
}

static int decoder(const char *hex, unsigned char octets[OCTETS])
{
    if (hex == NULL)
        return -1;
    if (strcmp(hex, "-") == 0)
        return 0;
    size_t taille = strlen(hex);
    if (taille % 2 != 0 || taille / 2 > OCTETS)
        return -1;
    for (size_t i = 0; i < taille / 2; ++i) {
        int haut = nibble(hex[2 * i]);
        int bas = nibble(hex[2 * i + 1]);
        if (haut < 0 || bas < 0)
            return -1;
        octets[i] = (unsigned char)(haut * 16 + bas);
    }
    return (int)(taille / 2);
}

static bool requete(int i, struct moniteur_c *etat)
{
    const char *separateurs = " \t\r\n";
    long long client, role, date;
    if (!nombre(strtok(NULL, separateurs), CLIENTS - 1, &client)
        || !nombre(strtok(NULL, separateurs), ADMINISTRATEUR, &role)
        || !nombre(strtok(NULL, separateurs), 9223372036854775807LL, &date))
        return false;

    unsigned char octets[OCTETS] = {0};
    int longueur = decoder(strtok(NULL, separateurs), octets);
    if (longueur < 0 || strtok(NULL, separateurs) != NULL)
        return false;

    bool ecrase;
    int decision = traiter_c(etat, (int)client, (int)role, date,
                             octets, (size_t)longueur, &ecrase);
    if (ada_query(i, (int)client, (int)role, date, octets, longueur)
        != decision + 16 * ecrase)
        return false;
    printf("Q %d %d\n", decision, ecrase);
    return true;
}

static bool retirer(int i, struct moniteur_c *etat)
{
    struct entree attendu, observe;
    int trouve;
    bool present = retirer_c(etat, &attendu);
    ada_pop(i, &trouve, &observe.client, &observe.role, &observe.date, &observe.decision);
    if (trouve != present)
        return false;
    if (!present) {
        puts("P EMPTY");
        return true;
    }
    if (attendu.client != observe.client || attendu.role != observe.role
        || attendu.date != observe.date || attendu.decision != observe.decision)
        return false;
    printf("P %d %d %lld %d\n", observe.client, observe.role, observe.date, observe.decision);
    return true;
}

int banc(void)
{
    const char *separateurs = " \t\r\n";
    struct moniteur_c etats[2] = {0};
    char ligne[2 * OCTETS + 96];
    unsigned numero = 0;

    while (fgets(ligne, sizeof ligne, stdin) != NULL) {
        ++numero;
        const char *op = strtok(ligne, separateurs);
        long long instance;
        if (op == NULL || strlen(op) != 1
            || !nombre(strtok(NULL, separateurs), 1, &instance))
            goto invalide;
        int i = (int)instance;
        struct moniteur_c *etat = &etats[i];

        if (*op == 'Q') {
            if (!requete(i, etat))
                goto invalide;
        } else {
            if (strtok(NULL, separateurs) != NULL)
                goto invalide;
            switch (*op) {
            case 'R':
                init_c(etat);
                ada_init(i);
                puts("R OK");
                break;
            case 'S':
                printf("S %u\n", etat->nombre);
                break;
            case 'P':
                if (!retirer(i, etat))
                    goto invalide;
                break;
            default:
                goto invalide;
            }
        }
        if (ada_count(i) != (int)etat->nombre)
            goto invalide;
    }
    return ferror(stdin) ? EXIT_FAILURE : EXIT_SUCCESS;

invalide:
    fprintf(stderr, "Ligne %u : commande invalide ou divergence Ada/C\n", numero);
    return EXIT_FAILURE;
}
