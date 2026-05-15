unit FirebirdServer.Database;

interface

uses
  System.SysUtils,
  FireDAC.Comp.Client;

type
  TFirebirdConfig = record
    Host: string;
    Port: Integer;
    Database: string;
    UserName: string;
    Password: string;
    Charset: string;
  end;

  TFirebirdQueryService = class
  private
    FConfig: TFirebirdConfig;
    function CreateConnection: TFDConnection;
  public
    constructor Create(const AConfig: TFirebirdConfig);
    function ListarClientes: string;
    function ObterClientePorId(const AId: Integer): string;
  end;

implementation

uses
  System.JSON,
  FireDAC.Comp.Client,
  FireDAC.DApt,
  FireDAC.Phys,
  FireDAC.Phys.FB,
  FireDAC.Phys.FBDef,
  FireDAC.Stan.Async,
  FireDAC.Stan.Def,
  FireDAC.Stan.Intf,
  FireDAC.Stan.Option;

constructor TFirebirdQueryService.Create(const AConfig: TFirebirdConfig);
begin
  inherited Create;
  FConfig := AConfig;
end;

function TFirebirdQueryService.CreateConnection: TFDConnection;
var
  LConnection: TFDConnection;
begin
  LConnection := TFDConnection.Create(nil);
  LConnection.LoginPrompt := False;
  LConnection.DriverName := 'FB';
  LConnection.Params.Values['Server'] := FConfig.Host;
  LConnection.Params.Values['Port'] := FConfig.Port.ToString;
  LConnection.Params.Values['Database'] := FConfig.Database;
  LConnection.Params.Values['User_Name'] := FConfig.UserName;
  LConnection.Params.Values['Password'] := FConfig.Password;
  LConnection.Params.Values['CharacterSet'] := FConfig.Charset;
  LConnection.Connected := True;
  Result := LConnection;
end;

function TFirebirdQueryService.ListarClientes: string;
var
  LConn: TFDConnection;
  LQuery: TFDQuery;
  LRows: TJSONArray;
  LItem: TJSONObject;
begin
  LConn := CreateConnection;
  LQuery := TFDQuery.Create(nil);
  LRows := TJSONArray.Create;
  try
    LQuery.Connection := LConn;
    LQuery.SQL.Text :=
      'select ID, NOME, EMAIL ' +
      'from CLIENTES ' +
      'order by NOME';
    LQuery.Open;

    while not LQuery.Eof do
    begin
      LItem := TJSONObject.Create;
      LItem.AddPair('id', TJSONNumber.Create(LQuery.FieldByName('ID').AsInteger));
      LItem.AddPair('nome', LQuery.FieldByName('NOME').AsString);
      LItem.AddPair('email', LQuery.FieldByName('EMAIL').AsString);
      LRows.AddElement(LItem);
      LQuery.Next;
    end;

    Result := LRows.ToJSON;
  finally
    LRows.Free;
    LQuery.Free;
    LConn.Free;
  end;
end;

function TFirebirdQueryService.ObterClientePorId(const AId: Integer): string;
var
  LConn: TFDConnection;
  LQuery: TFDQuery;
  LItem: TJSONObject;
begin
  LConn := CreateConnection;
  LQuery := TFDQuery.Create(nil);
  LItem := TJSONObject.Create;
  try
    LQuery.Connection := LConn;
    LQuery.SQL.Text :=
      'select ID, NOME, EMAIL ' +
      'from CLIENTES ' +
      'where ID = :ID';
    LQuery.ParamByName('ID').AsInteger := AId;
    LQuery.Open;

    if LQuery.IsEmpty then
    begin
      LItem.AddPair('message', 'Cliente nao encontrado');
      Result := LItem.ToJSON;
      Exit;
    end;

    LItem.AddPair('id', TJSONNumber.Create(LQuery.FieldByName('ID').AsInteger));
    LItem.AddPair('nome', LQuery.FieldByName('NOME').AsString);
    LItem.AddPair('email', LQuery.FieldByName('EMAIL').AsString);
    Result := LItem.ToJSON;
  finally
    LItem.Free;
    LQuery.Free;
    LConn.Free;
  end;
end;

end.
