unit Chat.AIService;

interface

uses
  System.Classes,
  System.SysUtils,
  System.JSON,
  System.Net.HttpClient,
  System.Net.HttpClientComponent,
  System.Net.URLClient,
  Chat.Types;

type
  TAiChatService = class
  private
    class procedure ValidateInputs(
      const AEndpoint, AApiKey, AModel: string;
      const AMessages: TArray<TChatMessage>);
  public
    class function SendChatCompletion(
      const AEndpoint, AApiKey, AModel: string;
      const AMessages: TArray<TChatMessage>): string;
  end;

implementation

class procedure TAiChatService.ValidateInputs(
  const AEndpoint, AApiKey, AModel: string;
  const AMessages: TArray<TChatMessage>);
begin
  if AEndpoint.Trim.IsEmpty then
    raise Exception.Create('Informe o endpoint da API');

  if AApiKey.Trim.IsEmpty then
    raise Exception.Create('Informe a chave da API (API Key)');

  if AModel.Trim.IsEmpty then
    raise Exception.Create('Informe o modelo de IA');

  if Length(AMessages) = 0 then
    raise Exception.Create('Nenhuma mensagem para enviar');
end;

class function TAiChatService.SendChatCompletion(
  const AEndpoint, AApiKey, AModel: string;
  const AMessages: TArray<TChatMessage>): string;
var
  HttpClient: TNetHTTPClient;
  HttpRequest: TNetHTTPRequest;
  Response: IHTTPResponse;
  Payload: TJSONObject;
  MessagesArray: TJSONArray;
  MsgObj: TJSONObject;
  Msg: TChatMessage;
  Body: TStringStream;
  ResponseJson: TJSONValue;
  Choices: TJSONArray;
  FirstChoice: TJSONObject;
  MessageObj: TJSONObject;
  ContentValue: TJSONValue;
begin
  ValidateInputs(AEndpoint, AApiKey, AModel, AMessages);

  HttpClient := TNetHTTPClient.Create(nil);
  HttpRequest := TNetHTTPRequest.Create(nil);
  Payload := TJSONObject.Create;
  Body := nil;
  ResponseJson := nil;
  try
    HttpRequest.Client := HttpClient;
    HttpClient.ConnectionTimeout := 15000;
    HttpClient.ResponseTimeout := 120000;

    HttpRequest.CustomHeaders['Authorization'] := 'Bearer ' + AApiKey;
    HttpRequest.CustomHeaders['Content-Type'] := 'application/json';
    HttpRequest.CustomHeaders['Accept'] := 'application/json';

    MessagesArray := TJSONArray.Create;
    for Msg in AMessages do
    begin
      MsgObj := TJSONObject.Create;
      MsgObj.AddPair('role', TChatMessage.RoleToApiValue(Msg.Role));
      MsgObj.AddPair('content', Msg.Content);
      MessagesArray.AddElement(MsgObj);
    end;

    Payload.AddPair('model', AModel);
    Payload.AddPair('messages', MessagesArray);
    Payload.AddPair('temperature', TJSONNumber.Create(0.7));

    Body := TStringStream.Create(Payload.ToJSON, TEncoding.UTF8);
    Response := HttpRequest.Post(AEndpoint, Body);

    if (Response.StatusCode < 200) or (Response.StatusCode >= 300) then
      raise Exception.CreateFmt(
        'Erro HTTP %d: %s',
        [Response.StatusCode, Response.ContentAsString(TEncoding.UTF8)]);

    ResponseJson := TJSONObject.ParseJSONValue(Response.ContentAsString(TEncoding.UTF8));
    if not (ResponseJson is TJSONObject) then
      raise Exception.Create('A API retornou um JSON invalido');

    Choices := (ResponseJson as TJSONObject).GetValue<TJSONArray>('choices');
    if (Choices = nil) or (Choices.Count = 0) then
      raise Exception.Create('A resposta da IA nao contem "choices"');

    FirstChoice := Choices.Items[0] as TJSONObject;
    if FirstChoice = nil then
      raise Exception.Create('Formato de resposta invalido em "choices[0]"');

    MessageObj := FirstChoice.GetValue<TJSONObject>('message');
    if MessageObj = nil then
      raise Exception.Create('Formato de resposta invalido em "message"');

    ContentValue := MessageObj.GetValue('content');
    if (ContentValue = nil) or ContentValue.Value.Trim.IsEmpty then
      raise Exception.Create('A IA retornou conteudo vazio');

    Result := ContentValue.Value;
  finally
    ResponseJson.Free;
    Body.Free;
    Payload.Free;
    HttpRequest.Free;
    HttpClient.Free;
  end;
end;

end.
