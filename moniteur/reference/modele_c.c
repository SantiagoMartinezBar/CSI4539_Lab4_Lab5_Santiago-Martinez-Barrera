#include "modele_c.h"

#include <string.h>

void init_c(struct moniteur_c *s)
{
    *s = (struct moniteur_c){0};
}

static bool correspond(const unsigned char *octets, size_t longueur, const char *commande)
{
    return longueur == strlen(commande) && memcmp(octets, commande, longueur) == 0;
}

static enum verdict decide(int role, const unsigned char *octets, size_t longueur)
{
    if (longueur == 0 || longueur > MAX_REQUETE)
        return INVALIDE;

    for (size_t i = 0; i < longueur; ++i) {
        unsigned char c = octets[i];
        bool autorise = (c >= 'A' && c <= 'Z') || (c >= 'a' && c <= 'z')
            || (c >= '0' && c <= '9') || c == '_' || c == '-' || c == '.';
        if (!autorise)
            return INVALIDE;
    }

    if (correspond(octets, longueur, "STATUS")
        || (role >= OPERATEUR && correspond(octets, longueur, "PROBE.HTTPS"))
        || (role == ADMINISTRATEUR && correspond(octets, longueur, "RETURN.HTTPS")))
        return ACCORD;
    return INTERDIT;
}

int traiter_c(struct moniteur_c *s, int client, int role, long long date,
              const unsigned char *octets, size_t longueur, bool *ecrase)
{
    enum verdict decision = HORLOGE;
    struct compteur *c = &s->clients[client];
    if (date >= s->dernier && date >= c->dates[c->suivant]) {
        s->dernier = date;
        if (c->nombre == QUOTA && date - c->dates[c->suivant] < 1000) {
            decision = DEBIT;
        } else {
            c->dates[c->suivant] = date;
            c->suivant = (c->suivant + 1) % QUOTA;
            if (c->nombre < QUOTA)
                ++c->nombre;
            decision = decide(role, octets, longueur);
        }
    }

    unsigned fin = (s->tete + s->nombre) % CAPACITE;
    s->journal[fin] = (struct entree){client, role, date, decision};
    *ecrase = s->nombre == CAPACITE;
    if (*ecrase)
        s->tete = (s->tete + 1) % CAPACITE;
    else
        ++s->nombre;
    return decision;
}

bool retirer_c(struct moniteur_c *s, struct entree *e)
{
    if (s->nombre == 0)
        return false;
    *e = s->journal[s->tete];
    s->tete = (s->tete + 1) % CAPACITE;
    --s->nombre;
    return true;
}
