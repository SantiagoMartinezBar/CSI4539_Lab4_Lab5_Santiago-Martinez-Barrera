with Moniteur;

package body Pont is
   type Instance is range 0 .. 1;
   Instances : array (Instance) of Moniteur.Etat;

   procedure Init (I : int) is
   begin
      Moniteur.Initialiser (Instances (Instance (I)));
   end Init;

   function Count (I : int) return int is
     (int (Moniteur.Taille (Instances (Instance (I)))));

   function Query (I, Client, Profil : int; Date : long_long;
                   Buffer : Octets; Longueur : int) return int
   is
      Requete : String (1 .. Natural (Longueur));
      Decision : Moniteur.Verdict;
      Ecrase : Boolean;
   begin
      for J in Requete'Range loop
         Requete (J) := Character'Val (char'Pos (Buffer (size_t (J - 1))));
      end loop;
      Moniteur.Traiter (Instances (Instance (I)), Moniteur.Client (Client),
                        Moniteur.Role'Val (Profil), Moniteur.Instant (Date),
                        Requete, Decision, Ecrase);
      return Moniteur.Verdict'Pos (Decision) + 16 * Boolean'Pos (Ecrase);
   end Query;

   procedure Pop (I : int; Trouve, Client, Profil : out int;
                  Date : out long_long; Decision : out int) is
      Disponible : Boolean;
      E : Moniteur.Entree_Audit;
   begin
      Moniteur.Retirer (Instances (Instance (I)), Disponible, E);
      Trouve := Boolean'Pos (Disponible);
      Client := int (E.Pour_Client);
      Profil := Moniteur.Role'Pos (E.Avec_Role);
      Date := long_long (E.A);
      Decision := Moniteur.Verdict'Pos (E.Decision);
   end Pop;
end Pont;
