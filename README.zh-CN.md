<div align="center">

<img src="assets/icon.png" width="96" alt="OniScholar">

# OniScholar 排版模板

**学位论文、期刊投稿与课程论文模板**

[**下载 OniScholar**](https://onischolar.com/zh/desktop) · [贡献模板](#贡献模板) · [交流讨论](https://github.com/onischolar/onischolar/discussions)

[English](README.md) · **简体中文** · [繁體中文](README.zh-Hant.md)

<br>

<img src="assets/showcase.png" alt="中文学位论文、IEEE 汇刊与 NeurIPS 审稿稿的排版效果" width="100%">

</div>

<br>

在 OniScholar 中用 Markdown 写作，选一个模板即可导出排版好的 PDF。这里收集学位论文、期刊投稿与课程论文模板，使用 [Typst](https://typst.app) 编写。上图依次为中文学位论文的封面与正文、IEEE 汇刊双栏排版、NeurIPS 带行号的匿名审稿稿。

## 模板

| 模板 | 类别 | 默认引文样式 | 依据 |
|---|---|---|---|
| [中文学位论文（GB 风格）](thesis-zh-gb) | 学位论文 | GB/T 7714—2025 顺序编码制 | 学位论文通用版式 |
| [IEEE 汇刊](ieee-trans) | 期刊 | IEEE | IEEE Author Center |
| [NeurIPS 会议论文](neurips-review) | 会议 | APA | NeurIPS |
| [文章](article) | 通用 | 跟随文稿设置 | — |
| [APA 7 学生论文](apa-7-student-2026) | 课程论文 | APA | APA Student Paper Setup Guide |
| [MLA 9 研究论文](mla-9-paper-2026) | 课程论文 | MLA | MLA Style Center |

这六款已内置在 OniScholar 中，在文稿设置里直接选择即可。在文稿设置中打开「匿名评审」，排出的稿件会按模板的规定隐去作者、单位、致谢等信息，方便直接投稿送审。

## 使用社区模板

1. 下载模板目录。
2. 放进文献库文件夹里的 `Templates` 文件夹。文献库默认在 `~/Documents/OniScholar`，位置见 **设置 → 存储**。
3. 在文稿设置里选择新模板。

与内置模板同名时，你放入的版本优先。

### 社区模板

共 82 套期刊与会议模板，按上面的步骤放入即可使用。

| 模板 | 默认引文样式 | 依据 |
|---|---|---|
| [3DV 计算机视觉会议论文](3dv-conference) | `ieee` | [3DV Conference Paper official guidance](https://3dvconf.github.io/2026/author-guidelines/) |
| [ACL／COLING／NAACL／EACL／ARR 论文](acl-proceedings) | `association-for-computational-linguistics` | [ACL, COLING, NAACL, EACL and ARR Paper official guidance](https://acl-org.github.io/ACLPUB/formatting.html) |
| [ACM CHI 单栏审稿稿](acm-manuscript) | `association-for-computing-machinery` | [CHI 2026 Publication Formats](https://chi2026.acm.org/chi-publication-formats/) |
| [ACM PACM 单栏论文](acm-pacm-small) | `association-for-computing-machinery` | [PLDI 2026 and PACM acmsmall submission format](https://pldi26.sigplan.org/track/pldi-2026-papers) |
| [ACM sigconf 双栏会议论文](acm-sigconf) | `association-for-computing-machinery` | [KDD 2026 submission guidelines and ACM acmart sigconf](https://kdd2026.kdd.org/research-track-call-for-papers/) |
| [ACS Nano / JACS 投稿稿](acs-nano-jacs-submission) | `american-chemical-society` | [ACS Nano / JACS Submission — official author instructions](https://researcher-resources.acs.org/publish/author_guidelines?coden=jacsat) |
| [Advanced Materials 初投稿](advanced-materials-submission) | `advanced-materials` | [Advanced Materials Initial Submission — official author instructions](https://advanced.onlinelibrary.wiley.com/hub/journal/15214095/author-guidelines?tabActivePane=DataReportingChecklists) |
| [AGU 期刊投稿稿](agu-journal-manuscript) | `american-geophysical-union` | [AGU Text and Graphics Requirements and official AGUTeX template](https://www.agu.org/publications/authors/journals/text-graphics-requirements) |
| [AIAA 技术会议论文](aiaa-conference) | `american-institute-of-aeronautics-and-astronautics` | [AIAA Technical Conference Paper — official author instructions](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-conferences/rsssbwthkptn) |
| [AIAA 技术期刊投稿稿](aiaa-journal-submission) | `american-institute-of-aeronautics-and-astronautics` | [AIAA Technical Journals Submission — official author instructions](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-journals/mqqbqqvyhtwm) |
| [AIP 期刊 REVTeX 双栏稿](aip-revtex-reprint) | `american-institute-of-physics` | [AIP Author Instructions and REVTeX 4.2](https://pubs.aip.org/pages/author-instructions/) |
| [AISTATS 2026 会议论文](aistats-2026) | `apa` | [AISTATS 2026 Proceedings official guidance](https://virtual.aistats.org/Conferences/2026/CallForPapers) |
| [American Economic Review 投稿稿](american-economic-review-submission) | `chicago-author-date` | [American Economic Review Submission — official author instructions](https://www.aeaweb.org/journals/aer/submissions) |
| [AMS 气象期刊投稿稿](ams-meteorology-manuscript) | `american-meteorological-society` | [AMS Formatting and Manuscript Components](https://www.ametsoc.org/ams/publications/author-information/formatting-and-manuscript-components/) |
| [AMS 数学期刊 amsart 稿](ams-mathematics) | `american-mathematical-society-numeric` | [AMS-maintained amscls distribution](https://www.ctan.org/tex-archive/macros/latex/required/amscls) |
| [ASCE 期刊投稿稿](asce-journal-manuscript) | `american-society-of-civil-engineers` | [ASCE and Overleaf official Journal manuscript template](https://www.overleaf.com/latex/templates/template-for-preparing-your-submission-to-the-american-society-of-civil-engineers-asce/pbwcqsvndpty) |
| [ASME 期刊初投稿](asme-journal-manuscript) | `american-society-of-mechanical-engineers` | [ASME Preparing the Initial Digital File](https://www.asme.org/publications-submissions/journals/information-for-authors/to-use-the-submission-tool/preparing-the-initial-digital-file) |
| [Bioinformatics 双栏论文](bioinformatics-oup) | `oxford-journals-scimed-author-date` | [Bioinformatics Two-column Article — official author instructions](https://academic.oup.com/bioinformatics/pages/author-guidelines) |
| [BMC 研究论文投稿稿](bmc-research-manuscript) | `biomed-central` | [BMC Medicine submission guidelines](https://link.springer.com/journal/12916/submission-guidelines) |
| [BMVC 2026 会议论文](bmvc-2026) | `acm-sig-proceedings` | [BMVC 2026 Conference Paper official guidance](https://bmvc2026.bmva.org/authors/author-guidelines/) |
| [Cambridge Prisms（Large1 投稿稿）](cambridge-prisms-large1) | `cambridge-university-press-author-date-cambridge-a` | [Cambridge University Press official Large1 template](https://www.overleaf.com/latex/templates/cambridge-large1-template/hpnrhrcysgvj) |
| [CogSci 认知科学会议论文](cogsci-conference) | `apa` | [CogSci Conference Paper official guidance](https://cognitivesciencesociety.org/submissions/) |
| [COLT 2026 会议论文](colt-2026) | `apa` | [COLT 2026 Proceedings official guidance](https://www.learningtheory.org/colt2026/cfp.html) |
| [Copernicus / EGU 期刊投稿稿](copernicus-manuscript) | `copernicus-publications` | [Copernicus manuscript class and LaTeX Package 7.16](https://publications.copernicus.org/for_authors/manuscript_preparation.html) |
| [CoRL 2026 会议论文](corl-2026) | `ieee` | [CoRL 2026 Proceedings official guidance](https://www.corl.org/contributions/instruction-for-authors) |
| [DAC ACM 双栏会议论文](acm-sigconf-dac) | `association-for-computing-machinery` | [DAC 2026 research manuscript submission rules](https://dac.com/2026/research-manuscript-submissions) |
| [De Gruyter 医学研究论文](degruyter-medical-original) | `nlm-citation-sequence` | [De Gruyter Medical Original Article — official author instructions](https://www.degruyterbrill.com/publishing/for-authors/journal-authors/prepare-your-journal-submission) |
| [ECCV LNCS 会议论文](eccv-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [Official 2026 submission guidelines and LNCS template](https://eccv.eventhosts.cc/Conferences/2026/SubmissionPolicies) |
| [Econometrica 投稿稿](econometrica-submission) | `econometrica` | [Econometrica Submission — official author instructions](https://www.econometricsociety.org/publications/econometrica/information-authors/instructions-submission-manuscripts) |
| [eLife 投稿稿](elife-submission) | `elife` | [eLife Submission Manuscript — official author instructions](https://www.overleaf.com/latex/templates/elife-latex-template/csqxykvsnyxm) |
| [Emerald Harvard 投稿稿](emerald-harvard-submission) | `emerald-harvard` | [Emerald Harvard Submission — official author instructions](https://www.emerald.com/journals/author-guidance/1627/Emerald-Publishing-Author-Guidelines) |
| [Hindawi / Wiley 开放获取初投稿](hindawi-wiley-submission) | `ieee` | [Hindawi / Wiley Open Access Submission — official author instructions](https://onlinelibrary.wiley.com/page/journal/6302/homepage/author-guidelines) |
| [HPCA 双栏审稿论文](hpca-conference) | `ieee` | [HPCA 2026 official submission sample and formatting table](https://hpca-conf.org/2026/wp-content/uploads/2025/07/sample_paper.pdf) |
| [ICASSP 信号处理会议论文](icassp-conference) | `ieee` | [ICASSP Conference Paper official guidance](https://www.cmsworkshops.com/ICASSP2026/papers/paper_kit.php) |
| [ICRA / IROS 机器人会议论文](ieee-robotics-conference) | `ieee` | [IEEE RAS PaperCept page and font settings](https://ras.papercept.net/conferences/support/page.php) |
| [IEEE S&P 计算机学会会议论文](ieee-compsoc-conference) | `ieee` | [IEEE S&P 2026 conference,compsoc requirements](https://www.ieee-security.org/TC/SP2026/cfpapers.html) |
| [IEEE Signal Processing Letters 投稿稿](ieee-signal-processing-letters) | `ieee` | [IEEE Signal Processing Letters Submission — official author instructions](https://signalprocessingsociety.org/publications-resources/ieee-signal-processing-letters/information-authors-spl) |
| [IEEE 单栏投稿稿](ieee-draftclsnofoot) | `ieee` | [IEEEtran draftclsnofoot, onecolumn, 12pt](https://journals.ieeeauthorcenter.ieee.org/create-your-ieee-journal-article/authoring-tools-and-templates/tools-for-ieee-authors/ieee-article-templates/) |
| [IEEE Transactions 双栏论文](ieee-transactions) | `ieee` | [IEEE Article Templates and IEEEtran](https://journals.ieeeauthorcenter.ieee.org/create-your-ieee-journal-article/authoring-tools-and-templates/tools-for-ieee-authors/ieee-article-templates/) |
| [IEEE 标准双栏会议论文](ieee-conference) | `ieee` | [ICDE 2026 and ISCA 2026 IEEE formatting requirements](https://icde2026.github.io/submission-guidelines.html) |
| [IEEE VGTC / TVCG 专刊论文](ieee-vgtc-tvcg) | `ieee` | [VGTC TVCG Journal Track Guidelines (June 2026)](https://tc.computer.org/vgtc/publications/journal/) |
| [IET 期刊初投稿](iet-free-format) | `the-institution-of-engineering-and-technology` | [IET Journals Initial Submission — official author instructions](https://ietresearch.onlinelibrary.wiley.com/hub/journal/20474962/homepage/author-guidelines) |
| [IFAC 会议与 IFAC-PapersOnLine](ifac-conference) | `elsevier-harvard` | [IFAC Conference and IFAC-PapersOnLine official guidance](https://ifac-control.org/conferences/author-guide/) |
| [IJIMAI 期刊论文](ijimai-article) | `ieee` | [IJIMAI Journal Article official guidance](https://drupal.ijimai.org/journal/author-guidelines) |
| [IMS Annals 数学统计期刊稿](ims-annals) | `institute-of-mathematical-statistics` | [IMS/VTeX official imsart author support](https://vtex-soft.github.io/texsupport.ims-aop/) |
| [INFORMS / Management Science 审稿稿](informs-review) | `institute-for-operations-research-and-the-management-sciences` | [Management Science submission guidelines and INFORMS mnsc template](https://pubsonline.informs.org/page/mnsc/submission-guidelines) |
| [Interspeech 2026 会议论文](interspeech-2026) | `ieee` | [Interspeech 2026 Conference Paper official guidance](https://interspeech2026.org/pages/author-resources/paper-kit) |
| [JACoW 加速器会议](jacow-conference) | `ieee` | [JACoW Accelerator Conference official guidance](https://www.jacow.org/Authors/Templates) |
| [JAIR 现行期刊稿](jair-current) | `apa` | [JAIR official 2025-onward formatting instructions](https://www.jair.org/index.php/jair/formatting) |
| [JAIS 双盲审稿论文](jais-submission) | `apa` | [JAIS Manuscript official guidance](https://aisel.aisnet.org/jais/JAIS_Style.pdf) |
| [JAMA 研究论文投稿稿](jama-manuscript) | `american-medical-association` | [JAMA Instructions for Authors](https://jamanetwork.com/journals/jama/pages/instructions-for-authors/) |
| [JMIS 双盲审稿论文](jmis-submission) | `journal-of-management-information-systems` | [JMIS Manuscript official guidance](https://www.jmis-web.org/info-for-contributors) |
| [Journal of Finance 投稿稿](journal-of-finance-submission) | `journal-of-finance` | [Journal of Finance Submission — official author instructions](https://afajof.org/submissions/) |
| [JMLR 期刊论文](jmlr) | `apa` | [JMLR Formatting Instructions](https://jmlr.org/format/format.html) |
| [Journal of Statistical Software 论文](journal-statistical-software) | `chicago-author-date` | [Journal of Statistical Software Article — official author instructions](https://www.jstatsoft.org/style) |
| [LIPIcs 论文](lipics-article) | `acm-sig-proceedings` | [LIPIcs Article official guidance](https://submission.dagstuhl.de/styles/instructions/lipics) |
| [MICCAI LNCS 会议论文](miccai-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [Official 2026 submission guidelines and LNCS template](https://www.miccai2026.org/en/PAPER-SUBMISSION-GUIDELINES.html) |
| [MICRO 双栏审稿论文](micro-conference) | `association-for-computing-machinery` | [MICRO 2026 official formatting table](https://microarch.org/micro59/submit/guidelines.php) |
| [Nature Communications 投稿稿](nature-communications-submission) | `nature` | [Nature Communications submission guidelines](https://www.nature.com/ncomms/submit/how-to-submit) |
| [Nature 正刊投稿稿](nature-submission) | `nature` | [Nature formatting guide](https://www.nature.com/nature/for-authors/formatting-guide) |
| [NDSS 双栏论文](ndss-conference) | `ieee` | [NDSS 2026 official paper formatting instructions](https://www.ndss-symposium.org/ndss2026/submissions/templates/) |
| [NEJM 研究论文投稿稿](nejm-submission) | `the-new-england-journal-of-medicine` | [New England Journal of Medicine: New Manuscripts](https://www.nejm.org/author-center/new-manuscripts) |
| [Nucleic Acids Research 投稿稿](nucleic-acids-research-submission) | `nucleic-acids-research` | [Nucleic Acids Research Submission — official author instructions](https://academic.oup.com/NAR/pages/author-guidelines) |
| [Optica 期刊通用稿](optica-universal) | `the-optical-society` | [Optica Publishing Group Style Guide and Universal Template](https://opg.optica.org/content/author/portal/item/style-optica-styleguide/) |
| [Peer Community In 预印本](peer-community-preprint) | `apa` | [Peer Community In Preprint official guidance](https://peercommunityin.org/faq/) |
| [PNAS 研究论文](pnas-research) | `pnas` | [PNAS guidelines and official 2025 research template](https://www.pnas.org/author-center/submitting-your-manuscript) |
| [Psychometrika 审稿稿](psychometrika-review) | `apa` | [Psychometrika Review Manuscript — official author instructions](https://www.cambridge.org/core/journals/psychometrika/information/author-instructions/preparing-your-materials) |
| [PVLDB / VLDB 双栏论文](pvldb-manuscript) | `association-for-computing-machinery` | [VLDB 2026 Formatting Guidelines and official PVLDB style](https://www.vldb.org/2026/formatting-guidelines.html) |
| [RLC／RLJ 论文及贡献封面](rlj-rlc-submission) | `apa` | [RLC and RLJ Paper with Contribution Cover official guidance](https://rl-conference.cc/2026/submissionInstructions.html) |
| [RSS 机器人会议论文](rss-conference) | `association-for-computing-machinery` | [RSS 2026 Call for Papers and official paper template](https://roboticsconference.org/2026/information/cfp/) |
| [SAGE 期刊（Afour / Harvard）](sage-afour-harvard) | `sage-harvard` | [SAGE manuscript guidelines and sagej Afour template](https://www.sagepub.com/journals/information-for-authors/preparing-your-manuscript) |
| [Science Advances 投稿稿](science-advances-submission) | `science` | [Science Advances author instructions and July 2026 Word template](https://www.science.org/content/page/science-advances-information-authors) |
| [Science 投稿稿](science-submission) | `science` | [Science initial manuscript instructions and December 2025 Word template](https://www.science.org/content/page/instructions-preparing-initial-manuscript) |
| [SIAM 标准期刊审稿稿](siam-standard-review) | `american-mathematical-society-numeric` | [SIAM standard journal macros (siamart251216)](https://epubs.siam.org/journal-authors) |
| [SIGCOMM／MobiCom 10pt 论文](acm-sigconf-10pt) | `association-for-computing-machinery` | [SIGCOMM 2026 Submission Instructions](https://conferences.sigcomm.org/sigcomm/2026/submission/) |
| [SOSP / EuroSys 双栏论文](acm-sigplan-systems) | `association-for-computing-machinery` | [EuroSys 2026 and SOSP 2026 formatting requirements](https://2026.eurosys.org/cfp.html) |
| [SPIE 期刊投稿稿](spie-journal-manuscript) | `spie-journals` | [SPIE official journal manuscript template](https://www.overleaf.com/latex/templates/spie-journal-papers-sample-manuscript-showing-style-and-formatting-specifications/vdydzwfvfvqg) |
| [SSRN、arXiv 与 bioRxiv 预印本](research-preprint) | `apa` | [SSRN, arXiv and bioRxiv Preprint official guidance](https://info.arxiv.org/help/submit_pdf.html) |
| [TMLR 双匿名审稿论文](tmlr) | `apa` | [TMLR Author Guide and official style file](https://www.jmlr.org/tmlr/author-guide.html) |
| [UAI 2026 会议论文](uai-2026) | `apa` | [UAI 2026 Proceedings official guidance](https://www.auai.org/uai2026/submission_instructions) |
| [USENIX Security / OSDI / ATC 论文](usenix-conference) | `ieee` | [USENIX OSDI 2026 and common USENIX paper requirements](https://www.usenix.org/conference/osdi26/requirements-authors) |
| [World Scientific：Surface Review and Letters](world-scientific-srl) | `nature` | [World Scientific — Surface Review and Letters — official author instructions](https://worldscientific.com/sda/1037/ws-srl.pdf) |

## 模板结构

每个模板是一个目录，目录名即模板 `id`，使用小写字母、数字、`.`、`_`、`-`：

```
example-paper/
├── manifest.json   名称、说明、分类、默认引文样式、文稿设置字段
├── template.typ    Typst 模块，定义 oni-template(meta: (:), slots: (:))
├── packages/       可选，随模板附带的 Typst 包
└── LICENSE         可选，不提供时沿用本仓库的 MIT 许可证
```

### template.typ

OniScholar 把文稿拆成几块（slots）交给模板，模板决定每一块放在页面的什么位置。下面是一个能直接使用的最小模板：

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

**slots**：作者在文稿里用 `::: abstract` 到 `:::` 包起来的内容，会作为同名的块交给模板。

| 块 | 内容 |
|---|---|
| `body` | 正文 |
| `bibliography` | 参考文献，用 `render-bib` 排版 |
| `abstract`、`abstract-en` | 中文与英文摘要 |
| `acknowledgements`、`appendix`、`declaration` | 致谢、附录、声明 |
| `biography`、`publications` | 作者简介、发表成果 |
| `symbols`、`highlights` | 符号表、研究要点 |

学校有特殊部分时，用 `::: slot:名称` 自定义一个块。匿名评审时要隐去哪些块，由 `manifest.json` 的 `review` 决定。

**meta**：文稿开头 YAML 设置的内容，另外整理好了这些字段：

| 字段 | 内容 |
|---|---|
| `title` | 题目 |
| `authors` | 作者列表，每位作者含 `name` 与 `affiliation` |
| `keywords_list`、`keywords_en_list` | 中英文关键词列表 |
| `lang`、`lang_code`、`is_cjk` | 文稿语言 |
| `is_blind` | 是否为匿名评审稿，此时作者等信息已从 `meta` 中隐去 |

`manifest.json` 里 `params` 声明的字段也会出现在 `meta` 中，未填写时取默认值。

**标准库**：`/__oni__/prelude.typ` 提供学术排版默认样式 `oni-academic-defaults`、字体回退列表 `zh-serif`、`zh-sans`、`zh-kai`、`latin-serif`、`latin-sans`，图表与子图 `oni-figure`、`oni-subfigures`，定理等学术环境 `oni-env`，章节编号 `oni-chapter-numbering`，以及嵌入 PDF 页面（例如学校提供的封面）的 `oni-embed-pdf-pages`；`/__oni__/bib.typ` 提供参考文献排版 `render-bib`。

**Typst 包**：模板可以引用 [Typst Universe](https://typst.app/universe) 的 `@preview` 包。把包放进 `packages/preview/<名称>/<版本>/`，模板在离线时也能排版。

### manifest.json

| 字段 | 说明 |
|---|---|
| `id` | 必填。与目录名一致，以小写字母或数字开头 |
| `name`、`description` | `{ "zh": "...", "en": "..." }`，其中 `name.en` 必填 |
| `class` | 必填。版式类型：`article`（文章）或 `thesis`（学位论文） |
| `category` | 所属分类：`thesis`、`journal`、`coursework`、`report`、`general` |
| `citationStyle` | 默认引文样式的 CSL 编号，例如 `ieee`、`gb-t-7714-2025-numeric`；留空时跟随文稿设置 |
| `lang` | 模板的默认语言，例如 `zh-CN`、`en-US` |
| `version`、`updatedAt` | 模板版本与更新日期 |
| `reference` | 依据的格式规范：`{ "label": "...", "url": "..." }` |
| `params` | 模板读取的设置字段，OniScholar 据此在文稿设置中显示表单 |
| `slotOrder` | 各块在成稿中的先后顺序，必须包含 `body`；脚注等按这个顺序编号 |
| `review` | 匿名评审时隐去的内容：`privateFields` 列出 `meta` 字段，`privateSlots` 列出块。作者、单位、邮箱等常见字段始终会隐去 |

`params` 的每一项包含 `type`（`string`、`boolean` 或 `number`）、`label` 和可选的 `default`。提供 `options` 与 `optionLabels` 时显示为下拉选择，`"setup": true` 的字段会在新建文稿时请作者填写。`slotOrder` 与 `review` 的写法见 [`ieee-trans/manifest.json`](ieee-trans/manifest.json)，学位论文封面字段见 [`thesis-zh-gb/manifest.json`](thesis-zh-gb/manifest.json)。

能直接加载的最小 manifest：

```json
{
  "id": "example-paper",
  "name": { "zh": "示例论文", "en": "Example paper" },
  "class": "article",
  "category": "general"
}
```

## 预览与调试

把模板目录放进文献库的 `Templates` 文件夹，在 OniScholar 中打开一篇文稿并选择这个模板。右侧预览会在停笔后自动刷新，排版问题逐条列在预览的**问题**标签页，点击即可定位。也可以让 Codex、Claude Code 直接修改模板文件，下一次预览立即生效。

## 贡献模板

最需要的是**各高校的学位论文模板**。

1. Fork 本仓库，新建目录，放入 `manifest.json` 和 `template.typ`。
2. 在 `reference` 中写明依据的格式规范及年份，例如学校研究生院发布的撰写规范。
3. 在 OniScholar 中用一篇示例文稿排版，确认封面、目录、页眉页脚和参考文献都符合规范。
4. 提交 Pull Request，附上排版后的 PDF 截图。
5. 合并后，到 [onischolar/onischolar](https://github.com/onischolar/onischolar) 的 [`community-templates.json`](https://github.com/onischolar/onischolar/blob/main/community-templates.json) 登记，模板即出现在社区目录中。

有问题或想认领某所学校的模板，欢迎到 [Discussions](https://github.com/onischolar/onischolar/discussions) 交流。

模板默认采用 MIT 许可证，模板目录另有说明的除外。
