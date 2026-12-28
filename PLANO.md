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
| README (explicação + passo a passo) | ✅ em inglês | Enxuto, só com o que foi testado. Releitura final na Fase 5. |
| Report `ZR_LABEL_2UP_DEMO` | ✅ ativo no SAP | Em `$TMP`. Executado com o form nos dois modos. |
| Estrutura / table type (SE11) | ✅ dispensado | Interface standard (D2). |
| Interface Adobe (SFP) | ✅ dispensado | Usa a do `FP_TEST_00`. |
| Formulário Adobe (SFP + LiveCycle) | ✅ ativo no SAP | Versão A4 com bordas validada nos dois modos. |
| Prints / evidências | ⬜ | |

---

## Fase 0 - Decisões antes do SAP

Responder antes de criar qualquer objeto, porque mudam nomes e tipos.

- ✅ **D1 - Release alvo**: indiferente. Sem `SELECT` em tabelas de negócio (ver D2/D3), o
  exemplo roda em S/4 e ECC.
- ✅ **D2 - Interface standard**: reutilizar a **interface do form standard `FP_TEST_00`**
  (form de teste do ADS, presente em qualquer sistema com Adobe Forms). Criamos só um form Z
  novo apontando para ela. Somem `ZS_`/`ZTT_LABEL_2UP_DEMO` e `ZAFI_LABEL_2UP_DEMO`.
  - Motivo: o exemplo é didático. O `FP_TEST_00` é usado apenas para aproveitar o máximo de
    standard, manter tudo simples e reutilizar o que já existe, sem criar artefatos novos.
  - Validado: a interface chama-se `FP_TEST_00` e recebe a tabela `TEXTLINES` (`TSFTEXT`,
    linha `TLINE`). O texto da etiqueta vai em `TDLINE`.
  - Não alterar o `FP_TEST_00`: o form novo usa a interface dele, só isso.
- ✅ **D3 - Dados**: modo demo, com linhas fictícias (lorem ipsum / "Label 001..N")
  geradas no report. Sem dados reais e sem risco nos prints.
- ✅ **D4 - Publicar o form**: XML do LiveCycle direto no repositório
  (*View > XML Source*). Interface não precisa ser publicada, porque é standard.
- ✅ **D5 - Escopo**: só 2 por folha. O básico e simples; quem usar evolui para N.
- ✅ **D6 - Idioma**: README, código e comentários em inglês. O post é escrito
  primeiro em português e, depois da revisão, ganha a versão em inglês. Sem README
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
- ✅ **D13 - Tamanho da página**: irrelevante para o conceito; o que conta é uma content area
  por etiqueta. O form passa de A6 para **A4**: dividir uma folha A4 em duas metades é o caso
  mais comum e o mais fácil de testar. O tutorial cita também outros tamanhos, para facilitar
  a busca.
- ✅ **D14 - Bordas**: cada etiqueta tem uma borda, para se ver que são etiquetas diferentes.

## Padrão de escrita

Vale para os dois textos: frases curtas, passos no imperativo, só dados fictícios e **só
afirmações testadas no SAP**. README em inglês; post primeiro em português, depois em inglês (D6).

| Conteúdo | README | Blog |
|---|---|---|
| Problema e resultado | 2 ou 3 frases + tabela antes/depois | História completa, com prints |
| Como funciona | 1 diagrama | Fluxo entre content areas em detalhe |
| Passos no SFP/LiveCycle | Lista curta com os valores exatos | Só os pontos decisivos, com prints |
| Código | Link para o fonte | Trechos comentados |
| Testes | Tabela com resultado esperado | Evidências do preview |
| Armadilhas | 1 linha cada | O que acontece e por quê |
| Glossário | Não tem | Termos explicados no próprio texto |

## Mockup

Desenho aprovado (D13, D14). Versão em imagem: [português](img/mockup-a4-2up.svg) e
[inglês](img/mockup-a4-2up.en.svg), esta para publicar.

