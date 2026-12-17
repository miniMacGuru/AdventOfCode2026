program day11;

{$mode objfpc}{$H+}

uses Machine, Assembler;

var
	MyMachine: TMachine;
	TestMemory: TMemory;
	I: Integer;
begin
	WriteLn('Day 11');
	
	AssembleInput(TestMemory);
	
	BuildMachine(MyMachine, TestMemory, True);
	
	{ Should result in 3545 }
	MyMachine.AX := 2026; 
	//MyMachine.AX := 412;
	
	RunMachine(MyMachine);
	
	WriteLn('AX = ', MyMachine.AX);
	
	WriteLn;
	WriteLn('Part 2 Work');
	MyMachine.EnableDebugOutput := False;
	for I := 390 to 425 do
  	begin
			MyMachine.IP := 0;
			MyMachine.AX := I;
			
			RunMachine(MyMachine);
			
			WriteLn('I=', I:3, ' AX = ', MyMachine.AX);
		end;
end.