# Plano de desenvolvimento

Guia de trabalho para tirar o rascunho do papel. No fim decidimos se este arquivo é
apagado ou vira um documento auxiliar (ver [Decisões em aberto](#decisões-em-aberto)).

Legenda: ⬜ a fazer · 🟨 em andamento · ✅ feito · ❓ decisão pendente

## Objetivo

Exemplo público, pequeno e reproduzível de **N etiquetas por folha** em Adobe Forms:

- qualquer pessoa consegue recriar em um sistema próprio (sandbox, trial, S/4 ou ECC);
- o máximo possível de **objetos e dados standard**;
- **nenhum dado sensível** (cliente, materiais reais, nomes de impressoras, mandantes, prints
  com dados de empresa).

## Situação atual

| Item | Estado | Observação |
|---|---|---|
| README (explicação + passo a passo) | 🟨 rascunho | Escrito como se já estivesse testado. Validar tudo no SAP. |
| Report `ZR_LABEL_2UP_DEMO` | 🟨 rascunho v2 | Adaptado às decisões. Nunca compilado. Tem `TODO(FP_TEST_00)`. |
| Estrutura / table type (SE11) | ✅ dispensado | Interface standard (D2). |
| Interface Adobe (SFP) | ✅ dispensado | Usa a do `FP_TEST_00`. |
| Formulário Adobe (SFP + LiveCycle) | ⬜ | É a peça central; hoje só existe em texto. |
| Prints / evidências | ⬜ | |

Inconsistência conhecida: o README aponta para `files/ZR_LABEL_2UP_DEMO.abap`, mas o arquivo
está na raiz. Resolver na Fase 4.

---

## Fase 0 - Decisões antes do SAP

Responder antes de criar qualquer objeto, porque mudam nomes e tipos.

- ✅ **D1 - Release alvo**: indiferente. Sem `SELECT` em tabelas de negócio (ver D2/D3), o
  exemplo roda em S/4 e ECC.
- ✅ **D2 - Interface standard**: reutilizar a **interface do form standard `FP_TEST_00`**
  (form de teste do ADS, presente em qualquer sistema com Adobe Forms). Criamos só um form Z
  novo apontando para ela. Somem `ZS_`/`ZTT_LABEL_2UP_DEMO` e `ZAFI_LABEL_2UP_DEMO`.
  - Validar no SAP (primeiro passo da Fase 1): nome da interface, nome e tipo do parâmetro
    de linhas de texto. **Tem de ser uma tabela**; se for estrutura, a ideia não serve.
  - Não alterar o `FP_TEST_00`: o form novo usa a interface dele, só isso.
- ✅ **D3 - Dados**: modo demo, com linhas fictícias (lorem ipsum / "Label 001..N")
  geradas no report. Sem dados reais e sem risco nos prints.
- ✅ **D4 - Publicar o form**: XML do LiveCycle direto no repositório
  (*View > XML Source*). Interface não precisa ser publicada, porque é standard.
- ✅ **D5 - Escopo**: só 2 por folha (A6). O básico e simples; quem usar evolui para N.
- ✅ **D6 - Idioma**: tudo em inglês (README, código, comentários). Sem README
  traduzido: o LinkedIn, se houver, é uma chamada curta em PT com os links do blog e do
  repositório.
- ✅ **D8 - Seleção de materiais**: removida. Tela: quantidade de etiquetas, nome do form,
  modo de impressão.
- ✅ **D9 - Conteúdo**: texto curto gerado (`DEMO-0001`...) + código de barras Code 128
  sobre o mesmo campo. O lorem ipsum entra como **texto estático no layout**, não nos dados
  (assim o barcode não fica enorme).
- ✅ **D10 - "Antes" no report**: `P_ONCE` (1 chamada, 2 por folha) e `P_EACH`
  (1 chamada por etiqueta, 1 por folha), no mesmo spool job.
- ✅ **D11 - Nomes**: `ZAF_LABEL_2UP_DEMO` e `ZR_LABEL_2UP_DEMO`.
- ✅ **D12 - README e blog**: o README é a referência direta do que foi feito e basta para
  recriar o exemplo; o post na SAP Community explica o porquê, em detalhe
  (ver [Padrão de escrita](#padrão-de-escrita)).

## Padrão de escrita

Vale para os dois textos: inglês, frases curtas, passos no imperativo, só dados fictícios e
**só afirmações testadas no SAP**.

| Conteúdo | README | Blog |
|---|---|---|
| Problema e resultado | 2 ou 3 frases + tabela antes/depois | História completa, com prints |
| Como funciona | 1 diagrama | Fluxo entre content areas em detalhe |
| Passos no SFP/LiveCycle | Lista curta com os valores exatos | Só os pontos decisivos, com prints |
| Código | Link para o fonte | Trechos comentados |
| Testes | Tabela com resultado esperado | Evidências do preview |
| Armadilhas | 1 linha cada | O que acontece e por quê |
| Glossário | Não tem | Termos explicados no próprio texto |

## Fase 1 - Construção no SAP

Ordem de criação (cada passo depende do anterior). Tudo em `$TMP` ou pacote local.

1. ⬜ **SFP - Inspecionar `FP_TEST_00`**: anotar nome da interface, parâmetros e tipos
   (registrar nas anotações abaixo). Rodar o report `FP_TEST_00` para confirmar que o ADS
   funciona no sistema.
2. ⬜ **SFP - Form** `ZAF_LABEL_2UP_DEMO` com a interface do `FP_TEST_00`:
   1. ⬜ Contexto: arrastar o parâmetro-tabela de linhas de texto.
   2. ⬜ Master page A6 retrato, apagar content area padrão.
   3. ⬜ `CA_TOP` e `CA_BOTTOM` nesta ordem na Hierarchy.
   4. ⬜ Subform raiz *Flowed*.
   5. ⬜ Subform `LABEL` *Positioned*, menor que a content area, binding
      `$.<TABELA>.DATA[*]`, repetir por item, *Continue Filling Parent*, sem quebra interna.
   6. ⬜ Campos: texto da linha (grande, negrito) + barcode Code 128 no mesmo campo +
      texto estático lorem ipsum.
   7. ⬜ Ativar e testar no próprio SFP (F8 com dados de teste), se possível.
   8. ⬜ Copiar o XML (*View > XML Source*) para o repositório.
3. ⬜ **Report** - resolver os 3 `TODO(FP_TEST_00)` (tipo `TT_LABELS`, campo de texto em
   `BUILD_LABELS`, nome do parâmetro em `CALL_FORM`). Hoje está com `TLINE_TAB` /
   `TDLINE` / `IT_LABELS` como palpite. Depois colar, criar textos e ativar:
   - `TEXT-B01` = `Labels`, `TEXT-B02` = `Print mode`
   - `P_QTY` = Number of labels, `P_FORM` = Form name,
     `P_ONCE` = One call for all labels (2 per sheet),
     `P_EACH` = One call per label (1 per sheet)
4. ⬜ Ajustes de compilação (anotar aqui tudo que precisou mudar em relação ao rascunho).

Anotações da Fase 1:

```
(espaço para registrar erros, ajustes e descobertas)
```

## Fase 2 - Testes

Print preview (sem impressora real):

| # | Modo | `P_QTY` | Folhas esperadas | Última folha | Resultado |
|---|---|---|---|---|---|
| T1 | `P_ONCE` | 1 | 1 | só em cima | ⬜ |
| T2 | `P_ONCE` | 2 | 1 | completa, sem folha em branco | ⬜ |
| T3 | `P_ONCE` | 3 | 2 | só em cima | ⬜ |
| T4 | `P_ONCE` | 6 | 3 | completa | ⬜ |
| T5 | `P_EACH` | 3 | 3 | todas só em cima (o problema) | ⬜ |
| T6 | - | 0 / 100 | - | erro na tela de seleção | ⬜ |

Casos que vale provar de propósito (para o README ter evidência, não só teoria):

- ⬜ **Antes**: T5 (uma chamada por etiqueta = N folhas meio vazias).
- ⬜ `COPIES = 3` repete a página inteira.
- ⬜ *Go to Next Content Area* gera folha em branco no fim com quantidade par.
- ⬜ (opcional) impressão real em folha A6 de etiquetas; ajuste do Y de `CA_BOTTOM`.

## Fase 3 - Material para o repositório

- ⬜ Exportar objetos conforme D4.
- ⬜ Prints do preview (T1, T2, T4 e o caso "antes") **só com dados fictícios**.
- ⬜ Conferir prints: sem nome de sistema, mandante, usuário, impressora, logo da empresa.
- ⬜ Revisar a medida real das content areas (o README hoje tem valores aproximados).

## Fase 4 - Atualizar README e estrutura

- ⬜ Reescrever o README **em inglês**, enxuto (ver [Padrão de escrita](#padrão-de-escrita))
  e ajustado ao que foi **realmente** feito: sem SE11, sem interface Z, sem materiais, com
  `FP_TEST_00`, modos `P_ONCE`/`P_EACH`, versão real testada.
- ⬜ Corrigir caminhos dos arquivos (raiz vs `files/`).
- ⬜ Estrutura de pastas proposta:

```
README.md
files/
  ZR_LABEL_2UP_DEMO.abap
  ZAF_LABEL_2UP_DEMO.xdp
docs/
  blog-draft.md               (rascunho do post; destino a decidir na Fase 6)
img/
  preview-before.png
  preview-after.png
```

- ⬜ Licença (MIT?) e `.gitignore`, se fizer sentido.

## Fase 5 - Fechamento

- ⬜ Releitura final do README seguindo o passo a passo do zero, como se fosse outra pessoa.
- ❓ Destino deste `PLANO.md` (ver D7).

## Fase 6 - Post na SAP Community

Só começa com o README fechado. Base: [docs/blog-draft.md](docs/blog-draft.md).

- ⬜ Reescrever o rascunho em inglês, com o que foi validado nas Fases 1 e 2.
- ⬜ Citar o post existente "Label printing at A4 using Adobe forms" e destacar o
  diferencial: antes/depois no mesmo report, nenhum objeto DDIC Z, código pronto para baixar.
- ⬜ Incluir os prints da Fase 3.
- ⬜ Publicar e colocar os links cruzados (blog -> repositório, README -> blog).
- ⬜ (opcional) Chamada curta em PT no LinkedIn com os dois links.
- ❓ Destino do `docs/blog-draft.md` depois de publicado (apagar ou manter).

---

## Decisões em aberto

| # | Decisão | Opções | Escolha |
|---|---|---|---|
| D1 | Release alvo | S/4 · S/4 + ECC | ✅ indiferente (sem `SELECT`) |
| D2 | Interface / tipos | standard · Z mínimo | ✅ interface do `FP_TEST_00` (validar) |
| D3 | Dados da demo | reais · modo demo · ambos | ✅ modo demo (texto fictício) |
| D4 | Publicar o form | abapGit · XML LiveCycle · só prints | ✅ XML LiveCycle |
| D5 | Escopo N | só 2-up · 2-up + N-up | ✅ só 2-up; N-up citado no README |
| D6 | Idioma | PT doc + EN código · tudo PT · tudo EN | ✅ tudo EN; LinkedIn só com chamada curta em PT |
| D7 | Este arquivo | apagar · virar `docs/passo-a-passo.md` | ✅ decidir no fim |
| D8 | Seleção de materiais | remover · opcional | ✅ removida |
| D9 | Conteúdo da etiqueta | só texto · texto + barcode | ✅ texto + barcode |
| D10 | "Antes" no report | sim · não | ✅ sim (`P_ONCE` / `P_EACH`) |
| D11 | Nomes Z | manter atuais · outro padrão | ✅ `ZAF_` / `ZR_LABEL_2UP_DEMO` |
| D12 | README e blog | tudo no README · dividir | ✅ README = referência direta; blog = detalhe |

## Registro

| Data | O que foi feito |
|---|---|
| 2026-11-03 | Plano criado a partir do rascunho (README + report). |
| 2026-11-03 | Fechadas D1–D4: interface do `FP_TEST_00`, texto fictício, XML do LiveCycle. |
| 2026-11-03 | Fechadas D5–D11. Report reescrito (v2): sem DDIC Z, sem `SELECT`, modos `P_ONCE`/`P_EACH`. |
| 2026-12-28 | Fechada D12: README enxuto + post na SAP Community. Texto detalhado guardado em `docs/blog-draft.md`. |
