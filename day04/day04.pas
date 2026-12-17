program day4;

{$mode objfpc}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
//Turn of the Abstract warnings from Collections
{$WARN 4046 off}

uses 
	Math;
	
type
	TCharArray = array of Char;

procedure DebugDumpSeenCharacters(constref SeenCharacters: TCharArray);
var
	DisplayString: String;
begin
	SetString(DisplayString, PChar(@SeenCharacters[0]), Min(Length(SeenCharacters), 70));
	WriteLn(DisplayString);
end;

function CheckColorCode(
	constref Barcode: TCharArray; 
	BarcodeLength: Integer;
	InstructionLength: Integer; 
	var SeenCharacters: TCharArray
): Boolean;
var
	BarcodeIndex, BarcodePosition, SeenPosition: Integer;
begin
	Result := True;
	
	for BarcodeIndex := 0 to (BarcodeLength div InstructionLength) do
	begin
		BarcodePosition := (BarcodeIndex * InstructionLength);
		
		for SeenPosition := 0 to (InstructionLength - 1) do
		begin
			if BarcodePosition + SeenPosition >= BarcodeLength then
				Break;
		
			{ WriteLn(
				'Debug Index = ', BarcodeIndex, 
				' Position = ', BarcodePosition, 
				' SeenPos = ', SeenPosition,
				' Length = ', InstructionLength
			); }
		
			if Barcode[BarcodePosition + SeenPosition] <> '?' then
			begin
				if SeenCharacters[SeenPosition] = '?' then
					SeenCharacters[SeenPosition] := Barcode[BarcodePosition + SeenPosition]
				else if (SeenCharacters[SeenPosition] <> Barcode[BarcodePosition + SeenPosition]) then
				begin
					{ WriteLn(
						Barcode[BarcodePosition + SeenPosition], 
						' <> ', 
						SeenCharacters[SeenPosition], 
						' @ ', 
						BarcodePosition + SeenPosition
					); }
					
					Exit(False);
				end;
			end;
			
			//WriteLn('Iteration Debug: ');
			//DebugDumpSeenCharacters(SeenCharacters);
		end;
	end;
end;

function ProcessColorCode(constref Barcode: TCharArray; BarcodeLength: Integer): Integer;
var
	InstructionLength: Integer;
	SeenCharacters: TCharArray = nil;
begin
	Write('* Checking ');
	DebugDumpSeenCharacters(Barcode);
	
	Result := 0;
	
	for InstructionLength := 1 to BarcodeLength do
	begin
		SetLength(SeenCharacters, InstructionLength);
		FillChar(SeenCharacters[0], InstructionLength * SizeOf(Char), '?');
		
		if CheckColorCode(Barcode, BarcodeLength, InstructionLength, SeenCharacters) then
		begin	
			Write('True = ');
			DebugDumpSeenCharacters(SeenCharacters);
			Result := InstructionLength;
			Break;
		end;
	end;
end;

procedure ReadInput(var InputBuffer: TCharArray);
var
	CurrentLine: String;
begin
	ReadLn(CurrentLine);
	
	SetLength(InputBuffer, Length(CurrentLine));
	Move(
		CurrentLine[1],
		InputBuffer[0],
		Length(CurrentLine) * SizeOf(Char)
	);
end;

function ReadInputWithoutNewlines(var InputBuffer: TCharArray): Integer;
const
	{ Could we dynamically calculate this? Yeah, but `cat file | tr -d '\n' | wc` is easier}
	ExternalCharacterCount: Integer = 20000; 
	//ExternalCharacterCount: Integer = 70;
var
	CurrentLine: String;
	CurrentPosition: Integer = 0;
begin
	SetLength(InputBuffer, ExternalCharacterCount);

	while not SeekEof do
	begin
		ReadLn(CurrentLine);
		Move(
			CurrentLine[1],
			InputBuffer[CurrentPosition],
			Length(CurrentLine) * SizeOf(Char)
		);
		
		CurrentPosition := CurrentPosition + Length(CurrentLine);
	end;
	
	Result := CurrentPosition;
end;

{ Main }
var
	InputBuffer: TCharArray = nil;
	ShortestInstruction: Integer;
	TotalInstructions: Integer = 0;
	BarcodeLength: Integer;
begin
	WriteLn('Day 4(b)');

	while not SeekEof do
	begin
		//ReadInput(InputBuffer);
		BarcodeLength := ReadInputWithoutNewlines(InputBuffer);
		
		ShortestInstruction := ProcessColorCode(InputBuffer, BarcodeLength);
		TotalInstructions := TotalInstructions + ShortestInstruction;
		WriteLn('Shortest = ', ShortestInstruction);
	end;
	
	WriteLn('Total Instructions = ', TotalInstructions);
end.