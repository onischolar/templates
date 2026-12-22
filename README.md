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

1008 journal, conference and thesis templates. Add any of them with the steps above.

| Template | Default citation style | Based on |
|---|---|---|
| [A0 Portrait Research Poster](academic-poster-a0-portrait) | `apa` | [University of York: Posters with a Powerful Point — Preparation](https://subjectguides.york.ac.uk/posters/preparation) |
| [AAAI-27 Conference Manuscript](aaai-27) | `apa` | [AAAI-27 official author kit and submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) |
| [Accounting Research Submission](accounting-research-cn-submission) | Zotero 中文样式 | [中国会计学会《会计研究》投稿须知](https://www.asc.net.cn/AccountingResearch/MagazineProfile.aspx?type=tgzn) |
| [ACL ARR conference paper](acl-arr-conference-paper) | `association-for-computational-linguistics` | [ACL Rolling Review author instructions and official ACL author kit](https://aclrollingreview.org/authors) |
| [ACM CHI Single-Column Review Manuscript](acm-chi-manuscript) | `association-for-computing-machinery` | [ACM CHI 2027 Publication Formats](https://chi2027.acm.org/chi-publication-formats/) |
| [ACM SIGCONF Two-Column Conference Submission](acm-sigconf-submission) | `acm-sig-proceedings-long-author-list` | [ACM proceedings template and KDD 2027 research-track format](https://kdd2027.kdd.org/research-track-call-for-papers/) |
| [ACM SIGPLAN Two-Column Systems Conference Submission](acm-sigplan-systems-submission) | `association-for-computing-machinery` | [SOSP official SIGPLAN 10pt format and EuroSys submission requirements](https://www.sigops.org/s/conferences/sosp/2026/cfp.html) |
| [ACS general LaTeX-layout manuscript](acs-manuscript) | `american-chemical-society` | [ACS Publications and Joseph Wright official LaTeX submission template](https://www.overleaf.com/latex/templates/latex-template-for-american-chemical-society-acs-journal-submissions/nzngbcrcptmm) |
| [Acta Acustica Chinese Submission](acta-acustica-cn-submission) | Zotero 中文样式 | [《声学学报》编辑部投稿指南和下载中心论文模板](https://www.jac.ac.cn/tougaozhinan) |
| [Acta Aeronautica et Astronautica Sinica Chinese Submission](acta-aeronautica-et-astronautica-sinica-cn-submission) | Zotero 中文样式 | [《航空学报》官方投稿须知与2026年10月论文模板](https://hkxb.buaa.edu.cn/CN/column/column86.shtml) |
| [Acta Agronomica Sinica Submission](acta-agronomica-sinica-submission) | `gb-t-7714-2015-numeric` | [《作物学报》编辑部投稿指南](https://zwxb.chinacrops.org/CN/column/column7.shtml) |
| [Acta Automatica Sinica Chinese submission](acta-automatica-sinica-cn-submission) | `ieee` | [《自动化学报》投稿须知及投稿排版建议](https://www.aas.net.cn/news/lunwenmoban.htm) |
| [Acta Chimica Sinica A4 Research Submission](acta-chimica-sinica-submission) | `american-chemical-society` | [《化学学报》编辑部作者指南 §3](https://sioc-journal.cn/Jwk_hxxb/CN/column/column58.shtml) |
| [Acta Ecologica Sinica Chinese-language Submission](acta-ecologica-sinica-cn-submission) | Zotero 中文样式 | [《生态学报》官方投稿规范与随附论文模板](https://www.ecologica.cn/stxb/site/menu/20080722101552001) |
| [Acta Electronica Sinica Accepted Revision](aes-accepted-revision) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》录用稿件修改模板（2026-06-24）](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [Acta Electronica Sinica Manuscript for Double-blind Review](aes-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》官网投稿模板下载](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [Acta Geographica Sinica Chinese-language Submission](acta-geographica-sinica-cn-submission) | Zotero 中文样式 | [《地理学报》官网模板文章与投稿须知](https://www.geog.com.cn/CN/column/column2270.shtml) |
| [Acta Geologica Sinica Chinese Submission](acta-geologica-sinica-cn-submission) | Zotero 中文样式 | [《地质学报》编辑部投稿指南](https://www.geojournals.cn/dzxb/ch/first_menu.aspx?parent_id=2008061202354001) |
| [Acta Horticulturae Sinica PDF submission](acta-horticulturae-sinica-cn-pdf-submission) | Zotero 中文样式 | [《园艺学报》官方论文模板与投稿指南](https://www.ahs.ac.cn/CN/column/column184.shtml) |
| [Acta Mathematica Sinica Chinese Submission](acta-mathematica-sinica-cn-submission) | `elsevier-with-titles-alphabetical` | [《数学学报》中文版编辑部投稿指南](https://actamath.cjoe.ac.cn/Jwk_sxxb_cn/CN/column/column14.shtml) |
| [Acta Meteorologica Sinica Chinese Submission](acta-meteorologica-sinica-cn-submission) | Zotero 中文样式 | [中国气象学会期刊《气象学报》官方征稿简则](https://pubs.cstam.org.cn/data/article/qxxb/preview/pdf/1-6-4-2-1-3-3-1-5-4-zgjz.pdf) |
| [Acta Optica Sinica (Print) Research Submission](acta-optica-sinica-print-research-submission) | Zotero 中文样式 | [《光学学报》纸刊投稿模板下载](https://www.opticsjournal.net/j/gxxb/news/pt120618000033lhnkq.html) |
| [Acta Petrolei Sinica Chinese Submission](acta-petrolei-sinica-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《石油学报》编辑部现行投稿须知](https://www.syxb-cps.com.cn/CN/column/item9.shtml) |
| [Acta Physica Sinica Submission](acta-physica-sinica-cn-submission) | Zotero 中文样式 | [《物理学报》官方 Word 写作模板](https://editorial.iphy.ac.cn/journalx_aps/basicinfo/viewHtmlFile.action?id=23) |
| [Acta Physico-Chimica Sinica Submission](acta-physico-chimica-sinica-double-blind-submission) | `american-chemical-society` | [《物理化学学报》编辑部征稿简则](https://www.whxb.pku.edu.cn/journalx_wlhx/basicinfo/viewHtmlFile.action?id=8) |
| [Acta Polymerica Sinica Research Submission](acta-polymerica-sinica-research-submission) | Zotero 中文样式 | [《高分子学报》征稿简则及摘要优化调整公告](https://www.gfzxb.org/cn/info/3756) |
| [Acta Psychologica Sinica Anonymous Submission](acta-psychologica-sinica-review) | Zotero 中文样式 | [《心理学报》编辑部投稿指南](https://journal.psych.ac.cn/xlxb/CN/column/column6.shtml) |
| [Acta Scientiarum Naturalium Universitatis Pekinensis Submission](peking-university-natural-sciences-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《北京大学学报（自然科学版）》投稿指南](https://xbna.pku.edu.cn/CN/column/column3.shtml) |
| [Acta Veterinaria et Zootechnica Sinica Chinese Research Submission](acta-veterinaria-et-zootechnica-sinica-cn-submission) | `gb-t-7714-2015-numeric` | [期刊官网投稿须知与论文模板](https://www.xmsyxb.com/CN/0366-6964/home.shtml) |
| [Advanced Materials Revised Manuscript](advanced-materials-revised-submission) | `elsevier-with-titles` | [Advanced Materials author guidelines: Manuscript Preparation](https://onlinelibrary.wiley.com/page/journal/15214095/homepage/author-guidelines) |
| [AGU Journal Initial Manuscript](agu-journal-initial-manuscript) | `american-geophysical-union` | [AGU official manuscript submission checklist and AGUTeX template](https://www.agu.org/publications/authors/journals/submission-checklists) |
| [AGU Wiley-Style Submission Manuscript](agu-wiley-like-manuscript) | `american-geophysical-union` | [AGU official Wiley-like manuscript template](https://www.overleaf.com/latex/templates/agu-wiley-like-template-september-2025/dbnmsvjrmbnj) |
| [AIAA Technical Conference Paper](aiaa-technical-conference-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-conferences/rsssbwthkptn) |
| [AIAA Technical Journal Submission](aiaa-technical-journal-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/latex-template-for-the-preparation-of-papers-for-aiaa-technical-journals/mqqbqqvyhtwm) |
| [AIP REVTeX Numerical Preprint Submission](aip-revtex-numerical-preprint) | `nature-no-et-al` | [AIP general author instructions and REVTeX 4.2 preprint](https://pubs.aip.org/pages/author-instructions/) |
| [AISTATS 2027 Manuscript](aistats-2027) | `apa` | [AISTATS 2027 official formatting and submission FAQ](https://virtual.aistats.org/Conferences/2027/SubmissionFAQ) |
| [American Economic Review Submission](aer-research-submission) | `chicago-author-date` | [AER Submission Guidelines and AEA Templates](https://www.aeaweb.org/journals/aer/submissions) |
| [AMS Journal Submission Manuscript](ams-journals-submission) | `american-meteorological-society` | [American Meteorological Society official Formatting and Manuscript Components](https://www.ametsoc.org/ams/publications/author-information/formatting-and-manuscript-components/) |
| [Angewandte Chemie International Edition Research Article](angewandte-chemie-research-submission) | `ieee` | [Angewandte Chemie International Edition Notice to Authors](https://onlinelibrary.wiley.com/page/journal/15213773/homepage/notice-to-authors) |
| [Anhui Jianzhu University School of Arts Course Internship Report](ahjzu-art-course-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽建筑大学艺术学院：01艺术学院实习报告模板](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [Anhui Normal University Continuing-Education Law Undergraduate Thesis](ahnu-law-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学法学院成教专升本毕业论文格式规范](https://law.ahnu.edu.cn/info/1261/42856.htm) |
| [Anhui Normal University Doctoral Thesis](ahnu-doctor-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学博士学位论文撰写规范](https://gs.ahnu.edu.cn/info/1024/1678.htm) |
| [Anhui Normal University Master’s Thesis](ahnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学硕士学位论文撰写规范](https://gs.ahnu.edu.cn/info/1024/1683.htm) |
| [Anhui Polytechnic University Master’s Thesis](ahpu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽工程大学硕士学位论文撰写要求](https://grs.ahpu.edu.cn/_t44/2023/0518/c935a194549/page.psp) |
| [Anhui University Graduate Thesis](ahu-graduate-thesis) | Zotero 中文样式 | [安徽大学图书馆学位论文提交及撰写规定](https://lib.ahu.edu.cn/engine2/general/more?t=52B1CA2BA6C753E7855DB35040178E4F2BAF06D4C2A13A94FF25274CC39EAF12B0D668635231E4EB50A88391EF6FCAF4) |
| [Anhui University Undergraduate Thesis](ahu-undergraduate-thesis) | Zotero 中文样式 | [安徽大学本科毕业论文（设计、创作）撰写规范](https://dqxy.ahu.edu.cn/_upload/article/files/f7/0f/5d56dd1e468283cc49ba17c21876/90e3f3ea-1e0e-4b46-bef5-05104eab19ea.pdf#page=59) |
| [Ankang University Modern Agriculture and Biotechnology Undergraduate Thesis](aku-agrobio-undergraduate-thesis) | Zotero 中文样式 | [现代农业与生物科技学院本科毕业论文撰写技术规范（修订）](https://nsy.aku.edu.cn/__local/C/67/0B/09791172BE3A55A3E5008189DF6_D18C48A8_1009B9.pdf#page=67) |
| [Ankang University School of Literature and Media Undergraduate Thesis](aku-literature-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [Ankang University School of Literature and Media Undergraduate Thesis Interim Report](aku-literature-undergraduate-interim-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [Ankang University School of Literature and Media Undergraduate Thesis Proposal](aku-literature-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [Annals of Statistics Submission](annals-of-statistics-imsart-submission) | `ieee` | [IMS Annals of Statistics manuscript preparation and official imsart sample](https://imstat.org/journals-and-publications/annals-of-statistics/annals-of-statistics-manuscript-preparation/) |
| [ANU Arts and Social Sciences Honours and Master (Advanced) Thesis](anu-cass-coursework-thesis) | `apa` | [ANU CASS Masters (Advanced) & Honours Guide 2026, sections 8–9](https://cass.anu.edu.au/files/docs/honours-and-masters-guide-2026.pdf) |
| [APA 7 professional manuscript](apa-7-professional) | `apa` | [APA Style: Professional Paper Format](https://apastyle.apa.org/style-grammar-guidelines/paper-format) |
| [Applied Mathematics: A Journal of Chinese Universities, Series A Submission](amjcu-series-a-cn-submission) | Zotero 中文样式 | [浙江大学期刊平台《高校应用数学学报》LaTeX 模板](https://www.zjujournals.com/amjcua/CN/1000-4424/home.shtml) |
| [Applied Ontology Royal Manuscript](sage-applied-ontology-royal-submission) | `apa` | [Sage Applied Ontology Submission Guidelines: single-column Royal](https://journals.sagepub.com/author-instructions/APO) |
| [APS Physical Review Accelerators and Beams preprint](aps-prab-preprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [APS Physical Review Accelerators and Beams reprint](aps-prab-reprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [ASCE Journal Submission Manuscript](asce-journals-submission) | `american-society-of-civil-engineers` | [ASCE Official Overleaf Journal Submission Template](https://www.overleaf.com/latex/templates/template-for-preparing-your-submission-to-the-american-society-of-civil-engineers-asce/pbwcqsvndpty) |
| [ASME Journal Submission Manuscript](asme-journals-submission) | `american-society-of-mechanical-engineers` | [ASME Journal Resources & Templates: official Word manuscript template](https://www.asme.org/publications-submissions/journals/information-for-authors) |
| [Australian National University Higher Degree by Research Thesis](anu-hdr-thesis) | `apa` | [ANU HDR Submission and Examination Procedure, 5 August 2026](https://policies.anu.edu.au/ppl/document/ANUP_012815) |
| [Automatica Manuscript](automatica-autart-submission) | `elsevier-with-titles` | [Automatica Guide for Authors (autart initial manuscript format)](https://www.sciencedirect.com/journal/automatica/publish/guide-for-authors) |
| [Baotou Medical College Bachelor’s Thesis](btmc-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [包头医学院本科毕业生学士学位论文格式要求（2026-05-14）](https://www.btmc.edu.cn/jwc/info/1028/3339.htm) |
| [Beihang University Academic Doctoral Dissertation](buaa-doctor-academic) | `china-national-standard-gb-t-7714-2015-numeric` | [北京航空航天大学研究生学位论文撰写规范（二〇二五年九月）](https://graduate.buaa.edu.cn/__local/F/07/7D/C071175E3C3B55A01B9BE5961A6_8C8696D1_83B89.pdf) |
| [Beijing Foreign Studies University graduate thesis](bfsu-graduate-thesis) | `apa` | [北京外国语大学研究生学位论文与书写格式的基本要求](https://graduate.bfsu.edu.cn/info/1060/1313.htm) |
| [Beijing Foreign Studies University undergraduate thesis](bfsu-undergraduate-thesis) | `apa` | [北京外国语大学本科毕业论文（设计）工作规定](https://europe.bfsu.edu.cn/__local/F/F2/8A/3C03A1014CFADCB7D841A0B8A28_16A37BAC_9D263.pdf#page=9) |
| [Beijing Forestry University Graduate Thesis](bjfu-graduate-thesis) | Zotero 中文样式 | [北京林业大学研究生学位论文写作指南](https://graduate.bjfu.edu.cn/xwgl/xwlw/349457.html) |
| [Beijing Forestry University Undergraduate STEM Thesis and Design](bjfu-undergraduate-stem) | Zotero 中文样式 | [北京林业大学本科毕业论文（设计）撰写与印制规范](https://jwc.bjfu.edu.cn/xzzq/1efb89022b094b7a84c354b75e48b510.html) |
| [Beijing Information Science and Technology University Undergraduate Thesis Proposal](bistu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://jxgl.bistu.edu.cn/docs/2024-08/16003d5b36604c2584c481d87219b57b.pdf#page=42) |
| [Beijing Institute of Graphic Communication Master’s Thesis](bigc-masters-thesis) | `gb-t-7714-2015-numeric` | [北京印刷学院2026年9月学位论文撰写规范及官方Word](https://gs.bigc.edu.cn/xzzx/yjsxwxzzl/09a13947a7c749a3acd9b9c0186215ac.htm) |
| [Beijing Institute of Technology Graduate Thesis](bit-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [北京理工大学研究生院：研函〔2026〕024 号撰写规范](https://grd.bit.edu.cn/xwgz/xwgz2/wjxz_xwgz/b117825.htm) |
| [Beijing Institute of Technology undergraduate English thesis (English-only cover)](bit-undergraduate-english-cover) | `china-national-standard-gb-t-7714-2015-numeric` | [北京理工大学教务部2026届通知及附件3](https://jwb.bit.edu.cn/xs/xjgl_22/tzgg__22/c137bfc694414c9baa8407beabd88f9e.htm) |
| [Beijing Institute of Technology Undergraduate Thesis](bit-undergraduate-central-zh) | `china-national-standard-gb-t-7714-2015-numeric` | [北京理工大学教务部2026届通知及附件3](https://jwb.bit.edu.cn/xs/xjgl_22/tzgg__22/c137bfc694414c9baa8407beabd88f9e.htm) |
| [Beijing Jiaotong University continuing education associate practice and survey report](bjtu-continuing-associate-practice-survey) | `gb-t-7714-2015-numeric` | [2026–2027学年首学期正式资料包附件1、2及院发〔2019〕34号](https://jxjy.bjtu.edu.cn/cms/bysxzn/128066.htm) |
| [Beijing Jiaotong University graduate thesis](bjtu-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京交通大学研究生学位论文写作规范](https://gs.bjtu.edu.cn/glwj/xw/35aeeacb625243cd8297e13b332e32dc.htm) |
| [Beijing Jiaotong University undergraduate thesis](bjtu-undergraduate-2027) | `gb-t-7714-2015-numeric` | [北京交通大学本科毕业设计（论文）规范与质量抽检办法](https://civil.bjtu.edu.cn/media/attachments/2026/11/20261102165521_58.pdf) |
| [Beijing Normal University distance education associate graduation report](bnu-network-associate-graduation-report) | `gb-t-7714-2015-numeric` | [2026年7月通知附件2 高起专毕业报告格式要求与范例](https://web.bnude.cn/news/202671/n09681354.shtml) |
| [Beijing Normal University Graduate Thesis](bnu-graduate-thesis) | Zotero 中文样式 | [北京师范大学研究生学位论文编写规则（2026版）](https://ss.graduate.bnu.edu.cn/core/ucontent/FmFile/r_xw_dbcl?attname=wj&attvalue=%2F2026%2F20260128-144540-261928-811f1b.pdf&name=1.+%E5%8C%97%E4%BA%AC%E5%B8%88%E8%8C%83%E5%A4%A7%E5%AD%A6%E7%A0%94%E7%A9%B6%E7%94%9F%E5%AD%A6%E4%BD%8D%E8%AE%BA%E6%96%87%E7%BC%96%E5%86%99%E8%A7%84%E5%88%99%EF%BC%882026%E7%89%88%EF%BC%89) |
| [Beijing Normal University Undergraduate Thesis](bnu-regular-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [校方本科毕业论文规范及样式](https://jwb.bnu.edu.cn/pygc/sjjx/bksbylw/ea468d00512f4cd4ac2eb7b8dca5fbe3.htm) |
| [Beijing Normal University Undergraduate Thesis Proposal](bnu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校本科毕业论文手册原样](https://bs.bnu.edu.cn/docs/2026-02/a496abe1cede47ca8f6c387caa58c325.pdf#page=30) |
| [Beijing Technology and Business University Continuing Education Undergraduate Thesis](btbu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [北京工商大学继续教育本科毕业论文官方模板与撰写规范](https://cj.btbu.edu.cn/tzggn/tzgg/066d29c682f842ee8718e45e9635a093.htm) |
| [Beijing Technology and Business University Continuing Education Undergraduate Thesis Outline](btbu-continuing-undergraduate-outline) | `china-national-standard-gb-t-7714-2015-numeric` | [北京工商大学继续教育本科毕业论文大纲官方模板与撰写规范](https://cj.btbu.edu.cn/tzggn/tzgg/066d29c682f842ee8718e45e9635a093.htm) |
| [Beijing University of Chemical Technology English-major undergraduate thesis](buct-english-undergraduate-thesis) | `harvard-cite-them-right` | [北京化工大学英语专业毕业论文有关规定](https://xxgk.buct.edu.cn/_upload/article/files/f1/8c/4d9f666547b3933b6576d9998496/89705d34-feec-490c-8385-9631945efe2a.pdf#page=30) |
| [Beijing University of Chemical Technology graduate thesis](buct-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京化工大学研究生学位论文撰写规范](https://graduate.buct.edu.cn/_upload/article/files/84/75/dd7d50904149b49a54fa8f78b10b/34a3154b-6aed-453d-ae6d-f0ff5fc20e29.pdf) |
| [Beijing University of Chemical Technology undergraduate thesis](buct-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [本科生毕业设计（论文）撰写规范](https://jiaowuchu.buct.edu.cn/2018/1009/c515a22046/page.htm) |
| [Beijing University of Chinese Medicine humanities and social sciences thesis](bucm-humanities-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=23) |
| [Beijing University of Chinese Medicine Natural Sciences Thesis](bucm-natural-sciences-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=12) |
| [Beijing University of Posts and Telecommunications STEM graduate thesis](bupt-stem-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京邮电大学研究生学位论文写作与制作规范及理工科 Word 样张](https://github.com/ForestsKing/BUPT-Thesis-Template/tree/c7df05803a1d808af49265e1be691640fee202e9/materials) |
| [Beijing University of Posts and Telecommunications undergraduate thesis](bupt-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京邮电大学本科毕业设计（论文）指导手册](https://jwc.bupt.edu.cn/bkbysjlwzdsc.pdf#page=10) |
| [Beijing University of Technology graduate thesis](bjut-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京工业大学研究生学位论文撰写规范](https://graduate.bjut.edu.cn/beijinggongyedaxueyanjiushengxueweilunwenzhuanxieguifan2023.pdf) |
| [BMVC 2026 conference paper](bmvc-2026) | `hand` | [BMVC 2026 Author Guidelines and Author Kit](https://bmvc2026.bmva.org/authors/author-guidelines/) |
| [BNU College of Water Sciences academic thesis](bnu-water-academic) | Zotero 中文样式 | [水科学研究院现行论文格式要求](https://cws.bnu.edu.cn/xwzx/cyxz/jxpy/9a0578c36fc74d3bb4e7a7dee1246743.htm) |
| [BUPT laboratory report](bupt-simple-lab-report) | `gb-t-7714-2015-numeric` | [清单指定的学生维护版式 simple-bupt-report](https://typst.app/universe/package/simple-bupt-report/) |
| [Business & Management Journal Submission](business-management-review-cn-double-blind-submission) | Zotero 中文样式 | [《经济管理》编辑部投稿指南及体例规范](https://jjgl.ajcass.com/Admin/UploadFile/SiteContent/FJList/201605310004/2022/4/20220307092807WU_FILE_0.pdf) |
| [CAAI Transactions on Intelligent Systems Submission](transactions-intelligent-systems-cn-submission) | Zotero 中文样式 | [《智能系统学报》官方论文模板与版式说明](https://tis.hrbeu.edu.cn/docs/lwmb/default.aspx) |
| [Capital Medical University graduate thesis](ccmu-graduate-thesis) | Zotero 中文样式 | [首都医科大学学位论文撰写与印制要求](https://yjsh.ccmu.edu.cn/xwgz/lwdb/65d371968cab4a54ad9a1531f3538700.htm) |
| [Capital Normal University graduate thesis](cnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学研究生院学位论文要求与论文样例](https://grad.cnu.edu.cn/xw1/xwlw/boda_1612925085_1112.htm) |
| [Capital Normal University undergraduate thesis](cnu-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学普通本科毕业论文格式规范](https://jwc.cnu.edu.cn/sjjx/glwj/9f3a1a4bb41247e2802e5296c9dc18f9.htm) |
| [Carnegie Mellon Computer Science PhD Dissertation](cmu-csd-phd-thesis) | `ieee` | [CMU CSD Thesis Document Format and published example](https://www.csd.cs.cmu.edu/academics/doctoral-resources/thesis-oral-defense-process) |
| [Carnegie Mellon University College of Engineering Thesis](cmu-engineering-thesis) | `harvard-cite-them-right` | [CMU College of Engineering Thesis and Dissertation Standards and exact title page sample](https://engineering.cmu.edu/education/academic-policies/graduate-policies/thesis-dissertation.html) |
| [CDUT School of Geophysics Undergraduate Thesis](cdut-geophysics-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都理工大学地球物理学院 2022 届本科 LaTeX 模板及使用指南](https://github.com/fumeng6/CDUT-Undergraduate-Thesis-Template) |
| [Cell Press STAR Methods final manuscript](cell-press-star-manuscript) | `cell` | [Cell Press article templates and STAR Methods author guide](https://www.cell.com/information-for-authors/article-templates) |
| [Central China Normal University doctoral dissertation](ccnu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [Central China Normal University master’s thesis](ccnu-masters-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [Central South University Graduate Thesis](csu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中南大学研究生学位论文撰写规范（中大研字〔2022〕8号）](https://gra.csu.edu.cn/info/1021/41013.htm) |
| [Cereals & Oils Submission](cereals-and-oils-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《粮食与油脂》编辑部现行投稿规范与模板](https://lsyy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [Changchun University of Tourism Internship, Training or Laboratory Report](tccu-placement-training-lab-report) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55197/page.htm) |
| [Changchun University of Tourism Undergraduate Thesis or Design](tccu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55194/page.htm) |
| [Changchun University of Tourism Undergraduate Thesis Proposal](tccu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55191/page.htm) |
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
| [Chemical Communications Manuscript](rsc-chemcomm-communication) | `royal-society-of-chemistry` | [RSC Communication template (ChemComm only)](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/article-templates) |
| [Chemical Engineering (China) Submission](chemical-engineering-china-cn-submission) | `chinese-gb7714-2005-numeric` | [《化学工程》编辑部现行投稿体例与模板](https://imiy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [Chengdu College of Arts and Sciences Continuing Education Undergraduate Thesis](cdcas-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都文理学院高等学历继续教育专升本毕业论文官方模板与撰写规范](https://jxjy.cdcas.edu.cn/crjy/jxxx/webinfo/2026/09/1790907742615985.htm) |
| [Chengdu University Electrical, Automation and Robotics Internship Booklet](cdu-electrical-automation-internship-booklet) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://ele.cdu.edu.cn/info/1058/11005.htm) |
| [Chengdu University of Technology Academic Master’s Thesis](cdut-academic-master-thesis) | Zotero 中文样式 | [成都理工大学学术硕士学位论文 LaTeX 模板及使用指南](https://www.overleaf.com/latex/templates/cdut-master-thesis-latex-template-main/yqnxkwwdbjcp) |
| [Chicago/Turabian author–date student paper](chicago-turabian-author-date-paper) | `chicago-author-date` | [University of Chicago Press: Turabian Student Paper–Formatting Tip Sheets](https://www.chicagomanualofstyle.org/turabian/Student-Tip-Sheets.html) |
| [China Agricultural University Chemistry Undergraduate Thesis Proposal](cau-chemistry-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [理学院2027届通知附件5 Word原样](https://sci.cau.edu.cn/art/2026/10/21/art_40525_1142038.html) |
| [China Agricultural University CIEE Undergraduate Thesis Proposal](cau-ciee-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知所附正式 Word 格式](https://ciee.cau.edu.cn/art/2026/10/13/art_50390_1140368.html) |
| [China Agricultural University Environment and Animal Science Undergraduate Thesis Proposal](cau-environment-animal-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [资环学院2027届通知附件5，与动物科学技术学院同版](https://zihuan.cau.edu.cn/art/2026/10/16/art_49176_1140796.html) |
| [China Agricultural University Food Science Undergraduate Thesis Proposal](cau-food-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [食品科学与营养工程学院2027届开题通知附件2 Word](https://spxy.cau.edu.cn/art/2026/10/8/art_51298_1139660.html) |
| [China Agricultural University Graduate Thesis](cau-graduate-thesis-2026) | `gb-t-7714-2015-author-date` | [中国农业大学研究生院：研究生学位论文格式及书写规范（2025 年修订）](https://gradsch1.cau.edu.cn/art/2025/8/13/art_53277_1097893.html) |
| [China Agricultural University natural sciences undergraduate thesis](cau-undergraduate-natural) | Zotero 中文样式 | [中国农业大学本科生毕业论文（设计）撰写基本规范与模板](https://jszx.cau.edu.cn/art/2025/9/2/art_30571_1079380.html) |
| [China Agricultural University Plant Protection Placement Report](cau-plant-protection-placement-report) | `gb-t-7714-2015-numeric` | [学校/学院实习报告正式格式](https://cpp.cau.edu.cn/module/download/downfile.jsp?classid=0&filename=f1f228f242e54f2f825849d572f38670.pdf#page=4) |
| [China Civil Engineering Journal Manuscript Submission](china-civil-engineering-journal-submission) | Zotero 中文样式 | [《土木工程学报》下载中心的内容模板](https://js.cstam.org.cn/tmgcxb/list/download_center) |
| [China Economic Quarterly Double-Blind Research Submission](china-economic-quarterly-cn-double-blind-submission) | Zotero 中文样式 | [北京大学《经济学》（季刊）现行投稿须知](https://www.oaj.pku.edu.cn/Journalx_jjx/basicinfo/viewHtmlFile.action?id=8) |
| [China Educational Technology Submission](chinese-educational-technology-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国电化教育》官方投稿格式](https://zdjy.cbpt.cnki.net/portal/) |
| [China Higher Education Research Submission](china-higher-education-research-cn-submission) | `gb-t-7714-2015-numeric` | [《中国高教研究》编辑部投稿须知](https://zggjyj.cahe.edu.cn/CN/news/news10005.shtml) |
| [China Industrial Economics Manuscript Submission](china-industrial-economics-cn-submission) | Zotero 中文样式 | [中国工业经济编辑部投稿（修改）指南](https://ciejournal.ajcass.com/UploadFile/SiteResource/zqnj5npp.pdf) |
| [China Jiliang University graduate thesis](cjlu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国计量大学研究生学位论文参考模板](https://yjsy.cjlu.edu.cn/info/1037/11144.htm) |
| [China Jiliang University undergraduate thesis](cjlu-undergraduate-thesis) | Zotero 中文样式 | [中国计量大学本科生毕业设计（论文）撰写规范](https://jwc.cjlu.edu.cn/wdzx/jsxgwd/bysj6.doc) |
| [China Journal of Chinese Materia Medica Research Submission](china-journal-of-chinese-materia-medica-cn-submission) | `gb-t-7714-2015-numeric` | [《中国中药杂志》编辑部投稿须知](https://zgzy.cbpt.cnki.net/EditorE3N/PromptPageInfo.aspx?c=1&t=v) |
| [China Journal of Highway and Transport Anonymous Submission](chinese-journal-of-highway-transport-blind-submission) | Zotero 中文样式 | [《中国公路学报》官网投稿模板（2022版）](https://zgglxb.chd.edu.cn/CN/column/column7.shtml) |
| [China Pharmaceutical University graduate thesis](cpu-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [中国药科大学 2026 年研究生学位论文格式规范](https://yjsy.cpu.edu.cn/94/0e/c6314a234510/page.htm) |
| [China Pharmaceutical University undergraduate thesis](cpu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [中国药科大学本科毕业论文（设计）撰写规范（修订）](https://jwc.cpu.edu.cn/f1/b1/c844a192945/page.htm) |
| [China Rural Economy Submission](china-rural-economy-cn-submission) | Zotero 中文样式 | [《中国农村经济》编辑部体例规范](https://res.ajcass.com/UploadFile/SiteContent/FJList/201606270007/2026/8//20260818110837219WU_FILE_0.pdf) |
| [China Rural Survey Submission](china-rural-survey-cn-submission) | Zotero 中文样式 | [《中国农村观察》编辑部体例规范](https://zgncgc.ajcass.com/Show/1185?itemID=160099) |
| [China Soft Science Submission](china-soft-science-submission) | Zotero 中文样式 | [《中国软科学》编辑部投稿格式](https://www.cssm.com.cn/zgrkx/site/menu/20100925111205001) |
| [China Sport Science Submission](sports-science-cn-blind-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [《体育科学》编辑部投稿须知](https://tykx.xml-journal.net/instruction-for-authors) |
| [China University of Geosciences (Beijing) Academic Graduate Thesis](cugb-academic-graduate-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [China University of Geosciences (Beijing) Professional Master’s Thesis](cugb-professional-master-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [China University of Geosciences (Wuhan) Undergraduate Thesis](cug-wuhan-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国地质大学（武汉）本科生院本科毕业论文通知](https://bksy.cug.edu.cn/info/1489/21944.htm) |
| [China University of Labor Relations Undergraduate Law Internship Report](culr-law-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [本科毕业实习报告撰写要求](https://www.culr.edu.cn/pub/fxy/tzgg/33949.htm) |
| [China University of Mining and Technology humanities and social-sciences professional master’s thesis](cumt-humanities-professional-master) | `gb-t-7714-2015-numeric` | [中国矿业大学研究生学位论文模板（人文社科类专业硕士）](https://mba.cumt.edu.cn/89/44/c14542a690500/page.htm) |
| [China University of Mining and Technology mathematics undergraduate thesis](cumt-math-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国矿业大学数学学院本科毕业论文模板](https://math.cumt.edu.cn/_t870/a5/70/c9058a697712/page.htm) |
| [China University of Mining and Technology Mining Engineering Course Design](cumt-mining-course-design) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cese.cumt.edu.cn/info/1171/7822.htm) |
| [China University of Mining and Technology Mining Engineering Laboratory Report](cumt-mining-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cese.cumt.edu.cn/info/1171/7822.htm) |
| [China University of Petroleum (Beijing) Continuing Education Undergraduate Thesis](cup-beijing-continuing-undergraduate-thesis) | Zotero 中文样式 | [学校现行学位论文写作格式样本](https://www.cup.edu.cn/wljxjy/tzgg/7276a3ed19da480e9a7b6b6a4d45aafc.htm) |
| [China University of Petroleum (Beijing) Graduate Thesis](cup-beijing-graduate-thesis) | Zotero 中文样式 | [学校现行学位论文写作格式样本](https://grs.cup.edu.cn/xw0102/89866.jhtml) |
| [China University of Petroleum (Beijing) undergraduate thesis](cup-beijing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国石油大学（北京）2027 届本科毕业设计（论文）撰写规范](https://www.cup.edu.cn/jwc/sjjx1/41f7d3dfce8248b280411e1ecc06eab3.htm) |
| [China University of Petroleum (East China) Graduate Thesis](upc-east-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国石油大学（华东）研究生学位论文书写指南及模板](https://geori.upc.edu.cn/_t1434/yjsxwlwsxznhsxmb/list.htm) |
| [China University of Petroleum (East China) Undergraduate Thesis](upc-east-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国石油大学（华东）2027届本科毕业设计工作通知附件3学校模板](https://ocean.upc.edu.cn/2026/1201/c15099a509512/page.htm) |
| [China University of Political Science and Law undergraduate thesis](cupl-undergraduate-thesis) | Zotero 中文样式 | [中国政法大学本科毕业论文撰写格式规范](https://www.scribd.com/document/765658096) |
| [China University Science & Technology Submission](china-university-science-and-technology-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国高校科技》编辑部官方投稿模板](https://zgkc.cbpt.cnki.net/portal) |
| [China Water Resources Submission](china-water-resources-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《中国水利》2026编辑部投稿须知与投稿模板](https://slzg.cbpt.cnki.net/portal/journal/portal/client/news/SLZG_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [Chinese Academic Paper (GB/T 7713.2)](gbt7713-academic-paper-cn) | `gb-t-7714-2025-numeric` | [国家标准 GB/T 7713.2—2022 学术论文编写规则](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=0B963916637B8F34B295FCF4A51A1BE5) |
| [Chinese Academic Year Paper and Literature Review](chinese-general-academic-year-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: simple-nwu-year-paper](https://typst.app/universe/package/simple-nwu-year-paper/) |
| [Chinese Annals of Mathematics, Series A, Initial Submission](chinese-annals-math-a-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学《数学年刊 A 辑》征稿简则](https://camath.fudan.edu.cn/camacn/ch/first_menu.aspx?parent_id=20081019192541001) |
| [Chinese Bulletin of Botany Research Article Submission](chinese-bulletin-of-botany-research-submission) | `springer-basic-author-date-no-et-al` | [《植物学报》现行作者指南](https://www.sciengine.com/CBB/authorCenter) |
| [Chinese General Practice Research and Review Submission](chinese-general-practice-cn-manuscript-submission) | `gb-t-7714-2015-numeric` | [中国全科医学现行投稿指南及官网研究与综述格式规范](https://www.chinagp.net/CN/column/column31.shtml) |
| [Chinese Journal of Analysis Laboratory Submission](chinese-journal-of-analysis-laboratory-cn-submission) | `chinese-gb7714-2005-numeric` | [《分析试验室》编辑部投稿稿格式模板](https://fxsy.cbpt.cnki.net/portal) |
| [Chinese Journal of Analytical Chemistry Chinese Manuscript](chinese-journal-analytical-chemistry-submission) | Zotero 中文样式 | [《分析化学》编辑部官方投稿下载及投稿简则](https://www.scicloudcenter.com/CJAC/fileNotLogin/download) |
| [Chinese Journal of Atmospheric Sciences Research Submission](chinese-journal-atmospheric-sciences-submission) | Zotero 中文样式 | [中国科学院大气科学期刊平台：《大气科学》征稿简则](https://www.iapjournals.ac.cn/dqkx/zgjz) |
| [Chinese Journal of Biotechnology submission](cjb-chinese-submission) | `gb-t-7714-2015-numeric` | [《生物工程学报》编辑部中文写作模板](https://cjb.ijournals.cn/cjbcn/site/menu/20070610225538001) |
| [Chinese Journal of Catalysis Research Article Submission](chinese-journal-catalysis-en-submission) | `elsevier-vancouver` | [《催化学报》投稿须知，3.1–3.16](https://www.cjcatal.com/CN/column/item8.shtml) |
| [Chinese Journal of Computers submission](chinese-journal-of-computers-cn-submission) | Zotero 中文样式 | [《计算机学报》稿件模板与征稿指南](https://ict.cas.cn/xscbw/jsjxb/) |
| [Chinese Journal of Construction Machinery Submission](chinese-journal-of-construction-machinery-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国工程机械学报》编辑部投稿规范与模板](https://gche.cbpt.cnki.net/portal) |
| [Chinese Journal of Engineering Geophysics Submission](chinese-journal-of-engineering-geophysics-submission) | `chinese-gb7714-2005-numeric` | [《工程地球物理学报》稿件模板及投稿须知（编辑部2025-10-31）](https://gcdq.cbpt.cnki.net/portal) |
| [Chinese Journal of Evidence-Based Medicine Chinese Submission](chinese-journal-of-evidence-based-medicine-cn-submission) | `chinese-gb7714-2005-numeric` | [华西期刊社：《中国循证医学杂志》投稿指南](https://one.hxyx.com/journal/3N8ZV81g/guide) |
| [Chinese Journal of Geophysics Submission](chinese-journal-geophysics-cn-submission) | Zotero 中文样式 | [《地球物理学报》论文投稿模板](https://www.geophy.cn/cjg/list/tgzx) |
| [Chinese Journal of Geotechnical Engineering submission](cjge-cn-submission) | Zotero 中文样式 | [岩土工程学报编辑部论文模板](https://pubs.cstam.org.cn/cjge/list/download_center) |
| [Chinese Journal of Inorganic Chemistry Chinese Submission](chinese-journal-of-inorganic-chemistry-cn-submission) | `gb-t-7714-2025-numeric` | [中国化学会：期刊官网入口（2010年公告）](https://img.chemsoc.org.cn/file/2010/3/11th%20CSSCIS-first%20circular.pdf#page=1) |
| [Chinese Journal of Management Science Submission](chinese-journal-management-science-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国管理科学》编辑部论文写作要求](https://www.zgglkx.com/CN/column/column17.shtml) |
| [Chinese Journal of Network and Information Security Submission](chinese-journal-network-information-security-cn-submission) | Zotero 中文样式 | [《网络与信息安全学报》官方格式规范与Word模板](https://www.cjnis.com.cn/cn/info/10765) |
| [Chinese Journal of Nursing Double-Blind Research Submission](chinese-journal-of-nursing-cn-double-blind-submission) | `gb-t-7714-2015-numeric` | [中华护理杂志社现行投稿指南](https://zh.zhhlzzs.com/CN/column/column13.shtml) |
| [Chinese Journal of Organic Chemistry Research Submission](chinese-journal-organic-chemistry-submission) | Zotero 中文样式 | [《有机化学》编辑部投稿须知](https://sioc-journal.cn/Jwk_yjhx/CN/item/showItemList.do?columnId=78) |
| [Chinese Journal of Pediatrics Double-Blind Research Submission](cjp-double-blind-cn-submission) | Zotero 中文样式 | [中华儿科杂志编辑部作者须知](https://cs.medjournals.cn/cn/zhekzz/authors) |
| [Chinese Journal of Radio Science](cjors-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [中国电子学会《电波科学学报》官方入口](https://www.cie.org.cn/site/content/4353.html) |
| [Chinese Journal of Scientific Instrument Submission](cjsi-cn-submission) | Zotero 中文样式 | [《仪器仪表学报》2026投稿须知及论文模板](https://yqyb.cis.org.cn/yqyb/site/menu/20160125120939077) |
| [Chinese Journal of Theoretical and Applied Mechanics Submission](acta-mechanica-sinica-cn-submission) | Zotero 中文样式 | [《力学学报》官方投稿须知](https://www.scicloudcenter.com/LXXB/fileNotLogin/instructions) |
| [Chinese Pharmacological Bulletin Research Submission](chinese-pharmacological-bulletin-cn-original-submission) | `gb-t-7714-2015-numeric` | [中国药理学通报编辑部投稿与阅读须知](https://sns.wanfangdata.com.cn/third-web/per/perio/notices?currentUser=&perioId=zgylxtb) |
| [Chinese Rare Earths Submission](chinese-rare-earths-cn-submission) | `chinese-gb7714-2005-numeric` | [《稀土》编辑部投稿稿格式模板](https://xtzz.cbpt.cnki.net/portal) |
| [Chinese Traditional and Herbal Drugs Research Submission](chinese-traditional-and-herbal-drugs-cn-submission) | `gb-t-7714-2025-numeric` | [《中草药》编辑部投稿须知](https://www.tiprpress.com/zcy/site/menu/20100127170328001) |
| [Chinese Translators Journal Submission](chinese-translators-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [中国翻译协会：《中国翻译》投稿与匿名封页](https://www.tac-online.org.cn/2025-08/12/content_42917361.html) |
| [Chinese University of Hong Kong Graduate Thesis](cuhk-graduate-thesis) | `harvard-cite-them-right` | [CUHK Graduate School – Chapter 6: Guide to Thesis Formatting](https://www.gs.cuhk.edu.hk/thesis/research-and-thesis-writing/ch6) |
| [Chongqing University Doctoral and Master’s Thesis](cqu-graduate-thesis) | Zotero 中文样式 | [重庆大学学位论文格式标准及学院近版学生维护参考](https://github.com/YuexinMu/Chongqing-University-Dissertation-Template/tree/47766972aab6c6059cfc17bed0dc1155b5038f80) |
| [Chongqing University of Posts and Telecommunications Graduate Thesis](cqupt-graduate-thesis) | Zotero 中文样式 | [重庆邮电大学研究生学位论文模板（2022版）](https://github.com/Echoleung/latex_template/tree/abd5c8bef0586ffddb445c575471c17be84bc5ce) |
| [Chongqing University of Technology master’s theses](cqut-masters-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学硕士学位论文规范](https://jxgc.cqut.edu.cn/0855-2024.pdf) |
| [Chongqing University of Technology undergraduate theses](cqut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学本科毕业论文维护样版](https://typst.app/universe/package/modern-cqut-thesis) |
| [Chongqing University Online Education Undergraduate Thesis](cqu-network-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆大学网络教育学院毕业设计（论文）标准格式模板](https://www.5any.com/PortalSite/WebUI/Common/DownloadIndex/58) |
| [Chongqing University Undergraduate Thesis](cqu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆大学普通本科毕业论文（设计）LaTeX范本](https://github.com/CQULeaf/CQU_Undergraduate_Thesis_LaTeX_Template) |
| [CIESC Journal Chinese-language Manuscript Submission](ciesc-journal-cn-submission) | Zotero 中文样式 | [《化工学报》编辑部论文模板及最新著录规则](https://www.hgxb.com.cn/) |
| [CMA Chinese Research Submission with End Matter Figures](cjim-submission) | Zotero 中文样式 | [中华内科杂志及中华心血管病杂志作者须知](https://cs.medjournals.cn/cn/zhnkzz/authors) |
| [CMA Chinese Research Submission with Inline Figures](cma-inline-cn-research-submission) | Zotero 中文样式 | [中华医学会期刊投稿格式样例与各刊现行作者须知](https://cs.medjournals.cn/cn/zhfckzz/authors) |
| [CogSci 2027 Full Paper](cogsci-2027-full-paper) | `apa` | [Cognitive Science Society 2027 full paper author kit](https://github.com/neilbramley/cogscisoc) |
| [Colorado School of Mines Thesis and Dissertation](colorado-school-of-mines-thesis) | `ieee` | [Mines OGS Thesis Formatting Checklist, Spring 2025](https://graduatestudies.mines.edu/wp-content/uploads/sites/60/2025/04/Thesis-Formatting-Checklist_Mines_OGS_Spring-2025.docx) |
| [Columbia University GSAS PhD Dissertation](columbia-gsas-phd) | `apa` | [Columbia University GSAS Formatting Guidelines and Dissertation Template](https://www.gsas.columbia.edu/content/formatting-guidelines-and-dissertation-template) |
| [Communication University of China Ningxia self-study undergraduate thesis](cuc-ningxia-self-study-thesis) | `gb-t-7714-2015-numeric` | [中国传媒大学宁夏高等教育自学考试本科毕业论文写作要求（实施细则附件一）](https://m.zikao365.com/ningxia/news/zh20211130103659.shtml) |
| [Computer Engineering (China), 2026 Submission](computer-engineering-submission) | Zotero 中文样式 | [《计算机工程》编辑部下载中心：2026年7月投稿模板、图形与参考文献规范](https://www.ecice06.com/CN/column/column33.shtml) |
| [Computer Science Submission](computer-science-jsjkx-cn-submission) | Zotero 中文样式 | [《计算机科学》编辑部投稿指南与所列 Word 模板](https://www.jsjkx.com/CN/column/column12.shtml) |
| [Contemporary Economic Management Submission](contemporary-economic-management-cn-submission) | `gb-t-7714-2015-numeric` | [《当代经济管理》编辑部现行投稿规范与模板](https://xscbzx.hgu.edu.cn/info/1054/1152.htm) |
| [Control and Decision Manuscript](control-and-decision-cn-submission) | Zotero 中文样式 | [《控制与决策》编辑部初稿和终稿模板](https://kzyjc.alljournals.cn/kzyjc/news/view/20161231030247369) |
| [Control Theory & Applications submission](control-theory-applications-submission) | Zotero 中文样式 | [《控制理论与应用》投稿模板](https://jcta.alljournals.cn/cta_cn/ch/first_menu.aspx?parent_id=20070717102007001) |
| [Copernicus / EGU Journal Manuscript](copernicus-egu-initial-manuscript) | `copernicus-publications` | [Copernicus Publications official manuscript preparation and Word template](https://publications.copernicus.org/for_authors/manuscript_preparation.html) |
| [CoRL 2026 conference paper](corl-2026) | `elsevier-with-titles` | [CoRL 2026 Instructions for Authors](https://2026.corl.org/contributions/instruction-for-authors) |
| [Cornell University Graduate Thesis and Dissertation](cornell-graduate-thesis) | `apa` | [Cornell Graduate School: Formatting Requirements](https://gradschool.cornell.edu/academic-progress/degrees-fields/research-degree-requirements/thesis-dissertation/writing-your-thesis-dissertation/formatting-requirements/) |
| [CQUPT Undergraduate Thesis](cqupt-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [重庆邮电大学教务处与计算机学院 LaTeX 样式及附载校样](https://github.com/coding-tan/CQUPTtex/tree/2adbffba3180c89a8f977eaefbaa644638c04bc2) |
| [CSUST Course Design Report](csust-course-design-report) | `gb-t-7714-2015-numeric` | [长沙理工大学课程设计管理规定：附件1](https://www.csust.edu.cn/dq/info/1358/12739.htm) |
| [CUEB Overseas Chinese College Internship or Investigation Report](cueb-occ-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [华侨学院 2026 实习通知附件1及附件2](https://occ.cueb.edu.cn/jwtz/780d3d933156451aa8b7756939dfc598.htm) |
| [CUFE master’s and doctoral theses](cufe-graduate-thesis) | Zotero 中文样式 | [中央财经大学研究生院学位论文写作及格式规定](https://gs.cufe.edu.cn/info/1063/4053.htm) |
| [CUFE undergraduate thesis](cufe-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-author-date` | [中央财经大学 2026 维护版及随附全校本科格式要求](https://github.com/Tianyu-Tian/CUFE_Undergraduate_Template/tree/04a75052b698bde43d86819ade7294d4a36b6570) |
| [Dalian Maritime University Graduate Thesis](dlmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学研究生院：研究生学位论文／毕业论文撰写规范](https://grs.dlmu.edu.cn/info/1146/6511.htm) |
| [Dalian Maritime University mathematics undergraduate thesis](dlmu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学数学系本科毕业论文 LaTeX 模板和封面](https://github.com/XWEster97/DLMU-Bachelor-Thesis-Template/tree/812900a7452def1fd4b5a0759b52034b078ed50b) |
| [Dalian University of Technology Chinese-Language Master’s Thesis](dlut-regular-masters-thesis) | `gb-t-7714-2015-numeric` | [大连理工大学学位论文格式规范](https://gs.dlut.edu.cn/info/1210/13916.htm) |
| [De Gruyter Brill Medical Journal Manuscript](de-gruyter-brill-medical-manuscript) | `vancouver` | [De Gruyter Brill official Medical Journal Manuscript Templates](https://www.degruyterbrill.com/publishing/for-authors/for-journal-authors/publish-your-article/manuscript-templates) |
| [Dezhou Vocational College of Science and Technology continuing-education internship report](dztvc-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [德州科技职业学院继续教育学院2024级成教专科毕业实习通知附件2（2026补考通知附件3同版）](https://www.dztvc.edu.cn/yx-bkjy/students/2026-09-15/14912.html) |
| [Dezhou Vocational College of Science and Technology continuing-education vocational thesis](dztvc-continuing-vocational-thesis) | `gb-t-7714-2015-numeric` | [德州科技职业学院继续教育学院2024级高起专2026通知附件2毕业论文格式Word样张](https://www.dztvc.edu.cn/yx-bkjy/students/2026-09-15/14912.html) |
| [Dongbei University of Finance and Economics Continuing Education Undergraduate Thesis Proposal](dufe-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [东北财经大学高等学历继续教育本科毕业论文开题报告官方模板](https://sce.dufe.edu.cn/pages/wenzhang/2026-09-23_gaodeng-xueli-jixujiaoyu-biyelunwen-xiezuo-tongzhi.html) |
| [Dongguan University of Technology Undergraduate Thesis and Survey Report](dgut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东莞理工学院本科毕业设计（论文）撰写规范](https://jwb.dgut.edu.cn/info/1221/19351.htm) |
| [Donghua University graduate thesis](dhu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东华大学研究生学位论文的格式要求、版权申明](https://gs.dhu.edu.cn/2015/0413/c9678a141061/page.htm) |
| [Donghua University undergraduate thesis and design](dhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东华大学本科毕业论文（设计）参考模版](https://jw.dhu.edu.cn/2026/1117/c9978a384714/page.htm) |
| [DUFE Business Administration Undergraduate Thesis Proposal](dufe-business-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届通知附件6 Word原样](https://sba.dufe.edu.cn/content_101380.html) |
| [East China Economic Management Submission](east-china-economic-management-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《华东经济管理》编辑部现行投稿规范与模板](https://hdjj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [East China Normal University academic thesis](ecnu-academic-dissertation) | `china-national-standard-gb-t-7714-2015-note` | [华东师范大学研究生院学位论文基本格式](https://yjsy.ecnu.edu.cn/10/67/c42087a69735/page.htm) |
| [East China University of Political Science and Law English master’s thesis](ecupl-english-masters-thesis) | `chicago-notes-bibliography` | [华东政法大学研究生学位论文形式要求](https://gs.ecupl.edu.cn/13407/list.htm) |
| [East China University of Science and Technology graduate thesis](ecust-graduate-thesis) | `gb-t-7714-2015-numeric` | [华东理工大学研究生学位论文撰写格式的统一要求](https://gschool.ecust.edu.cn/2016/1207/c12723a58972/page.htm) |
| [East China University of Science and Technology undergraduate thesis](ecust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [华东理工大学本科生毕业论文格式规范及模板](https://jwc.ecust.edu.cn/2023/1128/c3975a163108/page.htm) |
| [East China University of Technology Continuing Education Undergraduate Thesis or Design](ecut-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东华理工大学高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://jxjy.ecut.edu.cn/1b/60/c9322a138080/page.htm) |
| [ECCV 2026 Submission](eccv-2026-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [ECCV 2026 official author template and guidelines](https://eccv.ecva.net/Conferences/2026/SubmissionPolicies) |
| [ECNU School of Ecological and Environmental Sciences undergraduate thesis](ecnu-ecology-undergraduate-2027) | `china-national-standard-gb-t-7714-2015-numeric` | [生态与环境科学学院2027届本科生毕业论文（设计）工作细则](https://sees.ecnu.edu.cn/14/d1/c41127a791761/page.htm) |
| [Econometrica Research Article](econometrica-submission) | `econometrica` | [Econometric Society Econometrica author support and initial submission template](https://vtex-soft.github.io/texsupport.econometricsociety-ecta/) |
| [Economic Research Journal Submission](economic-research-journal-submission) | Zotero 中文样式 | [《经济研究》稿件体例要求](https://erj.ajcass.com/detail?id=158633&channelId=12815) |
| [Educational Research (CNAES) Submission](educational-research-cnaes-cn-submission) | Zotero 中文样式 | [《教育研究》投稿须知和编辑部论文模板](https://jyyj.cnaes.edu.cn/post/2) |
| [electronics undergraduate theses at Nanjing Xiaozhuang University](njxzc-electronics-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [2027届南京晓庄学院电子工程学院附件3：单面打印论文模板](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [electronics undergraduate thesis proposals at Nanjing Xiaozhuang University](njxzc-electronics-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [南京晓庄学院电子工程学院2027毕业设计工作安排附件8](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [eLife Initial Manuscript](elife-initial-manuscript) | `elife` | [eLife author guide and current LaTeX template](https://reviewer.elifesciences.org/author-guide/editorial-process) |
| [Elsevier CAS (double column)](elsevier-cas-dc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier CAS (single column)](elsevier-cas-sc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier elsarticle submission manuscript](elsevier-elsarticle-preprint) | `american-mathematical-society-numeric` | [Elsevier LaTeX instructions and elsarticle author package](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions) |
| [Emerald Structured-Abstract Journal Manuscript](emerald-structured-journal-submission) | `emerald-harvard` | [Emerald journal manuscript requirements for structured abstracts, headings and tables](https://www.emeraldgrouppublishing.com/journal/cc) |
| [English Coursework Paper](english-coursework-paper) | `apa` | [The Open University: Formatting your assignment](https://help.open.ac.uk/formatting-your-assignment) |
| [Environmental Science (Huanjing Kexue) Chinese Submission](environmental-science-cn-submission) | `gb-t-7714-2015-numeric` | [《环境科学》征稿简则和图表格式要求](https://hjkx.ijournals.cn/hjkx/ch/common_item.aspx?parent_id=20060622000000001&menu_id=20060622000000001&is_three_menu=0) |
| [ETH Zurich Doctoral Thesis](eth-zurich-doctoral-thesis) | `apa` | [ETH Zurich Doctoral Thesis and Appendices 2–3](https://ethz.ch/students/en/doctorate/doctoral-thesis-examination.html) |
| [ETH Zürich CADMO Thesis](eth-zurich-cadmo-thesis) | `springer-lecture-notes-in-computer-science-alphabetical` | [ETH Zürich CADMO: Thesis Template](https://cadmo.ethz.ch/education/thesis/template.html) |
| [excellent undergraduate thesis digests at Hefei University](hfuu-excellent-thesis-digest) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：4.1 优秀毕业设计（论文）概要格式要求](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [Faraday Discussions Article Manuscript](rsc-faraday-discussions-submission) | `royal-society-of-chemistry` | [Royal Society of Chemistry: Faraday Discussions article template](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/faraday-discussions) |
| [Finance & Trade Economics Submission](finance-and-trade-economics-cn-submission) | Zotero 中文样式 | [《财贸经济》投稿须知与下载中心](https://cmjj.ajcass.com/CommonBlock/SiteContentList?ChannelID=12767) |
| [Foreign Economics and Management Submission](foreign-economics-and-management-cn-submission) | `gb-t-7714-2015-author-date` | [上海财经大学期刊社投稿指南与论文模板](https://wjgl.sufe.edu.cn/J/WJGL/Menu/32) |
| [Forum Acusticum 2027 Conference Paper](forum-acusticum-2027) | `ieee` | [Forum Acusticum 2027 official submission templates](https://acoustics27.com/index.php/paper-submission-to-forum-acusticum-2027-proceedings/) |
| [Frontiers Letter Word-layout manuscript](frontiers-word-manuscript) | `frontiers` | [Frontiers official Word templates and author guidelines](https://www.frontiersin.org/Design/zip/Frontiers_Word_Templates.zip) |
| [Frontiers standard single-column manuscript](frontiers-manuscript) | `frontiers` | [Frontiers author guidelines and official publication templates](https://www.frontiersin.org/guidelines/author-guidelines) |
| [FSE Research Paper Single-Column Submission](fse-acmsmall-research) | `association-for-computing-machinery` | [ACM FSE 2027 Research Track and official acmsmall submission format](https://conf.researchr.org/track/fse-2027/fse-2027-papers) |
| [Fudan University Continuing Education Undergraduate Thesis or Design Proposal](fudan-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学高等学历继续教育本科生毕业论文（设计）开题报告官方模板](https://cce.fudan.edu.cn/28/0f/c14108a796687/page.htm) |
| [Fudan University graduate thesis (June 2026)](fudan-graduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [复旦大学博士、硕士学位论文规范（2026.06修订版）](https://gs.fudan.edu.cn/6b/9f/c2806a27551/page.htm) |
| [Fudan University Nursing Self-Study Undergraduate Thesis](fudan-nursing-selfstudy-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学护理学专升本自学考试毕业论文官方模板](https://cce.fudan.edu.cn/28/0f/c14108a796687/page.htm) |
| [Fudan University undergraduate thesis (Mathematical Sciences)](fudan-undergraduate-math) | `chinese-gb7714-2005-numeric` | [复旦大学数学科学学院 2026 年毕业论文模板](https://math.fudan.edu.cn/2b/0d/c30360a666381/page.htm) |
| [Fudan University undergraduate thesis or design (Future Information Technology)](fudan-undergraduate-fit) | `china-national-standard-gb-t-7714-2015-numeric` | [未来信息创新学院本科毕业论文（设计）格式规范要求及格式样例](https://fit.fudan.edu.cn/Data/View/5002) |
| [Fujian Normal University Graduate Thesis](fjnu-graduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学研究生院：研究生学位论文基本要求与书写格式（修订）](https://yjsy.fjnu.edu.cn/f5/dd/c4251a194013/page.htm) |
| [Fujian Normal University MFA Thesis](fjnu-mfa-thesis) | `chicago-notes-bibliography` | [福建师范大学研究生院：艺术硕士规范与专业学位论文模板](https://yjsy.fjnu.edu.cn/15/76/c4249a71030/page.htm) |
| [Fujian Normal University undergraduate thesis](fjnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学本科毕业论文（设计）工作手册与书写规范](https://jwc.fjnu.edu.cn/4f/92/c9648a413586/page.htm) |
| [Fujian University of Technology Academic Master’s Practice Report](fjut-academic-masters-practice-report) | `gb-t-7714-2025-numeric` | [福建理工大学研究生处官方Word：学术学位研究生实践总结报告](https://yjsc.fjut.edu.cn/2025/1015/c1415a259121/page.htm) |
| [Fujian University of Technology Master’s Interim Progress Report](fjut-masters-thesis-interim) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年正式通知：硕士研究生学位论文中期检查表Word原件](https://yjsc.fjut.edu.cn/2026/0911/c10165a271364/page.htm) |
| [Fujian University of Technology Master’s Thesis](fjut-masters-degree-thesis) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年硕士学位论文Word参考模板；2026-09送审通知附件1《格式及要求》](https://yjsc.fjut.edu.cn/2026/0331/c1406a265752/page.htm) |
| [Fujian University of Technology Master’s Thesis Proposal](fjut-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年正式通知：硕士研究生学位论文开题报告Word原件](https://yjsc.fjut.edu.cn/2026/1110/c10165a273438/page.htm) |
| [Fujian University of Technology Professional Master’s Practice Booklet](fjut-professional-masters-practice-booklet) | `gb-t-7714-2025-numeric` | [福建理工大学研究生处官方Word：专业学位研究生实践活动资料册](https://yjsc.fjut.edu.cn/2025/1015/c1415a259124/page.htm) |
| [Fuzhou University Graduate Thesis](fzu-general-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [福州大学研究生学位论文规范、封面、声明及盲审要求（2026–2027学年第1批）](https://jgxy.fzu.edu.cn/info/1070/25474.htm) |
| [Fuzhou University School of Law Master’s Thesis](fzu-law-school-master-thesis) | `china-national-standard-gb-t-7714-2015-note` | [福州大学法学院2026年9月硕士学位论文写作规范](https://law.fzu.edu.cn/fuzhoudaxuefaxueyuanshuoshixueweilunwenxiezuoguifan2026nian9yuexiudingban.pdf) |
| [Fuzzy Systems and Mathematics Research Submission](fuzzy-systems-mathematics-submission) | Zotero 中文样式 | [编辑部 2026 年 4 月征稿简则和编写格式规范](https://mohu.org/zh/%E5%BE%81%E7%A8%BF%E7%AE%80%E5%88%99) |
| [GB/T 7713.3 technical report](gbt-7713-3-technical-report) | `gb-t-7714-2015-numeric` | [GB/T 7713.3—2014 科技报告编写规则](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=E2BA32B0F5E570E5844A9E7E2D42393F) |
| [General Chinese Course Paper](chinese-general-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: modern-bnu-course-paper](https://typst.app/universe/package/modern-bnu-course-paper/) |
| [General Chinese Laboratory Report](chinese-general-laboratory-report) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: semi-report](https://typst.app/universe/package/semi-report/) |
| [Geographical Research Review and Final Manuscript](geographical-research-cn-submission) | Zotero 中文样式 | [《地理研究》2026年最新论文模板及来稿规范](https://www.dlyj.ac.cn/CN/column/item199.shtml) |
| [graduation internship reports at the School of Arts, Anhui Jianzhu University](ahjzu-art-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [03-艺术学院毕业实习报告2024](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [graduation thesis literature translations at the School of Electronics, Nanjing Xiaozhuang University](njxzc-electronics-undergraduate-literature-translation) | `china-national-standard-gb-t-7714-2015-numeric` | [2027届南京晓庄学院电子工程学院附件9：毕业设计（论文）外文资料翻译](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [Guangdong University of Finance and Economics Continuing Education Undergraduate Proposal](gdufe-continuing-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027年上半年自考本科毕业论文（设计）·附件5 开题报告模板](https://ae.gdufe.edu.cn/2026/1216/c4855a246845/page.htm) |
| [Guangdong University of Finance and Economics Continuing Education Undergraduate Thesis](gdufe-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [2027年上半年自考本科毕业论文（设计）·附件4 格式要求及模板](https://ae.gdufe.edu.cn/2026/1216/c4855a246845/page.htm) |
| [Guangdong University of Finance and Economics STEM Undergraduate Thesis](gdufe-stem-undergraduate-thesis) | Zotero 中文样式 | [教务处理工类本科毕业论文写作规范及格式模板](https://dlyhjjjxy.gdufe.edu.cn/2025/0515/c11532a219944/page.htm) |
| [Guangdong University of Finance and Economics Undergraduate Internship Log](gdufe-undergraduate-internship-log) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.gdufe.edu.cn/2026/1020/c4133a244199/page.htm) |
| [Guangdong University of Technology undergraduate graduation project and thesis](gdut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广东工业大学本科生毕业设计（论文）格式规范及样张](https://jwc.gdut.edu.cn/__local/7/47/04/DE5863E84842A35904A682C2BBC_FB62B53E_3ADEF2.pdf#page=16) |
| [Guangxi University Graduate Thesis](gxu-graduate-thesis) | `china-national-standard-gb-t-7714-2025-numeric` | [广西大学研究生手册暨导师手册（2026版）](https://yjsc.gxu.edu.cn/info/1054/4936.htm) |
| [Guangxi University of Science and Technology Undergraduate Thesis](gxust-regular-undergraduate-thesis) | Zotero 中文样式 | [科大教发〔2024〕32号 本科毕业设计（论文）规范](https://www.gxust.edu.cn/__local/2/F1/AC/A9347782250547D27D7030D44E1_9DAAA7FF_3541DF.pdf#page=1) |
| [Guangxi University Undergraduate Thesis](gxu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [广西大学本科生毕业设计（论文）基本规范要求](https://jwc.gxu.edu.cn/info/1418/3006.htm) |
| [Guangzhou City University of Technology Course Paper](gcut-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.gcut.edu.cn/2026/0828/c2235a213872/page.htm) |
| [Guangzhou College of Commerce Continuing Education Undergraduate Thesis Proposal](gcc-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [广州商学院高等学历继续教育本科毕业论文（设计）开题报告官方模板](https://cec.gcc.edu.cn/tzgg/ac285984222e4170b980e8e6c2fbcede.htm) |
| [Guangzhou College of Commerce Experiment Report Booklet](gcc-experiment-report-booklet) | `china-national-standard-gb-t-7714-2015-numeric` | [教务处公开附件5实验报告模板](https://jxc.gcc.edu.cn/sjjxyxqhz/sysxjx/5b292ec9c9f54907b4642b5d5cf5cd61.htm) |
| [Guangzhou Huali College Undergraduate Thesis](hualixy-undergraduate-thesis) | Zotero 中文样式 | [广州华立学院本科生毕业论文（设计）书写格式](https://www.hualixy.edu.cn/upload/jwc/contentmanage/article/file/2025/11/6dbde/202511111016539902.pdf#page=14) |
| [Guangzhou University master’s theses and doctoral dissertations](gzhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://yjsy.gzhu.edu.cn/jjy_files/xw5.pdf) |
| [Guangzhou University undergraduate theses and capstone reports](gzhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://maths.gzhu.edu.cn/info/1197/4281.htm) |
| [Guizhou Light Industry Technical College Graduation Project](gzqy-graduation-design) | `gb-t-7714-2015-numeric` | [贵州轻工职业技术学院毕业设计论文维护版](https://typst.app/universe/package/community-gzqy-thesis/) |
| [Guizhou University undergraduate thesis](gzu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [贵州大学本科生毕业论文（设计）撰写规范](https://aa.gzu.edu.cn/2025/0425/c795a249292/page.htm) |
| [Hainan Normal University Undergraduate Thesis](hainnu-undergraduate-thesis) | Zotero 中文样式 | [本科毕业论文（设计）管理办法（2024年修订）附件13–14](https://f.hainnu.edu.cn/2025/0115/20250115112512793.pdf#page=36) |
| [Hainan Normal University Undergraduate Thesis Proposal](hainnu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [海南师范大学本科毕业论文（设计）管理办法（2024年修订）附件5](https://f.hainnu.edu.cn/2025/0115/20250115112512793.pdf) |
| [Hainan Tropical Ocean University English-Language Undergraduate Thesis](hntou-english-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件6、16](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [Hainan Tropical Ocean University Undergraduate Thesis](hntou-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件6、14、15](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [Hainan Tropical Ocean University Undergraduate Thesis Interim Report](hntou-undergraduate-interim-report) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件5](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [Hainan Tropical Ocean University Undergraduate Thesis Proposal](hntou-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件4](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [Hainan University Graduate Thesis](hainanu-graduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学研究生学位论文撰写规范（修订）](https://gs.hainanu.edu.cn/__local/0/8B/C8/0541134A995A9BF2E36CF0819B6_5FD8A57D_2507F2.pdf) |
| [Hainan University Self-study Undergraduate Thesis](hainanu-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学继续教育学院：毕业论文（设计）排版打印格式](https://hd.hainanu.edu.cn/jxjy/info/1017/1488.htm) |
| [Hangzhou Dianzi University graduate thesis](hdu-graduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学研究生学位论文格式要求及2027年学位申请附件](https://grs.hdu.edu.cn/2026/1125/c13270a303193/page.htm) |
| [Hangzhou Dianzi University Information Engineering School Accounting and Business Administration Undergraduate Thesis](hziee-management-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [杭州电子科技大学信息工程学院2027届毕业设计（论文）附件1：财会系、工管系毕业论文模板](https://www.hziee.edu.cn/jwc/2026/0624/c335a31278/page.htm) |
| [Hangzhou Dianzi University Information Engineering School STEM Undergraduate Graduation Design](hziee-stem-undergraduate-design) | `gb-t-7714-2015-numeric` | [杭州电子科技大学信息工程学院2027届毕业设计（论文）附件1：理工类专业毕业设计模板](https://www.hziee.edu.cn/jwc/2026/0624/c335a31278/page.htm) |
| [Hangzhou Dianzi University undergraduate thesis and design at the ITMO Joint Institute](hdu-itmo-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://itmo.hdu.edu.cn/2026/0520/c12472a295625/page.htm) |
| [Hangzhou Dianzi University undergraduate thesis and design in Accounting](hdu-accounting-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://acc.hdu.edu.cn/2025/1027/c12799a286850/page.htm) |
| [Hangzhou Dianzi University undergraduate thesis at the School of Continuing Education](hdu-continuing-education-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://con.hdu.edu.cn/2026/1013/c12585a301404/page.htm) |
| [Harbin Engineering University Academic Thesis](hrbeu-academic-graduate-thesis) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学研究生学位论文撰写规范](https://yjsy.hrbeu.edu.cn/2026/0122/c11369a345500/page.htm) |
| [Harbin Engineering University continuing education undergraduate thesis](hrbeu-continuing-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育学士学位论文撰写规范](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [Harbin Engineering University Continuing Education Undergraduate Thesis Proposal and Assignment](hrbeu-continuing-undergraduate-proposal-assignment) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育本科毕业论文（设计）开题报告与任务书官方模板](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [Harbin Engineering University undergraduate thesis](hrbeu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学本科撰写规范与本科 LaTeX 参考版式](https://github.com/Li-Wenhui/HeuThesis/tree/001958a57847d43d2cf486f33ccc48e72a10ba41) |
| [Harbin Institute of Technology Humanities and Social Sciences doctoral dissertation](hit-doctor-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology Humanities and Social Sciences master’s thesis](hit-master-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology STEM doctoral dissertation](hit-doctor-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology STEM master’s thesis](hit-master-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Medical University master’s theses and doctoral dissertations](hrbmu-graduate-thesis) | Zotero 中文样式 | [哈尔滨医科大学研究生学位论文撰写指南与当期答辩通知](https://yjsy.hrbmu.edu.cn/info/1030/3555.htm) |
| [Harbin University of Science and Technology Continuing Education Undergraduate Thesis and Design](hrbust-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨理工大学高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://jxjy.hrbust.edu.cn/2026/1202/c110a109846/page.htm) |
| [Harbin University of Science and Technology Continuing Education Undergraduate Thesis Assignment and Proposal](hrbust-continuing-undergraduate-project-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨理工大学高等学历继续教育本科毕业论文任务书与开题报告官方模板](https://jxjy.hrbust.edu.cn/2026/1202/c110a109846/page.htm) |
| [HATU Undergraduate Thesis and Design](hatu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖南应用技术学院教务处：本科毕业设计（论文）撰写规范及参考格式](https://jwc.hatu.edu.cn/main/upload/202510/16/202510161721102342.pdf#page=33) |
| [HATU Undergraduate Thesis Proposal](hatu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南应用技术学院教务处：毕业设计（论文）工作手册附件5](https://jwc.hatu.edu.cn/main/upload/202510/16/202510161721102342.pdf#page=47) |
| [HBFS English Undergraduate Thesis](hbfs-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [湖北经济学院法商学院文法系正式论文模板，附件7](https://www.hbfs.edu.cn/wyx/81/48/c6864a360776/pagem.htm) |
| [HBFS English Undergraduate Thesis Proposal](hbfs-english-undergraduate-proposal) | `gb-t-7714-2015-author-date` | [湖北经济学院法商学院文法系2026附件3、4](https://www.hbfs.edu.cn/wyx/81/48/c6864a360776/pagem.htm) |
| [HBFS Graduation Internship Report](hbfs-internship-report) | `gb-t-7714-2015-numeric` | [湖北经济学院法商学院文法系：2027届毕业实习附件2](https://www.hbfs.edu.cn/wyx/be/fb/c6864a376571/pagem.htm) |
| [Hebei Normal University Business School Undergraduate Thesis Proposal](hebtu-business-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [官方本科开题报告书 Word 样张](https://sxy.hebtu.edu.cn/a/2025/10/24/4B336DB2EF5849AD917ED149975F1E18.html) |
| [Hebei Normal University Chinese Literature Undergraduate Thesis](hebtu-literature-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [文学院本科生毕业论文格式及相关规范](https://wxy.hebtu.edu.cn/a/2022/05/19/51BF16C46EA84303A6E73B5B7E1DFD15.html) |
| [Hebei Normal University of Science and Technology Animal Science Laboratory Report](hevttc-animal-science-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://dkxy.hevttc.edu.cn/info/1093/1983.htm) |
| [Hebei Normal University Physical Education Graduate Thesis Proposal](hebtu-physical-education-graduate-proposal) | `gb-t-7714-2015-numeric` | [2026—2027学年体育学院博士、硕士共用开题报告Word](https://tyxy.hebtu.edu.cn/a/2026/10/26/400A1C51D0E74D7B918A394D123B901E.html) |
| [Hebei North University Undergraduate Thesis](hebeinu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [校本科毕业论文管理办法：附件7、8和15](https://jwc.hebeinu.edu.cn/upload/file/20250104/1735973579624434.pdf#page=40) |
| [Hebei North University Undergraduate Thesis Proposal](hebeinu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校本科毕业论文手册原样](https://jwc.hebeinu.edu.cn/upload/file/20250104/1735973579624434.pdf#page=17) |
| [Hebei University of Technology graduate thesis](hebut-graduate-thesis) | Zotero 中文样式 | [河北工业大学研究生学位论文写作指南](https://yjs.hebut.edu.cn/xwgz/glwj3/xfwj/38471bdf947b4049b1ae3f4f1abf7748.htm) |
| [Hebei University of Technology MPA thesis](hebut-mpa-thesis) | Zotero 中文样式 | [河北工业大学公共管理硕士学位论文写作指南](https://mpa.hebut.edu.cn/tzgg/665a8e53c7f1402f822f3fee576bd8ab.htm) |
| [Hebei University of Technology undergraduate thesis](hebut-undergraduate-thesis) | Zotero 中文样式 | [河北工业大学统招本科毕业设计（论文）写作指南与模板](https://github.com/Kylin233333/HEBUT-Thesis-new/tree/35851787cb82137e442ff6469178adc391d5e8d7) |
| [Hefei University of Technology course design report](hfut-course-design-report) | `gb-t-7714-2015-numeric` | [清单指定的合肥工业大学学生维护版式](https://typst.app/universe/package/modern-hfut-report/) |
| [Hefei University of Technology graduate thesis](hfut-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学研究生学位论文写作规范](https://xwgl.hfut.edu.cn/info/1006/1017.htm) |
| [Hefei University of Technology undergraduate thesis and design](hfut-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学本科毕业设计（论文）工作实施细则](https://maths.hfut.edu.cn/info/1065/4439.htm) |
| [Henan Agricultural University Undergraduate Thesis](henau-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南农业大学：本科学位论文撰写格式、打印要求](https://xinxi.henau.edu.cn/__local/F/3D/58/1C05BDFF599E61D79D1E357F3BA_96B29535_9D85F.pdf?e=.pdf#page=1) |
| [Henan Normal University Undergraduate English Linguistics Thesis](htu-english-linguistics-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院《本科毕业论文模板（语言学方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan Normal University Undergraduate English Literature Thesis](htu-english-literature-undergraduate-thesis) | `modern-language-association` | [河南师范大学外国语学院《本科毕业论文模板（文学方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan Normal University Undergraduate English Teaching Research Thesis](htu-english-action-research-undergraduate-thesis) | `apa` | [河南师范大学外国语学院《本科毕业论文模板（教学研究方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan Normal University Undergraduate French Thesis](htu-french-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南师范大学外国语学院《本科毕业论文模板（法语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan Normal University Undergraduate Japanese Thesis](htu-japanese-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南师范大学外国语学院《本科毕业论文模板（日语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan Normal University Undergraduate Russian Thesis](htu-russian-undergraduate-thesis) | `gb-t-7714-2015-note` | [河南师范大学外国语学院《本科毕业论文模板（俄语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan Normal University Undergraduate Thesis Proposal](htu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [河南师范大学教务处：2027届本科毕业论文（设计）工作通知附件1](https://www.htu.edu.cn/teaching/2026/0917/c3251a404656/page.htm) |
| [Henan Normal University Undergraduate Translation Practice Thesis](htu-translation-practice-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院：《翻译专业本科毕业论文模板》，2026年4月](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [Henan University Mathematics and Statistics undergraduate thesis](henu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学数学与统计学院本科生论文格式规范要求（5.7补充终版）](https://github.com/Icey-One/HENU-Bachelor-LaTeX-Template/blob/main/本科生论文格式规范要求(5.7补充终版).pdf) |
| [Henan University Physics and Electronics undergraduate thesis](henu-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学物理与电子学院学士学位论文撰写规范](https://github.com/davidgao666/HedaBachelorTemplate/blob/master/河南大学物理与电子学院-学士学位论文撰写规范.pdf) |
| [Hengyang Normal University Master’s Thesis](hynu-masters-thesis) | `chinese-gb7714-2005-numeric` | [衡阳师范学院硕士研究生学位论文撰写规范（2026）](https://msxy.hynu.edu.cn/info/1198/3594.htm) |
| [Hereditas (Beijing) Chinese submission](hereditas-beijing-cn-submission) | `elsevier-vancouver` | [《遗传》编辑部论文模板](https://www.chinagene.cn/CN/column/column81.shtml) |
| [Hexi University Economics and Management Undergraduate Thesis](hxu-economics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [经济管理学院本科生毕业论文（设计）撰写规范与要求（2024年4月修订）](https://jgxy.hxu.edu.cn/info/1178/3245.htm) |
| [HICSS Submission and Proceedings Paper](hicss-proceedings) | `apa` | [HICSS Author Instructions and Initial/Final Format Specifications](https://hicss.hawaii.edu/authors/) |
| [HKU Literary and Cultural Studies MA Dissertation](hku-malcs-dissertation) | `modern-language-association` | [HKU MALCS Guidelines on the Presentation of Dissertations](https://complit.hku.hk/malcs/download/Guidelines%20on%20the%20Presentation%20of%20Dissertation%20Portfolio%20Individual%20Project.pdf) |
| [HKUST MPhil and PhD Thesis](hkust-research-postgraduate-thesis) | `apa` | [HKUST Graduate School: Guidelines on Thesis Preparation](https://fytgs.hkust.edu.hk/academics/Academic-Regulations-and-Requirements/Handbook-for-Research-Postgraduate-Studies/guidelines-thesis-preparation) |
| [HNCU Undergraduate Project Proposal](hncu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南城市学院教务处：学生毕业设计（论文）开题报告书](https://jwc.hncu.edu.cn/info/1114/1861.htm) |
| [HNFNU Computing Course Design Report](hnfnu-computing-course-design-report) | `gb-t-7714-2015-numeric` | [湖南第一师范学院计算机学院：课程设计管理规定附录写作规范](https://itd.hnfnu.edu.cn/info/1068/2377.htm) |
| [HNGM Grain Engineering Internship Report](hngm-grain-internship-report) | `gb-t-7714-2015-numeric` | [河南工业贸易职业学院粮食工程学院：岗位实习报告撰写格式](https://www.hngm.edu.cn/lsgcxy/info/1061/1706.htm) |
| [HNIT Undergraduate Thesis Proposal](hnit-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南工学院教务处：2027届及后期开题报告附表二](https://www.hnit.edu.cn/jwc/info/1064/12245.htm) |
| [Hohai University graduate thesis](hhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [河海大学学位论文编写格式规定及最新版学术与专业学位模板](https://hyxy.hhu.edu.cn/2021/0512/c15617a223494/page.htm) |
| [Hohai University undergraduate thesis (science and engineering)](hhu-undergraduate-stem) | Zotero 中文样式 | [河海大学本科毕业设计（论文）基本规范（理工科）及正式附件](https://hyxy.hhu.edu.cn/_upload/article/files/ae/77/2b8ef6ef424089223af47de3c858/2985c7ba-3b82-4045-9dd1-9f8dffbb3ca2.pdf) |
| [Hong Kong Polytechnic University RPg Thesis](polyu-rpg-thesis) | `apa` | [PolyU 2026/27 RPG Handbook – Regulations on Format and Presentation](https://www.polyu.edu.hk/gs/rpghandbook/ref-regulations-format-thesis/) |
| [HPCA 2027 Research Submission](hpca-2027-research) | `springer-lecture-notes-in-computer-science-alphabetical` | [HPCA 2027 official formatting guidelines and sample manuscript](https://conf.researchr.org/track/hpca-2027/hpca-2027-main-conference/) |
| [Huaihua Vocational & Technical College position internship report](hhvtc-vocational-position-internship-report) | `gb-t-7714-2015-numeric` | [教务处《岗位实习手册》第46–48页学生岗位实习报告](https://jwc.hhvtc.com.cn/column/zlxz/content/1523407448825914.shtml) |
| [Huaihua Vocational & Technical College weekly and monthly internship reports](hhvtc-vocational-position-internship-periodic) | `gb-t-7714-2015-numeric` | [教务处《岗位实习手册》第16页和第40页岗位实习周报表及月报表](https://jwc.hhvtc.com.cn/column/zlxz/content/1523407448825914.shtml) |
| [Huanghe Jiaotong University continuing-education vocational internship report](zjtu-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [黄河交通学院继续教育学院2026届高起专毕业通知附件1](https://jxjyxy.zjtu.edu.cn/content/ggtz/202601/1247.html) |
| [Huangshan University School of Economics and Management Graduation Internship Report](hsu-economics-management-graduation-internship-report) | `gb-t-7714-2025-numeric` | [黄山学院经济管理学院2027届毕业实习工作方案：附件4毕业实习报告](https://jg.hsu.edu.cn/2026/1026/c3693a218087/page.psp) |
| [Huaqiao University undergraduate thesis](hqu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华侨大学普通本科毕业论文工作管理办法与现行封面](https://jwc.hqu.edu.cn/info/1147/32144.htm) |
| [Huazhong Agricultural University Bachelor’s Thesis](hzau-undergraduate-thesis) | Zotero 中文样式 | [华中农业大学学位（毕业）论文撰写规范（自然科学类）、学校本科工作手册](https://bksy.hzau.edu.cn/info/1043/4504.htm) |
| [Huazhong University of Science and Technology academic graduate thesis](hust-academic-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [华中科技大学研究生院 校研〔2009〕39号撰写规定](https://gs.hust.edu.cn/info/1022/1027.htm) |
| [Hubei University of Medicine Undergraduate Thesis Proposal](hbmu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖北医药学院本科毕业论文工作管理办法附件2](https://dylcxy.hbmu.edu.cn/_upload/article/files/1e/5c/788ed8a347b7927763021192fecb/cec8f407-e104-4bfc-9558-bd05d1c309a5.pdf#page=5) |
| [humanities and social sciences professional master’s thesis proposals at Quanzhou Normal University](qztc-humanities-professional-masters-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [泉州师范学院2026年硕士学位论文开题报告附件1](https://www.qztc.edu.cn/yjsc/_t62/2026/1016/c1506a295921/page.htm) |
| [Hunan Institute of Engineering 2026 Standard STEM Undergraduate Thesis](hnie-2026-regular-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [XurongLiu：按湖南工程学院2026届非卓越理工原规范编写的LaTeX模板](https://github.com/XurongLiu/HNIE-Thesis-LaTeX-Template) |
| [Hunan Normal University Natural Sciences graduate thesis](hunnu-natural-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [Hunan Normal University Social Sciences graduate thesis](hunnu-social-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [Hunan SANY Polytechnic College vocational graduation design](sany-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [教务处2026届毕业设计标准（机电一体化技术专业、应用英语专业）含成果真样](https://jwc.sanyedu.com/html/jwc/shijianjiaoxue/biyesheji/2102922582103265281.html) |
| [Hunan University of Science and Technology innovation training application](hnust-innovation-training-application) | `gb-t-7714-2015-numeric` | [湖南科技大学2026大学生创新创业训练计划申报与结题官方通知](https://cxcyxy.hnust.edu.cn/cxcysj/dxscxcyxljh/75a78e7dce424ebc8e6fa6c61cb4cea7.htm) |
| [Hunan University of Science and Technology innovation training final report](hnust-innovation-training-final) | `gb-t-7714-2015-numeric` | [湖南科技大学2026大学生创新创业训练计划申报与结题官方通知](https://cxcyxy.hnust.edu.cn/cxcysj/dxscxcyxljh/75a78e7dce424ebc8e6fa6c61cb4cea7.htm) |
| [Hunan University of Technology and Business Academic Year or Course Report](hutb-academic-year-course-report) | `gb-t-7714-2015-numeric` | [湖南工商大学教务处：学年论文（课程设计）格式规范](https://jwc.hutb.edu.cn/xzzx/sjjx1/content_64566) |
| [Hunan University of Technology and Business Continuing Education Bachelor’s Thesis](hutb-continuing-undergraduate-degree-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南工商大学高等学历继续教育本科毕业生学士学位论文官方模板与撰写规范](https://sce.hutb.edu.cn/xxzx/xjxw/content_79009) |
| [Hunan University of Technology and Business Continuing Education Bachelor’s Thesis Proposal](hutb-continuing-undergraduate-degree-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南工商大学高等学历继续教育本科毕业生学士学位论文开题报告官方模板](https://sce.hutb.edu.cn/xxzx/xjxw/content_79009) |
| [Hunan University of Technology and Business Undergraduate Internship Report](hutb-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [湖南工商大学教务处：毕业、认知实习报告规范及原样](https://jwc.hutb.edu.cn/tzgg/content_65890) |
| [Hunan University of Technology and Business Undergraduate Thesis](hutb-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖南工商大学本科生毕业论文管理规范汇总及撰写样式](https://pjb.hutb.edu.cn/zljk/zlbz/content_83887) |
| [Hunan University of Technology and Business Undergraduate Thesis Proposal](hutb-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南工商大学本科毕业论文管理规范汇总：毕业论文（设计）开题报告](https://pjb.hutb.edu.cn/zljk/zlbz/content_83887) |
| [Hunan University professional master’s thesis](hnu-professional-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学研究生学位论文或实践成果撰写规范](https://arch.hnu.edu.cn/info/1339/5544.htm) |
| [Hunan University STEM undergraduate thesis](hnu-stem-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学本科毕业论文大理类撰写规范与样张](https://github.com/XayahSuSuSu/Latex-HNUThesisTemplate/tree/a8ccd793c18f2ecd735bd7741b21603dab044155/specification) |
| [Hunan Vocational College of Art graduation project midterm report](arthn-vocational-graduation-midterm-report) | `gb-t-7714-2015-numeric` | [艺教通〔2025〕026号校教务处 2026 届高职毕业设计通知附件 10](https://jwc.arthn.com/2025_11/07_12/content-39507.html) |
| [Hunan Vocational College of Art graduation project portfolio](arthn-vocational-graduation-project-materials) | `gb-t-7714-2015-numeric` | [艺教通〔2025〕026号校教务处 2026 届高职毕业设计通知附件 3-6](https://jwc.arthn.com/2025_11/07_12/content-39507.html) |
| [HUST computer science course design report](hust-cs-course-design-report) | `gb-t-7714-2015-numeric` | [清单指定的学生维护版式 modern-hust-cs-report](https://typst.app/universe/package/modern-hust-cs-report/) |
| [Huzhou College Undergraduate Thesis](hzuc-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖州学院2027届毕业论文工作材料：校发规范及过程材料模板](https://jwc.zjhzu.edu.cn/2026/1028/c1804a45986/page.htm) |
| [Huzhou College Undergraduate Thesis Proposal](hzuc-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [湖州学院2027届毕业论文工作材料：校发规范及过程材料模板](https://jwc.zjhzu.edu.cn/2026/1028/c1804a45986/page.htm) |
| [Huzhou University Undergraduate Internship Report](hzuc-undergraduate-internship-report) | `gb-t-7714-2025-numeric` | [湖州学院教务处2027届本科毕业实习材料，附件7《湖州学院本科生毕业实习报告》Word](https://jwc.zjhzu.edu.cn/2026/1125/c669a46967/page.htm) |
| [Hydrometallurgy of China Submission](hydrometallurgy-of-china-cn-submission) | `chinese-gb7714-2005-numeric` | [《湿法冶金》编辑部2026-11官方投稿模板](https://sfyj.cbpt.cnki.net/portal) |
| [ICALP 2027 Track A Anonymous Submission](icalp-2027-track-a-review) | `ieee` | [ICALP 2027 Track A Submission Guidelines](https://2027.icalp.org/track-a/) |
| [ICIS 2026 Conference Paper](icis-2026-conference-paper) | `apa` | [ICIS 2026 official initial submission and camera-ready revision templates](https://icis2026.aisconferences.org/submissions/paper-templates-pcs-guide-for-authors/) |
| [ICLR 2027 Conference Paper](iclr-2027) | `apa` | [ICLR 2027 official author guidelines and conference author kit](https://iclr.cc/Conferences/2027/AuthorGuidelines) |
| [ICML 2027 Conference Paper](icml-2027) | `apa` | [ICML 2027 Author Instructions and official style package](https://icml.cc/Conferences/2027/AuthorInstructions) |
| [IEEE Access two-column manuscript](ieee-access) | `ieee` | [IEEE Access Guide and official Word template](https://ieeeaccess.ieee.org/authors/preparing-your-article/) |
| [IEEE Computer Society Two-Column Conference Submission](ieee-compsoc-conference) | `ieee` | [IEEE S&P 2027 call and required IEEEtran 1.8b Computer Society format](https://sp2027.ieee-security.org/cfpapers.html) |
| [IEEE ICASSP Two-Column Manuscript](icassp-spconf-conference) | `ieee` | [IEEE ICASSP 2027 official paper kit](https://cmsworkshops.com/ICASSP2027/TempDev/papers/paper_kit.php) |
| [IEEE ICME 2027 conference paper](ieee-sps-ieeeconf-icme) | `ieee` | [ICME 2027 Initial Author Instructions and IEEE SPS conference template](https://2027.ieeeicme.org/authors/initial-author-instructions) |
| [IEEE VGTC TVCG Journal Track Full Paper](ieee-vgtc-tvcg-journal-track) | `ieee` | [IEEE VGTC TVCG Journal Track formatting guidelines](https://tc.computer.org/vgtc/publications/journal/) |
| [IEEE VIS 2027 VGTC Conference Short Paper](ieee-vis-vgtc-short) | `association-for-computing-machinery` | [IEEE VIS 2027 Short Papers and VGTC Conference Formatting Guidelines](https://ieeevis.org/year/2027/info/call-participation/shortpapers/) |
| [IEEE/CVF Computer Vision Paper](cvf-conference-paper) | `ieee` | [CVPR 2027 official author kit and guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) |
| [IEEEtran Single-Column Draft Manuscript](ieee-draftclsnofoot) | `ieee` | [IEEEtran official class and author guide](https://www.michaelshell.org/tex/ieeetran/) |
| [IEEEtran Two-Column Conference Manuscript](ieee-conference) | `ieee` | [IEEE Author Center conference templates and IEEEtran conference class](https://conferences.ieeeauthorcenter.ieee.org/write-your-paper/authoring-tools-and-templates/) |
| [IFAC Technical Meeting Paper](ifac-technical-meeting-paper) | `elsevier-harvard` | [IFAC official technical meeting Author Guide and ifacconf package](https://ifac-control.org/conferences/author-guide/) |
| [IJCAI-27 Conference Manuscript](ijcai-27) | `elsevier-harvard` | [IJCAI 2027 official author kit](https://ijcai.org/authors_kit/) |
| [IJIMAI Research Article](ijimai-research-article-submission) | `ieee` | [IJIMAI official author guidelines and Typst article layout](https://drupal.ijimai.org/journal/author-guidelines) |
| [Imperial College London Research Degree Thesis](imperial-research-degree-thesis) | `apa` | [Imperial College Research Degrees Thesis Submission Checklist](https://www.imperial.ac.uk/media/imperial-college/administration-and-support-services/registry/academic-governance/public/academic-policy/research-degree-examinations/Thesis-Submission-Checklist.pdf) |
| [Inner Mongolia Arts University Undergraduate Creative Proposal](imac-undergraduate-creative-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://jwc.imac.edu.cn/u/cms/www.jwc/202310/181520546nzg.pdf#page=17) |
| [Inner Mongolia Arts University Undergraduate Thesis Proposal](imac-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://jwc.imac.edu.cn/u/cms/www.jwc/202310/181520546nzg.pdf#page=11) |
| [Inner Mongolia University of Technology Undergraduate Thesis or Graduation Design](imut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教字〔2019〕47号《本科生毕业设计说明书（论文）撰写规范（修订）》](https://jwch.imut.edu.cn/info/1038/1978.htm) |
| [Inner Mongolia University undergraduate thesis](imu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [内大教字〔2024〕98号附件1：内蒙古大学本科毕业论文（设计）撰写规范](https://uaa.imu.edu.cn/info/1029/1235.htm) |
| [Inner Mongolia University Undergraduate Thesis Proposal Form](imu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://uaa.imu.edu.cn/__local/A/4C/6D/22FE1372B2FD6DF3F68CEB676CA_D07086E2_EE658.pdf#page=15) |
| [Institute of Disaster Prevention Undergraduate Thesis or Graduation Design](cidp-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处2026届毕设通知附件及撰写规范](https://dean.cidp.edu.cn/info/1040/8164.htm) |
| [International Journal of Theoretical and Applied Finance Manuscript](world-scientific-ijtaf-submission) | `chicago-author-date` | [World Scientific: IJTAF instructions for typesetting manuscripts](https://worldscientific.com/sda/1037/ws-ijtaf.pdf) |
| [Interspeech 2027 conference paper](interspeech-2027) | `ieee` | [Interspeech 2027 Paper Kit and author instructions](https://interspeech2027.org/for_authors/prepare-a-submission/) |
| [IOP Publishing journal LaTeX manuscript](iop-journal-latex) | `institute-of-physics-numeric` | [IOP Publishing iopjournal template (publisher-authored Overleaf sample)](https://www.overleaf.com/latex/templates/template-for-iop-publishing-journals/dbftskdgszdz) |
| [JACoW Conference Paper](jacow-proceedings-paper) | `ieee` | [JACoW Author Templates and Style Guides](https://www.jacow.org/Authors/Templates) |
| [JAIR Research Article Submission](jair-research-article-submission) | `chicago-author-date` | [JAIR current Author Kit and manuscript submission rules](https://jair.org/index.php/jair/about/submissions#formatting-submission) |
| [JAMA Original Investigation Submission](jama-original-investigation-submission) | `american-medical-association` | [JAMA Instructions for Authors](https://jamanetwork.com/journals/jama/pages/instructions-for-authors/) |
| [Jiangnan University School of Design Undergraduate Thesis](jiangnan-design-school-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江南大学设计学院毕业论文（设计）模板](https://sodcn.jiangnan.edu.cn/info/1020/2327.htm) |
| [Jiangsu Maritime Institute business school internship report](jmi-business-vocational-internship-report) | `gb-t-7714-2015-numeric` | [江苏海事职业技术学院经济管理学院2026届岗位实习通知附件7](https://jg.jmi.edu.cn/a2/60/c1629a107104/page.htm) |
| [Jiangsu Maritime Institute innovation school internship report](jmi-innovation-vocational-internship-report) | `gb-t-7714-2015-numeric` | [江苏海事职业技术学院创新创业学院2027届实习通知附件13](https://scxy.jmi.edu.cn/bc/f7/c3909a113911/page.htm) |
| [Jiangsu University Master’s and Doctoral Thesis](jsu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江苏大学研究生院研究生学位论文撰写格式要求](https://yjsy.ujs.edu.cn/__local/C/84/B8/DC94BB722F487D557358252B146_2EC72683_4DEDB.pdf) |
| [Jiangsu University of Science and Technology graduate thesis](just-graduate-thesis) | Zotero 中文样式 | [江苏科技大学研究生院学位论文撰写要求及格式规范](https://yjsb.just.edu.cn/2014/0510/c7143a67880/page.htm) |
| [Jiangsu University of Science and Technology STEM Undergraduate Thesis](just-stem-undergraduate) | Zotero 中文样式 | [江苏科技大学本科毕业设计（论文）撰写规范（理工类）与维护样稿](https://github.com/huangwb8/ChineseResearchLaTeX/issues/40) |
| [Jiangsu Vocational Institute of Architectural Technology continuing education internship report](jsviat-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [终身教育学院2026年专科实习报告撰写要求及附件 Word](https://cjxy.jsviat.edu.cn/_t32/2026/0114/c665a151582/page.htm) |
| [Jiangxi University of Chinese Medicine Laboratory Report](jxutcm-laboratory-report) | `gb-t-7714-2015-numeric` | [江西中医药大学教务处：实验教学管理规定附件4](https://jwc.jxutcm.edu.cn/__local/B/96/F5/F6487349B282885EBA43B523539_51B220AF_11E706.pdf#page=11) |
| [Jiangxi University of Engineering Undergraduate Laboratory Report](jxue-undergraduate-lab-report) | `gb-t-7714-2015-numeric` | [江西工程学院实验实训中心：实验教学资料工作标准及附件1](https://sysxzx.jxue.edu.cn/2026/0119/c527a44115/page.htm) |
| [Jiangxi University of Finance and Economics master’s thesis](jxufe-master-thesis) | `folia-morphologia` | [江西财经大学博士、硕士学位论文撰写规范](https://grs.jxufe.edu.cn/news-show-3761.html) |
| [Jiangxi University of Science and Technology Undergraduate Proposal](jxust-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [江西理工大学2026届毕业论文（设计）相关表格（所附学校原件附件3）](https://github.com/huangwb8/ChineseResearchLaTeX/issues/49) |
| [Jiangxi University of Science and Technology Undergraduate Thesis](jxust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西理工大学2026届毕业论文（设计）学校原件（附件5、6）](https://github.com/huangwb8/ChineseResearchLaTeX/issues/49) |
| [Jilin Agricultural University Graduate Thesis](jlau-graduate-thesis) | `gb-t-7714-2015-numeric` | [吉林农业大学研究生学位论文写作规范（2026年1月）](https://tdxl.jlau.edu.cn/article/FIEL0Tsy4j) |
| [Jilin International Studies University Chinese Studies Undergraduate Thesis Proposal](jisu-chinese-studies-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [吉林外国语大学汉学院本科毕业论文指导手册，附件五](https://jyxy.jisu.edu.cn/__local/E/3C/C4/1311C5171E9C5E11685B2C06FD4_28BD9369_E316E.pdf#page=39) |
| [Jilin University Basic Biology Laboratory Report](jlu-basic-biology-lab-report) | `gb-t-7714-2015-numeric` | [吉林大学生物基础国家级实验教学示范中心《学生实验报告要求》](https://swzx.jlu.edu.cn/info/1007/5739.htm) |
| [Jilin University Master’s Thesis](jlu-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [吉林大学研究生院学位论文撰写及装帧规范](https://yjsy.jlu.edu.cn/xzzq.htm) |
| [Jinan University Graduate Course Paper](jnu-graduate-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [暨南大学艺术学院2026研究生课程论文模板及撰写格式](https://arts.jnu.edu.cn/2026/0528/c10801a856291/page.htm) |
| [Jinan University graduate thesis](jnu-graduate-thesis) | Zotero 中文样式 | [暨南大学研究生学位论文格式要求及硕博士首页样式](https://gs.jnu.edu.cn/2016/0419/c11870a131006/page.psp) |
| [Jinan University School of Liberal Arts Teaching Practicum Report](jnu-teacher-education-practicum-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [Jinan University School of Liberal Arts Weekly Teaching Practicum Log](jnu-teacher-education-practicum-weekly-log) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [Jinan University self-study examination undergraduate thesis](jnu-self-exam-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2026年下半年自学考试本科毕业论文格式规范（附件8）](https://jyxy.jnu.edu.cn/2026/0409/c28105a853255/page.htm) |
| [Jinan University Teacher Education Internship Lesson Design](jnu-teacher-education-lesson-design) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [Jinan University Undergraduate Laboratory Report (A4 portrait)](jnu-undergraduate-laboratory-report-a4) | `china-national-standard-gb-t-7714-2015-numeric` | [暨南大学教务处本科实验报告专用纸（A4 纵向）](https://jwc.jnu.edu.cn/2021/0313/c6758a601041/page.htm) |
| [Jinan University undergraduate thesis](jnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2027届本科毕业论文撰写规范及原始模板](https://zhjw.jnu.edu.cn/2026/1102/c7164a865867/page.htm) |
| [JMLR Research Article Submission](jmlr-research-article-submission) | `chicago-author-date` | [JMLR formatting instructions and official jmlr2e manuscript source](https://jmlr.org/format/format.html) |
| [Journal of Algebra and Its Applications Manuscript](world-scientific-jaa-submission) | `springer-mathphys-brackets` | [World Scientific official Journal of Algebra and Its Applications LaTeX layout instructions](https://worldscientific.com/sda/1037/ws-jaa.pdf) |
| [Journal of Applied Sciences Submission](journal-of-applied-sciences-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《应用科学学报》编辑部投稿规范与模板](https://www.jas.shu.edu.cn/CN/column/item602.shtml) |
| [Journal of Beihang University Submission](journal-beihang-university-cn-submission) | `gb-t-7714-2015-numeric` | [《北京航空航天大学学报》编辑部征稿简则](https://bhxb.buaa.edu.cn/Journalx_bhxb/basicinfo/viewHtmlFile.action?id=8) |
| [Journal of Beijing Sport University Submission](beijing-sport-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《北京体育大学学报》官方投稿须知](https://bjtd.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [Journal of Building Structures Chinese Submission](journal-building-structures-cn-submission) | `gb-t-7714-2015-numeric` | [《建筑结构学报》论文排版要求及附载模板](https://files.sciconf.cn/upload/file/20240617/20240617141407_32950.pdf) |
| [Journal of Central South University (Science and Technology) Submission](central-south-university-natural-science-cn-submission) | Zotero 中文样式 | [《中南大学学报（自然科学版）》来稿须知](https://tougao.csu.edu.cn/journalx_xb/basicinfo/viewHtmlFile.action?id=8) |
| [Journal of China Coal Society Submission](journal-of-china-coal-society-submission) | `gb-t-7714-2015-numeric` | [《煤炭学报》编辑部投稿须知](https://mtxb.cbpt.cnki.net/EditorB2N/PromptPageInfo.aspx?c=1&t=v) |
| [Journal of Chinese Information Processing Submission](jcip-cn-submission) | Zotero 中文样式 | [中文信息学报正刊投稿模板与2026参考文献规范](https://jcip.cipsc.org.cn/download-center) |
| [Journal of Computer Applications initial PDF submission](joca-cn-pdf-initial-submission) | Zotero 中文样式 | [《计算机应用》正刊 2026 作者投稿模板](https://www.joca.cn/CN/column/column9.shtml) |
| [Journal of Computer Research and Development submission](crad-cn-submission) | Zotero 中文样式 | [《计算机研究与发展》编辑部正刊模板](https://crad.ict.ac.cn/ziliaoxiazai) |
| [Journal of Computer-Aided Design & Computer Graphics manuscript](jcad-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [编辑部论文写作模板与投稿指南](https://www.jcad.cn/news/185) |
| [Journal of Cryptologic Research Chinese Submission](jcr-cryptologic-research-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《密码学报》当前投稿须知及同版中文 LaTeX 样张](https://www.jcr.cacrnet.org.cn/CN/column/column10.shtml) |
| [Journal of Data Acquisition and Processing Chinese Submission](data-acquisition-and-processing-cn-submission) | `gb-t-7714-2015-numeric` | [编辑部：英文长摘要、关键词及 Highlights 写作提示](https://sjcj.nuaa.edu.cn/sjcjycl/news/view/20260317090452001) |
| [Journal of Donghua University (Natural Science) Submission](donghua-university-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [东华大学学报（自然科学版）编辑部《稿件模板2026》](https://dhdz.cbpt.cnki.net/portal) |
| [Journal of Electronics & Information Technology Review Submission](jeit-cn-review-submission) | `gb-t-7714-2015-numeric` | [《电子与信息学报》编辑部投稿指南和投稿细则](https://www.jeit.ac.cn/news/zhinan.htm) |
| [Journal of Financial Research Submission](journal-financial-research-cn-double-blind-submission) | Zotero 中文样式 | [《金融研究》编辑部投稿体例](https://www.jryj.org.cn/CN/column/column3.shtml) |
| [Journal of Harbin Institute of Technology Chinese Submission](journal-of-hit-cn-submission) | `gb-t-7714-2015-numeric` | [哈尔滨工业大学学术期刊中心：《哈尔滨工业大学学报》投稿要求](https://jc.hit.edu.cn/2023/1201/c18701a335738/page.htm) |
| [Journal of Henan Agricultural University Submission](henan-agricultural-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《河南农业大学学报》编辑部投稿稿格式模板](https://nnxb.cbpt.cnki.net/portal) |
| [Journal of Henan Normal University (Natural Science Edition) submission](htu-natural-science-journal-submission) | `gb-t-7714-2015-numeric` | [《河南师范大学学报（自然科学版）》投稿需知](https://www.htu.edu.cn/nature/tgxz/list.htm) |
| [Journal of Henan University of Science and Technology (Natural Science) Submission](haust-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [《河南科技大学学报（自然科学版）》编辑部投稿稿格式模板](https://lygx.cbpt.cnki.net/portal/journal/portal/client/news/LYGX_98b47930-5e45-4f40-8d24-47949651169e) |
| [Journal of Henan University of Technology (Social Science Edition) Submission](haut-journal-social-sciences-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《河南工业大学学报（社会科学版）》编辑部投稿稿格式模板](https://zzgz.cbpt.cnki.net/portal/journal/portal/client/download/zzgz_31c34a3d-9f23-4456-80ca-f5001b2a0180) |
| [Journal of Image and Graphics Manuscript](cjig-cn-submission) | Zotero 中文样式 | [《中国图象图形学报》现行撰稿要求与官方2026体例](https://www.cjig.cn/zh/info/13448/) |
| [Journal of Infrared and Millimeter Waves manuscript](jimw-cn-submission) | Zotero 中文样式 | [《红外与毫米波学报》编辑委员会征稿简则](https://journal.sitp.ac.cn/hwyhmb/hwyhmbcn/site/menu/20090104132528001) |
| [Journal of Integrated Circuits and Embedded Systems Submission](journal-integrated-circuits-embedded-systems-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《集成电路与嵌入式系统》编辑部正式投稿稿模板](https://jices.buaa.edu.cn/xzzx.htm) |
| [Journal of Jilin University (Engineering and Technology Edition) Submission](jilin-university-engineering-journal-cn-submission) | Zotero 中文样式 | [《吉林大学学报（工学版）》编辑部公开稿约和稿件模板](https://xbgxb.jlu.edu.cn/cn/newsInfo/597/0) |
| [Journal of Library Science in China Submission](journal-library-science-china-cn-submission) | `gb-t-7714-2015-numeric` | [《中国图书馆学报》编辑部投稿指南](https://www.jlis.cn/jtlsc/ch/first_menu.aspx?parent_id=20080416210958001) |
| [Journal of Management Information Systems Submission](jmis-research-submission) | `journal-of-management-information-systems` | [Journal of Management Information Systems Information for Contributors](https://www.jmis-web.org/info-for-contributors) |
| [Journal of Management Sciences in China Submission](journal-management-sciences-china-cn-blind-submission) | `gb-t-7714-2015-numeric` | [天津大学《管理科学学报》编辑部投稿指南](https://jmsc.tju.edu.cn/jmsc/site/menu/20070624153255001) |
| [Journal of Mathematics (Wuhan University) Chinese submission](whu-journal-of-mathematics-cn-submission) | `gb-t-7714-2015-numeric` | [《数学杂志》投稿须知及中英文模板](https://sxzz.whu.edu.cn/sxzz/ch/common_item.aspx?menu_id=20120428142122001&parent_id=20120428114816001) |
| [Journal of North China Electric Power University (Natural Science Edition) Submission](ncepu-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [《华北电力大学学报（自然科学版）》编辑部投稿稿格式模板](https://hbdl.cbpt.cnki.net/portal/journal/portal/client/download/HBDL_54253c13-816a-4cda-85b4-048f7444fa78) |
| [Journal of North China University of Water Resources and Electric Power (Natural Science Edition) Submission](north-china-water-resources-electric-power-journal-cn-submission) | `gb-t-7714-2025-numeric` | [《华北水利水电大学学报（自然科学版）》编辑部现行投稿规范与模板](https://hbsl.cbpt.cnki.net/portal/journal/portal/client/news/ba6bd16404d974c6e52f27348b84b79b) |
| [Journal of Nursing Science Research Submission](journal-of-nursing-science-cn-blind-submission) | `gb-t-7714-2015-numeric` | [同济医学院《护理学杂志》编辑部稿约](https://hlxzz.tjh.com.cn/ch/first_menu.aspx?parent_id=20170607041215097) |
| [Journal of Psychological Science Submission](journal-of-psychological-science-cn-submission) | Zotero 中文样式 | [《心理科学》官方投稿须知](https://jps.ecnu.edu.cn/CN/column/column3.shtml) |
| [Journal of Public Management Submission](journal-of-public-management-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《公共管理学报》现行投稿须知](https://gggl.cbpt.cnki.net/portal/) |
| [Journal of Quantitative & Technological Economics Submission](journal-quantitative-technical-economics-cn-submission) | `gb-t-7714-2015-author-date` | [《数量经济技术经济研究》官方投稿须知与体例](https://www.jqte.net/sljjjsjjyj/ch/index.aspx) |
| [Journal of Sediment Research Submission](journal-sediment-research-cn-submission) | `gb-t-7714-2025-numeric` | [《泥沙研究》编辑部现行投稿模板](https://nsyj.cbpt.cnki.net/portal) |
| [Journal of Shanghai Jiao Tong University Submission](journal-shanghai-jiaotong-university-cn-submission) | `gb-t-7714-2015-numeric` | [上海交通大学学报编辑部 2026 年投稿模板](https://xuebao.sjtu.edu.cn/fileup/1006-2467/ITEM/20260330091011.doc) |
| [Journal of Shenyang Agricultural University Submission](journal-of-syau-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《沈阳农业大学学报》编辑部投稿规范与模板](https://syny.cbpt.cnki.net/portal) |
| [Journal of Ship Mechanics Manuscript Submission](journal-of-ship-mechanics-submission) | Zotero 中文样式 | [《船舶力学》官网下载中心置顶论文模板](https://cblx.cbpt.cnki.net/portal/journal/portal/client/index) |
| [Journal of Signal Processing Submission](signal-processing-cn-submission) | Zotero 中文样式 | [《信号处理》投稿指南及论文模板](https://signal.ejournal.org.cn/xiazaizhongxin) |
| [Journal of Software Chinese submission](journal-of-software-cn-submission) | `gb-t-7714-2015-numeric` | [《软件学报》作者指南及排版样例2025年版](https://www.jos.org.cn/jos/site/menu/20210909102616001?id=20210909102616001) |
| [Journal of Southwest Jiaotong University Submission](journal-southwest-jiaotong-university-cn-submission) | Zotero 中文样式 | [《西南交通大学学报》编辑部公开稿约和稿件模板](https://xnjdxb.swjtu.edu.cn/news/tougaozhinan.htm) |
| [Journal of Statistical Software Article](journal-of-statistical-software-article) | `chicago-author-date-17th-edition` | [Journal of Statistical Software official article template and style guide](https://www.jstatsoft.org/style) |
| [Journal of Stratigraphy Submission](journal-of-stratigraphy-cn-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [《地层学杂志》编辑部投稿稿格式模板](https://dcxz.cbpt.cnki.net/portal) |
| [Journal of Sun Yat-sen University (Social Science Edition) Humanities Submission](sysu-journal-humanities-footnote-submission) | Zotero 中文样式 | [中山大学学报（社会科学版）投稿须知](https://xuebaosk.sysu.edu.cn/zh/info/10660/) |
| [Journal of Sun Yat-sen University (Social Science Edition) Social Sciences Submission](sysu-journal-social-science-author-date-submission) | Zotero 中文样式 | [中山大学学报（社会科学版）投稿须知](https://xuebaosk.sysu.edu.cn/zh/info/10660/) |
| [Journal of Systems Engineering Submission](journal-of-systems-engineering-cn-submission) | Zotero 中文样式 | [天津大学《系统工程学报》编辑部LaTeX排版要求](https://jse.tju.edu.cn/ch/first_menu.aspx?parent_id=20070624153439001) |
| [Journal of the Association for Information Systems Manuscript](jais-research-submission) | `apa-6th-edition` | [JAIS initial submission format and author style guide](https://aisel.aisnet.org/jais/format.html) |
| [Journal of the China Society for Scientific and Technical Information Submission](jcst-information-science-cn-submission) | Zotero 中文样式 | [中国科学技术信息研究所《情报学报》投稿要求及论文模板](https://qbxb.istic.ac.cn/Journalx_qbxb/basicinfo/viewHtmlFile.action?id=23) |
| [Journal of Tianjin University (Science and Technology) Chinese Submission](tju-natural-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [天津大学学报作者园地：《论文模板》](https://xbzrb.tju.edu.cn/#/DocumentList?ColumnId=7) |
| [Journal of Tongji University (Natural Science) Submission](tongji-university-natural-science-cn-submission) | Zotero 中文样式 | [《同济大学学报（自然科学版）》编辑部公开稿约和稿件模板](https://tjxb.tongji.edu.cn/lwzxmb.htm) |
| [Journal of Traffic and Transportation Engineering (Chinese Edition) Submission](journal-traffic-and-transportation-engineering-cn-submission) | Zotero 中文样式 | [《交通运输工程学报》征稿启事与投稿模板](https://transport.chd.edu.cn/news/zgqs.htm) |
| [Journal of Tsinghua University (Science and Technology) Submission](tsinghua-natural-sciences-journal-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《清华大学学报（自然科学版）》2026征稿简则](https://jst.tsinghuajournals.com/CN/column/column11.shtml) |
| [Journal of University of Jinan (Science and Technology) Submission](university-of-jinan-journal-natural-science-cn-submission) | `chinese-gb7714-2005-numeric` | [《济南大学学报（自然科学版）》编辑部现行投稿体例与模板](https://sdjc.cbpt.cnki.net/portal) |
| [Journal of Xinjiang Agricultural University Submission](xinjiang-agricultural-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《新疆农业大学学报》编辑部现行投稿规范与模板](https://xjny.cbpt.cnki.net/portal/journal/portal/client/news/XJNY_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [Journal of Xi’an Jiaotong University Submission](journal-xian-jiaotong-university-cn-submission) | Zotero 中文样式 | [《西安交通大学学报》编辑部公开稿约和稿件模板](https://zkxb.xjtu.edu.cn/zh/info/16335/) |
| [Journal on Communications](journal-on-communications-cn-submission) | Zotero 中文样式 | [《通信学报》稿件格式要求](https://www.joconline.com.cn/zh/info/15279/) |
| [Journalism & Communication Research Submission](journalism-and-communication-research-cn-submission) | Zotero 中文样式 | [《新闻与传播研究》编辑部来稿格式及引文注释规范](https://www.cssn.cn/dkzgxp/zgxp_xpq/xpq_zx/202503/t20250325_5859799.shtml) |
| [JXNU English Undergraduate Research Proposal](jxnu-english-undergraduate-proposal) | `gb-t-7714-2015-author-date` | [江西师范大学外国语学院：英语本科开题报告样本（2026-03公告）](https://flc.jxnu.edu.cn/_t214/2011/1220/c3327a104251/page.htm) |
| [JXUTCM Nursing Undergraduate Thesis](jxutcm-nursing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西中医药大学护理学院2026本科论文管理规定第八章、第三十八条](https://hlxy.jxutcm.edu.cn/info/3572/17201.htm) |
| [King’s College London Informatics PhD Thesis](kcl-informatics-phd-thesis) | `apa` | [Humphrey Curtis, King's College London PhD Thesis Template (2026)](https://github.com/HumphreyCurtis/KCL-PhD-Thesis-Template) |
| [Kunming City College vocational graduation project](kmcc-2026-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [昆明城市学院教学事务部：2026届专科毕业设计规范、封面及格式模板](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [Kunming City College vocational graduation project proposal](kmcc-vocational-graduation-proposal) | `gb-t-7714-2015-numeric` | [昆明城市学院2026届专科毕业设计相关表格附件5开题报告](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [Kunming University of Science and Technology Criminal Law Centre Undergraduate Thesis](kmust-criminal-law-undergraduate-thesis) | Zotero 中文样式 | [昆明理工大学法学院刑事法中心本科生毕业论文撰写基本规范及附件](https://law.kust.edu.cn/info/1137/2471.htm) |
| [Kunming University of Science and Technology Faculty of Medicine Graduate Thesis](kmust-medicine-graduate-thesis) | Zotero 中文样式 | [昆明理工大学医学部博士硕士通用学位论文版式与 Word 批注摘录（维护者项目）](https://github.com/nasus9527/KUST_Thesis_Latex) |
| [Kunming University of Science and Technology Science and Engineering Graduate Thesis](kmust-science-engineering-graduate-thesis) | Zotero 中文样式 | [昆明理工大学研究生学位论文统一理工模板通知；KUSTThesis 实际理工样张](https://yjs.kust.edu.cn/info/1264/4251.htm) |
| [Kyoto University Chemistry Master’s Thesis](kyoto-chemistry-masters-thesis) | `american-chemical-society` | [京都大学理学研究科化学専攻：修士論文の形式について](https://www.kuchem.kyoto-u.ac.jp/m_thesis.html) |
| [Kyoto University Graduate School of Biostudies Doctoral Thesis](kyoto-biostudies-doctoral) | `apa` | [Kyoto University Biostudies: Doctoral Degree Applications and Thesis Samples](https://www.lif.kyoto-u.ac.jp/e/student/curriculum/) |
| [labour-education activity record books at Hefei University School of Design](hfuu-design-labor-practice-record) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学设计学院：劳动实践教育活动登记手册（2024.10）](https://www.hfuu.edu.cn/ysx/e6/15/c10403a124437/page.htm) |
| [Lanzhou University graduate thesis](lzu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [兰州大学研究生院学位论文写作参考规范](https://ge.lzu.edu.cn/xueweishouyu/guizhangzhidu/lunwenguanli/2020/1223/158947.html) |
| [Lanzhou University undergraduate thesis](lzu-regular-undergraduate) | Zotero 中文样式 | [兰州大学本科毕业论文（设计）写作规范](https://ms.lzu.edu.cn/jxxm/bk/tzgg/content_17740) |
| [Lanzhou University Undergraduate Thesis Proposal Registration](lzu-undergraduate-thesis-proposal-registration) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://atmos.lzu.edu.cn/html/dqxy/lddqxy/shouye/tongzhigg/1796723247111179368.html) |
| [Liaoning Communication University Undergraduate Creative Design Report](lncu-undergraduate-creative-design-report) | `gb-t-7714-2015-numeric` | [教务处2027届工作通知附件9及附件10](https://www.lncu.edu.cn/jiaoxue/24545.html) |
| [Liaoning Communication University Undergraduate Thesis](lncu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处2027届工作通知附件8及附件10](https://www.lncu.edu.cn/jiaoxue/24545.html) |
| [Liaoning Petrochemical College Placement Report](lnpc-placement-report) | `gb-t-7714-2015-numeric` | [学院正式报告格式](https://www.lnpc.edu.cn/sxc/2021/1115/c792a16501/page.htm) |
| [Liaoning University continuing-education undergraduate thesis (Humanities)](lnu-continuing-education-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（文科类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [Liaoning University continuing-education undergraduate thesis (Science and engineering)](lnu-continuing-education-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（理工类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [Liaoning University natural sciences doctoral dissertation](lnu-natural-sciences-doctoral-thesis) | Zotero 中文样式 | [辽宁大学自然科学类博士论文格式要求](https://grs.lnu.edu.cn/info/12194/63798.htm) |
| [Library and Information Service Submission](library-and-information-service-cn-submission) | `gb-t-7714-2015-numeric` | [《图书情报工作》官方论文写作模板](https://www.lis.ac.cn/CN/column/column41.shtml) |
| [LIPIcs Proceedings Final Manuscript](lipics-proceedings-final) | `springer-lecture-notes-in-computer-science-alphabetical` | [Dagstuhl Publishing: official LIPIcs author files](https://www.dagstuhl.de/publishing/series/details/lipics) |
| [Lishui Vocational & Technical College continuing education graduation practice report](lszjy-continuing-graduation-practice-report) | `gb-t-7714-2015-numeric` | [2026届附件4《毕业实践报告模版》封面、目录和首正文](https://lzpx.lszjy.com/2025/1224/c865a74782/page.htm) |
| [Lishui Vocational & Technical College continuing education monthly graduation practice report](lszjy-continuing-graduation-practice-monthly) | `gb-t-7714-2015-numeric` | [2026届附件2《毕业实践工作月总结》首页表格和正文](https://lzpx.lszjy.com/2025/1224/c865a74782/page.htm) |
| [LYNU Undergraduate Thesis Proposal](lynu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [洛阳师范学院本科毕业论文工作文件：附表3 开题报告](https://sites.lynu.edu.cn/__local/E/4C/4B/9371ACCCAE09A0198A58F52388F_0A4ED42A_1BB37F.pdf#page=17) |
| [Management Science Manuscript](management-science-submission) | `management-science` | [INFORMS Management Science submission guidelines and journal template](https://pubsonline.informs.org/page/mnsc/submission-guidelines) |
| [Management World Submission](management-world-submission) | Zotero 中文样式 | [《管理世界》杂志社投稿格式要求](https://web.archive.org/web/20210411000618/http://mwm.net.cn/web/Format) |
| [Massachusetts Institute of Technology Thesis](mit-institute-thesis) | `apa` | [MIT Libraries Specifications for Thesis Preparation and current institutional examples](https://libraries.mit.edu/distinctive-collections/thesis-specs/) |
| [Mathematica Numerica Sinica Chinese Submission](computational-mathematics-cn-submission) | `chinese-gb7714-2005-numeric` | [中国科学院数学与系统科学研究院期刊网《计算数学》投稿指南](https://computmath.cjoe.ac.cn/jssx/CN/column/column94.shtml) |
| [Mathematics of Operations Research Submission](informs-mor-research-submission) | `elsevier-with-titles-alphabetical` | [INFORMS Mathematics of Operations Research Submission Guidelines and MOR-template](https://pubsonline.informs.org/page/moor/submission-guidelines) |
| [MDPI Journal Manuscript](mdpi-journal-manuscript) | `multidisciplinary-digital-publishing-institute` | [MDPI official LaTeX manuscript template](https://www.mdpi.com/authors/latex) |
| [Mianyang Teachers’ College Professional Master’s Thesis](mtc-professional-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://xwb.mtc.edu.cn/info/1037/3079.htm) |
| [MICCAI 2026 Submission](miccai-2026-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [MICCAI 2026 official author template and guidelines](https://www.miccai2026.org/en/PAPER-SUBMISSION-GUIDELINES.html) |
| [MICRO 2026 Research Submission](micro-2026-research) | `acm-sig-proceedings-long-author-list` | [MICRO 2026 official formatting guidelines and sample manuscript](https://microarch.org/micro59/submit/guidelines.php) |
| [Mingda Vocational College School of Modern Service and Business internship report](mdut-business-vocational-internship-report) | `gb-t-7714-2015-numeric` | [现代服务与经贸学院资料下载附件8 实习报告原件与版式说明](https://mdjmx.mdut.cn/zlxz/webinfo/2025/03/1744004450044530.htm) |
| [Minjiang University MBA Thesis Proposal](mju-mba-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [闽江大学硕士研究生开题报告表（MBA）](https://nbs.mju.edu.cn/2026/0928/c6470a224822/page.htm) |
| [Modern Electronic Technique Submission](modern-electronic-technique-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《现代电子技术》编辑部投稿模板](https://xddj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [Monash University Graduate Research Thesis](monash-graduate-research-thesis) | `apa` | [Monash graduate research approved preliminary pages, February 2026](https://www.monash.edu/__data/assets/word_doc/0020/2341424/Template-thesis-preliminary-pages-Feb-2026.docx) |
| [Nanchang Film and Television Communication Vocational College continuing education practice report](ncyscbxy-continuing-vocational-practice-report) | `gb-t-7714-2015-numeric` | [继续教育学院2026届毕业实践通知附件2](https://cjxy.ncyscbxy.cn/2026/0605/c447a6374/page.htm) |
| [Nanchang University continuing-education undergraduate thesis](ncu-continuing-education-thesis) | `gb-t-7714-2015-numeric` | [继续教育毕业论文书写式样及写作要求](https://sce.ncu.edu.cn/zszx/crjy/tzgg/6015a0e33a7647889fef84e99983fdfc.htm) |
| [Nanchang University graduate thesis](ncu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文写作规范](https://jxmu.ncu.edu.cn/article.jsp?urltype=news.NewsContentUrl&wbnewsid=17391&wbtreeid=1581) |
| [Nanchong Vocational College of Culture and Tourism graduation design portfolio](ncvcct-graduation-design-portfolio) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生毕业设计成果（模板）](https://jwc.ncvcct.edu.cn/2024_11/11_15/content-22959.html) |
| [Nanchong Vocational College of Culture and Tourism integrated training report](ncvcct-integrated-training-report) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2025_05/14_18/content-24210.html) |
| [Nanchong Vocational College of Culture and Tourism introductory internship report](ncvcct-recognition-internship-report) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2025_05/21_17/content-24279.html) |
| [Nanchong Vocational College of Culture and Tourism student internship logbook](ncvcct-internship-logbook) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2024_11/11_15/content-22960.html) |
| [Nanjing Agricultural University graduate thesis (humanities and social sciences)](njau-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（人文社科类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [Nanjing Agricultural University graduate thesis (natural sciences)](njau-natural-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（自然科学类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [Nanjing Forestry University Academic Graduate Thesis](njfu-academic-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京林业大学研究生院博士及学术型硕士定稿排版格式](https://gsnfu.njfu.edu.cn/xwgz/xwsy/20230322/i269231.html) |
| [Nanjing Forestry University Undergraduate Thesis](njfu-undergraduate-thesis) | Zotero 中文样式 | [南京林业大学本科毕业论文（设计）撰写规范及排版格式](https://jwc.njfu.edu.cn/xzzq/20241118/i323595.html) |
| [Nanjing Medical University graduate thesis](njmu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京医科大学研究生院学位论文撰写格式及印制要求](https://yjsy.njmu.edu.cn/2019/0319/c19220a257147/page.htm) |
| [Nanjing Medical University undergraduate thesis](njmu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南京医科大学学位论文撰写格式](https://gwxy.njmu.edu.cn/2024/0611/c9391a265753/page.htm) |
| [Nanjing Normal University Master’s Thesis](njnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学博硕士论文格式及硕士封面原件镜像](https://github.com/markliuchina/NNU_Master_Thesis_SJTUTex/tree/9259d171d91839ebe432ffeea5ec780092ff4022/nnu_thesis_format_ref) |
| [Nanjing Normal University Undergraduate STEM Thesis](njnu-undergraduate-stem-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学本科理工科毕业论文 LaTeX 模板](https://www.overleaf.com/latex/templates/nan-jing-shi-fan-da-xue-ben-ke-bi-ye-lun-wen-mo-ban/pfwjkmbvykdx) |
| [Nanjing Tech University English-language Undergraduate Thesis](njtech-english-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南工校教〔2026〕66号及 2027 届要求，撰写规范二（英文版式）](https://jwc.njtech.edu.cn/info/1160/7049.htm) |
| [Nanjing Tech University Undergraduate Thesis](njtech-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南京工业大学本科毕业设计（论文）撰写规范及官方样式](https://jwc.njtech.edu.cn/info/1048/7076.htm) |
| [Nanjing University graduate thesis (December 2026)](nju-graduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [南京大学博士／硕士学位论文（2026年12月）](https://grawww.nju.edu.cn/ef/74/c905a847732/page.htm) |
| [Nanjing University of Aeronautics and Astronautics graduate thesis](nuaa-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学研究生学位论文撰写要求和模板](https://cepe.nuaa.edu.cn/2026/1208/c15759a419866/page.htm) |
| [Nanjing University of Aeronautics and Astronautics Undergraduate Enterprise-Project Internship Final Report](nuaa-undergraduate-enterprise-internship-final-report) | `gb-t-7714-2025-numeric` | [南京航空航天大学2026年度本科生实习教学通知：附件7（2026年5月修订）](https://aao.nuaa.edu.cn/2026/0512/c8222a398976/page.htm) |
| [Nanjing University of Aeronautics and Astronautics Undergraduate Internship Report](nuaa-undergraduate-internship-report) | `gb-t-7714-2025-numeric` | [南京航空航天大学2026年度本科生实习教学通知：附件6（2026年5月修订）](https://aao.nuaa.edu.cn/2026/0512/c8222a398976/page.htm) |
| [Nanjing University of Aeronautics and Astronautics undergraduate thesis](nuaa-undergraduate-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学本科毕业设计（论文）撰写规范及模板](https://cs.nuaa.edu.cn/2026/0603/c10850a400820/page.htm) |
| [Nanjing University of Information Science and Technology Continuing Education Undergraduate Thesis Proposal](nuist-continuing-undergraduate-2027-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [南京信息工程大学高等学历继续教育本科毕业论文（设计）开题报告官方模板](https://jxjy.nuist.edu.cn/2026/1120/c9321a303545/page.htm) |
| [Nanjing University of Information Science and Technology graduate thesis](nuist-graduate-thesis-2026) | `gb-t-7714-2025-numeric` | [南京信息工程大学研究生学位论文撰写规范](https://yjs.nuist.edu.cn/info/1013/4445.htm) |
| [Nanjing University of Posts and Telecommunications humanities and social sciences master’s thesis](njupt-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [Nanjing University of Posts and Telecommunications natural sciences graduate thesis](njupt-natural-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [Nanjing University of Science and Technology graduate thesis](njust-graduate-thesis) | `chinese-gb7714-2005-numeric` | [南京理工大学论文撰写格式](https://gs.njust.edu.cn/57/08/c13822a87816/page.htm) |
| [Nanjing University of Science and Technology undergraduate thesis](njust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [南京理工大学论文撰写格式](https://bysj.njust.edu.cn/NewsDetail.aspx?ConfigurationID=n5IuBXqj3nE%3D&HomePageManagementID=dfVN%2FGIodGo%3D) |
| [Nanjing University undergraduate thesis](nju-undergraduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [南京大学本科毕业论文（设计）](https://jw.nju.edu.cn/a9/86/c24683a633222/page.htm) |
| [Nanjing Xiaozhuang University Electronics Undergraduate Thesis Assignment](njxzc-electronics-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [南京晓庄学院电子工程学院2027届毕业设计（论文）通知附件6：任务书](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [Nankai Business Review Submission](nankai-business-review-cn-blind-submission) | `gb-t-7714-2015-numeric` | [《南开管理评论》编辑部投稿指南](https://nbr.nankai.edu.cn/nkglpl/site/menu/20250409113634001) |
| [Nankai University Computing and Cyber Science undergraduate thesis](nankai-cs-cyber-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学本科生学位论文排版规范（计算机学院、网络空间安全学院）](https://github.com/Tr0py/NKU-thesis-template-2020/files/11620969/2023V2.pdf) |
| [Nankai University general undergraduate thesis (2027)](nankai-undergraduate-2027) | `gb-t-7714-2015-numeric` | [南开大学本科毕业论文（设计）指导手册（2027），化学学院转发](https://chem.nankai.edu.cn/2026/1204/c24081a608302/page.htm) |
| [Nankai University Graduate Thesis](nankai-graduate-thesis) | `gb-t-7714-2015-numeric` | [南开大学研究生学位论文写作规范（2026年9月）](https://economics.nankai.edu.cn/2026/0911/c16001a602443/page.htm) |
| [Nankai University, College of Life Sciences undergraduate thesis](nankai-life-sciences-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学生命科学学院本科毕业论文管理安排及院版编辑/注释模板](https://sky.nankai.edu.cn/2025/0929/c7808a579358/page.htm) |
| [Nantong University Master’s and Doctoral Thesis](nantong-university-graduate-thesis) | `gb-t-7714-2015-numeric` | [南通大学研究生院博硕士学位论文格式要求及模板](https://yjs.ntu.edu.cn/2026/0305/c7679a286694/page.htm) |
| [Nantong University Undergraduate Teacher Education Capstone](ntu-teacher-education-undergraduate-design) | Zotero 中文样式 | [南通大学教师教育学院：南通大学师范专业毕业设计格式（本科生用）](https://jsjy.ntu.edu.cn/main.htm) |
| [Nantong University Undergraduate Thesis (School of Chemistry and Chemical Engineering)](ntu-chem-undergraduate-thesis) | Zotero 中文样式 | [南通大学化学化工学院本科毕业设计（论文）官方格式](https://hgxy.ntu.edu.cn/2024/1010/c9282a251080/page.htm) |
| [Nantong University Undergraduate Thesis (Schools of Life Sciences and Mechanical Engineering)](ntu-life-undergraduate-thesis) | Zotero 中文样式 | [南通大学生命科学学院和机械工程学院本科毕业设计（论文）官方格式](https://smkxxy.ntu.edu.cn/2024/0621/c2314a240363/page.htm) |
| [Nanyang Normal University Continuing Education Undergraduate Internship Report](nynu-continuing-undergraduate-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [南阳师范学院高等学历继续教育本科学生实习报告官方模板](https://www2.nynu.edu.cn/xzbm/chjy/info/1004/1881.htm) |
| [Nanyang Normal University Continuing Education Undergraduate Thesis or Design](nynu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南阳师范学院高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://www2.nynu.edu.cn/xzbm/chjy/info/1004/1881.htm) |
| [National Collegiate Chemistry Experiment Innovation Design Competition paper](national-chemistry-experiment-innovation-paper) | `american-chemical-society` | [第六届大赛组委会发布的附件1–3论文模板及附件5论文写作说明（天津商业大学转载）](https://www.tjcu.edu.cn/info/1080/31819.htm) |
| [National Collegiate Energy Conservation Competition social research report](national-energy-conservation-social-research-report) | `gb-t-7714-2015-numeric` | [全国大学生节能减排竞赛第十九届通知附件5（社会实践类）](https://www.jienengjianpai.org/nd.jsp?id=36) |
| [National Collegiate Energy Conservation Competition technology design report](national-energy-conservation-technology-design) | `gb-t-7714-2015-numeric` | [全国大学生节能减排竞赛第十九届通知附件4（科技作品类）](https://www.jienengjianpai.org/nd.jsp?id=36) |
| [National Collegiate Metallurgical Technology Competition project report](national-metallurgy-innovation-project-report) | `gb-t-7714-2015-numeric` | [中国金属学会第九届大赛通知，附件5参赛作品说明书格式规范](https://www.csm.org.cn/col/col6291/art/2026/art_a2c7fffaba614ded893020a092878872.html) |
| [National Collegiate Smart Car Competition technical report](national-smart-car-technical-report-2026) | `gb-t-7714-2015-numeric` | [全国竞赛秘书处主任发布的第二十一届技术报告要求细则、字体页边表和封面及授权附录](https://gitcode.csdn.net/6aa0e4a71a35784c8420b06d.html) |
| [National Collegiate Statistical Modeling Competition paper](national-statistical-modeling-competition-2026) | `gb-t-7714-2015-numeric` | [中国统计教育学会第十二届大赛通知及附件5（排版格式和示例）](https://www.cmathc.org.cn/tjjmds/news/412.html) |
| [National Collegiate Water Conservancy Design Competition project report](national-water-conservancy-design-report) | `gb-t-7714-2015-numeric` | [中国水利教育协会第九届大赛通知，附件3参赛作品说明书格式规范](https://water.cau.edu.cn/art/2025/3/24/art_45241_1057010.html) |
| [National Medical Journal of China Original Article](national-medical-journal-of-china-submission) | Zotero 中文样式 | [《中华医学杂志》官方作者须知](https://cs.medjournals.cn/cn/zhyxzz/authors/for-authors) |
| [National Remote Sensing Bulletin Chinese Submission](journal-of-remote-sensing-cn-submission) | Zotero 中文样式 | [《遥感学报》2025年3月中文稿件模板](https://www.ygxb.ac.cn/cn/information/detail/1623) |
| [National Taiwan University Graduate Thesis](ntu-taiwan-graduate-thesis) | `harvard-cite-them-right` | [國立臺灣大學碩、博士學位論文格式規範及115年補充附件](https://www.lib.ntu.edu.tw/doc/cl/1150009478.pdf) |
| [National Taiwan University of Science and Technology Graduate Thesis](ntust-graduate-thesis) | `apa` | [國立臺灣科技大學博碩士學位論文撰寫要點](https://mba.ntust.edu.tw/var/file/13/1013/img/3511/311074754.pdf) |
| [National transport and rail innovation project report](national-transport-innovation-project-report) | `gb-t-7714-2015-numeric` | [轨道交通科技创新大赛原规范（另两赛事按其同版通知）](https://www.crs.org.cn/u/cms/www/202604/30160319gavk.pdf#page=12) |
| [National Tsing Hua University Graduate Thesis](nthu-hsinchu-graduate-thesis) | `apa` | [國立清華大學研究生畢業論文格式條例](https://registra.site.nthu.edu.tw/var/file/211/1211/img/153498830.pdf) |
| [National University of Defense Technology graduate thesis](nudt-graduate-thesis) | `gb-t-7714-2015-numeric` | [国防科技大学研究生论文 LaTeX 排版参考](https://github.com/Ballad1214/nudtpaper/tree/e9e5f22f9252750c61e8c0d949fafb80631a89e0) |
| [Natural Language Processing Submission](cambridge-natural-language-processing-submission) | `chicago-author-date` | [Natural Language Processing Preparing Your Materials and Cambridge Medium class](https://www.cambridge.org/core/journals/natural-language-processing/information/author-instructions/preparing-your-materials) |
| [Nature Article Initial Submission](nature-article-initial-submission) | `nature` | [Nature initial submission and Article formatting guide](https://www.nature.com/nature/for-authors/initial-submission) |
| [Nature Communications Article Initial Submission](nature-communications-article-initial) | `nature` | [Nature Communications formatting instructions and submission guide](https://www.nature.com/ncomms/submit/how-to-submit) |
| [NCHU Physics Laboratory Report](nchu-physics-lab-report) | `gb-t-7714-2015-numeric` | [南昌航空大学物理实验中心：实验报告格式](https://pec.nchu.edu.cn/syjx/kcgf/content_102020) |
| [NDSS Symposium 2027 Conference Manuscript](ndss-conference) | `ieee` | [NDSS Symposium 2027 Call for Papers and conference template](https://www.ndss-symposium.org/ndss2027/submissions/templates/) |
| [NEJM Original Article Initial Submission](nejm-original-article-initial) | `the-new-england-journal-of-medicine` | [NEJM New Manuscripts and Article Types](https://www.nejm.org/author-center/new-manuscripts) |
| [Neusoft Institute Guangdong Undergraduate Thesis](nuit-undergraduate-thesis) | Zotero 中文样式 | [东软学院校〔2025〕118号](https://www.nuit.edu.cn/jwb/jxgl/gzzd1/xxjxglgzzd/content_11679) |
| [Ningbo University Undergraduate Thesis](nbu-undergraduate-thesis) | Zotero 中文样式 | [宁波大学本科论文 LaTeX 模板（马千里整理）](https://github.com/Yuki-zik/nbu-bachelor-thesis-template/tree/e106d2b691d0fabf800884e696dd3ee8eaa83f0e) |
| [Ningxia University graduate thesis](nxu-graduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学研究生学位论文格式规范](https://graduate.nxu.edu.cn/info/1100/8427.htm) |
| [Ningxia University mathematics undergraduate thesis](nxu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学数学统计学院本科生毕业论文撰写规范及封面、附表](https://sxtj.nxu.edu.cn/__local/5/BA/98/432B0990A6E49EB9604268A2098_D4711E8B_60E9C.pdf?e=.pdf) |
| [NJAU College of Engineering undergraduate design](njau-engineering-undergraduate-design) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业设计指导手册](https://coe.njau.edu.cn/__local/1/D6/9B/CAB2EB0EA52EE22C10C67550374_349DD79A_7B645.pdf) |
| [NJAU undergraduate thesis](njau-regular-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业论文撰写规范与自然科学当届通知](https://nx.njau.edu.cn/info/1112/10915.htm) |
| [NJUPT Undergraduate Thesis or Design for Science, Engineering and Education](njupt-engineering-undergraduate-thesis) | Zotero 中文样式 | [南京邮电大学2026届本科毕业设计（论文）工作规定 · 附件三](https://cm.njupt.edu.cn/2026/0916/c2394a308519/page.htm) |
| [NNU Zhongbei College Arts and Design Undergraduate Thesis](nnudy-arts-design-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [美术与设计学院本科生毕业设计（论文）撰写参考规范及模版](https://msx.nnudy.edu.cn/c701/20250430/i40403.html) |
| [North China Electric Power University doctoral dissertation](ncepu-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学博士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/d1235822dbde49f095df4e83581c235b.htm) |
| [North China Electric Power University English-language doctoral dissertation for international students](ncepu-international-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学国际学生博士学位论文书写范例](https://studyatncepu.ncepu.edu.cn/docs/2025-07/8d18515b1979495fa05fad470cb3b3a6.pdf) |
| [North China Electric Power University master’s thesis](ncepu-masters-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学硕士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/61ab20431ff443ef989f81215c2d5973.htm) |
| [North China Electric Power University Undergraduate Internship Report](ncepu-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [教务处学生服务手册附表原样](https://cese.ncepu.edu.cn/docs/2022-06/934b7f46c86f4a81b9bba91e7ef6b780.pdf#page=24) |
| [North China Electric Power University undergraduate thesis](ncepu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华北电力大学本科毕业论文 LaTeX 排版参考](https://github.com/obster-y/NCEPU-thesis/tree/c3a0192c07efbfbe4065885f070b3c4985fa2995) |
| [North University of China Innovation and Entrepreneurship Course Design Report](nuc-innovation-course-design-report) | `gb-t-7714-2015-numeric` | [课程设计工作指南，附件3](https://cxcy.nuc.edu.cn/info/1012/3632.htm) |
| [Northeast Agricultural University continuing education undergraduate thesis](neau-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北农业大学继续教育学院本科毕业论文（设计）撰写规范](https://www-neauce-com-443.webvpn.neau.edu.cn/N-20250711095848.html) |
| [Northeast Forestry University undergraduate thesis](nefu-undergraduate-thesis) | Zotero 中文样式 | [东北林业大学本科生毕业设计（论文）撰写规范](https://civil.nefu.edu.cn/info/2400/2538.htm) |
| [Northeast Normal University graduate thesis (English-language)](nenu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [Northeast Normal University graduate thesis (Humanities and social sciences)](nenu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [Northeast Normal University graduate thesis (Natural sciences)](nenu-natural-sciences-graduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学研究生学位论文写作格式规范与学位论文模板](https://innenu.com/guide/thesis/format.html) |
| [Northeast Normal University Graduate Thesis Proposal](nenu-graduate-thesis-proposal) | `gb-t-7714-2025-note` | [《东北师范大学研究生学位论文开题报告管理办法》所附原表](https://edd.nenu.edu.cn/__local/8/9C/48/1CD163FCB973A447A7453C58351_79BF4A33_12E8E3.pdf#page=22) |
| [Northeast Normal University Humanities and Social Sciences Undergraduate Thesis](nenu-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学文学院：2025本科管理办法及附件5–7、10](https://chinese.nenu.edu.cn/wjxz.htm) |
| [Northeast Normal University School of Environment Undergraduate Thesis Proposal](nenu-environment-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [校方正式样表](https://hjxy.nenu.edu.cn/__local/0/74/85/D460AEBFA72A3EE0B9F2A4C5685_907F073E_AACB5.pdf#page=10) |
| [Northeast Normal University Undergraduate Thesis in Natural Sciences](nenu-natural-sciences-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东北师范大学本科毕业论文撰写格式（附件1）及通用封面、声明](https://chinese.nenu.edu.cn/wjxz.htm) |
| [Northeastern University continuing-education undergraduate thesis](neu-continuing-education-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [东北大学继续教育学院 2026 本科论文写作要求及模板（附件 5）](https://sce.neu.edu.cn/2026/0528/c10628a454865/page.htm) |
| [Northeastern University distance education associate practice report](neu-network-associate-practice-report) | `gb-t-7714-2015-numeric` | [2026春季网络教育通知附件2 续教专科实习报告 Word](https://sce.neu.edu.cn/2026/0528/c10628a454863/page.htm) |
| [Northeastern University Shenyang graduate thesis](neu-shenyang-graduate) | `gb-t-7714-2015-numeric` | [东北大学本部研究生论文排版参考](https://github.com/sci-m-wang/NEU-Thesis/tree/f0f7e73152df5e4e43ca666451bec8b9185f35b2) |
| [Northeastern University undergraduate thesis](neu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [东北大学本科毕业论文 LaTeX 版式](https://github.com/liuskywalkerjskd/neu-bachelor-thesis-latex/tree/a2d3266454a8ea10ab034bfb139c0bb7ca175b49) |
| [Northwest A&F University graduate thesis](nwafu-graduate-thesis) | Zotero 中文样式 | [西北农林科技大学研究生学位论文撰写规范指导意见及其格式示例](https://yjshy.nwafu.edu.cn/xwgl/xwsy/xwlwxzgf/8ae4dda6e6be4ac6895f509d84bc68c3.htm) |
| [Northwest A&F University undergraduate thesis and design report](nwafu-undergraduate-thesis) | Zotero 中文样式 | [教务〔2026〕3号：本科毕业论文（设计）撰写规范与编排要求](https://zhxy.nwsuaf.edu.cn/docs/2026-04/aeb209c835db475f86f5b81c60e2deb9.pdf) |
| [Northwest University doctoral dissertation](nwu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西北大学研究生学位论文撰写规范（研字〔2019〕7号）](https://yjs.nwu.edu.cn/info/1078/4512.htm) |
| [Northwest University undergraduate thesis](nwu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西北大学本科毕业论文（设计）写作与印制规范](https://ems.nwu.edu.cn/info/1047/11089.htm) |
| [Northwestern Polytechnical University Undergraduate Thesis](nwpu-undergraduate-thesis) | Zotero 中文样式 | [西北工业大学本科毕业论文维护版及其校方依据](https://github.com/JiayiYan2001/nwputhesis/tree/a49643fe7b577beeb7cc071f1df44edffafe6604) |
| [NTU Singapore MAE Coursework MSc Dissertation](ntu-singapore-mae-coursework-msc-dissertation) | `ieee` | [NTU Singapore MAE Guidelines for Students Writing MSc Dissertations](https://www.ntu.edu.sg/media/docs/librariesprovider122/curriculum/guidelines-for-students-writing-msc-dissertations(v-2_250226).pdf?Status=Master) |
| [NUAA Undergraduate Thesis Assignment](nuaa-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务部2027届开题通知附件1：本科毕业设计（论文）任务书Word原件](https://aao.nuaa.edu.cn/_t753/2025/1217/c11066a420313/page.htm) |
| [NUAA Undergraduate Thesis Interim Report](nuaa-undergraduate-thesis-interim) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务处本科毕业设计（论文）资料：中期检查表（学生用表）现行Word](https://aao.nuaa.edu.cn/2024/0621/c19620a347605/page.htm) |
| [NUAA Undergraduate Thesis Proposal](nuaa-undergraduate-thesis-proposal) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务部2027届开题通知附件3：本科毕业设计（论文）开题报告Word原件](https://aao.nuaa.edu.cn/_t753/2025/1217/c11066a420313/page.htm) |
| [Nuclear Science and Engineering (China) Submission](nuclear-science-and-engineering-china-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《核科学与工程》编辑部正式投稿稿模板](https://hkxy.cbpt.cnki.net/portal/journal/portal/client/news/3a66164c501edb0dc31675d02b85aed4) |
| [NUIST continuing-education undergraduate thesis or project](nuist-continuing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [2027届继续教育专升本论文（设计）附录10、11](https://webs.nuist.edu.cn/_s35/2026/1120/c9321a303545/page.psp) |
| [NUIST English Department undergraduate thesis](nuist-english-undergraduate-thesis) | `apa` | [南京信息工程大学英语系本科学位论文写作规范与论文模板](https://cla.nuist.edu.cn/997/list.htm) |
| [NUIST Japanese Department undergraduate thesis](nuist-japanese-undergraduate-thesis) | Zotero 中文样式 | [南京信息工程大学本科生毕业论文（日语专业）排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [NUIST undergraduate thesis or graduation project](nuist-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京信息工程大学本科生毕业论文（设计）撰写排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [NUS English Literature BA Honours Thesis](nus-english-literature-honours-thesis) | `modern-language-association` | [NUS ELTS: The Honours Thesis (English Literature), AY 2026–27](https://fass.nus.edu.sg/elts/wp-content/uploads/sites/5/2026/10/HT_Format_EN_AY2026-27.pdf) |
| [NWAFU Chemistry and Pharmacy Undergraduate Thesis Proposal](nwafu-chemistry-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [化学与药学院2027届本科毕业论文开题通知·开题报告模板](https://hxyyxy.nwafu.edu.cn/tzggxyB/2e56de9daa374f99b85d7c4f80fbbe66.htm) |
| [NWAFU English Major Undergraduate Thesis Proposal](nwafu-english-undergraduate-proposal) | `apa` | [语言文化学院2027届开题工作通知·附件6-1](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [NWAFU Landscape Architecture Undergraduate Thesis Proposal](nwafu-landscape-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [风景园林艺术学院2027届开题论证通知·附件3](https://ylxy.nwafu.edu.cn/tzgg/4bb00de13ac24c038cca19374100d1d0.htm) |
| [NWAFU Russian Major Undergraduate Thesis Proposal](nwafu-russian-undergraduate-proposal) | `gost-r-7-0-5-2008` | [语言文化学院2027届开题工作通知·附件6-3](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [NWPU School of Materials professional master’s thesis](nwpu-materials-professional-master) | Zotero 中文样式 | [西北工业大学研究生院写作指南（2025版）](https://gs.nwpu.edu.cn/info/2283/30467.htm) |
| [Ocean University of China Continuing Education Undergraduate Thesis Proposal](ouc-continuing-education-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2026工作通知与现行管理规定附件2完整官样](https://jxjy.ouc.edu.cn/2026/0108/c30124a514716/page.htm) |
| [Ocean University of China Food Science and Engineering Laboratory Report](ouc-food-science-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cfse.ouc.edu.cn/spjx/2023/1204/c30177a449386/page.htm) |
| [Ocean University of China humanities and social sciences graduate thesis](ouc-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [Ocean University of China STEM and medicine graduate thesis](ouc-stem-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [Ocean University of China undergraduate thesis (2027)](ouc-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国海洋大学2027届本科毕业论文（设计）撰写规范及附表](https://jwc.ouc.edu.cn/2026/1023/c6517a540119/page.htm) |
| [Open Education Research Submission](open-education-research-cn-submission) | Zotero 中文样式 | [《开放教育研究》官方投稿格式](https://openedu.sou.edu.cn/frontsite/paper.aspx) |
| [Operations Research Transactions Chinese-language Submission](operations-research-transactions-cn-submission) | Zotero 中文样式 | [《运筹学学报（中英文）》官方论文模板](https://www.ort.shu.edu.cn/CN/column/column7.shtml) |
| [Optica Universal Journal Manuscript](optica-universal-manuscript) | `optics-express` | [Optica Publishing Group official universal manuscript template](https://opg.optica.org/content/author/portal/item/templates-default/) |
| [Optics Letters and Optica Short Manuscript Length Check](optica-letters-length-check) | `optics-letters` | [Optica Publishing Group official length-check LaTeX template](https://www.overleaf.com/latex/templates/length-check-latex-template-for-preparing-an-article-for-submission-to-optica-publishing-group-journals-ao-jocn-josa-a-josa-b-ol-optica-and-prj/gwchqxxvdhsb) |
| [OUP Contemporary Large](oup-contemporary-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Modern Large](oup-modern-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Modern Medium](oup-modern-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Modern Small](oup-modern-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Traditional Large](oup-traditional-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Traditional Medium](oup-traditional-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP Traditional Small](oup-traditional-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [Oxford Internet Institute DPhil Thesis](oxford-oii-dphil) | `apa` | [Oxford Internet Institute 2026–27 DPhil Handbook, §§7.1 and 7.3](https://www.oii.ox.ac.uk/wp-content/uploads/2026/10/OII-DPhil-Handbook-2026-27-final-v1.0.pdf) |
| [Oxford Mathematical Institute DPhil Thesis](oxford-mathematics-dphil) | `springer-lecture-notes-in-computer-science-alphabetical` | [University of Oxford Mathematical Institute, A Thesis Class (ociamthesis)](https://www.maths.ox.ac.uk/members/it/faqs/latex/thesis-class) |
| [Pattern Recognition and Artificial Intelligence Submission](prai-journal-submission) | Zotero 中文样式 | [《模式识别与人工智能》作者中心《论文模板》及《投稿须知》](https://manu35.magtech.com.cn/JournalX_prai/basicinfo/viewHtmlFile.action?id=23) |
| [Peer Community In Preprint Submission](peer-community-in-preprint-submission) | `elsevier-harvard` | [Peer Community In preprint submission template (PCI first-page mode)](https://www.overleaf.com/latex/templates/pci-and-peer-community-journal/htqvgtcwzxxz) |
| [Peking Union Medical College graduate thesis](pumc-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京协和医学院研究生学位论文写作规范](https://graduate.pumc.edu.cn/pyb/info/1102/1464.htm) |
| [Peking University graduate thesis](pku-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [北京大学研究生院学位论文模板及现行终稿提交要求](https://grs.pku.edu.cn/xwgz11/xwsy11/bsxw111/gztz09/59697373f2ba40acbc95918ac3fb9d36.htm) |
| [Petroleum Exploration and Development Chinese Submission](petroleum-exploration-development-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《石油勘探与开发》编辑部现行投稿须知](https://www.cpedm.com/CN/column/column5.shtml) |
| [Philosophical Research Submission](philosophical-research-cn-submission) | Zotero 中文样式 | [《哲学研究》编辑部投稿须知](https://zxyj.cbpt.cnki.net/portal/journal/portal/client/news/zxyj_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [Pingdingshan University School of Information Engineering course paper](pdsu-information-engineering-course-paper) | `gb-t-7714-2015-numeric` | [平顶山学院信息工程学院课程论文（设计）撰写基本规范（含封面）](https://xgy.pdsu.edu.cn/info/1096/2600.htm) |
| [PLOS ONE single-column manuscript](plos-one-manuscript) | `plos` | [PLOS ONE official initial submission guidance and v3.8 authoring kit](https://journals.plos.org/plosone/s/latex) |
| [PNAS Research Report Submission](pnas-research-report-submission) | `pnas` | [PNAS official research report submission template](https://www.overleaf.com/latex/templates/template-for-preparing-your-research-report-submission-to-pnas-using-overleaf-2023/whbdryzwztnd) |
| [PolyU MSc in Electronic and Information Engineering Dissertation](polyu-eie-msc-dissertation) | `apa` | [PolyU MSc EIE 2026–27 Programme Requirement Document: Appendix II §4](https://www.polyu.edu.hk/eee/-/media/department/eee/content/study/programme-documents/msc/msc_eie_46011_prd_2026-27.pdf?hash=948085D5516891997DCCDEE5BD61616D&rev=941d21951f5f4485b6afa5376e1c45f2#page=133) |
| [Population Research Submission](population-research-cn-submission) | Zotero 中文样式 | [《人口研究》投稿须知（2027）](https://rkyj.ruc.edu.cn/CN/item/downloadFile.jsp?filedisplay=20261211092020.pdf) |
| [Power System Technology Chinese Submission](power-system-technology-cn-submission) | `gb-t-7714-2015-numeric` | [中国电机工程学会：期刊官网入口](https://www.csee.org.cn/portal/xhnbtzgg/20260417/37473.html) |
| [Proceedings of the American Mathematical Society Submission](ams-proceedings-mathematics-submission) | `elsevier-with-titles-alphabetical` | [American Mathematical Society official PROC author template](https://www.overleaf.com/latex/templates/latex-template-for-the-proceedings-of-the-american-mathematical-society-proc/cgzwtjhcqtwf) |
| [Proceedings of the CSEE manuscript](proceedings-csee-cn-submission) | Zotero 中文样式 | [《中国电机工程学报》编辑部正式论文版式与投稿说明](https://epjournal.csee.org.cn/zh/news/526892/) |
| [Psychological Development and Education Submission](psychological-development-and-education-cn-submission) | Zotero 中文样式 | [《心理发展与教育》官方投稿须知](https://devpsy.bnu.edu.cn/CN/column/column3.shtml) |
| [Psychometrika Research Manuscript](psychometrika-research-submission) | `apa` | [Cambridge University Press Psychometrika Word cover and anonymised manuscript templates](https://www.cambridge.org/core/journals/psychometrika/information/author-instructions/preparing-your-materials) |
| [PVLDB / VLDB Two-Column Submission](pvldb-v20-submission) | `association-for-computing-machinery` | [VLDB 2027 / PVLDB Vol. 20 official formatting guidelines and manuscript template](https://www.vldb.org/2027/formatting-guidelines.html) |
| [Qingdao University of Science and Technology Environmental and Safety Engineering Internship Report](qust-environment-holiday-internship-report) | `gb-t-7714-2015-numeric` | [学院现行下载中心的假期专业自主实习报告Word](https://ha.qust.edu.cn/info/1034/2757.htm) |
| [Qingdao University of Science and Technology Undergraduate Thesis Proposal](qust-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [2027届教务处通知附件1，青科大字〔2026〕165号表2](https://jw.qust.edu.cn/info/1069/10262.htm) |
| [Qingdao University Undergraduate Thesis or Design Report](qdu-regular-undergraduate) | Zotero 中文样式 | [青岛大学本科毕业论文（设计）基本规范要求](https://qdzgxy.qdu.edu.cn/info/1237/1667.htm) |
| [Qinghai University Graduate Thesis in Chinese](qhu-graduate-thesis) | Zotero 中文样式 | [青大研院字〔2019〕14号 青海大学研究生学位论文写作规范及封面声明样式](https://mks.qhu.edu.cn/xzzq/9b89e885462a4bc996867351141b0034.htm) |
| [Qinghai University undergraduate thesis](qhu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [青海大学本科生毕业论文（设计）指导手册](https://jwc1.qhu.edu.cn/docs/2025-09/0d469f37bb724173aedd5af52d5513cf.pdf) |
| [Qiqihar Medical University Medical Technology Undergraduate Thesis Proposal](qmu-meditech-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知所附正式 Word 格式](https://meditech.qmu.edu.cn/2026/1211/c1461a212985/page.htm) |
| [Quanzhou Ocean Institute Work Placement Report](qzoi-work-placement-report) | `china-national-standard-gb-t-7714-2015-numeric` | [泉州海洋职业学院实习实施手册：岗位实习报告](https://www.qzoi.edu.cn/__local/5/26/3C/A6E18CEEB2FDDDE6DCF5758FE22_EEB5235E_165719.pdf) |
| [Railway Locomotive and Car Submission](railway-locomotive-and-car-cn-submission) | `gb-t-7714-2025-numeric` | [《铁道机车车辆》编辑部现行投稿模板](https://tdjc.cbpt.cnki.net/portal/journal/portal/client/download/TDJC_a6ca31d7-fa4f-4f3d-a30c-bfb23189f0ea) |
| [Reinforcement Learning Journal paper](reinforcement-learning-journal-submission) | `association-for-computational-linguistics` | [Reinforcement Learning Journal author instructions and style files](https://rlj.org/authors-guide) |
| [Renmin University of China undergraduate thesis](ruc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国人民大学图书馆本科毕业论文官方模板](https://lib.ruc.edu.cn/docs/2026-06/d39e8e6dbd9f485d93a1e193344f78fa.docx) |
| [Rice University Dissertation & Thesis](rice-dissertation-thesis) | `chicago-author-date` | [Rice University Thesis Format Guidelines (Updated August 2026)](https://graduate.rice.edu/academics/candidacy-defense-thesis-submission/thesisformat) |
| [ROBOT Journal Named and Double-Blind Submission](robot-journal-submission) | Zotero 中文样式 | [中国科学院沈阳自动化所《机器人》投稿指南和官方 Word / LaTeX 下载](https://robot.sia.cn/xiazaizhongxin) |
| [Robotics: Science and Systems 2027 Paper](rss-2027-submission) | `springer-lecture-notes-in-computer-science-alphabetical` | [Robotics: Science and Systems 2027 official paper format and author template](https://roboticsconference.org/information/cfp/) |
| [Royal Society of Chemistry Article Manuscript](rsc-article-submission) | `royal-society-of-chemistry` | [Royal Society of Chemistry Article templates](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/article-templates) |
| [Safety and Environmental Engineering Submission](safety-and-environmental-engineering-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《安全与环境工程》编辑部投稿指南与论文模板](https://ktaq.cbpt.cnki.net/portal) |
| [Sage A4 Two-column Submission (Harvard)](sage-a4-harvard-submission) | `sage-harvard` | [Sage Author Gateway and official Sage class guide](https://www.sagepub.com/journals/information-for-authors/preparing-your-manuscript) |
| [SCAU School of Public Administration Lab Report](scau-public-administration-lab-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://ggglxy.scau.edu.cn/2024/0307/c11882a367777/page.htm) |
| [Science Advances Research Article Initial Submission](science-advances-research-article-initial) | `science` | [Science Advances initial manuscript and supplement instructions](https://www.science.org/content/page/science-advances-information-authors) |
| [Science and Society Submission](science-and-society-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《科学与社会》编辑部当前稿件格式模板](https://kxsy.cbpt.cnki.net/portal/journal/portal/client/download/kxsy_1c8301ae-e7e3-4213-af6d-7401fedd8bf0) |
| [Science Research Article Submission](science-research-article-submission) | `science` | [AAAS Science-family LaTeX manuscript template](https://www.overleaf.com/latex/templates/latex-template-for-science-family-journals/kjytmmfyxthd) |
| [Scientia Agricultura Sinica Chinese Research Submission](scientia-agricultura-sinica-cn-submission) | Zotero 中文样式 | [《中国农业科学》编辑部征稿简则](https://www.chinaagrisci.com/CN/column/column5.shtml) |
| [Scientia Silvae Sinicae Chinese Research Submission](scientia-silvae-sinicae-cn-research-submission) | Zotero 中文样式 | [编辑部投稿须知与2025投稿参考样式](https://www.linyekexue.net/CN/column/column11.shtml) |
| [Scientia Sinica Informationis Chinese Submission](scientia-sinica-informationis-cn-submission) | Zotero 中文样式 | [《中国科学：信息科学》中文版投稿模板与指南](https://scis.scichina.com/) |
| [Scientia Sinica Mathematica Submission](scientia-sinica-mathematica-cn-research-submission) | `association-for-computing-machinery` | [《中国科学：数学》官方中文LaTeX投稿模板](https://www.scicloudcenter.com/SSM/fileNotLogin/download) |
| [Scientia Sinica Physica, Mechanica & Astronomica initial submission](scientia-sinica-physics-cn-initial) | Zotero 中文样式 | [《中国科学：物理学 力学 天文学》中文初投稿须知及模板](https://www.scicloudcenter.com/SSPMA/fileNotLogin/download) |
| [Scientia Sinica Technologica Chinese Submission](scientia-sinica-technologica-cn-submission) | Zotero 中文样式 | [《中国科学：技术科学》编辑部论文模板](https://www.scicloudcenter.com/SST/fileNotLogin/download) |
| [Scientia Sinica Vitae Chinese Research Submission](scientia-sinica-vitae-cn-submission) | Zotero 中文样式 | [《中国科学：生命科学》中文官方稿件准备与投稿须知](https://www.scicloudcenter.com/SSV/fileNotLogin/instructions) |
| [SCUT School of Design undergraduate design thesis](scut-undergraduate-design-2026) | Zotero 中文样式 | [华南理工大学设计学院2026届创作规范、撰写规范及格式范例](https://www2.scut.edu.cn/design/2025/1125/c38633a611298/page.htm) |
| [SCUT Undergraduate Situation and Policy Course Paper](scut-situation-policy-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://www2.scut.edu.cn/politics/2026/0928/c14258a636593/page.htm) |
| [SDUST master’s thesis in engineering](sdust-engineering-masters-thesis) | `gb-t-7714-2015-numeric` | [山东科技大学研究生学位论文撰写规定](https://yjsy.sdust.edu.cn/info/1128/2717.htm) |
| [Seoul National University Graduate Thesis and Dissertation](snu-graduate-thesis) | `apa` | [Seoul National University Library: Official Thesis Format and Submission](https://lib.snu.ac.kr/using/thesis/submission/s-guide/) |
| [Shaanxi Normal University academic master’s thesis](snnu-academic-masters-thesis) | `gb-t-7714-2015-numeric` | [陕西师范大学博士、硕士学位论文规范（2023年修订）](https://newyjs.snnu.edu.cn/info/1030/6410.htm) |
| [Shaanxi Normal University School of History and Civilization undergraduate thesis](snnu-history-undergraduate-thesis) | Zotero 中文样式 | [历史文化学院本科毕业论文（设计）写作规范及引文规定](https://his.snnu.edu.cn/info/1052/325701.htm) |
| [Shandong Jianzhu University Graduate Thesis](sdjzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [山东建筑大学研究生处2026版撰写指南与撰写模板](https://www.sdjzu.edu.cn/yjsc/info/1048/3141.htm) |
| [Shandong Normal University Graduate Thesis](sdnu-graduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学研究生学位论文基本格式要求（山东师大研字〔2019〕32号）](https://www.yjs.sdnu.edu.cn/info/1026/3921.htm) |
| [Shandong Normal University Undergraduate Thesis](sdnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学本科生学位论文基本格式要求及维护版1.1完整样](https://github.com/RuYunW/SDNU-LaTeX-bachelor-2021) |
| [Shandong Technology and Business University Accounting Lab Report](sdtbu-accounting-lab-report) | `gb-t-7714-2015-numeric` | [学院正式报告格式](https://kj.sdtbu.edu.cn/info/1331/3837.htm) |
| [Shandong University Continuing Education Undergraduate Thesis](sdu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [山东大学高等学历继续教育本科毕业论文官方模板与撰写规范](https://www.onlines.sdu.edu.cn/mh/news/info?_enctoken=e6fd5b33fd1ce94d4fb411014972f8f9&id=5112&pid=1&typeid=3) |
| [Shandong University Continuing Education Undergraduate Thesis Proposal](sdu-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [山东大学高等学历继续教育本科毕业论文开题报告官方模板](https://www.onlines.sdu.edu.cn/mh/news/info?_enctoken=e6fd5b33fd1ce94d4fb411014972f8f9&id=5112&pid=1&typeid=3) |
| [Shandong University Environmental Science and Engineering Undergraduate Thesis](sdu-environment-undergraduate-thesis) | Zotero 中文样式 | [校方本科毕业论文规范及样式](https://huanke.sdu.edu.cn/info/1024/6133.htm) |
| [Shandong University lab report](sdu-simple-lab-report) | `gb-t-7714-2015-numeric` | [清单指定的山东大学学生维护版式](https://typst.app/universe/package/unofficial-sdu-lab-report/) |
| [Shandong University of Science and Technology Electronic Laboratory Report](sdust-undergraduate-electronic-lab-report) | `gb-t-7714-2015-numeric` | [山东科技大学《实验室工作文件汇编》实践教学环节课程考核资料（一）](https://aqjxzx.sdust.edu.cn/__local/C/CC/1A/2704456D76FC83891B8C97A1BA5_3B12397A_52F546.pdf#page=25) |
| [Shandong University of Science and Technology law and public administration master’s thesis](sdust-wenfa-master-thesis) | `gb-t-7714-2015-note` | [山东科技大学文法学院硕士学位论文排版打印格式规范](https://wenfa.sdust.edu.cn/info/1087/2934.htm) |
| [Shandong University of Science and Technology Undergraduate Thesis](sdust-regular-undergraduate) | Zotero 中文样式 | [山东科技大学2026届本科毕业设计（论文）工作通知及附件7规范格式](https://jwc.sdust.edu.cn/info/1012/4395.htm) |
| [Shandong University of Technology Computer Science Undergraduate Thesis or Capstone](sdut-computing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [计算机科学与技术学院毕业设计（论文）撰写规范](https://jsjxy.sdut.edu.cn/2024/0603/c7529a517524/page.htm) |
| [Shanghai Business School Continuing Education Undergraduate Thesis or Design](sbs-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海商学院高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://cj.sbs.edu.cn/tzgg/bd975bb58f8443a2a586dd42bc13a4dc.htm) |
| [Shanghai Business School Continuing Education Undergraduate Thesis Proposal](sbs-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海商学院高等学历继续教育本科毕业论文开题报告官方模板](https://cj.sbs.edu.cn/tzgg/bd975bb58f8443a2a586dd42bc13a4dc.htm) |
| [Shanghai Business School continuing-education vocational survey report](sbs-continuing-vocational-survey-report) | `gb-t-7714-2015-numeric` | [上海商学院继续教育学院2027届专科调查报告工作包文件01及02](https://cj.sbs.edu.cn/xljy/xljytzgg/a960f2de0fab4c14844d407e129f268c.htm) |
| [Shanghai Business School graduate course paper](sbs-graduate-course-paper) | `gb-t-7714-2015-numeric` | [上海商学院研究生课程论文官方模板](https://yjs.sbs.edu.cn/xzzx/pygzxz/777434fe80de4980a3558a84c64c61b7.htm) |
| [Shanghai Dianji University graduate professional practice report](sdju-professional-practice-report) | `gb-t-7714-2015-numeric` | [学校发布的上海电机学院研究生专业实践总结报告模板](https://yjs.sdju.edu.cn/2022/0909/c525a100163/page.htm) |
| [Shanghai Dianji University master’s thesis proposal](sdju-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海电机学院硕士研究生学位论文开题报告官方模板](https://yjs.sdju.edu.cn/2022/0909/c525a100165/page.htm) |
| [Shanghai Donghai Vocational and Technical College Graduation Internship Report](esu-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [上海东海职业技术学院毕业实习工作管理办法附件2：毕业实习报告撰写规范](https://xxgk.esu.edu.cn/2025/1028/c6189a78620/page.htm) |
| [Shanghai International Studies University English Language and Literature graduate thesis](shisu-english-literature-graduate-thesis) | `apa` | [英语语言文学研究生学位论文格式规范](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/43473032-3cb2-43b9-9bf5-65d50d8519bd.pdf) |
| [Shanghai International Studies University French Language and Literature Graduate Thesis](shisu-french-literature-graduate-thesis) | `chicago-notes-bibliography` | [上海外国语大学研究生院：《研究生学位论文格式规范指导（法语语言文学）》](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/994a82c4-a232-4ae2-8f32-6361a426368d.pdf) |
| [Shanghai International Studies University graduate thesis](shisu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [上海外国语大学研究生学位论文格式基本要求](https://graduate.shisu.edu.cn/3a/19/c8885a14873/page.htm) |
| [Shanghai International Studies University Master’s Thesis in International Chinese Language Education](shisu-chinese-international-education-masters-thesis) | `gb-t-7714-2015-author-date` | [上海外国语大学研究生院：汉语国际教育硕士学位论文格式规范指导](https://graduate.shisu.edu.cn/_upload/article/34/80/bd4949214d11ab764fb3259a644c/57e73940-f82e-4118-92c3-8b0c16e76f58.pdf) |
| [Shanghai International Studies University undergraduate thesis](shisu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [上海外国语大学本科生毕业论文（设计）撰写规范](https://newoaa.shisu.edu.cn/3c/d4/c6354a212180/page.htm) |
| [Shanghai Jiao Tong University Bachelor’s Thesis](sjtu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海交通大学计算机学院发布的中、英文版《本科学位论文格式模板》Word 原件](https://www.cs.sjtu.edu.cn/jxsj_kcsj_bysj.html) |
| [Shanghai Jiao Tong University doctoral annual progress report](sjtu-doctoral-annual-progress) | `gb-t-7714-2015-numeric` | [上海交通大学研究生院培养管理官方表](https://gs.sjtu.edu.cn/xzzx/pygl) |
| [Shanghai Jiao Tong University master’s and doctoral thesis](sjtu-graduate) | `china-national-standard-gb-t-7714-2015-numeric` | [上海交通大学博士、硕士学位论文撰写指南](https://gs.sjtu.edu.cn/post/detail/Z3MzNDA0) |
| [Shanghai Jiao Tong University master’s thesis midterm report](sjtu-masters-midterm-report) | `gb-t-7714-2015-numeric` | [上海交通大学硕士学位论文中期检查报告（官方表）](https://smse.sjtu.edu.cn/storage/aero/web/cn/article/2024/08/9d3b347aa6ccf5e75eb5033b996f575e.pdf) |
| [Shanghai Jiao Tong University ME graduate thesis proposal](sjtu-me-graduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [机械与动力工程学院硕士开题通知及附件1](https://me.sjtu.edu.cn/YanJS/masternotice/7709.html) |
| [Shanghai Jiao Tong University OCE undergraduate project proposal](sjtu-oce-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [船建学院关于2027届全日制本科生毕业设计（论文）工作的安排](https://oce.sjtu.edu.cn/bksjwb_tzgg/15871.html) |
| [Shanghai Maritime University SEM undergraduate thesis proposal](shmtu-sem-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校发布的上海海事大学经济管理学院本科开题报告模板](https://sem.shmtu.edu.cn/ug/2024/1112/c10991a240252/page.htm) |
| [Shanghai Normal University graduate thesis](shnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学研究生学位论文撰写规范](https://yjsc.shnu.edu.cn/67/21/c17213a747297/page.psp) |
| [Shanghai Normal University Humanities Undergraduate Thesis](shnu-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海师范大学教务处：本科毕业论文撰写规范及文科模板](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [Shanghai Normal University undergraduate science and engineering thesis](shnu-science-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学本科毕业论文（设计）撰写与装订要求及理工科参考样式](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [Shanghai University of Engineering Science undergraduate thesis](sues-2027-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [上海工程技术大学 2027 届本科毕业设计（论文）工作安排，附件3第18–21项](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [Shanghai University of Engineering Science undergraduate thesis proposal](sues-2027-undergraduate-proposal) | `chinese-gb7714-2005-numeric` | [上海工程技术大学 2027 届本科毕业设计（论文）工作安排及附件3](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [Shanghai University of Finance and Economics Graduate Thesis](sufe-graduate-thesis) | Zotero 中文样式 | [上海财经大学研究生学位论文写作规范](https://gs.sufe.edu.cn/Home/Detail/5559) |
| [Shanghai University of Finance and Economics Mathematics Graduate Thesis Proposal](sufe-math-graduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学数学学院毕业论文与开题模板下载：研究生开题报告模板](https://math.sufe.edu.cn/ab/2f/c4135a240431/page.htm) |
| [Shanghai University of Finance and Economics SCAI Master’s Thesis](sufe-scai-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学计算机与人工智能学院学位论文模板](https://scai.sufe.edu.cn/ca/24/c19196a248356/page.htm) |
| [Shanghai University of Finance and Economics Undergraduate Thesis](sufe-undergraduate-thesis) | Zotero 中文样式 | [上海财经大学教务处毕业论文规定及材料](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [Shanghai University of Traditional Chinese Medicine Graduate Thesis](shutcm-graduate-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学研究生院：研究生学位论文写作指南](https://yjsy.shutcm.edu.cn/2024/0923/c1150a162167/page.htm) |
| [Shanghai University Undergraduate Thesis](shu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海大学本科生院本科毕业论文（设计）格式模板](https://cj.shu.edu.cn/DataInterface/%E4%B8%8A%E6%B5%B7%E5%A4%A7%E5%AD%A6%E6%9C%AC%E7%A7%91%E6%AF%95%E4%B8%9A%E8%AE%BA%E6%96%87%EF%BC%88%E8%AE%BE%E8%AE%A1%EF%BC%89%E6%92%B0%E5%86%99%E6%A0%BC%E5%BC%8F%E6%A8%A1%E6%9D%BF.pdf) |
| [Shanghai Vocational College of Science and Technology Integrated Practice Report](scst-integrated-practice-report) | `china-national-standard-gb-t-7714-2015-numeric` | [上海科学技术职业学院毕业综合实践报告撰写规范](https://webplus.scst.edu.cn/_s50/47/52/c2113a18258/page.psp) |
| [ShanghaiTech University graduate thesis](shanghaitech-graduate-thesis) | `gb-t-7714-2015-author-date` | [上海科技大学论文撰写要求及封面](https://github.com/lirundong/shtthesis/tree/8b8218740552633825364cc0fb4b2f93871fe6ad) |
| [ShanghaiTech University undergraduate thesis](shanghaitech-undergraduate-thesis) | Zotero 中文样式 | [上海科技大学论文撰写要求及封面](https://faculty.sist.shanghaitech.edu.cn/office/Academics/Undergraduate/Course/Undergraduate_final_project.htm) |
| [Shantou University undergraduate thesis and project](stu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [汕头大学本科毕业论文（设计）工作管理办法及本科撰写版式](https://jwc.stu.edu.cn/info/1393/3997.htm) |
| [Shanxi Polytechnic College Business Work Placement Report](sxzy-business-placement-report) | `gb-t-7714-2015-numeric` | [工商管理系岗位实习下载专区及实习报告格式要求](https://www.sxzy.edu.cn/gsglx/xzzx.htm) |
| [Shanxi University continuing education undergraduate thesis](sxu-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学高等学历继续教育毕业论文写作要求与模板](https://jxjyxy.sxu.edu.cn/xljy/xljytzgg/9cd6ee0e66644d34b03ff3851e6ccc47.htm) |
| [Shanxi University graduate thesis in English](sxu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及英文版参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [Shanxi University humanities and social sciences graduate thesis](sxu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及人文社科类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [Shanxi University regular undergraduate thesis and design report](sxu-regular-undergraduate-thesis) | Zotero 中文样式 | [山西大学本科毕业论文（设计）打印与装订格式（参考）](https://jwc.sxu.edu.cn/sjjx/sxsx/8d559ab053f44007a326526909772f29.htm) |
| [Shanxi University self-study undergraduate English thesis](sxu-self-study-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [山西大学高等教育自学考试英语专业论文格式要求](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [Shanxi University self-study undergraduate thesis](sxu-self-study-undergraduate-thesis) | `gb-t-7714-2015-note` | [山西大学高等教育自学考试毕业论文撰写规范及模板](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [Shanxi University Self-study Undergraduate Thesis Proposal](sxu-self-study-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [山西大学继续教育学院2027上半年通知附件2](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [Shanxi University STEM graduate thesis](sxu-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及理工农医类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [Shenyang Aerospace University Materials Undergraduate Proposal](sau-materials-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [材料科学与工程学院本科教学管理文件汇编：毕设论文开题报告格式及附件2](https://clxy.sau.edu.cn/info/1062/1205.htm) |
| [Shenzhen University Undergraduate Thesis](szu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [深圳大学教务部本科毕业论文（设计）撰写规范及要求](https://jwb.szu.edu.cn/info/1358/2010.htm) |
| [SHIEP Computing Undergraduate Graduation Internship Report](shiep-computing-undergraduate-graduation-internship-report) | `gb-t-7714-2015-numeric` | [上海电力大学计算机科学与技术学院毕业实习报告 Word 原件（两个专业方向）](https://jsjxy.shiep.edu.cn/_t189/9b/78/c3790a236408/page.htm) |
| [SHIEP Outstanding Capstone Short Paper](shiep-undergraduate-capstone-short-paper) | `gb-t-7714-2015-numeric` | [上海电力大学《优秀毕业设计小论文》学校 Word 样张](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [SHIEP Undergraduate Capstone Midterm Review](shiep-undergraduate-thesis-midterm-report) | `gb-t-7714-2015-numeric` | [上海电力大学电气工程学院《本科毕业设计（论文）中期检查表》新版 Word 原件](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [SHIEP Undergraduate Capstone Proposal](shiep-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海电力大学电气工程学院《本科毕业设计（论文）开题报告》新版 Word 原件](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [SHIEP Undergraduate Thesis and Capstone](shiep-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海电力大学本科生毕业设计（论文）撰写规范、示范文本、正式封面及声明](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [Shihezi University graduate thesis](shzu-graduate-thesis) | Zotero 中文样式 | [石河子大学学位论文格式要求与写作规范](https://yjsh.shzu.edu.cn/2021/0315/c9076a154304/page.htm) |
| [Shihezi University Water Conservancy and Civil Engineering undergraduate thesis](shzu-water-civil-undergraduate-thesis) | Zotero 中文样式 | [石河子大学本科毕业论文（设计）格式、书写规范](https://sjxy.shzu.edu.cn/2024/0428/c6912a201855/page.htm) |
| [Shijiazhuang University Practical Placement Report](sjzcu-practical-placement-report) | `gb-t-7714-2015-numeric` | [学校/学院实习报告正式格式](https://lxy.sjzc.edu.cn/columns/2354aabc-d4d7-42d5-8b09-c88ff7d7d621/202304/21/23c28efe-ed00-422d-81cd-b688631bece5.html) |
| [SHMTU SEM Graduate Thesis Proposal and Interim Report](shmtu-sem-graduate-thesis-review-report) | `gb-t-7714-2015-numeric` | [上海海事大学经济管理学院 2026 年 9 月现行开题与中期报告原件](https://sem.shmtu.edu.cn/gs/ktwzqbg/list.htm) |
| [SHOU College of Engineering Undergraduate Thesis](shou-engineering-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院《毕业论文（设计）模板及撰写规范》2025 年发布样本](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [SHOU Engineering Undergraduate Thesis Literature Review](shou-engineering-undergraduate-literature-review) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院 2025 年发布的学生用表：《毕业论文（设计）文献综述》](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [SHOU Engineering Undergraduate Thesis Midterm Review](shou-engineering-undergraduate-thesis-midterm-report) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院《毕业论文（设计）中期检查表一（师生用）》Word 原件](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [SHOU Engineering Undergraduate Thesis Proposal](shou-engineering-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [上海海洋大学工程学院 2025 年发布的学生用表：《毕业论文（设计）开题报告》](https://gcxy.shou.edu.cn/2025/1029/c15653a347631/page.htm) |
| [SHUPL Student Internship Summary](shupl-student-internship-report) | `gb-t-7714-2015-numeric` | [上海政法学院教务处：上海政法学院学生实习总结（2026年10月21日发布）](https://www.shupl.edu.cn/jwc/2111/list.psp) |
| [SHUPL Undergraduate Thesis Proposal](shupl-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海政法学院教务处：上海政法学院本科毕业论文开题报告（2026年10月21日发布）](https://www.shupl.edu.cn/jwc/2111/list.psp) |
| [SHUTCM continuing education Chinese pharmacy thesis](shutcm-continuing-education-pharmacy-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学中药学专业论文规范](https://jxjy.shutcm.edu.cn/2925/list.htm) |
| [SHUTCM continuing education nursing thesis](shutcm-continuing-education-nursing-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学护理学专业论文规范](https://jxjy.shutcm.edu.cn/_t166/2026/1110/c2912a177389/page.psp) |
| [SHUTCM Graduate Thesis Research Proposal](shutcm-graduate-research-proposal) | `gb-t-7714-2015-numeric` | [上海中医药大学研究生院《开题报告书（2025版）》Word](https://yjsy.shutcm.edu.cn/2015/0512/c1152a23601/page.htm) |
| [SIAM Standard Journal Submission](siam-standard-journal-submission) | `association-for-computing-machinery` | [SIAM Standard Journal Macros and Article Sample](https://epubs.siam.org/journal-authors) |
| [Sichuan Agricultural University Crop Science Undergraduate Proposal](sicau-crop-science-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [本科毕业论文（设计）开题报告撰写规范](https://syzx.sicau.edu.cn/info/1025/1410.htm) |
| [Sichuan Agricultural University Crop Science Undergraduate Thesis](sicau-crop-science-undergraduate-thesis) | Zotero 中文样式 | [作物科学实验教学示范中心 本科毕业论文（设计）撰写规范](https://syzx.sicau.edu.cn/info/1025/1081.htm) |
| [Sichuan Normal University Life Sciences Laboratory Report Book](sicnu-life-sciences-laboratory-book) | `china-national-standard-gb-t-7714-2015-numeric` | [生命科学学院实验报告模板（2026 实验作业通知附件）](https://bio.sicnu.edu.cn/_wx/_wx_home_news_i.aspx?iid=639106512927452976&said=635149202830329297) |
| [Sichuan University Adult Education Undergraduate Thesis](scu-adult-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [四川大学继续教育学院成人教育本科学位申请论文格式样本](https://cce.scu.edu.cn/mana/view/home/news.do?id=5869) |
| [Sichuan University Business School MEM and MPAcc Thesis](scu-business-professional-master-thesis) | `gb-t-7714-2015-numeric` | [四川大学商学院工程管理与会计硕士论文格式](https://me.scu.edu.cn/index/news/download/?id=75d7f3df404648ce86ea1d5462822c72) |
| [Sichuan University Computer Science Undergraduate Thesis](scu-computer-undergraduate-thesis-2026) | `gb-t-7714-2015-numeric` | [四川大学计算机学院2026届Word范本及学生维护的LaTeX复核参考](https://github.com/DavidZHY/SCU-Undergraduate-Thesis-Template/tree/f1ecd22aa3703addcbf95287d76ffd8af2edb6af) |
| [Sichuan University MEM Thesis Proposal](scu-mem-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://me.scu.edu.cn/index/news/download/?id=6e9ddfe8986b4da08aa14adf6b86a7d8) |
| [SJTU Undergraduate Capstone Assignment](sjtu-undergraduate-capstone-assignment) | `gb-t-7714-2015-numeric` | [上海交通大学本科毕业设计（论文）2026 版任务书 Word 原件](https://sais.sjtu.edu.cn/bks_xzzq/554.html) |
| [SJTU Undergraduate Capstone Midterm Report](sjtu-undergraduate-capstone-midterm) | `gb-t-7714-2015-numeric` | [上海交通大学本科毕业设计（论文）2026 版中期检查报告 Word 原件](https://sais.sjtu.edu.cn/bks_xzzq/554.html) |
| [SMU Undergraduate Course Design and Practice Report](shmtu-undergraduate-course-practice-report) | `gb-t-7714-2015-numeric` | [上海海事大学经济管理学院：本科常用表格公布的课程设计、实习与实训实践报告 Word 原件](https://sem.shmtu.edu.cn/ug/10997/list.htm) |
| [Social Sciences in China Chinese-Language Submission](social-sciences-in-china-cn-submission) | Zotero 中文样式 | [中国社会科学杂志社投稿须知（第一项）](https://sscp.cssn.cn/tsgpt/202510/t20251031_5922424.shtml) |
| [Sociological Studies Submission](sociological-studies-cn-submission) | Zotero 中文样式 | [《社会学研究》编辑部投稿指南](https://shxyj.ajcass.com/Home/channel?ChannelUrl=tgyq) |
| [Soochow University humanities graduate thesis](suda-humanities-graduate-thesis-2026) | Zotero 中文样式 | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [Soochow University STEM graduate thesis](suda-stem-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [Soochow University undergraduate thesis](suda-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [苏州大学本科毕业设计（论文）工作办法、装订及打印格式](https://ssis.suda.edu.cn/_upload/article/files/9c/fe/39e8a21c4d8cb8f549fba938f226/1036d39f-3840-40be-8871-5e50e7fc8550.pdf#page=19) |
| [South China Agricultural University Doctoral Thesis](scau-doctoral-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [South China Agricultural University Master Thesis](scau-master-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [South China Agricultural University Undergraduate Thesis or Design Project](scau-undergraduate-thesis) | Zotero 中文样式 | [华南农办〔2024〕56号及2027届通知附件3](https://dongke.scau.edu.cn/2026/1116/c711a451608/page.htm) |
| [South China Normal University Computing Academic Thesis](scnu-computing-academic-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0812 计算机科学与技术规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666256542032.zip) |
| [South China Normal University Electronic Information Professional Master’s Thesis](scnu-electronic-information-professional-masters) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0854 电子信息规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666077974369.zip) |
| [South China Normal University Undergraduate Thesis](scnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学本科毕业论文（设计）撰写基本规范](https://statics.scnu.edu.cn/pics/life/2025/0321/1742528095935821.pdf) |
| [South China Sea Journal Submission](south-china-sea-journal-cn-submission) | `chinese-gb7714-2005-numeric` | [《南海学刊》编辑部现行投稿体例与模板](https://nhxk.cbpt.cnki.net/portal/journal/portal/client/news/be2e447069c828e094c7c6781c35a900) |
| [South China University of Technology academic doctoral thesis](scut-academic-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology academic master thesis](scut-academic-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology professional doctoral thesis](scut-professional-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology professional master thesis](scut-professional-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [Southeast University Graduate Thesis](seu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学研究生院《研究生学位论文格式规定》](https://seugs.seu.edu.cn/2023/0424/c28878a442680/page.htm) |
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
| [SPIE Journal Manuscript](spie-journals-submission) | `spie-journals` | [SPIE official journal manuscript template](https://www.overleaf.com/latex/templates/spie-journal-papers-sample-manuscript-showing-style-and-formatting-specifications/vdydzwfvfvqg) |
| [Springer Nature sn-jnl (double column)](springer-nature-sn-jnl-double) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Springer Nature sn-jnl (single column)](springer-nature-sn-jnl-single) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Stanford University Axess Dissertation or Engineer Thesis](stanford-axess-thesis) | `apa` | [Stanford Registrar: format requirements and PhD / Engineer title-page samples](https://studentservices.stanford.edu/my-academics/earn-my-degree/graduate-degree-progress/dissertations-and-theses/prepare-your-work-0) |
| [Statistical Research Submission](statistical-research-cn-submission) | `gb-t-7714-2015-author-date` | [《统计研究》投稿须知与基本版式](https://tjyj.cbpt.cnki.net/portal) |
| [SUFE Undergraduate Thesis Proposal](sufe-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海财经大学教务处《本科毕业论文开题报告》现行 Word 表单](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [Sun Yat-sen University graduate thesis (August 2024 common format)](sysu-graduate-2024) | Zotero 中文样式 | [中山大学研究生学位论文格式要求（2024年8月修订），2026年9月通知附件7](https://zssom.sysu.edu.cn/article/12170) |
| [Sun Yat-sen University MPA thesis](sysu-mpa) | `apa-6th-edition` | [中山大学 MPA 学位论文格式规范（2023年12月修订）；2026年通知附件3](https://mpa.sysu.edu.cn/article/807) |
| [Sun Yat-sen University School of Science Production Internship Report](sysu-science-production-internship-report) | `gb-t-7714-2015-numeric` | [中山大学理学院实习申请表和实习报告模板·生产实习报告表](https://science.sysu.edu.cn/article/488) |
| [Sun Yat-sen University School of Tourism Management Internship Log](sysu-tourism-internship-log) | `gb-t-7714-2015-numeric` | [中山大学旅游学院本科毕业实习安排·实习日志原模板](https://stm.sysu.edu.cn/node/2949) |
| [Sun Yat-sen University Undergraduate Internship Report](sysu-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [现行官方格式模板](https://lingnan.sysu.edu.cn/undergraduateprogram/article/625) |
| [Sun Yat-sen University undergraduate thesis](sysu-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中山大学本科毕业论文（设计）写作与印制规范（2027 届通知附件）](https://seit.sysu.edu.cn/article/3111) |
| [Sun Yat-sen University Undergraduate Thesis Proposal](sysu-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [现行官方格式模板](https://stm.sysu.edu.cn/article/5618) |
| [Sun Yat-sen University Zhongshan School of Medicine doctoral thesis](sysu-medicine-doctor) | Zotero 中文样式 | [中山医学院 2026 年 9 月论文审核通知，附件7、8](https://zssom.sysu.edu.cn/article/12170) |
| [SUSTech English-language undergraduate thesis](sustech-undergraduate-english) | `china-national-standard-gb-t-7714-2015-numeric` | [南方科技大学本科生毕业设计（论文）撰写规范与英文封面](https://sustech.edu.cn/zh/investigate-and-treat.html#graduation-project) |
| [Suzhou City University Graduation Internship Report](szcu-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [苏州城市学院毕业实习手册：答同学问及毕业实习报告封面](https://www.szcu.edu.cn/_upload/article/files/1f/60/30fab9ee48ab91dcd18fc3511c76/d65a6a1c-d686-42d6-a131-400e6f243464.pdf) |
| [SWUFE Continuing Education Undergraduate Thesis](swufe-continuing-education-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西南财经大学继续教育学院毕业（学位）论文内容与格式规范及示例（附件2、3）](https://xczx.swufe.edu.cn/info/1029/13881.htm) |
| [SWUFE School of Computing and AI Undergraduate Internship Handbook](swufe-computing-undergraduate-internship-handbook) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://it.swufe.edu.cn/info/1166/22798.htm) |
| [SWUFE School of Public Finance and Taxation undergraduate internship report](swufe-public-finance-internship-report) | `gb-t-7714-2015-numeric` | [西南财经大学财政税务学院本科生毕业实习工作方案（第五节及报告Word）](https://spft.swufe.edu.cn/info/1044/29733.htm) |
| [Systems Engineering — Theory & Practice Submission](systems-engineering-theory-practice-cn-submission) | Zotero 中文样式 | [《系统工程理论与实践》编辑部格式规范与下载区](https://sysengi.cjoe.ac.cn/CN/column/item55.shtml) |
| [Taiyuan Institute of Technology Undergraduate Thesis or Graduation Design](tit-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务部本科毕业设计（论文）撰写规范](https://jwc.tit.edu.cn/info/1056/1138.htm) |
| [Taiyuan University of Technology Undergraduate Thesis](tyut-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [太原理工大学毕业设计（论文）撰写规范](https://math.tyut.edu.cn/info/1085/3476.htm) |
| [Taylor & Francis Interact largeformat single-column manuscript](tandf-interact-large) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [Taylor & Francis Interact standard single-column manuscript](tandf-interact-standard) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [The BMJ Research Article Submission](bmj-research-article-submission) | `bmj` | [The BMJ Article Types and Preparation](https://www.bmj.com/about-bmj/resources-authors/article-types) |
| [The Chinese Journal of Nonferrous Metals submission](chinese-journal-of-nonferrous-metals-submission) | Zotero 中文样式 | [中国有色金属学报作者投稿须知](https://ysjsxbuser.manuscriptcloud.com/showActivePage?activeId=instructionforsubmission&journalId=287e376fb0354ce8b0c937a2c7ca5595) |
| [The Journal of Finance Submission](journal-of-finance-submission) | `journal-of-finance` | [The Journal of Finance submission rules and style](https://afajof.org/wp-content/uploads/JF_Submission_Guidelines.pdf) |
| [The Lancet Original Research Submission](the-lancet-original-research-submission) | `american-medical-association` | [The Lancet Information for Authors](https://els-jbs-prod-cdn.jbs.elsevierhealth.com/pb/assets/raw/Lancet/authors/tl-info-for-authors.pdf) |
| [The University of Hong Kong MPhil and PhD Thesis](hku-research-degree-thesis) | `apa` | [HKU Calendar 2026–2027: Regulations for Higher Degrees by Research](https://calendar.hku.hk/regulations-governing-the-format-binding-and-presentation-of-theses-for-higher-degrees-by-research/) |
| [Tiangong University Graduate Thesis](tiangong-graduate-thesis) | `gb-t-7714-2015-numeric` | [天津工业大学研究生院正式扉页 Word；正文按校方现行撰写规范](https://yjsb.tiangong.edu.cn/2023/0519/c2713a85602/page.htm) |
| [Tianjin Medical University Graduate Thesis](tmu-graduate-thesis) | Zotero 中文样式 | [天津医科大学研究生院答辩与学位申请相关材料及硕博学位论文模板](https://gs.tmu.edu.cn/2023/0224/c3124a63881/page.htm) |
| [Tianjin Normal University MPA thesis](tjnu-mpa-thesis) | `chicago-notes-bibliography` | [天津师范大学公共管理硕士（MPA）研究生学位论文撰写要求](https://mpa.tjnu.edu.cn/info/1045/1067.htm) |
| [Tianjin University Earth System Science Graduate Thesis](tju-earth-graduate-thesis) | `gb-t-7714-2015-numeric` | [天津大学地科院博士、硕士研究生学位论文统一格式的规定](https://earth.tju.edu.cn/ThesisTemplate.pdf) |
| [Tianjin University of Science and Technology Undergraduate Thesis](tust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [天津科技大学普通本科生毕业设计（论文）撰写规范](https://zdh.tust.edu.cn/docs/2024-05/2a769a7ed5594227a6b24ffa97e3a7a6.pdf) |
| [Tianjin University Undergraduate Thesis and Design Report](tju-undergraduate-current) | `gb-t-7714-2015-numeric` | [天津大学2026届学生维护模板（按2025修订版规范）](https://github.com/OmegaAndre/TJUThesis-2026-Graduation-Bachelor/tree/6879f80f55ec252c403f18122684b875fc77a27a) |
| [Tibet University master's and doctoral thesis](xzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [西藏大学硕博论文 LaTeX 模板](https://gitee.com/ylxdxx/ZD-SS-template) |
| [TMLR Journal Manuscript](tmlr) | `apa` | [Transactions on Machine Learning Research Author Guide](https://www.jmlr.org/tmlr/author-guide.html) |
| [Tongji University Challenge Cup campus-selection paper](tongji-challenge-cup-paper) | `gb-t-7714-2015-numeric` | [同济大学2027“挑战杯”校内选拔赛现行通知与附件8](https://student-tjdi.tongji.edu.cn/detail.do?id=990) |
| [Tongji University Graduate Thesis](tongji-graduate-thesis) | Zotero 中文样式 | [同济大学研究生院 2025年10月学位论文写作规范与参考示例](https://gs.tongji.edu.cn/content.jsp?urltype=news.NewsContentUrl&wbnewsid=1754&wbtreeid=1063) |
| [Tourism Tribune Submission](tourism-tribune-submission) | Zotero 中文样式 | [《旅游学刊》编辑部投稿须知](https://lyxk.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [Transactions of China Electrotechnical Society Chinese-language Submission](transactions-china-electrotechnical-society-cn-submission) | Zotero 中文样式 | [中国电工技术学会《电工技术学报》论文模板与写作注意事项](https://www.cesmedia.cn/xhtml/folder/19030585-1.htm) |
| [Transactions of Materials and Heat Treatment Submission](transactions-materials-and-heat-treatment-cn-submission) | `chinese-gb7714-2005-numeric` | [《材料热处理学报》编辑部投稿稿格式模板](https://jscl.cbpt.cnki.net/portal) |
| [Transactions of the CSAE research article submission](tcsae-research-article-submission) | Zotero 中文样式 | [农业工程学报编辑部投稿须知](https://nygcxb.ijournals.cn/nygcxb/site/menus/4) |
| [Tsinghua University graduate thesis](tsinghua-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [清华大学研究生学位论文写作指南（2025年3月版）](https://www.dhs.tsinghua.edu.cn/wp-content/uploads/2023/12/2025032107444819.pdf) |
| [TU Delft BSc and MSc Thesis Report](tudelft-bsc-msc-report) | `ieee` | [TU Delft institutional gallery: TU Delft report by Novanext](https://www.overleaf.com/latex/templates/tud-report/qrntwbrqpckw) |
| [TU Delft Doctoral Dissertation](tudelft-doctoral-dissertation) | `apa` | [TU Delft Graduate School: Doctoral Regulations and January 2026 Title Page Manuals](https://www.tudelft.nl/en/ae/research/ae-graduate-school/forms-regulations-documents) |
| [UAI 2027 Conference Manuscript](uai-conference-2027) | `apa` | [UAI 2027 official submission instructions](https://www.auai.org/uai2027/submission_instructions) |
| [UC San Diego Dissertation & Thesis](ucsd-dissertation-thesis) | `american-sociological-association` | [UC San Diego Dissertation and Thesis Formatting Manual (2025–2026)](https://grad.ucsd.edu/_files/academics/formattingmanual.pdf) |
| [UNC Charlotte Thesis and Dissertation](unc-charlotte-dissertation-thesis) | `apa` | [UNC Charlotte ETD General Formatting Requirements, official January 2026 file](https://graduateschool.charlotte.edu/wp-content/uploads/sites/1427/2026/01/Electronic-Thesis-and-Dissertation-ETD-General-Formatting-Requirements-1.pdf) |
| [undergraduate graduation design proposals at the School of Arts, Anhui Jianzhu University](ahjzu-art-undergraduate-design-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [02-艺术学院毕业设计开题报告模版2024](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [undergraduate theses at Hefei University](hfuu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：5.1 封面、5.2 撰写规范、5.3 模板、6.1–6.2 声明](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [undergraduate theses at Wuhu University](uwh-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [芜湖学院毕业设计（论文）撰写规范2026：芜湖学院格式范例](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [undergraduate thesis proposals at Hefei University](hfuu-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：1.2 毕业设计（论文）开题报告](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [undergraduate thesis proposals at Wuhu University](uwh-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [芜湖学院2026年过程性材料模板：开题报告书](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [University College London Doctoral Thesis](ucl-doctoral-thesis) | `apa` | [UCL Doctoral School: Thesis preparation, submission and publishing](https://www.ucl.ac.uk/study/doctoral-school/regulations/essential-procedures-and-policies/thesis-preparation-submission-and-publishing) |
| [University of Alaska Fairbanks Thesis and Dissertation (Monograph)](uaf-dissertation-thesis) | `apa` | [UAF Graduate School AY 2026–27 Monograph Style official sample](https://www.uaf.edu/gradschool/current-students/formatting/monograph-template-26-27.pdf) |
| [University of British Columbia Okanagan Graduate Thesis](ubc-okanagan-graduate-thesis) | `harvard-cite-them-right` | [UBC Okanagan College of Graduate Studies, Thesis Preparation and Committee Recommendation Form](https://gradstudies.ok.ubc.ca/academics/thesis-and-dissertation/preparation/) |
| [University of British Columbia Vancouver Graduate Thesis](ubc-vancouver-graduate-thesis) | `apa` | [UBC Vancouver current Graduate and Postdoctoral Studies formatting; Sample Thesis V4, 27 March 2026](https://www.grad.ubc.ca/current-students/dissertation-thesis-preparation/formatting-requirements) |
| [University of California, Berkeley Doctoral Dissertation](berkeley-doctoral-dissertation) | `apa` | [Berkeley Graduate Division Dissertation Writing and Filing, official standard, DE and joint examples](https://grad.berkeley.edu/academics/degree-progress/dissertation/) |
| [University of Cambridge Research Degree Thesis (Electronic)](cambridge-pgr-thesis) | `apa` | [Cambridge Students Research Degree Thesis Submission Checklist, March 2026](https://www.cambridgestudents.cam.ac.uk/files/pgr_thesis_submission_checklist.pdf) |
| [University of Chinese Academy of Sciences graduate thesis](ucas-graduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学院大学研究生学位论文模板（2024年10月更新）](https://edu.iphy.ac.cn/?id=46742&q=moredetail) |
| [University of Chinese Academy of Sciences undergraduate thesis and design](ucas-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [本科部毕业论文（设计）撰写规范指导意见（2023年10月修订）](https://bkjy.ucas.ac.cn/index.php/jyjx/pyhj/3943-2018-03-16-03-03-31) |
| [University of Edinburgh Postgraduate Research Thesis](edinburgh-pgr-thesis) | `apa` | [University of Edinburgh Postgraduate Research Thesis Guidance, effective 1 August 2026](https://registryservices.ed.ac.uk/sites/default/files/2026-08/Postgraduate%20Research%20Thesis%20Guidance.pdf) |
| [University of Electronic Science and Technology of China Graduate Thesis](uestc-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [电子科技大学研究生院《研究生学位论文撰写规范》与四类封面原件](https://gr.uestc.edu.cn/xiazai/114/3917) |
| [University of Illinois Urbana-Champaign Graduate Thesis](illinois-graduate-thesis) | `apa` | [Graduate College: Thesis Format Requirements](https://grad.illinois.edu/academics/thesis-dissertation/format-requirements) |
| [University of International Business and Economics Graduate Thesis](uibe-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学研究生学位论文写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/36d2c42e7c0b43d4b137ddcce50fb47c.htm) |
| [University of International Business and Economics Undergraduate Thesis](uibe-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学本科毕业论文（设计）写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/c41a7d0cc7964a1c9416a67598a4d653.htm) |
| [University of Jinan adult higher education undergraduate thesis](ujn-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [济南大学成人高等教育本科生毕业论文（设计）撰写规范](https://sce.ujn.edu.cn/info/1014/1293.htm) |
| [University of Macau Doctoral Thesis (English)](um-doctoral-thesis-en) | `apa` | [UM Graduate School Doctoral Thesis Format r02](https://grs.um.edu.mo/wp-content/uploads/Guidelines-Governing-the-Format-of-PhD-Theses-Final.pdf) |
| [University of Manchester PGR Research Thesis](manchester-pgr-thesis) | `apa` | [University of Manchester Presentation of Theses Policy, March 2026 §§6–9](https://documents.manchester.ac.uk/display.aspx?DocID=7420) |
| [University of Melbourne Graduate Research Thesis](unimelb-research-thesis) | `apa` | [Preparation of Graduate Research Theses Process](https://gradresearch.unimelb.edu.au/processes/preparation-of-graduate-research-theses) |
| [University of Michigan Rackham D.M.A. in Composition](michigan-rackham-dma-composition) | `apa` | [Rackham Graduate School: D.M.A. Formatting Guidelines](https://rackham.umich.edu/wp-content/uploads/2022/11/dma-formatting-guidelines.pdf) |
| [University of Michigan Rackham Doctoral Dissertation](michigan-rackham-dissertation) | `apa` | [Rackham Graduate School: Doctoral Dissertation Formatting Guidelines](https://rackham.umich.edu/navigating-your-degree/formatting-guidelines/) |
| [University of Oregon Thesis and Dissertation](uo-dissertation-thesis) | `apa` | [University of Oregon Thesis and Dissertation Style and Policy Manual, Revised December 2023](https://graduatestudies.uoregon.edu/sites/default/files/2023-07/2023-style-manual.pdf) |
| [University of Queensland HDR Thesis](uq-hdr-thesis) | `apa` | [UQ Thesis Preliminary Pages and current format rules](https://my.uq.edu.au/node/1707/5) |
| [University of Science and Technology Beijing Undergraduate Topic Report](ustb-undergraduate-topic-report) | `gb-t-7714-2015-numeric` | [教务处选题报告样板页汇集（正式打印样）](https://jwc.ustb.edu.cn/fylm/xs/pyfahkcsz/bysh/xgxzc/e799336511254ffca8f0da2ce15711c4.htm) |
| [University of Science and Technology of China undergraduate thesis](ustc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学技术大学本科毕业论文（设计）](https://www.teach.ustc.edu.cn/?attachment_id=13867) |
| [University of Shanghai for Science and Technology Graduate Thesis Proposal](usst-graduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海理工大学研究生学位论文开题报告原表](https://sea.usst.edu.cn/_upload/article/files/3e/64/006228ee4901a9709b4b9b53798f/c2eb524f-814f-485c-8d12-66ff219a9f9e.pdf) |
| [University of Shanghai for Science and Technology Professional Master’s Thesis](usst-professional-masters-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学专业学位教育中心：学位论文格式要求](https://pdec.usst.edu.cn/2026/0916/c17295a370602/page.htm) |
| [University of Shanghai for Science and Technology undergraduate thesis](usst-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学本科毕业论文（设计）撰写规范及样本](https://chxy.usst.edu.cn/2026/0312/c17378a357249/page.htm) |
| [University of South Florida Thesis and Dissertation](usf-dissertation-thesis) | `apa` | [USF OGS ETD Formatting Requirements and Spring 2026 Word Template](https://www.usf.edu/graduate-studies/students/electronic-thesis-dissertation/etd-formatting-requirements/index.aspx) |
| [University of Sydney Higher Degree by Research Thesis (Examination)](sydney-hdr-thesis-exam) | `apa` | [University of Sydney – Preparing your thesis](https://www.sydney.edu.au/research/graduate-research/current-students/thesis-and-examination/preparing-your-thesis.html) |
| [University of Tokyo GraSPP Doctoral Thesis](utokyo-graspp-doctoral-thesis) | `chicago-author-date` | [The University of Tokyo GraSPP: AY2026 Guidelines for Thesis Submission](https://www.pp.u-tokyo.ac.jp/en/current-students/courses-grading/for-phd/) |
| [University of Toronto SGS Graduate Thesis](utoronto-sgs-thesis) | `apa` | [University of Toronto SGS Producing Your Thesis and official Word template](https://www.sgs.utoronto.ca/current-students/program-completion/producing-your-thesis/) |
| [UNSW Sydney Higher Degree Research Thesis](unsw-hdr-thesis) | `apa` | [UNSW Thesis Format Guide – 3 August 2026](https://www.unsw.edu.au/content/dam/pdfs/research/higher-degree-research/thesis-format-guide.pdf) |
| [UPC Ocean and Space Information Undergraduate Thesis Proposal](upc-east-ocean-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知附件2 Word原样](https://ocean.upc.edu.cn/2026/1201/c15098a509512/page.htm) |
| [Uranium Mining and Metallurgy Submission](uranium-mining-and-metallurgy-cn-submission) | `gb-t-7714-2025-numeric` | [《铀矿冶》编辑部正式投稿稿模板](https://ykyi.cbpt.cnki.net/portal/journal/portal/client/news/72fbe4ad3a8020dd868bee65b6d7e470) |
| [USENIX Two-Column Conference Paper](usenix-conference-paper) | `springer-lecture-notes-in-computer-science-alphabetical` | [USENIX Conference Paper Templates and USENIX Security 2027 Author Kit](https://www.usenix.org/conferences/author-resources/paper-templates) |
| [USTB master’s and doctoral theses](ustb-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京科技大学研究生院学位论文模板与撰写规范](https://gs.ustb.edu.cn/index.php/cms/item-view-id-3319.shtml) |
| [USTB School of Humanities and Social Sciences Master’s Thesis](ustb-humanities-law-masters-thesis) | Zotero 中文样式 | [北京科技大学文法学院硕士学位论文模板](https://wenfa.ustb.edu.cn/xzzx/zlxz/e69768507b794e628aa4868ab77a6bf8.htm) |
| [USTB undergraduate thesis](ustb-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京科技大学教务处当届毕业设计（论文）工作通知](https://jwc.ustb.edu.cn/tztg/dc78f7df29194c67b9c96e6b82562a2b.htm) |
| [USTC Academic-Degree Thesis Proposal](ustc-academic-degree-proposal) | `gb-t-7714-2015-numeric` | [中国科学技术大学研究生院学术学位开题报告样表、评审表](https://gradschool.ustc.edu.cn/article/3133) |
| [USTC IAT professional master’s thesis proposal](ustc-iat-professional-proposal) | `gb-t-7714-2015-numeric` | [先进技术研究院2026年秋季开题通知及附件1](https://iat.ustc.edu.cn/iat/x198/20261030/8164.html) |
| [UTokyo Komaba GPEAK Doctoral Dissertation](utokyo-komaba-gpeak-doctoral) | `apa` | [UTokyo Komaba GPEAK 2026A Dissertation Guidelines and First Page](https://www.c.u-tokyo.ac.jp/eng_site/graduate/thesis/doctor/) |
| [Water & Wastewater Engineering Manuscript Submission](water-and-wastewater-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《给水排水》官网论文模板](https://jzjs.build.com.cn/WKA/WebPublication/wkTextContent.aspx?navigationContentID=6f928c30-05ab-48c6-974d-e52d61675f5b) |
| [Water Purification Technology Submission](water-treatment-technology-cn-submission) | `chinese-gb7714-2005-numeric` | [《净水技术》编辑部投稿规范与模板](https://www.jsjs1982.com/portal/page/index.html?id=12) |
| [Water Resources and Hydropower Engineering Submission](water-resources-and-hydropower-engineering-cn-submission) | `chinese-gb7714-2005-numeric` | [《水利水电技术（中英文）》编辑部现行投稿体例与模板](https://sjwj.cbpt.cnki.net/portal) |
| [WDU Student Internship Report](wdu-student-internship-report) | `gb-t-7714-2015-numeric` | [武汉东湖学院教务处：《实习教学管理规定》附表6](https://www.wdu.edu.cn/gljg/jwc/gzzd/202604/P020260409589843852308.pdf#page=27) |
| [Wenzhou Business College Finance and Trade associate internship design report](wzbc-finance-associate-internship-design) | `gb-t-7714-2015-numeric` | [金融贸易学院专科实习附件10参考模版及附件11撰写标准](https://szjj.wzbc.edu.cn/Art/Art_2435/Art_2435_134266.aspx) |
| [Wenzhou Medical University graduate thesis](wmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [温州医科大学研究生学位论文编排及打印格式要求](https://yjsy.wmu.edu.cn/info/3731/162844.htm) |
| [Westlake University doctoral dissertation](westlake-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西湖大学学位论文 LaTeX 模板 WestlakeThesis](https://ctan.org/pkg/westlakethesis) |
| [Wheaton College Science Lab Report](wheaton-science-lab-report) | `apa` | [Wheaton College Writing Center: Lab Report in the Sciences](https://www.wheaton.edu/academics/services/writing-center/writing-resources/lab-report-in-the-sciences) |
| [Wiley PDF Design single-column manuscript](wiley-pdf-design-single) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wiley PDF Design two-column manuscript](wiley-pdf-design-double) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [World Agriculture Submission](world-agriculture-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《世界农业》编辑部现行投稿体例与模板](https://sjny.cbpt.cnki.net/portal) |
| [WTBU Non-STEM Laboratory Report](wtbu-nonstem-lab-report) | `gb-t-7714-2015-numeric` | [武汉工商学院实验教学中心：附件5 非理工科实验报告模板](https://www.wtbu.edu.cn/experiment/2024/0423/c1429a127139/page.htm) |
| [Wuhan University journalism and communication graduate thesis](whu-journalism-graduate-thesis) | `chinese-gb7714-2005-author-date` | [武汉大学新闻与传播学院 2026 届研究生论文版式及模板](https://journal.whu.edu.cn/graduate/notice/20251218qgky) |
| [Wuhan University of Technology graduate thesis](whut-graduate-thesis) | `gb-t-7714-2015-numeric` | [武汉理工大学学位论文（印刷）参考格式](https://github.com/lxidea/WHUT-dissertation-latex/tree/4b14674498c91d16f9b7d26ccf387dc0c39cf9b0/official-format) |
| [Wuhan University of Technology undergraduate thesis](whut-bachelor-thesis) | Zotero 中文样式 | [武汉理工大学本科生毕业设计（论文）撰写规范](https://stle.whut.edu.cn/bks/jxwj/202412/P020241231655117071212.pdf#page=41) |
| [Wuhu University Undergraduate Thesis Assignment](uwh-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [芜湖学院2026年过程性材料的本科毕业设计（论文）任务书](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [Wuhu University Undergraduate Thesis Student Interim Report](uwh-undergraduate-thesis-interim-report) | `gb-t-7714-2025-numeric` | [芜湖学院2026年过程性材料的本科毕业设计（论文）中期检查表（学生）](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [WUST Automotive and Traffic Engineering Internship Handbook](wust-automotive-internship-handbook) | `gb-t-7714-2015-numeric` | [武汉科技大学汽车与交通工程学院：实习教学资料手册](https://qcyjt.wust.edu.cn/__local/5/94/90/8E00A5B670A754062EFB2E0EE65_D185D580_2624EB.pdf#page=138) |
| [XAUAT Natural Sciences Graduate Thesis](xauat-natural-science-graduate-thesis) | Zotero 中文样式 | [西建大研〔2023〕7号研究生学位论文撰写标准及模板](https://gs.xauat.edu.cn/info/1023/3637.htm) |
| [Xi'an Jiaotong University Undergraduate Thesis](xjtu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西安交通大学 2026 届维护 LaTeX 与附载校本 2025 修订 Word](https://github.com/bbrroo321/XJTU_LaTeX_2026) |
| [Xiamen University undergraduate thesis](xmu-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [厦门大学本科毕业论文（设计）规范（厦大教〔2016〕5号）](https://jwc.xmu.edu.cn/info/2301/64141.htm) |
| [Xiangtan University Business School undergraduate thesis](xtu-business-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湘潭大学商学院 2027 届本科毕业论文正文模板及撰写要求（附件4）](https://business.xtu.edu.cn/index.jsp?ac=view&cd=news&id=202609300001) |
| [Xidian University Chinese academic master’s and doctoral thesis](xidian-academic-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5087.htm) |
| [Xidian University Chinese professional master's thesis](xidian-professional-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5086.htm) |
| [Xinjiang Agricultural University Graduate Thesis Proposal](xjau-graduate-proposal) | `gb-t-7714-2015-numeric` | [新疆农业大学学术及专业学位研究生开题报告（化学化工学院发布）](https://hgxy.xjau.edu.cn/1344/list6.htm) |
| [Xinjiang Agricultural University Mechanical and Electrical Engineering Internship Report](xjau-engineering-internship-report) | `gb-t-7714-2015-numeric` | [本科生毕业设计相关资料·附件16 毕业实习（调研）报告参考格式](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [Xinjiang Agricultural University Undergraduate Thesis](xjau-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [本科毕业设计相关资料·附件4 本科毕业论文（设计）撰写规范及范本](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [Xinjiang Agricultural University Undergraduate Thesis Proposal](xjau-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [本科毕业设计相关资料·附件1 本科开题报告](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [Xinjiang University science and engineering academic master’s thesis](xju-science-academic-master-thesis) | Zotero 中文样式 | [新疆大学研究生学位论文写作指南](https://gcsxy.xju.edu.cn/info/1025/1026.htm) |
| [Xinjiang University undergraduate thesis or design](xju-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [新疆大学本科毕业论文规范及格式](https://dkxy.xju.edu.cn/info/1490/3569.htm) |
| [Xi’an Aeronautical University Undergraduate Thesis](xaau-undergraduate-thesis) | Zotero 中文样式 | [西安航空学院本科毕业设计（论文）撰写规范（修订）](https://jwc.xaau.edu.cn/info/1201/2427.htm) |
| [Xi’an Physical Education University Undergraduate Thesis Interim Report](xaipe-undergraduate-interim-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://www.xaipe.edu.cn/jwc/info/1391/18736.htm) |
| [Xi’an Physical Education University Undergraduate Thesis Proposal](xaipe-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://www.xaipe.edu.cn/jwc/info/1391/18736.htm) |
| [Xi’an Polytechnic University Academic Master’s Thesis](xpu-academic-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://mkszy.xpu.edu.cn/info/1120/3332.htm) |
| [Xi’an Shiyou University Undergraduate Thesis](xsyu-undergraduate-thesis) | Zotero 中文样式 | [西安石油大学本科毕业设计（论文）撰写规范](https://lxy.xsyu.edu.cn/info/1035/1804.htm) |
| [Xi’an University of Posts and Telecommunications Continuing Education Undergraduate Design and Thesis](xupt-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西安邮电大学高等学历继续教育本科毕业设计（论文）官方模板与撰写规范](https://sce.xupt.edu.cn/info/1156/4046.htm) |
| [Yanbian University adult undergraduate thesis](ybu-adult-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [延边大学继续教育学院毕业论文（设计）撰写规范](https://chengjiao.ybu.edu.cn/html/2025/tzgg_0928/493.html) |
| [Yanbian University graduate thesis](ybu-graduate-thesis) | Zotero 中文样式 | [延边大学博/硕士学位论文撰写规范](https://mppa.ybu.edu.cn/info/1020/1084.htm) |
| [Yancheng Institute of Technology Excellent Graduation Work Digest](ycit-excellent-thesis-digest) | `china-national-standard-gb-t-7714-2015-numeric` | [盐城工学院本科生优秀毕业设计（论文）压缩稿格式规范](https://dianqi.ycit.edu.cn/neirong.jsp?urltype=news.NewsContentUrl&wbnewsid=19215&wbtreeid=3234) |
| [Yangtze University Undergraduate Thesis](yangtzeu-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [长江大学本科生院：本科生毕业论文（设计）规范化要求](https://bks.yangtzeu.edu.cn/info/1053/5004.htm) |
| [Yangzhou University graduate thesis](yzu-graduate-thesis) | Zotero 中文样式 | [扬州大学研究生学位论文格式规范（修订）及附录](https://mpa.yzu.edu.cn/uploadfile/2026102110005046900.pdf) |
| [Yangzhou University undergraduate thesis](yzu-undergraduate-thesis) | Zotero 中文样式 | [扬州大学本科生毕业设计（论文）工作条例·附件一](https://jwc.yzu.edu.cn/__local/4/08/A3/F5173A6F19FF955F737B3200438_4E76D327_2F000.doc) |
| [Yanshan University graduate thesis](ysu-graduate-thesis) | `gb-t-7714-2015-numeric` | [燕山大学研究生学位论文撰写规范](https://gs.ysu.edu.cn/__local/2/15/24/08012D3A912D9F0F9876ACC4F9C_58B3EE2B_147F39.pdf) |
| [Yibin University Laboratory Report](yibinu-laboratory-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.yibinu.edu.cn/info/1090/3155.htm) |
| [Yunnan Arts University Undergraduate Thesis](ynart-undergraduate-thesis) | Zotero 中文样式 | [本科生毕业论文管理办法·附件1](https://jwc.ynart.edu.cn/info/1012/3321.htm) |
| [Yunnan Normal University Continuing Education Undergraduate Thesis](ynnu-continuing-undergraduate-thesis) | Zotero 中文样式 | [云南师范大学高等学历继续教育本科毕业论文（设计）规范要求（2021年11月修订）](https://wxy.ynnu.edu.cn/info/1054/3838.htm) |
| [Yunnan University graduate thesis](ynu-graduate-thesis) | Zotero 中文样式 | [云南大学研究生学位论文写作规范及原始范本](https://office.ynu.edu.cn/info/1080/1701.htm) |
| [Yunnan University undergraduate thesis](ynu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [云南大学本科毕业论文（设计）当期通知及写作规范](https://www.jwc.ynu.edu.cn/info/1009/4398.htm) |
| [Zaozhuang University Continuing Education Undergraduate Thesis](uzz-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [成人高等教育本科生毕业论文（设计）工作管理规定，附件1–4](https://jxjy.uzz.edu.cn/info/1008/1088.htm) |
| [Zhangjiajie College of Jishou University Undergraduate Thesis](zjjc-2027-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [吉首大学张家界学院本科毕业论文（设计）撰写规范](https://jxkyc.zjjc.edu.cn/m99/zdwj/20261008/67587.html) |
| [Zhaoqing University Undergraduate Thesis](zqu-undergraduate-thesis) | Zotero 中文样式 | [肇庆学院本科毕业论文（设计）写作与印制规范（2025）](https://lyxy.zqu.edu.cn/info/1066/11306.htm) |
| [Zhejiang A&F University Graduate Thesis](zafu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江农林大学研究生学位论文编写规则](https://yjsb.zafu.edu.cn/info/1079/7849.htm) |
| [Zhejiang A&F University Landscape Architecture and Architecture Undergraduate Thesis](zafu-landscape-architecture-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江农林大学风景园林与建筑学院本科毕业论文（设计）撰写规范](https://laas.zafu.edu.cn/info/1147/5276.htm) |
| [Zhejiang Gongshang University 2027 undergraduate thesis](zjgsu-undergraduate-2027) | Zotero 中文样式 | [浙江工商大学教务处 2027 届本科毕业论文（设计）通知及正文模板](https://jww.zjgsu.edu.cn/2026/1012/c1331a232672/page.htm) |
| [Zhejiang Gongshang University Graduate Thesis](zjgsu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生院：《浙江工商大学研究生学位论文格式规范》及当期封面、声明](https://yjs.zjgsu.edu.cn/2019/1127/c3843a151616/page.htm) |
| [Zhejiang Gongshang University Undergraduate Course Laboratory Report](zjgsu-undergraduate-lab-report) | `gb-t-7714-2025-numeric` | [浙江工商大学教务处2026—2027第一学期实验教学通知附件2《浙江工商大学实验报告模版》Word](https://jww.zjgsu.edu.cn/2026/0921/c1335a231693/page.htm) |
| [Zhejiang Institute of Economics and Trade graduation thesis](zjiet-vocational-graduation-thesis) | `gb-t-7714-2015-numeric` | [浙江经贸职业技术学院教务处理工类和文经管类毕业论文2024年样张及格式说明](https://jwc.zjiet.edu.cn/2060/list.htm) |
| [Zhejiang Normal University Master’s Thesis](zjnu-general-masters-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学教师教育学院：硕士学位论文模板与统一封面](https://jky.zjnu.edu.cn/2025/0928/c4104a528477/page.htm) |
| [Zhejiang Normal University MPA Thesis](zjnu-mpa-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学公共管理硕士教育中心：2026年学位论文格式及规范](https://my.zjnu.edu.cn/mpa/2026/0302/c13465a547530/page.htm) |
| [Zhejiang Normal University Physics Undergraduate Thesis Assignment](zjnu-physics-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [浙江师范大学物理与电子信息工程学院2027届本科毕业设计（论文）：附件3中英版](https://wdxy.zjnu.edu.cn/2026/1008/c11607a590933/page.htm) |
| [Zhejiang Normal University Physics Undergraduate Thesis Proposal](zjnu-physics-undergraduate-thesis-proposal) | `gb-t-7714-2025-numeric` | [浙江师范大学物理与电子信息工程学院2027届本科毕业设计（论文）：附件4中英版](https://wdxy.zjnu.edu.cn/2026/1008/c11607a590933/page.htm) |
| [Zhejiang Normal University undergraduate thesis (Chinese)](zjnu-undergraduate-thesis-zh) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（中文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [Zhejiang Normal University undergraduate thesis (English)](zjnu-undergraduate-thesis-en) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（英文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [Zhejiang University graduate thesis](zju-graduate-thesis) | `chinese-gb7714-2005-numeric` | [浙江大学研究生学位论文编写规则，2027年春季学位通知附件](https://ls.zju.edu.cn/2026/1130/c65190a3232511/page.htm) |
| [Zhejiang University MAP Professional Practice Report](zju-map-professional-practice-report) | `gb-t-7714-2025-numeric` | [浙江大学心理与行为科学系2026年MAP实践答辩通知：附件1](https://psymap.zju.edu.cn/2026/1201/c63987a3233020/page.htm) |
| [Zhejiang University Materials Science and Engineering Undergraduate Thesis](zju-materials-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院本科生毕业论文（设计）模板](https://mse.zju.edu.cn/_upload/article/files/ff/29/481e9ab348b5ac2b645c0b76858c/730418b3-a6d5-46dc-92f9-3a2ea7f4f1e5.pdf) |
| [Zhejiang University Materials Science Undergraduate Proposal Portfolio](zju-materials-undergraduate-proposal-portfolio) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院2025更新开题三合一模板（2027届沿用）](https://mse.zju.edu.cn/2022/0302/c57178a2502456/page.htm) |
| [Zhejiang University of Finance and Economics Undergraduate Thesis](zufe-2027-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江财经大学本科毕业论文（设计）撰写规范](https://ds.zufe.edu.cn/info/1030/15626.htm) |
| [Zhejiang University of Technology School of Computer Science graduate thesis](zjut-cs-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文格式规范与范例](https://cs.zjut.edu.cn/jsp/news.jsp?neId=8501) |
| [Zhejiang University of Technology School of Physics undergraduate thesis](zjut-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [毕业论文撰写规范和参考格式](https://wlxy.zjut.edu.cn/index.php/Index/file_news_read?id=9414&pid=4&mid=92) |
| [Zhengzhou University materials science undergraduate thesis](zzu-materials-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [郑州大学本科生毕业论文（设计）工作要求](https://www5.zzu.edu.cn/jwc/info/1125/5488.htm) |
| [Zhongkai University of Agriculture and Engineering Undergraduate Thesis](zhku-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [仲恺农业工程学院毕业论文（设计）工作手册·格式规范](https://jwc.zhku.edu.cn/__local/D/10/D5/4B2898EE05B4BE8A297F8A0090D_A1EE984A_1125AF.pdf#page=11) |
| [Zhongnan University of Economics and Law Economics Graduate Thesis](zuel-economics-graduate-thesis) | `gb-t-7714-2015-author-date` | [中南财经政法大学《经济学部研究生学位论文规范》](https://mkszyxy.zuel.edu.cn/_upload/article/files/fe/92/c554a5c14053bb29baebfe6e70a7/38b5a8e0-e55f-46a3-9f08-8fac40b8fc6f.pdf) |
| [Zhuangshi Submission](zhuangshi-design-journal-submission) | `gb-t-7714-2025-note` | [《装饰》杂志社投稿须知](https://www.izhsh.com.cn/about/tougaoxuzhi) |
| [Zhujiang College of South China Agricultural University Undergraduate Thesis](scauzj-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华农珠江教字〔2026〕34号附件·本科学生毕业论文（设计）写作与印制规范](https://www.scauzj.edu.cn/rootfiles/2026/10/31/1794773655820393-1794773655837544.pdf#page=261) |
| [ZTBU Undergraduate Thesis Proposal](ztbu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [郑州工商学院教务处：本科开题报告表样及格式规范](https://www.ztbu.edu.cn/uploadfile/files/2023/05/06/20230506200046586001.pdf#page=96) |
| [ZUEL academic master’s thesis in law and humanities](zuel-law-academic-master-thesis) | Zotero 中文样式 | [中南大学位字〔2017〕18 号 研究生学位论文撰写规范](https://csxy.zuel.edu.cn/_upload/article/files/10/29/f2c2e6954752a3d455f5e8f97e82/8af10034-291c-4944-a251-78407906068e.pdf) |
| [ZZULI Course Design Report](zzuli-course-design-report) | `gb-t-7714-2015-numeric` | [郑州轻工业大学教务处：课程设计管理规定第六节和附件2、3](https://jwc.zzuli.edu.cn/_upload/article/files/98/4a/bb7485604ceb9ccd7adb97300d27/17671682-46fc-49f6-a943-3c0a043c6603.pdf#page=12) |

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
