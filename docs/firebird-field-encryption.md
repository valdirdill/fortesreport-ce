# Criptografia de campos com Firebird

O Firebird nao consegue impedir que um administrador com acesso `SYSDBA` leia dados em claro se eles forem gravados em claro. Para proteger dados sensiveis, criptografe os valores na aplicacao antes de gravar no banco e mantenha a chave fora do arquivo `.fdb`.

## Fluxo recomendado

1. A aplicacao recebe o dado em claro.
2. A aplicacao criptografa o valor com uma chave mantida fora do Firebird.
3. O Firebird armazena somente o texto cifrado.
4. Ao ler o dado, a aplicacao descriptografa apenas nos pontos autorizados.
5. Relatorios recebem valores ja descriptografados ou usam `FieldDisplayTextFilter`.

## Exemplo no caminho de escrita

```pascal
FDQuery.SQL.Text :=
  'insert into CLIENTE (NOME, CPF_CRIPT) values (:NOME, :CPF_CRIPT)';
FDQuery.ParamByName('NOME').AsString := NomeEdit.Text;
FDQuery.ParamByName('CPF_CRIPT').AsString := EncryptField(CpfEdit.Text);
FDQuery.ExecSQL;
```

`EncryptField` deve usar uma biblioteca criptografica da aplicacao, por exemplo AES-GCM ou outra cifra autenticada equivalente. Nao grave a chave no Firebird, em tabelas de configuracao ou junto com backups do banco.

## Integracao com FortesReport

O FortesReport le campos via `TField.DisplayText`. Para relatorios com campos criptografados, atribua o hook global `FieldDisplayTextFilter` no inicio da aplicacao ou antes de preparar o relatorio.

```pascal
uses
  SysUtils, DB, RLUtils;

procedure TDataModule1.ReportFieldDisplayTextFilter(Field: TField;
  var Text: String);
begin
  if SameText(Field.FieldName, 'CPF_CRIPT') then
    Text := DecryptField(Text);
end;

procedure TDataModule1.ConfigureReportEncryption;
begin
  FieldDisplayTextFilter := ReportFieldDisplayTextFilter;
end;
```

Com isso, componentes DB-aware do FortesReport que passam por `SmartGetFieldDisplayText` recebem o texto descriptografado somente para exibicao.

## Alternativa por campo

Quando possivel, a propria aplicacao pode descriptografar no evento `OnGetText` do `TField`. Essa alternativa funciona tambem fora do FortesReport:

```pascal
procedure TDataModule1.ClienteCPFGetText(Sender: TField; var Text: String;
  DisplayText: Boolean);
begin
  Text := DecryptField(Sender.AsString);
end;
```

## Cuidados importantes

- Nao use `SYSDBA` na aplicacao.
- Nao salve a chave de criptografia no banco Firebird.
- Proteja backups, logs e arquivos `.rpf`, pois relatorios preparados podem conter texto descriptografado.
- Campos criptografados nao devem ser usados diretamente em `where`, `order by`, somas ou formulas numericas sem uma estrategia especifica.
- Se precisar agrupar relatorios por um campo criptografado, o FortesReport passa a usar o mesmo filtro de exibicao para montar a chave do grupo.
