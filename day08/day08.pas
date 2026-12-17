program day8;

{$mode objfpc}{$H+}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
//Turn of the Abstract warnings from Collections
{$WARN 4046 off}

uses 
	Math, SysUtils, Generics.Collections;
	

procedure ReadInput(
	out Seed: String; 
	out PasswordStartPosition, PasswordLength: Integer
);
var
	CurrentLine: String;
	Work: TStringArray;
begin
	ReadLn(CurrentLine);
	Work := CurrentLine.Split([' ']);
	Seed := Work[1];
	
	ReadLn(CurrentLine);
	Work := CurrentLine.Split([':']);
	PasswordStartPosition := StrToInt(Work[1]);
	
	ReadLn(CurrentLine);
	Work := CurrentLine.Split([':']);
	PasswordLength := StrToInt(Work[1]);
end;

procedure ExpandSeed(
	var Seed: String;
	StepCount: Integer
);
var
	I: Integer;
	EndPos: Integer;
begin
	EndPos := StepCount * 2 - 1;
	for I := StepCount to EndPos do
	begin
		Seed := Seed + Seed[EndPos - (I - StepCount)];
	end;
end;


function CalculateStepCount(
	constref Seed: String;
	TargetPos: Int64
): Integer;
begin
	Result := Ceil64((Sqrt(8 * (TargetPos - Length(Seed)) + 1) - 1) / 2);
end;

function RecursiveCharacterSearch(
	constref Seed: String;
	TargetPos: Int64
): Char;
var
	TargetStep: Integer;
	CalcLength: Int64;
	Offset: Int64;
	NewPosition: Int64;
begin
	TargetStep := CalculateStepCount(Seed, TargetPos);
	CalcLength := (TargetStep * TargetStep + TargetStep) div 2 + Length(Seed);
	Offset :=  CalcLength - TargetPos;
	
	NewPosition := TargetStep + Offset;
		
	if NewPosition <= Length(Seed) then
		Result := Seed[NewPosition]
	else
		Result := RecursiveCharacterSearch(Seed, NewPosition);
end;

function SolvePassword(
	constref Seed: String;
	PasswordStartPos, PasswordLen: Integer
): String;
var
	I: Integer;
	ExpandedSeed: String;
begin
	WriteLn('Processing "', Seed, '" Start=', PasswordStartPos, ' End=', PasswordLen);
	
	ExpandedSeed := Seed;
	I := 1;
	while Length(ExpandedSeed) < (PasswordStartPos + PasswordLen) do
	begin
		ExpandSeed(ExpandedSeed, I);
		
		WriteLn('Step ', I, ' = ', ExpandedSeed);
		I := I + 1;
	end;
	
	Result := Copy(ExpandedSeed, PasswordStartPos, PasswordLen);
end;

function SolvePassword2(
	constref Seed: String;
	PasswordStartPos, PasswordLen: Int64
): String;
var
	I: Int64;
begin
	Result := StringOfChar(' ', PasswordLen);
	for I := PasswordStartPos to (PasswordStartPos + PasswordLen - 1) do
	begin
		// WriteLn('Trace: Looking for character at pos ', I);
		Result[I - PasswordStartPos + 1] := RecursiveCharacterSearch(Seed, I);
	end;
end;

{ Main }
var
	Seed: String;
	PasswordStartPos, PasswordLength: Integer;
	
	SolvedPassword: String;
begin
	WriteLn('Day 8');

	ReadInput(Seed, PasswordStartPos, PasswordLength);
	
	// SolvedPassword := SolvePassword(Seed, PasswordStartPos, PasswordLength);
	// WriteLn('Solved="', SolvedPassword, '"');
	
	WriteLn('Solve2 = ', SolvePassword2(
		Seed, 
		PasswordStartPos + 100000000000000, 
		PasswordLength)
	);
end.