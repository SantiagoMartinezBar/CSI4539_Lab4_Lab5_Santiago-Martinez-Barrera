with Interfaces.C;

package Pont is
   use Interfaces.C;
   subtype Octets is char_array (0 .. 4_095);

   procedure Init (I : int)
     with Export, Convention => C, External_Name => "ada_init";
   function Count (I : int) return int
     with Export, Convention => C, External_Name => "ada_count";
   function Query (I, Client, Profil : int; Date : long_long;
                   Buffer : Octets; Longueur : int) return int
     with Export, Convention => C, External_Name => "ada_query";
   procedure Pop (I : int; Trouve, Client, Profil : out int;
                  Date : out long_long; Decision : out int)
     with Export, Convention => C, External_Name => "ada_pop";
end Pont;