```
A4  210 × 297 mm
┌──────────────────────────┐
│ ╭──────────────────────╮ │  Y 10
│ │ DEMO-0001            │ │
│ │ ||||||||||||||       │ │
│ │ Lorem ipsum...       │ │
│ ╰──────────────────────╯ │  Y 138
│- - - - - - - - - - - - - │  meio da folha: 148,5 (não impresso)
│ ╭──────────────────────╮ │  Y 158,5
│ │ DEMO-0002            │ │
│ │ ||||||||||||||       │ │
│ │ Lorem ipsum...       │ │
│ ╰──────────────────────╯ │  Y 286,5
└──────────────────────────┘
```

## Fase 1 - Construção no SAP

Ordem de criação (cada passo depende do anterior). Tudo em `$TMP` ou pacote local.

1. ✅ **Inspecionar `FP_TEST_00`**
   - ✅ Interface, parâmetro e tipos (ver D2).
   - ✅ Report `FP_TEST_00` executado: preview com 2 páginas, ADS funcionando.
2. ✅ **SFP - Form** `ZAF_LABEL_2UP_DEMO`, em `$TMP`, com a interface `FP_TEST_00`.
   Descrição: `Demo: 2 labels per A4 sheet (one call, two content areas)`.
   Os itens 2 a 6 foram gerados no XML exportado e carregados na SFP, não desenhados no
   Designer.
   1. ✅ Contexto: arrastar `TEXTLINES` da interface para o contexto.
   2. ✅ Master page A4 retrato (210 × 297 mm); apagar a content area padrão. A primeira versão
      era A6 e saiu em Letter (ver anotações).
   3. ✅ Content areas, nesta ordem na Hierarchy, a meia folha (148,5 mm) uma da outra:

      | Nome | X | Y | Largura | Altura |
      |---|---|---|---|---|
      | `CA_TOP` | 10 mm | 10 mm | 190 mm | 130 mm |
      | `CA_BOTTOM` | 10 mm | 158,5 mm | 190 mm | 130 mm |
   4. ✅ Subform raiz: *Flowed*.
   5. ✅ Subform `LABEL`: *Positioned*, 190 × 128 mm, binding `$.TEXTLINES.DATA[*]`, repetir
      por item (Min 1, sem Max), *Following Previous*, *Continue Filling Parent*, sem quebra
      de página interna. Borda preta contínua de 0,5 mm, cantos arredondados de 3 mm.
   6. ✅ Dentro do `LABEL` (posições relativas a ele):

      | Campo | X | Y | Largura | Altura | Formato |
      |---|---|---|---|---|---|
      | `TDLINE` | 10 mm | 10 mm | 170 mm | 20 mm | Arial 48 negrito |
      | `BARCODE` | 10 mm | 42 mm | 170 mm | 32 mm | Code 128, barras de 30 mm, ligado a `TDLINE` |
      | `STATIC_TEXT` | 10 mm | 88 mm | 170 mm | 30 mm | Arial 14, lorem ipsum |
   7. ✅ Carregar o XML com o layout na SFP, conferir no Designer e ativar.
   8. ✅ XML para publicar: [files/ZAF_LABEL_2UP_DEMO.xml](files/ZAF_LABEL_2UP_DEMO.xml), sem o
      endereço do servidor SAP (que o export da SFP guarda dentro do layout, em base64) e com
      identificadores neutros. Carga testada.
3. ✅ **Report** `ZR_LABEL_2UP_DEMO`
   - ✅ `TODO` resolvidos, criado em `$TMP`, ativo, com símbolos e textos de seleção.
   - ✅ Executar com o form nos dois modos.
4. ⬜ Ajustes de compilação (anotar aqui tudo que precisou mudar em relação ao rascunho).

Anotações da Fase 1:

