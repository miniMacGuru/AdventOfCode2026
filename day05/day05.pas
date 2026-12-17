program day5;

{$mode objfpc}{$H+}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
//Turn of the Abstract warnings from Collections
{$WARN 4046 off}

uses 
	Math, SysUtils, Generics.Collections;
	
type
	TMicrowaveButton = record
		Opcode: Char;
		Value: Integer;
		Value2: Integer;
	end;
	
	TButtonArray = array of TMicrowaveButton;
	TButtonPresses = array of Integer;
	
	TIntHashSet = specialize THashSet<Integer>;

const
	OpNumber = '#';
	OpSwitch = '>';
	OpMulti  = '*';
	OpDiv    = '/';
	OpOctal  = 'o';
	OpBack	 = 'b';

procedure WriteButton(constref Button: TMicrowaveButton);
begin
	Write('Opcode: ', Button.Opcode, ' Value: ', Button.Value);

	if Button.Opcode = OpSwitch then
		Write(' Value2: ', Button.Value2);	
end;

function ParseButton(constref RawButton: String): TMicrowaveButton;
var
	RawPos: Integer = 2; //Skip the first '['
begin
	//WriteLn('Debug: ', RawButton);
	
	case RawButton[RawPos] of 
		'0'..'9':
			begin
				if RawButton[RawPos + 1] = '-' then
					begin 
						Result.Opcode := OpSwitch;
						Result.Value := Ord(RawButton[RawPos]) - Ord('0');
						Result.Value2 := Ord(RawButton[RawPos + 3]) - Ord('0');
					end
				else
					begin
						Result.Opcode := OpNumber;
						Result.Value := Ord(RawButton[RawPos]) - Ord('0');
					end;
			end;
		'*':
			begin
				Result.Opcode := OpMulti;
				Result.Value := Ord(RawButton[RawPos + 1]) - Ord('0');
			end;
		'/':
			begin
				Result.Opcode := OpDiv;
				Result.Value := Ord(RawButton[RawPos + 1]) - Ord('0');
			end;
		'o':
			begin
				Result.Opcode := OpOctal;
				Result.Value := 0;			
			end;
		'b':
			begin
				Result.Opcode := OpBack;
				Result.Value := 0;
			end;
	else
		begin
			WriteLn('Couldn''t parse ', RawButton);
			Result.Opcode := Chr(0);
			Result.Value := 0;
		end;
	end;
end;

procedure ReadButtonInput(var Buttons: TButtonArray);
var
	CurrentLine: String;
	RawButtons: TStringArray;
	I: Integer;
begin
	WriteLn('Reading input...');

	SetLength(Buttons, 5);
	
	while not SeekEof do
	begin
		ReadLn(CurrentLine);

		RawButtons := CurrentLine.Split([' ']);
		SetLength(Buttons, Length(RawButtons));
		for I := Low(RawButtons) to High(RawButtons) do
		begin
			Buttons[I] := ParseButton(RawButtons[I]);
		end;
	end;
	
	for I := Low(Buttons) to High(Buttons) do
	begin
		WriteButton(Buttons[i]);
		WriteLn;
	end;
end;

function EvaluateButton(
	constref Button: TMicrowaveButton; 
	CurrentValue: Integer
): Integer;
var
	WorkStr: String;
begin
	case Button.Opcode of
		OpNumber:
			Result := (CurrentValue * 10) + Button.Value;
		OpSwitch:
			begin
				WorkStr := IntToStr(CurrentValue);
				WorkStr := StringReplace(
					WorkStr, 
					Chr(Button.Value + Ord('0')), 
					Chr(Button.Value2 + Ord('0')),
					[rfReplaceAll] 
				);
				Result := StrToInt(WorkStr);
			end;
		OpMulti: 
			Result := CurrentValue * Button.Value;
		OpDiv:
			begin
				if Button.Value > 0 then
					Result := CurrentValue div Button.Value
				else
					Result := 0;
			end;
		OpOctal: 
			begin
				if CurrentValue <> 0 then
				begin
					// WriteLn('OctDebug1 ', CurrentValue);
					WorkStr := OctStr(CurrentValue, Trunc(Log10(CurrentValue)) + 2);
					// ('OctDebug3 ', WorkStr);
					Result := StrToInt(WorkStr);
					// WriteLn('OctDebug2 ', CurrentValue);
				end;
			end;
		OpBack:	
			if CurrentValue > 10 then
				Result := CurrentValue div 10
			else
				Result := 0;
	end;
	
	if (Result > 0) and (Trunc(Log10(Result)) >= 4) then
		Result := CurrentValue;

