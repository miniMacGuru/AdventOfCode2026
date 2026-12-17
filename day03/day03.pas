program day3;

{$mode objfpc}

//Turn off the inline warnings from Collections
{$WARN 6058 off} 
//Turn of the Abstract warnings from Collections
{$WARN 4046 off}

type
  TChar2D = array of array of Char;

procedure ReadInput(var InputFileContents: TChar2D);
var
  CurrentLine: String;
  RowCount: Integer = 0;
begin
     ReadLn(CurrentLine);

     SetLength(InputFileContents, Length(CurrentLine), Length(CurrentLine));
     while (Length(CurrentLine) > 0) do
     begin
           Move(
                CurrentLine[1],
                InputFileContents[RowCount, 0],
                Length(CurrentLine)
           );
           RowCount := RowCount + 1;
           ReadLn(CurrentLine);
     end;
end;

procedure DebugDump(constref InputFileContents: TChar2D);
var
     CurrentRow: array of Char;
     CurrentElement: Char;
begin
     for CurrentRow in InputFileContents do
     begin
           for CurrentElement in CurrentRow do
           begin
               Write(CurrentElement);
           end;

           WriteLn;
     end;
end;

function IterateSquares(constref MapChars: TChar2D): Integer;
var
     CurRowIndex, CurColIndex: Integer;
     CurSquareSize, MaxSquareSize: Integer;

     X1, X2, Y1, Y2: Integer;
     RotateOffset: Integer;

     FoundSquareCount: Integer = 0;
begin
     MaxSquareSize := Length(MapChars);
     for CurSquareSize := 2 to MaxSquareSize do
           for CurRowIndex := 0 to MaxSquareSize - CurSquareSize do
                 for CurColIndex := 0 to MaxSquareSize - CurSquareSize do
                 begin
                      X1 := CurColIndex;
                      X2 := CurColIndex + CurSquareSize - 1;
                      Y1 := CurRowIndex;
                      Y2 := CurRowIndex + CurSquareSize - 1;

                      for RotateOffset := 0 to CurSquareSize - 2 do
                      // for RotateOffset := 0 to 0 do // Part 1 compat
                      begin
                        if (MapChars[Y1, X1 + RotateOffset] = '#') and
                           (MapChars[Y2 - RotateOffset, X1] = '#') and
                           (MapChars[Y1 + RotateOffset, X2] = '#') and
                           (MapChars[Y2, X2 - RotateOffset] = '#')
                        then
                           begin
                                // csWriteLn('Found Square: ', CurSquareSize, ', ', CurRowIndex, ', ', CurColIndex, ', ', RotateOffset);

                                FoundSquareCount := FoundSquareCount + 1;
                           end;
                      end;
                 end;
     Result := FoundSquareCount;
end;

{ Main }
var
  InputFileContents: TChar2D = nil;
  FoundCount: Integer;
begin
     WriteLn('Hello, World');

     ReadInput(InputFileContents);

     DebugDump(InputFileContents);

     FoundCount := IterateSquares(InputFileContents);
     WriteLn('Found ', FoundCount, ' squares');
end.