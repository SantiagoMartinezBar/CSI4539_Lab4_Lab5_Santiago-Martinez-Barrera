#ifndef MODELE_C_H
#define MODELE_C_H

#include <stdbool.h>
#include <stddef.h>

enum { CLIENTS = 4, QUOTA = 10, CAPACITE = 256, MAX_REQUETE = 256 };
enum role { LECTEUR, OPERATEUR, ADMINISTRATEUR };
enum verdict { ACCORD, INVALIDE, INTERDIT, DEBIT, HORLOGE };

struct entree {
    int client;
    int role;
    long long date;
    int decision;
};

struct compteur {
    long long dates[QUOTA];
    unsigned suivant;
    unsigned nombre;
};

struct moniteur_c {
    struct entree journal[CAPACITE];
    unsigned tete;
    unsigned nombre;
    struct compteur clients[CLIENTS];
    long long dernier;
};

void init_c(struct moniteur_c *s);
int traiter_c(struct moniteur_c *s, int client, int role, long long date,
              const unsigned char *octets, size_t longueur, bool *ecrase);
bool retirer_c(struct moniteur_c *s, struct entree *e);

#endif
