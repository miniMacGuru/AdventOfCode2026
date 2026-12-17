program Day01;

{$mode objfpc}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
uses Generics.Collections, Generics.Defaults, Math;

type
	TIntPair = specialize TPair<Integer, Integer>;

procedure BuildInputMap(const NumbersCount: specialize TDictionary<Integer, Integer>);
var
	I: longint;
	OldCount: longint;
begin
	while not SeekEof do
	begin
		Read(i);
		
		if NumbersCount.TryGetValue(I, OldCount) then
			NumbersCount[I] := OldCount + 1
		else
			NumbersCount.Add(I, 1);
	end;
end;

function CompairIntPair(constref Left, Right: TIntPair): Integer;
begin
	Result := -CompareValue(Left.Value, Right.Value);
end;

function FindTopThreeElements(const NumbersCount: specialize TDictionary<Integer, Integer>): TIntPair;
var
	PairArray: specialize TArray<TIntPair>;
	I: longint;
	Work: longint;
	ResultLength: longint;
begin
	PairArray := NumbersCount.ToArray;		
	ResultLength := Length(PairArray);	
	specialize TArrayHelper<TIntPair>.Sort(PairArray, specialize TComparer<TIntPair>.Construct(@CompairIntPair));
	
	Work := 1;
	for I := 0 to 2 do
	begin
		WriteLn(PairArray[I].Key, ': ', PairArray[I].Value);
		Work := Work * PairArray[I].Key
	end;
	Result.Key := Work;
	
	WriteLn;
	
	Work := 1;
	for I := (ResultLength - 1) downto (ResultLength - 3) do
	begin
		WriteLn(PairArray[I].Key, ': ', PairArray[I].Value);
		Work := Work * PairArray[I].Key
	end;
	Result.Value := Work;	
end;

var
	InputNumberCount: specialize TDictionary<Integer, Integer>;	
	CalculatedResult: TIntPair;
begin
	InputNumberCount := specialize TDictionary<Integer, Integer>.Create;
	
	try
		WriteLn('Reading input...');
		BuildInputMap(InputNumberCount);
	
		WriteLn('Processing...');
		CalculatedResult := FindTopThreeElements(InputNumberCount);
		
		WriteLn('Calculated Result Most: ', CalculatedResult.Key);
		WriteLn('Calculated Result Least: ', CalculatedResult.Value)

	finally
		InputNumberCount.Free;
	end
end.