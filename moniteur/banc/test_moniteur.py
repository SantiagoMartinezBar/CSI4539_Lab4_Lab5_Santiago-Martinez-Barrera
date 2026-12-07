"""Injecte des octets inertes et compare les sorties Ada/C à des attentes indépendantes."""

import argparse
from pathlib import Path
import platform
import subprocess

MONITEUR = Path(__file__).resolve().parents[1]
ACCORD, INVALIDE, INTERDIT, DEBIT, HORLOGE = range(5)


class Scenario:
    def __init__(self, nom):
        self.nom = nom
        self.lignes = []
        self.attentes = []

    def ajouter(self, commande, attente):
        self.lignes.append(commande)
        self.attentes.append(attente)

    def reset(self, instance):
        self.ajouter(f"R {instance}", "R OK")

    def taille(self, instance, taille):
        self.ajouter(f"S {instance}", f"S {taille}")

    def requete(self, instance, client, role, date, octets, decision, ecrase=False):
        self.ajouter(f"Q {instance} {client} {role} {date} {octets.hex() or '-'}",
                     f"Q {decision} {int(ecrase)}")

    def retirer(self, instance, entree=None):
        resultat = " ".join(map(str, entree)) if entree is not None else "EMPTY"
        self.ajouter(f"P {instance}", f"P {resultat}")

    def verifier(self, executable):
        resultat = subprocess.run(
            [str(executable.resolve())], input="\n".join(self.lignes) + "\n",
            text=True, capture_output=True, timeout=30, check=False,
        )
        if resultat.returncode:
            raise SystemExit(f"{self.nom}: code {resultat.returncode}\n{resultat.stderr}")
        lignes = resultat.stdout.splitlines()
        for i, (recu, attendu) in enumerate(zip(lignes, self.attentes, strict=True)):
            if recu != attendu:
                raise SystemExit(f"{self.nom}: {self.lignes[i]}: {recu!r} != {attendu!r}")
        print(f"{self.nom}: {len(lignes)} opérations concordantes")


def roles_et_instances():
    s = Scenario("Initialisation, rôles et deux instances")
    s.taille(0, 0)
    s.taille(1, 0)
    s.retirer(0)
    commandes = (b"STATUS", b"PROBE.HTTPS", b"RETURN.HTTPS")
    attendus = ((ACCORD, INTERDIT, INTERDIT), (ACCORD, ACCORD, INTERDIT),
                (ACCORD, ACCORD, ACCORD))
    for role, attendus_role in enumerate(attendus):
        for option, (commande, verdict) in enumerate(zip(commandes, attendus_role, strict=True)):
            date = 1000 * (role * len(commandes) + option)
            s.requete(0, role, role, date, commande, verdict)
            s.retirer(0, (role, role, date, verdict))
    s.requete(0, 3, 0, 10_000, b"STATUS", ACCORD)
    s.requete(1, 3, 0, 0, b"STATUS", ACCORD)
    s.reset(0)
    s.taille(0, 0)
    s.taille(1, 1)
    s.requete(0, 3, 0, 0, b"STATUS", ACCORD)
    s.retirer(1, (3, 0, 0, ACCORD))
    return s


def corpus():
    s = Scenario("Corpus inerte")
    invalides_lab2 = {"02-format-markers.txt", "08-overflow-517.txt"}
    lab2 = sorted((MONITEUR / "corpus" / "lab2").glob("*.txt"))
    if len(lab2) != 8:
        raise SystemExit("Corpus Lab 2 incomplet")
    mesures = [(f"Lab2/{p.name}", p.read_bytes(),
                INVALIDE if p.name in invalides_lab2 else INTERDIT) for p in lab2]
    mesures += [
        (nom, octets, INTERDIT) for nom, octets in (
            ("commande inconnue", b"DELETE"), ("option inconnue", b"PROBE.HTTP"),
            ("option suffixe", b"PROBE.HTTPS.EXTRA"), ("casse modifiée", b"status"),
            ("ports P2 hors politique 442", b"PROBE.TCP.442"),
            ("ports P2 hors politique 444", b"PROBE.TCP.444"),
            ("protocole P2 interdit", b"PROBE.UDP.443"),
            ("état P3 interdit", b"RETURN.NEW.443"), ("zone P1 hors banc", b"PROBE.OUTSIDE"),
            ("borne 255", b"Z" * 255), ("borne 256", b"Z" * 256),
        )
    ]
    mesures += [
        (nom, octets, INVALIDE) for nom, octets in (
            ("vide", b""), ("borne 257", b"A" * 257), ("transport 4096", b"A" * 4096),
            ("NUL", b"STATUS\x00"), ("contrôle", b"STATUS\x01"),
            ("tabulation", b"STATUS\t"), ("fin de ligne", b"STATUS\n"),
            ("retour chariot", b"STATUS\r"), ("espace initial", b" STATUS"),
            ("espace final", b"STATUS "), ("UTF-8", "ÉTAT".encode()),
            ("octet haut", b"\xff"), ("séparateur refusé", b"STATUS;STATUS"),
            ("guillemet refusé", b'STATUS"'),
        )
    ]
    for index, (nom, entree, verdict) in enumerate(mesures):
        date = index * 1000
        s.requete(0, 0, 2, date, entree, verdict)
        s.retirer(0, (0, 2, date, verdict))
        print(f"  Refus et audit attendus: {nom} ({len(entree)} octets, verdict {verdict})")
    s.taille(0, 0)
    return s


def debit():
    s = Scenario("Débit glissant, horloge et isolation")
    for date in range(100, 110):
        decision = INVALIDE if date == 100 else ACCORD
        s.requete(0, 0, 0, date, b"" if date == 100 else b"STATUS", decision)
        s.retirer(0, (0, 0, date, decision))
    for instance, client, date, decision in (
        (0, 0, 1099, DEBIT), (0, 1, 1099, ACCORD), (1, 0, 1099, ACCORD),
        (0, 0, 1100, ACCORD), (0, 0, 1100, DEBIT), (0, 0, 1099, HORLOGE),
        (0, 0, 1101, ACCORD), (0, 0, 2**63 - 1, ACCORD),
    ):
        s.requete(instance, client, 0, date, b"STATUS", decision)
        s.retirer(instance, (client, 0, date, decision))
    s.reset(0)
    s.requete(0, 0, 0, 0, b"STATUS", ACCORD)
    return s


def saturation():
    s = Scenario("Saturation et ordre FIFO")
    for index in range(260):
        s.requete(0, index % 4, 0, index * 1000, b"STATUS", ACCORD, index >= 256)
    s.taille(0, 256)
    s.taille(1, 0)
    for index in range(4, 260):
        s.retirer(0, (index % 4, 0, index * 1000, ACCORD))
    s.retirer(0)
    s.requete(0, 0, 2, 260_000, b"?", INVALIDE)
    s.retirer(0, (0, 2, 260_000, INVALIDE))
    return s


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    nom = "demo.exe" if platform.system() == "Windows" else "demo"
    parser.add_argument("--executable", type=Path, default=MONITEUR / "bin" / nom)
    args = parser.parse_args()
    for construire in (roles_et_instances, corpus, debit, saturation):
        construire().verifier(args.executable)
