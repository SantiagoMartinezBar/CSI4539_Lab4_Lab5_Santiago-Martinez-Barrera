pragma Unevaluated_Use_Of_Old (Allow);

with Input_Validator;
with Politique;

package body Moniteur with SPARK_Mode => On is
   procedure Initialiser (S : out Etat) is
   begin
      S.Traces := [others => Vide];
      S.Tete := 0;
      S.Nombre := 0;
      S.Par_Client := [others => (Dates => [others => 0], Suivant => 0, Nombre => 0)];
      S.Dernier := 0;
   end Initialiser;

   function Decide (Profil : Role; Requete : String) return Verdict
     with Post => (Decide'Result in Accord | Invalide | Interdit)
       and then (if Decide'Result = Accord then Permission (Profil, Requete))
   is
      V : Input_Validator.Validation_Result;
   begin
      Input_Validator.Validate (Requete, V);
      if not V.Accepted then
         return Invalide;
      end if;

      if not Permission (Profil, Requete) then
         return Interdit;
      end if;

      --  Les commandes réseau modélisent les deux cas autorisés par R7.
      if Requete = "PROBE.HTTPS" then
         if not Politique.Autorise
           ((Politique.Interne, Politique.Externe, Politique.Nouveau,
             Politique.TCP, 443, True))
         then
            return Interdit;
         end if;
      elsif Requete = "RETURN.HTTPS" then
         if not Politique.Autorise
           ((Politique.Externe, Politique.Interne, Politique.Etabli,
             Politique.TCP, 49_152, False))
         then
            return Interdit;
         end if;
      end if;
      return Accord;
   end Decide;

   procedure Enregistrer
     (S : in out Etat; E : Entree_Audit; Ecrase : out Boolean)
     with Post =>
       Ecrase = (Taille (S)'Old = Capacite)
       and then Taille (S) =
         (if Ecrase then Capacite else Taille (S)'Old + 1)
       and then Element (S, Taille (S)) = E
   is
   begin
      Ecrase := S.Nombre = Capacite;
      if Ecrase then
         S.Traces (S.Tete) := E;
         S.Tete := S.Tete + 1;
      else
         S.Traces (S.Tete + Index_Audit (S.Nombre)) := E;
         S.Nombre := S.Nombre + 1;
      end if;
   end Enregistrer;

   procedure Traiter
     (S : in out Etat; Identite : Client; Profil : Role; A : Instant;
      Requete : String; Decision : out Verdict; Ecrase : out Boolean)
   is
      C : Compteur renames S.Par_Client (Identite);
      Saturation : constant Boolean := Quota_Atteint (S, Identite, A);
   begin
      if not Horloge_Valide (S, Identite, A) then
         Decision := Horloge;
      else
         S.Dernier := A;
         if Saturation then
            Decision := Debit;
         else
            C.Dates (C.Suivant) := A;
            C.Suivant := C.Suivant + 1;
            if C.Nombre < 10 then
               C.Nombre := C.Nombre + 1;
            end if;
            Decision := Decide (Profil, Requete);
         end if;
      end if;
      Enregistrer (S, (Identite, Profil, A, Decision), Ecrase);
   end Traiter;

   procedure Retirer (S : in out Etat; Trouve : out Boolean; E : out Entree_Audit) is
   begin
      Trouve := S.Nombre > 0;
      E := Vide;
      if Trouve then
         E := S.Traces (S.Tete);
         S.Tete := S.Tete + 1;
         S.Nombre := S.Nombre - 1;
      end if;
   end Retirer;
end Moniteur;
