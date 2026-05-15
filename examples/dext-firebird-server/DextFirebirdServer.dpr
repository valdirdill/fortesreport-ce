program DextFirebirdServer;

{$APPTYPE CONSOLE}

uses
  System.SysUtils,
  System.IOUtils,
  System.JSON,
  Dext.Web,
  Dext.Web.Results,
  FirebirdServer.Database in 'FirebirdServer.Database.pas';

function GetRequiredValue(const AObject: TJSONObject; const AName: string): string;
var
  LValue: TJSONValue;
begin
  LValue := AObject.GetValue(AName);
  if LValue = nil then
    raise Exception.CreateFmt('Propriedade obrigatoria ausente: firebird.%s', [AName]);
  Result := LValue.Value;
end;

function LoadFirebirdConfig(const AFileName: string): TFirebirdConfig;
var
  LRaw: string;
  LJson: TJSONObject;
  LDbSection: TJSONObject;
  LPortValue: string;
begin
  if not TFile.Exists(AFileName) then
    raise Exception.CreateFmt('Arquivo de configuracao nao encontrado: %s', [AFileName]);

  LRaw := TFile.ReadAllText(AFileName, TEncoding.UTF8);
  LJson := TJSONObject.ParseJSONValue(LRaw) as TJSONObject;
  try
    if LJson = nil then
      raise Exception.Create('JSON de configuracao invalido');

    LDbSection := LJson.GetValue('firebird') as TJSONObject;
    if LDbSection = nil then
      raise Exception.Create('Secao "firebird" nao encontrada no appsettings.json');

    Result.Host := GetRequiredValue(LDbSection, 'host');
    Result.Database := GetRequiredValue(LDbSection, 'database');
    Result.UserName := GetRequiredValue(LDbSection, 'username');
    Result.Password := GetRequiredValue(LDbSection, 'password');
    Result.Charset := GetRequiredValue(LDbSection, 'charset');

    LPortValue := GetRequiredValue(LDbSection, 'port');
    if not TryStrToInt(LPortValue, Result.Port) then
      raise Exception.Create('A propriedade "firebird.port" deve ser numerica');
  finally
    LJson.Free;
  end;
end;

function JsonError(const AMessage: string): string;
var
  LObj: TJSONObject;
begin
  LObj := TJSONObject.Create;
  try
    LObj.AddPair('error', AMessage);
    Result := LObj.ToJSON;
  finally
    LObj.Free;
  end;
end;

var
  App: IWebApplication;
  DbService: TFirebirdQueryService;
  DbConfig: TFirebirdConfig;

begin
  DbConfig := LoadFirebirdConfig('appsettings.json');
  DbService := TFirebirdQueryService.Create(DbConfig);
  try
    App := WebApplication;

    App.MapGet('/health',
      function: string
      begin
        Result := 'ok';
      end);

    App.MapGet<IResult>('/api/clientes',
      function: IResult
      begin
        try
          Result := Results.StatusCode(200, DbService.ListarClientes);
        except
          on E: Exception do
            Result := Results.StatusCode(500, JsonError(E.Message));
        end;
      end);

    App.MapGet<Integer, IResult>('/api/clientes/{id}',
      function(Id: Integer): IResult
      begin
        try
          Result := Results.StatusCode(200, DbService.ObterClientePorId(Id));
        except
          on E: Exception do
            Result := Results.StatusCode(500, JsonError(E.Message));
        end;
      end);

    App.Run(8080);
  finally
    DbService.Free;
  end;
end.
