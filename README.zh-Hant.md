<div align="center">

<img src="assets/icon.png" width="96" alt="OniScholar">

# OniScholar 排版範本

**學位論文、期刊投稿與課程論文範本**

[**下載 OniScholar**](https://onischolar.com/zh-hant/desktop) · [貢獻範本](#貢獻範本) · [交流討論](https://github.com/onischolar/onischolar/discussions)

[English](README.md) · [简体中文](README.zh-CN.md) · **繁體中文**

<br>

<img src="assets/showcase.png" alt="中文學位論文、IEEE 彙刊與 NeurIPS 審稿稿的排版效果" width="100%">

</div>

<br>

在 OniScholar 中用 Markdown 寫作，選一個範本即可匯出排版好的 PDF。這裡收集學位論文、期刊投稿與課程論文範本，使用 [Typst](https://typst.app) 編寫。上圖依序為中文學位論文的封面與正文、IEEE 彙刊雙欄排版、NeurIPS 附行號的匿名審稿稿。

## 範本

| 範本 | 類別 | 預設引文樣式 | 依據 |
|---|---|---|---|
| [中文學位論文（GB 風格）](thesis-zh-gb) | 學位論文 | GB/T 7714—2025 順序編碼制 | 學位論文通用版式 |
| [IEEE 彙刊](ieee-trans) | 期刊 | IEEE | IEEE Author Center |
| [NeurIPS 會議論文](neurips-review) | 會議 | APA | NeurIPS |
| [文章](article) | 通用 | 跟隨文稿設定 | — |
| [APA 7 學生論文](apa-7-student-2026) | 課程論文 | APA | APA Student Paper Setup Guide |
| [MLA 9 研究論文](mla-9-paper-2026) | 課程論文 | MLA | MLA Style Center |

這六款已內建於 OniScholar，在文稿設定裡直接選擇即可。在文稿設定中開啟「匿名評審」，排出的稿件會依範本的規定隱去作者、單位、致謝等資訊，方便直接投稿送審。

## 使用社群範本

1. 下載範本目錄。
2. 放進文獻庫資料夾裡的 `Templates` 資料夾。文獻庫預設位於 `~/Documents/OniScholar`，位置見 **設定 → 儲存**。
3. 在文稿設定裡選擇新範本。

與內建範本同名時，你放入的版本優先。

### 社群範本

共 82 套期刊與會議範本，依上面的步驟放入即可使用。

| 範本 | 預設引文樣式 | 依據 |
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

## 範本結構

每個範本是一個目錄，目錄名即範本 `id`，使用小寫字母、數字、`.`、`_`、`-`：

```
example-paper/
├── manifest.json   名稱、說明、分類、預設引文樣式、文稿設定欄位
├── template.typ    Typst 模組，定義 oni-template(meta: (:), slots: (:))
├── packages/       可選，隨範本附帶的 Typst 套件
└── LICENSE         可選，不提供時沿用本儲存庫的 MIT 授權條款
```

### template.typ

OniScholar 把文稿拆成幾塊（slots）交給範本，範本決定每一塊放在頁面的什麼位置。下面是一個能直接使用的最小範本：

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

**slots**：作者在文稿裡用 `::: abstract` 到 `:::` 包起來的內容，會作為同名的區塊交給範本。

| 區塊 | 內容 |
|---|---|
| `body` | 正文 |
| `bibliography` | 參考文獻，用 `render-bib` 排版 |
| `abstract`、`abstract-en` | 中文與英文摘要 |
| `acknowledgements`、`appendix`、`declaration` | 致謝、附錄、聲明 |
| `biography`、`publications` | 作者簡介、發表成果 |
| `symbols`、`highlights` | 符號表、研究要點 |

學校有特殊部分時，用 `::: slot:名稱` 自訂一個區塊。匿名評審時要隱去哪些區塊，由 `manifest.json` 的 `review` 決定。

**meta**：文稿開頭 YAML 設定的內容，另外整理好了這些欄位：

| 欄位 | 內容 |
|---|---|
| `title` | 題目 |
| `authors` | 作者列表，每位作者含 `name` 與 `affiliation` |
| `keywords_list`、`keywords_en_list` | 中英文關鍵字列表 |
| `lang`、`lang_code`、`is_cjk` | 文稿語言 |
| `is_blind` | 是否為匿名評審稿，此時作者等資訊已從 `meta` 中隱去 |

`manifest.json` 裡 `params` 宣告的欄位也會出現在 `meta` 中，未填寫時取預設值。

**標準函式庫**：`/__oni__/prelude.typ` 提供學術排版預設樣式 `oni-academic-defaults`、字型回退清單 `zh-serif`、`zh-sans`、`zh-kai`、`latin-serif`、`latin-sans`，圖表與子圖 `oni-figure`、`oni-subfigures`，定理等學術環境 `oni-env`，章節編號 `oni-chapter-numbering`，以及嵌入 PDF 頁面（例如學校提供的封面）的 `oni-embed-pdf-pages`；`/__oni__/bib.typ` 提供參考文獻排版 `render-bib`。

**Typst 套件**：範本可以引用 [Typst Universe](https://typst.app/universe) 的 `@preview` 套件。把套件放進 `packages/preview/<名稱>/<版本>/`，範本離線時也能排版。

### manifest.json

| 欄位 | 說明 |
|---|---|
| `id` | 必填。與目錄名一致，以小寫字母或數字開頭 |
| `name`、`description` | `{ "zh": "...", "en": "..." }`，其中 `name.en` 必填 |
| `class` | 必填。版式類型：`article`（文章）或 `thesis`（學位論文） |
| `category` | 所屬分類：`thesis`、`journal`、`coursework`、`report`、`general` |
| `citationStyle` | 預設引文樣式的 CSL 編號，例如 `ieee`、`gb-t-7714-2025-numeric`；留空時跟隨文稿設定 |
| `lang` | 範本的預設語言，例如 `zh-CN`、`en-US` |
| `version`、`updatedAt` | 範本版本與更新日期 |
| `reference` | 依據的格式規範：`{ "label": "...", "url": "..." }` |
| `params` | 範本讀取的設定欄位，OniScholar 據此在文稿設定中顯示表單 |
| `slotOrder` | 各區塊在成稿中的先後順序，必須包含 `body`；註腳等依此順序編號 |
| `review` | 匿名評審時隱去的內容：`privateFields` 列出 `meta` 欄位，`privateSlots` 列出區塊。作者、單位、電子郵件等常見欄位一律會隱去 |

`params` 的每一項包含 `type`（`string`、`boolean` 或 `number`）、`label` 和可選的 `default`。提供 `options` 與 `optionLabels` 時顯示為下拉選單，`"setup": true` 的欄位會在新建文稿時請作者填寫。`slotOrder` 與 `review` 的寫法見 [`ieee-trans/manifest.json`](ieee-trans/manifest.json)，學位論文封面欄位見 [`thesis-zh-gb/manifest.json`](thesis-zh-gb/manifest.json)。

能直接載入的最小 manifest：

```json
{
  "id": "example-paper",
  "name": { "zh": "範例論文", "en": "Example paper" },
  "class": "article",
  "category": "general"
}
```

## 預覽與除錯

把範本目錄放進文獻庫的 `Templates` 資料夾，在 OniScholar 中打開一篇文稿並選擇這個範本。右側預覽會在停筆後自動更新，排版問題逐條列在預覽的 **「問題」分頁**，點擊即可定位。也可以讓 Codex、Claude Code 直接修改範本檔案，下一次預覽立即生效。

## 貢獻範本

最需要的是**各大專院校的學位論文範本**。

1. Fork 本儲存庫，新建目錄，放入 `manifest.json` 與 `template.typ`。
2. 在 `reference` 中寫明依據的格式規範及年份，例如學校研究所發布的撰寫規範。
3. 在 OniScholar 中用一篇範例文稿排版，確認封面、目錄、頁首頁尾與參考文獻都符合規範。
4. 提交 Pull Request，附上排版後的 PDF 截圖。
5. 合併後，到 [onischolar/onischolar](https://github.com/onischolar/onischolar) 的 [`community-templates.json`](https://github.com/onischolar/onischolar/blob/main/community-templates.json) 登記，範本即會出現在社群目錄中。

有問題或想認領某所學校的範本，歡迎到 [Discussions](https://github.com/onischolar/onischolar/discussions) 交流。

範本預設採用 MIT 授權條款，範本目錄另有說明者除外。
