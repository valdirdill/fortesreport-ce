unit Chat.MainForm;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Threading,
  System.Generics.Collections,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Controls,
  Vcl.ComCtrls,
  Vcl.Dialogs,
  Chat.Types;

type
  TMainForm = class(TForm)
  private
    pnlConfig: TPanel;
    pnlInput: TPanel;
    lblEndpoint: TLabel;
    lblApiKey: TLabel;
    lblModel: TLabel;
    edtEndpoint: TEdit;
    edtApiKey: TEdit;
    cbModel: TComboBox;
    btnClear: TButton;
    btnSend: TButton;
    memInput: TMemo;
    reConversation: TRichEdit;
    statusBar: TStatusBar;

    FHistory: TList<TChatMessage>;
    FIsSending: Boolean;

    procedure BuildUi;
    procedure SetSendingState(const AIsSending: Boolean);
    procedure AppendMessage(const AAuthor, AContent: string);
    procedure SetStatus(const AText: string);

    procedure BtnSendClick(Sender: TObject);
    procedure BtnClearClick(Sender: TObject);
    procedure MemInputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure SendCurrentMessage;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

var
  MainForm: TMainForm;

implementation

uses
  Chat.AIService;

{ TMainForm }

constructor TMainForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  BuildUi;
  FHistory := TList<TChatMessage>.Create;
  SetStatus('Pronto para conversar');
end;

destructor TMainForm.Destroy;
begin
  FHistory.Free;
  inherited;
end;

procedure TMainForm.BuildUi;
begin
  Caption := 'Chat com IA - Delphi 13.1 (VCL)';
  Position := poScreenCenter;
  Width := 960;
  Height := 720;
  Font.Name := 'Segoe UI';
  Font.Size := 10;

  pnlConfig := TPanel.Create(Self);
  pnlConfig.Parent := Self;
  pnlConfig.Align := alTop;
  pnlConfig.Height := 120;
  pnlConfig.BevelOuter := bvNone;
  pnlConfig.Padding.SetBounds(8, 8, 8, 8);

  lblEndpoint := TLabel.Create(Self);
  lblEndpoint.Parent := pnlConfig;
  lblEndpoint.Caption := 'Endpoint:';
  lblEndpoint.Left := 10;
  lblEndpoint.Top := 10;

  edtEndpoint := TEdit.Create(Self);
  edtEndpoint.Parent := pnlConfig;
  edtEndpoint.Left := 10;
  edtEndpoint.Top := 28;
  edtEndpoint.Width := 640;
  edtEndpoint.Text := 'https://api.openai.com/v1/chat/completions';

  lblApiKey := TLabel.Create(Self);
  lblApiKey.Parent := pnlConfig;
  lblApiKey.Caption := 'API Key:';
  lblApiKey.Left := 10;
  lblApiKey.Top := 58;

  edtApiKey := TEdit.Create(Self);
  edtApiKey.Parent := pnlConfig;
  edtApiKey.Left := 10;
  edtApiKey.Top := 76;
  edtApiKey.Width := 420;
  edtApiKey.PasswordChar := '*';

  lblModel := TLabel.Create(Self);
  lblModel.Parent := pnlConfig;
  lblModel.Caption := 'Modelo:';
  lblModel.Left := 450;
  lblModel.Top := 58;

  cbModel := TComboBox.Create(Self);
  cbModel.Parent := pnlConfig;
  cbModel.Left := 450;
  cbModel.Top := 76;
  cbModel.Width := 200;
  cbModel.Style := csDropDown;
  cbModel.Items.Add('gpt-4o-mini');
  cbModel.Items.Add('gpt-4.1-mini');
  cbModel.Items.Add('gpt-4.1');
  cbModel.ItemIndex := 0;

  btnClear := TButton.Create(Self);
  btnClear.Parent := pnlConfig;
  btnClear.Left := 670;
  btnClear.Top := 74;
  btnClear.Width := 120;
  btnClear.Caption := 'Limpar Chat';
  btnClear.OnClick := BtnClearClick;

  reConversation := TRichEdit.Create(Self);
  reConversation.Parent := Self;
  reConversation.Align := alClient;
  reConversation.ReadOnly := True;
  reConversation.ScrollBars := ssVertical;
  reConversation.WantReturns := False;

  pnlInput := TPanel.Create(Self);
  pnlInput.Parent := Self;
  pnlInput.Align := alBottom;
  pnlInput.Height := 130;
  pnlInput.BevelOuter := bvNone;
  pnlInput.Padding.SetBounds(8, 8, 8, 8);

  btnSend := TButton.Create(Self);
  btnSend.Parent := pnlInput;
  btnSend.Align := alRight;
  btnSend.Width := 140;
  btnSend.Caption := 'Enviar';
  btnSend.OnClick := BtnSendClick;

  memInput := TMemo.Create(Self);
  memInput.Parent := pnlInput;
  memInput.Align := alClient;
  memInput.ScrollBars := ssVertical;
  memInput.WantReturns := True;
  memInput.OnKeyDown := MemInputKeyDown;

  statusBar := TStatusBar.Create(Self);
  statusBar.Parent := Self;
  statusBar.Align := alBottom;
  statusBar.SimplePanel := True;
