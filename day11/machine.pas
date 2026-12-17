unit Machine;

{$mode objfpc}{$H+}

interface

type
	TMemory = array of UInt32;
	
	TMachine = record
		Memory: TMemory;
		
		{ Registers }
		AX: Int64;
		DX: Int64;
		IP: Integer;
		
		{ CPU Flags }
		ZeroFlag: Boolean; //True = 0
		SignFlag: Boolean; //False = Postive, True = Negative
		
		EnableDebugOutput: Boolean;
	end;
	
	
procedure BuildMachine(var Machine: TMachine; InitialMemory: TMemory; EnableDebug: Boolean = False);
procedure RunMachine(var Machine: TMachine);
procedure DumpMemory(constref Memory: TMemory);
procedure DumpRegisters(constref Machine : TMachine);

const
  OpMov   = $01;
  OpAdd   = $02;
  OpSub   = $03;
  OpCmp   = $04;
  OpCMovG = $05;
  OpCMovL = $06;
  
  OpcodeNames: array[1..6] of string = ('MOV', 'ADD', 'SUB', 'CMP', 'CMOVG', 'CMOVL');
  
  LocAx   = $01;
  LocDx   = $02;
  LocImm  = $03;
	LocZero = $04; 
  
  LocationNames: array[1..4] of string = ('AX', 'DX', 'IMM', 'ZERO');

implementation

uses SysUtils;

type
	TInstruction = record
	  Opcode: Byte;
	  Destination: Byte;
	  Source: Byte;
	  Reserved: Byte;
	end;
	
procedure DumpRegisters(constref Machine : TMachine);
begin
  with Machine do
    begin
			Write('AX=', AX, ' DX=', DX, ' IP=', IP);
			WriteLn(' ZF=', ZeroFlag, ' SF=', SignFlag);
		end;
end;
	
function DecodeNextInstruction(var Machine: TMachine): TInstruction; 
var
	RawInstruction: LongRec;
	
begin
	RawInstruction := LongRec(Machine.Memory[Machine.IP]);
	
	Result.Opcode := RawInstruction.Bytes[3];
	Result.Destination := RawInstruction.Bytes[2];
	Result.Source := RawInstruction.Bytes[1];
	
	Machine.IP := Machine.IP + 1;
end;

function DecodeValue(constref Instruction: TInstruction; var Machine: TMachine): Int64;
var
  ValueWork: Int64Rec;
begin
	case Instruction.Source of
  	LocAx: Result := Machine.AX;
  	LocDx: Result := Machine.DX;
		LocZero: Result := 0;
  	LocImm:
  	  begin
  	    ValueWork.Hi := Machine.Memory[Machine.IP];
  	    ValueWork.Lo := Machine.Memory[Machine.IP + 1];
  	  	//Result := PInt64(@Machine.Memory[Machine.IP])^;
  	  	
  	  	Result := Int64(ValueWork);
  	  	Machine.IP := Machine.IP + 2;
  	  end;
  end;
end;

function DecodeDestinationValue(
  constref Instruction: TInstruction; 
  constref Machine: TMachine
): Int64;
begin
  case Instruction.Destination of
    LocAx: Result := Machine.AX;
    LocDx: Result := Machine.DX;
		LocZero: WriteLn('Unsupported');
    LocImm: WriteLn('Unsupported');
  end;
end;

procedure BuildMachine(var Machine: TMachine; InitialMemory: TMemory; EnableDebug: Boolean = False);
begin
	with Machine do
	begin
		AX := 0;
		DX := 0;
		IP := 0;
		
		ZeroFlag := True;
		SignFlag := False;
		
		Memory := Copy(InitialMemory);
		
		EnableDebugOutput := EnableDebug;
	end;
end;

procedure SetValue(Value: Int64; DestinationType: Byte; var Machine: TMachine);
begin
	case DestinationType of
		LocAx: Machine.AX := Value;
		LocDx: Machine.DX := Value;
		LocImm: WriteLn('Unsupported');
	end;
end;

procedure ExecuteInstruction(constref Instruction: TInstruction; var Machine: TMachine);
var
	CurrentValue, DestinationValue: Int64;
begin
	CurrentValue := DecodeValue(Instruction, Machine);
	DestinationValue := DecodeDestinationValue(Instruction, Machine);

	if Machine.EnableDebugOutput then
	  begin
			Write('Current[', (Machine.IP - 1):4, '] =');
			with Instruction do
				begin
					Write(
						' Op: ',  OpcodeNames[OpCode]:5, 
						LocationNames[Destination]:3, 
						',', LocationNames[Source]:3
					);
					
					if Source = LocImm then
						Write(' Val: ', CurrentValue);
					
					WriteLn;
				end;
			end;

	case Instruction.Opcode of
	  OpMov: SetValue(CurrentValue, Instruction.Destination, Machine); 
		OpAdd: 
		  begin
		    SetValue(DestinationValue + CurrentValue, Instruction.Destination, Machine); 
		    Machine.ZeroFlag := (DestinationValue + CurrentValue) = 0;
		    Machine.SignFlag := (DestinationValue + CurrentValue) < 0;
		  end;
		OpSub: 
		  begin
		    SetValue(DestinationValue - CurrentValue, Instruction.Destination, Machine);
				Machine.ZeroFlag := (DestinationValue - CurrentValue) = 0;
		    Machine.SignFlag := (DestinationValue - CurrentValue) < 0;
		  end;
		OpCmp:   
			begin
				Machine.ZeroFlag := (DestinationValue - CurrentValue) = 0;
		    Machine.SignFlag := (DestinationValue - CurrentValue) < 0;
			end;  
		OpCMovG: 
		  if (Machine.ZeroFlag = False) and (Machine.SignFlag = False) then
		    SetValue(CurrentValue, Instruction.Destination, Machine);
		OpCMovL:
		  if (Machine.ZeroFlag = False) and (Machine.SignFlag = True) then
		    SetValue(CurrentValue, Instruction.Destination, Machine);
	end; 

	// DumpRegisters(Machine);

end;

procedure RunMachine(var Machine: TMachine);
var
	CurrentInstruction: TInstruction;
begin
	while Machine.IP < Length(Machine.Memory) do
	begin
		CurrentInstruction := DecodeNextInstruction(Machine);
			
		ExecuteInstruction(CurrentInstruction, Machine);
	end;
end;

procedure DumpMemory(constref Memory: TMemory);
var
  I: Integer;
begin
	WriteLn('Memory Dump: ');
	
	for I := 0 to Length(Memory) - 1 do
  	begin
  	  if I mod 4 = 0 then
  	  	begin
	  	    if I > 0 then
	  	      WriteLn;
	  	    Write('$', HexStr(I*4, 4));
	  	  end;
  	  
  	  if I mod 2 = 0 then
  	    Write(' ');
  	  
  	    
  	  Write(HexStr(Memory[I], 8));
  	  
  	end;
	WriteLn;
end;

end.