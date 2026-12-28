# Adobe Forms: multiple labels per page (2 labels on one A4 sheet)

![ABAP](https://img.shields.io/badge/ABAP-0051B5?style=flat&logo=sap&logoColor=white)
![SAP](https://img.shields.io/badge/SAP-0FAAFF?style=flat&logo=sap&logoColor=white)
![ABAP OO](https://img.shields.io/badge/ABAP_OO-276DC3?style=flat&logo=sap&logoColor=white)
![Adobe Forms](https://img.shields.io/badge/SAP-Adobe_Forms-EC1C24?style=flat)
![LiveCycle](https://img.shields.io/badge/LiveCycle-Designer-6E4B9E?style=flat)
![Label printing](https://img.shields.io/badge/Topic-Label_Printing-6E4B9E?style=flat)
[![SAP on-premise](https://img.shields.io/badge/SAP-on--premise-blue?style=flat)](https://www.sap.com/index.html)
![S/4HANA](https://img.shields.io/badge/SAP-S%2F4HANA-00A1E0?style=flat)
[![Commits](https://img.shields.io/github/commit-activity/t/edmilson-nascimento/abap-adobe-forms-labels-per-page?style=flat)](https://github.com/edmilson-nascimento/abap-adobe-forms-labels-per-page)
[![Last commit](https://img.shields.io/github/last-commit/edmilson-nascimento/abap-adobe-forms-labels-per-page?style=flat)](https://github.com/edmilson-nascimento/abap-adobe-forms-labels-per-page/commits/main)

Print **two labels on the same sheet** with SAP Adobe Forms: one content area per
label and a **single call** to the form. No half-empty pages.

![Mockup: A4 sheet with two labels](img/mockup-a4-2up.en.svg)

## Result

| Labels | One call per label | One call for all labels |
|---|---|---|
| 1 | 1 page | 1 page |
| 2 | 2 pages | **1 page** |
| 3 | 3 pages | **2 pages** |
| 4 | 4 pages | **2 pages** |

Sample output for 4 labels: [one call for all](docs/evidence/once-4-labels.pdf) ·
[one call per label, document 1 of 4](docs/evidence/each-4-labels-doc1.pdf)

## How it works

```mermaid
flowchart LR
    T[(Internal table<br/>1 row = 1 label)] --> F[Adobe Form<br/>1 call]
    F --> A[CA_TOP]
    F --> B[CA_BOTTOM]
    A & B --> P([A4 sheet<br/>2 labels])
```

- **ABAP:** the quantity becomes table rows, and the form is called once.
- **Form:** the `LABEL` subform repeats for each row. Two labels do not fit in one
  content area, so each label flows to the next area, then to a new page.

## Objects

| Object | Type | Source |
|---|---|---|
| `ZAF_LABEL_2UP_DEMO` | Adobe Form | [XML](files/ZAF_LABEL_2UP_DEMO.xml) |
| `ZR_LABEL_2UP_DEMO` | Report | [ABAP](files/ZR_LABEL_2UP_DEMO.abap) |

The form uses the interface of the standard test form `FP_TEST_00`, so there is no
custom interface or DDIC object to create.

## Prerequisites

- Adobe Document Services (ADS). Run report `FP_TEST_00`: if it shows a PDF, ADS works.
- Adobe LiveCycle Designer, to view or change the layout.
- Tested on SAP S/4HANA 2023 on-premise.

## Steps

1. In transaction `SFP`, upload the form XML as `ZAF_LABEL_2UP_DEMO` and activate it.
2. Create report `ZR_LABEL_2UP_DEMO` from the source file.
3. Add the text elements and activate:

| Element | Text |
|---|---|
| `TEXT-B01` | Labels |
| `TEXT-B02` | Print mode |
| `P_QTY` | Number of labels |
| `P_FORM` | Form name |
| `P_ONCE` | One call for all (2/sheet) |
| `P_EACH` | One call per label (1/sheet) |

4. Run the report with 4 labels in both modes and compare the previews.

## Form layout

| Object | X | Y | Width | Height |
|---|---|---|---|---|
| Page (A4 portrait) | - | - | 210 mm | 297 mm |
| `CA_TOP` | 10 mm | 10 mm | 190 mm | 130 mm |
| `CA_BOTTOM` | 10 mm | 158.5 mm | 190 mm | 130 mm |
| `LABEL` | - | - | 190 mm | 128 mm |

Settings that matter:

- Root subform: *Flowed*.
- `LABEL`: *Positioned*, bound to `$.TEXTLINES.DATA[*]`, repeated for each data item,
  page breaks within content **off**.
- `CA_TOP` comes before `CA_BOTTOM` in the hierarchy.

## Other page sizes

The page size does not change the logic. For A5, A6, Letter, or more labels per page
(4-up, 8-up), change the master page, add one content area per label and resize `LABEL`.
The ABAP stays the same.

Check the page size of the generated PDF. In our test, an A6 page printed through a
`SAPWIN` device came out as Letter.

## Related

- [Label printing at A4 using Adobe forms](https://community.sap.com/t5/application-development-and-automation-blog-posts/label-printing-at-a4-using-adobe-forms/ba-p/13517633) (SAP Community)
