program AIChatDelphi13;

uses
  Vcl.Forms,
  Chat.MainForm in 'src\Chat.MainForm.pas' {MainForm},
  Chat.AIService in 'src\Chat.AIService.pas',
  Chat.Types in 'src\Chat.Types.pas';

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
