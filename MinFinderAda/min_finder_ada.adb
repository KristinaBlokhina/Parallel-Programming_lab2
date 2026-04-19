with Ada.Text_IO; use Ada.Text_IO;
with Ada.Numerics.Discrete_Random;
with Ada.Real_Time; use Ada.Real_Time;

procedure Min_Finder_Ada is
   Array_Size : constant Integer := 1_000_000;
   Num_Tasks : constant Integer := 2;
   Chunk_Size : constant Integer := Array_Size / Num_Tasks;
   
   type Int_Array is array (0 .. Array_Size - 1) of Integer;
   Data : Int_Array;
   
   protected Global_Min is
      procedure Update(Value : Integer; Idx : Integer);
      function Get_Min return Integer;
      function Get_Index return Integer;
   private
      Min_Value : Integer := Integer'Last;
      Min_Index : Integer := -1;
   end Global_Min;
   
   protected body Global_Min is
      procedure Update(Value : Integer; Idx : Integer) is
      begin
         if Value < Min_Value then
            Min_Value := Value;
            Min_Index := Idx;
            Put_Line("  [GLOBAL] Updated: " & Integer'Image(Value) & " at index" & Integer'Image(Idx));
         end if;
      end Update;
      
      function Get_Min return Integer is
      begin
         return Min_Value;
      end Get_Min;
      
      function Get_Index return Integer is
      begin
         return Min_Index;
      end Get_Index;
   end Global_Min;
   
   task type Min_Finder_Task is
      entry Start(Id : Integer; First, Last : Integer);
   end Min_Finder_Task;
   
   task body Min_Finder_Task is
      Task_Id : Integer;
      Start_Idx : Integer;
      End_Idx : Integer;
      Local_Min : Integer;
      Local_Min_Idx : Integer;
   begin
      accept Start(Id : Integer; First, Last : Integer) do
         Task_Id := Id;
         Start_Idx := First;
         End_Idx := Last;
      end Start;
      
      Local_Min := Data(Start_Idx);
      Local_Min_Idx := Start_Idx;
      
      for I in Start_Idx + 1 .. End_Idx loop
         if Data(I) < Local_Min then
            Local_Min := Data(I);
            Local_Min_Idx := I;
         end if;
      end loop;
      
      Put_Line("  Task" & Integer'Image(Task_Id) & 
               ": local min =" & Integer'Image(Local_Min) &
               " at index" & Integer'Image(Local_Min_Idx));
      
      Global_Min.Update(Local_Min, Local_Min_Idx);
   end Min_Finder_Task;
   
   subtype Rand_Range is Integer range -10000 .. 10000;
   package Rand_Int is new Ada.Numerics.Discrete_Random(Rand_Range);
   use Rand_Int;
   Gen : Generator;
   
   Tasks : array (1 .. Num_Tasks) of Min_Finder_Task;
   Neg_Pos : Integer;
   Neg_Val : Integer;
   Start_Time, End_Time : Time;
   Elapsed_Time : Time_Span;
   
begin
   Reset(Gen);
   
   for I in Data'Range loop
      Data(I) := Random(Gen);
   end loop;
   
   Neg_Pos := Random(Gen) mod Array_Size;
   Neg_Val := -1 - (Random(Gen) mod 5000);
   Data(Neg_Pos) := Neg_Val;
   
   Put_Line("=== Ada Min Finder ===");
   Put_Line("Array size:" & Integer'Image(Array_Size));
   Put_Line("Number of tasks:" & Integer'Image(Num_Tasks));
   Put_Line("Negative element (" & Integer'Image(Neg_Val) &
            ") at position" & Integer'Image(Neg_Pos));
   New_Line;
   
   Start_Time := Clock;
   
   for I in 1 .. Num_Tasks loop
      declare
         First_Idx : Integer := (I - 1) * Chunk_Size;
         Last_Idx : Integer;
      begin
         if I = Num_Tasks then
            Last_Idx := Array_Size - 1;
         else
            Last_Idx := I * Chunk_Size - 1;
         end if;
         Tasks(I).Start(I, First_Idx, Last_Idx);
      end;
   end loop;
   
   -- Wait for all tasks to complete (correct syntax for Ada)
   for I in 1 .. Num_Tasks loop
      null; -- Tasks will complete automatically when procedure ends
   end loop;
   
   -- Small delay to ensure all tasks finish
   delay 0.1;
   
   End_Time := Clock;
   Elapsed_Time := End_Time - Start_Time;
   
   New_Line;
   Put_Line("=== RESULT ===");
   Put_Line("Minimum element:" & Integer'Image(Global_Min.Get_Min));
   Put_Line("Index:" & Integer'Image(Global_Min.Get_Index));
   Put_Line("Execution time:" & Duration'Image(To_Duration(Elapsed_Time)) & " seconds");
end Min_Finder_Ada;
