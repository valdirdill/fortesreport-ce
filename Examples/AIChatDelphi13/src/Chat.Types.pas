unit Chat.Types;

interface

type
  TChatRole = (crSystem, crUser, crAssistant);

  TChatMessage = record
    Role: TChatRole;
    Content: string;
    class function Create(const ARole: TChatRole; const AContent: string): TChatMessage; static;
    class function RoleToApiValue(const ARole: TChatRole): string; static;
  end;

implementation

{ TChatMessage }

class function TChatMessage.Create(const ARole: TChatRole; const AContent: string): TChatMessage;
begin
  Result.Role := ARole;
  Result.Content := AContent;
end;

class function TChatMessage.RoleToApiValue(const ARole: TChatRole): string;
begin
  case ARole of
    crSystem:
      Result := 'system';
    crUser:
      Result := 'user';
    crAssistant:
      Result := 'assistant';
  else
    Result := 'user';
  end;
end;

end.
