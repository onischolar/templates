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

共 1008 套期刊、会议与学位论文模板，按上面的步骤放入即可使用。

| 模板 | 默认引文样式 | 依据 |
|---|---|---|
| [A0 竖版学术海报](academic-poster-a0-portrait) | `apa` | [University of York: Posters with a Powerful Point — Preparation](https://subjectguides.york.ac.uk/posters/preparation) |
| [AAAI-27 双栏会议论文](aaai-27) | `apa` | [AAAI-27 official author kit and submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) |
| [《会计研究》投稿稿](accounting-research-cn-submission) | Zotero 中文样式 | [中国会计学会《会计研究》投稿须知](https://www.asc.net.cn/AccountingResearch/MagazineProfile.aspx?type=tgzn) |
| [ACL ARR 会议论文](acl-arr-conference-paper) | `association-for-computational-linguistics` | [ACL Rolling Review author instructions and official ACL author kit](https://aclrollingreview.org/authors) |
| [ACM CHI 单栏投稿稿](acm-chi-manuscript) | `association-for-computing-machinery` | [ACM CHI 2027 Publication Formats](https://chi2027.acm.org/chi-publication-formats/) |
| [ACM 双栏会议论文投稿稿](acm-sigconf-submission) | `acm-sig-proceedings-long-author-list` | [ACM proceedings template and KDD 2027 research-track format](https://kdd2027.kdd.org/research-track-call-for-papers/) |
| [ACM SIGPLAN 系统会议双栏投稿稿](acm-sigplan-systems-submission) | `association-for-computing-machinery` | [SOSP official SIGPLAN 10pt format and EuroSys submission requirements](https://www.sigops.org/s/conferences/sosp/2026/cfp.html) |
| [ACS 通用 LaTeX 单栏投稿稿](acs-manuscript) | `american-chemical-society` | [ACS Publications and Joseph Wright official LaTeX submission template](https://www.overleaf.com/latex/templates/latex-template-for-american-chemical-society-acs-journal-submissions/nzngbcrcptmm) |
| [《声学学报》投稿稿](acta-acustica-cn-submission) | Zotero 中文样式 | [《声学学报》编辑部投稿指南和下载中心论文模板](https://www.jac.ac.cn/tougaozhinan) |
| [《航空学报》中文投稿稿](acta-aeronautica-et-astronautica-sinica-cn-submission) | Zotero 中文样式 | [《航空学报》官方投稿须知与2026年10月论文模板](https://hkxb.buaa.edu.cn/CN/column/column86.shtml) |
| [《作物学报》投稿](acta-agronomica-sinica-submission) | `gb-t-7714-2015-numeric` | [《作物学报》编辑部投稿指南](https://zwxb.chinacrops.org/CN/column/column7.shtml) |
| [《自动化学报》中文投稿稿](acta-automatica-sinica-cn-submission) | `ieee` | [《自动化学报》投稿须知及投稿排版建议](https://www.aas.net.cn/news/lunwenmoban.htm) |
| [《化学学报》研究论文 A4 投稿](acta-chimica-sinica-submission) | `american-chemical-society` | [《化学学报》编辑部作者指南 §3](https://sioc-journal.cn/Jwk_hxxb/CN/column/column58.shtml) |
| [《生态学报》中文论文投稿](acta-ecologica-sinica-cn-submission) | Zotero 中文样式 | [《生态学报》官方投稿规范与随附论文模板](https://www.ecologica.cn/stxb/site/menu/20080722101552001) |
| [《电子学报》录用修改稿](aes-accepted-revision) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》录用稿件修改模板（2026-06-24）](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [《电子学报》单栏匿名投稿](aes-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》官网投稿模板下载](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [《地理学报》中文论文投稿](acta-geographica-sinica-cn-submission) | Zotero 中文样式 | [《地理学报》官网模板文章与投稿须知](https://www.geog.com.cn/CN/column/column2270.shtml) |
| [《地质学报》投稿稿](acta-geologica-sinica-cn-submission) | Zotero 中文样式 | [《地质学报》编辑部投稿指南](https://www.geojournals.cn/dzxb/ch/first_menu.aspx?parent_id=2008061202354001) |
| [《园艺学报》PDF 投稿稿](acta-horticulturae-sinica-cn-pdf-submission) | Zotero 中文样式 | [《园艺学报》官方论文模板与投稿指南](https://www.ahs.ac.cn/CN/column/column184.shtml) |
| [《数学学报》中文投稿稿](acta-mathematica-sinica-cn-submission) | `elsevier-with-titles-alphabetical` | [《数学学报》中文版编辑部投稿指南](https://actamath.cjoe.ac.cn/Jwk_sxxb_cn/CN/column/column14.shtml) |
| [《气象学报》中文版来稿](acta-meteorologica-sinica-cn-submission) | Zotero 中文样式 | [中国气象学会期刊《气象学报》官方征稿简则](https://pubs.cstam.org.cn/data/article/qxxb/preview/pdf/1-6-4-2-1-3-3-1-5-4-zgjz.pdf) |
| [《光学学报》纸刊研究论文投稿](acta-optica-sinica-print-research-submission) | Zotero 中文样式 | [《光学学报》纸刊投稿模板下载](https://www.opticsjournal.net/j/gxxb/news/pt120618000033lhnkq.html) |
| [《石油学报》中文投稿稿](acta-petrolei-sinica-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《石油学报》编辑部现行投稿须知](https://www.syxb-cps.com.cn/CN/column/item9.shtml) |
| [《物理学报》投稿稿](acta-physica-sinica-cn-submission) | Zotero 中文样式 | [《物理学报》官方 Word 写作模板](https://editorial.iphy.ac.cn/journalx_aps/basicinfo/viewHtmlFile.action?id=23) |
| [《物理化学学报》投稿稿](acta-physico-chimica-sinica-double-blind-submission) | `american-chemical-society` | [《物理化学学报》编辑部征稿简则](https://www.whxb.pku.edu.cn/journalx_wlhx/basicinfo/viewHtmlFile.action?id=8) |
| [《高分子学报》研究论文投稿稿](acta-polymerica-sinica-research-submission) | Zotero 中文样式 | [《高分子学报》征稿简则及摘要优化调整公告](https://www.gfzxb.org/cn/info/3756) |
| [《心理学报》投稿与修改稿（匿名）](acta-psychologica-sinica-review) | Zotero 中文样式 | [《心理学报》编辑部投稿指南](https://journal.psych.ac.cn/xlxb/CN/column/column6.shtml) |
| [《北京大学学报（自然科学版）》投稿稿](peking-university-natural-sciences-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《北京大学学报（自然科学版）》投稿指南](https://xbna.pku.edu.cn/CN/column/column3.shtml) |
| [《畜牧兽医学报》中文论著投稿稿](acta-veterinaria-et-zootechnica-sinica-cn-submission) | `gb-t-7714-2015-numeric` | [期刊官网投稿须知与论文模板](https://www.xmsyxb.com/CN/0366-6964/home.shtml) |
| [Advanced Materials 修订投稿稿](advanced-materials-revised-submission) | `elsevier-with-titles` | [Advanced Materials author guidelines: Manuscript Preparation](https://onlinelibrary.wiley.com/page/journal/15214095/homepage/author-guidelines) |
| [AGU 期刊初投稿](agu-journal-initial-manuscript) | `american-geophysical-union` | [AGU official manuscript submission checklist and AGUTeX template](https://www.agu.org/publications/authors/journals/submission-checklists) |
| [AGU 期刊 Wiley 样式投稿稿](agu-wiley-like-manuscript) | `american-geophysical-union` | [AGU official Wiley-like manuscript template](https://www.overleaf.com/latex/templates/agu-wiley-like-template-september-2025/dbnmsvjrmbnj) |
| [美国航空航天学会会议论文投稿稿](aiaa-technical-conference-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-conferences/rsssbwthkptn) |
| [美国航空航天学会期刊论文投稿稿](aiaa-technical-journal-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/latex-template-for-the-preparation-of-papers-for-aiaa-technical-journals/mqqbqqvyhtwm) |
| [AIP REVTeX 单栏研究论文初投稿](aip-revtex-numerical-preprint) | `nature-no-et-al` | [AIP general author instructions and REVTeX 4.2 preprint](https://pubs.aip.org/pages/author-instructions/) |
| [AISTATS 2027 会议投稿稿](aistats-2027) | `apa` | [AISTATS 2027 official formatting and submission FAQ](https://virtual.aistats.org/Conferences/2027/SubmissionFAQ) |
| [《American Economic Review》投稿稿](aer-research-submission) | `chicago-author-date` | [AER Submission Guidelines and AEA Templates](https://www.aeaweb.org/journals/aer/submissions) |
| [美国气象学会期刊投稿稿](ams-journals-submission) | `american-meteorological-society` | [American Meteorological Society official Formatting and Manuscript Components](https://www.ametsoc.org/ams/publications/author-information/formatting-and-manuscript-components/) |
| [Angewandte Chemie International Edition 研究论文](angewandte-chemie-research-submission) | `ieee` | [Angewandte Chemie International Edition Notice to Authors](https://onlinelibrary.wiley.com/page/journal/15213773/homepage/notice-to-authors) |
| [安徽建筑大学艺术学院课程实习报告](ahjzu-art-course-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽建筑大学艺术学院：01艺术学院实习报告模板](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [安徽师范大学法学院成教专升本毕业论文](ahnu-law-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学法学院成教专升本毕业论文格式规范](https://law.ahnu.edu.cn/info/1261/42856.htm) |
| [安徽师范大学博士学位论文](ahnu-doctor-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学博士学位论文撰写规范](https://gs.ahnu.edu.cn/info/1024/1678.htm) |
| [安徽师范大学硕士学位论文](ahnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学硕士学位论文撰写规范](https://gs.ahnu.edu.cn/info/1024/1683.htm) |
| [安徽工程大学硕士学位论文](ahpu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽工程大学硕士学位论文撰写要求](https://grs.ahpu.edu.cn/_t44/2023/0518/c935a194549/page.psp) |
| [安徽大学研究生学位论文](ahu-graduate-thesis) | Zotero 中文样式 | [安徽大学图书馆学位论文提交及撰写规定](https://lib.ahu.edu.cn/engine2/general/more?t=52B1CA2BA6C753E7855DB35040178E4F2BAF06D4C2A13A94FF25274CC39EAF12B0D668635231E4EB50A88391EF6FCAF4) |
| [安徽大学本科毕业论文（设计、创作）](ahu-undergraduate-thesis) | Zotero 中文样式 | [安徽大学本科毕业论文（设计、创作）撰写规范](https://dqxy.ahu.edu.cn/_upload/article/files/f7/0f/5d56dd1e468283cc49ba17c21876/90e3f3ea-1e0e-4b46-bef5-05104eab19ea.pdf#page=59) |
| [安康学院现代农业与生物科技学院本科毕业论文](aku-agrobio-undergraduate-thesis) | Zotero 中文样式 | [现代农业与生物科技学院本科毕业论文撰写技术规范（修订）](https://nsy.aku.edu.cn/__local/C/67/0B/09791172BE3A55A3E5008189DF6_D18C48A8_1009B9.pdf#page=67) |
| [安康学院文学与传媒学院本科毕业论文](aku-literature-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [安康学院文学与传媒学院本科毕业论文（设计）中期检查表](aku-literature-undergraduate-interim-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [安康学院文学与传媒学院本科生开题报告](aku-literature-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [《Annals of Statistics》投稿稿](annals-of-statistics-imsart-submission) | `ieee` | [IMS Annals of Statistics manuscript preparation and official imsart sample](https://imstat.org/journals-and-publications/annals-of-statistics/annals-of-statistics-manuscript-preparation/) |
| [澳大利亚国立大学人文与社会科学学院学位论文](anu-cass-coursework-thesis) | `apa` | [ANU CASS Masters (Advanced) & Honours Guide 2026, sections 8–9](https://cass.anu.edu.au/files/docs/honours-and-masters-guide-2026.pdf) |
| [APA 第 7 版投稿稿](apa-7-professional) | `apa` | [APA Style: Professional Paper Format](https://apastyle.apa.org/style-grammar-guidelines/paper-format) |
| [《高校应用数学学报 A 辑》投稿稿](amjcu-series-a-cn-submission) | Zotero 中文样式 | [浙江大学期刊平台《高校应用数学学报》LaTeX 模板](https://www.zjujournals.com/amjcua/CN/1000-4424/home.shtml) |
| [Applied Ontology 论文投稿稿](sage-applied-ontology-royal-submission) | `apa` | [Sage Applied Ontology Submission Guidelines: single-column Royal](https://journals.sagepub.com/author-instructions/APO) |
| [APS Physical Review Accelerators and Beams 单栏预印稿](aps-prab-preprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [APS Physical Review Accelerators and Beams 双栏近刊稿](aps-prab-reprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [美国土木工程师学会期刊投稿稿](asce-journals-submission) | `american-society-of-civil-engineers` | [ASCE Official Overleaf Journal Submission Template](https://www.overleaf.com/latex/templates/template-for-preparing-your-submission-to-the-american-society-of-civil-engineers-asce/pbwcqsvndpty) |
| [美国机械工程师学会期刊投稿稿](asme-journals-submission) | `american-society-of-mechanical-engineers` | [ASME Journal Resources & Templates: official Word manuscript template](https://www.asme.org/publications-submissions/journals/information-for-authors) |
| [澳大利亚国立大学研究型学位论文](anu-hdr-thesis) | `apa` | [ANU HDR Submission and Examination Procedure, 5 August 2026](https://policies.anu.edu.au/ppl/document/ANUP_012815) |
| [Automatica 投稿稿](automatica-autart-submission) | `elsevier-with-titles` | [Automatica Guide for Authors (autart initial manuscript format)](https://www.sciencedirect.com/journal/automatica/publish/guide-for-authors) |
| [内蒙古科技大学包头医学院本科生学士学位论文](btmc-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [包头医学院本科毕业生学士学位论文格式要求（2026-05-14）](https://www.btmc.edu.cn/jwc/info/1028/3339.htm) |
| [北京航空航天大学学术博士学位论文](buaa-doctor-academic) | `china-national-standard-gb-t-7714-2015-numeric` | [北京航空航天大学研究生学位论文撰写规范（二〇二五年九月）](https://graduate.buaa.edu.cn/__local/F/07/7D/C071175E3C3B55A01B9BE5961A6_8C8696D1_83B89.pdf) |
| [北京外国语大学研究生学位论文](bfsu-graduate-thesis) | `apa` | [北京外国语大学研究生学位论文与书写格式的基本要求](https://graduate.bfsu.edu.cn/info/1060/1313.htm) |
| [北京外国语大学普通本科毕业论文](bfsu-undergraduate-thesis) | `apa` | [北京外国语大学本科毕业论文（设计）工作规定](https://europe.bfsu.edu.cn/__local/F/F2/8A/3C03A1014CFADCB7D841A0B8A28_16A37BAC_9D263.pdf#page=9) |
| [北京林业大学研究生学位论文](bjfu-graduate-thesis) | Zotero 中文样式 | [北京林业大学研究生学位论文写作指南](https://graduate.bjfu.edu.cn/xwgl/xwlw/349457.html) |
| [北京林业大学理工农类本科毕业论文（设计）](bjfu-undergraduate-stem) | Zotero 中文样式 | [北京林业大学本科毕业论文（设计）撰写与印制规范](https://jwc.bjfu.edu.cn/xzzq/1efb89022b094b7a84c354b75e48b510.html) |
| [北京信息科技大学本科毕业设计（论文）开题报告](bistu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://jxgl.bistu.edu.cn/docs/2024-08/16003d5b36604c2584c481d87219b57b.pdf#page=42) |
| [北京印刷学院硕士学位论文](bigc-masters-thesis) | `gb-t-7714-2015-numeric` | [北京印刷学院2026年9月学位论文撰写规范及官方Word](https://gs.bigc.edu.cn/xzzx/yjsxwxzzl/09a13947a7c749a3acd9b9c0186215ac.htm) |
| [北京理工大学研究生学位论文](bit-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [北京理工大学研究生院：研函〔2026〕024 号撰写规范](https://grd.bit.edu.cn/xwgz/xwgz2/wjxz_xwgz/b117825.htm) |
| [北京理工大学本科英文论文（全英文封面）](bit-undergraduate-english-cover) | `china-national-standard-gb-t-7714-2015-numeric` | [北京理工大学教务部2026届通知及附件3](https://jwb.bit.edu.cn/xs/xjgl_22/tzgg__22/c137bfc694414c9baa8407beabd88f9e.htm) |
| [北京理工大学本科毕业设计（论文）](bit-undergraduate-central-zh) | `china-national-standard-gb-t-7714-2015-numeric` | [北京理工大学教务部2026届通知及附件3](https://jwb.bit.edu.cn/xs/xjgl_22/tzgg__22/c137bfc694414c9baa8407beabd88f9e.htm) |
| [北京交通大学继续教育专科毕业实习与调研报告](bjtu-continuing-associate-practice-survey) | `gb-t-7714-2015-numeric` | [2026–2027学年首学期正式资料包附件1、2及院发〔2019〕34号](https://jxjy.bjtu.edu.cn/cms/bysxzn/128066.htm) |
| [北京交通大学硕士与博士学位论文](bjtu-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京交通大学研究生学位论文写作规范](https://gs.bjtu.edu.cn/glwj/xw/35aeeacb625243cd8297e13b332e32dc.htm) |
| [北京交通大学本科毕业设计（论文）](bjtu-undergraduate-2027) | `gb-t-7714-2015-numeric` | [北京交通大学本科毕业设计（论文）规范与质量抽检办法](https://civil.bjtu.edu.cn/media/attachments/2026/11/20261102165521_58.pdf) |
| [北京师范大学网络教育高起专毕业报告](bnu-network-associate-graduation-report) | `gb-t-7714-2015-numeric` | [2026年7月通知附件2 高起专毕业报告格式要求与范例](https://web.bnude.cn/news/202671/n09681354.shtml) |
| [北京师范大学研究生学位论文](bnu-graduate-thesis) | Zotero 中文样式 | [北京师范大学研究生学位论文编写规则（2026版）](https://ss.graduate.bnu.edu.cn/core/ucontent/FmFile/r_xw_dbcl?attname=wj&attvalue=%2F2026%2F20260128-144540-261928-811f1b.pdf&name=1.+%E5%8C%97%E4%BA%AC%E5%B8%88%E8%8C%83%E5%A4%A7%E5%AD%A6%E7%A0%94%E7%A9%B6%E7%94%9F%E5%AD%A6%E4%BD%8D%E8%AE%BA%E6%96%87%E7%BC%96%E5%86%99%E8%A7%84%E5%88%99%EF%BC%882026%E7%89%88%EF%BC%89) |
| [北京师范大学本科毕业论文](bnu-regular-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [校方本科毕业论文规范及样式](https://jwb.bnu.edu.cn/pygc/sjjx/bksbylw/ea468d00512f4cd4ac2eb7b8dca5fbe3.htm) |
| [北京师范大学本科毕业论文（设计）开题报告](bnu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校本科毕业论文手册原样](https://bs.bnu.edu.cn/docs/2026-02/a496abe1cede47ca8f6c387caa58c325.pdf#page=30) |
| [北京工商大学继续教育本科毕业论文](btbu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [北京工商大学继续教育本科毕业论文官方模板与撰写规范](https://cj.btbu.edu.cn/tzggn/tzgg/066d29c682f842ee8718e45e9635a093.htm) |
| [北京工商大学继续教育本科毕业论文大纲](btbu-continuing-undergraduate-outline) | `china-national-standard-gb-t-7714-2015-numeric` | [北京工商大学继续教育本科毕业论文大纲官方模板与撰写规范](https://cj.btbu.edu.cn/tzggn/tzgg/066d29c682f842ee8718e45e9635a093.htm) |
| [北京化工大学英语专业本科毕业论文](buct-english-undergraduate-thesis) | `harvard-cite-them-right` | [北京化工大学英语专业毕业论文有关规定](https://xxgk.buct.edu.cn/_upload/article/files/f1/8c/4d9f666547b3933b6576d9998496/89705d34-feec-490c-8385-9631945efe2a.pdf#page=30) |
| [北京化工大学硕士与博士学位论文](buct-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京化工大学研究生学位论文撰写规范](https://graduate.buct.edu.cn/_upload/article/files/84/75/dd7d50904149b49a54fa8f78b10b/34a3154b-6aed-453d-ae6d-f0ff5fc20e29.pdf) |
| [北京化工大学本科毕业设计（论文）](buct-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [本科生毕业设计（论文）撰写规范](https://jiaowuchu.buct.edu.cn/2018/1009/c515a22046/page.htm) |
| [北京中医药大学哲学社会科学类学位论文](bucm-humanities-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=23) |
| [北京中医药大学自然科学类学位论文](bucm-natural-sciences-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=12) |
| [北京邮电大学理工科硕博学位论文](bupt-stem-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京邮电大学研究生学位论文写作与制作规范及理工科 Word 样张](https://github.com/ForestsKing/BUPT-Thesis-Template/tree/c7df05803a1d808af49265e1be691640fee202e9/materials) |
| [北京邮电大学普通本科毕业设计（论文）](bupt-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京邮电大学本科毕业设计（论文）指导手册](https://jwc.bupt.edu.cn/bkbysjlwzdsc.pdf#page=10) |
| [北京工业大学研究生学位论文](bjut-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京工业大学研究生学位论文撰写规范](https://graduate.bjut.edu.cn/beijinggongyedaxueyanjiushengxueweilunwenzhuanxieguifan2023.pdf) |
| [BMVC 2026 会议论文](bmvc-2026) | `hand` | [BMVC 2026 Author Guidelines and Author Kit](https://bmvc2026.bmva.org/authors/author-guidelines/) |
| [北京师范大学水科学研究院学术学位论文](bnu-water-academic) | Zotero 中文样式 | [水科学研究院现行论文格式要求](https://cws.bnu.edu.cn/xwzx/cyxz/jxpy/9a0578c36fc74d3bb4e7a7dee1246743.htm) |
| [北京邮电大学实验报告](bupt-simple-lab-report) | `gb-t-7714-2015-numeric` | [清单指定的学生维护版式 simple-bupt-report](https://typst.app/universe/package/simple-bupt-report/) |
| [《经济管理》投稿稿](business-management-review-cn-double-blind-submission) | Zotero 中文样式 | [《经济管理》编辑部投稿指南及体例规范](https://jjgl.ajcass.com/Admin/UploadFile/SiteContent/FJList/201605310004/2022/4/20220307092807WU_FILE_0.pdf) |
| [《智能系统学报》投稿稿](transactions-intelligent-systems-cn-submission) | Zotero 中文样式 | [《智能系统学报》官方论文模板与版式说明](https://tis.hrbeu.edu.cn/docs/lwmb/default.aspx) |
| [首都医科大学硕士与博士学位论文](ccmu-graduate-thesis) | Zotero 中文样式 | [首都医科大学学位论文撰写与印制要求](https://yjsh.ccmu.edu.cn/xwgz/lwdb/65d371968cab4a54ad9a1531f3538700.htm) |
| [首都师范大学硕士与博士学位论文](cnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学研究生院学位论文要求与论文样例](https://grad.cnu.edu.cn/xw1/xwlw/boda_1612925085_1112.htm) |
| [首都师范大学本科生毕业论文（设计）](cnu-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学普通本科毕业论文格式规范](https://jwc.cnu.edu.cn/sjjx/glwj/9f3a1a4bb41247e2802e5296c9dc18f9.htm) |
| [卡内基梅隆大学计算机科学系博士论文](cmu-csd-phd-thesis) | `ieee` | [CMU CSD Thesis Document Format and published example](https://www.csd.cs.cmu.edu/academics/doctoral-resources/thesis-oral-defense-process) |
| [卡内基梅隆大学工程学院学位论文](cmu-engineering-thesis) | `harvard-cite-them-right` | [CMU College of Engineering Thesis and Dissertation Standards and exact title page sample](https://engineering.cmu.edu/education/academic-policies/graduate-policies/thesis-dissertation.html) |
| [成都理工大学地球物理学院本科毕业论文](cdut-geophysics-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都理工大学地球物理学院 2022 届本科 LaTeX 模板及使用指南](https://github.com/fumeng6/CDUT-Undergraduate-Thesis-Template) |
| [Cell Press STAR Methods 终稿](cell-press-star-manuscript) | `cell` | [Cell Press article templates and STAR Methods author guide](https://www.cell.com/information-for-authors/article-templates) |
| [华中师范大学博士学位论文](ccnu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [华中师范大学硕士学位论文](ccnu-masters-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [中南大学研究生学位论文](csu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中南大学研究生学位论文撰写规范（中大研字〔2022〕8号）](https://gra.csu.edu.cn/info/1021/41013.htm) |
| [《粮食与油脂》投稿稿](cereals-and-oils-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《粮食与油脂》编辑部现行投稿规范与模板](https://lsyy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [长春大学旅游学院实习（实训、实验）报告](tccu-placement-training-lab-report) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55197/page.htm) |
| [长春大学旅游学院本科毕业设计（论文）](tccu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55194/page.htm) |
| [长春大学旅游学院本科毕业论文开题报告](tccu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55191/page.htm) |
| [长沙理工大学全日制专业硕士学位论文](csust-professional-masters-thesis) | `gb-t-7714-2015-numeric` | [长沙理工大学研究生学位论文撰写规范（2023年）及2026年下半年送审通知](https://www.csust.edu.cn/yjsy/info/1170/10826.htm) |
| [长沙理工大学本科毕业设计（论文）](csust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [长沙理工大学教务处本科毕业设计（论文）手册及继续教育学院撰写规范](https://www.csust.edu.cn/jwc/info/1156/5295.htm) |
| [常州大学商务英语专业本科毕业论文](cczu-business-english-undergraduate) | Zotero 中文样式 | [常州大学2025修订外语类规范：商务英语专业本科生毕业论文编排格式](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学美术与书法类本科毕业创作报告](cczu-fine-arts-undergraduate) | Zotero 中文样式 | [常州大学美术与设计类规范及模板（2025修订），附件1 美术与书法类毕业创作报告书排版细则](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学日语专业本科毕业论文](cczu-japanese-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-note` | [常州大学美术外语类毕业论文撰写规范及模板，日语专业本科生毕业设计（论文）编排格式及范例](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学中文硕士学位论文](cczu-regular-masters) | Zotero 中文样式 | [常州大学硕士学位论文基本要求和格式规范（含学术、专业型封皮）](https://suc.cczu.edu.cn/2023/0320/c18657a321016/page.htm) |
| [常州大学西班牙语专业本科毕业论文](cczu-spanish-undergraduate-thesis) | Zotero 中文样式 | [常州大学外语类毕业论文撰写规范及模板，西班牙语专业本科生毕业设计（论文）编排格式](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学设计类本科毕业设计报告书](cczu-design-landscape-undergraduate) | `gb-t-7714-2015-numeric` | [美术与设计类本科毕业论文（设计）撰写规范及模板（2025修订），设计类](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学经管文法类本科毕业论文（设计）](cczu-humanities-undergraduate) | Zotero 中文样式 | [常州大学本科毕业论文（设计）撰写规范及模板（2025修订，经管文法类）](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学理工类本科毕业论文（设计）](cczu-stem-undergraduate) | Zotero 中文样式 | [常州大学本科毕业论文（设计）撰写规范及模板（2025修订，理工类）](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [长安大学硕士及博士学位论文](chd-graduate-thesis) | `gb-t-7714-2015-numeric` | [长安大学长大研〔2014〕58号](https://graduate.chd.edu.cn/xwgz/2014/0709/c10039a215016/page.htm) |
| [长安大学普通本科毕业设计（论文）](chd-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [长安大学教务〔2025〕1号](https://webplus.chd.edu.cn/_s164/2026/0509/c5515a260541/page.psp) |
| [Chemical Communications 短讯投稿稿](rsc-chemcomm-communication) | `royal-society-of-chemistry` | [RSC Communication template (ChemComm only)](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/article-templates) |
| [《化学工程》投稿稿](chemical-engineering-china-cn-submission) | `chinese-gb7714-2005-numeric` | [《化学工程》编辑部现行投稿体例与模板](https://imiy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [成都文理学院高等学历继续教育专升本毕业论文](cdcas-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都文理学院高等学历继续教育专升本毕业论文官方模板与撰写规范](https://jxjy.cdcas.edu.cn/crjy/jxxx/webinfo/2026/09/1790907742615985.htm) |
| [成都大学电气、自动化和机器人工程本科毕业实习报告册](cdu-electrical-automation-internship-booklet) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://ele.cdu.edu.cn/info/1058/11005.htm) |
| [成都理工大学学术硕士学位论文](cdut-academic-master-thesis) | Zotero 中文样式 | [成都理工大学学术硕士学位论文 LaTeX 模板及使用指南](https://www.overleaf.com/latex/templates/cdut-master-thesis-latex-template-main/yqnxkwwdbjcp) |
| [Chicago 作者–年份制学生论文](chicago-turabian-author-date-paper) | `chicago-author-date` | [University of Chicago Press: Turabian Student Paper–Formatting Tip Sheets](https://www.chicagomanualofstyle.org/turabian/Student-Tip-Sheets.html) |
| [中国农业大学理学院化学类本科毕业论文（设计）开题报告](cau-chemistry-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [理学院2027届通知附件5 Word原样](https://sci.cau.edu.cn/art/2026/10/21/art_40525_1142038.html) |
| [中国农业大学信息与电气工程学院本科毕业论文（设计）开题报告](cau-ciee-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知所附正式 Word 格式](https://ciee.cau.edu.cn/art/2026/10/13/art_50390_1140368.html) |
| [中国农业大学资环学院与动物科技学院本科毕业论文开题报告](cau-environment-animal-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [资环学院2027届通知附件5，与动物科学技术学院同版](https://zihuan.cau.edu.cn/art/2026/10/16/art_49176_1140796.html) |
| [中国农业大学食品科学与营养工程学院本科毕业论文开题报告](cau-food-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [食品科学与营养工程学院2027届开题通知附件2 Word](https://spxy.cau.edu.cn/art/2026/10/8/art_51298_1139660.html) |
| [中国农业大学研究生学位论文](cau-graduate-thesis-2026) | `gb-t-7714-2015-author-date` | [中国农业大学研究生院：研究生学位论文格式及书写规范（2025 年修订）](https://gradsch1.cau.edu.cn/art/2025/8/13/art_53277_1097893.html) |
| [中国农业大学自然科学本科毕业论文（设计）](cau-undergraduate-natural) | Zotero 中文样式 | [中国农业大学本科生毕业论文（设计）撰写基本规范与模板](https://jszx.cau.edu.cn/art/2025/9/2/art_30571_1079380.html) |
| [中国农业大学植保专业认知实习报告](cau-plant-protection-placement-report) | `gb-t-7714-2015-numeric` | [学校/学院实习报告正式格式](https://cpp.cau.edu.cn/module/download/downfile.jsp?classid=0&filename=f1f228f242e54f2f825849d572f38670.pdf#page=4) |
| [《土木工程学报》论文投稿](china-civil-engineering-journal-submission) | Zotero 中文样式 | [《土木工程学报》下载中心的内容模板](https://js.cstam.org.cn/tmgcxb/list/download_center) |
| [《经济学》（季刊）双盲论文投稿稿](china-economic-quarterly-cn-double-blind-submission) | Zotero 中文样式 | [北京大学《经济学》（季刊）现行投稿须知](https://www.oaj.pku.edu.cn/Journalx_jjx/basicinfo/viewHtmlFile.action?id=8) |
| [《中国电化教育》投稿稿](chinese-educational-technology-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国电化教育》官方投稿格式](https://zdjy.cbpt.cnki.net/portal/) |
| [《中国高教研究》投稿稿](china-higher-education-research-cn-submission) | `gb-t-7714-2015-numeric` | [《中国高教研究》编辑部投稿须知](https://zggjyj.cahe.edu.cn/CN/news/news10005.shtml) |
| [《中国工业经济》学术论文投稿稿](china-industrial-economics-cn-submission) | Zotero 中文样式 | [中国工业经济编辑部投稿（修改）指南](https://ciejournal.ajcass.com/UploadFile/SiteResource/zqnj5npp.pdf) |
| [中国计量大学研究生学位论文](cjlu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国计量大学研究生学位论文参考模板](https://yjsy.cjlu.edu.cn/info/1037/11144.htm) |
| [中国计量大学本科毕业设计（论文）](cjlu-undergraduate-thesis) | Zotero 中文样式 | [中国计量大学本科生毕业设计（论文）撰写规范](https://jwc.cjlu.edu.cn/wdzx/jsxgwd/bysj6.doc) |
| [《中国中药杂志》研究论文投稿稿](china-journal-of-chinese-materia-medica-cn-submission) | `gb-t-7714-2015-numeric` | [《中国中药杂志》编辑部投稿须知](https://zgzy.cbpt.cnki.net/EditorE3N/PromptPageInfo.aspx?c=1&t=v) |
| [《中国公路学报》匿名投稿稿](chinese-journal-of-highway-transport-blind-submission) | Zotero 中文样式 | [《中国公路学报》官网投稿模板（2022版）](https://zgglxb.chd.edu.cn/CN/column/column7.shtml) |
| [中国药科大学硕士与博士学位论文](cpu-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [中国药科大学 2026 年研究生学位论文格式规范](https://yjsy.cpu.edu.cn/94/0e/c6314a234510/page.htm) |
| [中国药科大学本科毕业论文（设计）](cpu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [中国药科大学本科毕业论文（设计）撰写规范（修订）](https://jwc.cpu.edu.cn/f1/b1/c844a192945/page.htm) |
| [《中国农村经济》投稿稿](china-rural-economy-cn-submission) | Zotero 中文样式 | [《中国农村经济》编辑部体例规范](https://res.ajcass.com/UploadFile/SiteContent/FJList/201606270007/2026/8//20260818110837219WU_FILE_0.pdf) |
| [《中国农村观察》投稿稿](china-rural-survey-cn-submission) | Zotero 中文样式 | [《中国农村观察》编辑部体例规范](https://zgncgc.ajcass.com/Show/1185?itemID=160099) |
| [《中国软科学》投稿](china-soft-science-submission) | Zotero 中文样式 | [《中国软科学》编辑部投稿格式](https://www.cssm.com.cn/zgrkx/site/menu/20100925111205001) |
| [《体育科学》投稿稿](sports-science-cn-blind-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [《体育科学》编辑部投稿须知](https://tykx.xml-journal.net/instruction-for-authors) |
| [中国地质大学（北京）学术硕士与博士学位论文](cugb-academic-graduate-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [中国地质大学（北京）专业硕士学位论文](cugb-professional-master-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [中国地质大学（武汉）本科毕业论文](cug-wuhan-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国地质大学（武汉）本科生院本科毕业论文通知](https://bksy.cug.edu.cn/info/1489/21944.htm) |
| [中国劳动关系学院法学院本科毕业实习报告](culr-law-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [本科毕业实习报告撰写要求](https://www.culr.edu.cn/pub/fxy/tzgg/33949.htm) |
| [中国矿业大学人文社科类专业硕士学位论文](cumt-humanities-professional-master) | `gb-t-7714-2015-numeric` | [中国矿业大学研究生学位论文模板（人文社科类专业硕士）](https://mba.cumt.edu.cn/89/44/c14542a690500/page.htm) |
| [中国矿业大学数学学院本科毕业论文](cumt-math-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国矿业大学数学学院本科毕业论文模板](https://math.cumt.edu.cn/_t870/a5/70/c9058a697712/page.htm) |
| [中国矿业大学矿业工程学院课程设计说明书](cumt-mining-course-design) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cese.cumt.edu.cn/info/1171/7822.htm) |
| [中国矿业大学矿业工程学院实验报告](cumt-mining-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cese.cumt.edu.cn/info/1171/7822.htm) |
| [中国石油大学（北京）继续教育本科毕业论文](cup-beijing-continuing-undergraduate-thesis) | Zotero 中文样式 | [学校现行学位论文写作格式样本](https://www.cup.edu.cn/wljxjy/tzgg/7276a3ed19da480e9a7b6b6a4d45aafc.htm) |
| [中国石油大学（北京）硕博学位论文](cup-beijing-graduate-thesis) | Zotero 中文样式 | [学校现行学位论文写作格式样本](https://grs.cup.edu.cn/xw0102/89866.jhtml) |
| [中国石油大学（北京）本科毕业设计（论文）](cup-beijing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国石油大学（北京）2027 届本科毕业设计（论文）撰写规范](https://www.cup.edu.cn/jwc/sjjx1/41f7d3dfce8248b280411e1ecc06eab3.htm) |
| [中国石油大学（华东）研究生学位论文](upc-east-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国石油大学（华东）研究生学位论文书写指南及模板](https://geori.upc.edu.cn/_t1434/yjsxwlwsxznhsxmb/list.htm) |
| [中国石油大学（华东）本科毕业设计（论文）](upc-east-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国石油大学（华东）2027届本科毕业设计工作通知附件3学校模板](https://ocean.upc.edu.cn/2026/1201/c15099a509512/page.htm) |
| [中国政法大学本科毕业论文](cupl-undergraduate-thesis) | Zotero 中文样式 | [中国政法大学本科毕业论文撰写格式规范](https://www.scribd.com/document/765658096) |
| [《中国高校科技》投稿稿](china-university-science-and-technology-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国高校科技》编辑部官方投稿模板](https://zgkc.cbpt.cnki.net/portal) |
| [《中国水利》投稿稿](china-water-resources-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《中国水利》2026编辑部投稿须知与投稿模板](https://slzg.cbpt.cnki.net/portal/journal/portal/client/news/SLZG_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [学术论文投稿通用稿（GB/T 7713.2）](gbt7713-academic-paper-cn) | `gb-t-7714-2025-numeric` | [国家标准 GB/T 7713.2—2022 学术论文编写规则](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=0B963916637B8F34B295FCF4A51A1BE5) |
| [中文学年论文与文献综述（通用）](chinese-general-academic-year-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: simple-nwu-year-paper](https://typst.app/universe/package/simple-nwu-year-paper/) |
| [《数学年刊 A 辑》中文初稿](chinese-annals-math-a-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学《数学年刊 A 辑》征稿简则](https://camath.fudan.edu.cn/camacn/ch/first_menu.aspx?parent_id=20081019192541001) |
| [《植物学报》研究论文投稿稿](chinese-bulletin-of-botany-research-submission) | `springer-basic-author-date-no-et-al` | [《植物学报》现行作者指南](https://www.sciengine.com/CBB/authorCenter) |
| [《中国全科医学》研究与综述投稿稿](chinese-general-practice-cn-manuscript-submission) | `gb-t-7714-2015-numeric` | [中国全科医学现行投稿指南及官网研究与综述格式规范](https://www.chinagp.net/CN/column/column31.shtml) |
| [《分析试验室》投稿稿](chinese-journal-of-analysis-laboratory-cn-submission) | `chinese-gb7714-2005-numeric` | [《分析试验室》编辑部投稿稿格式模板](https://fxsy.cbpt.cnki.net/portal) |
| [《分析化学》中文论文投稿稿](chinese-journal-analytical-chemistry-submission) | Zotero 中文样式 | [《分析化学》编辑部官方投稿下载及投稿简则](https://www.scicloudcenter.com/CJAC/fileNotLogin/download) |
| [《大气科学》普通研究论文投稿稿](chinese-journal-atmospheric-sciences-submission) | Zotero 中文样式 | [中国科学院大气科学期刊平台：《大气科学》征稿简则](https://www.iapjournals.ac.cn/dqkx/zgjz) |
| [《生物工程学报》中文投稿稿](cjb-chinese-submission) | `gb-t-7714-2015-numeric` | [《生物工程学报》编辑部中文写作模板](https://cjb.ijournals.cn/cjbcn/site/menu/20070610225538001) |
| [《催化学报》英文研究论文投稿稿](chinese-journal-catalysis-en-submission) | `elsevier-vancouver` | [《催化学报》投稿须知，3.1–3.16](https://www.cjcatal.com/CN/column/item8.shtml) |
| [《计算机学报》投稿稿](chinese-journal-of-computers-cn-submission) | Zotero 中文样式 | [《计算机学报》稿件模板与征稿指南](https://ict.cas.cn/xscbw/jsjxb/) |
| [《中国工程机械学报》投稿稿](chinese-journal-of-construction-machinery-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国工程机械学报》编辑部投稿规范与模板](https://gche.cbpt.cnki.net/portal) |
| [《工程地球物理学报》投稿稿](chinese-journal-of-engineering-geophysics-submission) | `chinese-gb7714-2005-numeric` | [《工程地球物理学报》稿件模板及投稿须知（编辑部2025-10-31）](https://gcdq.cbpt.cnki.net/portal) |
| [《中国循证医学杂志》中文投稿稿](chinese-journal-of-evidence-based-medicine-cn-submission) | `chinese-gb7714-2005-numeric` | [华西期刊社：《中国循证医学杂志》投稿指南](https://one.hxyx.com/journal/3N8ZV81g/guide) |
| [《地球物理学报》投稿稿](chinese-journal-geophysics-cn-submission) | Zotero 中文样式 | [《地球物理学报》论文投稿模板](https://www.geophy.cn/cjg/list/tgzx) |
| [岩土工程学报投稿稿](cjge-cn-submission) | Zotero 中文样式 | [岩土工程学报编辑部论文模板](https://pubs.cstam.org.cn/cjge/list/download_center) |
| [《无机化学学报》中文投稿稿](chinese-journal-of-inorganic-chemistry-cn-submission) | `gb-t-7714-2025-numeric` | [中国化学会：期刊官网入口（2010年公告）](https://img.chemsoc.org.cn/file/2010/3/11th%20CSSCIS-first%20circular.pdf#page=1) |
| [中国管理科学 投稿稿](chinese-journal-management-science-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国管理科学》编辑部论文写作要求](https://www.zgglkx.com/CN/column/column17.shtml) |
| [《网络与信息安全学报》投稿稿](chinese-journal-network-information-security-cn-submission) | Zotero 中文样式 | [《网络与信息安全学报》官方格式规范与Word模板](https://www.cjnis.com.cn/cn/info/10765) |
| [《中华护理杂志》双盲研究论文投稿稿](chinese-journal-of-nursing-cn-double-blind-submission) | `gb-t-7714-2015-numeric` | [中华护理杂志社现行投稿指南](https://zh.zhhlzzs.com/CN/column/column13.shtml) |
| [《有机化学》研究论文投稿](chinese-journal-organic-chemistry-submission) | Zotero 中文样式 | [《有机化学》编辑部投稿须知](https://sioc-journal.cn/Jwk_yjhx/CN/item/showItemList.do?columnId=78) |
| [《中华儿科杂志》双盲论著投稿稿](cjp-double-blind-cn-submission) | Zotero 中文样式 | [中华儿科杂志编辑部作者须知](https://cs.medjournals.cn/cn/zhekzz/authors) |
| [电波科学学报](cjors-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [中国电子学会《电波科学学报》官方入口](https://www.cie.org.cn/site/content/4353.html) |
| [《仪器仪表学报》投稿稿](cjsi-cn-submission) | Zotero 中文样式 | [《仪器仪表学报》2026投稿须知及论文模板](https://yqyb.cis.org.cn/yqyb/site/menu/20160125120939077) |
| [《力学学报》普通论文投稿稿](acta-mechanica-sinica-cn-submission) | Zotero 中文样式 | [《力学学报》官方投稿须知](https://www.scicloudcenter.com/LXXB/fileNotLogin/instructions) |
| [《中国药理学通报》论著投稿稿](chinese-pharmacological-bulletin-cn-original-submission) | `gb-t-7714-2015-numeric` | [中国药理学通报编辑部投稿与阅读须知](https://sns.wanfangdata.com.cn/third-web/per/perio/notices?currentUser=&perioId=zgylxtb) |
| [《稀土》投稿稿](chinese-rare-earths-cn-submission) | `chinese-gb7714-2005-numeric` | [《稀土》编辑部投稿稿格式模板](https://xtzz.cbpt.cnki.net/portal) |
| [《中草药》研究论文投稿稿](chinese-traditional-and-herbal-drugs-cn-submission) | `gb-t-7714-2025-numeric` | [《中草药》编辑部投稿须知](https://www.tiprpress.com/zcy/site/menu/20100127170328001) |
| [《中国翻译》投稿稿](chinese-translators-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [中国翻译协会：《中国翻译》投稿与匿名封页](https://www.tac-online.org.cn/2025-08/12/content_42917361.html) |
| [香港中文大学研究生学位论文](cuhk-graduate-thesis) | `harvard-cite-them-right` | [CUHK Graduate School – Chapter 6: Guide to Thesis Formatting](https://www.gs.cuhk.edu.hk/thesis/research-and-thesis-writing/ch6) |
| [重庆大学博士、硕士学位论文](cqu-graduate-thesis) | Zotero 中文样式 | [重庆大学学位论文格式标准及学院近版学生维护参考](https://github.com/YuexinMu/Chongqing-University-Dissertation-Template/tree/47766972aab6c6059cfc17bed0dc1155b5038f80) |
| [重庆邮电大学研究生学位论文](cqupt-graduate-thesis) | Zotero 中文样式 | [重庆邮电大学研究生学位论文模板（2022版）](https://github.com/Echoleung/latex_template/tree/abd5c8bef0586ffddb445c575471c17be84bc5ce) |
| [重庆理工大学硕士学位论文](cqut-masters-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学硕士学位论文规范](https://jxgc.cqut.edu.cn/0855-2024.pdf) |
| [重庆理工大学普通本科毕业论文](cqut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学本科毕业论文维护样版](https://typst.app/universe/package/modern-cqut-thesis) |
| [重庆大学网络教育学院本科毕业设计（论文）](cqu-network-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆大学网络教育学院毕业设计（论文）标准格式模板](https://www.5any.com/PortalSite/WebUI/Common/DownloadIndex/58) |
| [重庆大学普通本科毕业论文（设计）](cqu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆大学普通本科毕业论文（设计）LaTeX范本](https://github.com/CQULeaf/CQU_Undergraduate_Thesis_LaTeX_Template) |
| [《化工学报》中文论文投稿](ciesc-journal-cn-submission) | Zotero 中文样式 | [《化工学报》编辑部论文模板及最新著录规则](https://www.hgxb.com.cn/) |
| [中华医学会中文论著投稿稿（文后图表）](cjim-submission) | Zotero 中文样式 | [中华内科杂志及中华心血管病杂志作者须知](https://cs.medjournals.cn/cn/zhnkzz/authors) |
| [中华医学会中文论著投稿稿（随文图表）](cma-inline-cn-research-submission) | Zotero 中文样式 | [中华医学会期刊投稿格式样例与各刊现行作者须知](https://cs.medjournals.cn/cn/zhfckzz/authors) |
| [CogSci 2027 完整会议论文](cogsci-2027-full-paper) | `apa` | [Cognitive Science Society 2027 full paper author kit](https://github.com/neilbramley/cogscisoc) |
| [科罗拉多矿业学院硕博学位论文](colorado-school-of-mines-thesis) | `ieee` | [Mines OGS Thesis Formatting Checklist, Spring 2025](https://graduatestudies.mines.edu/wp-content/uploads/sites/60/2025/04/Thesis-Formatting-Checklist_Mines_OGS_Spring-2025.docx) |
| [哥伦比亚大学 GSAS 博士学位论文](columbia-gsas-phd) | `apa` | [Columbia University GSAS Formatting Guidelines and Dissertation Template](https://www.gsas.columbia.edu/content/formatting-guidelines-and-dissertation-template) |
| [中国传媒大学宁夏自考本科毕业论文](cuc-ningxia-self-study-thesis) | `gb-t-7714-2015-numeric` | [中国传媒大学宁夏高等教育自学考试本科毕业论文写作要求（实施细则附件一）](https://m.zikao365.com/ningxia/news/zh20211130103659.shtml) |
| [《计算机工程》2026 投稿](computer-engineering-submission) | Zotero 中文样式 | [《计算机工程》编辑部下载中心：2026年7月投稿模板、图形与参考文献规范](https://www.ecice06.com/CN/column/column33.shtml) |
| [《计算机科学》投稿稿](computer-science-jsjkx-cn-submission) | Zotero 中文样式 | [《计算机科学》编辑部投稿指南与所列 Word 模板](https://www.jsjkx.com/CN/column/column12.shtml) |
| [《当代经济管理》投稿稿](contemporary-economic-management-cn-submission) | `gb-t-7714-2015-numeric` | [《当代经济管理》编辑部现行投稿规范与模板](https://xscbzx.hgu.edu.cn/info/1054/1152.htm) |
| [《控制与决策》投稿](control-and-decision-cn-submission) | Zotero 中文样式 | [《控制与决策》编辑部初稿和终稿模板](https://kzyjc.alljournals.cn/kzyjc/news/view/20161231030247369) |
| [《控制理论与应用》投稿稿](control-theory-applications-submission) | Zotero 中文样式 | [《控制理论与应用》投稿模板](https://jcta.alljournals.cn/cta_cn/ch/first_menu.aspx?parent_id=20070717102007001) |
| [Copernicus / EGU 期刊投稿稿](copernicus-egu-initial-manuscript) | `copernicus-publications` | [Copernicus Publications official manuscript preparation and Word template](https://publications.copernicus.org/for_authors/manuscript_preparation.html) |
| [CoRL 2026 会议论文](corl-2026) | `elsevier-with-titles` | [CoRL 2026 Instructions for Authors](https://2026.corl.org/contributions/instruction-for-authors) |
| [康奈尔大学研究生学位论文](cornell-graduate-thesis) | `apa` | [Cornell Graduate School: Formatting Requirements](https://gradschool.cornell.edu/academic-progress/degrees-fields/research-degree-requirements/thesis-dissertation/writing-your-thesis-dissertation/formatting-requirements/) |
| [重庆邮电大学本科毕业设计（论文）](cqupt-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [重庆邮电大学教务处与计算机学院 LaTeX 样式及附载校样](https://github.com/coding-tan/CQUPTtex/tree/2adbffba3180c89a8f977eaefbaa644638c04bc2) |
| [长沙理工大学课程设计说明书](csust-course-design-report) | `gb-t-7714-2015-numeric` | [长沙理工大学课程设计管理规定：附件1](https://www.csust.edu.cn/dq/info/1358/12739.htm) |
| [首都经济贸易大学华侨学院本科生实习（社会调查）报告](cueb-occ-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [华侨学院 2026 实习通知附件1及附件2](https://occ.cueb.edu.cn/jwtz/780d3d933156451aa8b7756939dfc598.htm) |
| [中央财经大学硕士与博士学位论文](cufe-graduate-thesis) | Zotero 中文样式 | [中央财经大学研究生院学位论文写作及格式规定](https://gs.cufe.edu.cn/info/1063/4053.htm) |
| [中央财经大学本科毕业论文（设计）](cufe-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-author-date` | [中央财经大学 2026 维护版及随附全校本科格式要求](https://github.com/Tianyu-Tian/CUFE_Undergraduate_Template/tree/04a75052b698bde43d86819ade7294d4a36b6570) |
| [大连海事大学研究生学位论文](dlmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学研究生院：研究生学位论文／毕业论文撰写规范](https://grs.dlmu.edu.cn/info/1146/6511.htm) |
| [大连海事大学数学系本科毕业论文](dlmu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学数学系本科毕业论文 LaTeX 模板和封面](https://github.com/XWEster97/DLMU-Bachelor-Thesis-Template/tree/812900a7452def1fd4b5a0759b52034b078ed50b) |
| [大连理工大学中文硕士学位论文](dlut-regular-masters-thesis) | `gb-t-7714-2015-numeric` | [大连理工大学学位论文格式规范](https://gs.dlut.edu.cn/info/1210/13916.htm) |
| [De Gruyter Brill 医学期刊投稿稿](de-gruyter-brill-medical-manuscript) | `vancouver` | [De Gruyter Brill official Medical Journal Manuscript Templates](https://www.degruyterbrill.com/publishing/for-authors/for-journal-authors/publish-your-article/manuscript-templates) |
| [德州科技职业学院继续教育学院毕业实习报告](dztvc-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [德州科技职业学院继续教育学院2024级成教专科毕业实习通知附件2（2026补考通知附件3同版）](https://www.dztvc.edu.cn/yx-bkjy/students/2026-09-15/14912.html) |
| [德州科技职业学院继续教育学院专科毕业论文](dztvc-continuing-vocational-thesis) | `gb-t-7714-2015-numeric` | [德州科技职业学院继续教育学院2024级高起专2026通知附件2毕业论文格式Word样张](https://www.dztvc.edu.cn/yx-bkjy/students/2026-09-15/14912.html) |
| [东北财经大学高等学历继续教育本科毕业论文开题报告](dufe-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [东北财经大学高等学历继续教育本科毕业论文开题报告官方模板](https://sce.dufe.edu.cn/pages/wenzhang/2026-09-23_gaodeng-xueli-jixujiaoyu-biyelunwen-xiezuo-tongzhi.html) |
| [东莞理工学院普通本科毕业论文与实证调查报告](dgut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东莞理工学院本科毕业设计（论文）撰写规范](https://jwb.dgut.edu.cn/info/1221/19351.htm) |
| [东华大学研究生学位论文](dhu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东华大学研究生学位论文的格式要求、版权申明](https://gs.dhu.edu.cn/2015/0413/c9678a141061/page.htm) |
| [东华大学本科生毕业论文（设计）](dhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东华大学本科毕业论文（设计）参考模版](https://jw.dhu.edu.cn/2026/1117/c9978a384714/page.htm) |
| [东北财经大学工商管理学院本科毕业论文（设计）开题报告](dufe-business-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届通知附件6 Word原样](https://sba.dufe.edu.cn/content_101380.html) |
| [《华东经济管理》投稿稿](east-china-economic-management-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《华东经济管理》编辑部现行投稿规范与模板](https://hdjj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [华东师范大学学术学位论文](ecnu-academic-dissertation) | `china-national-standard-gb-t-7714-2015-note` | [华东师范大学研究生院学位论文基本格式](https://yjsy.ecnu.edu.cn/10/67/c42087a69735/page.htm) |
| [华东政法大学英文学位论文（硕士）](ecupl-english-masters-thesis) | `chicago-notes-bibliography` | [华东政法大学研究生学位论文形式要求](https://gs.ecupl.edu.cn/13407/list.htm) |
| [华东理工大学硕士和博士学位论文](ecust-graduate-thesis) | `gb-t-7714-2015-numeric` | [华东理工大学研究生学位论文撰写格式的统一要求](https://gschool.ecust.edu.cn/2016/1207/c12723a58972/page.htm) |
| [华东理工大学本科毕业论文（设计）](ecust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [华东理工大学本科生毕业论文格式规范及模板](https://jwc.ecust.edu.cn/2023/1128/c3975a163108/page.htm) |
| [东华理工大学高等学历继续教育本科毕业论文（设计）](ecut-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东华理工大学高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://jxjy.ecut.edu.cn/1b/60/c9322a138080/page.htm) |
| [ECCV 2026 投稿稿](eccv-2026-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [ECCV 2026 official author template and guidelines](https://eccv.ecva.net/Conferences/2026/SubmissionPolicies) |
| [华东师范大学生态与环境科学学院本科毕业论文（设计）](ecnu-ecology-undergraduate-2027) | `china-national-standard-gb-t-7714-2015-numeric` | [生态与环境科学学院2027届本科生毕业论文（设计）工作细则](https://sees.ecnu.edu.cn/14/d1/c41127a791761/page.htm) |
| [《计量经济学》论文投稿稿](econometrica-submission) | `econometrica` | [Econometric Society Econometrica author support and initial submission template](https://vtex-soft.github.io/texsupport.econometricsociety-ecta/) |
| [《经济研究》投稿](economic-research-journal-submission) | Zotero 中文样式 | [《经济研究》稿件体例要求](https://erj.ajcass.com/detail?id=158633&channelId=12815) |
| [《教育研究》投稿稿](educational-research-cnaes-cn-submission) | Zotero 中文样式 | [《教育研究》投稿须知和编辑部论文模板](https://jyyj.cnaes.edu.cn/post/2) |
| [南京晓庄学院电子工程学院本科毕业设计（论文）](njxzc-electronics-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [2027届南京晓庄学院电子工程学院附件3：单面打印论文模板](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [南京晓庄学院电子工程学院本科毕业设计（论文）开题报告](njxzc-electronics-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [南京晓庄学院电子工程学院2027毕业设计工作安排附件8](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [eLife 投稿稿](elife-initial-manuscript) | `elife` | [eLife author guide and current LaTeX template](https://reviewer.elifesciences.org/author-guide/editorial-process) |
| [Elsevier CAS（双栏）](elsevier-cas-dc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier CAS（单栏）](elsevier-cas-sc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier elsarticle 投稿稿](elsevier-elsarticle-preprint) | `american-mathematical-society-numeric` | [Elsevier LaTeX instructions and elsarticle author package](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions) |
| [Emerald 期刊结构式摘要投稿稿](emerald-structured-journal-submission) | `emerald-harvard` | [Emerald journal manuscript requirements for structured abstracts, headings and tables](https://www.emeraldgrouppublishing.com/journal/cc) |
| [英文课程论文](english-coursework-paper) | `apa` | [The Open University: Formatting your assignment](https://help.open.ac.uk/formatting-your-assignment) |
| [《环境科学》中文投稿稿](environmental-science-cn-submission) | `gb-t-7714-2015-numeric` | [《环境科学》征稿简则和图表格式要求](https://hjkx.ijournals.cn/hjkx/ch/common_item.aspx?parent_id=20060622000000001&menu_id=20060622000000001&is_three_menu=0) |
| [苏黎世联邦理工学院 ETH 博士学位论文](eth-zurich-doctoral-thesis) | `apa` | [ETH Zurich Doctoral Thesis and Appendices 2–3](https://ethz.ch/students/en/doctorate/doctoral-thesis-examination.html) |
| [苏黎世联邦理工学院 CADMO 学位论文](eth-zurich-cadmo-thesis) | `springer-lecture-notes-in-computer-science-alphabetical` | [ETH Zürich CADMO: Thesis Template](https://cadmo.ethz.ch/education/thesis/template.html) |
| [合肥大学优秀毕业设计（论文）概要](hfuu-excellent-thesis-digest) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：4.1 优秀毕业设计（论文）概要格式要求](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [Faraday Discussions 研究论文投稿稿](rsc-faraday-discussions-submission) | `royal-society-of-chemistry` | [Royal Society of Chemistry: Faraday Discussions article template](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/faraday-discussions) |
| [财贸经济 投稿稿](finance-and-trade-economics-cn-submission) | Zotero 中文样式 | [《财贸经济》投稿须知与下载中心](https://cmjj.ajcass.com/CommonBlock/SiteContentList?ChannelID=12767) |
| [《外国经济与管理》投稿稿](foreign-economics-and-management-cn-submission) | `gb-t-7714-2015-author-date` | [上海财经大学期刊社投稿指南与论文模板](https://wjgl.sufe.edu.cn/J/WJGL/Menu/32) |
| [Forum Acusticum 2027 会议论文投稿稿](forum-acusticum-2027) | `ieee` | [Forum Acusticum 2027 official submission templates](https://acoustics27.com/index.php/paper-submission-to-forum-acusticum-2027-proceedings/) |
| [Frontiers Word 兼容 Letter 投稿版](frontiers-word-manuscript) | `frontiers` | [Frontiers official Word templates and author guidelines](https://www.frontiersin.org/Design/zip/Frontiers_Word_Templates.zip) |
| [Frontiers 通用单栏投稿稿](frontiers-manuscript) | `frontiers` | [Frontiers author guidelines and official publication templates](https://www.frontiersin.org/guidelines/author-guidelines) |
| [FSE 研究论文单栏投稿稿](fse-acmsmall-research) | `association-for-computing-machinery` | [ACM FSE 2027 Research Track and official acmsmall submission format](https://conf.researchr.org/track/fse-2027/fse-2027-papers) |
| [复旦大学高等学历继续教育本科生毕业论文（设计）开题报告](fudan-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学高等学历继续教育本科生毕业论文（设计）开题报告官方模板](https://cce.fudan.edu.cn/28/0f/c14108a796687/page.htm) |
| [复旦大学博士／硕士学位论文（2026年6月版）](fudan-graduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [复旦大学博士、硕士学位论文规范（2026.06修订版）](https://gs.fudan.edu.cn/6b/9f/c2806a27551/page.htm) |
| [复旦大学护理学专升本自学考试毕业论文](fudan-nursing-selfstudy-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学护理学专升本自学考试毕业论文官方模板](https://cce.fudan.edu.cn/28/0f/c14108a796687/page.htm) |
| [复旦大学本科毕业论文（数学科学学院）](fudan-undergraduate-math) | `chinese-gb7714-2005-numeric` | [复旦大学数学科学学院 2026 年毕业论文模板](https://math.fudan.edu.cn/2b/0d/c30360a666381/page.htm) |
| [复旦大学本科毕业论文／设计（未来信息创新学院）](fudan-undergraduate-fit) | `china-national-standard-gb-t-7714-2015-numeric` | [未来信息创新学院本科毕业论文（设计）格式规范要求及格式样例](https://fit.fudan.edu.cn/Data/View/5002) |
| [福建师范大学研究生学位论文](fjnu-graduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学研究生院：研究生学位论文基本要求与书写格式（修订）](https://yjsy.fjnu.edu.cn/f5/dd/c4251a194013/page.htm) |
| [福建师范大学艺术硕士学位论文](fjnu-mfa-thesis) | `chicago-notes-bibliography` | [福建师范大学研究生院：艺术硕士规范与专业学位论文模板](https://yjsy.fjnu.edu.cn/15/76/c4249a71030/page.htm) |
| [福建师范大学本科毕业论文](fjnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学本科毕业论文（设计）工作手册与书写规范](https://jwc.fjnu.edu.cn/4f/92/c9648a413586/page.htm) |
| [福建理工大学学术学位研究生实践总结报告](fjut-academic-masters-practice-report) | `gb-t-7714-2025-numeric` | [福建理工大学研究生处官方Word：学术学位研究生实践总结报告](https://yjsc.fjut.edu.cn/2025/1015/c1415a259121/page.htm) |
| [福建理工大学硕士研究生学位论文中期检查表](fjut-masters-thesis-interim) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年正式通知：硕士研究生学位论文中期检查表Word原件](https://yjsc.fjut.edu.cn/2026/0911/c10165a271364/page.htm) |
| [福建理工大学硕士学位论文](fjut-masters-degree-thesis) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年硕士学位论文Word参考模板；2026-09送审通知附件1《格式及要求》](https://yjsc.fjut.edu.cn/2026/0331/c1406a265752/page.htm) |
| [福建理工大学硕士研究生学位论文开题报告](fjut-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年正式通知：硕士研究生学位论文开题报告Word原件](https://yjsc.fjut.edu.cn/2026/1110/c10165a273438/page.htm) |
| [福建理工大学专业学位研究生实践活动资料册](fjut-professional-masters-practice-booklet) | `gb-t-7714-2025-numeric` | [福建理工大学研究生处官方Word：专业学位研究生实践活动资料册](https://yjsc.fjut.edu.cn/2025/1015/c1415a259124/page.htm) |
| [福州大学研究生学位论文（通用）](fzu-general-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [福州大学研究生学位论文规范、封面、声明及盲审要求（2026–2027学年第1批）](https://jgxy.fzu.edu.cn/info/1070/25474.htm) |
| [福州大学法学院硕士学位论文](fzu-law-school-master-thesis) | `china-national-standard-gb-t-7714-2015-note` | [福州大学法学院2026年9月硕士学位论文写作规范](https://law.fzu.edu.cn/fuzhoudaxuefaxueyuanshuoshixueweilunwenxiezuoguifan2026nian9yuexiudingban.pdf) |
| [《模糊系统与数学》研究稿](fuzzy-systems-mathematics-submission) | Zotero 中文样式 | [编辑部 2026 年 4 月征稿简则和编写格式规范](https://mohu.org/zh/%E5%BE%81%E7%A8%BF%E7%AE%80%E5%88%99) |
| [GB/T 7713.3 科技报告](gbt-7713-3-technical-report) | `gb-t-7714-2015-numeric` | [GB/T 7713.3—2014 科技报告编写规则](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=E2BA32B0F5E570E5844A9E7E2D42393F) |
| [中文课程论文（通用）](chinese-general-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: modern-bnu-course-paper](https://typst.app/universe/package/modern-bnu-course-paper/) |
| [中文实验报告（通用）](chinese-general-laboratory-report) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: semi-report](https://typst.app/universe/package/semi-report/) |
| [《地理研究》投稿与终审稿](geographical-research-cn-submission) | Zotero 中文样式 | [《地理研究》2026年最新论文模板及来稿规范](https://www.dlyj.ac.cn/CN/column/item199.shtml) |
| [安徽建筑大学艺术学院毕业实习报告](ahjzu-art-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [03-艺术学院毕业实习报告2024](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [南京晓庄学院电子工程学院毕业设计（论文）外文资料翻译](njxzc-electronics-undergraduate-literature-translation) | `china-national-standard-gb-t-7714-2015-numeric` | [2027届南京晓庄学院电子工程学院附件9：毕业设计（论文）外文资料翻译](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [广东财经大学继续教育学院自考本科毕业论文（设计）开题报告](gdufe-continuing-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027年上半年自考本科毕业论文（设计）·附件5 开题报告模板](https://ae.gdufe.edu.cn/2026/1216/c4855a246845/page.htm) |
| [广东财经大学继续教育学院自考本科毕业论文（设计）](gdufe-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [2027年上半年自考本科毕业论文（设计）·附件4 格式要求及模板](https://ae.gdufe.edu.cn/2026/1216/c4855a246845/page.htm) |
| [广东财经大学理工类本科毕业论文（设计）](gdufe-stem-undergraduate-thesis) | Zotero 中文样式 | [教务处理工类本科毕业论文写作规范及格式模板](https://dlyhjjjxy.gdufe.edu.cn/2025/0515/c11532a219944/page.htm) |
| [广东财经大学本科生实习记录本](gdufe-undergraduate-internship-log) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.gdufe.edu.cn/2026/1020/c4133a244199/page.htm) |
| [广东工业大学本科毕业设计（论文）](gdut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广东工业大学本科生毕业设计（论文）格式规范及样张](https://jwc.gdut.edu.cn/__local/7/47/04/DE5863E84842A35904A682C2BBC_FB62B53E_3ADEF2.pdf#page=16) |
| [广西大学研究生学位论文](gxu-graduate-thesis) | `china-national-standard-gb-t-7714-2025-numeric` | [广西大学研究生手册暨导师手册（2026版）](https://yjsc.gxu.edu.cn/info/1054/4936.htm) |
| [广西科技大学普通本科毕业设计（论文）](gxust-regular-undergraduate-thesis) | Zotero 中文样式 | [科大教发〔2024〕32号 本科毕业设计（论文）规范](https://www.gxust.edu.cn/__local/2/F1/AC/A9347782250547D27D7030D44E1_9DAAA7FF_3541DF.pdf#page=1) |
| [广西大学本科毕业设计（论文）](gxu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [广西大学本科生毕业设计（论文）基本规范要求](https://jwc.gxu.edu.cn/info/1418/3006.htm) |
| [广州城市理工学院课程论文](gcut-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.gcut.edu.cn/2026/0828/c2235a213872/page.htm) |
| [广州商学院高等学历继续教育本科毕业论文（设计）开题报告](gcc-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [广州商学院高等学历继续教育本科毕业论文（设计）开题报告官方模板](https://cec.gcc.edu.cn/tzgg/ac285984222e4170b980e8e6c2fbcede.htm) |
| [广州商学院实验报告册](gcc-experiment-report-booklet) | `china-national-standard-gb-t-7714-2015-numeric` | [教务处公开附件5实验报告模板](https://jxc.gcc.edu.cn/sjjxyxqhz/sysxjx/5b292ec9c9f54907b4642b5d5cf5cd61.htm) |
| [广州华立学院本科生毕业论文（设计）](hualixy-undergraduate-thesis) | Zotero 中文样式 | [广州华立学院本科生毕业论文（设计）书写格式](https://www.hualixy.edu.cn/upload/jwc/contentmanage/article/file/2025/11/6dbde/202511111016539902.pdf#page=14) |
| [广州大学硕士及博士学位论文](gzhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://yjsy.gzhu.edu.cn/jjy_files/xw5.pdf) |
| [广州大学普通本科毕业论文（设计）](gzhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://maths.gzhu.edu.cn/info/1197/4281.htm) |
| [贵州轻工职业技术学院毕业设计（论文）](gzqy-graduation-design) | `gb-t-7714-2015-numeric` | [贵州轻工职业技术学院毕业设计论文维护版](https://typst.app/universe/package/community-gzqy-thesis/) |
| [贵州大学普通本科毕业论文（设计）](gzu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [贵州大学本科生毕业论文（设计）撰写规范](https://aa.gzu.edu.cn/2025/0425/c795a249292/page.htm) |
| [海南师范大学本科毕业论文（设计）](hainnu-undergraduate-thesis) | Zotero 中文样式 | [本科毕业论文（设计）管理办法（2024年修订）附件13–14](https://f.hainnu.edu.cn/2025/0115/20250115112512793.pdf#page=36) |
| [海南师范大学本科毕业论文（设计）开题报告](hainnu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [海南师范大学本科毕业论文（设计）管理办法（2024年修订）附件5](https://f.hainnu.edu.cn/2025/0115/20250115112512793.pdf) |
| [海南热带海洋学院外语类英语本科毕业论文](hntou-english-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件6、16](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院本科毕业论文（设计）](hntou-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件6、14、15](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院本科毕业设计（论文）中期报告](hntou-undergraduate-interim-report) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件5](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院本科毕业设计（论文）开题报告](hntou-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件4](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南大学硕士、博士学位论文](hainanu-graduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学研究生学位论文撰写规范（修订）](https://gs.hainanu.edu.cn/__local/0/8B/C8/0541134A995A9BF2E36CF0819B6_5FD8A57D_2507F2.pdf) |
| [海南大学自学考试本科毕业论文](hainanu-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学继续教育学院：毕业论文（设计）排版打印格式](https://hd.hainanu.edu.cn/jxjy/info/1017/1488.htm) |
| [杭州电子科技大学研究生学位论文](hdu-graduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学研究生学位论文格式要求及2027年学位申请附件](https://grs.hdu.edu.cn/2026/1125/c13270a303193/page.htm) |
| [杭州电子科技大学信息工程学院财会与工商管理类本科毕业论文](hziee-management-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [杭州电子科技大学信息工程学院2027届毕业设计（论文）附件1：财会系、工管系毕业论文模板](https://www.hziee.edu.cn/jwc/2026/0624/c335a31278/page.htm) |
| [杭州电子科技大学信息工程学院理工类本科毕业设计](hziee-stem-undergraduate-design) | `gb-t-7714-2015-numeric` | [杭州电子科技大学信息工程学院2027届毕业设计（论文）附件1：理工类专业毕业设计模板](https://www.hziee.edu.cn/jwc/2026/0624/c335a31278/page.htm) |
| [杭州电子科技大学圣光机学院本科毕业论文（设计）](hdu-itmo-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://itmo.hdu.edu.cn/2026/0520/c12472a295625/page.htm) |
| [杭州电子科技大学会计学院本科毕业论文（设计）](hdu-accounting-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://acc.hdu.edu.cn/2025/1027/c12799a286850/page.htm) |
| [杭州电子科技大学继续教育学院本科毕业论文](hdu-continuing-education-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://con.hdu.edu.cn/2026/1013/c12585a301404/page.htm) |
| [哈尔滨工程大学学术硕博学位论文](hrbeu-academic-graduate-thesis) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学研究生学位论文撰写规范](https://yjsy.hrbeu.edu.cn/2026/0122/c11369a345500/page.htm) |
| [哈尔滨工程大学继续教育与自考本科毕业论文](hrbeu-continuing-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育学士学位论文撰写规范](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [哈尔滨工程大学高等学历继续教育本科毕业论文（设计）开题报告与任务书](hrbeu-continuing-undergraduate-proposal-assignment) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育本科毕业论文（设计）开题报告与任务书官方模板](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [哈尔滨工程大学普通本科毕业论文](hrbeu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学本科撰写规范与本科 LaTeX 参考版式](https://github.com/Li-Wenhui/HeuThesis/tree/001958a57847d43d2cf486f33ccc48e72a10ba41) |
| [哈尔滨工业大学人文社科类博士学位论文](hit-doctor-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨工业大学人文社科类硕士学位论文](hit-master-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨工业大学理工类博士学位论文](hit-doctor-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨工业大学理工类硕士学位论文](hit-master-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨医科大学硕士及博士学位论文](hrbmu-graduate-thesis) | Zotero 中文样式 | [哈尔滨医科大学研究生学位论文撰写指南与当期答辩通知](https://yjsy.hrbmu.edu.cn/info/1030/3555.htm) |
| [哈尔滨理工大学高等学历继续教育本科毕业论文（设计）](hrbust-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨理工大学高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://jxjy.hrbust.edu.cn/2026/1202/c110a109846/page.htm) |
| [哈尔滨理工大学高等学历继续教育本科毕业论文任务书与开题报告](hrbust-continuing-undergraduate-project-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨理工大学高等学历继续教育本科毕业论文任务书与开题报告官方模板](https://jxjy.hrbust.edu.cn/2026/1202/c110a109846/page.htm) |
| [湖南应用技术学院本科毕业设计（论文）](hatu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖南应用技术学院教务处：本科毕业设计（论文）撰写规范及参考格式](https://jwc.hatu.edu.cn/main/upload/202510/16/202510161721102342.pdf#page=33) |
| [湖南应用技术学院本科开题报告书](hatu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南应用技术学院教务处：毕业设计（论文）工作手册附件5](https://jwc.hatu.edu.cn/main/upload/202510/16/202510161721102342.pdf#page=47) |
| [湖北经济学院法商学院外语本科学位论文](hbfs-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [湖北经济学院法商学院文法系正式论文模板，附件7](https://www.hbfs.edu.cn/wyx/81/48/c6864a360776/pagem.htm) |
| [湖北经济学院法商学院外语本科开题报告书](hbfs-english-undergraduate-proposal) | `gb-t-7714-2015-author-date` | [湖北经济学院法商学院文法系2026附件3、4](https://www.hbfs.edu.cn/wyx/81/48/c6864a360776/pagem.htm) |
| [湖北经济学院法商学院毕业实习报告](hbfs-internship-report) | `gb-t-7714-2015-numeric` | [湖北经济学院法商学院文法系：2027届毕业实习附件2](https://www.hbfs.edu.cn/wyx/be/fb/c6864a376571/pagem.htm) |
| [河北师范大学商学院本科毕业论文（设计）开题报告书](hebtu-business-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [官方本科开题报告书 Word 样张](https://sxy.hebtu.edu.cn/a/2025/10/24/4B336DB2EF5849AD917ED149975F1E18.html) |
| [河北师范大学文学院本科毕业论文](hebtu-literature-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [文学院本科生毕业论文格式及相关规范](https://wxy.hebtu.edu.cn/a/2022/05/19/51BF16C46EA84303A6E73B5B7E1DFD15.html) |
| [河北科技师范学院动物科技学院实验报告](hevttc-animal-science-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://dkxy.hevttc.edu.cn/info/1093/1983.htm) |
| [河北师范大学体育学院研究生学位论文开题报告](hebtu-physical-education-graduate-proposal) | `gb-t-7714-2015-numeric` | [2026—2027学年体育学院博士、硕士共用开题报告Word](https://tyxy.hebtu.edu.cn/a/2026/10/26/400A1C51D0E74D7B918A394D123B901E.html) |
| [河北北方学院普通本科毕业论文（设计）](hebeinu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [校本科毕业论文管理办法：附件7、8和15](https://jwc.hebeinu.edu.cn/upload/file/20250104/1735973579624434.pdf#page=40) |
| [河北北方学院本科毕业论文（设计）开题报告](hebeinu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校本科毕业论文手册原样](https://jwc.hebeinu.edu.cn/upload/file/20250104/1735973579624434.pdf#page=17) |
| [河北工业大学研究生学位论文](hebut-graduate-thesis) | Zotero 中文样式 | [河北工业大学研究生学位论文写作指南](https://yjs.hebut.edu.cn/xwgz/glwj3/xfwj/38471bdf947b4049b1ae3f4f1abf7748.htm) |
| [河北工业大学公共管理硕士学位论文](hebut-mpa-thesis) | Zotero 中文样式 | [河北工业大学公共管理硕士学位论文写作指南](https://mpa.hebut.edu.cn/tzgg/665a8e53c7f1402f822f3fee576bd8ab.htm) |
| [河北工业大学本科毕业论文](hebut-undergraduate-thesis) | Zotero 中文样式 | [河北工业大学统招本科毕业设计（论文）写作指南与模板](https://github.com/Kylin233333/HEBUT-Thesis-new/tree/35851787cb82137e442ff6469178adc391d5e8d7) |
| [合肥工业大学课程设计报告](hfut-course-design-report) | `gb-t-7714-2015-numeric` | [清单指定的合肥工业大学学生维护版式](https://typst.app/universe/package/modern-hfut-report/) |
| [合肥工业大学研究生学位论文](hfut-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学研究生学位论文写作规范](https://xwgl.hfut.edu.cn/info/1006/1017.htm) |
| [合肥工业大学本科毕业论文（设计）](hfut-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学本科毕业设计（论文）工作实施细则](https://maths.hfut.edu.cn/info/1065/4439.htm) |
| [河南农业大学本科学位论文](henau-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南农业大学：本科学位论文撰写格式、打印要求](https://xinxi.henau.edu.cn/__local/F/3D/58/1C05BDFF599E61D79D1E357F3BA_96B29535_9D85F.pdf?e=.pdf#page=1) |
| [河南师范大学英语专业语言学方向本科毕业论文](htu-english-linguistics-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院《本科毕业论文模板（语言学方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学英语专业文学方向本科毕业论文](htu-english-literature-undergraduate-thesis) | `modern-language-association` | [河南师范大学外国语学院《本科毕业论文模板（文学方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学英语专业教学研究本科毕业论文](htu-english-action-research-undergraduate-thesis) | `apa` | [河南师范大学外国语学院《本科毕业论文模板（教学研究方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学法语专业本科毕业论文](htu-french-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南师范大学外国语学院《本科毕业论文模板（法语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学日语专业本科毕业论文](htu-japanese-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南师范大学外国语学院《本科毕业论文模板（日语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学俄语专业本科毕业论文](htu-russian-undergraduate-thesis) | `gb-t-7714-2015-note` | [河南师范大学外国语学院《本科毕业论文模板（俄语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学本科毕业论文（设计）开题报告](htu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [河南师范大学教务处：2027届本科毕业论文（设计）工作通知附件1](https://www.htu.edu.cn/teaching/2026/0917/c3251a404656/page.htm) |
| [河南师范大学翻译专业本科翻译实践报告](htu-translation-practice-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院：《翻译专业本科毕业论文模板》，2026年4月](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南大学数学与统计学院本科毕业论文](henu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学数学与统计学院本科生论文格式规范要求（5.7补充终版）](https://github.com/Icey-One/HENU-Bachelor-LaTeX-Template/blob/main/本科生论文格式规范要求(5.7补充终版).pdf) |
| [河南大学物理与电子学院本科毕业论文](henu-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学物理与电子学院学士学位论文撰写规范](https://github.com/davidgao666/HedaBachelorTemplate/blob/master/河南大学物理与电子学院-学士学位论文撰写规范.pdf) |
| [衡阳师范学院硕士学位论文](hynu-masters-thesis) | `chinese-gb7714-2005-numeric` | [衡阳师范学院硕士研究生学位论文撰写规范（2026）](https://msxy.hynu.edu.cn/info/1198/3594.htm) |
| [《遗传》中文投稿稿](hereditas-beijing-cn-submission) | `elsevier-vancouver` | [《遗传》编辑部论文模板](https://www.chinagene.cn/CN/column/column81.shtml) |
| [河西学院经济管理学院本科毕业论文（设计）](hxu-economics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [经济管理学院本科生毕业论文（设计）撰写规范与要求（2024年4月修订）](https://jgxy.hxu.edu.cn/info/1178/3245.htm) |
| [HICSS 初审与会议终稿](hicss-proceedings) | `apa` | [HICSS Author Instructions and Initial/Final Format Specifications](https://hicss.hawaii.edu/authors/) |
| [香港大学文学与文化研究硕士学位论文](hku-malcs-dissertation) | `modern-language-association` | [HKU MALCS Guidelines on the Presentation of Dissertations](https://complit.hku.hk/malcs/download/Guidelines%20on%20the%20Presentation%20of%20Dissertation%20Portfolio%20Individual%20Project.pdf) |
| [香港科技大学研究型研究生学位论文](hkust-research-postgraduate-thesis) | `apa` | [HKUST Graduate School: Guidelines on Thesis Preparation](https://fytgs.hkust.edu.hk/academics/Academic-Regulations-and-Requirements/Handbook-for-Research-Postgraduate-Studies/guidelines-thesis-preparation) |
| [湖南城市学院本科毕业设计开题报告书](hncu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南城市学院教务处：学生毕业设计（论文）开题报告书](https://jwc.hncu.edu.cn/info/1114/1861.htm) |
| [湖南第一师范学院计算机类课程设计报告](hnfnu-computing-course-design-report) | `gb-t-7714-2015-numeric` | [湖南第一师范学院计算机学院：课程设计管理规定附录写作规范](https://itd.hnfnu.edu.cn/info/1068/2377.htm) |
| [河南工业贸易职业学院粮食工程岗位实习报告](hngm-grain-internship-report) | `gb-t-7714-2015-numeric` | [河南工业贸易职业学院粮食工程学院：岗位实习报告撰写格式](https://www.hngm.edu.cn/lsgcxy/info/1061/1706.htm) |
| [湖南工学院本科毕业设计（论文）开题报告](hnit-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南工学院教务处：2027届及后期开题报告附表二](https://www.hnit.edu.cn/jwc/info/1064/12245.htm) |
| [河海大学研究生学位论文](hhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [河海大学学位论文编写格式规定及最新版学术与专业学位模板](https://hyxy.hhu.edu.cn/2021/0512/c15617a223494/page.htm) |
| [河海大学理工科本科毕业论文](hhu-undergraduate-stem) | Zotero 中文样式 | [河海大学本科毕业设计（论文）基本规范（理工科）及正式附件](https://hyxy.hhu.edu.cn/_upload/article/files/ae/77/2b8ef6ef424089223af47de3c858/2985c7ba-3b82-4045-9dd1-9f8dffbb3ca2.pdf) |
| [香港理工大学研究型研究生学位论文](polyu-rpg-thesis) | `apa` | [PolyU 2026/27 RPG Handbook – Regulations on Format and Presentation](https://www.polyu.edu.hk/gs/rpghandbook/ref-regulations-format-thesis/) |
| [HPCA 2027 论文投稿稿](hpca-2027-research) | `springer-lecture-notes-in-computer-science-alphabetical` | [HPCA 2027 official formatting guidelines and sample manuscript](https://conf.researchr.org/track/hpca-2027/hpca-2027-main-conference/) |
| [怀化职业技术学院岗位实习报告](hhvtc-vocational-position-internship-report) | `gb-t-7714-2015-numeric` | [教务处《岗位实习手册》第46–48页学生岗位实习报告](https://jwc.hhvtc.com.cn/column/zlxz/content/1523407448825914.shtml) |
| [怀化职业技术学院学生岗位实习周报表与月报表](hhvtc-vocational-position-internship-periodic) | `gb-t-7714-2015-numeric` | [教务处《岗位实习手册》第16页和第40页岗位实习周报表及月报表](https://jwc.hhvtc.com.cn/column/zlxz/content/1523407448825914.shtml) |
| [黄河交通学院继续教育毕业实习报告](zjtu-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [黄河交通学院继续教育学院2026届高起专毕业通知附件1](https://jxjyxy.zjtu.edu.cn/content/ggtz/202601/1247.html) |
| [黄山学院经济管理学院毕业实习报告](hsu-economics-management-graduation-internship-report) | `gb-t-7714-2025-numeric` | [黄山学院经济管理学院2027届毕业实习工作方案：附件4毕业实习报告](https://jg.hsu.edu.cn/2026/1026/c3693a218087/page.psp) |
| [华侨大学普通本科毕业论文](hqu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华侨大学普通本科毕业论文工作管理办法与现行封面](https://jwc.hqu.edu.cn/info/1147/32144.htm) |
| [华中农业大学学士学位论文](hzau-undergraduate-thesis) | Zotero 中文样式 | [华中农业大学学位（毕业）论文撰写规范（自然科学类）、学校本科工作手册](https://bksy.hzau.edu.cn/info/1043/4504.htm) |
| [华中科技大学学术学位论文](hust-academic-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [华中科技大学研究生院 校研〔2009〕39号撰写规定](https://gs.hust.edu.cn/info/1022/1027.htm) |
| [湖北医药学院本科毕业论文（设计）开题报告](hbmu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖北医药学院本科毕业论文工作管理办法附件2](https://dylcxy.hbmu.edu.cn/_upload/article/files/1e/5c/788ed8a347b7927763021192fecb/cec8f407-e104-4bfc-9558-bd05d1c309a5.pdf#page=5) |
| [泉州师范学院人文社科类专业硕士学位论文开题报告](qztc-humanities-professional-masters-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [泉州师范学院2026年硕士学位论文开题报告附件1](https://www.qztc.edu.cn/yjsc/_t62/2026/1016/c1506a295921/page.htm) |
| [湖南工程学院2026届非卓越理工本科毕业设计（论文）](hnie-2026-regular-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [XurongLiu：按湖南工程学院2026届非卓越理工原规范编写的LaTeX模板](https://github.com/XurongLiu/HNIE-Thesis-LaTeX-Template) |
| [湖南师范大学自然科学硕博学位论文](hunnu-natural-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [湖南师范大学社会科学硕博学位论文](hunnu-social-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [湖南三一工业职业技术学院高职毕业设计](sany-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [教务处2026届毕业设计标准（机电一体化技术专业、应用英语专业）含成果真样](https://jwc.sanyedu.com/html/jwc/shijianjiaoxue/biyesheji/2102922582103265281.html) |
| [湖南科技大学大学生创新训练计划项目申请书](hnust-innovation-training-application) | `gb-t-7714-2015-numeric` | [湖南科技大学2026大学生创新创业训练计划申报与结题官方通知](https://cxcyxy.hnust.edu.cn/cxcysj/dxscxcyxljh/75a78e7dce424ebc8e6fa6c61cb4cea7.htm) |
| [湖南科技大学大学生创新创业训练项目结题报告](hnust-innovation-training-final) | `gb-t-7714-2015-numeric` | [湖南科技大学2026大学生创新创业训练计划申报与结题官方通知](https://cxcyxy.hnust.edu.cn/cxcysj/dxscxcyxljh/75a78e7dce424ebc8e6fa6c61cb4cea7.htm) |
| [湖南工商大学本科生学年论文（课程设计）](hutb-academic-year-course-report) | `gb-t-7714-2015-numeric` | [湖南工商大学教务处：学年论文（课程设计）格式规范](https://jwc.hutb.edu.cn/xzzx/sjjx1/content_64566) |
| [湖南工商大学高等学历继续教育本科毕业生学士学位论文](hutb-continuing-undergraduate-degree-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南工商大学高等学历继续教育本科毕业生学士学位论文官方模板与撰写规范](https://sce.hutb.edu.cn/xxzx/xjxw/content_79009) |
| [湖南工商大学高等学历继续教育本科毕业生学士学位论文开题报告](hutb-continuing-undergraduate-degree-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南工商大学高等学历继续教育本科毕业生学士学位论文开题报告官方模板](https://sce.hutb.edu.cn/xxzx/xjxw/content_79009) |
| [湖南工商大学本科实习报告](hutb-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [湖南工商大学教务处：毕业、认知实习报告规范及原样](https://jwc.hutb.edu.cn/tzgg/content_65890) |
| [湖南工商大学本科毕业论文（设计）](hutb-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖南工商大学本科生毕业论文管理规范汇总及撰写样式](https://pjb.hutb.edu.cn/zljk/zlbz/content_83887) |
| [湖南工商大学本科毕业论文（设计）开题报告](hutb-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南工商大学本科毕业论文管理规范汇总：毕业论文（设计）开题报告](https://pjb.hutb.edu.cn/zljk/zlbz/content_83887) |
| [湖南大学专业硕士学位论文](hnu-professional-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学研究生学位论文或实践成果撰写规范](https://arch.hnu.edu.cn/info/1339/5544.htm) |
| [湖南大学大理类本科毕业论文（设计）](hnu-stem-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学本科毕业论文大理类撰写规范与样张](https://github.com/XayahSuSuSu/Latex-HNUThesisTemplate/tree/a8ccd793c18f2ecd735bd7741b21603dab044155/specification) |
| [湖南艺术职业学院高职毕业设计中期检查报告](arthn-vocational-graduation-midterm-report) | `gb-t-7714-2015-numeric` | [艺教通〔2025〕026号校教务处 2026 届高职毕业设计通知附件 10](https://jwc.arthn.com/2025_11/07_12/content-39507.html) |
| [湖南艺术职业学院高职毕业设计成果材料](arthn-vocational-graduation-project-materials) | `gb-t-7714-2015-numeric` | [艺教通〔2025〕026号校教务处 2026 届高职毕业设计通知附件 3-6](https://jwc.arthn.com/2025_11/07_12/content-39507.html) |
| [华中科技大学计算机课程设计报告](hust-cs-course-design-report) | `gb-t-7714-2015-numeric` | [清单指定的学生维护版式 modern-hust-cs-report](https://typst.app/universe/package/modern-hust-cs-report/) |
| [湖州学院本科毕业论文（设计）](hzuc-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖州学院2027届毕业论文工作材料：校发规范及过程材料模板](https://jwc.zjhzu.edu.cn/2026/1028/c1804a45986/page.htm) |
| [湖州学院本科毕业论文（设计）开题报告](hzuc-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [湖州学院2027届毕业论文工作材料：校发规范及过程材料模板](https://jwc.zjhzu.edu.cn/2026/1028/c1804a45986/page.htm) |
| [湖州学院本科生毕业实习报告](hzuc-undergraduate-internship-report) | `gb-t-7714-2025-numeric` | [湖州学院教务处2027届本科毕业实习材料，附件7《湖州学院本科生毕业实习报告》Word](https://jwc.zjhzu.edu.cn/2026/1125/c669a46967/page.htm) |
| [《湿法冶金》投稿稿](hydrometallurgy-of-china-cn-submission) | `chinese-gb7714-2005-numeric` | [《湿法冶金》编辑部2026-11官方投稿模板](https://sfyj.cbpt.cnki.net/portal) |
| [ICALP 2027 Track A 匿名稿](icalp-2027-track-a-review) | `ieee` | [ICALP 2027 Track A Submission Guidelines](https://2027.icalp.org/track-a/) |
| [ICIS 2026 会议论文](icis-2026-conference-paper) | `apa` | [ICIS 2026 official initial submission and camera-ready revision templates](https://icis2026.aisconferences.org/submissions/paper-templates-pcs-guide-for-authors/) |
| [ICLR 2027 会议论文](iclr-2027) | `apa` | [ICLR 2027 official author guidelines and conference author kit](https://iclr.cc/Conferences/2027/AuthorGuidelines) |
| [ICML 2027 双栏论文](icml-2027) | `apa` | [ICML 2027 Author Instructions and official style package](https://icml.cc/Conferences/2027/AuthorInstructions) |
| [IEEE Access 双栏稿件](ieee-access) | `ieee` | [IEEE Access Guide and official Word template](https://ieeeaccess.ieee.org/authors/preparing-your-article/) |
| [IEEE Computer Society 双栏会议投稿稿](ieee-compsoc-conference) | `ieee` | [IEEE S&P 2027 call and required IEEEtran 1.8b Computer Society format](https://sp2027.ieee-security.org/cfpapers.html) |
| [IEEE ICASSP 双栏论文](icassp-spconf-conference) | `ieee` | [IEEE ICASSP 2027 official paper kit](https://cmsworkshops.com/ICASSP2027/TempDev/papers/paper_kit.php) |
| [IEEE ICME 2027 会议论文](ieee-sps-ieeeconf-icme) | `ieee` | [ICME 2027 Initial Author Instructions and IEEE SPS conference template](https://2027.ieeeicme.org/authors/initial-author-instructions) |
| [IEEE VGTC TVCG 期刊专刊长文投稿稿](ieee-vgtc-tvcg-journal-track) | `ieee` | [IEEE VGTC TVCG Journal Track formatting guidelines](https://tc.computer.org/vgtc/publications/journal/) |
| [IEEE VIS 2027 VGTC 会议短文](ieee-vis-vgtc-short) | `association-for-computing-machinery` | [IEEE VIS 2027 Short Papers and VGTC Conference Formatting Guidelines](https://ieeevis.org/year/2027/info/call-participation/shortpapers/) |
| [IEEE/CVF 计算机视觉会议 论文](cvf-conference-paper) | `ieee` | [CVPR 2027 official author kit and guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) |
| [IEEEtran 单栏投稿稿](ieee-draftclsnofoot) | `ieee` | [IEEEtran official class and author guide](https://www.michaelshell.org/tex/ieeetran/) |
| [IEEEtran 双栏会议论文](ieee-conference) | `ieee` | [IEEE Author Center conference templates and IEEEtran conference class](https://conferences.ieeeauthorcenter.ieee.org/write-your-paper/authoring-tools-and-templates/) |
| [IFAC 技术会议论文](ifac-technical-meeting-paper) | `elsevier-harvard` | [IFAC official technical meeting Author Guide and ifacconf package](https://ifac-control.org/conferences/author-guide/) |
| [IJCAI-27 双栏会议论文](ijcai-27) | `elsevier-harvard` | [IJCAI 2027 official author kit](https://ijcai.org/authors_kit/) |
| [IJIMAI 研究论文投稿稿](ijimai-research-article-submission) | `ieee` | [IJIMAI official author guidelines and Typst article layout](https://drupal.ijimai.org/journal/author-guidelines) |
| [帝国理工学院研究型学位论文](imperial-research-degree-thesis) | `apa` | [Imperial College Research Degrees Thesis Submission Checklist](https://www.imperial.ac.uk/media/imperial-college/administration-and-support-services/registry/academic-governance/public/academic-policy/research-degree-examinations/Thesis-Submission-Checklist.pdf) |
| [内蒙古艺术学院本科毕业设计（创作）开题报告](imac-undergraduate-creative-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://jwc.imac.edu.cn/u/cms/www.jwc/202310/181520546nzg.pdf#page=17) |
| [内蒙古艺术学院本科毕业论文开题报告](imac-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://jwc.imac.edu.cn/u/cms/www.jwc/202310/181520546nzg.pdf#page=11) |
| [内蒙古工业大学本科毕业论文（设计）](imut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教字〔2019〕47号《本科生毕业设计说明书（论文）撰写规范（修订）》](https://jwch.imut.edu.cn/info/1038/1978.htm) |
| [内蒙古大学本科毕业论文](imu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [内大教字〔2024〕98号附件1：内蒙古大学本科毕业论文（设计）撰写规范](https://uaa.imu.edu.cn/info/1029/1235.htm) |
| [内蒙古大学本科毕业论文（设计）开题报告记录单](imu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://uaa.imu.edu.cn/__local/A/4C/6D/22FE1372B2FD6DF3F68CEB676CA_D07086E2_EE658.pdf#page=15) |
| [防灾科技学院本科毕业论文（设计）](cidp-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处2026届毕设通知附件及撰写规范](https://dean.cidp.edu.cn/info/1040/8164.htm) |
| [International Journal of Theoretical and Applied Finance 投稿稿](world-scientific-ijtaf-submission) | `chicago-author-date` | [World Scientific: IJTAF instructions for typesetting manuscripts](https://worldscientific.com/sda/1037/ws-ijtaf.pdf) |
| [Interspeech 2027 会议论文](interspeech-2027) | `ieee` | [Interspeech 2027 Paper Kit and author instructions](https://interspeech2027.org/for_authors/prepare-a-submission/) |
| [IOP Publishing 通用 LaTeX 期刊投稿版](iop-journal-latex) | `institute-of-physics-numeric` | [IOP Publishing iopjournal template (publisher-authored Overleaf sample)](https://www.overleaf.com/latex/templates/template-for-iop-publishing-journals/dbftskdgszdz) |
| [JACoW 双栏会议论文](jacow-proceedings-paper) | `ieee` | [JACoW Author Templates and Style Guides](https://www.jacow.org/Authors/Templates) |
| [《Journal of Artificial Intelligence Research》投稿稿](jair-research-article-submission) | `chicago-author-date` | [JAIR current Author Kit and manuscript submission rules](https://jair.org/index.php/jair/about/submissions#formatting-submission) |
| [《美国医学会杂志》原创研究论文投稿稿](jama-original-investigation-submission) | `american-medical-association` | [JAMA Instructions for Authors](https://jamanetwork.com/journals/jama/pages/instructions-for-authors/) |
| [江南大学设计学院本科毕业论文（设计）](jiangnan-design-school-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江南大学设计学院毕业论文（设计）模板](https://sodcn.jiangnan.edu.cn/info/1020/2327.htm) |
| [江苏海事职业技术学院经济管理学院学生岗位实习报告](jmi-business-vocational-internship-report) | `gb-t-7714-2015-numeric` | [江苏海事职业技术学院经济管理学院2026届岗位实习通知附件7](https://jg.jmi.edu.cn/a2/60/c1629a107104/page.htm) |
| [江苏海事职业技术学院创新创业学院岗位实习报告](jmi-innovation-vocational-internship-report) | `gb-t-7714-2015-numeric` | [江苏海事职业技术学院创新创业学院2027届实习通知附件13](https://scxy.jmi.edu.cn/bc/f7/c3909a113911/page.htm) |
| [江苏大学硕士、博士学位论文](jsu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江苏大学研究生院研究生学位论文撰写格式要求](https://yjsy.ujs.edu.cn/__local/C/84/B8/DC94BB722F487D557358252B146_2EC72683_4DEDB.pdf) |
| [江苏科技大学研究生学位论文](just-graduate-thesis) | Zotero 中文样式 | [江苏科技大学研究生院学位论文撰写要求及格式规范](https://yjsb.just.edu.cn/2014/0510/c7143a67880/page.htm) |
| [江苏科技大学理工类本科毕业设计（论文）](just-stem-undergraduate) | Zotero 中文样式 | [江苏科技大学本科毕业设计（论文）撰写规范（理工类）与维护样稿](https://github.com/huangwb8/ChineseResearchLaTeX/issues/40) |
| [江苏建筑职业技术学院终身教育学院专科毕业实习报告](jsviat-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [终身教育学院2026年专科实习报告撰写要求及附件 Word](https://cjxy.jsviat.edu.cn/_t32/2026/0114/c665a151582/page.htm) |
| [江西中医药大学实验报告](jxutcm-laboratory-report) | `gb-t-7714-2015-numeric` | [江西中医药大学教务处：实验教学管理规定附件4](https://jwc.jxutcm.edu.cn/__local/B/96/F5/F6487349B282885EBA43B523539_51B220AF_11E706.pdf#page=11) |
| [江西工程学院本科实验报告](jxue-undergraduate-lab-report) | `gb-t-7714-2015-numeric` | [江西工程学院实验实训中心：实验教学资料工作标准及附件1](https://sysxzx.jxue.edu.cn/2026/0119/c527a44115/page.htm) |
| [江西财经大学硕士学位论文](jxufe-master-thesis) | `folia-morphologia` | [江西财经大学博士、硕士学位论文撰写规范](https://grs.jxufe.edu.cn/news-show-3761.html) |
| [江西理工大学本科毕业论文（设计）开题报告](jxust-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [江西理工大学2026届毕业论文（设计）相关表格（所附学校原件附件3）](https://github.com/huangwb8/ChineseResearchLaTeX/issues/49) |
| [江西理工大学本科毕业论文（设计）](jxust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西理工大学2026届毕业论文（设计）学校原件（附件5、6）](https://github.com/huangwb8/ChineseResearchLaTeX/issues/49) |
| [吉林农业大学研究生学位论文](jlau-graduate-thesis) | `gb-t-7714-2015-numeric` | [吉林农业大学研究生学位论文写作规范（2026年1月）](https://tdxl.jlau.edu.cn/article/FIEL0Tsy4j) |
| [吉林外国语大学汉学院本科开题报告表](jisu-chinese-studies-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [吉林外国语大学汉学院本科毕业论文指导手册，附件五](https://jyxy.jisu.edu.cn/__local/E/3C/C4/1311C5171E9C5E11685B2C06FD4_28BD9369_E316E.pdf#page=39) |
| [吉林大学生物基础实验报告](jlu-basic-biology-lab-report) | `gb-t-7714-2015-numeric` | [吉林大学生物基础国家级实验教学示范中心《学生实验报告要求》](https://swzx.jlu.edu.cn/info/1007/5739.htm) |
| [吉林大学硕士学位论文](jlu-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [吉林大学研究生院学位论文撰写及装帧规范](https://yjsy.jlu.edu.cn/xzzq.htm) |
| [暨南大学研究生课程论文](jnu-graduate-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [暨南大学艺术学院2026研究生课程论文模板及撰写格式](https://arts.jnu.edu.cn/2026/0528/c10801a856291/page.htm) |
| [暨南大学硕士和博士学位论文](jnu-graduate-thesis) | Zotero 中文样式 | [暨南大学研究生学位论文格式要求及硕博士首页样式](https://gs.jnu.edu.cn/2016/0419/c11870a131006/page.psp) |
| [暨南大学文学院师范教育实习报告](jnu-teacher-education-practicum-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [暨南大学文学院师范教育实习周记](jnu-teacher-education-practicum-weekly-log) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [暨南大学高等教育自学考试本科毕业论文](jnu-self-exam-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2026年下半年自学考试本科毕业论文格式规范（附件8）](https://jyxy.jnu.edu.cn/2026/0409/c28105a853255/page.htm) |
| [暨南大学文学院师范教育实习教学设计](jnu-teacher-education-lesson-design) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [暨南大学本科实验报告（A4 纵向）](jnu-undergraduate-laboratory-report-a4) | `china-national-standard-gb-t-7714-2015-numeric` | [暨南大学教务处本科实验报告专用纸（A4 纵向）](https://jwc.jnu.edu.cn/2021/0313/c6758a601041/page.htm) |
| [暨南大学本科毕业论文（设计）](jnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2027届本科毕业论文撰写规范及原始模板](https://zhjw.jnu.edu.cn/2026/1102/c7164a865867/page.htm) |
| [《Journal of Machine Learning Research》投稿稿](jmlr-research-article-submission) | `chicago-author-date` | [JMLR formatting instructions and official jmlr2e manuscript source](https://jmlr.org/format/format.html) |
| [Journal of Algebra and Its Applications 投稿稿](world-scientific-jaa-submission) | `springer-mathphys-brackets` | [World Scientific official Journal of Algebra and Its Applications LaTeX layout instructions](https://worldscientific.com/sda/1037/ws-jaa.pdf) |
| [《应用科学学报》投稿稿](journal-of-applied-sciences-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《应用科学学报》编辑部投稿规范与模板](https://www.jas.shu.edu.cn/CN/column/item602.shtml) |
| [《北京航空航天大学学报》投稿稿](journal-beihang-university-cn-submission) | `gb-t-7714-2015-numeric` | [《北京航空航天大学学报》编辑部征稿简则](https://bhxb.buaa.edu.cn/Journalx_bhxb/basicinfo/viewHtmlFile.action?id=8) |
| [《北京体育大学学报》投稿稿](beijing-sport-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《北京体育大学学报》官方投稿须知](https://bjtd.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《建筑结构学报》中文投稿稿](journal-building-structures-cn-submission) | `gb-t-7714-2015-numeric` | [《建筑结构学报》论文排版要求及附载模板](https://files.sciconf.cn/upload/file/20240617/20240617141407_32950.pdf) |
| [《中南大学学报（自然科学版）》投稿稿](central-south-university-natural-science-cn-submission) | Zotero 中文样式 | [《中南大学学报（自然科学版）》来稿须知](https://tougao.csu.edu.cn/journalx_xb/basicinfo/viewHtmlFile.action?id=8) |
| [《煤炭学报》投稿稿](journal-of-china-coal-society-submission) | `gb-t-7714-2015-numeric` | [《煤炭学报》编辑部投稿须知](https://mtxb.cbpt.cnki.net/EditorB2N/PromptPageInfo.aspx?c=1&t=v) |
| [《中文信息学报》投稿稿](jcip-cn-submission) | Zotero 中文样式 | [中文信息学报正刊投稿模板与2026参考文献规范](https://jcip.cipsc.org.cn/download-center) |
| [《计算机应用》正刊 PDF 初投稿](joca-cn-pdf-initial-submission) | Zotero 中文样式 | [《计算机应用》正刊 2026 作者投稿模板](https://www.joca.cn/CN/column/column9.shtml) |
| [计算机研究与发展投稿稿](crad-cn-submission) | Zotero 中文样式 | [《计算机研究与发展》编辑部正刊模板](https://crad.ict.ac.cn/ziliaoxiazai) |
| [《计算机辅助设计与图形学学报》投稿稿](jcad-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [编辑部论文写作模板与投稿指南](https://www.jcad.cn/news/185) |
| [《密码学报（中英文）》中文投稿稿](jcr-cryptologic-research-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《密码学报》当前投稿须知及同版中文 LaTeX 样张](https://www.jcr.cacrnet.org.cn/CN/column/column10.shtml) |
| [《数据采集与处理》中文投稿稿](data-acquisition-and-processing-cn-submission) | `gb-t-7714-2015-numeric` | [编辑部：英文长摘要、关键词及 Highlights 写作提示](https://sjcj.nuaa.edu.cn/sjcjycl/news/view/20260317090452001) |
| [《东华大学学报（自然科学版）》投稿稿](donghua-university-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [东华大学学报（自然科学版）编辑部《稿件模板2026》](https://dhdz.cbpt.cnki.net/portal) |
| [《电子与信息学报》匿名投稿](jeit-cn-review-submission) | `gb-t-7714-2015-numeric` | [《电子与信息学报》编辑部投稿指南和投稿细则](https://www.jeit.ac.cn/news/zhinan.htm) |
| [《金融研究》投稿稿](journal-financial-research-cn-double-blind-submission) | Zotero 中文样式 | [《金融研究》编辑部投稿体例](https://www.jryj.org.cn/CN/column/column3.shtml) |
| [《哈尔滨工业大学学报》中文投稿稿](journal-of-hit-cn-submission) | `gb-t-7714-2015-numeric` | [哈尔滨工业大学学术期刊中心：《哈尔滨工业大学学报》投稿要求](https://jc.hit.edu.cn/2023/1201/c18701a335738/page.htm) |
| [《河南农业大学学报》投稿稿](henan-agricultural-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《河南农业大学学报》编辑部投稿稿格式模板](https://nnxb.cbpt.cnki.net/portal) |
| [《河南师范大学学报（自然科学版）》投稿稿](htu-natural-science-journal-submission) | `gb-t-7714-2015-numeric` | [《河南师范大学学报（自然科学版）》投稿需知](https://www.htu.edu.cn/nature/tgxz/list.htm) |
| [《河南科技大学学报（自然科学版）》投稿稿](haust-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [《河南科技大学学报（自然科学版）》编辑部投稿稿格式模板](https://lygx.cbpt.cnki.net/portal/journal/portal/client/news/LYGX_98b47930-5e45-4f40-8d24-47949651169e) |
| [《河南工业大学学报（社会科学版）》投稿稿](haut-journal-social-sciences-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《河南工业大学学报（社会科学版）》编辑部投稿稿格式模板](https://zzgz.cbpt.cnki.net/portal/journal/portal/client/download/zzgz_31c34a3d-9f23-4456-80ca-f5001b2a0180) |
| [《中国图象图形学报》投稿稿](cjig-cn-submission) | Zotero 中文样式 | [《中国图象图形学报》现行撰稿要求与官方2026体例](https://www.cjig.cn/zh/info/13448/) |
| [《红外与毫米波学报》投稿稿](jimw-cn-submission) | Zotero 中文样式 | [《红外与毫米波学报》编辑委员会征稿简则](https://journal.sitp.ac.cn/hwyhmb/hwyhmbcn/site/menu/20090104132528001) |
| [《集成电路与嵌入式系统》投稿稿](journal-integrated-circuits-embedded-systems-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《集成电路与嵌入式系统》编辑部正式投稿稿模板](https://jices.buaa.edu.cn/xzzx.htm) |
| [《吉林大学学报（工学版）》投稿稿](jilin-university-engineering-journal-cn-submission) | Zotero 中文样式 | [《吉林大学学报（工学版）》编辑部公开稿约和稿件模板](https://xbgxb.jlu.edu.cn/cn/newsInfo/597/0) |
| [《中国图书馆学报》投稿稿](journal-library-science-china-cn-submission) | `gb-t-7714-2015-numeric` | [《中国图书馆学报》编辑部投稿指南](https://www.jlis.cn/jtlsc/ch/first_menu.aspx?parent_id=20080416210958001) |
| [《Journal of Management Information Systems》投稿稿](jmis-research-submission) | `journal-of-management-information-systems` | [Journal of Management Information Systems Information for Contributors](https://www.jmis-web.org/info-for-contributors) |
| [《管理科学学报》投稿稿](journal-management-sciences-china-cn-blind-submission) | `gb-t-7714-2015-numeric` | [天津大学《管理科学学报》编辑部投稿指南](https://jmsc.tju.edu.cn/jmsc/site/menu/20070624153255001) |
| [《数学杂志》（武汉大学）中文投稿稿](whu-journal-of-mathematics-cn-submission) | `gb-t-7714-2015-numeric` | [《数学杂志》投稿须知及中英文模板](https://sxzz.whu.edu.cn/sxzz/ch/common_item.aspx?menu_id=20120428142122001&parent_id=20120428114816001) |
| [《华北电力大学学报（自然科学版）》投稿稿](ncepu-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [《华北电力大学学报（自然科学版）》编辑部投稿稿格式模板](https://hbdl.cbpt.cnki.net/portal/journal/portal/client/download/HBDL_54253c13-816a-4cda-85b4-048f7444fa78) |
| [《华北水利水电大学学报（自然科学版）》投稿稿](north-china-water-resources-electric-power-journal-cn-submission) | `gb-t-7714-2025-numeric` | [《华北水利水电大学学报（自然科学版）》编辑部现行投稿规范与模板](https://hbsl.cbpt.cnki.net/portal/journal/portal/client/news/ba6bd16404d974c6e52f27348b84b79b) |
| [《护理学杂志》护理研究投稿稿](journal-of-nursing-science-cn-blind-submission) | `gb-t-7714-2015-numeric` | [同济医学院《护理学杂志》编辑部稿约](https://hlxzz.tjh.com.cn/ch/first_menu.aspx?parent_id=20170607041215097) |
| [《心理科学》投稿稿](journal-of-psychological-science-cn-submission) | Zotero 中文样式 | [《心理科学》官方投稿须知](https://jps.ecnu.edu.cn/CN/column/column3.shtml) |
| [《公共管理学报》投稿稿](journal-of-public-management-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《公共管理学报》现行投稿须知](https://gggl.cbpt.cnki.net/portal/) |
| [《数量经济技术经济研究》投稿稿](journal-quantitative-technical-economics-cn-submission) | `gb-t-7714-2015-author-date` | [《数量经济技术经济研究》官方投稿须知与体例](https://www.jqte.net/sljjjsjjyj/ch/index.aspx) |
| [《泥沙研究》投稿稿](journal-sediment-research-cn-submission) | `gb-t-7714-2025-numeric` | [《泥沙研究》编辑部现行投稿模板](https://nsyj.cbpt.cnki.net/portal) |
| [《上海交通大学学报》投稿稿](journal-shanghai-jiaotong-university-cn-submission) | `gb-t-7714-2015-numeric` | [上海交通大学学报编辑部 2026 年投稿模板](https://xuebao.sjtu.edu.cn/fileup/1006-2467/ITEM/20260330091011.doc) |
| [《沈阳农业大学学报》投稿稿](journal-of-syau-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《沈阳农业大学学报》编辑部投稿规范与模板](https://syny.cbpt.cnki.net/portal) |
| [《船舶力学》论文投稿](journal-of-ship-mechanics-submission) | Zotero 中文样式 | [《船舶力学》官网下载中心置顶论文模板](https://cblx.cbpt.cnki.net/portal/journal/portal/client/index) |
| [《信号处理》投稿稿](signal-processing-cn-submission) | Zotero 中文样式 | [《信号处理》投稿指南及论文模板](https://signal.ejournal.org.cn/xiazaizhongxin) |
| [《软件学报》中文投稿稿](journal-of-software-cn-submission) | `gb-t-7714-2015-numeric` | [《软件学报》作者指南及排版样例2025年版](https://www.jos.org.cn/jos/site/menu/20210909102616001?id=20210909102616001) |
| [《西南交通大学学报》投稿稿](journal-southwest-jiaotong-university-cn-submission) | Zotero 中文样式 | [《西南交通大学学报》编辑部公开稿约和稿件模板](https://xnjdxb.swjtu.edu.cn/news/tougaozhinan.htm) |
| [《统计软件杂志》论文投稿稿](journal-of-statistical-software-article) | `chicago-author-date-17th-edition` | [Journal of Statistical Software official article template and style guide](https://www.jstatsoft.org/style) |
| [《地层学杂志》投稿稿](journal-of-stratigraphy-cn-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [《地层学杂志》编辑部投稿稿格式模板](https://dcxz.cbpt.cnki.net/portal) |
| [中山大学学报（社会科学版）人文学科投稿稿](sysu-journal-humanities-footnote-submission) | Zotero 中文样式 | [中山大学学报（社会科学版）投稿须知](https://xuebaosk.sysu.edu.cn/zh/info/10660/) |
| [中山大学学报（社会科学版）社会科学投稿稿](sysu-journal-social-science-author-date-submission) | Zotero 中文样式 | [中山大学学报（社会科学版）投稿须知](https://xuebaosk.sysu.edu.cn/zh/info/10660/) |
| [《系统工程学报》投稿稿](journal-of-systems-engineering-cn-submission) | Zotero 中文样式 | [天津大学《系统工程学报》编辑部LaTeX排版要求](https://jse.tju.edu.cn/ch/first_menu.aspx?parent_id=20070624153439001) |
| [《Journal of the Association for Information Systems》投稿稿](jais-research-submission) | `apa-6th-edition` | [JAIS initial submission format and author style guide](https://aisel.aisnet.org/jais/format.html) |
| [《情报学报》投稿稿](jcst-information-science-cn-submission) | Zotero 中文样式 | [中国科学技术信息研究所《情报学报》投稿要求及论文模板](https://qbxb.istic.ac.cn/Journalx_qbxb/basicinfo/viewHtmlFile.action?id=23) |
| [《天津大学学报（自然科学与工程技术版）》中文投稿稿](tju-natural-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [天津大学学报作者园地：《论文模板》](https://xbzrb.tju.edu.cn/#/DocumentList?ColumnId=7) |
| [《同济大学学报（自然科学版）》投稿稿](tongji-university-natural-science-cn-submission) | Zotero 中文样式 | [《同济大学学报（自然科学版）》编辑部公开稿约和稿件模板](https://tjxb.tongji.edu.cn/lwzxmb.htm) |
| [《交通运输工程学报》投稿](journal-traffic-and-transportation-engineering-cn-submission) | Zotero 中文样式 | [《交通运输工程学报》征稿启事与投稿模板](https://transport.chd.edu.cn/news/zgqs.htm) |
| [《清华大学学报（自然科学版）》投稿稿](tsinghua-natural-sciences-journal-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《清华大学学报（自然科学版）》2026征稿简则](https://jst.tsinghuajournals.com/CN/column/column11.shtml) |
| [《济南大学学报（自然科学版）》投稿稿](university-of-jinan-journal-natural-science-cn-submission) | `chinese-gb7714-2005-numeric` | [《济南大学学报（自然科学版）》编辑部现行投稿体例与模板](https://sdjc.cbpt.cnki.net/portal) |
| [《新疆农业大学学报》投稿稿](xinjiang-agricultural-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《新疆农业大学学报》编辑部现行投稿规范与模板](https://xjny.cbpt.cnki.net/portal/journal/portal/client/news/XJNY_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《西安交通大学学报》投稿稿](journal-xian-jiaotong-university-cn-submission) | Zotero 中文样式 | [《西安交通大学学报》编辑部公开稿约和稿件模板](https://zkxb.xjtu.edu.cn/zh/info/16335/) |
| [通信学报](journal-on-communications-cn-submission) | Zotero 中文样式 | [《通信学报》稿件格式要求](https://www.joconline.com.cn/zh/info/15279/) |
| [《新闻与传播研究》投稿稿](journalism-and-communication-research-cn-submission) | Zotero 中文样式 | [《新闻与传播研究》编辑部来稿格式及引文注释规范](https://www.cssn.cn/dkzgxp/zgxp_xpq/xpq_zx/202503/t20250325_5859799.shtml) |
| [江西师范大学英语专业本科开题报告](jxnu-english-undergraduate-proposal) | `gb-t-7714-2015-author-date` | [江西师范大学外国语学院：英语本科开题报告样本（2026-03公告）](https://flc.jxnu.edu.cn/_t214/2011/1220/c3327a104251/page.htm) |
| [江西中医药大学护理学院本科毕业论文](jxutcm-nursing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西中医药大学护理学院2026本科论文管理规定第八章、第三十八条](https://hlxy.jxutcm.edu.cn/info/3572/17201.htm) |
| [伦敦国王学院信息学系博士学位论文](kcl-informatics-phd-thesis) | `apa` | [Humphrey Curtis, King's College London PhD Thesis Template (2026)](https://github.com/HumphreyCurtis/KCL-PhD-Thesis-Template) |
| [昆明城市学院专科毕业设计](kmcc-2026-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [昆明城市学院教学事务部：2026届专科毕业设计规范、封面及格式模板](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [昆明城市学院专科毕业设计开题报告](kmcc-vocational-graduation-proposal) | `gb-t-7714-2015-numeric` | [昆明城市学院2026届专科毕业设计相关表格附件5开题报告](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [昆明理工大学刑事法中心本科毕业论文](kmust-criminal-law-undergraduate-thesis) | Zotero 中文样式 | [昆明理工大学法学院刑事法中心本科生毕业论文撰写基本规范及附件](https://law.kust.edu.cn/info/1137/2471.htm) |
| [昆明理工大学医学部硕博学位论文](kmust-medicine-graduate-thesis) | Zotero 中文样式 | [昆明理工大学医学部博士硕士通用学位论文版式与 Word 批注摘录（维护者项目）](https://github.com/nasus9527/KUST_Thesis_Latex) |
| [昆明理工大学理工类研究生学位论文](kmust-science-engineering-graduate-thesis) | Zotero 中文样式 | [昆明理工大学研究生学位论文统一理工模板通知；KUSTThesis 实际理工样张](https://yjs.kust.edu.cn/info/1264/4251.htm) |
| [京都大学理学研究科化学硕士论文](kyoto-chemistry-masters-thesis) | `american-chemical-society` | [京都大学理学研究科化学専攻：修士論文の形式について](https://www.kuchem.kyoto-u.ac.jp/m_thesis.html) |
| [京都大学生命科学研究科博士论文](kyoto-biostudies-doctoral) | `apa` | [Kyoto University Biostudies: Doctoral Degree Applications and Thesis Samples](https://www.lif.kyoto-u.ac.jp/e/student/curriculum/) |
| [合肥大学设计学院劳动教育实践活动登记手册](hfuu-design-labor-practice-record) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学设计学院：劳动实践教育活动登记手册（2024.10）](https://www.hfuu.edu.cn/ysx/e6/15/c10403a124437/page.htm) |
| [兰州大学研究生学位论文](lzu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [兰州大学研究生院学位论文写作参考规范](https://ge.lzu.edu.cn/xueweishouyu/guizhangzhidu/lunwenguanli/2020/1223/158947.html) |
| [兰州大学本科毕业论文（设计）](lzu-regular-undergraduate) | Zotero 中文样式 | [兰州大学本科毕业论文（设计）写作规范](https://ms.lzu.edu.cn/jxxm/bk/tzgg/content_17740) |
| [兰州大学本科毕业论文（设计）开题报告登记表](lzu-undergraduate-thesis-proposal-registration) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://atmos.lzu.edu.cn/html/dqxy/lddqxy/shouye/tongzhigg/1796723247111179368.html) |
| [辽宁传媒学院本科毕业设计创作报告](lncu-undergraduate-creative-design-report) | `gb-t-7714-2015-numeric` | [教务处2027届工作通知附件9及附件10](https://www.lncu.edu.cn/jiaoxue/24545.html) |
| [辽宁传媒学院本科毕业论文](lncu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处2027届工作通知附件8及附件10](https://www.lncu.edu.cn/jiaoxue/24545.html) |
| [辽宁石化职业技术学院顶岗实习报告](lnpc-placement-report) | `gb-t-7714-2015-numeric` | [学院正式报告格式](https://www.lnpc.edu.cn/sxc/2021/1115/c792a16501/page.htm) |
| [辽宁大学学历继续教育本科毕业论文（文科类）](lnu-continuing-education-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（文科类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [辽宁大学学历继续教育本科毕业论文（理工类）](lnu-continuing-education-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（理工类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [辽宁大学自然科学类博士学位论文](lnu-natural-sciences-doctoral-thesis) | Zotero 中文样式 | [辽宁大学自然科学类博士论文格式要求](https://grs.lnu.edu.cn/info/12194/63798.htm) |
| [《图书情报工作》投稿稿](library-and-information-service-cn-submission) | `gb-t-7714-2015-numeric` | [《图书情报工作》官方论文写作模板](https://www.lis.ac.cn/CN/column/column41.shtml) |
| [LIPIcs 会议论文终稿](lipics-proceedings-final) | `springer-lecture-notes-in-computer-science-alphabetical` | [Dagstuhl Publishing: official LIPIcs author files](https://www.dagstuhl.de/publishing/series/details/lipics) |
| [丽水职业技术学院高等学历继续教育毕业实践报告](lszjy-continuing-graduation-practice-report) | `gb-t-7714-2015-numeric` | [2026届附件4《毕业实践报告模版》封面、目录和首正文](https://lzpx.lszjy.com/2025/1224/c865a74782/page.htm) |
| [丽水职业技术学院高等学历继续教育毕业实践工作月总结](lszjy-continuing-graduation-practice-monthly) | `gb-t-7714-2015-numeric` | [2026届附件2《毕业实践工作月总结》首页表格和正文](https://lzpx.lszjy.com/2025/1224/c865a74782/page.htm) |
| [洛阳师范学院本科开题报告](lynu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [洛阳师范学院本科毕业论文工作文件：附表3 开题报告](https://sites.lynu.edu.cn/__local/E/4C/4B/9371ACCCAE09A0198A58F52388F_0A4ED42A_1BB37F.pdf#page=17) |
| [《Management Science》投稿稿](management-science-submission) | `management-science` | [INFORMS Management Science submission guidelines and journal template](https://pubsonline.informs.org/page/mnsc/submission-guidelines) |
| [《管理世界》投稿](management-world-submission) | Zotero 中文样式 | [《管理世界》杂志社投稿格式要求](https://web.archive.org/web/20210411000618/http://mwm.net.cn/web/Format) |
| [麻省理工学院 MIT 学位论文](mit-institute-thesis) | `apa` | [MIT Libraries Specifications for Thesis Preparation and current institutional examples](https://libraries.mit.edu/distinctive-collections/thesis-specs/) |
| [《计算数学》中文投稿稿](computational-mathematics-cn-submission) | `chinese-gb7714-2005-numeric` | [中国科学院数学与系统科学研究院期刊网《计算数学》投稿指南](https://computmath.cjoe.ac.cn/jssx/CN/column/column94.shtml) |
| [《Mathematics of Operations Research》投稿稿](informs-mor-research-submission) | `elsevier-with-titles-alphabetical` | [INFORMS Mathematics of Operations Research Submission Guidelines and MOR-template](https://pubsonline.informs.org/page/moor/submission-guidelines) |
| [MDPI 期刊投稿稿](mdpi-journal-manuscript) | `multidisciplinary-digital-publishing-institute` | [MDPI official LaTeX manuscript template](https://www.mdpi.com/authors/latex) |
| [绵阳师范学院专业硕士学位论文](mtc-professional-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://xwb.mtc.edu.cn/info/1037/3079.htm) |
| [MICCAI 2026 投稿稿](miccai-2026-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [MICCAI 2026 official author template and guidelines](https://www.miccai2026.org/en/PAPER-SUBMISSION-GUIDELINES.html) |
| [MICRO 2026 论文投稿稿](micro-2026-research) | `acm-sig-proceedings-long-author-list` | [MICRO 2026 official formatting guidelines and sample manuscript](https://microarch.org/micro59/submit/guidelines.php) |
| [明达职业技术学院现代服务与经贸学院实习报告](mdut-business-vocational-internship-report) | `gb-t-7714-2015-numeric` | [现代服务与经贸学院资料下载附件8 实习报告原件与版式说明](https://mdjmx.mdut.cn/zlxz/webinfo/2025/03/1744004450044530.htm) |
| [闽江大学工商管理硕士学位论文开题报告](mju-mba-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [闽江大学硕士研究生开题报告表（MBA）](https://nbs.mju.edu.cn/2026/0928/c6470a224822/page.htm) |
| [《现代电子技术》投稿稿](modern-electronic-technique-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《现代电子技术》编辑部投稿模板](https://xddj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [莫纳什大学研究生学位论文](monash-graduate-research-thesis) | `apa` | [Monash graduate research approved preliminary pages, February 2026](https://www.monash.edu/__data/assets/word_doc/0020/2341424/Template-thesis-preliminary-pages-Feb-2026.docx) |
| [南昌影视传播职业学院继续教育毕业实践报告](ncyscbxy-continuing-vocational-practice-report) | `gb-t-7714-2015-numeric` | [继续教育学院2026届毕业实践通知附件2](https://cjxy.ncyscbxy.cn/2026/0605/c447a6374/page.htm) |
| [南昌大学高等学历继续教育本科毕业论文（设计）](ncu-continuing-education-thesis) | `gb-t-7714-2015-numeric` | [继续教育毕业论文书写式样及写作要求](https://sce.ncu.edu.cn/zszx/crjy/tzgg/6015a0e33a7647889fef84e99983fdfc.htm) |
| [南昌大学硕士和博士学位论文](ncu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文写作规范](https://jxmu.ncu.edu.cn/article.jsp?urltype=news.NewsContentUrl&wbnewsid=17391&wbtreeid=1581) |
| [南充文化旅游职业学院学生毕业设计成果](ncvcct-graduation-design-portfolio) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生毕业设计成果（模板）](https://jwc.ncvcct.edu.cn/2024_11/11_15/content-22959.html) |
| [南充文化旅游职业学院综合实训报告](ncvcct-integrated-training-report) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2025_05/14_18/content-24210.html) |
| [南充文化旅游职业学院学生认识实习报告](ncvcct-recognition-internship-report) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2025_05/21_17/content-24279.html) |
| [南充文化旅游职业学院学生实习报告册](ncvcct-internship-logbook) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2024_11/11_15/content-22960.html) |
| [南京农业大学人文社科类硕士与博士学位论文](njau-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（人文社科类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [南京农业大学自然科学类硕士与博士学位论文](njau-natural-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（自然科学类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [南京林业大学学术学位研究生论文](njfu-academic-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京林业大学研究生院博士及学术型硕士定稿排版格式](https://gsnfu.njfu.edu.cn/xwgz/xwsy/20230322/i269231.html) |
| [南京林业大学本科毕业论文（设计）](njfu-undergraduate-thesis) | Zotero 中文样式 | [南京林业大学本科毕业论文（设计）撰写规范及排版格式](https://jwc.njfu.edu.cn/xzzq/20241118/i323595.html) |
| [南京医科大学研究生学位论文](njmu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京医科大学研究生院学位论文撰写格式及印制要求](https://yjsy.njmu.edu.cn/2019/0319/c19220a257147/page.htm) |
| [南京医科大学本科毕业论文（设计）](njmu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南京医科大学学位论文撰写格式](https://gwxy.njmu.edu.cn/2024/0611/c9391a265753/page.htm) |
| [南京师范大学硕士学位论文](njnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学博硕士论文格式及硕士封面原件镜像](https://github.com/markliuchina/NNU_Master_Thesis_SJTUTex/tree/9259d171d91839ebe432ffeea5ec780092ff4022/nnu_thesis_format_ref) |
| [南京师范大学理工类本科毕业论文（设计）](njnu-undergraduate-stem-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学本科理工科毕业论文 LaTeX 模板](https://www.overleaf.com/latex/templates/nan-jing-shi-fan-da-xue-ben-ke-bi-ye-lun-wen-mo-ban/pfwjkmbvykdx) |
| [南京工业大学英文本科毕业论文](njtech-english-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南工校教〔2026〕66号及 2027 届要求，撰写规范二（英文版式）](https://jwc.njtech.edu.cn/info/1160/7049.htm) |
| [南京工业大学本科毕业设计（论文）](njtech-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南京工业大学本科毕业设计（论文）撰写规范及官方样式](https://jwc.njtech.edu.cn/info/1048/7076.htm) |
| [南京大学博士／硕士学位论文（2026年12月）](nju-graduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [南京大学博士／硕士学位论文（2026年12月）](https://grawww.nju.edu.cn/ef/74/c905a847732/page.htm) |
| [南京航空航天大学硕士与博士学位论文](nuaa-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学研究生学位论文撰写要求和模板](https://cepe.nuaa.edu.cn/2026/1208/c15759a419866/page.htm) |
| [南京航空航天大学本科生企业项目式实习结题报告](nuaa-undergraduate-enterprise-internship-final-report) | `gb-t-7714-2025-numeric` | [南京航空航天大学2026年度本科生实习教学通知：附件7（2026年5月修订）](https://aao.nuaa.edu.cn/2026/0512/c8222a398976/page.htm) |
| [南京航空航天大学本科生实习报告](nuaa-undergraduate-internship-report) | `gb-t-7714-2025-numeric` | [南京航空航天大学2026年度本科生实习教学通知：附件6（2026年5月修订）](https://aao.nuaa.edu.cn/2026/0512/c8222a398976/page.htm) |
| [南京航空航天大学本科毕业设计（论文）](nuaa-undergraduate-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学本科毕业设计（论文）撰写规范及模板](https://cs.nuaa.edu.cn/2026/0603/c10850a400820/page.htm) |
| [南京信息工程大学高等学历继续教育本科毕业论文（设计）开题报告](nuist-continuing-undergraduate-2027-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [南京信息工程大学高等学历继续教育本科毕业论文（设计）开题报告官方模板](https://jxjy.nuist.edu.cn/2026/1120/c9321a303545/page.htm) |
| [南京信息工程大学硕博学位论文](nuist-graduate-thesis-2026) | `gb-t-7714-2025-numeric` | [南京信息工程大学研究生学位论文撰写规范](https://yjs.nuist.edu.cn/info/1013/4445.htm) |
| [南京邮电大学人文社科类硕士学位论文](njupt-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [南京邮电大学自然科学类硕博学位论文](njupt-natural-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [南京理工大学硕士与博士学位论文](njust-graduate-thesis) | `chinese-gb7714-2005-numeric` | [南京理工大学论文撰写格式](https://gs.njust.edu.cn/57/08/c13822a87816/page.htm) |
| [南京理工大学本科毕业设计（论文）报告](njust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [南京理工大学论文撰写格式](https://bysj.njust.edu.cn/NewsDetail.aspx?ConfigurationID=n5IuBXqj3nE%3D&HomePageManagementID=dfVN%2FGIodGo%3D) |
| [南京大学本科毕业论文（设计）](nju-undergraduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [南京大学本科毕业论文（设计）](https://jw.nju.edu.cn/a9/86/c24683a633222/page.htm) |
| [南京晓庄学院电子工程学院本科毕业设计（论文）任务书](njxzc-electronics-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [南京晓庄学院电子工程学院2027届毕业设计（论文）通知附件6：任务书](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [《南开管理评论》投稿稿](nankai-business-review-cn-blind-submission) | `gb-t-7714-2015-numeric` | [《南开管理评论》编辑部投稿指南](https://nbr.nankai.edu.cn/nkglpl/site/menu/20250409113634001) |
| [南开大学计算机学院、密码与网络空间安全学院本科毕业论文](nankai-cs-cyber-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学本科生学位论文排版规范（计算机学院、网络空间安全学院）](https://github.com/Tr0py/NKU-thesis-template-2020/files/11620969/2023V2.pdf) |
| [南开大学本科毕业论文（设计）通用版（2027）](nankai-undergraduate-2027) | `gb-t-7714-2015-numeric` | [南开大学本科毕业论文（设计）指导手册（2027），化学学院转发](https://chem.nankai.edu.cn/2026/1204/c24081a608302/page.htm) |
| [南开大学研究生学位论文](nankai-graduate-thesis) | `gb-t-7714-2015-numeric` | [南开大学研究生学位论文写作规范（2026年9月）](https://economics.nankai.edu.cn/2026/0911/c16001a602443/page.htm) |
| [南开大学生命科学学院本科毕业论文](nankai-life-sciences-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学生命科学学院本科毕业论文管理安排及院版编辑/注释模板](https://sky.nankai.edu.cn/2025/0929/c7808a579358/page.htm) |
| [南通大学博硕士学位论文](nantong-university-graduate-thesis) | `gb-t-7714-2015-numeric` | [南通大学研究生院博硕士学位论文格式要求及模板](https://yjs.ntu.edu.cn/2026/0305/c7679a286694/page.htm) |
| [南通大学师范专业本科毕业设计](ntu-teacher-education-undergraduate-design) | Zotero 中文样式 | [南通大学教师教育学院：南通大学师范专业毕业设计格式（本科生用）](https://jsjy.ntu.edu.cn/main.htm) |
| [南通大学化学化工学院本科毕业论文（设计）](ntu-chem-undergraduate-thesis) | Zotero 中文样式 | [南通大学化学化工学院本科毕业设计（论文）官方格式](https://hgxy.ntu.edu.cn/2024/1010/c9282a251080/page.htm) |
| [南通大学生命科学学院和机械工程学院本科毕业论文（设计）](ntu-life-undergraduate-thesis) | Zotero 中文样式 | [南通大学生命科学学院和机械工程学院本科毕业设计（论文）官方格式](https://smkxxy.ntu.edu.cn/2024/0621/c2314a240363/page.htm) |
| [南阳师范学院高等学历继续教育本科学生实习报告](nynu-continuing-undergraduate-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [南阳师范学院高等学历继续教育本科学生实习报告官方模板](https://www2.nynu.edu.cn/xzbm/chjy/info/1004/1881.htm) |
| [南阳师范学院高等学历继续教育本科毕业论文（设计）](nynu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南阳师范学院高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://www2.nynu.edu.cn/xzbm/chjy/info/1004/1881.htm) |
| [全国大学生化学实验创新设计大赛论文](national-chemistry-experiment-innovation-paper) | `american-chemical-society` | [第六届大赛组委会发布的附件1–3论文模板及附件5论文写作说明（天津商业大学转载）](https://www.tjcu.edu.cn/info/1080/31819.htm) |
| [全国大学生节能减排竞赛社会实践调查报告](national-energy-conservation-social-research-report) | `gb-t-7714-2015-numeric` | [全国大学生节能减排竞赛第十九届通知附件5（社会实践类）](https://www.jienengjianpai.org/nd.jsp?id=36) |
| [全国大学生节能减排竞赛科技作品设计说明书](national-energy-conservation-technology-design) | `gb-t-7714-2015-numeric` | [全国大学生节能减排竞赛第十九届通知附件4（科技作品类）](https://www.jienengjianpai.org/nd.jsp?id=36) |
| [全国大学生冶金科技竞赛作品说明书](national-metallurgy-innovation-project-report) | `gb-t-7714-2015-numeric` | [中国金属学会第九届大赛通知，附件5参赛作品说明书格式规范](https://www.csm.org.cn/col/col6291/art/2026/art_a2c7fffaba614ded893020a092878872.html) |
| [全国大学生智能汽车竞赛技术报告](national-smart-car-technical-report-2026) | `gb-t-7714-2015-numeric` | [全国竞赛秘书处主任发布的第二十一届技术报告要求细则、字体页边表和封面及授权附录](https://gitcode.csdn.net/6aa0e4a71a35784c8420b06d.html) |
| [全国大学生统计建模大赛参赛论文](national-statistical-modeling-competition-2026) | `gb-t-7714-2015-numeric` | [中国统计教育学会第十二届大赛通知及附件5（排版格式和示例）](https://www.cmathc.org.cn/tjjmds/news/412.html) |
| [全国大学生水利创新设计大赛作品说明书](national-water-conservancy-design-report) | `gb-t-7714-2015-numeric` | [中国水利教育协会第九届大赛通知，附件3参赛作品说明书格式规范](https://water.cau.edu.cn/art/2025/3/24/art_45241_1057010.html) |
| [《中华医学杂志》论著投稿](national-medical-journal-of-china-submission) | Zotero 中文样式 | [《中华医学杂志》官方作者须知](https://cs.medjournals.cn/cn/zhyxzz/authors/for-authors) |
| [《遥感学报》中文论文投稿](journal-of-remote-sensing-cn-submission) | Zotero 中文样式 | [《遥感学报》2025年3月中文稿件模板](https://www.ygxb.ac.cn/cn/information/detail/1623) |
| [國立臺灣大學碩博士學位論文](ntu-taiwan-graduate-thesis) | `harvard-cite-them-right` | [國立臺灣大學碩、博士學位論文格式規範及115年補充附件](https://www.lib.ntu.edu.tw/doc/cl/1150009478.pdf) |
| [國立臺灣科技大學碩博士學位論文](ntust-graduate-thesis) | `apa` | [國立臺灣科技大學博碩士學位論文撰寫要點](https://mba.ntust.edu.tw/var/file/13/1013/img/3511/311074754.pdf) |
| [全国交通运输及轨道交通竞赛作品说明书](national-transport-innovation-project-report) | `gb-t-7714-2015-numeric` | [轨道交通科技创新大赛原规范（另两赛事按其同版通知）](https://www.crs.org.cn/u/cms/www/202604/30160319gavk.pdf#page=12) |
| [國立清華大學碩博士學位論文](nthu-hsinchu-graduate-thesis) | `apa` | [國立清華大學研究生畢業論文格式條例](https://registra.site.nthu.edu.tw/var/file/211/1211/img/153498830.pdf) |
| [国防科技大学硕士与博士学位论文](nudt-graduate-thesis) | `gb-t-7714-2015-numeric` | [国防科技大学研究生论文 LaTeX 排版参考](https://github.com/Ballad1214/nudtpaper/tree/e9e5f22f9252750c61e8c0d949fafb80631a89e0) |
| [《Natural Language Processing》投稿稿](cambridge-natural-language-processing-submission) | `chicago-author-date` | [Natural Language Processing Preparing Your Materials and Cambridge Medium class](https://www.cambridge.org/core/journals/natural-language-processing/information/author-instructions/preparing-your-materials) |
| [《Nature》研究论文初投稿](nature-article-initial-submission) | `nature` | [Nature initial submission and Article formatting guide](https://www.nature.com/nature/for-authors/initial-submission) |
| [《Nature Communications》研究论文初投稿](nature-communications-article-initial) | `nature` | [Nature Communications formatting instructions and submission guide](https://www.nature.com/ncomms/submit/how-to-submit) |
| [南昌航空大学物理实验报告](nchu-physics-lab-report) | `gb-t-7714-2015-numeric` | [南昌航空大学物理实验中心：实验报告格式](https://pec.nchu.edu.cn/syjx/kcgf/content_102020) |
| [NDSS 2027 会议论文](ndss-conference) | `ieee` | [NDSS Symposium 2027 Call for Papers and conference template](https://www.ndss-symposium.org/ndss2027/submissions/templates/) |
| [《新英格兰医学杂志》原创研究论文初投稿](nejm-original-article-initial) | `the-new-england-journal-of-medicine` | [NEJM New Manuscripts and Article Types](https://www.nejm.org/author-center/new-manuscripts) |
| [广东东软学院本科毕业设计（论文）](nuit-undergraduate-thesis) | Zotero 中文样式 | [东软学院校〔2025〕118号](https://www.nuit.edu.cn/jwb/jxgl/gzzd1/xxjxglgzzd/content_11679) |
| [宁波大学本科毕业设计（论文）](nbu-undergraduate-thesis) | Zotero 中文样式 | [宁波大学本科论文 LaTeX 模板（马千里整理）](https://github.com/Yuki-zik/nbu-bachelor-thesis-template/tree/e106d2b691d0fabf800884e696dd3ee8eaa83f0e) |
| [宁夏大学研究生学位论文](nxu-graduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学研究生学位论文格式规范](https://graduate.nxu.edu.cn/info/1100/8427.htm) |
| [宁夏大学数学统计学院本科毕业论文](nxu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学数学统计学院本科生毕业论文撰写规范及封面、附表](https://sxtj.nxu.edu.cn/__local/5/BA/98/432B0990A6E49EB9604268A2098_D4711E8B_60E9C.pdf?e=.pdf) |
| [南京农业大学工学院本科毕业设计](njau-engineering-undergraduate-design) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业设计指导手册](https://coe.njau.edu.cn/__local/1/D6/9B/CAB2EB0EA52EE22C10C67550374_349DD79A_7B645.pdf) |
| [南京农业大学普通本科毕业论文](njau-regular-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业论文撰写规范与自然科学当届通知](https://nx.njau.edu.cn/info/1112/10915.htm) |
| [南京邮电大学理工及教育类本科毕业设计（论文）](njupt-engineering-undergraduate-thesis) | Zotero 中文样式 | [南京邮电大学2026届本科毕业设计（论文）工作规定 · 附件三](https://cm.njupt.edu.cn/2026/0916/c2394a308519/page.htm) |
| [南京师范大学中北学院美术与设计学院本科毕业论文（设计）](nnudy-arts-design-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [美术与设计学院本科生毕业设计（论文）撰写参考规范及模版](https://msx.nnudy.edu.cn/c701/20250430/i40403.html) |
| [华北电力大学博士学位论文](ncepu-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学博士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/d1235822dbde49f095df4e83581c235b.htm) |
| [华北电力大学国际学生英文学术博士学位论文](ncepu-international-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学国际学生博士学位论文书写范例](https://studyatncepu.ncepu.edu.cn/docs/2025-07/8d18515b1979495fa05fad470cb3b3a6.pdf) |
| [华北电力大学硕士学位论文](ncepu-masters-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学硕士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/61ab20431ff443ef989f81215c2d5973.htm) |
| [华北电力大学本科实习报告书](ncepu-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [教务处学生服务手册附表原样](https://cese.ncepu.edu.cn/docs/2022-06/934b7f46c86f4a81b9bba91e7ef6b780.pdf#page=24) |
| [华北电力大学本科毕业设计（论文）](ncepu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华北电力大学本科毕业论文 LaTeX 排版参考](https://github.com/obster-y/NCEPU-thesis/tree/c3a0192c07efbfbe4065885f070b3c4985fa2995) |
| [中北大学创新创业学院课程设计说明书](nuc-innovation-course-design-report) | `gb-t-7714-2015-numeric` | [课程设计工作指南，附件3](https://cxcy.nuc.edu.cn/info/1012/3632.htm) |
| [东北农业大学高等学历继续教育本科毕业论文](neau-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北农业大学继续教育学院本科毕业论文（设计）撰写规范](https://www-neauce-com-443.webvpn.neau.edu.cn/N-20250711095848.html) |
| [东北林业大学本科毕业设计和毕业论文](nefu-undergraduate-thesis) | Zotero 中文样式 | [东北林业大学本科生毕业设计（论文）撰写规范](https://civil.nefu.edu.cn/info/2400/2538.htm) |
| [东北师范大学研究生学位论文（英文撰写）](nenu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [东北师范大学研究生学位论文（人文社科类）](nenu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [东北师范大学研究生学位论文（自然科学类）](nenu-natural-sciences-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [东北师范大学研究生学位论文开题报告](nenu-graduate-thesis-proposal) | `gb-t-7714-2025-note` | [《东北师范大学研究生学位论文开题报告管理办法》所附原表](https://edd.nenu.edu.cn/__local/8/9C/48/1CD163FCB973A447A7453C58351_79BF4A33_12E8E3.pdf#page=22) |
| [东北师范大学哲学人文社会学科本科毕业论文](nenu-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学文学院：2025本科管理办法及附件5–7、10](https://chinese.nenu.edu.cn/wjxz.htm) |
| [东北师范大学环境学院本科毕业论文（设计）开题报告](nenu-environment-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [校方正式样表](https://hjxy.nenu.edu.cn/__local/0/74/85/D460AEBFA72A3EE0B9F2A4C5685_907F073E_AACB5.pdf#page=10) |
| [东北师范大学自然科学类本科毕业论文](nenu-natural-sciences-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学本科毕业论文撰写格式（附件1）及通用封面、声明](https://chinese.nenu.edu.cn/wjxz.htm) |
| [东北大学继续教育本科毕业论文](neu-continuing-education-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [东北大学继续教育学院 2026 本科论文写作要求及模板（附件 5）](https://sce.neu.edu.cn/2026/0528/c10628a454865/page.htm) |
| [东北大学网络教育专科毕业实习报告](neu-network-associate-practice-report) | `gb-t-7714-2015-numeric` | [2026春季网络教育通知附件2 续教专科实习报告 Word](https://sce.neu.edu.cn/2026/0528/c10628a454863/page.htm) |
| [东北大学本部硕士与博士学位论文](neu-shenyang-graduate) | `gb-t-7714-2015-numeric` | [东北大学本部研究生论文排版参考](https://github.com/sci-m-wang/NEU-Thesis/tree/f0f7e73152df5e4e43ca666451bec8b9185f35b2) |
| [东北大学普通本科毕业设计（论文）](neu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [东北大学本科毕业论文 LaTeX 版式](https://github.com/liuskywalkerjskd/neu-bachelor-thesis-latex/tree/a2d3266454a8ea10ab034bfb139c0bb7ca175b49) |
| [西北农林科技大学研究生学位论文](nwafu-graduate-thesis) | Zotero 中文样式 | [西北农林科技大学研究生学位论文撰写规范指导意见及其格式示例](https://yjshy.nwafu.edu.cn/xwgl/xwsy/xwlwxzgf/8ae4dda6e6be4ac6895f509d84bc68c3.htm) |
| [西北农林科技大学本科毕业论文（设计）](nwafu-undergraduate-thesis) | Zotero 中文样式 | [教务〔2026〕3号：本科毕业论文（设计）撰写规范与编排要求](https://zhxy.nwsuaf.edu.cn/docs/2026-04/aeb209c835db475f86f5b81c60e2deb9.pdf) |
| [西北大学博士学位论文](nwu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西北大学研究生学位论文撰写规范（研字〔2019〕7号）](https://yjs.nwu.edu.cn/info/1078/4512.htm) |
| [西北大学本科毕业论文（设计）](nwu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西北大学本科毕业论文（设计）写作与印制规范](https://ems.nwu.edu.cn/info/1047/11089.htm) |
| [西北工业大学本科毕业设计（论文）](nwpu-undergraduate-thesis) | Zotero 中文样式 | [西北工业大学本科毕业论文维护版及其校方依据](https://github.com/JiayiYan2001/nwputhesis/tree/a49643fe7b577beeb7cc071f1df44edffafe6604) |
| [南洋理工大學機械與航太工程學院授課型碩士論文](ntu-singapore-mae-coursework-msc-dissertation) | `ieee` | [NTU Singapore MAE Guidelines for Students Writing MSc Dissertations](https://www.ntu.edu.sg/media/docs/librariesprovider122/curriculum/guidelines-for-students-writing-msc-dissertations(v-2_250226).pdf?Status=Master) |
| [南京航空航天大学本科毕业设计（论文）任务书](nuaa-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务部2027届开题通知附件1：本科毕业设计（论文）任务书Word原件](https://aao.nuaa.edu.cn/_t753/2025/1217/c11066a420313/page.htm) |
| [南京航空航天大学本科毕业设计（论文）中期检查表](nuaa-undergraduate-thesis-interim) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务处本科毕业设计（论文）资料：中期检查表（学生用表）现行Word](https://aao.nuaa.edu.cn/2024/0621/c19620a347605/page.htm) |
| [南京航空航天大学本科毕业设计（论文）开题报告](nuaa-undergraduate-thesis-proposal) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务部2027届开题通知附件3：本科毕业设计（论文）开题报告Word原件](https://aao.nuaa.edu.cn/_t753/2025/1217/c11066a420313/page.htm) |
| [《核科学与工程》投稿稿](nuclear-science-and-engineering-china-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《核科学与工程》编辑部正式投稿稿模板](https://hkxy.cbpt.cnki.net/portal/journal/portal/client/news/3a66164c501edb0dc31675d02b85aed4) |
| [南京信息工程大学继续教育本科毕业论文（设计）](nuist-continuing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [2027届继续教育专升本论文（设计）附录10、11](https://webs.nuist.edu.cn/_s35/2026/1120/c9321a303545/page.psp) |
| [南京信息工程大学英语专业本科毕业论文](nuist-english-undergraduate-thesis) | `apa` | [南京信息工程大学英语系本科学位论文写作规范与论文模板](https://cla.nuist.edu.cn/997/list.htm) |
| [南京信息工程大学日语专业本科毕业论文](nuist-japanese-undergraduate-thesis) | Zotero 中文样式 | [南京信息工程大学本科生毕业论文（日语专业）排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [南京信息工程大学普通本科毕业论文（设计）](nuist-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京信息工程大学本科生毕业论文（设计）撰写排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [新加坡國立大學英國文學榮譽本科論文](nus-english-literature-honours-thesis) | `modern-language-association` | [NUS ELTS: The Honours Thesis (English Literature), AY 2026–27](https://fass.nus.edu.sg/elts/wp-content/uploads/sites/5/2026/10/HT_Format_EN_AY2026-27.pdf) |
| [西北农林科技大学化学与药学院本科毕业论文开题报告](nwafu-chemistry-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [化学与药学院2027届本科毕业论文开题通知·开题报告模板](https://hxyyxy.nwafu.edu.cn/tzggxyB/2e56de9daa374f99b85d7c4f80fbbe66.htm) |
| [西北农林科技大学英语专业本科毕业论文开题报告](nwafu-english-undergraduate-proposal) | `apa` | [语言文化学院2027届开题工作通知·附件6-1](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [西北农林科技大学风景园林艺术学院本科毕业论文开题报告](nwafu-landscape-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [风景园林艺术学院2027届开题论证通知·附件3](https://ylxy.nwafu.edu.cn/tzgg/4bb00de13ac24c038cca19374100d1d0.htm) |
| [西北农林科技大学俄语专业本科毕业论文开题报告](nwafu-russian-undergraduate-proposal) | `gost-r-7-0-5-2008` | [语言文化学院2027届开题工作通知·附件6-3](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [西北工业大学材料学院专业硕士学位论文](nwpu-materials-professional-master) | Zotero 中文样式 | [西北工业大学研究生院写作指南（2025版）](https://gs.nwpu.edu.cn/info/2283/30467.htm) |
| [中国海洋大学高等学历继续教育本科毕业论文（设计）开题报告](ouc-continuing-education-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2026工作通知与现行管理规定附件2完整官样](https://jxjy.ouc.edu.cn/2026/0108/c30124a514716/page.htm) |
| [中国海洋大学食品科学与工程学院实验报告](ouc-food-science-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cfse.ouc.edu.cn/spjx/2023/1204/c30177a449386/page.htm) |
| [中国海洋大学人文社科类研究生学位论文](ouc-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [中国海洋大学理工农医类研究生学位论文](ouc-stem-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [中国海洋大学本科毕业论文（设计）](ouc-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国海洋大学2027届本科毕业论文（设计）撰写规范及附表](https://jwc.ouc.edu.cn/2026/1023/c6517a540119/page.htm) |
| [《开放教育研究》投稿稿](open-education-research-cn-submission) | Zotero 中文样式 | [《开放教育研究》官方投稿格式](https://openedu.sou.edu.cn/frontsite/paper.aspx) |
| [《运筹学学报（中英文）》中文投稿稿](operations-research-transactions-cn-submission) | Zotero 中文样式 | [《运筹学学报（中英文）》官方论文模板](https://www.ort.shu.edu.cn/CN/column/column7.shtml) |
| [Optica 期刊通用投稿稿](optica-universal-manuscript) | `optics-express` | [Optica Publishing Group official universal manuscript template](https://opg.optica.org/content/author/portal/item/templates-default/) |
| [Optics Letters 与 Optica 短稿长度核对版](optica-letters-length-check) | `optics-letters` | [Optica Publishing Group official length-check LaTeX template](https://www.overleaf.com/latex/templates/length-check-latex-template-for-preparing-an-article-for-submission-to-optica-publishing-group-journals-ao-jocn-josa-a-josa-b-ol-optica-and-prj/gwchqxxvdhsb) |
| [OUP 当代大开本](oup-contemporary-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 现代大开本](oup-modern-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 现代中开本](oup-modern-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 现代小开本](oup-modern-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 传统大开本](oup-traditional-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 传统中开本](oup-traditional-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 传统小开本](oup-traditional-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [牛津大学互联网研究所 DPhil 学位论文](oxford-oii-dphil) | `apa` | [Oxford Internet Institute 2026–27 DPhil Handbook, §§7.1 and 7.3](https://www.oii.ox.ac.uk/wp-content/uploads/2026/10/OII-DPhil-Handbook-2026-27-final-v1.0.pdf) |
| [牛津大学数学研究所 DPhil 学位论文](oxford-mathematics-dphil) | `springer-lecture-notes-in-computer-science-alphabetical` | [University of Oxford Mathematical Institute, A Thesis Class (ociamthesis)](https://www.maths.ox.ac.uk/members/it/faqs/latex/thesis-class) |
| [《模式识别与人工智能》投稿稿](prai-journal-submission) | Zotero 中文样式 | [《模式识别与人工智能》作者中心《论文模板》及《投稿须知》](https://manu35.magtech.com.cn/JournalX_prai/basicinfo/viewHtmlFile.action?id=23) |
| [Peer Community In 预印本投稿稿](peer-community-in-preprint-submission) | `elsevier-harvard` | [Peer Community In preprint submission template (PCI first-page mode)](https://www.overleaf.com/latex/templates/pci-and-peer-community-journal/htqvgtcwzxxz) |
| [北京协和医学院硕士与博士学位论文](pumc-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京协和医学院研究生学位论文写作规范](https://graduate.pumc.edu.cn/pyb/info/1102/1464.htm) |
| [北京大学研究生学位论文](pku-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [北京大学研究生院学位论文模板及现行终稿提交要求](https://grs.pku.edu.cn/xwgz11/xwsy11/bsxw111/gztz09/59697373f2ba40acbc95918ac3fb9d36.htm) |
| [《石油勘探与开发》中文投稿稿](petroleum-exploration-development-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《石油勘探与开发》编辑部现行投稿须知](https://www.cpedm.com/CN/column/column5.shtml) |
| [《哲学研究》投稿稿](philosophical-research-cn-submission) | Zotero 中文样式 | [《哲学研究》编辑部投稿须知](https://zxyj.cbpt.cnki.net/portal/journal/portal/client/news/zxyj_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [平顶山学院信息工程学院课程论文（设计）](pdsu-information-engineering-course-paper) | `gb-t-7714-2015-numeric` | [平顶山学院信息工程学院课程论文（设计）撰写基本规范（含封面）](https://xgy.pdsu.edu.cn/info/1096/2600.htm) |
| [PLOS ONE 单栏投稿稿](plos-one-manuscript) | `plos` | [PLOS ONE official initial submission guidance and v3.8 authoring kit](https://journals.plos.org/plosone/s/latex) |
| [《美国国家科学院院刊》研究论文投稿稿](pnas-research-report-submission) | `pnas` | [PNAS official research report submission template](https://www.overleaf.com/latex/templates/template-for-preparing-your-research-report-submission-to-pnas-using-overleaf-2023/whbdryzwztnd) |
| [香港理工大学电子及资讯工程理学硕士论文](polyu-eie-msc-dissertation) | `apa` | [PolyU MSc EIE 2026–27 Programme Requirement Document: Appendix II §4](https://www.polyu.edu.hk/eee/-/media/department/eee/content/study/programme-documents/msc/msc_eie_46011_prd_2026-27.pdf?hash=948085D5516891997DCCDEE5BD61616D&rev=941d21951f5f4485b6afa5376e1c45f2#page=133) |
| [《人口研究》投稿稿](population-research-cn-submission) | Zotero 中文样式 | [《人口研究》投稿须知（2027）](https://rkyj.ruc.edu.cn/CN/item/downloadFile.jsp?filedisplay=20261211092020.pdf) |
| [《电网技术》中文投稿稿](power-system-technology-cn-submission) | `gb-t-7714-2015-numeric` | [中国电机工程学会：期刊官网入口](https://www.csee.org.cn/portal/xhnbtzgg/20260417/37473.html) |
| [《Proceedings of the American Mathematical Society》投稿稿](ams-proceedings-mathematics-submission) | `elsevier-with-titles-alphabetical` | [American Mathematical Society official PROC author template](https://www.overleaf.com/latex/templates/latex-template-for-the-proceedings-of-the-american-mathematical-society-proc/cgzwtjhcqtwf) |
| [《中国电机工程学报》投稿稿](proceedings-csee-cn-submission) | Zotero 中文样式 | [《中国电机工程学报》编辑部正式论文版式与投稿说明](https://epjournal.csee.org.cn/zh/news/526892/) |
| [《心理发展与教育》投稿稿](psychological-development-and-education-cn-submission) | Zotero 中文样式 | [《心理发展与教育》官方投稿须知](https://devpsy.bnu.edu.cn/CN/column/column3.shtml) |
| [Psychometrika 研究稿](psychometrika-research-submission) | `apa` | [Cambridge University Press Psychometrika Word cover and anonymised manuscript templates](https://www.cambridge.org/core/journals/psychometrika/information/author-instructions/preparing-your-materials) |
| [PVLDB / VLDB 双栏投稿稿](pvldb-v20-submission) | `association-for-computing-machinery` | [VLDB 2027 / PVLDB Vol. 20 official formatting guidelines and manuscript template](https://www.vldb.org/2027/formatting-guidelines.html) |
| [青岛科技大学环境与安全工程学院假期专业自主实习报告](qust-environment-holiday-internship-report) | `gb-t-7714-2015-numeric` | [学院现行下载中心的假期专业自主实习报告Word](https://ha.qust.edu.cn/info/1034/2757.htm) |
| [青岛科技大学本科毕业设计（论文）开题报告](qust-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [2027届教务处通知附件1，青科大字〔2026〕165号表2](https://jw.qust.edu.cn/info/1069/10262.htm) |
| [青岛大学普通本科毕业论文（设计）](qdu-regular-undergraduate) | Zotero 中文样式 | [青岛大学本科毕业论文（设计）基本规范要求](https://qdzgxy.qdu.edu.cn/info/1237/1667.htm) |
| [青海大学中文硕博学位论文](qhu-graduate-thesis) | Zotero 中文样式 | [青大研院字〔2019〕14号 青海大学研究生学位论文写作规范及封面声明样式](https://mks.qhu.edu.cn/xzzq/9b89e885462a4bc996867351141b0034.htm) |
| [青海大学普通本科毕业论文（设计）](qhu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [青海大学本科生毕业论文（设计）指导手册](https://jwc1.qhu.edu.cn/docs/2025-09/0d469f37bb724173aedd5af52d5513cf.pdf) |
| [齐齐哈尔医学院医学技术学院本科毕业论文（设计）开题报告](qmu-meditech-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知所附正式 Word 格式](https://meditech.qmu.edu.cn/2026/1211/c1461a212985/page.htm) |
| [泉州海洋职业学院岗位实习报告](qzoi-work-placement-report) | `china-national-standard-gb-t-7714-2015-numeric` | [泉州海洋职业学院实习实施手册：岗位实习报告](https://www.qzoi.edu.cn/__local/5/26/3C/A6E18CEEB2FDDDE6DCF5758FE22_EEB5235E_165719.pdf) |
| [《铁道机车车辆》投稿稿](railway-locomotive-and-car-cn-submission) | `gb-t-7714-2025-numeric` | [《铁道机车车辆》编辑部现行投稿模板](https://tdjc.cbpt.cnki.net/portal/journal/portal/client/download/TDJC_a6ca31d7-fa4f-4f3d-a30c-bfb23189f0ea) |
| [Reinforcement Learning Journal 论文](reinforcement-learning-journal-submission) | `association-for-computational-linguistics` | [Reinforcement Learning Journal author instructions and style files](https://rlj.org/authors-guide) |
| [中国人民大学本科毕业论文（设计）](ruc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国人民大学图书馆本科毕业论文官方模板](https://lib.ruc.edu.cn/docs/2026-06/d39e8e6dbd9f485d93a1e193344f78fa.docx) |
| [莱斯大学博士／硕士学位论文](rice-dissertation-thesis) | `chicago-author-date` | [Rice University Thesis Format Guidelines (Updated August 2026)](https://graduate.rice.edu/academics/candidacy-defense-thesis-submission/thesisformat) |
| [《机器人》具名投稿与双盲稿](robot-journal-submission) | Zotero 中文样式 | [中国科学院沈阳自动化所《机器人》投稿指南和官方 Word / LaTeX 下载](https://robot.sia.cn/xiazaizhongxin) |
| [RSS 2027 会议论文](rss-2027-submission) | `springer-lecture-notes-in-computer-science-alphabetical` | [Robotics: Science and Systems 2027 official paper format and author template](https://roboticsconference.org/information/cfp/) |
| [英国皇家化学会期刊研究论文投稿稿](rsc-article-submission) | `royal-society-of-chemistry` | [Royal Society of Chemistry Article templates](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/article-templates) |
| [《安全与环境工程》投稿稿](safety-and-environmental-engineering-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《安全与环境工程》编辑部投稿指南与论文模板](https://ktaq.cbpt.cnki.net/portal) |
| [Sage A4 双栏投稿（Harvard）](sage-a4-harvard-submission) | `sage-harvard` | [Sage Author Gateway and official Sage class guide](https://www.sagepub.com/journals/information-for-authors/preparing-your-manuscript) |
| [华南农业大学公共管理学院实验报告](scau-public-administration-lab-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://ggglxy.scau.edu.cn/2024/0307/c11882a367777/page.htm) |
| [《Science Advances》研究论文初投稿](science-advances-research-article-initial) | `science` | [Science Advances initial manuscript and supplement instructions](https://www.science.org/content/page/science-advances-information-authors) |
| [《科学与社会》投稿稿](science-and-society-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《科学与社会》编辑部当前稿件格式模板](https://kxsy.cbpt.cnki.net/portal/journal/portal/client/download/kxsy_1c8301ae-e7e3-4213-af6d-7401fedd8bf0) |
| [《Science》研究论文投稿稿](science-research-article-submission) | `science` | [AAAS Science-family LaTeX manuscript template](https://www.overleaf.com/latex/templates/latex-template-for-science-family-journals/kjytmmfyxthd) |
| [《中国农业科学》普通中文研究论文来稿](scientia-agricultura-sinica-cn-submission) | Zotero 中文样式 | [《中国农业科学》编辑部征稿简则](https://www.chinaagrisci.com/CN/column/column5.shtml) |
| [《林业科学》中文研究论文投稿稿](scientia-silvae-sinicae-cn-research-submission) | Zotero 中文样式 | [编辑部投稿须知与2025投稿参考样式](https://www.linyekexue.net/CN/column/column11.shtml) |
| [《中国科学：信息科学》中文投稿](scientia-sinica-informationis-cn-submission) | Zotero 中文样式 | [《中国科学：信息科学》中文版投稿模板与指南](https://scis.scichina.com/) |
| [《中国科学：数学》投稿稿](scientia-sinica-mathematica-cn-research-submission) | `association-for-computing-machinery` | [《中国科学：数学》官方中文LaTeX投稿模板](https://www.scicloudcenter.com/SSM/fileNotLogin/download) |
| [中国科学：物理学 力学 天文学初投稿](scientia-sinica-physics-cn-initial) | Zotero 中文样式 | [《中国科学：物理学 力学 天文学》中文初投稿须知及模板](https://www.scicloudcenter.com/SSPMA/fileNotLogin/download) |
| [《中国科学：技术科学》中文投稿](scientia-sinica-technologica-cn-submission) | Zotero 中文样式 | [《中国科学：技术科学》编辑部论文模板](https://www.scicloudcenter.com/SST/fileNotLogin/download) |
| [《中国科学：生命科学》中文研究论文投稿](scientia-sinica-vitae-cn-submission) | Zotero 中文样式 | [《中国科学：生命科学》中文官方稿件准备与投稿须知](https://www.scicloudcenter.com/SSV/fileNotLogin/instructions) |
| [华南理工大学设计学院本科毕业设计说明书](scut-undergraduate-design-2026) | Zotero 中文样式 | [华南理工大学设计学院2026届创作规范、撰写规范及格式范例](https://www2.scut.edu.cn/design/2025/1125/c38633a611298/page.htm) |
| [华南理工大学本科《形势与政策》课程论文](scut-situation-policy-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://www2.scut.edu.cn/politics/2026/0928/c14258a636593/page.htm) |
| [山东科技大学工学硕士学位论文](sdust-engineering-masters-thesis) | `gb-t-7714-2015-numeric` | [山东科技大学研究生学位论文撰写规定](https://yjsy.sdust.edu.cn/info/1128/2717.htm) |
| [首尔大学硕博士学位论文](snu-graduate-thesis) | `apa` | [Seoul National University Library: Official Thesis Format and Submission](https://lib.snu.ac.kr/using/thesis/submission/s-guide/) |
| [陕西师范大学学术硕士学位论文](snnu-academic-masters-thesis) | `gb-t-7714-2015-numeric` | [陕西师范大学博士、硕士学位论文规范（2023年修订）](https://newyjs.snnu.edu.cn/info/1030/6410.htm) |
| [陕西师范大学历史文化学院本科毕业论文（设计）](snnu-history-undergraduate-thesis) | Zotero 中文样式 | [历史文化学院本科毕业论文（设计）写作规范及引文规定](https://his.snnu.edu.cn/info/1052/325701.htm) |
| [山东建筑大学研究生学位论文](sdjzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [山东建筑大学研究生处2026版撰写指南与撰写模板](https://www.sdjzu.edu.cn/yjsc/info/1048/3141.htm) |
| [山东师范大学研究生学位论文](sdnu-graduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学研究生学位论文基本格式要求（山东师大研字〔2019〕32号）](https://www.yjs.sdnu.edu.cn/info/1026/3921.htm) |
| [山东师范大学本科生毕业论文](sdnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学本科生学位论文基本格式要求及维护版1.1完整样](https://github.com/RuYunW/SDNU-LaTeX-bachelor-2021) |
| [山东工商学院会计学院实验报告](sdtbu-accounting-lab-report) | `gb-t-7714-2015-numeric` | [学院正式报告格式](https://kj.sdtbu.edu.cn/info/1331/3837.htm) |
| [山东大学高等学历继续教育本科毕业论文](sdu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [山东大学高等学历继续教育本科毕业论文官方模板与撰写规范](https://www.onlines.sdu.edu.cn/mh/news/info?_enctoken=e6fd5b33fd1ce94d4fb411014972f8f9&id=5112&pid=1&typeid=3) |
| [山东大学高等学历继续教育本科毕业论文开题报告](sdu-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [山东大学高等学历继续教育本科毕业论文开题报告官方模板](https://www.onlines.sdu.edu.cn/mh/news/info?_enctoken=e6fd5b33fd1ce94d4fb411014972f8f9&id=5112&pid=1&typeid=3) |
| [山东大学环境科学与工程学院本科毕业论文（设计）](sdu-environment-undergraduate-thesis) | Zotero 中文样式 | [校方本科毕业论文规范及样式](https://huanke.sdu.edu.cn/info/1024/6133.htm) |
| [山东大学实验报告](sdu-simple-lab-report) | `gb-t-7714-2015-numeric` | [清单指定的山东大学学生维护版式](https://typst.app/universe/package/unofficial-sdu-lab-report/) |
| [山东科技大学本科电子实验报告](sdust-undergraduate-electronic-lab-report) | `gb-t-7714-2015-numeric` | [山东科技大学《实验室工作文件汇编》实践教学环节课程考核资料（一）](https://aqjxzx.sdust.edu.cn/__local/C/CC/1A/2704456D76FC83891B8C97A1BA5_3B12397A_52F546.pdf#page=25) |
| [山东科技大学文法学院硕士学位论文](sdust-wenfa-master-thesis) | `gb-t-7714-2015-note` | [山东科技大学文法学院硕士学位论文排版打印格式规范](https://wenfa.sdust.edu.cn/info/1087/2934.htm) |
| [山东科技大学普通本科毕业设计（论文）](sdust-regular-undergraduate) | Zotero 中文样式 | [山东科技大学2026届本科毕业设计（论文）工作通知及附件7规范格式](https://jwc.sdust.edu.cn/info/1012/4395.htm) |
| [山东理工大学计算机科学与技术学院本科毕业论文（设计）](sdut-computing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [计算机科学与技术学院毕业设计（论文）撰写规范](https://jsjxy.sdut.edu.cn/2024/0603/c7529a517524/page.htm) |
| [上海商学院高等学历继续教育本科毕业论文（设计）](sbs-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海商学院高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://cj.sbs.edu.cn/tzgg/bd975bb58f8443a2a586dd42bc13a4dc.htm) |
| [上海商学院高等学历继续教育本科毕业论文开题报告](sbs-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海商学院高等学历继续教育本科毕业论文开题报告官方模板](https://cj.sbs.edu.cn/tzgg/bd975bb58f8443a2a586dd42bc13a4dc.htm) |
| [上海商学院继续教育学院专科调查报告](sbs-continuing-vocational-survey-report) | `gb-t-7714-2015-numeric` | [上海商学院继续教育学院2027届专科调查报告工作包文件01及02](https://cj.sbs.edu.cn/xljy/xljytzgg/a960f2de0fab4c14844d407e129f268c.htm) |
| [上海商学院研究生课程论文](sbs-graduate-course-paper) | `gb-t-7714-2015-numeric` | [上海商学院研究生课程论文官方模板](https://yjs.sbs.edu.cn/xzzx/pygzxz/777434fe80de4980a3558a84c64c61b7.htm) |
| [上海电机学院研究生专业实践总结报告](sdju-professional-practice-report) | `gb-t-7714-2015-numeric` | [学校发布的上海电机学院研究生专业实践总结报告模板](https://yjs.sdju.edu.cn/2022/0909/c525a100163/page.htm) |
| [上海电机学院硕士研究生学位论文开题报告](sdju-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海电机学院硕士研究生学位论文开题报告官方模板](https://yjs.sdju.edu.cn/2022/0909/c525a100165/page.htm) |
| [上海东海职业技术学院毕业实习报告](esu-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [上海东海职业技术学院毕业实习工作管理办法附件2：毕业实习报告撰写规范](https://xxgk.esu.edu.cn/2025/1028/c6189a78620/page.htm) |
| [上海外国语大学英语语言文学硕博学位论文](shisu-english-literature-graduate-thesis) | `apa` | [英语语言文学研究生学位论文格式规范](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/43473032-3cb2-43b9-9bf5-65d50d8519bd.pdf) |
| [上海外国语大学法语语言文学研究生学位论文](shisu-french-literature-graduate-thesis) | `chicago-notes-bibliography` | [上海外国语大学研究生院：《研究生学位论文格式规范指导（法语语言文学）》](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/994a82c4-a232-4ae2-8f32-6361a426368d.pdf) |
| [上海外国语大学硕博学位论文](shisu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [上海外国语大学研究生学位论文格式基本要求](https://graduate.shisu.edu.cn/3a/19/c8885a14873/page.htm) |
| [上海外国语大学汉语国际教育硕士学位论文](shisu-chinese-international-education-masters-thesis) | `gb-t-7714-2015-author-date` | [上海外国语大学研究生院：汉语国际教育硕士学位论文格式规范指导](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/57e73940-f82e-4118-92c3-8b0c16e76f58.pdf) |
| [上海外国语大学本科毕业论文](shisu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [上海外国语大学本科生毕业论文（设计）撰写规范](https://newoaa.shisu.edu.cn/3c/d4/c6354a212180/page.htm) |
| [上海交通大学本科学位论文](sjtu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海交通大学计算机学院发布的中、英文版《本科学位论文格式模板》Word 原件](https://www.cs.sjtu.edu.cn/jxsj_kcsj_bysj.html) |
| [上海交通大学博士学位论文年度进展报告](sjtu-doctoral-annual-progress) | `gb-t-7714-2015-numeric` | [上海交通大学研究生院培养管理官方表](https://gs.sjtu.edu.cn/xzzx/pygl) |
| [上海交通大学硕士／博士学位论文](sjtu-graduate) | `china-national-standard-gb-t-7714-2015-numeric` | [上海交通大学博士、硕士学位论文撰写指南](https://gs.sjtu.edu.cn/post/detail/Z3MzNDA0) |
| [上海交通大学硕士学位论文中期检查报告](sjtu-masters-midterm-report) | `gb-t-7714-2015-numeric` | [上海交通大学硕士学位论文中期检查报告（官方表）](https://smse.sjtu.edu.cn/storage/aero/web/cn/article/2024/08/9d3b347aa6ccf5e75eb5033b996f575e.pdf) |
| [上海交通大学机械与动力工程学院研究生开题报告](sjtu-me-graduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [机械与动力工程学院硕士开题通知及附件1](https://me.sjtu.edu.cn/YanJS/masternotice/7709.html) |
| [上海交通大学船建学院本科毕业设计（论文）开题报告](sjtu-oce-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [船建学院关于2027届全日制本科生毕业设计（论文）工作的安排](https://oce.sjtu.edu.cn/bksjwb_tzgg/15871.html) |
| [上海海事大学经济管理学院本科开题报告](shmtu-sem-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校发布的上海海事大学经济管理学院本科开题报告模板](https://sem.shmtu.edu.cn/ug/2024/1112/c10991a240252/page.htm) |
| [上海师范大学硕博学位论文](shnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学研究生学位论文撰写规范](https://yjsc.shnu.edu.cn/67/21/c17213a747297/page.psp) |
| [上海师范大学文科本科毕业论文](shnu-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海师范大学教务处：本科毕业论文撰写规范及文科模板](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [上海师范大学理工科本科毕业论文（设计）](shnu-science-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学本科毕业论文（设计）撰写与装订要求及理工科参考样式](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [上海工程技术大学本科毕业设计（论文）](sues-2027-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [上海工程技术大学 2027 届本科毕业设计（论文）工作安排，附件3第18–21项](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [上海工程技术大学本科毕业设计（论文）开题报告](sues-2027-undergraduate-proposal) | `chinese-gb7714-2005-numeric` | [上海工程技术大学 2027 届本科毕业设计（论文）工作安排及附件3](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [上海财经大学研究生学位论文](sufe-graduate-thesis) | Zotero 中文样式 | [上海财经大学研究生学位论文写作规范](https://gs.sufe.edu.cn/Home/Detail/5559) |
| [上海财经大学数学学院研究生学位论文开题报告](sufe-math-graduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学数学学院毕业论文与开题模板下载：研究生开题报告模板](https://math.sufe.edu.cn/ab/2f/c4135a240431/page.htm) |
| [上海财经大学计算机与人工智能学院硕士学位论文](sufe-scai-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学计算机与人工智能学院学位论文模板](https://scai.sufe.edu.cn/ca/24/c19196a248356/page.htm) |
| [上海财经大学本科毕业论文（设计）](sufe-undergraduate-thesis) | Zotero 中文样式 | [上海财经大学教务处毕业论文规定及材料](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [上海中医药大学研究生学位论文](shutcm-graduate-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学研究生院：研究生学位论文写作指南](https://yjsy.shutcm.edu.cn/2024/0923/c1150a162167/page.htm) |
| [上海大学本科毕业论文（设计）](shu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海大学本科生院本科毕业论文（设计）格式模板](https://cj.shu.edu.cn/DataInterface/%E4%B8%8A%E6%B5%B7%E5%A4%A7%E5%AD%A6%E6%9C%AC%E7%A7%91%E6%AF%95%E4%B8%9A%E8%AE%BA%E6%96%87%EF%BC%88%E8%AE%BE%E8%AE%A1%EF%BC%89%E6%92%B0%E5%86%99%E6%A0%BC%E5%BC%8F%E6%A8%A1%E6%9D%BF.pdf) |
| [上海科学技术职业学院毕业综合实践报告](scst-integrated-practice-report) | `china-national-standard-gb-t-7714-2015-numeric` | [上海科学技术职业学院毕业综合实践报告撰写规范](https://webplus.scst.edu.cn/_s50/47/52/c2113a18258/page.psp) |
| [上海科技大学硕士和博士学位论文](shanghaitech-graduate-thesis) | `gb-t-7714-2015-author-date` | [上海科技大学论文撰写要求及封面](https://github.com/lirundong/shtthesis/tree/8b8218740552633825364cc0fb4b2f93871fe6ad) |
| [上海科技大学本科毕业论文（设计）](shanghaitech-undergraduate-thesis) | Zotero 中文样式 | [上海科技大学论文撰写要求及封面](https://faculty.sist.shanghaitech.edu.cn/office/Academics/Undergraduate/Course/Undergraduate_final_project.htm) |
| [汕头大学本科毕业论文（设计）](stu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [汕头大学本科毕业论文（设计）工作管理办法及本科撰写版式](https://jwc.stu.edu.cn/info/1393/3997.htm) |
| [山西职业技术学院工商管理系岗位实习报告](sxzy-business-placement-report) | `gb-t-7714-2015-numeric` | [工商管理系岗位实习下载专区及实习报告格式要求](https://www.sxzy.edu.cn/gsglx/xzzx.htm) |
| [山西大学高等学历继续教育本科论文](sxu-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学高等学历继续教育毕业论文写作要求与模板](https://jxjyxy.sxu.edu.cn/xljy/xljytzgg/9cd6ee0e66644d34b03ff3851e6ccc47.htm) |
| [山西大学研究生学位论文英文版](sxu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及英文版参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [山西大学人文社科类研究生学位论文](sxu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及人文社科类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [山西大学普通本科毕业论文（设计）](sxu-regular-undergraduate-thesis) | Zotero 中文样式 | [山西大学本科毕业论文（设计）打印与装订格式（参考）](https://jwc.sxu.edu.cn/sjjx/sxsx/8d559ab053f44007a326526909772f29.htm) |
| [山西大学高等教育自学考试英语专业本科毕业论文](sxu-self-study-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [山西大学高等教育自学考试英语专业论文格式要求](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [山西大学高等教育自学考试本科毕业论文](sxu-self-study-undergraduate-thesis) | `gb-t-7714-2015-note` | [山西大学高等教育自学考试毕业论文撰写规范及模板](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [山西大学高等教育自学考试本科毕业论文（设计）开题报告](sxu-self-study-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [山西大学继续教育学院2027上半年通知附件2](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [山西大学理工农医类研究生学位论文](sxu-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及理工农医类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [沈阳航空航天大学材料学院本科开题报告](sau-materials-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [材料科学与工程学院本科教学管理文件汇编：毕设论文开题报告格式及附件2](https://clxy.sau.edu.cn/info/1062/1205.htm) |
| [深圳大学本科毕业论文（设计）](szu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [深圳大学教务部本科毕业论文（设计）撰写规范及要求](https://jwb.szu.edu.cn/info/1358/2010.htm) |
| [上海电力大学计算机科学与技术学院本科毕业实习报告](shiep-computing-undergraduate-graduation-internship-report) | `gb-t-7714-2015-numeric` | [上海电力大学计算机科学与技术学院毕业实习报告 Word 原件（两个专业方向）](https://jsjxy.shiep.edu.cn/_t189/9b/78/c3790a236408/page.htm) |
| [上海电力大学优秀毕业设计小论文](shiep-undergraduate-capstone-short-paper) | `gb-t-7714-2015-numeric` | [上海电力大学《优秀毕业设计小论文》学校 Word 样张](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [上海电力大学本科毕业设计（论文）中期检查表](shiep-undergraduate-thesis-midterm-report) | `gb-t-7714-2015-numeric` | [上海电力大学电气工程学院《本科毕业设计（论文）中期检查表》新版 Word 原件](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [上海电力大学本科毕业设计（论文）开题报告](shiep-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海电力大学电气工程学院《本科毕业设计（论文）开题报告》新版 Word 原件](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [上海电力大学本科毕业设计（论文）](shiep-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海电力大学本科生毕业设计（论文）撰写规范、示范文本、正式封面及声明](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [石河子大学研究生学位论文](shzu-graduate-thesis) | Zotero 中文样式 | [石河子大学学位论文格式要求与写作规范](https://yjsh.shzu.edu.cn/2021/0315/c9076a154304/page.htm) |
| [石河子大学水利建筑工程学院本科毕业论文（设计）](shzu-water-civil-undergraduate-thesis) | Zotero 中文样式 | [石河子大学本科毕业论文（设计）格式、书写规范](https://sjxy.shzu.edu.cn/2024/0428/c6912a201855/page.htm) |
| [石家庄学院教学实习报告](sjzcu-practical-placement-report) | `gb-t-7714-2015-numeric` | [学校/学院实习报告正式格式](https://lxy.sjzc.edu.cn/columns/2354aabc-d4d7-42d5-8b09-c88ff7d7d621/202304/21/23c28efe-ed00-422d-81cd-b688631bece5.html) |
| [上海海事大学经济管理学院研究生开题与中期报告](shmtu-sem-graduate-thesis-review-report) | `gb-t-7714-2015-numeric` | [上海海事大学经济管理学院 2026 年 9 月现行开题与中期报告原件](https://sem.shmtu.edu.cn/gs/ktwzqbg/list.htm) |
| [上海海洋大学工程学院本科毕业论文（设计）](shou-engineering-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院《毕业论文（设计）模板及撰写规范》2025 年发布样本](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [上海海洋大学工程学院本科毕业论文（设计）文献综述](shou-engineering-undergraduate-literature-review) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院 2025 年发布的学生用表：《毕业论文（设计）文献综述》](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [上海海洋大学工程学院本科毕业论文（设计）中期检查表](shou-engineering-undergraduate-thesis-midterm-report) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院《毕业论文（设计）中期检查表一（师生用）》Word 原件](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [上海海洋大学工程学院本科毕业论文（设计）开题报告](shou-engineering-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院 2025 年发布的学生用表：《毕业论文（设计）开题报告》](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [上海政法学院学生实习总结](shupl-student-internship-report) | `gb-t-7714-2015-numeric` | [上海政法学院教务处：上海政法学院学生实习总结（2026年10月21日发布）](https://www.shupl.edu.cn/jwc/2111/list.psp) |
| [上海政法学院本科毕业论文开题报告](shupl-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海政法学院教务处：上海政法学院本科毕业论文开题报告（2026年10月21日发布）](https://www.shupl.edu.cn/jwc/2111/list.psp) |
| [上海中医药大学继续教育中药学学位论文](shutcm-continuing-education-pharmacy-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学中药学专业论文规范](https://jxjy.shutcm.edu.cn/2925/list.htm) |
| [上海中医药大学继续教育护理学学位论文](shutcm-continuing-education-nursing-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学护理学专业论文规范](https://jxjy.shutcm.edu.cn/_t166/2026/1110/c2912a177389/page.psp) |
| [上海中医药大学研究生学位论文开题报告书](shutcm-graduate-research-proposal) | `gb-t-7714-2015-numeric` | [上海中医药大学研究生院《开题报告书（2025版）》Word](https://yjsy.shutcm.edu.cn/2015/0512/c1152a23601/page.htm) |
| [SIAM 数学期刊标准投稿稿](siam-standard-journal-submission) | `association-for-computing-machinery` | [SIAM Standard Journal Macros and Article Sample](https://epubs.siam.org/journal-authors) |
| [四川农业大学国家级作物科学实验教学示范中心本科开题报告](sicau-crop-science-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [本科毕业论文（设计）开题报告撰写规范](https://syzx.sicau.edu.cn/info/1025/1410.htm) |
| [四川农业大学作物科学示范中心本科毕业论文（设计）](sicau-crop-science-undergraduate-thesis) | Zotero 中文样式 | [作物科学实验教学示范中心 本科毕业论文（设计）撰写规范](https://syzx.sicau.edu.cn/info/1025/1081.htm) |
| [四川师范大学生命科学学院实验报告册](sicnu-life-sciences-laboratory-book) | `china-national-standard-gb-t-7714-2015-numeric` | [生命科学学院实验报告模板（2026 实验作业通知附件）](https://bio.sicnu.edu.cn/_wx/_wx_home_news_i.aspx?iid=639106512927452976&said=635149202830329297) |
| [四川大学成人教育本科毕业论文（设计）](scu-adult-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [四川大学继续教育学院成人教育本科学位申请论文格式样本](https://cce.scu.edu.cn/mana/view/home/news.do?id=5869) |
| [四川大学商学院工程管理与会计硕士学位论文](scu-business-professional-master-thesis) | `gb-t-7714-2015-numeric` | [四川大学商学院工程管理与会计硕士论文格式](https://me.scu.edu.cn/index/news/download/?id=75d7f3df404648ce86ea1d5462822c72) |
| [四川大学计算机学院本科毕业论文（设计）](scu-computer-undergraduate-thesis-2026) | `gb-t-7714-2015-numeric` | [四川大学计算机学院2026届Word范本及学生维护的LaTeX复核参考](https://github.com/DavidZHY/SCU-Undergraduate-Thesis-Template/tree/f1ecd22aa3703addcbf95287d76ffd8af2edb6af) |
| [四川大学工程管理硕士学位论文开题报告](scu-mem-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://me.scu.edu.cn/index/news/download/?id=6e9ddfe8986b4da08aa14adf6b86a7d8) |
| [上海交通大学本科毕业设计（论文）任务书](sjtu-undergraduate-capstone-assignment) | `gb-t-7714-2015-numeric` | [上海交通大学本科毕业设计（论文）2026 版任务书 Word 原件](https://sais.sjtu.edu.cn/bks_xzzq/554.html) |
| [上海交通大学本科毕业设计（论文）中期检查报告](sjtu-undergraduate-capstone-midterm) | `gb-t-7714-2015-numeric` | [上海交通大学本科毕业设计（论文）2026 版中期检查报告 Word 原件](https://sais.sjtu.edu.cn/bks_xzzq/554.html) |
| [上海海事大学本科课程设计与实践报告](shmtu-undergraduate-course-practice-report) | `gb-t-7714-2015-numeric` | [上海海事大学经济管理学院：本科常用表格公布的课程设计、实习与实训实践报告 Word 原件](https://sem.shmtu.edu.cn/ug/10997/list.htm) |
| [《中国社会科学》投稿稿](social-sciences-in-china-cn-submission) | Zotero 中文样式 | [中国社会科学杂志社投稿须知（第一项）](https://sscp.cssn.cn/tsgpt/202510/t20251031_5922424.shtml) |
| [《社会学研究》投稿稿](sociological-studies-cn-submission) | Zotero 中文样式 | [《社会学研究》编辑部投稿指南](https://shxyj.ajcass.com/Home/channel?ChannelUrl=tgyq) |
| [苏州大学人文类硕博学位论文](suda-humanities-graduate-thesis-2026) | Zotero 中文样式 | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [苏州大学理工类硕博学位论文](suda-stem-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [苏州大学本科毕业设计（论文）](suda-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [苏州大学本科毕业设计（论文）工作办法、装订及打印格式](https://ssis.suda.edu.cn/_upload/article/files/9c/fe/39e8a21c4d8cb8f549fba938f226/1036d39f-3840-40be-8871-5e50e7fc8550.pdf#page=19) |
| [华南农业大学博士学位论文](scau-doctoral-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [华南农业大学硕士学位论文](scau-master-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [华南农业大学本科毕业论文（设计）](scau-undergraduate-thesis) | Zotero 中文样式 | [华南农办〔2024〕56号及2027届通知附件3](https://dongke.scau.edu.cn/2026/1116/c711a451608/page.htm) |
| [华南师范大学计算机学科学术学位论文](scnu-computing-academic-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0812 计算机科学与技术规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666256542032.zip) |
| [华南师范大学电子信息专业硕士学位论文](scnu-electronic-information-professional-masters) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0854 电子信息规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666077974369.zip) |
| [华南师范大学本科毕业论文](scnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学本科毕业论文（设计）撰写基本规范](https://statics.scnu.edu.cn/pics/life/2025/0321/1742528095935821.pdf) |
| [《南海学刊》投稿稿](south-china-sea-journal-cn-submission) | `chinese-gb7714-2005-numeric` | [《南海学刊》编辑部现行投稿体例与模板](https://nhxk.cbpt.cnki.net/portal/journal/portal/client/news/be2e447069c828e094c7c6781c35a900) |
| [华南理工大学学术型博士学位论文](scut-academic-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学学术型硕士学位论文](scut-academic-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学专业学位博士学位论文](scut-professional-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学专业学位硕士学位论文](scut-professional-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [东南大学研究生学位论文](seu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学研究生院《研究生学位论文格式规定》](https://seugs.seu.edu.cn/2023/0424/c28878a442680/page.htm) |
| [东南大学本科毕业设计（论文）](seu-undergraduate-2025) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学本科毕业设计（论文）参考模板（2025年3月修订）](https://jwc.seu.edu.cn/2025/0320/c21686a522328/page.htm) |
| [南方医科大学研究生学位论文](smu-graduate-thesis) | `gb-t-7714-2015-numeric` | [南方医科大学研究生学位论文格式规定](https://portal.smu.edu.cn/yxy/info/1036/12812.htm) |
| [南方医科大学高等教育自学考试本科毕业论文](smu-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南方医科大学高等教育自学考试毕业论文（设计）撰写规范](https://portal.smu.edu.cn/__local/E/AB/F2/2E517FADD05688E5A5974C24498_85AEA240_3BA06.pdf) |
| [西南交通大学本科毕业设计（论文）](swjtu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西南交通大学本科毕业设计（论文）撰写规范](https://bksy.swjtu.edu.cn/__local/2/58/B5/CF2BFE2EED9D4513844A2434A46_C8752CBA_17400.doc?e=.doc) |
| [西南石油大学硕士学位论文](swpu-masters-thesis) | `gb-t-7714-2015-numeric` | [西南石油大学论文写作规范](https://www.swpu.edu.cn/gs/info/1084/6910.htm) |
| [西南石油大学本科毕业设计（论文）](swpu-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [西南石油大学论文写作规范](https://www.swpu.edu.cn/dean/info/3180/12371.htm) |
| [西南大学博士及学术学位硕士论文](swu-academic-graduate-thesis) | Zotero 中文样式 | [西南大学博士、学术学位硕士学位论文规范](https://gjxy.swu.edu.cn/wd/xinandaxueboshishuoshixueweilunwenguifan-202407.doc) |
| [西南大学专业学位硕士研究论文](swu-professional-masters-research-thesis) | Zotero 中文样式 | [西南大学专业学位硕士论文规范与评价标准](https://gjxy.swu.edu.cn/xinandaxuezhuanyexueweishuoshilunwenguifanyupingjiabiaozhun-202407.doc) |
| [西南大学本科毕业论文（设计）](swu-standard-undergraduate-thesis) | Zotero 中文样式 | [西南大学本科生院毕业论文规范与2026年检测公告](https://ugs.swu.edu.cn/info/1012/4309.htm) |
| [西南财经大学学术硕士学位论文](swufe-academic-master-thesis) | `gb-t-7714-2015-note` | [西南财经大学关于研究生学位论文形式与格式的基本要求及附件](https://kj.swufe.edu.cn/__local/E/A6/D9/6DE37478D766DA06C84CBFFC9E7_6B682A2E_82BE6.pdf#page=16) |
| [西南财经大学本科毕业论文（设计）](swufe-undergraduate-thesis) | Zotero 中文样式 | [西南财经大学本科生毕业论文（设计）撰写与印制规范（附件3）](https://jinrong.swufe.edu.cn/info/1097/33787.htm) |
| [SPIE 期刊投稿稿](spie-journals-submission) | `spie-journals` | [SPIE official journal manuscript template](https://www.overleaf.com/latex/templates/spie-journal-papers-sample-manuscript-showing-style-and-formatting-specifications/vdydzwfvfvqg) |
| [Springer Nature sn-jnl 双栏投稿稿](springer-nature-sn-jnl-double) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Springer Nature sn-jnl 单栏投稿稿](springer-nature-sn-jnl-single) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [斯坦福大学 Axess 博士／工程师学位论文](stanford-axess-thesis) | `apa` | [Stanford Registrar: format requirements and PhD / Engineer title-page samples](https://studentservices.stanford.edu/my-academics/earn-my-degree/graduate-degree-progress/dissertations-and-theses/prepare-your-work-0) |
| [《统计研究》投稿稿](statistical-research-cn-submission) | `gb-t-7714-2015-author-date` | [《统计研究》投稿须知与基本版式](https://tjyj.cbpt.cnki.net/portal) |
| [上海财经大学本科毕业论文开题报告](sufe-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海财经大学教务处《本科毕业论文开题报告》现行 Word 表单](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [中山大学研究生学位论文（2024年8月通用规范）](sysu-graduate-2024) | Zotero 中文样式 | [中山大学研究生学位论文格式要求（2024年8月修订），2026年9月通知附件7](https://zssom.sysu.edu.cn/article/12170) |
| [中山大学公共管理硕士（MPA）学位论文](sysu-mpa) | `apa-6th-edition` | [中山大学 MPA 学位论文格式规范（2023年12月修订）；2026年通知附件3](https://mpa.sysu.edu.cn/article/807) |
| [中山大学理学院生产实习报告及考评表](sysu-science-production-internship-report) | `gb-t-7714-2015-numeric` | [中山大学理学院实习申请表和实习报告模板·生产实习报告表](https://science.sysu.edu.cn/article/488) |
| [中山大学旅游学院实习日志](sysu-tourism-internship-log) | `gb-t-7714-2015-numeric` | [中山大学旅游学院本科毕业实习安排·实习日志原模板](https://stm.sysu.edu.cn/node/2949) |
| [中山大学本科生实习报告书](sysu-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [现行官方格式模板](https://lingnan.sysu.edu.cn/undergraduateprogram/article/625) |
| [中山大学本科毕业论文（设计）](sysu-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中山大学本科毕业论文（设计）写作与印制规范（2027 届通知附件）](https://seit.sysu.edu.cn/article/3111) |
| [中山大学本科生毕业论文（设计）开题报告](sysu-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [现行官方格式模板](https://stm.sysu.edu.cn/article/5618) |
| [中山大学中山医学院博士学位论文](sysu-medicine-doctor) | Zotero 中文样式 | [中山医学院 2026 年 9 月论文审核通知，附件7、8](https://zssom.sysu.edu.cn/article/12170) |
| [南方科技大学英文本科毕业设计（论文）](sustech-undergraduate-english) | `china-national-standard-gb-t-7714-2015-numeric` | [南方科技大学本科生毕业设计（论文）撰写规范与英文封面](https://sustech.edu.cn/zh/investigate-and-treat.html#graduation-project) |
| [苏州城市学院毕业实习报告](szcu-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [苏州城市学院毕业实习手册：答同学问及毕业实习报告封面](https://www.szcu.edu.cn/_upload/article/files/1f/60/30fab9ee48ab91dcd18fc3511c76/d65a6a1c-d686-42d6-a131-400e6f243464.pdf) |
| [西南财经大学继续教育本科毕业（学位）论文](swufe-continuing-education-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西南财经大学继续教育学院毕业（学位）论文内容与格式规范及示例（附件2、3）](https://xczx.swufe.edu.cn/info/1029/13881.htm) |
| [西南财经大学计算机与人工智能学院本科生实习报告](swufe-computing-undergraduate-internship-handbook) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://it.swufe.edu.cn/info/1166/22798.htm) |
| [西南财经大学财政税务学院本科实习报告](swufe-public-finance-internship-report) | `gb-t-7714-2015-numeric` | [西南财经大学财政税务学院本科生毕业实习工作方案（第五节及报告Word）](https://spft.swufe.edu.cn/info/1044/29733.htm) |
| [《系统工程理论与实践》投稿稿](systems-engineering-theory-practice-cn-submission) | Zotero 中文样式 | [《系统工程理论与实践》编辑部格式规范与下载区](https://sysengi.cjoe.ac.cn/CN/column/item55.shtml) |
| [太原工业学院本科毕业论文（设计）](tit-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务部本科毕业设计（论文）撰写规范](https://jwc.tit.edu.cn/info/1056/1138.htm) |
| [太原理工大学本科毕业设计（论文）](tyut-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [太原理工大学毕业设计（论文）撰写规范](https://math.tyut.edu.cn/info/1085/3476.htm) |
| [Taylor & Francis Interact 宽版单栏稿件](tandf-interact-large) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [Taylor & Francis Interact 标准单栏稿件](tandf-interact-standard) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [《英国医学杂志》原创研究论文投稿稿](bmj-research-article-submission) | `bmj` | [The BMJ Article Types and Preparation](https://www.bmj.com/about-bmj/resources-authors/article-types) |
| [中国有色金属学报投稿稿](chinese-journal-of-nonferrous-metals-submission) | Zotero 中文样式 | [中国有色金属学报作者投稿须知](https://ysjsxbuser.manuscriptcloud.com/showActivePage?activeId=instructionforsubmission&journalId=287e376fb0354ce8b0c937a2c7ca5595) |
| [《Journal of Finance》投稿稿](journal-of-finance-submission) | `journal-of-finance` | [The Journal of Finance submission rules and style](https://afajof.org/wp-content/uploads/JF_Submission_Guidelines.pdf) |
| [《柳叶刀》原创研究论文投稿稿](the-lancet-original-research-submission) | `american-medical-association` | [The Lancet Information for Authors](https://els-jbs-prod-cdn.jbs.elsevierhealth.com/pb/assets/raw/Lancet/authors/tl-info-for-authors.pdf) |
| [香港大学研究型研究生学位论文](hku-research-degree-thesis) | `apa` | [HKU Calendar 2026–2027: Regulations for Higher Degrees by Research](https://calendar.hku.hk/regulations-governing-the-format-binding-and-presentation-of-theses-for-higher-degrees-by-research/) |
| [天津工业大学研究生学位论文](tiangong-graduate-thesis) | `gb-t-7714-2015-numeric` | [天津工业大学研究生院正式扉页 Word；正文按校方现行撰写规范](https://yjsb.tiangong.edu.cn/2023/0519/c2713a85602/page.htm) |
| [天津医科大学硕博学位论文](tmu-graduate-thesis) | Zotero 中文样式 | [天津医科大学研究生院答辩与学位申请相关材料及硕博学位论文模板](https://gs.tmu.edu.cn/2023/0224/c3124a63881/page.htm) |
| [天津师范大学公共管理硕士学位论文](tjnu-mpa-thesis) | `chicago-notes-bibliography` | [天津师范大学公共管理硕士（MPA）研究生学位论文撰写要求](https://mpa.tjnu.edu.cn/info/1045/1067.htm) |
| [天津大学地球系统科学学院研究生学位论文](tju-earth-graduate-thesis) | `gb-t-7714-2015-numeric` | [天津大学地科院博士、硕士研究生学位论文统一格式的规定](https://earth.tju.edu.cn/ThesisTemplate.pdf) |
| [天津科技大学本科毕业设计（论文）](tust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [天津科技大学普通本科生毕业设计（论文）撰写规范](https://zdh.tust.edu.cn/docs/2024-05/2a769a7ed5594227a6b24ffa97e3a7a6.pdf) |
| [天津大学本科毕业论文（设计）](tju-undergraduate-current) | `gb-t-7714-2015-numeric` | [天津大学2026届学生维护模板（按2025修订版规范）](https://github.com/OmegaAndre/TJUThesis-2026-Graduation-Bachelor/tree/6879f80f55ec252c403f18122684b875fc77a27a) |
| [西藏大学硕士、博士学位论文](xzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [西藏大学硕博论文 LaTeX 模板](https://gitee.com/ylxdxx/ZD-SS-template) |
| [TMLR 期刊论文](tmlr) | `apa` | [Transactions on Machine Learning Research Author Guide](https://www.jmlr.org/tmlr/author-guide.html) |
| [同济大学“挑战杯”校内选拔赛论文](tongji-challenge-cup-paper) | `gb-t-7714-2015-numeric` | [同济大学2027“挑战杯”校内选拔赛现行通知与附件8](https://student-tjdi.tongji.edu.cn/detail.do?id=990) |
| [同济大学研究生学位论文](tongji-graduate-thesis) | Zotero 中文样式 | [同济大学研究生院 2025年10月学位论文写作规范与参考示例](https://gs.tongji.edu.cn/content.jsp?urltype=news.NewsContentUrl&wbnewsid=1754&wbtreeid=1063) |
| [《旅游学刊》投稿稿](tourism-tribune-submission) | Zotero 中文样式 | [《旅游学刊》编辑部投稿须知](https://lyxk.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《电工技术学报》中文论文投稿](transactions-china-electrotechnical-society-cn-submission) | Zotero 中文样式 | [中国电工技术学会《电工技术学报》论文模板与写作注意事项](https://www.cesmedia.cn/xhtml/folder/19030585-1.htm) |
| [《材料热处理学报》投稿稿](transactions-materials-and-heat-treatment-cn-submission) | `chinese-gb7714-2005-numeric` | [《材料热处理学报》编辑部投稿稿格式模板](https://jscl.cbpt.cnki.net/portal) |
| [农业工程学报研究论文投稿稿](tcsae-research-article-submission) | Zotero 中文样式 | [农业工程学报编辑部投稿须知](https://nygcxb.ijournals.cn/nygcxb/site/menus/4) |
| [清华大学研究生学位论文](tsinghua-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [清华大学研究生学位论文写作指南（2025年3月版）](https://www.dhs.tsinghua.edu.cn/wp-content/uploads/2023/12/2025032107444819.pdf) |
| [代尔夫特理工大学本科与硕士学位论文](tudelft-bsc-msc-report) | `ieee` | [TU Delft institutional gallery: TU Delft report by Novanext](https://www.overleaf.com/latex/templates/tud-report/qrntwbrqpckw) |
| [代尔夫特理工大学博士学位论文](tudelft-doctoral-dissertation) | `apa` | [TU Delft Graduate School: Doctoral Regulations and January 2026 Title Page Manuals](https://www.tudelft.nl/en/ae/research/ae-graduate-school/forms-regulations-documents) |
| [UAI 2027 会议论文](uai-conference-2027) | `apa` | [UAI 2027 official submission instructions](https://www.auai.org/uai2027/submission_instructions) |
| [加州大学圣迭戈分校博士／硕士学位论文](ucsd-dissertation-thesis) | `american-sociological-association` | [UC San Diego Dissertation and Thesis Formatting Manual (2025–2026)](https://grad.ucsd.edu/_files/academics/formattingmanual.pdf) |
| [北卡罗来纳大学夏洛特分校硕博学位论文](unc-charlotte-dissertation-thesis) | `apa` | [UNC Charlotte ETD General Formatting Requirements, official January 2026 file](https://graduateschool.charlotte.edu/wp-content/uploads/sites/1427/2026/01/Electronic-Thesis-and-Dissertation-ETD-General-Formatting-Requirements-1.pdf) |
| [安徽建筑大学艺术学院本科毕业设计开题报告](ahjzu-art-undergraduate-design-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [02-艺术学院毕业设计开题报告模版2024](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [合肥大学本科毕业设计（论文）](hfuu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：5.1 封面、5.2 撰写规范、5.3 模板、6.1–6.2 声明](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [芜湖学院本科毕业设计（论文）](uwh-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [芜湖学院毕业设计（论文）撰写规范2026：芜湖学院格式范例](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [合肥大学本科毕业设计（论文）开题报告](hfuu-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：1.2 毕业设计（论文）开题报告](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [芜湖学院本科毕业设计（论文）开题报告](uwh-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [芜湖学院2026年过程性材料模板：开题报告书](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [伦敦大学学院博士学位论文](ucl-doctoral-thesis) | `apa` | [UCL Doctoral School: Thesis preparation, submission and publishing](https://www.ucl.ac.uk/study/doctoral-school/regulations/essential-procedures-and-policies/thesis-preparation-submission-and-publishing) |
| [阿拉斯加大学费尔班克斯分校学位论文（专著式）](uaf-dissertation-thesis) | `apa` | [UAF Graduate School AY 2026–27 Monograph Style official sample](https://www.uaf.edu/gradschool/current-students/formatting/monograph-template-26-27.pdf) |
| [英属哥伦比亚大学奥肯那根校区学位论文](ubc-okanagan-graduate-thesis) | `harvard-cite-them-right` | [UBC Okanagan College of Graduate Studies, Thesis Preparation and Committee Recommendation Form](https://gradstudies.ok.ubc.ca/academics/thesis-and-dissertation/preparation/) |
| [英属哥伦比亚大学温哥华校区研究生学位论文](ubc-vancouver-graduate-thesis) | `apa` | [UBC Vancouver current Graduate and Postdoctoral Studies formatting; Sample Thesis V4, 27 March 2026](https://www.grad.ubc.ca/current-students/dissertation-thesis-preparation/formatting-requirements) |
| [加州大学伯克利分校博士学位论文](berkeley-doctoral-dissertation) | `apa` | [Berkeley Graduate Division Dissertation Writing and Filing, official standard, DE and joint examples](https://grad.berkeley.edu/academics/degree-progress/dissertation/) |
| [剑桥大学研究学位论文（电子版）](cambridge-pgr-thesis) | `apa` | [Cambridge Students Research Degree Thesis Submission Checklist, March 2026](https://www.cambridgestudents.cam.ac.uk/files/pgr_thesis_submission_checklist.pdf) |
| [中国科学院大学研究生学位论文](ucas-graduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学院大学研究生学位论文模板（2024年10月更新）](https://edu.iphy.ac.cn/?id=46742&q=moredetail) |
| [中国科学院大学本科毕业论文（设计）](ucas-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [本科部毕业论文（设计）撰写规范指导意见（2023年10月修订）](https://bkjy.ucas.ac.cn/index.php/jyjx/pyhj/3943-2018-03-16-03-03-31) |
| [爱丁堡大学研究型学位论文](edinburgh-pgr-thesis) | `apa` | [University of Edinburgh Postgraduate Research Thesis Guidance, effective 1 August 2026](https://registryservices.ed.ac.uk/sites/default/files/2026-08/Postgraduate%20Research%20Thesis%20Guidance.pdf) |
| [电子科技大学研究生学位论文](uestc-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [电子科技大学研究生院《研究生学位论文撰写规范》与四类封面原件](https://gr.uestc.edu.cn/xiazai/114/3917) |
| [伊利诺伊大学厄巴纳－香槟分校研究生学位论文](illinois-graduate-thesis) | `apa` | [Graduate College: Thesis Format Requirements](https://grad.illinois.edu/academics/thesis-dissertation/format-requirements) |
| [对外经济贸易大学研究生学位论文](uibe-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学研究生学位论文写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/36d2c42e7c0b43d4b137ddcce50fb47c.htm) |
| [对外经济贸易大学本科毕业论文（设计）](uibe-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学本科毕业论文（设计）写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/c41a7d0cc7964a1c9416a67598a4d653.htm) |
| [济南大学成人高等教育本科毕业论文](ujn-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [济南大学成人高等教育本科生毕业论文（设计）撰写规范](https://sce.ujn.edu.cn/info/1014/1293.htm) |
| [澳门大学博士学位论文（英文）](um-doctoral-thesis-en) | `apa` | [UM Graduate School Doctoral Thesis Format r02](https://grs.um.edu.mo/wp-content/uploads/Guidelines-Governing-the-Format-of-PhD-Theses-Final.pdf) |
| [曼彻斯特大学 PGR 研究型学位论文](manchester-pgr-thesis) | `apa` | [University of Manchester Presentation of Theses Policy, March 2026 §§6–9](https://documents.manchester.ac.uk/display.aspx?DocID=7420) |
| [墨尔本大学研究型研究生学位论文](unimelb-research-thesis) | `apa` | [Preparation of Graduate Research Theses Process](https://gradresearch.unimelb.edu.au/processes/preparation-of-graduate-research-theses) |
| [密歇根大学 Rackham 音乐创作博士学位论文](michigan-rackham-dma-composition) | `apa` | [Rackham Graduate School: D.M.A. Formatting Guidelines](https://rackham.umich.edu/wp-content/uploads/2022/11/dma-formatting-guidelines.pdf) |
| [密歇根大学 Rackham 博士学位论文](michigan-rackham-dissertation) | `apa` | [Rackham Graduate School: Doctoral Dissertation Formatting Guidelines](https://rackham.umich.edu/navigating-your-degree/formatting-guidelines/) |
| [俄勒冈大学硕博学位论文](uo-dissertation-thesis) | `apa` | [University of Oregon Thesis and Dissertation Style and Policy Manual, Revised December 2023](https://graduatestudies.uoregon.edu/sites/default/files/2023-07/2023-style-manual.pdf) |
| [昆士兰大学研究型学位论文](uq-hdr-thesis) | `apa` | [UQ Thesis Preliminary Pages and current format rules](https://my.uq.edu.au/node/1707/5) |
| [北京科技大学本科生毕业设计（论文）选题报告](ustb-undergraduate-topic-report) | `gb-t-7714-2015-numeric` | [教务处选题报告样板页汇集（正式打印样）](https://jwc.ustb.edu.cn/fylm/xs/pyfahkcsz/bysh/xgxzc/e799336511254ffca8f0da2ce15711c4.htm) |
| [中国科学技术大学本科毕业论文（设计）](ustc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学技术大学本科毕业论文（设计）](https://www.teach.ustc.edu.cn/?attachment_id=13867) |
| [上海理工大学研究生学位论文开题报告](usst-graduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海理工大学研究生学位论文开题报告原表](https://sea.usst.edu.cn/_upload/article/files/3e/64/006228ee4901a9709b4b9b53798f/c2eb524f-814f-485c-8d12-66ff219a9f9e.pdf) |
| [上海理工大学专业硕士学位论文](usst-professional-masters-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学专业学位教育中心：学位论文格式要求](https://pdec.usst.edu.cn/2026/0916/c17295a370602/page.htm) |
| [上海理工大学本科毕业论文（设计）](usst-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学本科毕业论文（设计）撰写规范及样本](https://chxy.usst.edu.cn/2026/0312/c17378a357249/page.htm) |
| [南佛罗里达大学硕博学位论文](usf-dissertation-thesis) | `apa` | [USF OGS ETD Formatting Requirements and Spring 2026 Word Template](https://www.usf.edu/graduate-studies/students/electronic-thesis-dissertation/etd-formatting-requirements/index.aspx) |
| [悉尼大学研究型学位论文（送审稿）](sydney-hdr-thesis-exam) | `apa` | [University of Sydney – Preparing your thesis](https://www.sydney.edu.au/research/graduate-research/current-students/thesis-and-examination/preparing-your-thesis.html) |
| [东京大学公共政策大学院博士学位论文](utokyo-graspp-doctoral-thesis) | `chicago-author-date` | [The University of Tokyo GraSPP: AY2026 Guidelines for Thesis Submission](https://www.pp.u-tokyo.ac.jp/en/current-students/courses-grading/for-phd/) |
| [多伦多大学研究生学位论文](utoronto-sgs-thesis) | `apa` | [University of Toronto SGS Producing Your Thesis and official Word template](https://www.sgs.utoronto.ca/current-students/program-completion/producing-your-thesis/) |
| [新南威尔士大学研究型学位论文](unsw-hdr-thesis) | `apa` | [UNSW Thesis Format Guide – 3 August 2026](https://www.unsw.edu.au/content/dam/pdfs/research/higher-degree-research/thesis-format-guide.pdf) |
| [中国石油大学（华东）海洋与空间信息学院本科毕业设计（论文）开题报告](upc-east-ocean-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知附件2 Word原样](https://ocean.upc.edu.cn/2026/1201/c15098a509512/page.htm) |
| [《铀矿冶》投稿稿](uranium-mining-and-metallurgy-cn-submission) | `gb-t-7714-2025-numeric` | [《铀矿冶》编辑部正式投稿稿模板](https://ykyi.cbpt.cnki.net/portal/journal/portal/client/news/72fbe4ad3a8020dd868bee65b6d7e470) |
| [USENIX 通用双栏论文](usenix-conference-paper) | `springer-lecture-notes-in-computer-science-alphabetical` | [USENIX Conference Paper Templates and USENIX Security 2027 Author Kit](https://www.usenix.org/conferences/author-resources/paper-templates) |
| [北京科技大学硕士与博士学位论文](ustb-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京科技大学研究生院学位论文模板与撰写规范](https://gs.ustb.edu.cn/index.php/cms/item-view-id-3319.shtml) |
| [北京科技大学文法学院硕士学位论文](ustb-humanities-law-masters-thesis) | Zotero 中文样式 | [北京科技大学文法学院硕士学位论文模板](https://wenfa.ustb.edu.cn/xzzx/zlxz/e69768507b794e628aa4868ab77a6bf8.htm) |
| [北京科技大学本科毕业设计（论文）](ustb-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京科技大学教务处当届毕业设计（论文）工作通知](https://jwc.ustb.edu.cn/tztg/dc78f7df29194c67b9c96e6b82562a2b.htm) |
| [中国科学技术大学学术学位开题报告](ustc-academic-degree-proposal) | `gb-t-7714-2015-numeric` | [中国科学技术大学研究生院学术学位开题报告样表、评审表](https://gradschool.ustc.edu.cn/article/3133) |
| [中国科学技术大学先进技术研究院专业硕士开题报告](ustc-iat-professional-proposal) | `gb-t-7714-2015-numeric` | [先进技术研究院2026年秋季开题通知及附件1](https://iat.ustc.edu.cn/iat/x198/20261030/8164.html) |
| [东京大学驹场综合文化研究科 GPEAK 博士论文](utokyo-komaba-gpeak-doctoral) | `apa` | [UTokyo Komaba GPEAK 2026A Dissertation Guidelines and First Page](https://www.c.u-tokyo.ac.jp/eng_site/graduate/thesis/doctor/) |
| [《给水排水》论文投稿](water-and-wastewater-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《给水排水》官网论文模板](https://jzjs.build.com.cn/WKA/WebPublication/wkTextContent.aspx?navigationContentID=6f928c30-05ab-48c6-974d-e52d61675f5b) |
| [《净水技术》投稿稿](water-treatment-technology-cn-submission) | `chinese-gb7714-2005-numeric` | [《净水技术》编辑部投稿规范与模板](https://www.jsjs1982.com/portal/page/index.html?id=12) |
| [《水利水电技术（中英文）》投稿稿](water-resources-and-hydropower-engineering-cn-submission) | `chinese-gb7714-2005-numeric` | [《水利水电技术（中英文）》编辑部现行投稿体例与模板](https://sjwj.cbpt.cnki.net/portal) |
| [武汉东湖学院学生实习报告](wdu-student-internship-report) | `gb-t-7714-2015-numeric` | [武汉东湖学院教务处：《实习教学管理规定》附表6](https://www.wdu.edu.cn/gljg/jwc/gzzd/202604/P020260409589843852308.pdf#page=27) |
| [温州商学院金融贸易学院专科毕业实习报告（设计）](wzbc-finance-associate-internship-design) | `gb-t-7714-2015-numeric` | [金融贸易学院专科实习附件10参考模版及附件11撰写标准](https://szjj.wzbc.edu.cn/Art/Art_2435/Art_2435_134266.aspx) |
| [温州医科大学研究生学位论文](wmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [温州医科大学研究生学位论文编排及打印格式要求](https://yjsy.wmu.edu.cn/info/3731/162844.htm) |
| [西湖大学博士学位论文](westlake-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西湖大学学位论文 LaTeX 模板 WestlakeThesis](https://ctan.org/pkg/westlakethesis) |
| [惠顿学院科学实验报告](wheaton-science-lab-report) | `apa` | [Wheaton College Writing Center: Lab Report in the Sciences](https://www.wheaton.edu/academics/services/writing-center/writing-resources/lab-report-in-the-sciences) |
| [Wiley PDF Design 单栏投稿稿](wiley-pdf-design-single) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wiley PDF Design 双栏投稿稿](wiley-pdf-design-double) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [《世界农业》投稿稿](world-agriculture-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《世界农业》编辑部现行投稿体例与模板](https://sjny.cbpt.cnki.net/portal) |
| [武汉工商学院非理工科实验报告](wtbu-nonstem-lab-report) | `gb-t-7714-2015-numeric` | [武汉工商学院实验教学中心：附件5 非理工科实验报告模板](https://www.wtbu.edu.cn/experiment/2024/0423/c1429a127139/page.htm) |
| [武汉大学新闻与传播学院研究生学位论文](whu-journalism-graduate-thesis) | `chinese-gb7714-2005-author-date` | [武汉大学新闻与传播学院 2026 届研究生论文版式及模板](https://journal.whu.edu.cn/graduate/notice/20251218qgky) |
| [武汉理工大学硕博学位论文](whut-graduate-thesis) | `gb-t-7714-2015-numeric` | [武汉理工大学学位论文（印刷）参考格式](https://github.com/lxidea/WHUT-dissertation-latex/tree/4b14674498c91d16f9b7d26ccf387dc0c39cf9b0/official-format) |
| [武汉理工大学本科毕业设计（论文）](whut-bachelor-thesis) | Zotero 中文样式 | [武汉理工大学本科生毕业设计（论文）撰写规范](https://stle.whut.edu.cn/bks/jxwj/202412/P020241231655117071212.pdf#page=41) |
| [芜湖学院本科毕业设计（论文）任务书](uwh-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [芜湖学院2026年过程性材料的本科毕业设计（论文）任务书](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [芜湖学院本科毕业设计（论文）中期检查表（学生）](uwh-undergraduate-thesis-interim-report) | `gb-t-7714-2025-numeric` | [芜湖学院2026年过程性材料的本科毕业设计（论文）中期检查表（学生）](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [武汉科技大学汽车与交通工程学院实习手册](wust-automotive-internship-handbook) | `gb-t-7714-2015-numeric` | [武汉科技大学汽车与交通工程学院：实习教学资料手册](https://qcyjt.wust.edu.cn/__local/5/94/90/8E00A5B670A754062EFB2E0EE65_D185D580_2624EB.pdf#page=138) |
| [西安建筑科技大学自然科学类硕博学位论文](xauat-natural-science-graduate-thesis) | Zotero 中文样式 | [西建大研〔2023〕7号研究生学位论文撰写标准及模板](https://gs.xauat.edu.cn/info/1023/3637.htm) |
| [西安交通大学本科毕业设计（论文）](xjtu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西安交通大学 2026 届维护 LaTeX 与附载校本 2025 修订 Word](https://github.com/bbrroo321/XJTU_LaTeX_2026) |
| [厦门大学本科毕业论文（设计）](xmu-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [厦门大学本科毕业论文（设计）规范（厦大教〔2016〕5号）](https://jwc.xmu.edu.cn/info/2301/64141.htm) |
| [湘潭大学商学院本科毕业论文](xtu-business-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湘潭大学商学院 2027 届本科毕业论文正文模板及撰写要求（附件4）](https://business.xtu.edu.cn/index.jsp?ac=view&cd=news&id=202609300001) |
| [西安电子科技大学中文博士与学术硕士学位论文](xidian-academic-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5087.htm) |
| [西安电子科技大学中文硕士专业学位论文](xidian-professional-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5086.htm) |
| [新疆农业大学研究生论文开题报告](xjau-graduate-proposal) | `gb-t-7714-2015-numeric` | [新疆农业大学学术及专业学位研究生开题报告（化学化工学院发布）](https://hgxy.xjau.edu.cn/1344/list6.htm) |
| [新疆农业大学机电工程学院毕业实习（调研）报告](xjau-engineering-internship-report) | `gb-t-7714-2015-numeric` | [本科生毕业设计相关资料·附件16 毕业实习（调研）报告参考格式](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [新疆农业大学本科毕业论文（设计）](xjau-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [本科毕业设计相关资料·附件4 本科毕业论文（设计）撰写规范及范本](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [新疆农业大学本科毕业论文（设计）开题报告](xjau-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [本科毕业设计相关资料·附件1 本科开题报告](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [新疆大学理工类学术硕士学位论文](xju-science-academic-master-thesis) | Zotero 中文样式 | [新疆大学研究生学位论文写作指南](https://gcsxy.xju.edu.cn/info/1025/1026.htm) |
| [新疆大学普通本科毕业论文（设计）](xju-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [新疆大学本科毕业论文规范及格式](https://dkxy.xju.edu.cn/info/1490/3569.htm) |
| [西安航空学院本科毕业设计（论文）](xaau-undergraduate-thesis) | Zotero 中文样式 | [西安航空学院本科毕业设计（论文）撰写规范（修订）](https://jwc.xaau.edu.cn/info/1201/2427.htm) |
| [西安体育学院本科生毕业论文（设计）中期检查报告](xaipe-undergraduate-interim-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://www.xaipe.edu.cn/jwc/info/1391/18736.htm) |
| [西安体育学院本科生毕业论文（设计）开题报告](xaipe-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://www.xaipe.edu.cn/jwc/info/1391/18736.htm) |
| [西安工程大学学术学位硕士论文](xpu-academic-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://mkszy.xpu.edu.cn/info/1120/3332.htm) |
| [西安石油大学本科毕业设计（论文）](xsyu-undergraduate-thesis) | Zotero 中文样式 | [西安石油大学本科毕业设计（论文）撰写规范](https://lxy.xsyu.edu.cn/info/1035/1804.htm) |
| [西安邮电大学高等学历继续教育本科毕业设计（论文）](xupt-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西安邮电大学高等学历继续教育本科毕业设计（论文）官方模板与撰写规范](https://sce.xupt.edu.cn/info/1156/4046.htm) |
| [延边大学继续教育学院本科毕业论文](ybu-adult-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [延边大学继续教育学院毕业论文（设计）撰写规范](https://chengjiao.ybu.edu.cn/html/2025/tzgg_0928/493.html) |
| [延边大学研究生学位论文](ybu-graduate-thesis) | Zotero 中文样式 | [延边大学博/硕士学位论文撰写规范](https://mppa.ybu.edu.cn/info/1020/1084.htm) |
| [盐城工学院本科生优秀毕业设计（论文）压缩稿](ycit-excellent-thesis-digest) | `china-national-standard-gb-t-7714-2015-numeric` | [盐城工学院本科生优秀毕业设计（论文）压缩稿格式规范](https://dianqi.ycit.edu.cn/neirong.jsp?urltype=news.NewsContentUrl&wbnewsid=19215&wbtreeid=3234) |
| [长江大学本科毕业论文](yangtzeu-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [长江大学本科生院：本科生毕业论文（设计）规范化要求](https://bks.yangtzeu.edu.cn/info/1053/5004.htm) |
| [扬州大学研究生学位论文](yzu-graduate-thesis) | Zotero 中文样式 | [扬州大学研究生学位论文格式规范（修订）及附录](https://mpa.yzu.edu.cn/uploadfile/2026102110005046900.pdf) |
| [扬州大学本科毕业论文](yzu-undergraduate-thesis) | Zotero 中文样式 | [扬州大学本科生毕业设计（论文）工作条例·附件一](https://jwc.yzu.edu.cn/__local/4/08/A3/F5173A6F19FF955F737B3200438_4E76D327_2F000.doc) |
| [燕山大学研究生学位论文](ysu-graduate-thesis) | `gb-t-7714-2015-numeric` | [燕山大学研究生学位论文撰写规范](https://gs.ysu.edu.cn/__local/2/15/24/08012D3A912D9F0F9876ACC4F9C_58B3EE2B_147F39.pdf) |
| [宜宾学院实验报告](yibinu-laboratory-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.yibinu.edu.cn/info/1090/3155.htm) |
| [云南艺术学院本科毕业论文](ynart-undergraduate-thesis) | Zotero 中文样式 | [本科生毕业论文管理办法·附件1](https://jwc.ynart.edu.cn/info/1012/3321.htm) |
| [云南师范大学高等学历继续教育本科毕业论文（设计）](ynnu-continuing-undergraduate-thesis) | Zotero 中文样式 | [云南师范大学高等学历继续教育本科毕业论文（设计）规范要求（2021年11月修订）](https://wxy.ynnu.edu.cn/info/1054/3838.htm) |
| [云南大学研究生学位论文](ynu-graduate-thesis) | Zotero 中文样式 | [云南大学研究生学位论文写作规范及原始范本](https://office.ynu.edu.cn/info/1080/1701.htm) |
| [云南大学本科毕业论文（设计）](ynu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [云南大学本科毕业论文（设计）当期通知及写作规范](https://www.jwc.ynu.edu.cn/info/1009/4398.htm) |
| [枣庄学院成人高等教育本科毕业论文（设计）](uzz-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [成人高等教育本科生毕业论文（设计）工作管理规定，附件1–4](https://jxjy.uzz.edu.cn/info/1008/1088.htm) |
| [吉首大学张家界学院本科毕业论文（设计）](zjjc-2027-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [吉首大学张家界学院本科毕业论文（设计）撰写规范](https://jxkyc.zjjc.edu.cn/m99/zdwj/20261008/67587.html) |
| [肇庆学院本科毕业论文（设计）](zqu-undergraduate-thesis) | Zotero 中文样式 | [肇庆学院本科毕业论文（设计）写作与印制规范（2025）](https://lyxy.zqu.edu.cn/info/1066/11306.htm) |
| [浙江农林大学研究生学位论文](zafu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江农林大学研究生学位论文编写规则](https://yjsb.zafu.edu.cn/info/1079/7849.htm) |
| [浙江农林大学风景园林与建筑学院本科毕业论文（设计）](zafu-landscape-architecture-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江农林大学风景园林与建筑学院本科毕业论文（设计）撰写规范](https://laas.zafu.edu.cn/info/1147/5276.htm) |
| [浙江工商大学 2027 届本科毕业论文（设计）](zjgsu-undergraduate-2027) | Zotero 中文样式 | [浙江工商大学教务处 2027 届本科毕业论文（设计）通知及正文模板](https://jww.zjgsu.edu.cn/2026/1012/c1331a232672/page.htm) |
| [浙江工商大学研究生学位论文](zjgsu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生院：《浙江工商大学研究生学位论文格式规范》及当期封面、声明](https://yjs.zjgsu.edu.cn/2019/1127/c3843a151616/page.htm) |
| [浙江工商大学本科课程实验报告](zjgsu-undergraduate-lab-report) | `gb-t-7714-2025-numeric` | [浙江工商大学教务处2026—2027第一学期实验教学通知附件2《浙江工商大学实验报告模版》Word](https://jww.zjgsu.edu.cn/2026/0921/c1335a231693/page.htm) |
| [浙江经贸职业技术学院毕业论文（设计）](zjiet-vocational-graduation-thesis) | `gb-t-7714-2015-numeric` | [浙江经贸职业技术学院教务处理工类和文经管类毕业论文2024年样张及格式说明](https://jwc.zjiet.edu.cn/2060/list.htm) |
| [浙江师范大学硕士学位论文](zjnu-general-masters-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学教师教育学院：硕士学位论文模板与统一封面](https://jky.zjnu.edu.cn/2025/0928/c4104a528477/page.htm) |
| [浙江师范大学公共管理硕士学位论文](zjnu-mpa-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学公共管理硕士教育中心：2026年学位论文格式及规范](https://my.zjnu.edu.cn/mpa/2026/0302/c13465a547530/page.htm) |
| [浙江师范大学物电学院本科毕业论文（设计）任务书](zjnu-physics-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [浙江师范大学物理与电子信息工程学院2027届本科毕业设计（论文）：附件3中英版](https://wdxy.zjnu.edu.cn/2026/1008/c11607a590933/page.htm) |
| [浙江师范大学物电学院本科毕业论文（设计）开题报告](zjnu-physics-undergraduate-thesis-proposal) | `gb-t-7714-2025-numeric` | [浙江师范大学物理与电子信息工程学院2027届本科毕业设计（论文）：附件4中英版](https://wdxy.zjnu.edu.cn/2026/1008/c11607a590933/page.htm) |
| [浙江师范大学本科毕业论文（中文）](zjnu-undergraduate-thesis-zh) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（中文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [浙江师范大学本科毕业论文（英文）](zjnu-undergraduate-thesis-en) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（英文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [浙江大学研究生学位论文](zju-graduate-thesis) | `chinese-gb7714-2005-numeric` | [浙江大学研究生学位论文编写规则，2027年春季学位通知附件](https://ls.zju.edu.cn/2026/1130/c65190a3232511/page.htm) |
| [浙江大学应用心理专业硕士实践报告](zju-map-professional-practice-report) | `gb-t-7714-2025-numeric` | [浙江大学心理与行为科学系2026年MAP实践答辩通知：附件1](https://psymap.zju.edu.cn/2026/1201/c63987a3233020/page.htm) |
| [浙江大学材料科学与工程学院本科生毕业论文（设计）](zju-materials-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院本科生毕业论文（设计）模板](https://mse.zju.edu.cn/_upload/article/files/ff/29/481e9ab348b5ac2b645c0b76858c/730418b3-a6d5-46dc-92f9-3a2ea7f4f1e5.pdf) |
| [浙江大学材料科学与工程学院本科开题三合一文档](zju-materials-undergraduate-proposal-portfolio) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院2025更新开题三合一模板（2027届沿用）](https://mse.zju.edu.cn/2022/0302/c57178a2502456/page.htm) |
| [浙江财经大学本科毕业论文（设计）](zufe-2027-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江财经大学本科毕业论文（设计）撰写规范](https://ds.zufe.edu.cn/info/1030/15626.htm) |
| [浙江工业大学计算机学院硕士和博士学位论文](zjut-cs-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文格式规范与范例](https://cs.zjut.edu.cn/jsp/news.jsp?neId=8501) |
| [浙江工业大学物理学院本科毕业论文（设计）](zjut-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [毕业论文撰写规范和参考格式](https://wlxy.zjut.edu.cn/index.php/Index/file_news_read?id=9414&pid=4&mid=92) |
| [郑州大学材料科学与工程学院本科毕业论文（设计）](zzu-materials-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [郑州大学本科生毕业论文（设计）工作要求](https://www5.zzu.edu.cn/jwc/info/1125/5488.htm) |
| [仲恺农业工程学院本科毕业论文（设计）](zhku-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [仲恺农业工程学院毕业论文（设计）工作手册·格式规范](https://jwc.zhku.edu.cn/__local/D/10/D5/4B2898EE05B4BE8A297F8A0090D_A1EE984A_1125AF.pdf#page=11) |
| [中南财经政法大学经济学部研究生学位论文](zuel-economics-graduate-thesis) | `gb-t-7714-2015-author-date` | [中南财经政法大学《经济学部研究生学位论文规范》](https://mkszyxy.zuel.edu.cn/_upload/article/files/fe/92/c554a5c14053bb29baebfe6e70a7/38b5a8e0-e55f-46a3-9f08-8fac40b8fc6f.pdf) |
| [《装饰》投稿稿](zhuangshi-design-journal-submission) | `gb-t-7714-2025-note` | [《装饰》杂志社投稿须知](https://www.izhsh.com.cn/about/tougaoxuzhi) |
| [华南农业大学珠江学院本科毕业论文（设计）](scauzj-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华农珠江教字〔2026〕34号附件·本科学生毕业论文（设计）写作与印制规范](https://www.scauzj.edu.cn/rootfiles/2026/10/31/1794773655820393-1794773655837544.pdf#page=261) |
| [郑州工商学院本科毕业论文开题报告](ztbu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [郑州工商学院教务处：本科开题报告表样及格式规范](https://www.ztbu.edu.cn/uploadfile/files/2023/05/06/20230506200046586001.pdf#page=96) |
| [中南财经政法大学法学及文史哲学术硕士学位论文](zuel-law-academic-master-thesis) | Zotero 中文样式 | [中南大学位字〔2017〕18 号 研究生学位论文撰写规范](https://csxy.zuel.edu.cn/_upload/article/files/10/29/f2c2e6954752a3d455f5e8f97e82/8af10034-291c-4944-a251-78407906068e.pdf) |
| [郑州轻工业大学课程设计说明书](zzuli-course-design-report) | `gb-t-7714-2015-numeric` | [郑州轻工业大学教务处：课程设计管理规定第六节和附件2、3](https://jwc.zzuli.edu.cn/_upload/article/files/98/4a/bb7485604ceb9ccd7adb97300d27/17671682-46fc-49f6-a943-3c0a043c6603.pdf#page=12) |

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
