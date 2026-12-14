<div align="center">

<img src="assets/icon.png" width="96" alt="OniScholar">

# OniScholar Templates

**Typesetting templates for theses, journals and coursework**

[**Get OniScholar**](https://onischolar.com/desktop) · [Contribute a template](#contribute-a-template) · [Discussions](https://github.com/onischolar/onischolar/discussions)

**English** · [简体中文](README.zh-CN.md) · [繁體中文](README.zh-Hant.md)

<br>

<img src="assets/showcase.png" alt="Typeset pages from the Chinese thesis, IEEE Transactions and NeurIPS paper templates" width="100%">

</div>

<br>

Write in Markdown in OniScholar, pick a template, and export a typeset PDF. This repository collects templates for theses, journal submissions and coursework, written in [Typst](https://typst.app). Shown above: the cover and body of the Chinese thesis template, the two-column IEEE Transactions layout, and the NeurIPS anonymized review manuscript with line numbers.

## Templates

| Template | Category | Default citation style | Based on |
|---|---|---|---|
| [Chinese thesis (GB style)](thesis-zh-gb) | Thesis | GB/T 7714—2025, numeric | Common Chinese thesis layout |
| [IEEE Transactions](ieee-trans) | Journal | IEEE | IEEE Author Center |
| [NeurIPS paper](neurips-review) | Conference | APA | NeurIPS |
| [Article](article) | General | Follows the manuscript | — |
| [APA 7 student paper](apa-7-student-2026) | Coursework | APA | APA Student Paper Setup Guide |
| [MLA 9 research paper](mla-9-paper-2026) | Coursework | MLA | MLA Style Center |

All six ship with OniScholar; pick them in the manuscript settings. Turn on **Blind review** in the manuscript settings and the typeset paper hides authors, affiliations, acknowledgements and whatever else the template lists, ready to submit for review.

## Use a community template

1. Download the template folder.
2. Put it in the `Templates` folder inside your library folder. The library is at `~/Documents/OniScholar` by default; see **Settings → Storage** for its location.
3. Reopen the manuscript settings and pick the new template.

A template you add takes precedence over a built-in one with the same name.

### Community templates

82 journal and conference templates. Add any of them with the steps above.

| Template | Default citation style | Based on |
|---|---|---|
| [3DV Conference Paper](3dv-conference) | `ieee` | [3DV Conference Paper official guidance](https://3dvconf.github.io/2026/author-guidelines/) |
| [ACL, COLING, NAACL, EACL and ARR Paper](acl-proceedings) | `association-for-computational-linguistics` | [ACL, COLING, NAACL, EACL and ARR Paper official guidance](https://acl-org.github.io/ACLPUB/formatting.html) |
| [ACM CHI Single-Column Review](acm-manuscript) | `association-for-computing-machinery` | [CHI 2026 Publication Formats](https://chi2026.acm.org/chi-publication-formats/) |
| [ACM PACM Small-Format Manuscript](acm-pacm-small) | `association-for-computing-machinery` | [PLDI 2026 and PACM acmsmall submission format](https://pldi26.sigplan.org/track/pldi-2026-papers) |
| [ACM sigconf Conference Manuscript](acm-sigconf) | `association-for-computing-machinery` | [KDD 2026 submission guidelines and ACM acmart sigconf](https://kdd2026.kdd.org/research-track-call-for-papers/) |
| [ACS Nano / JACS Submission](acs-nano-jacs-submission) | `american-chemical-society` | [ACS Nano / JACS Submission — official author instructions](https://researcher-resources.acs.org/publish/author_guidelines?coden=jacsat) |
| [Advanced Materials Initial Submission](advanced-materials-submission) | `advanced-materials` | [Advanced Materials Initial Submission — official author instructions](https://advanced.onlinelibrary.wiley.com/hub/journal/15214095/author-guidelines?tabActivePane=DataReportingChecklists) |
| [AGU Journal Manuscript](agu-journal-manuscript) | `american-geophysical-union` | [AGU Text and Graphics Requirements and official AGUTeX template](https://www.agu.org/publications/authors/journals/text-graphics-requirements) |
| [AIAA Technical Conference Paper](aiaa-conference) | `american-institute-of-aeronautics-and-astronautics` | [AIAA Technical Conference Paper — official author instructions](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-conferences/rsssbwthkptn) |
| [AIAA Technical Journals Submission](aiaa-journal-submission) | `american-institute-of-aeronautics-and-astronautics` | [AIAA Technical Journals Submission — official author instructions](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-journals/mqqbqqvyhtwm) |
| [AIP REVTeX Two-column Article](aip-revtex-reprint) | `american-institute-of-physics` | [AIP Author Instructions and REVTeX 4.2](https://pubs.aip.org/pages/author-instructions/) |
| [AISTATS 2026 Proceedings](aistats-2026) | `apa` | [AISTATS 2026 Proceedings official guidance](https://virtual.aistats.org/Conferences/2026/CallForPapers) |
| [American Economic Review Submission](american-economic-review-submission) | `chicago-author-date` | [American Economic Review Submission — official author instructions](https://www.aeaweb.org/journals/aer/submissions) |
| [American Meteorological Society Manuscript](ams-meteorology-manuscript) | `american-meteorological-society` | [AMS Formatting and Manuscript Components](https://www.ametsoc.org/ams/publications/author-information/formatting-and-manuscript-components/) |
| [AMS Mathematics Article](ams-mathematics) | `american-mathematical-society-numeric` | [AMS-maintained amscls distribution](https://www.ctan.org/tex-archive/macros/latex/required/amscls) |
| [ASCE Journal Manuscript](asce-journal-manuscript) | `american-society-of-civil-engineers` | [ASCE and Overleaf official Journal manuscript template](https://www.overleaf.com/latex/templates/template-for-preparing-your-submission-to-the-american-society-of-civil-engineers-asce/pbwcqsvndpty) |
| [ASME Journal Initial Manuscript](asme-journal-manuscript) | `american-society-of-mechanical-engineers` | [ASME Preparing the Initial Digital File](https://www.asme.org/publications-submissions/journals/information-for-authors/to-use-the-submission-tool/preparing-the-initial-digital-file) |
| [Bioinformatics Two-column Article](bioinformatics-oup) | `oxford-journals-scimed-author-date` | [Bioinformatics Two-column Article — official author instructions](https://academic.oup.com/bioinformatics/pages/author-guidelines) |
| [BMC Research Manuscript](bmc-research-manuscript) | `biomed-central` | [BMC Medicine submission guidelines](https://link.springer.com/journal/12916/submission-guidelines) |
| [BMVC 2026 Conference Paper](bmvc-2026) | `acm-sig-proceedings` | [BMVC 2026 Conference Paper official guidance](https://bmvc2026.bmva.org/authors/author-guidelines/) |
| [Cambridge Prisms (Large1 Manuscript)](cambridge-prisms-large1) | `cambridge-university-press-author-date-cambridge-a` | [Cambridge University Press official Large1 template](https://www.overleaf.com/latex/templates/cambridge-large1-template/hpnrhrcysgvj) |
| [CogSci Conference Paper](cogsci-conference) | `apa` | [CogSci Conference Paper official guidance](https://cognitivesciencesociety.org/submissions/) |
| [COLT 2026 Proceedings](colt-2026) | `apa` | [COLT 2026 Proceedings official guidance](https://www.learningtheory.org/colt2026/cfp.html) |
| [Copernicus / EGU Journal Manuscript](copernicus-manuscript) | `copernicus-publications` | [Copernicus manuscript class and LaTeX Package 7.16](https://publications.copernicus.org/for_authors/manuscript_preparation.html) |
| [CoRL 2026 Proceedings](corl-2026) | `ieee` | [CoRL 2026 Proceedings official guidance](https://www.corl.org/contributions/instruction-for-authors) |
| [DAC ACM Conference Manuscript](acm-sigconf-dac) | `association-for-computing-machinery` | [DAC 2026 research manuscript submission rules](https://dac.com/2026/research-manuscript-submissions) |
| [De Gruyter Medical Original Article](degruyter-medical-original) | `nlm-citation-sequence` | [De Gruyter Medical Original Article — official author instructions](https://www.degruyterbrill.com/publishing/for-authors/journal-authors/prepare-your-journal-submission) |
| [ECCV LNCS Conference Manuscript](eccv-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [Official 2026 submission guidelines and LNCS template](https://eccv.eventhosts.cc/Conferences/2026/SubmissionPolicies) |
| [Econometrica Submission](econometrica-submission) | `econometrica` | [Econometrica Submission — official author instructions](https://www.econometricsociety.org/publications/econometrica/information-authors/instructions-submission-manuscripts) |
| [eLife Submission Manuscript](elife-submission) | `elife` | [eLife Submission Manuscript — official author instructions](https://www.overleaf.com/latex/templates/elife-latex-template/csqxykvsnyxm) |
| [Emerald Harvard Submission](emerald-harvard-submission) | `emerald-harvard` | [Emerald Harvard Submission — official author instructions](https://www.emerald.com/journals/author-guidance/1627/Emerald-Publishing-Author-Guidelines) |
| [Hindawi / Wiley Open Access Submission](hindawi-wiley-submission) | `ieee` | [Hindawi / Wiley Open Access Submission — official author instructions](https://onlinelibrary.wiley.com/page/journal/6302/homepage/author-guidelines) |
| [HPCA Review Manuscript](hpca-conference) | `ieee` | [HPCA 2026 official submission sample and formatting table](https://hpca-conf.org/2026/wp-content/uploads/2025/07/sample_paper.pdf) |
| [ICASSP Conference Paper](icassp-conference) | `ieee` | [ICASSP Conference Paper official guidance](https://www.cmsworkshops.com/ICASSP2026/papers/paper_kit.php) |
| [ICRA / IROS Robotics Conference](ieee-robotics-conference) | `ieee` | [IEEE RAS PaperCept page and font settings](https://ras.papercept.net/conferences/support/page.php) |
| [IEEE S&P Computer Society Conference](ieee-compsoc-conference) | `ieee` | [IEEE S&P 2026 conference,compsoc requirements](https://www.ieee-security.org/TC/SP2026/cfpapers.html) |
| [IEEE Signal Processing Letters Submission](ieee-signal-processing-letters) | `ieee` | [IEEE Signal Processing Letters Submission — official author instructions](https://signalprocessingsociety.org/publications-resources/ieee-signal-processing-letters/information-authors-spl) |
| [IEEE Single-column Draft Manuscript](ieee-draftclsnofoot) | `ieee` | [IEEEtran draftclsnofoot, onecolumn, 12pt](https://journals.ieeeauthorcenter.ieee.org/create-your-ieee-journal-article/authoring-tools-and-templates/tools-for-ieee-authors/ieee-article-templates/) |
| [IEEE Transactions Two-column Article](ieee-transactions) | `ieee` | [IEEE Article Templates and IEEEtran](https://journals.ieeeauthorcenter.ieee.org/create-your-ieee-journal-article/authoring-tools-and-templates/tools-for-ieee-authors/ieee-article-templates/) |
| [IEEE Two-Column Conference Manuscript](ieee-conference) | `ieee` | [ICDE 2026 and ISCA 2026 IEEE formatting requirements](https://icde2026.github.io/submission-guidelines.html) |
| [IEEE VGTC / TVCG Special-issue Article](ieee-vgtc-tvcg) | `ieee` | [VGTC TVCG Journal Track Guidelines (June 2026)](https://tc.computer.org/vgtc/publications/journal/) |
| [IET Journals Initial Submission](iet-free-format) | `the-institution-of-engineering-and-technology` | [IET Journals Initial Submission — official author instructions](https://ietresearch.onlinelibrary.wiley.com/hub/journal/20474962/homepage/author-guidelines) |
| [IFAC Conference and IFAC-PapersOnLine](ifac-conference) | `elsevier-harvard` | [IFAC Conference and IFAC-PapersOnLine official guidance](https://ifac-control.org/conferences/author-guide/) |
| [IJIMAI Journal Article](ijimai-article) | `ieee` | [IJIMAI Journal Article official guidance](https://drupal.ijimai.org/journal/author-guidelines) |
| [IMS Annals Manuscript](ims-annals) | `institute-of-mathematical-statistics` | [IMS/VTeX official imsart author support](https://vtex-soft.github.io/texsupport.ims-aop/) |
| [INFORMS / Management Science Review Manuscript](informs-review) | `institute-for-operations-research-and-the-management-sciences` | [Management Science submission guidelines and INFORMS mnsc template](https://pubsonline.informs.org/page/mnsc/submission-guidelines) |
| [Interspeech 2026 Conference Paper](interspeech-2026) | `ieee` | [Interspeech 2026 Conference Paper official guidance](https://interspeech2026.org/pages/author-resources/paper-kit) |
| [JACoW Accelerator Conference](jacow-conference) | `ieee` | [JACoW Accelerator Conference official guidance](https://www.jacow.org/Authors/Templates) |
| [JAIR Current Journal Manuscript](jair-current) | `apa` | [JAIR official 2025-onward formatting instructions](https://www.jair.org/index.php/jair/formatting) |
| [JAIS Manuscript](jais-submission) | `apa` | [JAIS Manuscript official guidance](https://aisel.aisnet.org/jais/JAIS_Style.pdf) |
| [JAMA Research Manuscript](jama-manuscript) | `american-medical-association` | [JAMA Instructions for Authors](https://jamanetwork.com/journals/jama/pages/instructions-for-authors/) |
| [JMIS Manuscript](jmis-submission) | `journal-of-management-information-systems` | [JMIS Manuscript official guidance](https://www.jmis-web.org/info-for-contributors) |
| [Journal of Finance Submission](journal-of-finance-submission) | `journal-of-finance` | [Journal of Finance Submission — official author instructions](https://afajof.org/submissions/) |
| [Journal of Machine Learning Research Article](jmlr) | `apa` | [JMLR Formatting Instructions](https://jmlr.org/format/format.html) |
| [Journal of Statistical Software Article](journal-statistical-software) | `chicago-author-date` | [Journal of Statistical Software Article — official author instructions](https://www.jstatsoft.org/style) |
| [LIPIcs Article](lipics-article) | `acm-sig-proceedings` | [LIPIcs Article official guidance](https://submission.dagstuhl.de/styles/instructions/lipics) |
| [MICCAI LNCS Conference Manuscript](miccai-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [Official 2026 submission guidelines and LNCS template](https://www.miccai2026.org/en/PAPER-SUBMISSION-GUIDELINES.html) |
| [MICRO Review Manuscript](micro-conference) | `association-for-computing-machinery` | [MICRO 2026 official formatting table](https://microarch.org/micro59/submit/guidelines.php) |
| [Nature Communications Submission Manuscript](nature-communications-submission) | `nature` | [Nature Communications submission guidelines](https://www.nature.com/ncomms/submit/how-to-submit) |
| [Nature Submission Manuscript](nature-submission) | `nature` | [Nature formatting guide](https://www.nature.com/nature/for-authors/formatting-guide) |
| [NDSS Symposium Manuscript](ndss-conference) | `ieee` | [NDSS 2026 official paper formatting instructions](https://www.ndss-symposium.org/ndss2026/submissions/templates/) |
| [NEJM Research Submission Manuscript](nejm-submission) | `the-new-england-journal-of-medicine` | [New England Journal of Medicine: New Manuscripts](https://www.nejm.org/author-center/new-manuscripts) |
| [Nucleic Acids Research Submission](nucleic-acids-research-submission) | `nucleic-acids-research` | [Nucleic Acids Research Submission — official author instructions](https://academic.oup.com/NAR/pages/author-guidelines) |
| [Optica Publishing Group Universal Manuscript](optica-universal) | `the-optical-society` | [Optica Publishing Group Style Guide and Universal Template](https://opg.optica.org/content/author/portal/item/style-optica-styleguide/) |
| [Peer Community In Preprint](peer-community-preprint) | `apa` | [Peer Community In Preprint official guidance](https://peercommunityin.org/faq/) |
| [PNAS Research Article](pnas-research) | `pnas` | [PNAS guidelines and official 2025 research template](https://www.pnas.org/author-center/submitting-your-manuscript) |
| [Psychometrika Review Manuscript](psychometrika-review) | `apa` | [Psychometrika Review Manuscript — official author instructions](https://www.cambridge.org/core/journals/psychometrika/information/author-instructions/preparing-your-materials) |
| [PVLDB / VLDB Manuscript](pvldb-manuscript) | `association-for-computing-machinery` | [VLDB 2026 Formatting Guidelines and official PVLDB style](https://www.vldb.org/2026/formatting-guidelines.html) |
| [RLC and RLJ Paper with Contribution Cover](rlj-rlc-submission) | `apa` | [RLC and RLJ Paper with Contribution Cover official guidance](https://rl-conference.cc/2026/submissionInstructions.html) |
| [Robotics: Science and Systems Manuscript](rss-conference) | `association-for-computing-machinery` | [RSS 2026 Call for Papers and official paper template](https://roboticsconference.org/2026/information/cfp/) |
| [SAGE Journals (Afour / Harvard)](sage-afour-harvard) | `sage-harvard` | [SAGE manuscript guidelines and sagej Afour template](https://www.sagepub.com/journals/information-for-authors/preparing-your-manuscript) |
| [Science Advances Submission Manuscript](science-advances-submission) | `science` | [Science Advances author instructions and July 2026 Word template](https://www.science.org/content/page/science-advances-information-authors) |
| [Science Submission Manuscript](science-submission) | `science` | [Science initial manuscript instructions and December 2025 Word template](https://www.science.org/content/page/instructions-preparing-initial-manuscript) |
| [SIAM Standard Journal Review Manuscript](siam-standard-review) | `american-mathematical-society-numeric` | [SIAM standard journal macros (siamart251216)](https://epubs.siam.org/journal-authors) |
| [SIGCOMM and MobiCom 10pt Paper](acm-sigconf-10pt) | `association-for-computing-machinery` | [SIGCOMM 2026 Submission Instructions](https://conferences.sigcomm.org/sigcomm/2026/submission/) |
| [SOSP / EuroSys SIGPLAN Manuscript](acm-sigplan-systems) | `association-for-computing-machinery` | [EuroSys 2026 and SOSP 2026 formatting requirements](https://2026.eurosys.org/cfp.html) |
| [SPIE Journal Manuscript](spie-journal-manuscript) | `spie-journals` | [SPIE official journal manuscript template](https://www.overleaf.com/latex/templates/spie-journal-papers-sample-manuscript-showing-style-and-formatting-specifications/vdydzwfvfvqg) |
| [SSRN, arXiv and bioRxiv Preprint](research-preprint) | `apa` | [SSRN, arXiv and bioRxiv Preprint official guidance](https://info.arxiv.org/help/submit_pdf.html) |
| [Transactions on Machine Learning Research Manuscript](tmlr) | `apa` | [TMLR Author Guide and official style file](https://www.jmlr.org/tmlr/author-guide.html) |
| [UAI 2026 Proceedings](uai-2026) | `apa` | [UAI 2026 Proceedings official guidance](https://www.auai.org/uai2026/submission_instructions) |
| [USENIX Security / OSDI / ATC Manuscript](usenix-conference) | `ieee` | [USENIX OSDI 2026 and common USENIX paper requirements](https://www.usenix.org/conference/osdi26/requirements-authors) |
| [World Scientific — Surface Review and Letters](world-scientific-srl) | `nature` | [World Scientific — Surface Review and Letters — official author instructions](https://worldscientific.com/sda/1037/ws-srl.pdf) |

## Template structure

Each template is a folder named after its `id`, using lowercase letters, digits, `.`, `_` and `-`:

```
example-paper/
├── manifest.json   name, description, category, default citation style, settings fields
├── template.typ    Typst module defining oni-template(meta: (:), slots: (:))
├── packages/       optional, Typst packages bundled with the template
└── LICENSE         optional; the repository's MIT license applies otherwise
```

### template.typ

OniScholar splits a manuscript into several blocks (slots) and hands them to the template, which decides where each block goes on the page. Below is a minimal template that works as is:

```typst
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  set page(paper: "a4", margin: 2.5cm, numbering: "1")
  set text(font: if meta.is_cjk { zh-serif } else { latin-serif }, lang: meta.lang_code)
  align(center, text(size: 18pt, meta.title))
  if "abstract" in slots { par[*Abstract.* #slots.abstract] }
  slots.body
  if slots.at("bibliography", default: none) != none {
    heading(numbering: none, [References])
    render-bib(slots.bibliography)
  }
}
```

**slots**: Content an author wraps in `::: abstract` through `:::` is passed to the template as the block of the same name.

| Slot | Content |
|---|---|
| `body` | Body text |
| `bibliography` | References, typeset with `render-bib` |
| `abstract`, `abstract-en` | Chinese and English abstracts |
| `acknowledgements`, `appendix`, `declaration` | Acknowledgements, appendix, declaration |
| `biography`, `publications` | Author biography, publications |
| `symbols`, `highlights` | List of symbols, research highlights |

For special sections a school requires, define a custom block with `::: slot:name`. Which blocks a blind review hides is set by `review` in `manifest.json`.

**meta**: the settings from the YAML at the top of the manuscript, plus these fields:

| Field | Content |
|---|---|
| `title` | Title |
| `authors` | Author list; each author has `name` and `affiliation` |
| `keywords_list`, `keywords_en_list` | Chinese and English keyword lists |
| `lang`, `lang_code`, `is_cjk` | Manuscript language |
| `is_blind` | Whether this is a blind review; author details are already removed from `meta` |

Fields declared in `params` in `manifest.json` also appear in `meta`, with their default values when left blank.

**Standard library**: `/__oni__/prelude.typ` provides the academic default style `oni-academic-defaults`, the font fallback lists `zh-serif`, `zh-sans`, `zh-kai`, `latin-serif` and `latin-sans`, figures and subfigures `oni-figure` and `oni-subfigures`, theorem-style environments `oni-env`, chapter numbering `oni-chapter-numbering`, and `oni-embed-pdf-pages` for embedding PDF pages such as a university-supplied cover; `/__oni__/bib.typ` provides the bibliography renderer `render-bib`.

**Typst packages**: templates can import `@preview` packages from [Typst Universe](https://typst.app/universe). Place a package in `packages/preview/<name>/<version>/` so the template still compiles offline.

### manifest.json

| Field | Meaning |
|---|---|
| `id` | Required. Same as the folder name; starts with a lowercase letter or digit |
| `name`, `description` | `{ "zh": "...", "en": "..." }`; `name.en` is required |
| `class` | Required. Layout type: `article` or `thesis` |
| `category` | Where it is listed: `thesis`, `journal`, `coursework`, `report` or `general` |
| `citationStyle` | CSL id of the default citation style, e.g. `ieee`, `gb-t-7714-2025-numeric`; leave blank to follow the manuscript settings |
| `lang` | Default language of the template, e.g. `zh-CN`, `en-US` |
| `version`, `updatedAt` | Template version and update date |
| `reference` | The formatting guide it follows: `{ "label": "...", "url": "..." }` |
| `params` | Settings fields the template reads; OniScholar shows them as a form in the manuscript settings |
| `slotOrder` | The order of blocks in the finished paper; must include `body`. Footnotes and the like are numbered in this order |
| `review` | What a blind review hides: `privateFields` lists `meta` fields, `privateSlots` lists blocks. Authors, affiliations, emails and similar fields are always hidden |

Each `params` entry has a `type` (`string`, `boolean` or `number`), a `label` and an optional `default`. When `options` and `optionLabels` are provided, it appears as a dropdown; fields marked `"setup": true` ask the author to fill them in when a new manuscript is created. For `slotOrder` and `review`, see [`ieee-trans/manifest.json`](ieee-trans/manifest.json); for thesis cover fields, see [`thesis-zh-gb/manifest.json`](thesis-zh-gb/manifest.json).

The smallest manifest that loads:

```json
{
  "id": "example-paper",
  "name": { "zh": "示例论文", "en": "Example paper" },
  "class": "article",
  "category": "general"
}
```

## Preview and debug

Put the template folder in the `Templates` folder of your library, then open a manuscript in OniScholar and pick this template. The preview on the right refreshes automatically after you pause typing, and layout problems are listed one by one in the preview's **Issues** tab; click one to jump to it. You can also have Codex or Claude Code edit the template files directly; the change shows in the next preview.

## Contribute a template

University thesis templates are the most needed.

1. Fork this repository, create a folder, and add `manifest.json` and `template.typ`.
2. Name the formatting guide and its year in `reference`, such as the writing guidelines published by the graduate school.
3. Typeset a sample manuscript in OniScholar and check that the cover, contents, headers, footers and references follow the guide.
4. Open a pull request with a screenshot of the typeset PDF.
5. Once merged, register it in [`community-templates.json`](https://github.com/onischolar/onischolar/blob/main/community-templates.json) in [onischolar/onischolar](https://github.com/onischolar/onischolar), and it will appear in the community directory.

Questions, or want to take on a school's template? Join the conversation in [Discussions](https://github.com/onischolar/onischolar/discussions).

Licensed under MIT unless a template folder says otherwise.
