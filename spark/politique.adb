package body Politique with SPARK_Mode => On is
   function Autorise (P : Paquet) return Boolean is
   begin
      if P.Source = Hors_Banc or else P.Destination = Hors_Banc
        or else P.Source = P.Destination
      then
         return False;
      end if;

      case P.Connexion is
         when Etabli | Associe =>
            return True;
         when Nouveau =>
            return P.Source = Interne and then P.Transport = TCP
              and then P.Port_Destination = 443 and then P.Ouverture_SYN;
         when Invalide | Non_Suivi =>
            return False;
      end case;
   end Autorise;
end Politique;
