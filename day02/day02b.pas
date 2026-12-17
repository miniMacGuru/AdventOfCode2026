program Day02B;

{$mode objfpc}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
//Turn of the Abstract warnings from Collections
{$WARN 4046 off}
uses Generics.Collections, Generics.Defaults, Math;

type
	TPathCountDict = specialize TDictionary<Char, Integer>;
	TCharCountPair = specialize TPair<Char, Integer>;

{
	Create a pretty output for figuring out where we are
	
	   v
	roygbv
}
procedure WriteDebugPosition(CurrentPosition: Integer; const Path: String);
var
	Position: String = '      ';
begin
	Position[CurrentPosition] := 'v';
	WriteLn(Position);
	WriteLn(Path);
end;

{
	We really only care about the count of each instruction, and not the order,
	so dump them all into a dictionary.
}
procedure ReadPathAsCount(const InputCounts: TPathCountDict);
var
	NextCharacter: Char;
	OldCharacterCount: Integer;
begin
	WriteLn('Counting input instructions...');
	
	while not SeekEof do
	begin
		Read(NextCharacter);
		
		if InputCounts.TryGetValue(NextCharacter, OldCharacterCount) then
			InputCounts[NextCharacter] := OldCharacterCount + 1
		else
			InputCounts.Add(NextCharacter, 1);
	end;
end;

function DistanceAlongPath(
	const Path: String;
	CurrentPosition: Integer;
	TargetCharacter: Char
): Integer;
var
	WalkedDistance: Integer = 1;
begin
	if Path[CurrentPosition] = TargetCharacter then
		Result := Length(Path)
	else
		begin
			while Path[((CurrentPosition + WalkedDistance - 1) mod Length(Path)) + 1] <> TargetCharacter do
				WalkedDistance := WalkedDistance + 1;
				
			Result := WalkedDistance;
		end;
end;

function FindFurthestInstruction(
	CurrentPosition: Integer;
	const Path: String;
	const InputCounts: TPathCountDict
): TCharCountPair;
var
	LargestInstruction: Char = Chr(0);
	FurtherDistance: Integer = 0;
	DistanceTemp: Integer;
	DictEntry: TCharCountPair;
begin
	for DictEntry in InputCounts do
	begin
		if DictEntry.Value > 0 then
		begin
			DistanceTemp := DistanceAlongPath(Path, CurrentPosition, DictEntry.Key);
			if DistanceTemp > FurtherDistance then
			begin
				FurtherDistance := DistanceTemp;
				LargestInstruction := DictEntry.Key;
			end;
		end;
	end;

	if LargestInstruction <> Chr(0) then
		InputCounts[LargestInstruction] := InputCounts[LargestInstruction] - 1;

	Result.Key := LargestInstruction;
	Result.Value := FurtherDistance;
end;

function CalculateMaximumLength(
	const Path: String;
	const InputCounts: TPathCountDict
): Integer;
var
	CurrentPosition: Integer = 1;
	TraveledDistance: Integer = 0;
	NextPair: TCharCountPair;
begin
	WriteLn('Finding longest distance from position ', CurrentPosition);
	
	// WriteDebugPosition(CurrentPosition, Path);
	
	repeat
		NextPair := FindFurthestInstruction(CurrentPosition, Path, InputCounts);
		
		TraveledDistance := TraveledDistance + NextPair.Value;
		CurrentPosition := CurrentPosition + NextPair.Value;
		if CurrentPosition > Length(Path) then
			CurrentPosition := ((CurrentPosition - 1) mod Length(path)) + 1;
		
		//WriteDebugPosition(CurrentPosition, Path);
		//WriteLn('Found ', NextPair.Key, ' = ', NextPair.Value, ' CurPos = ', CurrentPosition);
		
	until NextPair.Key = Chr(0);

	Result := TraveledDistance;
end;

{ Main }
var
	Path: String = 'roygbv';
	TotalDistance: Integer = 0;
	InputCounts: TPathCountDict;
begin
	WriteLn('Hello, World');
	
	InputCounts := TPathCountDict.Create;
	try

		ReadPathAsCount(InputCounts);
		TotalDistance := CalculateMaximumLength(Path, InputCounts);
		
		WriteLn('Total Distance: ', TotalDistance);
	finally
		InputCounts.Free;
	end;
end.