```
2026-12-28  Sistema: S/4HANA 2023 (S4CORE 108, SAP_BASIS 758).
2026-12-28  Report ativou sem mudanças além dos 3 TODO.
2026-12-28  Forms (SFPF) não são suportados pelo ADT/MCP neste release: criar na SFP.
2026-12-28  XML com o layout carregado na SFP sem erros. O Designer mostra só o aviso 20068
            (subform raiz "data" é palavra reservada); o nome vem do form criado pela SFP.
2026-12-28  PDF do T3 com página Letter (612 x 792 pt), embora a master page seja A6. Causa por
            confirmar. Gerado com a saída local (LOCL), via preview e gravado como PDF.
2026-12-28  Versão A4: PDFs com 595 x 842 pt (A4), também com a saída LOCL. O desvio para Letter
            só aconteceu com a página A6.
2026-12-28  P_EACH: cada chamada ao form gera um documento separado no preview, não um PDF único
            com várias páginas.
```

## Fase 2 - Testes

Print preview (sem impressora real):

| # | Modo | `P_QTY` | Folhas esperadas | Última folha | Resultado |
|---|---|---|---|---|---|
| T1 | `P_ONCE` | 1 | 1 | só em cima | ✅ 1 página A4 ([PDF](docs/evidence/once-1-label.pdf)) |
| T2 | `P_ONCE` | 2 | 1 | completa, sem folha em branco | ✅ 1 página A4 ([PDF](docs/evidence/once-2-labels.pdf)) |
| T3 | `P_ONCE` | 3 | 2 | só em cima | ✅ 2 páginas A4 ([PDF](docs/evidence/once-3-labels.pdf)) |
| T4 | `P_ONCE` | 6 | 3 | completa | ✅ 3 páginas A4, sem folha em branco ([PDF](docs/evidence/once-6-labels.pdf)) |
| T4a | `P_ONCE` | 4 | 2 | completa | ✅ 2 páginas A4, sem folha em branco ([PDF](docs/evidence/once-4-labels.pdf)) |
| T4b | `P_ONCE` | 5 | 3 | só em cima | ✅ 3 páginas A4 ([PDF](docs/evidence/once-5-labels.pdf)) |
| T5 | `P_EACH` | 4 | 4 | todas só em cima (o problema) | ✅ 4 documentos de 1 página ([1](docs/evidence/each-4-labels-doc1.pdf), [2](docs/evidence/each-4-labels-doc2.pdf), [3](docs/evidence/each-4-labels-doc3.pdf), [4](docs/evidence/each-4-labels-doc4.pdf)) |
| T6 | - | 0 / 100 | - | erro na tela de seleção | ✅ erro na tela com campo vazio (0) e com 100 |

Casos que vale provar de propósito (para o README ter evidência, não só teoria):

- ✅ **Antes**: T5 (uma chamada por etiqueta = N folhas meio vazias).
- ⬜ `COPIES = 3` repete a página inteira.
- ⬜ *Go to Next Content Area* gera folha em branco no fim com quantidade par.
- ⬜ (opcional) impressão real em folha A6 de etiquetas; ajuste do Y de `CA_BOTTOM`.

## Fase 3 - Material para o repositório

- ⬜ Exportar objetos conforme D4.
- ⬜ Prints do preview (T1, T2, T4 e o caso "antes") **só com dados fictícios**.
- ⬜ Conferir prints: sem nome de sistema, mandante, usuário, impressora, logo da empresa.
- ⬜ Revisar a medida real das content areas (o README hoje tem valores aproximados).

## Fase 4 - Atualizar README e estrutura