end;

function CalculateButtonSequence(
	constref Buttons: TButtonArray;
	constref ButtonPresses: TButtonPresses;
	CurrentValue: Integer = 0
): Integer;
var
	Work : Integer = 0;
	ButtonIdx: Integer;
begin
	Work := CurrentValue;

	for ButtonIdx in ButtonPresses do
	begin
		Work := EvaluateButton(Buttons[ButtonIdx], Work);
	end;

	Result := Work;
end;

function TestThreeCombos(
	constref Buttons: TButtonArray; 
	const Results: TIntHashSet
): Integer;
const
	MaxPresses = 3;
var
	Combo: TButtonPresses;
	LenCounter: Integer;
	I, J, Work: Integer;
begin
	for LenCounter := 0 to MaxPresses do
	begin
		WriteLn('LenCounter = ', LenCounter);
		
		if LenCounter > 0 then		
		begin
			SetLength(Combo, LenCounter);

			for I := 0 to (Length(Buttons) ** LenCounter) - 1 do
			begin
				J := 0;
				Work := I;
				
				while J < Length(Combo) do
				begin
					Combo[J] := Work mod Length(Buttons);
					Work := Work div Length(Buttons);
					J := J + 1;
				end;
				
				{ Write('Combo Debug = ');
				for J := Low(Combo) to High(Combo) do
				begin
					if J > 0 then
						Write(', ');
					Write(Combo[J]);
				end;
				WriteLn; }

				Results.Add(CalculateButtonSequence(Buttons, Combo));
			end;
		end
		else
		begin
			// WriteLn('Fallback = ', 0);
			Results.Add(CalculateButtonSequence(Buttons, []));
		end;
	end;
	
	Result := 0;
	for I in Results do
		Result := Result + I;
end;

procedure RecurseButtons(
	constref Buttons: TButtonArray;
	CurrentValue: Integer;
	const Results: TIntHashSet;
	var NewPossibleButtons: TButtonPresses
);
var
	CurrentButton: Integer;
	CalculatedValue: Integer;
begin
	SetLength(NewPossibleButtons, 0);
	
	for CurrentButton := Low(Buttons) to High(Buttons) do
	begin
		//WriteLn('  Calculating ', CurrentValue, ' with button ', CurrentButton);
		CalculatedValue := CalculateButtonSequence(
			Buttons, 
			[CurrentButton], 
			CurrentValue
		);
		
		if not Results.Contains(CalculatedValue) then
		begin
			Results.Add(CalculatedValue);
			Insert(CurrentButton, NewPossibleButtons, Length(NewPossibleButtons));
		end;
	end;
end;

function PressAllTheButtons(
	constref Buttons: TButtonArray;
	const Results: TIntHashSet
): Integer;
var
	Work: Integer;
	FoundMore: Boolean;
	NewPossibleButtons: TButtonPresses = nil;
begin
	//Handle the base case
	Results.Add(0);
	
	repeat
		FoundMore := False;
	
		//WriteLn('Debug Starting loop...');
	
		for Work in Results do
		begin
			WriteLn('Checking value ', Work);
		
			RecurseButtons(Buttons, Work, Results, NewPossibleButtons);
			FoundMore := FoundMore or (Length(NewPossibleButtons) > 0);
		end;
		
	until not FoundMore;

	// Done
	Result := 0;
	for Work in Results do
		Result := Result + Work;
end;

{ Main }
var
	Buttons: TButtonArray = nil;
	Results: TIntHashSet;
	Total: Integer;
begin
	WriteLn('Day 5');

	ReadButtonInput(Buttons);
	
	{ Demo input }
	{ [9] [*9] [/2] [1->9] [oct] [bksp] }
	
	Results := TIntHashSet.Create;
	try
		//Total := TestThreeCombos(Buttons, Results);
		Total := PressAllTheButtons(Buttons, Results);

		WriteLn('Total = ' , Total);
	finally
		Results.Free;
	end;
end.