end;

procedure TMainForm.SetStatus(const AText: string);
begin
  statusBar.SimpleText := AText;
end;

procedure TMainForm.SetSendingState(const AIsSending: Boolean);
begin
  FIsSending := AIsSending;
  btnSend.Enabled := not AIsSending;
  btnClear.Enabled := not AIsSending;
  memInput.Enabled := not AIsSending;
  edtEndpoint.Enabled := not AIsSending;
  edtApiKey.Enabled := not AIsSending;
  cbModel.Enabled := not AIsSending;
end;

procedure TMainForm.AppendMessage(const AAuthor, AContent: string);
begin
  reConversation.Lines.BeginUpdate;
  try
    reConversation.Lines.Add(Format('[%s]', [AAuthor]));
    reConversation.Lines.Add(AContent);
    reConversation.Lines.Add('');
  finally
    reConversation.Lines.EndUpdate;
  end;

  reConversation.SelStart := Length(reConversation.Text);
  reConversation.Perform(EM_SCROLLCARET, 0, 0);
end;

procedure TMainForm.BtnClearClick(Sender: TObject);
begin
  if FIsSending then
    Exit;

  FHistory.Clear;
  reConversation.Clear;
  memInput.Clear;
  SetStatus('Historico limpo');
end;

procedure TMainForm.BtnSendClick(Sender: TObject);
begin
  SendCurrentMessage;
end;

procedure TMainForm.MemInputKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (Shift = []) then
  begin
    Key := 0;
    SendCurrentMessage;
  end;
end;

procedure TMainForm.SendCurrentMessage;
var
  UserText: string;
  Endpoint: string;
  ApiKey: string;
  ModelName: string;
  MessagesSnapshot: TArray<TChatMessage>;
begin
  if FIsSending then
    Exit;

  UserText := memInput.Lines.Text.Trim;
  if UserText.IsEmpty then
    Exit;

  Endpoint := edtEndpoint.Text.Trim;
  ApiKey := edtApiKey.Text.Trim;
  ModelName := cbModel.Text.Trim;

  if Endpoint.IsEmpty then
  begin
    MessageDlg('Preencha o endpoint da API', mtWarning, [mbOK], 0);
    Exit;
  end;

  if ApiKey.IsEmpty then
  begin
    MessageDlg('Preencha a API Key', mtWarning, [mbOK], 0);
    Exit;
  end;

  if ModelName.IsEmpty then
  begin
    MessageDlg('Preencha o modelo', mtWarning, [mbOK], 0);
    Exit;
  end;

  AppendMessage('Voce', UserText);
  FHistory.Add(TChatMessage.Create(crUser, UserText));
  memInput.Clear;
  SetSendingState(True);
  SetStatus('Enviando para a IA...');

  MessagesSnapshot := FHistory.ToArray;
  TTask.Run(
    procedure
    var
      AiReply: string;
    begin
      try
        AiReply := TAiChatService.SendChatCompletion(Endpoint, ApiKey, ModelName, MessagesSnapshot);
        TThread.Queue(
          nil,
          procedure
          begin
            FHistory.Add(TChatMessage.Create(crAssistant, AiReply));
            AppendMessage('IA', AiReply);
            SetStatus('Resposta recebida');
            SetSendingState(False);
          end);
      except
        on E: Exception do
          TThread.Queue(
            nil,
            procedure
            begin
              AppendMessage('Sistema', 'Erro ao consultar IA: ' + E.Message);
              SetStatus('Falha na requisicao');
              SetSendingState(False);
            end);
      end;
    end);
end;

end.
