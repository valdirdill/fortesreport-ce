# Layout de Manual de Ajuda para ERP (Base de Conhecimento Dify)

Este documento define um **layout padrão** para o manual do seu ERP, preparado para uso como base de conhecimento na API do Dify.

## 1) Objetivo do layout

- Facilitar buscas por linguagem natural (perguntas dos usuários).
- Melhorar a precisão das respostas do bot/agente.
- Padronizar escrita e manutenção do conteúdo.
- Reduzir ambiguidades entre módulos, perfis e versões do ERP.

## 2) Estrutura recomendada de pastas

```text
kb-erp/
  00-guia-de-uso-da-base/
    00-como-usar-esta-base.md
    01-convencoes-de-escrita.md
  01-visao-geral/
    01-o-que-e-o-erp.md
    02-primeiro-acesso.md
    03-perfis-e-permissoes.md
  02-cadastros/
    01-clientes-como-cadastrar.md
    02-produtos-cadastro-e-variacoes.md
    03-fornecedores.md
  03-vendas/
    01-criar-pedido-de-venda.md
    02-faturamento.md
    03-devolucao.md
  04-financeiro/
    01-contas-a-receber.md
    02-contas-a-pagar.md
    03-conciliacao-bancaria.md
  05-estoque/
    01-entrada-de-mercadoria.md
    02-ajuste-de-estoque.md
    03-inventario.md
  06-fiscal/
    01-emissao-nf-e.md
    02-regras-tributarias.md
    03-cartas-de-correcao.md
  07-relatorios/
    01-relatorio-vendas.md
    02-relatorio-financeiro.md
    03-exportacao-de-dados.md
  08-api-integracoes/
    01-autenticacao-api.md
    02-endpoints-principais.md
    03-webhooks.md
    04-erros-comuns-da-api.md
  09-troubleshooting/
    01-nao-consigo-faturar.md
    02-erro-ao-emitir-nota.md
    03-saldo-estoque-divergente.md
  10-faq/
    01-faq-comercial.md
    02-faq-financeiro.md
    03-faq-tecnico-api.md
```

## 3) Regra de ouro para cada arquivo

Cada arquivo deve responder a **uma intenção principal** (uma pergunta central), por exemplo:

- "Como cadastrar cliente?"
- "Como emitir NF-e?"
- "Como autenticar na API?"

Evite misturar vários assuntos no mesmo artigo.

## 4) Template padrão de artigo (copiar e reutilizar)

```md
# [TITULO DIRETO DA TAREFA]

## Contexto
Descreva quando esse processo deve ser usado e por quem.

## Pré-requisitos
- Permissão/perfil necessário:
- Cadastros obrigatórios:
- Configuração prévia:

## Passo a passo
1. Acesse o menu [...]
2. Clique em [...]
3. Preencha os campos [...]
4. Confirme em [...]

## Regras de negócio
- Regra 1:
- Regra 2:

## Resultado esperado
Descreva o que o usuário deve ver ao final.

## Erros comuns e como resolver
- Erro: [mensagem exata]
  - Causa provável:
  - Solução:

## Perguntas relacionadas
- [Link interno para outro artigo]
- [Link interno para outro artigo]

## Metadados
- modulo:
- perfil:
- versao_erp:
- tags:
- ultima_atualizacao:
```

## 5) Template para artigo de API (Dify + integração)

````md
# [NOME DO ENDPOINT OU FLUXO]

## Objetivo
Explique o que a API faz nesse ponto.

## Endpoint
- Método:
- URL:

## Autenticação
- Tipo:
- Header obrigatório:

## Parâmetros de entrada
| Campo | Tipo | Obrigatório | Descrição |
|------|------|-------------|-----------|
|      |      |             |           |

## Exemplo de requisição
```json
{
  "campo": "valor"
}
```

## Exemplo de resposta
```json
{
  "sucesso": true
}
```

## Códigos de erro
| Código | Motivo | Correção |
|--------|--------|----------|
| 400    |        |          |
| 401    |        |          |
| 422    |        |          |
| 500    |        |          |

## Boas práticas
- Validar campos antes do envio.
- Tratar tentativas de reenvio (retry) com idempotência.
- Registrar correlation id para rastreio.
````

## 6) Padrão de FAQ (ideal para busca no Dify)

Use o formato pergunta/resposta curta:

```md
# FAQ - [MODULO]

## Pergunta: Como cancelar um pedido já faturado?
Resposta: [resposta objetiva em 3 a 6 linhas].  
Veja também: [link para artigo detalhado].

## Pergunta: Qual perfil pode excluir um cliente?
Resposta: [resposta objetiva em 3 a 6 linhas].  
Veja também: [link para permissões].
```

## 7) Boas práticas para ingestão no Dify

- Títulos claros com verbo de ação: "Como emitir...", "Como corrigir...".
- Parágrafos curtos (3 a 6 linhas).
- Listas numeradas em processos.
- Mensagens de erro **exatas** (texto igual ao sistema).
- Evitar conteúdo redundante entre arquivos.
- Atualizar "versao_erp" e "ultima_atualizacao" em toda revisão.
- Criar artigos separados por perfil quando o fluxo muda (ex.: operador x gestor).

## 8) Convenções de escrita

- Linguagem simples e direta.
- Use nomes de menu/campo exatamente como aparecem no ERP.
- Evite termos vagos como "clique ali" ou "preencha corretamente".
- Priorize voz ativa: "Clique em Salvar", "Informe o CNPJ".

## 9) Checklist de qualidade antes de publicar

- [ ] O artigo responde uma única dúvida principal?
- [ ] O passo a passo foi testado?
- [ ] Os pré-requisitos estão explícitos?
- [ ] Há seção de erros comuns?
- [ ] Possui tags e metadados atualizados?
- [ ] Contém links para conteúdos relacionados?

## 10) Exemplo de metadados sugeridos para indexação

Se sua pipeline de ingestão aceitar metadados separados por documento, use:

```json
{
  "produto": "erp-x",
  "modulo": "financeiro",
  "tipo_conteudo": "tutorial",
  "perfil": ["financeiro", "gestor"],
  "versao_erp": "2026.05",
  "idioma": "pt-BR",
  "tags": ["contas a pagar", "baixa", "titulo"],
  "ultima_atualizacao": "2026-05-21"
}
```

---

Com este layout, seu manual fica mais fácil de manter e mais eficiente para recuperação de contexto em agentes Dify.
