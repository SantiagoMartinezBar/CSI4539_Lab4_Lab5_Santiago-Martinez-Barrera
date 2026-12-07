with Ada.Command_Line;
with Interfaces.C;
with Pont;

procedure Demo is
   use type Interfaces.C.int;
   function Banc return Interfaces.C.int
     with Import, Convention => C, External_Name => "banc";
begin
   Pont.Init (0);
   Pont.Init (1);
   if Banc /= 0 then
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Demo;
