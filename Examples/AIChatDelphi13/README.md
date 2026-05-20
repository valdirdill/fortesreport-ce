# Chat com IA em Delphi 13.1 (VCL)

Exemplo de projeto Delphi 13.1 para conversa com IA, usando **componentes nativos** do Delphi para interface e troca de mensagens via HTTP.

## Componentes nativos utilizados

### Interface (VCL)
- `TForm`: janela principal.
- `TPanel`: organizacao das areas de configuracao e entrada.
- `TLabel`: rotulos de campos.
- `TEdit`: endpoint e API Key.
- `TComboBox`: selecao de modelo.
- `TMemo`: texto de entrada do usuario.
- `TRichEdit`: historico de conversa.
- `TButton`: enviar mensagem e limpar chat.
- `TStatusBar`: status da operacao.

### Comunicacao e JSON (RTL nativa)
- `TNetHTTPClient` e `TNetHTTPRequest`: requisicoes HTTPS.
- `System.JSON` (`TJSONObject`, `TJSONArray`): serializacao e parse JSON.
- `TTask` / `TThread.Queue`: execucao assincrona para nao travar a UI.

## Estrutura

- `AIChatDelphi13.dpr` - projeto principal.
- `src/Chat.MainForm.pas` - UI e fluxo do chat.
- `src/Chat.AIService.pas` - cliente HTTP para endpoint de chat.
- `src/Chat.Types.pas` - tipos de mensagem e role.

## Como usar no Delphi 13.1

1. Abra o arquivo `AIChatDelphi13.dpr` na IDE.
2. Compile para **VCL Windows 32/64-bit**.
3. Execute o app e preencha:
   - **Endpoint** (padrao): `https://api.openai.com/v1/chat/completions`
   - **API Key**
   - **Modelo** (ex.: `gpt-4o-mini`)
4. Digite uma mensagem e pressione **Enter** (ou clique em **Enviar**).

## Observacoes

- O exemplo usa o formato de payload compativel com APIs estilo Chat Completions.
- Em caso de erro HTTP/JSON, a mensagem de falha aparece no chat.
- Para ambiente corporativo com proxy/certificados, ajuste propriedades de `TNetHTTPClient` em `Chat.AIService.pas`.
