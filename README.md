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

400 journal, conference and thesis templates. Add any of them with the steps above.

| Template | Default citation style | Based on |
|---|---|---|
| [AAAI-27 Conference Manuscript](aaai-27) | `apa` | [AAAI-27 official author kit and submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) |
| [Accounting Research Submission](accounting-research-cn-submission) | Zotero 中文样式 | [中国会计学会《会计研究》投稿须知](https://www.asc.net.cn/AccountingResearch/MagazineProfile.aspx?type=tgzn) |
| [ACS general LaTeX-layout manuscript](acs-manuscript) | `american-chemical-society` | [ACS Publications and Joseph Wright official LaTeX submission template](https://www.overleaf.com/latex/templates/latex-template-for-american-chemical-society-acs-journal-submissions/nzngbcrcptmm) |
| [Acta Aeronautica et Astronautica Sinica Chinese Submission](acta-aeronautica-et-astronautica-sinica-cn-submission) | Zotero 中文样式 | [《航空学报》官方投稿须知与2026年10月论文模板](https://hkxb.buaa.edu.cn/CN/column/column86.shtml) |
| [Acta Agronomica Sinica Submission](acta-agronomica-sinica-submission) | `gb-t-7714-2015-numeric` | [《作物学报》编辑部投稿指南](https://zwxb.chinacrops.org/CN/column/column7.shtml) |
| [Acta Automatica Sinica Chinese submission](acta-automatica-sinica-cn-submission) | `ieee` | [《自动化学报》投稿须知及投稿排版建议](https://www.aas.net.cn/news/lunwenmoban.htm) |
| [Acta Chimica Sinica A4 Research Submission](acta-chimica-sinica-submission) | `american-chemical-society` | [《化学学报》编辑部作者指南 §3](https://sioc-journal.cn/Jwk_hxxb/CN/column/column58.shtml) |
| [Acta Electronica Sinica Manuscript for Double-blind Review](aes-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》官网投稿模板下载](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [Acta Horticulturae Sinica PDF submission](acta-horticulturae-sinica-cn-pdf-submission) | Zotero 中文样式 | [《园艺学报》官方论文模板与投稿指南](https://www.ahs.ac.cn/CN/column/column184.shtml) |
| [Acta Meteorologica Sinica Chinese Submission](acta-meteorologica-sinica-cn-submission) | Zotero 中文样式 | [中国气象学会期刊《气象学报》官方征稿简则](https://pubs.cstam.org.cn/data/article/qxxb/preview/pdf/1-6-4-2-1-3-3-1-5-4-zgjz.pdf) |
| [Acta Physica Sinica Submission](acta-physica-sinica-cn-submission) | Zotero 中文样式 | [《物理学报》官方 Word 写作模板](https://editorial.iphy.ac.cn/journalx_aps/basicinfo/viewHtmlFile.action?id=23) |
| [Acta Polymerica Sinica Research Submission](acta-polymerica-sinica-research-submission) | Zotero 中文样式 | [《高分子学报》征稿简则及摘要优化调整公告](https://www.gfzxb.org/cn/info/3756) |
| [Acta Psychologica Sinica Anonymous Submission](acta-psychologica-sinica-review) | Zotero 中文样式 | [《心理学报》编辑部投稿指南](https://journal.psych.ac.cn/xlxb/CN/column/column6.shtml) |
| [AIAA Technical Conference Paper](aiaa-technical-conference-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-conferences/rsssbwthkptn) |
| [AIAA Technical Journal Submission](aiaa-technical-journal-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/latex-template-for-the-preparation-of-papers-for-aiaa-technical-journals/mqqbqqvyhtwm) |
| [AISTATS 2027 Manuscript](aistats-2027) | `apa` | [AISTATS 2027 official formatting and submission FAQ](https://virtual.aistats.org/Conferences/2027/SubmissionFAQ) |
| [American Economic Review Submission](aer-research-submission) | `chicago-author-date` | [AER Submission Guidelines and AEA Templates](https://www.aeaweb.org/journals/aer/submissions) |
| [Angewandte Chemie International Edition Research Article](angewandte-chemie-research-submission) | `ieee` | [Angewandte Chemie International Edition Notice to Authors](https://onlinelibrary.wiley.com/page/journal/15213773/homepage/notice-to-authors) |
| [Anhui University Graduate Thesis](ahu-graduate-thesis) | Zotero 中文样式 | [安徽大学图书馆学位论文提交及撰写规定](https://lib.ahu.edu.cn/engine2/general/more?t=52B1CA2BA6C753E7855DB35040178E4F2BAF06D4C2A13A94FF25274CC39EAF12B0D668635231E4EB50A88391EF6FCAF4) |
| [Anhui University Undergraduate Thesis](ahu-undergraduate-thesis) | Zotero 中文样式 | [安徽大学本科毕业论文（设计、创作）撰写规范](https://dqxy.ahu.edu.cn/_upload/article/files/f7/0f/5d56dd1e468283cc49ba17c21876/90e3f3ea-1e0e-4b46-bef5-05104eab19ea.pdf#page=59) |
| [APA 7 professional manuscript](apa-7-professional) | `apa` | [APA Style: Professional Paper Format](https://apastyle.apa.org/style-grammar-guidelines/paper-format) |
| [APS Physical Review Accelerators and Beams preprint](aps-prab-preprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [APS Physical Review Accelerators and Beams reprint](aps-prab-reprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [Australian National University Higher Degree by Research Thesis](anu-hdr-thesis) | `apa` | [ANU HDR Submission and Examination Procedure, 5 August 2026](https://policies.anu.edu.au/ppl/document/ANUP_012815) |
| [Beijing Foreign Studies University undergraduate thesis](bfsu-undergraduate-thesis) | `apa` | [北京外国语大学本科毕业论文（设计）工作规定](https://europe.bfsu.edu.cn/__local/F/F2/8A/3C03A1014CFADCB7D841A0B8A28_16A37BAC_9D263.pdf#page=9) |
| [Beijing Forestry University Undergraduate STEM Thesis and Design](bjfu-undergraduate-stem) | Zotero 中文样式 | [北京林业大学本科毕业论文（设计）撰写与印制规范](https://jwc.bjfu.edu.cn/xzzq/1efb89022b094b7a84c354b75e48b510.html) |
| [Beijing Jiaotong University graduate thesis](bjtu-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京交通大学研究生学位论文写作规范](https://gs.bjtu.edu.cn/glwj/xw/35aeeacb625243cd8297e13b332e32dc.htm) |
| [Beijing Jiaotong University undergraduate thesis](bjtu-undergraduate-2027) | `gb-t-7714-2015-numeric` | [北京交通大学本科毕业设计（论文）规范与质量抽检办法](https://civil.bjtu.edu.cn/media/attachments/2026/11/20261102165521_58.pdf) |
| [Beijing University of Chemical Technology English-major undergraduate thesis](buct-english-undergraduate-thesis) | `harvard-cite-them-right` | [北京化工大学英语专业毕业论文有关规定](https://xxgk.buct.edu.cn/_upload/article/files/f1/8c/4d9f666547b3933b6576d9998496/89705d34-feec-490c-8385-9631945efe2a.pdf#page=30) |
| [Beijing University of Chemical Technology graduate thesis](buct-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京化工大学研究生学位论文撰写规范](https://graduate.buct.edu.cn/_upload/article/files/84/75/dd7d50904149b49a54fa8f78b10b/34a3154b-6aed-453d-ae6d-f0ff5fc20e29.pdf) |
| [Beijing University of Chemical Technology undergraduate thesis](buct-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [本科生毕业设计（论文）撰写规范](https://jiaowuchu.buct.edu.cn/2018/1009/c515a22046/page.htm) |
| [Beijing University of Chinese Medicine humanities and social sciences thesis](bucm-humanities-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=23) |
| [Beijing University of Posts and Telecommunications STEM graduate thesis](bupt-stem-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京邮电大学研究生学位论文写作与制作规范及理工科 Word 样张](https://github.com/ForestsKing/BUPT-Thesis-Template/tree/c7df05803a1d808af49265e1be691640fee202e9/materials) |
| [Beijing University of Posts and Telecommunications undergraduate thesis](bupt-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京邮电大学本科毕业设计（论文）指导手册](https://jwc.bupt.edu.cn/bkbysjlwzdsc.pdf#page=10) |
| [Beijing University of Technology graduate thesis](bjut-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京工业大学研究生学位论文撰写规范](https://graduate.bjut.edu.cn/beijinggongyedaxueyanjiushengxueweilunwenzhuanxieguifan2023.pdf) |
| [Capital Medical University graduate thesis](ccmu-graduate-thesis) | Zotero 中文样式 | [首都医科大学学位论文撰写与印制要求](https://yjsh.ccmu.edu.cn/xwgz/lwdb/65d371968cab4a54ad9a1531f3538700.htm) |
| [Capital Normal University graduate thesis](cnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学研究生院学位论文要求与论文样例](https://grad.cnu.edu.cn/xw1/xwlw/boda_1612925085_1112.htm) |
| [Capital Normal University undergraduate thesis](cnu-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学普通本科毕业论文格式规范](https://jwc.cnu.edu.cn/sjjx/glwj/9f3a1a4bb41247e2802e5296c9dc18f9.htm) |
| [Carnegie Mellon University College of Engineering Thesis](cmu-engineering-thesis) | `harvard-cite-them-right` | [CMU College of Engineering Thesis and Dissertation Standards and exact title page sample](https://engineering.cmu.edu/education/academic-policies/graduate-policies/thesis-dissertation.html) |
| [CDUT School of Geophysics Undergraduate Thesis](cdut-geophysics-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都理工大学地球物理学院 2022 届本科 LaTeX 模板及使用指南](https://github.com/fumeng6/CDUT-Undergraduate-Thesis-Template) |
| [Cell Press STAR Methods final manuscript](cell-press-star-manuscript) | `cell` | [Cell Press article templates and STAR Methods author guide](https://www.cell.com/information-for-authors/article-templates) |
| [Central China Normal University doctoral dissertation](ccnu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [Central China Normal University master’s thesis](ccnu-masters-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [Changsha University of Science & Technology Full-Time Professional Master’s Thesis](csust-professional-masters-thesis) | `gb-t-7714-2015-numeric` | [长沙理工大学研究生学位论文撰写规范（2023年）及2026年下半年送审通知](https://www.csust.edu.cn/yjsy/info/1170/10826.htm) |
| [Changsha University of Science & Technology Undergraduate Thesis](csust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [长沙理工大学教务处本科毕业设计（论文）手册及继续教育学院撰写规范](https://www.csust.edu.cn/jwc/info/1156/5295.htm) |
| [Changzhou University Business English Undergraduate Thesis](cczu-business-english-undergraduate) | Zotero 中文样式 | [常州大学2025修订外语类规范：商务英语专业本科生毕业论文编排格式](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Changzhou University Fine Arts and Calligraphy Undergraduate Creative Report](cczu-fine-arts-undergraduate) | Zotero 中文样式 | [常州大学美术与设计类规范及模板（2025修订），附件1 美术与书法类毕业创作报告书排版细则](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Changzhou University Japanese Undergraduate Thesis](cczu-japanese-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-note` | [常州大学美术外语类毕业论文撰写规范及模板，日语专业本科生毕业设计（论文）编排格式及范例](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Changzhou University Master’s Thesis in Chinese](cczu-regular-masters) | Zotero 中文样式 | [常州大学硕士学位论文基本要求和格式规范（含学术、专业型封皮）](https://suc.cczu.edu.cn/2023/0320/c18657a321016/page.htm) |
| [Changzhou University Spanish Undergraduate Thesis](cczu-spanish-undergraduate-thesis) | Zotero 中文样式 | [常州大学外语类毕业论文撰写规范及模板，西班牙语专业本科生毕业设计（论文）编排格式](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Changzhou University Undergraduate Design Report](cczu-design-landscape-undergraduate) | `gb-t-7714-2015-numeric` | [美术与设计类本科毕业论文（设计）撰写规范及模板（2025修订），设计类](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Changzhou University Undergraduate Thesis in Economics, Management, Humanities and Law](cczu-humanities-undergraduate) | Zotero 中文样式 | [常州大学本科毕业论文（设计）撰写规范及模板（2025修订，经管文法类）](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Changzhou University Undergraduate Thesis in STEM](cczu-stem-undergraduate) | Zotero 中文样式 | [常州大学本科毕业论文（设计）撰写规范及模板（2025修订，理工类）](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [Chang’an University master’s theses and doctoral dissertations](chd-graduate-thesis) | `gb-t-7714-2015-numeric` | [长安大学长大研〔2014〕58号](https://graduate.chd.edu.cn/xwgz/2014/0709/c10039a215016/page.htm) |
| [Chang’an University undergraduate theses and graduation designs](chd-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [长安大学教务〔2025〕1号](https://webplus.chd.edu.cn/_s164/2026/0509/c5515a260541/page.psp) |
| [Chengdu University of Technology Academic Master’s Thesis](cdut-academic-master-thesis) | Zotero 中文样式 | [成都理工大学学术硕士学位论文 LaTeX 模板及使用指南](https://www.overleaf.com/latex/templates/cdut-master-thesis-latex-template-main/yqnxkwwdbjcp) |
| [China Agricultural University natural sciences undergraduate thesis](cau-undergraduate-natural) | Zotero 中文样式 | [中国农业大学本科生毕业论文（设计）撰写基本规范与模板](https://jszx.cau.edu.cn/art/2025/9/2/art_30571_1079380.html) |
| [China Jiliang University graduate thesis](cjlu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国计量大学研究生学位论文参考模板](https://yjsy.cjlu.edu.cn/info/1037/11144.htm) |
| [China Jiliang University undergraduate thesis](cjlu-undergraduate-thesis) | Zotero 中文样式 | [中国计量大学本科生毕业设计（论文）撰写规范](https://jwc.cjlu.edu.cn/wdzx/jsxgwd/bysj6.doc) |
| [China Journal of Highway and Transport Anonymous Submission](chinese-journal-of-highway-transport-blind-submission) | Zotero 中文样式 | [《中国公路学报》官网投稿模板（2022版）](https://zgglxb.chd.edu.cn/CN/column/column7.shtml) |
| [China Pharmaceutical University graduate thesis](cpu-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [中国药科大学 2026 年研究生学位论文格式规范](https://yjsy.cpu.edu.cn/94/0e/c6314a234510/page.htm) |
| [China Pharmaceutical University undergraduate thesis](cpu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [中国药科大学本科毕业论文（设计）撰写规范（修订）](https://jwc.cpu.edu.cn/f1/b1/c844a192945/page.htm) |
| [China Soft Science Submission](china-soft-science-submission) | Zotero 中文样式 | [《中国软科学》编辑部投稿格式](https://www.cssm.com.cn/zgrkx/site/menu/20100925111205001) |
| [China University of Geosciences (Beijing) Academic Graduate Thesis](cugb-academic-graduate-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [China University of Geosciences (Beijing) Professional Master’s Thesis](cugb-professional-master-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [China University of Mining and Technology humanities and social-sciences professional master’s thesis](cumt-humanities-professional-master) | `gb-t-7714-2015-numeric` | [中国矿业大学研究生学位论文模板（人文社科类专业硕士）](https://mba.cumt.edu.cn/89/44/c14542a690500/page.htm) |
| [China University of Mining and Technology mathematics undergraduate thesis](cumt-math-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国矿业大学数学学院本科毕业论文模板](https://math.cumt.edu.cn/_t870/a5/70/c9058a697712/page.htm) |
| [China University of Petroleum (Beijing) undergraduate thesis](cup-beijing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国石油大学（北京）2027 届本科毕业设计（论文）撰写规范](https://www.cup.edu.cn/jwc/sjjx1/41f7d3dfce8248b280411e1ecc06eab3.htm) |
| [China University of Petroleum (East China) Graduate Thesis](upc-east-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国石油大学（华东）研究生学位论文书写指南及模板](https://geori.upc.edu.cn/_t1434/yjsxwlwsxznhsxmb/list.htm) |
| [China University of Political Science and Law undergraduate thesis](cupl-undergraduate-thesis) | Zotero 中文样式 | [中国政法大学本科毕业论文撰写格式规范](https://www.scribd.com/document/765658096) |
| [Chinese Annals of Mathematics, Series A, Initial Submission](chinese-annals-math-a-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学《数学年刊 A 辑》征稿简则](https://camath.fudan.edu.cn/camacn/ch/first_menu.aspx?parent_id=20081019192541001) |
| [Chinese Journal of Analytical Chemistry Chinese Manuscript](chinese-journal-analytical-chemistry-submission) | Zotero 中文样式 | [《分析化学》编辑部官方投稿下载及投稿简则](https://www.scicloudcenter.com/CJAC/fileNotLogin/download) |
| [Chinese Journal of Atmospheric Sciences Research Submission](chinese-journal-atmospheric-sciences-submission) | Zotero 中文样式 | [中国科学院大气科学期刊平台：《大气科学》征稿简则](https://www.iapjournals.ac.cn/dqkx/zgjz) |
| [Chinese Journal of Biotechnology submission](cjb-chinese-submission) | `gb-t-7714-2015-numeric` | [《生物工程学报》编辑部中文写作模板](https://cjb.ijournals.cn/cjbcn/site/menu/20070610225538001) |
| [Chinese Journal of Computers submission](chinese-journal-of-computers-cn-submission) | Zotero 中文样式 | [《计算机学报》稿件模板与征稿指南](https://ict.cas.cn/xscbw/jsjxb/) |
| [Chinese Journal of Geophysics Submission](chinese-journal-geophysics-cn-submission) | Zotero 中文样式 | [《地球物理学报》论文投稿模板](https://www.geophy.cn/cjg/list/tgzx) |
| [Chinese Journal of Geotechnical Engineering submission](cjge-cn-submission) | Zotero 中文样式 | [岩土工程学报编辑部论文模板](https://pubs.cstam.org.cn/cjge/list/download_center) |
| [Chinese Journal of Scientific Instrument Submission](cjsi-cn-submission) | Zotero 中文样式 | [《仪器仪表学报》2026投稿须知及论文模板](https://yqyb.cis.org.cn/yqyb/site/menu/20160125120939077) |
| [Chinese Journal of Theoretical and Applied Mechanics Submission](acta-mechanica-sinica-cn-submission) | Zotero 中文样式 | [《力学学报》官方投稿须知](https://www.scicloudcenter.com/LXXB/fileNotLogin/instructions) |
| [Chinese University of Hong Kong Graduate Thesis](cuhk-graduate-thesis) | `harvard-cite-them-right` | [CUHK Graduate School – Chapter 6: Guide to Thesis Formatting](https://www.gs.cuhk.edu.hk/thesis/research-and-thesis-writing/ch6) |
| [Chongqing University of Posts and Telecommunications Graduate Thesis](cqupt-graduate-thesis) | Zotero 中文样式 | [重庆邮电大学研究生学位论文模板（2022版）](https://github.com/Echoleung/latex_template/tree/abd5c8bef0586ffddb445c575471c17be84bc5ce) |
| [Chongqing University of Technology master’s theses](cqut-masters-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学硕士学位论文规范](https://jxgc.cqut.edu.cn/0855-2024.pdf) |
| [Chongqing University of Technology undergraduate theses](cqut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学本科毕业论文维护样版](https://typst.app/universe/package/modern-cqut-thesis) |
| [CogSci 2027 Full Paper](cogsci-2027-full-paper) | `apa` | [Cognitive Science Society 2027 full paper author kit](https://github.com/neilbramley/cogscisoc) |
| [Columbia University GSAS PhD Dissertation](columbia-gsas-phd) | `apa` | [Columbia University GSAS Formatting Guidelines and Dissertation Template](https://www.gsas.columbia.edu/content/formatting-guidelines-and-dissertation-template) |
| [Communication University of China Ningxia self-study undergraduate thesis](cuc-ningxia-self-study-thesis) | `gb-t-7714-2015-numeric` | [中国传媒大学宁夏高等教育自学考试本科毕业论文写作要求（实施细则附件一）](https://m.zikao365.com/ningxia/news/zh20211130103659.shtml) |
| [Computer Engineering (China), 2026 Submission](computer-engineering-submission) | Zotero 中文样式 | [《计算机工程》编辑部下载中心：2026年7月投稿模板、图形与参考文献规范](https://www.ecice06.com/CN/column/column33.shtml) |
| [Control Theory & Applications submission](control-theory-applications-submission) | Zotero 中文样式 | [《控制理论与应用》投稿模板](https://jcta.alljournals.cn/cta_cn/ch/first_menu.aspx?parent_id=20070717102007001) |
| [Cornell University Graduate Thesis and Dissertation](cornell-graduate-thesis) | `apa` | [Cornell Graduate School: Formatting Requirements](https://gradschool.cornell.edu/academic-progress/degrees-fields/research-degree-requirements/thesis-dissertation/writing-your-thesis-dissertation/formatting-requirements/) |
| [CUFE master’s and doctoral theses](cufe-graduate-thesis) | Zotero 中文样式 | [中央财经大学研究生院学位论文写作及格式规定](https://gs.cufe.edu.cn/info/1063/4053.htm) |
| [CUFE undergraduate thesis](cufe-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-author-date` | [中央财经大学 2026 维护版及随附全校本科格式要求](https://github.com/Tianyu-Tian/CUFE_Undergraduate_Template/tree/04a75052b698bde43d86819ade7294d4a36b6570) |
| [Dalian Maritime University mathematics undergraduate thesis](dlmu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学数学系本科毕业论文 LaTeX 模板和封面](https://github.com/XWEster97/DLMU-Bachelor-Thesis-Template/tree/812900a7452def1fd4b5a0759b52034b078ed50b) |
| [East China Normal University academic thesis](ecnu-academic-dissertation) | `china-national-standard-gb-t-7714-2015-note` | [华东师范大学研究生院学位论文基本格式](https://yjsy.ecnu.edu.cn/10/67/c42087a69735/page.htm) |
| [East China University of Political Science and Law English master’s thesis](ecupl-english-masters-thesis) | `chicago-notes-bibliography` | [华东政法大学研究生学位论文形式要求](https://gs.ecupl.edu.cn/13407/list.htm) |
| [East China University of Science and Technology graduate thesis](ecust-graduate-thesis) | `gb-t-7714-2015-numeric` | [华东理工大学研究生学位论文撰写格式的统一要求](https://gschool.ecust.edu.cn/2016/1207/c12723a58972/page.htm) |
| [East China University of Science and Technology undergraduate thesis](ecust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [华东理工大学本科生毕业论文格式规范及模板](https://jwc.ecust.edu.cn/2023/1128/c3975a163108/page.htm) |
| [ECNU School of Ecological and Environmental Sciences undergraduate thesis](ecnu-ecology-undergraduate-2027) | `china-national-standard-gb-t-7714-2015-numeric` | [生态与环境科学学院2027届本科生毕业论文（设计）工作细则](https://sees.ecnu.edu.cn/14/d1/c41127a791761/page.htm) |
| [Econometrica Research Article](econometrica-submission) | `econometrica` | [Econometric Society Econometrica author support and initial submission template](https://vtex-soft.github.io/texsupport.econometricsociety-ecta/) |
| [Economic Research Journal Submission](economic-research-journal-submission) | Zotero 中文样式 | [《经济研究》稿件体例要求](https://erj.ajcass.com/detail?id=158633&channelId=12815) |
| [Elsevier CAS (double column)](elsevier-cas-dc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier CAS (single column)](elsevier-cas-sc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier elsarticle submission manuscript](elsevier-elsarticle-preprint) | `american-mathematical-society-numeric` | [Elsevier LaTeX instructions and elsarticle author package](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions) |
| [Environmental Science (Huanjing Kexue) Chinese Submission](environmental-science-cn-submission) | `gb-t-7714-2015-numeric` | [《环境科学》征稿简则和图表格式要求](https://hjkx.ijournals.cn/hjkx/ch/common_item.aspx?parent_id=20060622000000001&menu_id=20060622000000001&is_three_menu=0) |
| [ETH Zurich Doctoral Thesis](eth-zurich-doctoral-thesis) | `apa` | [ETH Zurich Doctoral Thesis and Appendices 2–3](https://ethz.ch/students/en/doctorate/doctoral-thesis-examination.html) |
| [Frontiers Letter Word-layout manuscript](frontiers-word-manuscript) | `frontiers` | [Frontiers official Word templates and author guidelines](https://www.frontiersin.org/Design/zip/Frontiers_Word_Templates.zip) |
| [Frontiers standard single-column manuscript](frontiers-manuscript) | `frontiers` | [Frontiers author guidelines and official publication templates](https://www.frontiersin.org/guidelines/author-guidelines) |
| [FSE Research Paper Single-Column Submission](fse-acmsmall-research) | `association-for-computing-machinery` | [ACM FSE 2027 Research Track and official acmsmall submission format](https://conf.researchr.org/track/fse-2027/fse-2027-papers) |
| [Fujian Normal University undergraduate thesis](fjnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学本科毕业论文（设计）工作手册与书写规范](https://jwc.fjnu.edu.cn/4f/92/c9648a413586/page.htm) |
| [Fuzzy Systems and Mathematics Research Submission](fuzzy-systems-mathematics-submission) | Zotero 中文样式 | [编辑部 2026 年 4 月征稿简则和编写格式规范](https://mohu.org/zh/%E5%BE%81%E7%A8%BF%E7%AE%80%E5%88%99) |
| [Guangdong University of Technology undergraduate graduation project and thesis](gdut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广东工业大学本科生毕业设计（论文）格式规范及样张](https://jwc.gdut.edu.cn/__local/7/47/04/DE5863E84842A35904A682C2BBC_FB62B53E_3ADEF2.pdf#page=16) |
| [Guangxi University Graduate Thesis](gxu-graduate-thesis) | `china-national-standard-gb-t-7714-2025-numeric` | [广西大学研究生手册暨导师手册（2026版）](https://yjsc.gxu.edu.cn/info/1054/4936.htm) |
| [Guangxi University Undergraduate Thesis](gxu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [广西大学本科生毕业设计（论文）基本规范要求](https://jwc.gxu.edu.cn/info/1418/3006.htm) |
| [Guangzhou University master’s theses and doctoral dissertations](gzhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://yjsy.gzhu.edu.cn/jjy_files/xw5.pdf) |
| [Guangzhou University undergraduate theses and capstone reports](gzhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://maths.gzhu.edu.cn/info/1197/4281.htm) |
| [Guizhou Light Industry Technical College Graduation Project](gzqy-graduation-design) | `gb-t-7714-2015-numeric` | [贵州轻工职业技术学院毕业设计论文维护版](https://typst.app/universe/package/community-gzqy-thesis/) |
| [Guizhou University undergraduate thesis](gzu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [贵州大学本科生毕业论文（设计）撰写规范](https://aa.gzu.edu.cn/2025/0425/c795a249292/page.htm) |
| [Hainan University Graduate Thesis](hainanu-graduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学研究生学位论文撰写规范（修订）](https://gs.hainanu.edu.cn/__local/0/8B/C8/0541134A995A9BF2E36CF0819B6_5FD8A57D_2507F2.pdf) |
| [Hangzhou Dianzi University graduate thesis](hdu-graduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学研究生学位论文格式要求及2027年学位申请附件](https://grs.hdu.edu.cn/2026/1125/c13270a303193/page.htm) |
| [Hangzhou Dianzi University undergraduate thesis and design at the ITMO Joint Institute](hdu-itmo-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://itmo.hdu.edu.cn/2026/0520/c12472a295625/page.htm) |
| [Hangzhou Dianzi University undergraduate thesis and design in Accounting](hdu-accounting-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://acc.hdu.edu.cn/2025/1027/c12799a286850/page.htm) |
| [Hangzhou Dianzi University undergraduate thesis at the School of Continuing Education](hdu-continuing-education-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://con.hdu.edu.cn/2026/1013/c12585a301404/page.htm) |
| [Harbin Engineering University continuing education undergraduate thesis](hrbeu-continuing-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育学士学位论文撰写规范](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [Harbin Engineering University undergraduate thesis](hrbeu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学本科撰写规范与本科 LaTeX 参考版式](https://github.com/Li-Wenhui/HeuThesis/tree/001958a57847d43d2cf486f33ccc48e72a10ba41) |
| [Harbin Institute of Technology Humanities and Social Sciences doctoral dissertation](hit-doctor-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology Humanities and Social Sciences master’s thesis](hit-master-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology STEM doctoral dissertation](hit-doctor-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology STEM master’s thesis](hit-master-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Medical University master’s theses and doctoral dissertations](hrbmu-graduate-thesis) | Zotero 中文样式 | [哈尔滨医科大学研究生学位论文撰写指南与当期答辩通知](https://yjsy.hrbmu.edu.cn/info/1030/3555.htm) |
| [Hebei University of Technology graduate thesis](hebut-graduate-thesis) | Zotero 中文样式 | [河北工业大学研究生学位论文写作指南](https://yjs.hebut.edu.cn/xwgz/glwj3/xfwj/38471bdf947b4049b1ae3f4f1abf7748.htm) |
| [Hebei University of Technology MPA thesis](hebut-mpa-thesis) | Zotero 中文样式 | [河北工业大学公共管理硕士学位论文写作指南](https://mpa.hebut.edu.cn/tzgg/665a8e53c7f1402f822f3fee576bd8ab.htm) |
| [Hebei University of Technology undergraduate thesis](hebut-undergraduate-thesis) | Zotero 中文样式 | [河北工业大学统招本科毕业设计（论文）写作指南与模板](https://github.com/Kylin233333/HEBUT-Thesis-new/tree/35851787cb82137e442ff6469178adc391d5e8d7) |
| [Hefei University of Technology graduate thesis](hfut-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学研究生学位论文写作规范](https://xwgl.hfut.edu.cn/info/1006/1017.htm) |
| [Hefei University of Technology undergraduate thesis and design](hfut-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学本科毕业设计（论文）工作实施细则](https://maths.hfut.edu.cn/info/1065/4439.htm) |
| [Henan University Mathematics and Statistics undergraduate thesis](henu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学数学与统计学院本科生论文格式规范要求（5.7补充终版）](https://github.com/Icey-One/HENU-Bachelor-LaTeX-Template/blob/main/本科生论文格式规范要求(5.7补充终版).pdf) |
| [Henan University Physics and Electronics undergraduate thesis](henu-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学物理与电子学院学士学位论文撰写规范](https://github.com/davidgao666/HedaBachelorTemplate/blob/master/河南大学物理与电子学院-学士学位论文撰写规范.pdf) |
| [Hereditas (Beijing) Chinese submission](hereditas-beijing-cn-submission) | `elsevier-vancouver` | [《遗传》编辑部论文模板](https://www.chinagene.cn/CN/column/column81.shtml) |
| [HICSS Submission and Proceedings Paper](hicss-proceedings) | `apa` | [HICSS Author Instructions and Initial/Final Format Specifications](https://hicss.hawaii.edu/authors/) |
| [HKU Literary and Cultural Studies MA Dissertation](hku-malcs-dissertation) | `modern-language-association` | [HKU MALCS Guidelines on the Presentation of Dissertations](https://complit.hku.hk/malcs/download/Guidelines%20on%20the%20Presentation%20of%20Dissertation%20Portfolio%20Individual%20Project.pdf) |
| [Hohai University graduate thesis](hhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [河海大学学位论文编写格式规定及最新版学术与专业学位模板](https://hyxy.hhu.edu.cn/2021/0512/c15617a223494/page.htm) |
| [Hohai University undergraduate thesis (science and engineering)](hhu-undergraduate-stem) | Zotero 中文样式 | [河海大学本科毕业设计（论文）基本规范（理工科）及正式附件](https://hyxy.hhu.edu.cn/_upload/article/files/ae/77/2b8ef6ef424089223af47de3c858/2985c7ba-3b82-4045-9dd1-9f8dffbb3ca2.pdf) |
| [Hong Kong Polytechnic University RPg Thesis](polyu-rpg-thesis) | `apa` | [PolyU 2026/27 RPG Handbook – Regulations on Format and Presentation](https://www.polyu.edu.hk/gs/rpghandbook/ref-regulations-format-thesis/) |
| [Huaqiao University undergraduate thesis](hqu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华侨大学普通本科毕业论文工作管理办法与现行封面](https://jwc.hqu.edu.cn/info/1147/32144.htm) |
| [Huazhong Agricultural University Bachelor’s Thesis](hzau-undergraduate-thesis) | Zotero 中文样式 | [华中农业大学学位（毕业）论文撰写规范（自然科学类）、学校本科工作手册](https://bksy.hzau.edu.cn/info/1043/4504.htm) |
| [Hunan Normal University Natural Sciences graduate thesis](hunnu-natural-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [Hunan Normal University Social Sciences graduate thesis](hunnu-social-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [Hunan University professional master’s thesis](hnu-professional-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学研究生学位论文或实践成果撰写规范](https://arch.hnu.edu.cn/info/1339/5544.htm) |
| [Hunan University STEM undergraduate thesis](hnu-stem-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学本科毕业论文大理类撰写规范与样张](https://github.com/XayahSuSuSu/Latex-HNUThesisTemplate/tree/a8ccd793c18f2ecd735bd7741b21603dab044155/specification) |
| [ICALP 2027 Track A Anonymous Submission](icalp-2027-track-a-review) | `ieee` | [ICALP 2027 Track A Submission Guidelines](https://2027.icalp.org/track-a/) |
| [ICLR 2027 Conference Paper](iclr-2027) | `apa` | [ICLR 2027 official author guidelines and conference author kit](https://iclr.cc/Conferences/2027/AuthorGuidelines) |
| [ICML 2027 Conference Paper](icml-2027) | `apa` | [ICML 2027 Author Instructions and official style package](https://icml.cc/Conferences/2027/AuthorInstructions) |
| [IEEE Access two-column manuscript](ieee-access) | `ieee` | [IEEE Access Guide and official Word template](https://ieeeaccess.ieee.org/authors/preparing-your-article/) |
| [IEEE ICASSP Two-Column Manuscript](icassp-spconf-conference) | `ieee` | [IEEE ICASSP 2027 official paper kit](https://cmsworkshops.com/ICASSP2027/TempDev/papers/paper_kit.php) |
| [IEEE VIS 2027 VGTC Conference Short Paper](ieee-vis-vgtc-short) | `association-for-computing-machinery` | [IEEE VIS 2027 Short Papers and VGTC Conference Formatting Guidelines](https://ieeevis.org/year/2027/info/call-participation/shortpapers/) |
| [IEEE/CVF Computer Vision Paper](cvf-conference-paper) | `ieee` | [CVPR 2027 official author kit and guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) |
| [IEEEtran Single-Column Draft Manuscript](ieee-draftclsnofoot) | `ieee` | [IEEEtran official class and author guide](https://www.michaelshell.org/tex/ieeetran/) |
| [IEEEtran Two-Column Conference Manuscript](ieee-conference) | `ieee` | [IEEE Author Center conference templates and IEEEtran conference class](https://conferences.ieeeauthorcenter.ieee.org/write-your-paper/authoring-tools-and-templates/) |
| [IJCAI-27 Conference Manuscript](ijcai-27) | `elsevier-harvard` | [IJCAI 2027 official author kit](https://ijcai.org/authors_kit/) |
| [IJIMAI Research Article](ijimai-research-article-submission) | `ieee` | [IJIMAI official author guidelines and Typst article layout](https://drupal.ijimai.org/journal/author-guidelines) |
| [Imperial College London Research Degree Thesis](imperial-research-degree-thesis) | `apa` | [Imperial College Research Degrees Thesis Submission Checklist](https://www.imperial.ac.uk/media/imperial-college/administration-and-support-services/registry/academic-governance/public/academic-policy/research-degree-examinations/Thesis-Submission-Checklist.pdf) |
| [IOP Publishing journal LaTeX manuscript](iop-journal-latex) | `institute-of-physics-numeric` | [IOP Publishing iopjournal template (publisher-authored Overleaf sample)](https://www.overleaf.com/latex/templates/template-for-iop-publishing-journals/dbftskdgszdz) |
| [JACoW Conference Paper](jacow-proceedings-paper) | `ieee` | [JACoW Author Templates and Style Guides](https://www.jacow.org/Authors/Templates) |
| [Jiangnan University School of Design Undergraduate Thesis](jiangnan-design-school-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江南大学设计学院毕业论文（设计）模板](https://sodcn.jiangnan.edu.cn/info/1020/2327.htm) |
| [Jiangsu University of Science and Technology STEM Undergraduate Thesis](just-stem-undergraduate) | Zotero 中文样式 | [江苏科技大学本科毕业设计（论文）撰写规范（理工类）与维护样稿](https://github.com/huangwb8/ChineseResearchLaTeX/issues/40) |
| [Jiangxi University of Finance and Economics master’s thesis](jxufe-master-thesis) | `folia-morphologia` | [江西财经大学博士、硕士学位论文撰写规范](https://grs.jxufe.edu.cn/news-show-3761.html) |
| [Jinan University graduate thesis](jnu-graduate-thesis) | Zotero 中文样式 | [暨南大学研究生学位论文格式要求及硕博士首页样式](https://gs.jnu.edu.cn/2016/0419/c11870a131006/page.psp) |
| [Jinan University self-study examination undergraduate thesis](jnu-self-exam-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2026年下半年自学考试本科毕业论文格式规范（附件8）](https://jyxy.jnu.edu.cn/2026/0409/c28105a853255/page.htm) |
| [Jinan University undergraduate thesis](jnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2027届本科毕业论文撰写规范及原始模板](https://zhjw.jnu.edu.cn/2026/1102/c7164a865867/page.htm) |
| [Journal of China Coal Society Submission](journal-of-china-coal-society-submission) | `gb-t-7714-2015-numeric` | [《煤炭学报》编辑部投稿须知](https://mtxb.cbpt.cnki.net/EditorB2N/PromptPageInfo.aspx?c=1&t=v) |
| [Journal of Chinese Information Processing Submission](jcip-cn-submission) | Zotero 中文样式 | [中文信息学报正刊投稿模板与2026参考文献规范](https://jcip.cipsc.org.cn/download-center) |
| [Journal of Computer Applications initial PDF submission](joca-cn-pdf-initial-submission) | Zotero 中文样式 | [《计算机应用》正刊 2026 作者投稿模板](https://www.joca.cn/CN/column/column9.shtml) |
| [Journal of Computer Research and Development submission](crad-cn-submission) | Zotero 中文样式 | [《计算机研究与发展》编辑部正刊模板](https://crad.ict.ac.cn/ziliaoxiazai) |
| [Journal of Computer-Aided Design & Computer Graphics manuscript](jcad-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [编辑部论文写作模板与投稿指南](https://www.jcad.cn/news/185) |
| [Journal of Electronics & Information Technology Review Submission](jeit-cn-review-submission) | `gb-t-7714-2015-numeric` | [《电子与信息学报》编辑部投稿指南和投稿细则](https://www.jeit.ac.cn/news/zhinan.htm) |
| [Journal of Henan Normal University (Natural Science Edition) submission](htu-natural-science-journal-submission) | `gb-t-7714-2015-numeric` | [《河南师范大学学报（自然科学版）》投稿需知](https://www.htu.edu.cn/nature/tgxz/list.htm) |
| [Journal of Image and Graphics Manuscript](cjig-cn-submission) | Zotero 中文样式 | [《中国图象图形学报》现行撰稿要求与官方2026体例](https://www.cjig.cn/zh/info/13448/) |
| [Journal of Infrared and Millimeter Waves manuscript](jimw-cn-submission) | Zotero 中文样式 | [《红外与毫米波学报》编辑委员会征稿简则](https://journal.sitp.ac.cn/hwyhmb/hwyhmbcn/site/menu/20090104132528001) |
| [Journal of Management Information Systems Submission](jmis-research-submission) | `journal-of-management-information-systems` | [Journal of Management Information Systems Information for Contributors](https://www.jmis-web.org/info-for-contributors) |
| [Journal of Mathematics (Wuhan University) Chinese submission](whu-journal-of-mathematics-cn-submission) | `gb-t-7714-2015-numeric` | [《数学杂志》投稿须知及中英文模板](https://sxzz.whu.edu.cn/sxzz/ch/common_item.aspx?menu_id=20120428142122001&parent_id=20120428114816001) |
| [Journal of Signal Processing Submission](signal-processing-cn-submission) | Zotero 中文样式 | [《信号处理》投稿指南及论文模板](https://signal.ejournal.org.cn/xiazaizhongxin) |
| [Journal of Software Chinese submission](journal-of-software-cn-submission) | `gb-t-7714-2015-numeric` | [《软件学报》作者指南及排版样例2025年版](https://www.jos.org.cn/jos/site/menu/20210909102616001?id=20210909102616001) |
| [Journal of Statistical Software Article](journal-of-statistical-software-article) | `chicago-author-date-17th-edition` | [Journal of Statistical Software official article template and style guide](https://www.jstatsoft.org/style) |
| [Journal of the Association for Information Systems Manuscript](jais-research-submission) | `apa-6th-edition` | [JAIS initial submission format and author style guide](https://aisel.aisnet.org/jais/format.html) |
| [Journal of the China Society for Scientific and Technical Information Submission](jcst-information-science-cn-submission) | Zotero 中文样式 | [中国科学技术信息研究所《情报学报》投稿要求及论文模板](https://qbxb.istic.ac.cn/Journalx_qbxb/basicinfo/viewHtmlFile.action?id=23) |
| [Journal on Communications](journal-on-communications-cn-submission) | Zotero 中文样式 | [《通信学报》稿件格式要求](https://www.joconline.com.cn/zh/info/15279/) |
| [Kunming University of Science and Technology Criminal Law Centre Undergraduate Thesis](kmust-criminal-law-undergraduate-thesis) | Zotero 中文样式 | [昆明理工大学法学院刑事法中心本科生毕业论文撰写基本规范及附件](https://law.kust.edu.cn/info/1137/2471.htm) |
| [Kunming University of Science and Technology Faculty of Medicine Graduate Thesis](kmust-medicine-graduate-thesis) | Zotero 中文样式 | [昆明理工大学医学部博士硕士通用学位论文版式与 Word 批注摘录（维护者项目）](https://github.com/nasus9527/KUST_Thesis_Latex) |
| [Kunming University of Science and Technology Science and Engineering Graduate Thesis](kmust-science-engineering-graduate-thesis) | Zotero 中文样式 | [昆明理工大学研究生学位论文统一理工模板通知；KUSTThesis 实际理工样张](https://yjs.kust.edu.cn/info/1264/4251.htm) |
| [Kyoto University Graduate School of Biostudies Doctoral Thesis](kyoto-biostudies-doctoral) | `apa` | [Kyoto University Biostudies: Doctoral Degree Applications and Thesis Samples](https://www.lif.kyoto-u.ac.jp/e/student/curriculum/) |
| [Lanzhou University graduate thesis](lzu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [兰州大学研究生院学位论文写作参考规范](https://ge.lzu.edu.cn/xueweishouyu/guizhangzhidu/lunwenguanli/2020/1223/158947.html) |
| [Liaoning University continuing-education undergraduate thesis (Humanities)](lnu-continuing-education-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（文科类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [Liaoning University continuing-education undergraduate thesis (Science and engineering)](lnu-continuing-education-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（理工类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [Liaoning University natural sciences doctoral dissertation](lnu-natural-sciences-doctoral-thesis) | Zotero 中文样式 | [辽宁大学自然科学类博士论文格式要求](https://grs.lnu.edu.cn/info/12194/63798.htm) |
| [Management Science Manuscript](management-science-submission) | `management-science` | [INFORMS Management Science submission guidelines and journal template](https://pubsonline.informs.org/page/mnsc/submission-guidelines) |
| [Management World Submission](management-world-submission) | Zotero 中文样式 | [《管理世界》杂志社投稿格式要求](https://web.archive.org/web/20210411000618/http://mwm.net.cn/web/Format) |
| [Massachusetts Institute of Technology Thesis](mit-institute-thesis) | `apa` | [MIT Libraries Specifications for Thesis Preparation and current institutional examples](https://libraries.mit.edu/distinctive-collections/thesis-specs/) |
| [Monash University Graduate Research Thesis](monash-graduate-research-thesis) | `apa` | [Monash graduate research approved preliminary pages, February 2026](https://www.monash.edu/__data/assets/word_doc/0020/2341424/Template-thesis-preliminary-pages-Feb-2026.docx) |
| [Nanchang University continuing-education undergraduate thesis](ncu-continuing-education-thesis) | `gb-t-7714-2015-numeric` | [继续教育毕业论文书写式样及写作要求](https://sce.ncu.edu.cn/zszx/crjy/tzgg/6015a0e33a7647889fef84e99983fdfc.htm) |
| [Nanchang University graduate thesis](ncu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文写作规范](https://jxmu.ncu.edu.cn/article.jsp?urltype=news.NewsContentUrl&wbnewsid=17391&wbtreeid=1581) |
| [Nanjing Agricultural University graduate thesis (humanities and social sciences)](njau-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（人文社科类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [Nanjing Agricultural University graduate thesis (natural sciences)](njau-natural-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（自然科学类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [Nanjing Forestry University Undergraduate Thesis](njfu-undergraduate-thesis) | Zotero 中文样式 | [南京林业大学本科毕业论文（设计）撰写规范及排版格式](https://jwc.njfu.edu.cn/xzzq/20241118/i323595.html) |
| [Nanjing Normal University Master’s Thesis](njnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学博硕士论文格式及硕士封面原件镜像](https://github.com/markliuchina/NNU_Master_Thesis_SJTUTex/tree/9259d171d91839ebe432ffeea5ec780092ff4022/nnu_thesis_format_ref) |
| [Nanjing Normal University Undergraduate STEM Thesis](njnu-undergraduate-stem-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学本科理工科毕业论文 LaTeX 模板](https://www.overleaf.com/latex/templates/nan-jing-shi-fan-da-xue-ben-ke-bi-ye-lun-wen-mo-ban/pfwjkmbvykdx) |
| [Nanjing Tech University English-language Undergraduate Thesis](njtech-english-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南工校教〔2026〕66号及 2027 届要求，撰写规范二（英文版式）](https://jwc.njtech.edu.cn/info/1160/7049.htm) |
| [Nanjing Tech University Undergraduate Thesis](njtech-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南京工业大学本科毕业设计（论文）撰写规范及官方样式](https://jwc.njtech.edu.cn/info/1048/7076.htm) |
| [Nanjing University of Aeronautics and Astronautics graduate thesis](nuaa-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学研究生学位论文撰写要求和模板](https://cepe.nuaa.edu.cn/2026/1208/c15759a419866/page.htm) |
| [Nanjing University of Aeronautics and Astronautics undergraduate thesis](nuaa-undergraduate-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学本科毕业设计（论文）撰写规范及模板](https://cs.nuaa.edu.cn/2026/0603/c10850a400820/page.htm) |
| [Nanjing University of Information Science and Technology graduate thesis](nuist-graduate-thesis-2026) | `gb-t-7714-2025-numeric` | [南京信息工程大学研究生学位论文撰写规范](https://yjs.nuist.edu.cn/info/1013/4445.htm) |
| [Nanjing University of Posts and Telecommunications humanities and social sciences master’s thesis](njupt-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [Nanjing University of Posts and Telecommunications natural sciences graduate thesis](njupt-natural-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [Nanjing University of Science and Technology graduate thesis](njust-graduate-thesis) | `chinese-gb7714-2005-numeric` | [南京理工大学论文撰写格式](https://gs.njust.edu.cn/57/08/c13822a87816/page.htm) |
| [Nanjing University of Science and Technology undergraduate thesis](njust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [南京理工大学论文撰写格式](https://bysj.njust.edu.cn/NewsDetail.aspx?ConfigurationID=n5IuBXqj3nE%3D&HomePageManagementID=dfVN%2FGIodGo%3D) |
| [Nankai University Computing and Cyber Science undergraduate thesis](nankai-cs-cyber-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学本科生学位论文排版规范（计算机学院、网络空间安全学院）](https://github.com/Tr0py/NKU-thesis-template-2020/files/11620969/2023V2.pdf) |
| [Nankai University general undergraduate thesis (2027)](nankai-undergraduate-2027) | `gb-t-7714-2015-numeric` | [南开大学本科毕业论文（设计）指导手册（2027），化学学院转发](https://chem.nankai.edu.cn/2026/1204/c24081a608302/page.htm) |
| [Nankai University, College of Life Sciences undergraduate thesis](nankai-life-sciences-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学生命科学学院本科毕业论文管理安排及院版编辑/注释模板](https://sky.nankai.edu.cn/2025/0929/c7808a579358/page.htm) |
| [Nantong University Undergraduate Teacher Education Capstone](ntu-teacher-education-undergraduate-design) | Zotero 中文样式 | [南通大学教师教育学院：南通大学师范专业毕业设计格式（本科生用）](https://jsjy.ntu.edu.cn/main.htm) |
| [Nantong University Undergraduate Thesis (School of Chemistry and Chemical Engineering)](ntu-chem-undergraduate-thesis) | Zotero 中文样式 | [南通大学化学化工学院本科毕业设计（论文）官方格式](https://hgxy.ntu.edu.cn/2024/1010/c9282a251080/page.htm) |
| [Nantong University Undergraduate Thesis (Schools of Life Sciences and Mechanical Engineering)](ntu-life-undergraduate-thesis) | Zotero 中文样式 | [南通大学生命科学学院和机械工程学院本科毕业设计（论文）官方格式](https://smkxxy.ntu.edu.cn/2024/0621/c2314a240363/page.htm) |
| [National Medical Journal of China Original Article](national-medical-journal-of-china-submission) | Zotero 中文样式 | [《中华医学杂志》官方作者须知](https://cs.medjournals.cn/cn/zhyxzz/authors/for-authors) |
| [National University of Defense Technology graduate thesis](nudt-graduate-thesis) | `gb-t-7714-2015-numeric` | [国防科技大学研究生论文 LaTeX 排版参考](https://github.com/Ballad1214/nudtpaper/tree/e9e5f22f9252750c61e8c0d949fafb80631a89e0) |
| [Nature Article Initial Submission](nature-article-initial-submission) | `nature` | [Nature initial submission and Article formatting guide](https://www.nature.com/nature/for-authors/initial-submission) |
| [Nature Communications Article Initial Submission](nature-communications-article-initial) | `nature` | [Nature Communications formatting instructions and submission guide](https://www.nature.com/ncomms/submit/how-to-submit) |
| [NDSS Symposium 2027 Conference Manuscript](ndss-conference) | `ieee` | [NDSS Symposium 2027 Call for Papers and conference template](https://www.ndss-symposium.org/ndss2027/submissions/templates/) |
| [Ningbo University Undergraduate Thesis](nbu-undergraduate-thesis) | Zotero 中文样式 | [宁波大学本科论文 LaTeX 模板（马千里整理）](https://github.com/Yuki-zik/nbu-bachelor-thesis-template/tree/e106d2b691d0fabf800884e696dd3ee8eaa83f0e) |
| [Ningxia University graduate thesis](nxu-graduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学研究生学位论文格式规范](https://graduate.nxu.edu.cn/info/1100/8427.htm) |
| [Ningxia University mathematics undergraduate thesis](nxu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学数学统计学院本科生毕业论文撰写规范及封面、附表](https://sxtj.nxu.edu.cn/__local/5/BA/98/432B0990A6E49EB9604268A2098_D4711E8B_60E9C.pdf?e=.pdf) |
| [NJAU College of Engineering undergraduate design](njau-engineering-undergraduate-design) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业设计指导手册](https://coe.njau.edu.cn/__local/1/D6/9B/CAB2EB0EA52EE22C10C67550374_349DD79A_7B645.pdf) |
| [NJAU undergraduate thesis](njau-regular-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业论文撰写规范与自然科学当届通知](https://nx.njau.edu.cn/info/1112/10915.htm) |
| [North China Electric Power University doctoral dissertation](ncepu-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学博士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/d1235822dbde49f095df4e83581c235b.htm) |
| [North China Electric Power University English-language doctoral dissertation for international students](ncepu-international-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学国际学生博士学位论文书写范例](https://studyatncepu.ncepu.edu.cn/docs/2025-07/8d18515b1979495fa05fad470cb3b3a6.pdf) |
| [North China Electric Power University master’s thesis](ncepu-masters-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学硕士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/61ab20431ff443ef989f81215c2d5973.htm) |
| [North China Electric Power University undergraduate thesis](ncepu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华北电力大学本科毕业论文 LaTeX 排版参考](https://github.com/obster-y/NCEPU-thesis/tree/c3a0192c07efbfbe4065885f070b3c4985fa2995) |
| [Northeast Agricultural University continuing education undergraduate thesis](neau-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北农业大学继续教育学院本科毕业论文（设计）撰写规范](https://www-neauce-com-443.webvpn.neau.edu.cn/N-20250711095848.html) |
| [Northeast Forestry University undergraduate thesis](nefu-undergraduate-thesis) | Zotero 中文样式 | [东北林业大学本科生毕业设计（论文）撰写规范](https://civil.nefu.edu.cn/info/2400/2538.htm) |
| [Northeast Normal University graduate thesis (English-language)](nenu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [Northeast Normal University graduate thesis (Humanities and social sciences)](nenu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [Northeast Normal University graduate thesis (Natural sciences)](nenu-natural-sciences-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [Northeast Normal University Humanities and Social Sciences Undergraduate Thesis](nenu-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学文学院：2025本科管理办法及附件5–7、10](https://chinese.nenu.edu.cn/wjxz.htm) |
| [Northeast Normal University Undergraduate Thesis in Natural Sciences](nenu-natural-sciences-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学本科毕业论文撰写格式（附件1）及通用封面、声明](https://chinese.nenu.edu.cn/wjxz.htm) |
| [Northeastern University continuing-education undergraduate thesis](neu-continuing-education-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [东北大学继续教育学院 2026 本科论文写作要求及模板（附件 5）](https://sce.neu.edu.cn/2026/0528/c10628a454865/page.htm) |
| [Northeastern University Shenyang graduate thesis](neu-shenyang-graduate) | `gb-t-7714-2015-numeric` | [东北大学本部研究生论文排版参考](https://github.com/sci-m-wang/NEU-Thesis/tree/f0f7e73152df5e4e43ca666451bec8b9185f35b2) |
| [Northeastern University undergraduate thesis](neu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [东北大学本科毕业论文 LaTeX 版式](https://github.com/liuskywalkerjskd/neu-bachelor-thesis-latex/tree/a2d3266454a8ea10ab034bfb139c0bb7ca175b49) |
| [Northwest A&F University graduate thesis](nwafu-graduate-thesis) | Zotero 中文样式 | [西北农林科技大学研究生学位论文撰写规范指导意见及其格式示例](https://yjshy.nwafu.edu.cn/xwgl/xwsy/xwlwxzgf/8ae4dda6e6be4ac6895f509d84bc68c3.htm) |
| [Northwest A&F University undergraduate thesis and design report](nwafu-undergraduate-thesis) | Zotero 中文样式 | [教务〔2026〕3号：本科毕业论文（设计）撰写规范与编排要求](https://zhxy.nwsuaf.edu.cn/docs/2026-04/aeb209c835db475f86f5b81c60e2deb9.pdf) |
| [Northwest University doctoral dissertation](nwu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西北大学研究生学位论文撰写规范（研字〔2019〕7号）](https://yjs.nwu.edu.cn/info/1078/4512.htm) |
| [Northwest University undergraduate thesis](nwu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西北大学本科毕业论文（设计）写作与印制规范](https://ems.nwu.edu.cn/info/1047/11089.htm) |
| [NUIST continuing-education undergraduate thesis or project](nuist-continuing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [2027届继续教育专升本论文（设计）附录10、11](https://webs.nuist.edu.cn/_s35/2026/1120/c9321a303545/page.psp) |
| [NUIST English Department undergraduate thesis](nuist-english-undergraduate-thesis) | `apa` | [南京信息工程大学英语系本科学位论文写作规范与论文模板](https://cla.nuist.edu.cn/997/list.htm) |
| [NUIST Japanese Department undergraduate thesis](nuist-japanese-undergraduate-thesis) | Zotero 中文样式 | [南京信息工程大学本科生毕业论文（日语专业）排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [NUIST undergraduate thesis or graduation project](nuist-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京信息工程大学本科生毕业论文（设计）撰写排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [Ocean University of China humanities and social sciences graduate thesis](ouc-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [Ocean University of China STEM and medicine graduate thesis](ouc-stem-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [Ocean University of China undergraduate thesis (2027)](ouc-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国海洋大学2027届本科毕业论文（设计）撰写规范及附表](https://jwc.ouc.edu.cn/2026/1023/c6517a540119/page.htm) |
| [Operations Research Transactions Chinese-language Submission](operations-research-transactions-cn-submission) | Zotero 中文样式 | [《运筹学学报（中英文）》官方论文模板](https://www.ort.shu.edu.cn/CN/column/column7.shtml) |
| [OUP Contemporary Large](oup-contemporary-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Modern Large](oup-modern-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Modern Medium](oup-modern-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Modern Small](oup-modern-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Traditional Large](oup-traditional-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Traditional Medium](oup-traditional-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Traditional Small](oup-traditional-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [Oxford Internet Institute DPhil Thesis](oxford-oii-dphil) | `apa` | [Oxford Internet Institute 2026–27 DPhil Handbook, §§7.1 and 7.3](https://www.oii.ox.ac.uk/wp-content/uploads/2026/10/OII-DPhil-Handbook-2026-27-final-v1.0.pdf) |
| [Pattern Recognition and Artificial Intelligence Submission](prai-journal-submission) | Zotero 中文样式 | [《模式识别与人工智能》作者中心《论文模板》及《投稿须知》](https://manu35.magtech.com.cn/JournalX_prai/basicinfo/viewHtmlFile.action?id=23) |
| [Peking Union Medical College graduate thesis](pumc-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京协和医学院研究生学位论文写作规范](https://graduate.pumc.edu.cn/pyb/info/1102/1464.htm) |
| [PLOS ONE single-column manuscript](plos-one-manuscript) | `plos` | [PLOS ONE official initial submission guidance and v3.8 authoring kit](https://journals.plos.org/plosone/s/latex) |
| [Proceedings of the CSEE manuscript](proceedings-csee-cn-submission) | Zotero 中文样式 | [《中国电机工程学报》编辑部正式论文版式与投稿说明](https://epjournal.csee.org.cn/zh/news/526892/) |
| [PVLDB / VLDB Two-Column Submission](pvldb-v20-submission) | `association-for-computing-machinery` | [VLDB 2027 / PVLDB Vol. 20 official formatting guidelines and manuscript template](https://www.vldb.org/2027/formatting-guidelines.html) |
| [Qingdao University Undergraduate Thesis or Design Report](qdu-regular-undergraduate) | Zotero 中文样式 | [青岛大学本科毕业论文（设计）基本规范要求](https://qdzgxy.qdu.edu.cn/info/1237/1667.htm) |
| [Qinghai University Graduate Thesis in Chinese](qhu-graduate-thesis) | Zotero 中文样式 | [青大研院字〔2019〕14号 青海大学研究生学位论文写作规范及封面声明样式](https://mks.qhu.edu.cn/xzzq/9b89e885462a4bc996867351141b0034.htm) |
| [Qinghai University undergraduate thesis](qhu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [青海大学本科生毕业论文（设计）指导手册](https://jwc1.qhu.edu.cn/docs/2025-09/0d469f37bb724173aedd5af52d5513cf.pdf) |
| [Renmin University of China undergraduate thesis](ruc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国人民大学图书馆本科毕业论文官方模板](https://lib.ruc.edu.cn/docs/2026-06/d39e8e6dbd9f485d93a1e193344f78fa.docx) |
| [ROBOT Journal Named and Double-Blind Submission](robot-journal-submission) | Zotero 中文样式 | [中国科学院沈阳自动化所《机器人》投稿指南和官方 Word / LaTeX 下载](https://robot.sia.cn/xiazaizhongxin) |
| [Scientia Agricultura Sinica Chinese Research Submission](scientia-agricultura-sinica-cn-submission) | Zotero 中文样式 | [《中国农业科学》编辑部征稿简则](https://www.chinaagrisci.com/CN/column/column5.shtml) |
| [Scientia Sinica Informationis Chinese Submission](scientia-sinica-informationis-cn-submission) | Zotero 中文样式 | [《中国科学：信息科学》中文版投稿模板与指南](https://scis.scichina.com/) |
| [Scientia Sinica Physica, Mechanica & Astronomica initial submission](scientia-sinica-physics-cn-initial) | Zotero 中文样式 | [《中国科学：物理学 力学 天文学》中文初投稿须知及模板](https://www.scicloudcenter.com/SSPMA/fileNotLogin/download) |
| [Scientia Sinica Technologica Chinese Submission](scientia-sinica-technologica-cn-submission) | Zotero 中文样式 | [《中国科学：技术科学》编辑部论文模板](https://www.scicloudcenter.com/SST/fileNotLogin/download) |
| [Scientia Sinica Vitae Chinese Research Submission](scientia-sinica-vitae-cn-submission) | Zotero 中文样式 | [《中国科学：生命科学》中文官方稿件准备与投稿须知](https://www.scicloudcenter.com/SSV/fileNotLogin/instructions) |
| [SCUT School of Design undergraduate design thesis](scut-undergraduate-design-2026) | Zotero 中文样式 | [华南理工大学设计学院2026届创作规范、撰写规范及格式范例](https://www2.scut.edu.cn/design/2025/1125/c38633a611298/page.htm) |
| [SDUST master’s thesis in engineering](sdust-engineering-masters-thesis) | `gb-t-7714-2015-numeric` | [山东科技大学研究生学位论文撰写规定](https://yjsy.sdust.edu.cn/info/1128/2717.htm) |
| [Seoul National University Graduate Thesis and Dissertation](snu-graduate-thesis) | `apa` | [Seoul National University Library: Official Thesis Format and Submission](https://lib.snu.ac.kr/using/thesis/submission/s-guide/) |
| [Shaanxi Normal University academic master’s thesis](snnu-academic-masters-thesis) | `gb-t-7714-2015-numeric` | [陕西师范大学博士、硕士学位论文规范（2023年修订）](https://newyjs.snnu.edu.cn/info/1030/6410.htm) |
| [Shaanxi Normal University School of History and Civilization undergraduate thesis](snnu-history-undergraduate-thesis) | Zotero 中文样式 | [历史文化学院本科毕业论文（设计）写作规范及引文规定](https://his.snnu.edu.cn/info/1052/325701.htm) |
| [Shandong Normal University Undergraduate Thesis](sdnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学本科生学位论文基本格式要求及维护版1.1完整样](https://github.com/RuYunW/SDNU-LaTeX-bachelor-2021) |
| [Shandong University of Science and Technology law and public administration master’s thesis](sdust-wenfa-master-thesis) | `gb-t-7714-2015-note` | [山东科技大学文法学院硕士学位论文排版打印格式规范](https://wenfa.sdust.edu.cn/info/1087/2934.htm) |
| [Shandong University of Science and Technology Undergraduate Thesis](sdust-regular-undergraduate) | Zotero 中文样式 | [山东科技大学2026届本科毕业设计（论文）工作通知及附件7规范格式](https://jwc.sdust.edu.cn/info/1012/4395.htm) |
| [Shanghai International Studies University English Language and Literature graduate thesis](shisu-english-literature-graduate-thesis) | `apa` | [英语语言文学研究生学位论文格式规范](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/43473032-3cb2-43b9-9bf5-65d50d8519bd.pdf) |
| [Shanghai International Studies University graduate thesis](shisu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [上海外国语大学研究生学位论文格式基本要求](https://graduate.shisu.edu.cn/3a/19/c8885a14873/page.htm) |
| [Shanghai International Studies University undergraduate thesis](shisu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [上海外国语大学本科生毕业论文（设计）撰写规范](https://newoaa.shisu.edu.cn/3c/d4/c6354a212180/page.htm) |
| [Shanghai Normal University graduate thesis](shnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学研究生学位论文撰写规范](https://yjsc.shnu.edu.cn/67/21/c17213a747297/page.psp) |
| [Shanghai Normal University undergraduate science and engineering thesis](shnu-science-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学本科毕业论文（设计）撰写与装订要求及理工科参考样式](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [Shanghai University of Finance and Economics Graduate Thesis](sufe-graduate-thesis) | Zotero 中文样式 | [上海财经大学研究生学位论文写作规范](https://gs.sufe.edu.cn/Home/Detail/5559) |
| [Shanghai University of Finance and Economics SCAI Master’s Thesis](sufe-scai-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学计算机与人工智能学院学位论文模板](https://scai.sufe.edu.cn/ca/24/c19196a248356/page.htm) |
| [Shanghai University of Finance and Economics Undergraduate Thesis](sufe-undergraduate-thesis) | Zotero 中文样式 | [上海财经大学教务处毕业论文规定及材料](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [ShanghaiTech University graduate thesis](shanghaitech-graduate-thesis) | `gb-t-7714-2015-author-date` | [上海科技大学论文撰写要求及封面](https://github.com/lirundong/shtthesis/tree/8b8218740552633825364cc0fb4b2f93871fe6ad) |
| [ShanghaiTech University undergraduate thesis](shanghaitech-undergraduate-thesis) | Zotero 中文样式 | [上海科技大学论文撰写要求及封面](https://faculty.sist.shanghaitech.edu.cn/office/Academics/Undergraduate/Course/Undergraduate_final_project.htm) |
| [Shantou University undergraduate thesis and project](stu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [汕头大学本科毕业论文（设计）工作管理办法及本科撰写版式](https://jwc.stu.edu.cn/info/1393/3997.htm) |
| [Shanxi University continuing education undergraduate thesis](sxu-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学高等学历继续教育毕业论文写作要求与模板](https://jxjyxy.sxu.edu.cn/xljy/xljytzgg/9cd6ee0e66644d34b03ff3851e6ccc47.htm) |
| [Shanxi University graduate thesis in English](sxu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及英文版参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [Shanxi University humanities and social sciences graduate thesis](sxu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及人文社科类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [Shanxi University regular undergraduate thesis and design report](sxu-regular-undergraduate-thesis) | Zotero 中文样式 | [山西大学本科毕业论文（设计）打印与装订格式（参考）](https://jwc.sxu.edu.cn/sjjx/sxsx/8d559ab053f44007a326526909772f29.htm) |
| [Shanxi University self-study undergraduate English thesis](sxu-self-study-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [山西大学高等教育自学考试英语专业论文格式要求](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [Shanxi University self-study undergraduate thesis](sxu-self-study-undergraduate-thesis) | `gb-t-7714-2015-note` | [山西大学高等教育自学考试毕业论文撰写规范及模板](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [Shanxi University STEM graduate thesis](sxu-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及理工农医类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [Shihezi University graduate thesis](shzu-graduate-thesis) | Zotero 中文样式 | [石河子大学学位论文格式要求与写作规范](https://yjsh.shzu.edu.cn/2021/0315/c9076a154304/page.htm) |
| [Shihezi University Water Conservancy and Civil Engineering undergraduate thesis](shzu-water-civil-undergraduate-thesis) | Zotero 中文样式 | [石河子大学本科毕业论文（设计）格式、书写规范](https://sjxy.shzu.edu.cn/2024/0428/c6912a201855/page.htm) |
| [SHUTCM continuing education Chinese pharmacy thesis](shutcm-continuing-education-pharmacy-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学中药学专业论文规范](https://jxjy.shutcm.edu.cn/2925/list.htm) |
| [SHUTCM continuing education nursing thesis](shutcm-continuing-education-nursing-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学护理学专业论文规范](https://jxjy.shutcm.edu.cn/_t166/2026/1110/c2912a177389/page.psp) |
| [SIAM Standard Journal Submission](siam-standard-journal-submission) | `association-for-computing-machinery` | [SIAM Standard Journal Macros and Article Sample](https://epubs.siam.org/journal-authors) |
| [Soochow University humanities graduate thesis](suda-humanities-graduate-thesis-2026) | Zotero 中文样式 | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [Soochow University STEM graduate thesis](suda-stem-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [Soochow University undergraduate thesis](suda-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [苏州大学本科毕业设计（论文）工作办法、装订及打印格式](https://ssis.suda.edu.cn/_upload/article/files/9c/fe/39e8a21c4d8cb8f549fba938f226/1036d39f-3840-40be-8871-5e50e7fc8550.pdf#page=19) |
| [South China Agricultural University Doctoral Thesis](scau-doctoral-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [South China Agricultural University Master Thesis](scau-master-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [South China Agricultural University Undergraduate Thesis or Design Project](scau-undergraduate-thesis) | Zotero 中文样式 | [华南农办〔2024〕56号及2027届通知附件3](https://dongke.scau.edu.cn/2026/1116/c711a451608/page.htm) |
| [South China Normal University Computing Academic Thesis](scnu-computing-academic-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0812 计算机科学与技术规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666256542032.zip) |
| [South China Normal University Electronic Information Professional Master’s Thesis](scnu-electronic-information-professional-masters) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0854 电子信息规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666077974369.zip) |
| [South China Normal University Undergraduate Thesis](scnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学本科毕业论文（设计）撰写基本规范](https://statics.scnu.edu.cn/pics/life/2025/0321/1742528095935821.pdf) |
| [South China University of Technology academic doctoral thesis](scut-academic-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology academic master thesis](scut-academic-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology professional doctoral thesis](scut-professional-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology professional master thesis](scut-professional-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [Southeast University Undergraduate Thesis or Graduation Design](seu-undergraduate-2025) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学本科毕业设计（论文）参考模板（2025年3月修订）](https://jwc.seu.edu.cn/2025/0320/c21686a522328/page.htm) |
| [Southern Medical University graduate thesis](smu-graduate-thesis) | `gb-t-7714-2015-numeric` | [南方医科大学研究生学位论文格式规定](https://portal.smu.edu.cn/yxy/info/1036/12812.htm) |
| [Southern Medical University self-study undergraduate thesis](smu-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南方医科大学高等教育自学考试毕业论文（设计）撰写规范](https://portal.smu.edu.cn/__local/E/AB/F2/2E517FADD05688E5A5974C24498_85AEA240_3BA06.pdf) |
| [Southwest Jiaotong University undergraduate thesis](swjtu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西南交通大学本科毕业设计（论文）撰写规范](https://bksy.swjtu.edu.cn/__local/2/58/B5/CF2BFE2EED9D4513844A2434A46_C8752CBA_17400.doc?e=.doc) |
| [Southwest Petroleum University master’s theses](swpu-masters-thesis) | `gb-t-7714-2015-numeric` | [西南石油大学论文写作规范](https://www.swpu.edu.cn/gs/info/1084/6910.htm) |
| [Southwest Petroleum University undergraduate theses and graduation designs](swpu-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [西南石油大学论文写作规范](https://www.swpu.edu.cn/dean/info/3180/12371.htm) |
| [Southwest University academic graduate thesis](swu-academic-graduate-thesis) | Zotero 中文样式 | [西南大学博士、学术学位硕士学位论文规范](https://gjxy.swu.edu.cn/wd/xinandaxueboshishuoshixueweilunwenguifan-202407.doc) |
| [Southwest University professional master’s research thesis](swu-professional-masters-research-thesis) | Zotero 中文样式 | [西南大学专业学位硕士论文规范与评价标准](https://gjxy.swu.edu.cn/xinandaxuezhuanyexueweishuoshilunwenguifanyupingjiabiaozhun-202407.doc) |
| [Southwest University undergraduate thesis](swu-standard-undergraduate-thesis) | Zotero 中文样式 | [西南大学本科生院毕业论文规范与2026年检测公告](https://ugs.swu.edu.cn/info/1012/4309.htm) |
| [Southwestern University of Finance and Economics academic master's thesis](swufe-academic-master-thesis) | `gb-t-7714-2015-note` | [西南财经大学关于研究生学位论文形式与格式的基本要求及附件](https://kj.swufe.edu.cn/__local/E/A6/D9/6DE37478D766DA06C84CBFFC9E7_6B682A2E_82BE6.pdf#page=16) |
| [Southwestern University of Finance and Economics undergraduate thesis and project](swufe-undergraduate-thesis) | Zotero 中文样式 | [西南财经大学本科生毕业论文（设计）撰写与印制规范（附件3）](https://jinrong.swufe.edu.cn/info/1097/33787.htm) |
| [Springer Nature sn-jnl (double column)](springer-nature-sn-jnl-double) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Springer Nature sn-jnl (single column)](springer-nature-sn-jnl-single) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Statistical Research Submission](statistical-research-cn-submission) | `gb-t-7714-2015-author-date` | [《统计研究》投稿须知与基本版式](https://tjyj.cbpt.cnki.net/portal) |
| [Sun Yat-sen University graduate thesis (August 2024 common format)](sysu-graduate-2024) | Zotero 中文样式 | [中山大学研究生学位论文格式要求（2024年8月修订），2026年9月通知附件7](https://zssom.sysu.edu.cn/article/12170) |
| [Sun Yat-sen University MPA thesis](sysu-mpa) | `apa-6th-edition` | [中山大学 MPA 学位论文格式规范（2023年12月修订）；2026年通知附件3](https://mpa.sysu.edu.cn/article/807) |
| [Sun Yat-sen University undergraduate thesis](sysu-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中山大学本科毕业论文（设计）写作与印制规范（2027 届通知附件）](https://seit.sysu.edu.cn/article/3111) |
| [Sun Yat-sen University Zhongshan School of Medicine doctoral thesis](sysu-medicine-doctor) | Zotero 中文样式 | [中山医学院 2026 年 9 月论文审核通知，附件7、8](https://zssom.sysu.edu.cn/article/12170) |
| [SUSTech English-language undergraduate thesis](sustech-undergraduate-english) | `china-national-standard-gb-t-7714-2015-numeric` | [南方科技大学本科生毕业设计（论文）撰写规范与英文封面](https://sustech.edu.cn/zh/investigate-and-treat.html#graduation-project) |
| [Taiyuan University of Technology Undergraduate Thesis](tyut-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [太原理工大学毕业设计（论文）撰写规范](https://math.tyut.edu.cn/info/1085/3476.htm) |
| [Taylor & Francis Interact largeformat single-column manuscript](tandf-interact-large) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [Taylor & Francis Interact standard single-column manuscript](tandf-interact-standard) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [The Journal of Finance Submission](journal-of-finance-submission) | `journal-of-finance` | [The Journal of Finance submission rules and style](https://afajof.org/wp-content/uploads/JF_Submission_Guidelines.pdf) |
| [Tianjin Medical University Graduate Thesis](tmu-graduate-thesis) | Zotero 中文样式 | [天津医科大学研究生院答辩与学位申请相关材料及硕博学位论文模板](https://gs.tmu.edu.cn/2023/0224/c3124a63881/page.htm) |
| [Tianjin University of Science and Technology Undergraduate Thesis](tust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [天津科技大学普通本科生毕业设计（论文）撰写规范](https://zdh.tust.edu.cn/docs/2024-05/2a769a7ed5594227a6b24ffa97e3a7a6.pdf) |
| [Tibet University master's and doctoral thesis](xzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [西藏大学硕博论文 LaTeX 模板](https://gitee.com/ylxdxx/ZD-SS-template) |
| [TMLR Journal Manuscript](tmlr) | `apa` | [Transactions on Machine Learning Research Author Guide](https://www.jmlr.org/tmlr/author-guide.html) |
| [TU Delft Doctoral Dissertation](tudelft-doctoral-dissertation) | `apa` | [TU Delft Graduate School: Doctoral Regulations and January 2026 Title Page Manuals](https://www.tudelft.nl/en/ae/research/ae-graduate-school/forms-regulations-documents) |
| [UAI 2027 Conference Manuscript](uai-conference-2027) | `apa` | [UAI 2027 official submission instructions](https://www.auai.org/uai2027/submission_instructions) |
| [University College London Doctoral Thesis](ucl-doctoral-thesis) | `apa` | [UCL Doctoral School: Thesis preparation, submission and publishing](https://www.ucl.ac.uk/study/doctoral-school/regulations/essential-procedures-and-policies/thesis-preparation-submission-and-publishing) |
| [University of British Columbia Okanagan Graduate Thesis](ubc-okanagan-graduate-thesis) | `harvard-cite-them-right` | [UBC Okanagan College of Graduate Studies, Thesis Preparation and Committee Recommendation Form](https://gradstudies.ok.ubc.ca/academics/thesis-and-dissertation/preparation/) |
| [University of British Columbia Vancouver Graduate Thesis](ubc-vancouver-graduate-thesis) | `apa` | [UBC Vancouver current Graduate and Postdoctoral Studies formatting; Sample Thesis V4, 27 March 2026](https://www.grad.ubc.ca/current-students/dissertation-thesis-preparation/formatting-requirements) |
| [University of California, Berkeley Doctoral Dissertation](berkeley-doctoral-dissertation) | `apa` | [Berkeley Graduate Division Dissertation Writing and Filing, official standard, DE and joint examples](https://grad.berkeley.edu/academics/degree-progress/dissertation/) |
| [University of Cambridge Research Degree Thesis (Electronic)](cambridge-pgr-thesis) | `apa` | [Cambridge Students Research Degree Thesis Submission Checklist, March 2026](https://www.cambridgestudents.cam.ac.uk/files/pgr_thesis_submission_checklist.pdf) |
| [University of Edinburgh Postgraduate Research Thesis](edinburgh-pgr-thesis) | `apa` | [University of Edinburgh Postgraduate Research Thesis Guidance, effective 1 August 2026](https://registryservices.ed.ac.uk/sites/default/files/2026-08/Postgraduate%20Research%20Thesis%20Guidance.pdf) |
| [University of Illinois Urbana-Champaign Graduate Thesis](illinois-graduate-thesis) | `apa` | [Graduate College: Thesis Format Requirements](https://grad.illinois.edu/academics/thesis-dissertation/format-requirements) |
| [University of International Business and Economics Graduate Thesis](uibe-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学研究生学位论文写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/36d2c42e7c0b43d4b137ddcce50fb47c.htm) |
| [University of International Business and Economics Undergraduate Thesis](uibe-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学本科毕业论文（设计）写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/c41a7d0cc7964a1c9416a67598a4d653.htm) |
| [University of Jinan adult higher education undergraduate thesis](ujn-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [济南大学成人高等教育本科生毕业论文（设计）撰写规范](https://sce.ujn.edu.cn/info/1014/1293.htm) |
| [University of Macau Doctoral Thesis (English)](um-doctoral-thesis-en) | `apa` | [UM Graduate School Doctoral Thesis Format r02](https://grs.um.edu.mo/wp-content/uploads/Guidelines-Governing-the-Format-of-PhD-Theses-Final.pdf) |
| [University of Manchester PGR Research Thesis](manchester-pgr-thesis) | `apa` | [University of Manchester Presentation of Theses Policy, March 2026 §§6–9](https://documents.manchester.ac.uk/display.aspx?DocID=7420) |
| [University of Melbourne Graduate Research Thesis](unimelb-research-thesis) | `apa` | [Preparation of Graduate Research Theses Process](https://gradresearch.unimelb.edu.au/processes/preparation-of-graduate-research-theses) |
| [University of Michigan Rackham Doctoral Dissertation](michigan-rackham-dissertation) | `apa` | [Rackham Graduate School: Doctoral Dissertation Formatting Guidelines](https://rackham.umich.edu/navigating-your-degree/formatting-guidelines/) |
| [University of Queensland HDR Thesis](uq-hdr-thesis) | `apa` | [UQ Thesis Preliminary Pages and current format rules](https://my.uq.edu.au/node/1707/5) |
| [University of Science and Technology of China undergraduate thesis](ustc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学技术大学本科毕业论文（设计）](https://www.teach.ustc.edu.cn/?attachment_id=13867) |
| [University of Shanghai for Science and Technology undergraduate thesis](usst-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学本科毕业论文（设计）撰写规范及样本](https://chxy.usst.edu.cn/2026/0312/c17378a357249/page.htm) |
| [University of Sydney Higher Degree by Research Thesis (Examination)](sydney-hdr-thesis-exam) | `apa` | [University of Sydney – Preparing your thesis](https://www.sydney.edu.au/research/graduate-research/current-students/thesis-and-examination/preparing-your-thesis.html) |
| [University of Toronto SGS Graduate Thesis](utoronto-sgs-thesis) | `apa` | [University of Toronto SGS Producing Your Thesis and official Word template](https://www.sgs.utoronto.ca/current-students/program-completion/producing-your-thesis/) |
| [UNSW Sydney Higher Degree Research Thesis](unsw-hdr-thesis) | `apa` | [UNSW Thesis Format Guide – 3 August 2026](https://www.unsw.edu.au/content/dam/pdfs/research/higher-degree-research/thesis-format-guide.pdf) |
| [USTB master’s and doctoral theses](ustb-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京科技大学研究生院学位论文模板与撰写规范](https://gs.ustb.edu.cn/index.php/cms/item-view-id-3319.shtml) |
| [USTB undergraduate thesis](ustb-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京科技大学教务处当届毕业设计（论文）工作通知](https://jwc.ustb.edu.cn/tztg/dc78f7df29194c67b9c96e6b82562a2b.htm) |
| [UTokyo Komaba GPEAK Doctoral Dissertation](utokyo-komaba-gpeak-doctoral) | `apa` | [UTokyo Komaba GPEAK 2026A Dissertation Guidelines and First Page](https://www.c.u-tokyo.ac.jp/eng_site/graduate/thesis/doctor/) |
| [Wenzhou Medical University graduate thesis](wmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [温州医科大学研究生学位论文编排及打印格式要求](https://yjsy.wmu.edu.cn/info/3731/162844.htm) |
| [Westlake University doctoral dissertation](westlake-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西湖大学学位论文 LaTeX 模板 WestlakeThesis](https://ctan.org/pkg/westlakethesis) |
| [Wiley PDF Design single-column manuscript](wiley-pdf-design-single) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wiley PDF Design two-column manuscript](wiley-pdf-design-double) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wuhan University of Technology graduate thesis](whut-graduate-thesis) | `gb-t-7714-2015-numeric` | [武汉理工大学学位论文（印刷）参考格式](https://github.com/lxidea/WHUT-dissertation-latex/tree/4b14674498c91d16f9b7d26ccf387dc0c39cf9b0/official-format) |
| [Wuhan University of Technology undergraduate thesis](whut-bachelor-thesis) | Zotero 中文样式 | [武汉理工大学本科生毕业设计（论文）撰写规范](https://stle.whut.edu.cn/bks/jxwj/202412/P020241231655117071212.pdf#page=41) |
| [XAUAT Natural Sciences Graduate Thesis](xauat-natural-science-graduate-thesis) | Zotero 中文样式 | [西建大研〔2023〕7号研究生学位论文撰写标准及模板](https://gs.xauat.edu.cn/info/1023/3637.htm) |
| [Xiangtan University Business School undergraduate thesis](xtu-business-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湘潭大学商学院 2027 届本科毕业论文正文模板及撰写要求（附件4）](https://business.xtu.edu.cn/index.jsp?ac=view&cd=news&id=202609300001) |
| [Xidian University Chinese academic master’s and doctoral thesis](xidian-academic-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5087.htm) |
| [Xidian University Chinese professional master's thesis](xidian-professional-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5086.htm) |
| [Xinjiang University science and engineering academic master’s thesis](xju-science-academic-master-thesis) | Zotero 中文样式 | [新疆大学研究生学位论文写作指南](https://gcsxy.xju.edu.cn/info/1025/1026.htm) |
| [Xinjiang University undergraduate thesis or design](xju-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [新疆大学本科毕业论文规范及格式](https://dkxy.xju.edu.cn/info/1490/3569.htm) |
| [Yanbian University adult undergraduate thesis](ybu-adult-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [延边大学继续教育学院毕业论文（设计）撰写规范](https://chengjiao.ybu.edu.cn/html/2025/tzgg_0928/493.html) |
| [Yangzhou University graduate thesis](yzu-graduate-thesis) | Zotero 中文样式 | [扬州大学研究生学位论文格式规范（修订）及附录](https://mpa.yzu.edu.cn/uploadfile/2026102110005046900.pdf) |
| [Yangzhou University undergraduate thesis](yzu-undergraduate-thesis) | Zotero 中文样式 | [扬州大学本科生毕业设计（论文）工作条例·附件一](https://jwc.yzu.edu.cn/__local/4/08/A3/F5173A6F19FF955F737B3200438_4E76D327_2F000.doc) |
| [Yanshan University graduate thesis](ysu-graduate-thesis) | `gb-t-7714-2015-numeric` | [燕山大学研究生学位论文撰写规范](https://gs.ysu.edu.cn/__local/2/15/24/08012D3A912D9F0F9876ACC4F9C_58B3EE2B_147F39.pdf) |
| [Yunnan University graduate thesis](ynu-graduate-thesis) | Zotero 中文样式 | [云南大学研究生学位论文写作规范及原始范本](https://office.ynu.edu.cn/info/1080/1701.htm) |
| [Yunnan University undergraduate thesis](ynu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [云南大学本科毕业论文（设计）当期通知及写作规范](https://www.jwc.ynu.edu.cn/info/1009/4398.htm) |
| [Zhejiang Gongshang University 2027 undergraduate thesis](zjgsu-undergraduate-2027) | Zotero 中文样式 | [浙江工商大学教务处 2027 届本科毕业论文（设计）通知及正文模板](https://jww.zjgsu.edu.cn/2026/1012/c1331a232672/page.htm) |
| [Zhejiang Gongshang University Graduate Thesis](zjgsu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生院：《浙江工商大学研究生学位论文格式规范》及当期封面、声明](https://yjs.zjgsu.edu.cn/2019/1127/c3843a151616/page.htm) |
| [Zhejiang Normal University undergraduate thesis (Chinese)](zjnu-undergraduate-thesis-zh) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（中文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [Zhejiang Normal University undergraduate thesis (English)](zjnu-undergraduate-thesis-en) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（英文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [Zhejiang University of Technology School of Computer Science graduate thesis](zjut-cs-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文格式规范与范例](https://cs.zjut.edu.cn/jsp/news.jsp?neId=8501) |
| [Zhejiang University of Technology School of Physics undergraduate thesis](zjut-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [毕业论文撰写规范和参考格式](https://wlxy.zjut.edu.cn/index.php/Index/file_news_read?id=9414&pid=4&mid=92) |
| [Zhengzhou University materials science undergraduate thesis](zzu-materials-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [郑州大学本科生毕业论文（设计）工作要求](https://www5.zzu.edu.cn/jwc/info/1125/5488.htm) |
| [Zhuangshi Submission](zhuangshi-design-journal-submission) | `gb-t-7714-2025-note` | [《装饰》杂志社投稿须知](https://www.izhsh.com.cn/about/tougaoxuzhi) |
| [ZUEL academic master’s thesis in law and humanities](zuel-law-academic-master-thesis) | Zotero 中文样式 | [中南大学位字〔2017〕18 号 研究生学位论文撰写规范](https://csxy.zuel.edu.cn/_upload/article/files/10/29/f2c2e6954752a3d455f5e8f97e82/8af10034-291c-4944-a251-78407906068e.pdf) |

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
