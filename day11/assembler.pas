unit Assembler;

{$mode objfpc}{$H+}

interface

uses Machine;

procedure AssembleInput(var Memory: TMemory);

implementation

uses SysUtils;

procedure AssembleInstruction(
  OpCode, Dest, Source: Byte;
  Value: Int64;
  var Memory: TMemory
);
var
	Work: LongRec;
	Instruction: Int32;
	ValueRec: Int64Rec;
	StartingLoc: Integer;
begin
  Work.Bytes[3] := OpCode;
  Work.Bytes[2] := Dest;
  Work.Bytes[1] := Source;
  Work.Bytes[0] := 0;
  
  Instruction := Int32(Work);
  
  
  StartingLoc := Length(Memory);
  
  if Source = LocImm then
    begin
    	ValueRec := Int64Rec(Value);
    
      SetLength(Memory, StartingLoc + 3);
      Memory[StartingLoc] := Instruction;
      Memory[StartingLoc + 1] := ValueRec.Hi;
      Memory[StartingLoc + 2] := ValueRec.Lo;
    end
  else
  	begin
		  SetLength(Memory, StartingLoc + 1);
		  Memory[StartingLoc] := Instruction;
		end;
end;

procedure AssembleInput(var Memory: TMemory);
var
	CurrentLine: String;
	Work: TStringArray;
	OpCode: Byte;
	CompareOpcode: Byte;
begin
  while not SeekEof do
  begin
  	ReadLn(CurrentLine);
  	Work := CurrentLine.Split([' ']);
  	
  	if Work[3] = '+' then
			OpCode := OpAdd
  	else if Work[3] = '-' then
  	  OpCode := OpSub
  	else
  	  WriteLn('Assembler panic');  

		if Length(Work) > 5 then
		  begin
				if Work[7] = '<' then
					CompareOpcode := OpCMovL
				else
					CompareOpcode := OpCMovG;
			end
		else
		  CompareOpcode := 0;
  	  
		if OpCode = OpAdd then
		  begin
				{ acc = acc + -359 }
				AssembleInstruction(OpMov, LocDx, LocAx, 0, Memory);
				AssembleInstruction(OpAdd, LocDx, LocImm, StrToInt64(Work[4]), Memory);
			end
		else if OpCode = OpSub then
			begin
				{ acc = 1538 - acc }
					AssembleInstruction(OpMov, LocDx, LocImm, StrToInt64(Work[2]), Memory);
					AssembleInstruction(OpSub, LocDx, LocAx, 0, Memory);
			end
		else
			WriteLn('Operator panic');
		
		if CompareOpcode <> 0 then
			begin
				AssembleInstruction(OpCmp, LocAx, LocImm, StrToInt64(Work[8]), Memory);
				AssembleInstruction(CompareOpcode, LocAx, LocDx, 0, Memory);
			end
		else
		  begin
				AssembleInstruction(OpMov, LocAx, LocDx, 0, Memory);
			end;
  end;
  
  DumpMemory(Memory);
end;

end.