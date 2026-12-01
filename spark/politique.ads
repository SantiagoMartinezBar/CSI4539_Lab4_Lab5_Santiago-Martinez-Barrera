package Politique with SPARK_Mode => On is
   type Zone is (Interne, Externe, Hors_Banc);
   type Etat is (Nouveau, Etabli, Associe, Invalide, Non_Suivi);
   type Protocole is (TCP, UDP, ICMP, Autre);
   type Port is range 0 .. 65_535;

   type Paquet is record
      Source, Destination : Zone;
      Connexion : Etat;
      Transport : Protocole;
      Port_Destination : Port;
      Ouverture_SYN : Boolean;
   end record;

   --  P1 à P3 : tout cas hors des deux autorisations est refusé.
   function Autorise (P : Paquet) return Boolean
     with Post =>
       Autorise'Result =
         ((P.Source = Interne and then P.Destination = Externe
           and then P.Connexion = Nouveau and then P.Transport = TCP
           and then P.Port_Destination = 443 and then P.Ouverture_SYN)
          or else
          ((P.Connexion in Etabli | Associe)
           and then
             ((P.Source = Interne and then P.Destination = Externe)
              or else (P.Source = Externe and then P.Destination = Interne))));
end Politique;