- ✅ Reescrever o README **em inglês**, enxuto (ver [Padrão de escrita](#padrão-de-escrita))
  e ajustado ao que foi **realmente** feito: sem SE11, sem interface Z, sem materiais, com
  `FP_TEST_00`, modos `P_ONCE`/`P_EACH`, versão real testada.
- ✅ Corrigir caminhos dos arquivos: report movido para `files/`.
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

- ⬜ Licença (MIT?). O `.gitignore` já existe (configuração local do MCP e do Claude).

## Fase 5 - Fechamento

- ⬜ Releitura final do README seguindo o passo a passo do zero, como se fosse outra pessoa.
- ❓ Destino deste `PLANO.md` (ver D7).

## Fase 6 - Post na SAP Community

Só começa com o README fechado. Base: [docs/blog-draft.md](docs/blog-draft.md).

- ⬜ Testar os erros comuns antes de os citar. O post só os menciona se forem comprovados:
  - ⬜ `COPIES = 3` com 1 etiqueta: esperado, a página inteira repetida.
  - ⬜ *Go to Next Content Area* numa cópia do form, com 2 etiquetas: esperado, uma folha em
    branco no fim.
  - ⬜ `hidden` e `invisible`: testar ou deixar fora do post.
- ⬜ Reescrever o rascunho em português, com o que foi validado nas Fases 1 e 2.
- ⬜ Revisão do texto em português pelo autor.
- ⬜ Criar a versão em inglês a partir do texto revisado.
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
| D2 | Interface / tipos | standard · Z mínimo | ✅ interface do `FP_TEST_00` (tipos validados) |
| D3 | Dados da demo | reais · modo demo · ambos | ✅ modo demo (texto fictício) |
| D4 | Publicar o form | abapGit · XML LiveCycle · só prints | ✅ XML LiveCycle |
| D5 | Escopo N | só 2-up · 2-up + N-up | ✅ só 2-up; N-up citado no README |
| D6 | Idioma | PT doc + EN código · tudo PT · tudo EN | ✅ README e código EN; post PT, depois EN; LinkedIn só com chamada curta em PT |
| D7 | Este arquivo | apagar · virar `docs/passo-a-passo.md` | ✅ decidir no fim |
| D8 | Seleção de materiais | remover · opcional | ✅ removida |
| D9 | Conteúdo da etiqueta | só texto · texto + barcode | ✅ texto + barcode |
| D10 | "Antes" no report | sim · não | ✅ sim (`P_ONCE` / `P_EACH`) |
| D11 | Nomes Z | manter atuais · outro padrão | ✅ `ZAF_` / `ZR_LABEL_2UP_DEMO` |
| D12 | README e blog | tudo no README · dividir | ✅ README = referência direta; blog = detalhe |
| D13 | Tamanho da página | A6 · A5 · A4 | ✅ A4; citar outros tamanhos no tutorial |
| D14 | Bordas na etiqueta | sim · não | ✅ sim |

## Registro

| Data | O que foi feito |
|---|---|
| 2026-11-03 | Plano criado a partir do rascunho (README + report). |
| 2026-11-03 | Fechadas D1–D4: interface do `FP_TEST_00`, texto fictício, XML do LiveCycle. |
| 2026-11-03 | Fechadas D5–D11. Report reescrito (v2): sem DDIC Z, sem `SELECT`, modos `P_ONCE`/`P_EACH`. |
| 2026-12-28 | Fechada D12: README enxuto + post na SAP Community. Texto detalhado guardado em `docs/blog-draft.md`. |
| 2026-12-28 | Interface `FP_TEST_00` validada. Report criado e ativado em `$TMP`, com textos. |
| 2026-12-28 | ADS validado com `FP_TEST_00`. Form criado na SFP, com contexto. Layout gerado no XML, por testar. |
| 2026-12-28 | Layout carregado e ativo. T3 passou: 3 etiquetas em 2 páginas. Tamanho da página por corrigir. |
| 2026-12-28 | Fechada D13: o tamanho da página não é essencial; o tutorial cita A4 e outros. |
| 2026-12-28 | D13 revista: form em A4. Fechada D14: borda em cada etiqueta. Medidas por aprovar. |
| 2026-12-28 | Medidas A4 aprovadas. XML A4 e mockup gerados; falta carregar e testar. |
| 2026-12-28 | XML A4 carregado e ativo. `P_ONCE` validado com 3, 4, 5 e 6 etiquetas. |
| 2026-12-28 | T5 passou: 4 etiquetas em 4 documentos. PDFs em `docs/evidence/`, mockup em inglês, comentários do report em A4. |
| 2026-12-28 | T1, T2 e T6 passaram. XML para publicar gerado em `files/`, por testar. |
| 2026-12-28 | README reescrito em inglês. Report movido para `files/`. |
| 2026-12-28 | XML para publicar carregado e testado. Título do report corrigido. Busca de dados sensíveis sem ocorrências. |
| 2026-12-28 | D6 revista: post em português primeiro, inglês depois da revisão. Fase 6 detalhada. |
