program Day02;

{$mode objfpc}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
uses Generics.Collections, Generics.Defaults, Math;

function FindNextLocation(
	const Path: String; 
	TargetCharacter: Char; 
	var CurrentPosition: Integer
): Integer;
var
	DistanceTraveled: Integer;
begin
	DistanceTraveled := 0;
	
	while Path[CurrentPosition] <> TargetCharacter do
	begin
		CurrentPosition := CurrentPosition + 1;
		if CurrentPosition > Length(Path) then
			CurrentPosition := 1;
		DistanceTraveled := DistanceTraveled + 1;
	end;
	
	if DistanceTraveled = 0 then
		DistanceTraveled := Length(Path);
	
	Result := DistanceTraveled;
end;

var
	Path: String = 'roygbv';
	NextCharacter: Char;
	CurrentPosition: Integer;
	TotalDistance: Integer;
begin
	WriteLn('Hello, World');
	
	TotalDistance := 0;
	CurrentPosition := 1;
	while not SeekEof do
	begin
		Read(NextCharacter);
		
		WriteLn('Current char: ', NextCharacter);
		TotalDistance := TotalDistance + FindNextLocation(Path, NextCharacter, CurrentPosition);
		WriteLn('Debug TotalDistance = ', TotalDistance, ' CurrentPos = ', CurrentPosition);
	end;
	
	WriteLn('Total Distance: ', TotalDistance);
end.