pragma Restrictions (No_Allocators);
pragma Unevaluated_Use_Of_Old (Allow);

package Moniteur with SPARK_Mode => On is
   type Role is (Lecteur, Operateur, Administrateur);
   type Client is range 0 .. 3;
   type Instant is range 0 .. 2 ** 63 - 1;
   type Verdict is (Accord, Invalide, Interdit, Debit, Horloge);
   type Entree_Audit is record
      Pour_Client : Client;
      Avec_Role : Role;
      A : Instant;
      Decision : Verdict;
   end record;

   Capacite : constant := 256;
   subtype Occupation is Natural range 0 .. Capacite;
   type Etat is limited private;

   function Taille (S : Etat) return Occupation;
   function Element (S : Etat; Rang : Positive) return Entree_Audit
     with Pre => Rang <= Taille (S);

   function Premiere (S : Etat) return Entree_Audit;
   function Horloge_Valide (S : Etat; Identite : Client; A : Instant) return Boolean;
   function Quota_Atteint (S : Etat; Identite : Client; A : Instant) return Boolean;

   function Permission (Profil : Role; Requete : String) return Boolean is
     (Requete = "STATUS"
      or else (Profil in Operateur | Administrateur and then Requete = "PROBE.HTTPS")
      or else (Profil = Administrateur and then Requete = "RETURN.HTTPS"));

   procedure Initialiser (S : out Etat)
     with Post => Taille (S) = 0;

   procedure Traiter
     (S : in out Etat; Identite : Client; Profil : Role; A : Instant;
      Requete : String; Decision : out Verdict; Ecrase : out Boolean)
     with Post =>
       (if Decision = Accord then Permission (Profil, Requete))
       and then (Decision = Horloge) = not Horloge_Valide (S, Identite, A)'Old
       and then (Decision = Debit) = Quota_Atteint (S, Identite, A)'Old
       and then Ecrase = (Taille (S)'Old = Capacite)
       and then Taille (S) =
         (if Ecrase then Capacite else Taille (S)'Old + 1)
       and then Element (S, Taille (S)) = (Identite, Profil, A, Decision);

   procedure Retirer (S : in out Etat; Trouve : out Boolean; E : out Entree_Audit)
     with Post =>
       Trouve = (Taille (S)'Old > 0)
       and then Taille (S) + Boolean'Pos (Trouve) = Taille (S)'Old
       and then (if Trouve then E = Premiere (S)'Old);

private
   type Index_Audit is mod Capacite;
   type Journal is array (Index_Audit) of Entree_Audit;
   type Index_Debit is mod 10;
   type Fenetre is array (Index_Debit) of Instant;
   subtype Utilisation is Natural range 0 .. 10;
   type Compteur is record
      Dates : Fenetre;
      Suivant : Index_Debit;
      Nombre : Utilisation;
   end record;
   type Limites is array (Client) of Compteur;

   Vide : constant Entree_Audit := (Client'First, Role'First, 0, Invalide);

   type Etat is limited record
      Traces : Journal := [others => Vide];
      Tete : Index_Audit := 0;
      Nombre : Occupation := 0;
      Par_Client : Limites :=
        [others => (Dates => [others => 0], Suivant => 0, Nombre => 0)];
      Dernier : Instant := 0;
   end record;

   function Taille (S : Etat) return Occupation is (S.Nombre);
   function Element (S : Etat; Rang : Positive) return Entree_Audit is
     (S.Traces (S.Tete + Index_Audit (Rang - 1)));
   function Premiere (S : Etat) return Entree_Audit is (S.Traces (S.Tete));
   function Horloge_Valide (S : Etat; Identite : Client; A : Instant) return Boolean is
     (A >= S.Dernier and then A >= S.Par_Client (Identite).Dates (S.Par_Client (Identite).Suivant));
   function Quota_Atteint (S : Etat; Identite : Client; A : Instant) return Boolean is
     (Horloge_Valide (S, Identite, A)
      and then S.Par_Client (Identite).Nombre = 10
      and then A - S.Par_Client (Identite).Dates (S.Par_Client (Identite).Suivant) < 1_000);
end Moniteur;
