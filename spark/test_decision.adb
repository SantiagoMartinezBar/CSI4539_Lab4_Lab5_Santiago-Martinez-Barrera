with Ada.Text_IO;
with Politique; use Politique;

procedure Test_Decision is
   type Cas is record
      Entree : Paquet;
      Attendu : Boolean;
   end record;
   Table : constant array (Positive range <>) of Cas :=
     (((Interne, Externe, Nouveau, TCP, 443, True), True),
      ((Interne, Externe, Nouveau, TCP, 442, True), False),
      ((Interne, Externe, Nouveau, TCP, 444, True), False),
      ((Interne, Externe, Nouveau, UDP, 443, False), False),
      ((Externe, Interne, Nouveau, TCP, 443, True), False),
      ((Interne, Externe, Nouveau, TCP, 443, False), False),
      ((Externe, Interne, Etabli, TCP, 49_152, False), True),
      ((Interne, Externe, Etabli, TCP, 443, False), True),
      ((Externe, Interne, Associe, ICMP, 0, False), True),
      ((Externe, Interne, Invalide, TCP, 49_152, False), False),
      ((Interne, Externe, Non_Suivi, TCP, 443, True), False),
      ((Hors_Banc, Externe, Nouveau, TCP, 443, True), False),
      ((Interne, Interne, Etabli, TCP, 443, False), False));
begin
   for I in Table'Range loop
      if Autorise (Table (I).Entree) /= Table (I).Attendu then
         raise Program_Error with "Cas" & I'Image & " : décision inattendue";
      end if;
   end loop;
   Ada.Text_IO.Put_Line ("Cas vérifiés :" & Table'Length'Image);
end Test_Decision;
