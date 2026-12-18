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

200 journal, conference and thesis templates. Add any of them with the steps above.

| Template | Default citation style | Based on |
|---|---|---|
| [AAAI-27 Conference Manuscript](aaai-27) | `apa` | [AAAI-27 official author kit and submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) |
| [ACS general LaTeX-layout manuscript](acs-manuscript) | `american-chemical-society` | [ACS Publications and Joseph Wright official LaTeX submission template](https://www.overleaf.com/latex/templates/latex-template-for-american-chemical-society-acs-journal-submissions/nzngbcrcptmm) |
| [Acta Chimica Sinica A4 Research Submission](acta-chimica-sinica-submission) | `american-chemical-society` | [《化学学报》编辑部作者指南 §3](https://sioc-journal.cn/Jwk_hxxb/CN/column/column58.shtml) |
| [Acta Electronica Sinica Manuscript for Double-blind Review](aes-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》官网投稿模板下载](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [Acta Meteorologica Sinica Chinese Submission](acta-meteorologica-sinica-cn-submission) | Zotero 中文样式 | [中国气象学会期刊《气象学报》官方征稿简则](https://pubs.cstam.org.cn/data/article/qxxb/preview/pdf/1-6-4-2-1-3-3-1-5-4-zgjz.pdf) |
| [Acta Psychologica Sinica Anonymous Submission](acta-psychologica-sinica-review) | Zotero 中文样式 | [《心理学报》编辑部投稿指南](https://journal.psych.ac.cn/xlxb/CN/column/column6.shtml) |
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
| [Cell Press STAR Methods final manuscript](cell-press-star-manuscript) | `cell` | [Cell Press article templates and STAR Methods author guide](https://www.cell.com/information-for-authors/article-templates) |
| [China Agricultural University natural sciences undergraduate thesis](cau-undergraduate-natural) | Zotero 中文样式 | [中国农业大学本科生毕业论文（设计）撰写基本规范与模板](https://jszx.cau.edu.cn/art/2025/9/2/art_30571_1079380.html) |
| [China Pharmaceutical University graduate thesis](cpu-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [中国药科大学 2026 年研究生学位论文格式规范](https://yjsy.cpu.edu.cn/94/0e/c6314a234510/page.htm) |
| [China Pharmaceutical University undergraduate thesis](cpu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [中国药科大学本科毕业论文（设计）撰写规范（修订）](https://jwc.cpu.edu.cn/f1/b1/c844a192945/page.htm) |
| [China University of Geosciences (Beijing) Academic Graduate Thesis](cugb-academic-graduate-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [China University of Geosciences (Beijing) Professional Master’s Thesis](cugb-professional-master-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [China University of Mining and Technology humanities and social-sciences professional master’s thesis](cumt-humanities-professional-master) | `gb-t-7714-2015-numeric` | [中国矿业大学研究生学位论文模板（人文社科类专业硕士）](https://mba.cumt.edu.cn/89/44/c14542a690500/page.htm) |
| [China University of Mining and Technology mathematics undergraduate thesis](cumt-math-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国矿业大学数学学院本科毕业论文模板](https://math.cumt.edu.cn/_t870/a5/70/c9058a697712/page.htm) |
| [China University of Petroleum (Beijing) undergraduate thesis](cup-beijing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国石油大学（北京）2027 届本科毕业设计（论文）撰写规范](https://www.cup.edu.cn/jwc/sjjx1/41f7d3dfce8248b280411e1ecc06eab3.htm) |
| [China University of Political Science and Law undergraduate thesis](cupl-undergraduate-thesis) | Zotero 中文样式 | [中国政法大学本科毕业论文撰写格式规范](https://www.scribd.com/document/765658096) |
| [Chinese Annals of Mathematics, Series A, Initial Submission](chinese-annals-math-a-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学《数学年刊 A 辑》征稿简则](https://camath.fudan.edu.cn/camacn/ch/first_menu.aspx?parent_id=20081019192541001) |
| [Chinese Journal of Atmospheric Sciences Research Submission](chinese-journal-atmospheric-sciences-submission) | Zotero 中文样式 | [中国科学院大气科学期刊平台：《大气科学》征稿简则](https://www.iapjournals.ac.cn/dqkx/zgjz) |
| [Chinese University of Hong Kong Graduate Thesis](cuhk-graduate-thesis) | `harvard-cite-them-right` | [CUHK Graduate School – Chapter 6: Guide to Thesis Formatting](https://www.gs.cuhk.edu.hk/thesis/research-and-thesis-writing/ch6) |
| [Columbia University GSAS PhD Dissertation](columbia-gsas-phd) | `apa` | [Columbia University GSAS Formatting Guidelines and Dissertation Template](https://www.gsas.columbia.edu/content/formatting-guidelines-and-dissertation-template) |
| [Communication University of China Ningxia self-study undergraduate thesis](cuc-ningxia-self-study-thesis) | `gb-t-7714-2015-numeric` | [中国传媒大学宁夏高等教育自学考试本科毕业论文写作要求（实施细则附件一）](https://m.zikao365.com/ningxia/news/zh20211130103659.shtml) |
| [Computer Engineering (China), 2026 Submission](computer-engineering-submission) | Zotero 中文样式 | [《计算机工程》编辑部下载中心：2026年7月投稿模板、图形与参考文献规范](https://www.ecice06.com/CN/column/column33.shtml) |
| [Cornell University Graduate Thesis and Dissertation](cornell-graduate-thesis) | `apa` | [Cornell Graduate School: Formatting Requirements](https://gradschool.cornell.edu/academic-progress/degrees-fields/research-degree-requirements/thesis-dissertation/writing-your-thesis-dissertation/formatting-requirements/) |
| [CUFE master’s and doctoral theses](cufe-graduate-thesis) | Zotero 中文样式 | [中央财经大学研究生院学位论文写作及格式规定](https://gs.cufe.edu.cn/info/1063/4053.htm) |
| [CUFE undergraduate thesis](cufe-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-author-date` | [中央财经大学 2026 维护版及随附全校本科格式要求](https://github.com/Tianyu-Tian/CUFE_Undergraduate_Template/tree/04a75052b698bde43d86819ade7294d4a36b6570) |
| [East China Normal University academic thesis](ecnu-academic-dissertation) | `china-national-standard-gb-t-7714-2015-note` | [华东师范大学研究生院学位论文基本格式](https://yjsy.ecnu.edu.cn/10/67/c42087a69735/page.htm) |
| [East China University of Political Science and Law English master’s thesis](ecupl-english-masters-thesis) | `chicago-notes-bibliography` | [华东政法大学研究生学位论文形式要求](https://gs.ecupl.edu.cn/13407/list.htm) |
| [East China University of Science and Technology graduate thesis](ecust-graduate-thesis) | `gb-t-7714-2015-numeric` | [华东理工大学研究生学位论文撰写格式的统一要求](https://gschool.ecust.edu.cn/2016/1207/c12723a58972/page.htm) |
| [East China University of Science and Technology undergraduate thesis](ecust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [华东理工大学本科生毕业论文格式规范及模板](https://jwc.ecust.edu.cn/2023/1128/c3975a163108/page.htm) |
| [ECNU School of Ecological and Environmental Sciences undergraduate thesis](ecnu-ecology-undergraduate-2027) | `china-national-standard-gb-t-7714-2015-numeric` | [生态与环境科学学院2027届本科生毕业论文（设计）工作细则](https://sees.ecnu.edu.cn/14/d1/c41127a791761/page.htm) |
| [Elsevier CAS (double column)](elsevier-cas-dc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier CAS (single column)](elsevier-cas-sc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier elsarticle submission manuscript](elsevier-elsarticle-preprint) | `american-mathematical-society-numeric` | [Elsevier LaTeX instructions and elsarticle author package](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions) |
| [ETH Zurich Doctoral Thesis](eth-zurich-doctoral-thesis) | `apa` | [ETH Zurich Doctoral Thesis and Appendices 2–3](https://ethz.ch/students/en/doctorate/doctoral-thesis-examination.html) |
| [Frontiers Letter Word-layout manuscript](frontiers-word-manuscript) | `frontiers` | [Frontiers official Word templates and author guidelines](https://www.frontiersin.org/Design/zip/Frontiers_Word_Templates.zip) |
| [Frontiers standard single-column manuscript](frontiers-manuscript) | `frontiers` | [Frontiers author guidelines and official publication templates](https://www.frontiersin.org/guidelines/author-guidelines) |
| [Fuzzy Systems and Mathematics Research Submission](fuzzy-systems-mathematics-submission) | Zotero 中文样式 | [编辑部 2026 年 4 月征稿简则和编写格式规范](https://mohu.org/zh/%E5%BE%81%E7%A8%BF%E7%AE%80%E5%88%99) |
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
| [Hefei University of Technology graduate thesis](hfut-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学研究生学位论文写作规范](https://xwgl.hfut.edu.cn/info/1006/1017.htm) |
| [Hefei University of Technology undergraduate thesis and design](hfut-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥工业大学本科毕业设计（论文）工作实施细则](https://maths.hfut.edu.cn/info/1065/4439.htm) |
| [HICSS Submission and Proceedings Paper](hicss-proceedings) | `apa` | [HICSS Author Instructions and Initial/Final Format Specifications](https://hicss.hawaii.edu/authors/) |
| [HKU Literary and Cultural Studies MA Dissertation](hku-malcs-dissertation) | `modern-language-association` | [HKU MALCS Guidelines on the Presentation of Dissertations](https://complit.hku.hk/malcs/download/Guidelines%20on%20the%20Presentation%20of%20Dissertation%20Portfolio%20Individual%20Project.pdf) |
| [Hohai University undergraduate thesis (science and engineering)](hhu-undergraduate-stem) | Zotero 中文样式 | [河海大学本科毕业设计（论文）基本规范（理工科）及正式附件](https://hyxy.hhu.edu.cn/_upload/article/files/ae/77/2b8ef6ef424089223af47de3c858/2985c7ba-3b82-4045-9dd1-9f8dffbb3ca2.pdf) |
| [Hong Kong Polytechnic University RPg Thesis](polyu-rpg-thesis) | `apa` | [PolyU 2026/27 RPG Handbook – Regulations on Format and Presentation](https://www.polyu.edu.hk/gs/rpghandbook/ref-regulations-format-thesis/) |
| [Hunan University professional master’s thesis](hnu-professional-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学研究生学位论文或实践成果撰写规范](https://arch.hnu.edu.cn/info/1339/5544.htm) |
| [Hunan University STEM undergraduate thesis](hnu-stem-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学本科毕业论文大理类撰写规范与样张](https://github.com/XayahSuSuSu/Latex-HNUThesisTemplate/tree/a8ccd793c18f2ecd735bd7741b21603dab044155/specification) |
| [ICLR 2027 Conference Paper](iclr-2027) | `apa` | [ICLR 2027 official author guidelines and conference author kit](https://iclr.cc/Conferences/2027/AuthorGuidelines) |
| [ICML 2027 Conference Paper](icml-2027) | `apa` | [ICML 2027 Author Instructions and official style package](https://icml.cc/Conferences/2027/AuthorInstructions) |
| [IEEE Access two-column manuscript](ieee-access) | `ieee` | [IEEE Access Guide and official Word template](https://ieeeaccess.ieee.org/authors/preparing-your-article/) |
| [IEEE VIS 2027 VGTC Conference Short Paper](ieee-vis-vgtc-short) | `association-for-computing-machinery` | [IEEE VIS 2027 Short Papers and VGTC Conference Formatting Guidelines](https://ieeevis.org/year/2027/info/call-participation/shortpapers/) |
| [IEEE/CVF Computer Vision Paper](cvf-conference-paper) | `ieee` | [CVPR 2027 official author kit and guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) |
| [IJCAI-27 Conference Manuscript](ijcai-27) | `elsevier-harvard` | [IJCAI 2027 official author kit](https://ijcai.org/authors_kit/) |
| [Imperial College London Research Degree Thesis](imperial-research-degree-thesis) | `apa` | [Imperial College Research Degrees Thesis Submission Checklist](https://www.imperial.ac.uk/media/imperial-college/administration-and-support-services/registry/academic-governance/public/academic-policy/research-degree-examinations/Thesis-Submission-Checklist.pdf) |
| [IOP Publishing journal LaTeX manuscript](iop-journal-latex) | `institute-of-physics-numeric` | [IOP Publishing iopjournal template (publisher-authored Overleaf sample)](https://www.overleaf.com/latex/templates/template-for-iop-publishing-journals/dbftskdgszdz) |
| [Jiangnan University School of Design Undergraduate Thesis](jiangnan-design-school-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江南大学设计学院毕业论文（设计）模板](https://sodcn.jiangnan.edu.cn/info/1020/2327.htm) |
| [Kyoto University Graduate School of Biostudies Doctoral Thesis](kyoto-biostudies-doctoral) | `apa` | [Kyoto University Biostudies: Doctoral Degree Applications and Thesis Samples](https://www.lif.kyoto-u.ac.jp/e/student/curriculum/) |
| [Lanzhou University graduate thesis](lzu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [兰州大学研究生院学位论文写作参考规范](https://ge.lzu.edu.cn/xueweishouyu/guizhangzhidu/lunwenguanli/2020/1223/158947.html) |
| [Massachusetts Institute of Technology Thesis](mit-institute-thesis) | `apa` | [MIT Libraries Specifications for Thesis Preparation and current institutional examples](https://libraries.mit.edu/distinctive-collections/thesis-specs/) |
| [Monash University Graduate Research Thesis](monash-graduate-research-thesis) | `apa` | [Monash graduate research approved preliminary pages, February 2026](https://www.monash.edu/__data/assets/word_doc/0020/2341424/Template-thesis-preliminary-pages-Feb-2026.docx) |
| [Nanchang University continuing-education undergraduate thesis](ncu-continuing-education-thesis) | `gb-t-7714-2015-numeric` | [继续教育毕业论文书写式样及写作要求](https://sce.ncu.edu.cn/zszx/crjy/tzgg/6015a0e33a7647889fef84e99983fdfc.htm) |
| [Nanchang University graduate thesis](ncu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文写作规范](https://jxmu.ncu.edu.cn/article.jsp?urltype=news.NewsContentUrl&wbnewsid=17391&wbtreeid=1581) |
| [Nanjing Agricultural University graduate thesis (humanities and social sciences)](njau-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（人文社科类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [Nanjing Agricultural University graduate thesis (natural sciences)](njau-natural-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（自然科学类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [Nanjing Normal University Master’s Thesis](njnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学博硕士论文格式及硕士封面原件镜像](https://github.com/markliuchina/NNU_Master_Thesis_SJTUTex/tree/9259d171d91839ebe432ffeea5ec780092ff4022/nnu_thesis_format_ref) |
| [Nanjing Normal University Undergraduate STEM Thesis](njnu-undergraduate-stem-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学本科理工科毕业论文 LaTeX 模板](https://www.overleaf.com/latex/templates/nan-jing-shi-fan-da-xue-ben-ke-bi-ye-lun-wen-mo-ban/pfwjkmbvykdx) |
| [Nanjing University of Aeronautics and Astronautics graduate thesis](nuaa-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学研究生学位论文撰写要求和模板](https://cepe.nuaa.edu.cn/2026/1208/c15759a419866/page.htm) |
| [Nanjing University of Aeronautics and Astronautics undergraduate thesis](nuaa-undergraduate-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学本科毕业设计（论文）撰写规范及模板](https://cs.nuaa.edu.cn/2026/0603/c10850a400820/page.htm) |
| [Nanjing University of Information Science and Technology graduate thesis](nuist-graduate-thesis-2026) | `gb-t-7714-2025-numeric` | [南京信息工程大学研究生学位论文撰写规范](https://yjs.nuist.edu.cn/info/1013/4445.htm) |
| [Nanjing University of Posts and Telecommunications humanities and social sciences master’s thesis](njupt-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [Nanjing University of Posts and Telecommunications natural sciences graduate thesis](njupt-natural-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [Nanjing University of Science and Technology graduate thesis](njust-graduate-thesis) | `chinese-gb7714-2005-numeric` | [南京理工大学论文撰写格式](https://gs.njust.edu.cn/57/08/c13822a87816/page.htm) |
| [Nanjing University of Science and Technology undergraduate thesis](njust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [南京理工大学论文撰写格式](https://bysj.njust.edu.cn/NewsDetail.aspx?ConfigurationID=n5IuBXqj3nE%3D&HomePageManagementID=dfVN%2FGIodGo%3D) |
| [Nankai University general undergraduate thesis (2027)](nankai-undergraduate-2027) | `gb-t-7714-2015-numeric` | [南开大学本科毕业论文（设计）指导手册（2027），化学学院转发](https://chem.nankai.edu.cn/2026/1204/c24081a608302/page.htm) |
| [Nankai University, College of Life Sciences undergraduate thesis](nankai-life-sciences-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学生命科学学院本科毕业论文管理安排及院版编辑/注释模板](https://sky.nankai.edu.cn/2025/0929/c7808a579358/page.htm) |
| [National University of Defense Technology graduate thesis](nudt-graduate-thesis) | `gb-t-7714-2015-numeric` | [国防科技大学研究生论文 LaTeX 排版参考](https://github.com/Ballad1214/nudtpaper/tree/e9e5f22f9252750c61e8c0d949fafb80631a89e0) |
| [Ningbo University Undergraduate Thesis](nbu-undergraduate-thesis) | Zotero 中文样式 | [宁波大学本科论文 LaTeX 模板（马千里整理）](https://github.com/Yuki-zik/nbu-bachelor-thesis-template/tree/e106d2b691d0fabf800884e696dd3ee8eaa83f0e) |
| [NJAU College of Engineering undergraduate design](njau-engineering-undergraduate-design) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业设计指导手册](https://coe.njau.edu.cn/__local/1/D6/9B/CAB2EB0EA52EE22C10C67550374_349DD79A_7B645.pdf) |
| [NJAU undergraduate thesis](njau-regular-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业论文撰写规范与自然科学当届通知](https://nx.njau.edu.cn/info/1112/10915.htm) |
| [North China Electric Power University doctoral dissertation](ncepu-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学博士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/d1235822dbde49f095df4e83581c235b.htm) |
| [North China Electric Power University English-language doctoral dissertation for international students](ncepu-international-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学国际学生博士学位论文书写范例](https://studyatncepu.ncepu.edu.cn/docs/2025-07/8d18515b1979495fa05fad470cb3b3a6.pdf) |
| [North China Electric Power University master’s thesis](ncepu-masters-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学硕士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/61ab20431ff443ef989f81215c2d5973.htm) |
| [North China Electric Power University undergraduate thesis](ncepu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华北电力大学本科毕业论文 LaTeX 排版参考](https://github.com/obster-y/NCEPU-thesis/tree/c3a0192c07efbfbe4065885f070b3c4985fa2995) |
| [Northeastern University continuing-education undergraduate thesis](neu-continuing-education-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [东北大学继续教育学院 2026 本科论文写作要求及模板（附件 5）](https://sce.neu.edu.cn/2026/0528/c10628a454865/page.htm) |
| [Northeastern University Shenyang graduate thesis](neu-shenyang-graduate) | `gb-t-7714-2015-numeric` | [东北大学本部研究生论文排版参考](https://github.com/sci-m-wang/NEU-Thesis/tree/f0f7e73152df5e4e43ca666451bec8b9185f35b2) |
| [Northeastern University undergraduate thesis](neu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [东北大学本科毕业论文 LaTeX 版式](https://github.com/liuskywalkerjskd/neu-bachelor-thesis-latex/tree/a2d3266454a8ea10ab034bfb139c0bb7ca175b49) |
| [NUIST continuing-education undergraduate thesis or project](nuist-continuing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [2027届继续教育专升本论文（设计）附录10、11](https://webs.nuist.edu.cn/_s35/2026/1120/c9321a303545/page.psp) |
| [NUIST English Department undergraduate thesis](nuist-english-undergraduate-thesis) | `apa` | [南京信息工程大学英语系本科学位论文写作规范与论文模板](https://cla.nuist.edu.cn/997/list.htm) |
| [NUIST Japanese Department undergraduate thesis](nuist-japanese-undergraduate-thesis) | Zotero 中文样式 | [南京信息工程大学本科生毕业论文（日语专业）排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [NUIST undergraduate thesis or graduation project](nuist-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京信息工程大学本科生毕业论文（设计）撰写排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [Ocean University of China humanities and social sciences graduate thesis](ouc-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [Ocean University of China STEM and medicine graduate thesis](ouc-stem-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [Ocean University of China undergraduate thesis (2027)](ouc-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国海洋大学2027届本科毕业论文（设计）撰写规范及附表](https://jwc.ouc.edu.cn/2026/1023/c6517a540119/page.htm) |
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
| [Renmin University of China undergraduate thesis](ruc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国人民大学图书馆本科毕业论文官方模板](https://lib.ruc.edu.cn/docs/2026-06/d39e8e6dbd9f485d93a1e193344f78fa.docx) |
| [ROBOT Journal Named and Double-Blind Submission](robot-journal-submission) | Zotero 中文样式 | [中国科学院沈阳自动化所《机器人》投稿指南和官方 Word / LaTeX 下载](https://robot.sia.cn/xiazaizhongxin) |
| [Scientia Agricultura Sinica Chinese Research Submission](scientia-agricultura-sinica-cn-submission) | Zotero 中文样式 | [《中国农业科学》编辑部征稿简则](https://www.chinaagrisci.com/CN/column/column5.shtml) |
| [Scientia Sinica Vitae Chinese Research Submission](scientia-sinica-vitae-cn-submission) | Zotero 中文样式 | [《中国科学：生命科学》中文官方稿件准备与投稿须知](https://www.scicloudcenter.com/SSV/fileNotLogin/instructions) |
| [SCUT School of Design undergraduate design thesis](scut-undergraduate-design-2026) | Zotero 中文样式 | [华南理工大学设计学院2026届创作规范、撰写规范及格式范例](https://www2.scut.edu.cn/design/2025/1125/c38633a611298/page.htm) |
| [Seoul National University Graduate Thesis and Dissertation](snu-graduate-thesis) | `apa` | [Seoul National University Library: Official Thesis Format and Submission](https://lib.snu.ac.kr/using/thesis/submission/s-guide/) |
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
| [SHUTCM continuing education Chinese pharmacy thesis](shutcm-continuing-education-pharmacy-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学中药学专业论文规范](https://jxjy.shutcm.edu.cn/2925/list.htm) |
| [SHUTCM continuing education nursing thesis](shutcm-continuing-education-nursing-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学护理学专业论文规范](https://jxjy.shutcm.edu.cn/_t166/2026/1110/c2912a177389/page.psp) |
| [Soochow University humanities graduate thesis](suda-humanities-graduate-thesis-2026) | Zotero 中文样式 | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [Soochow University STEM graduate thesis](suda-stem-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [Soochow University undergraduate thesis](suda-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [苏州大学本科毕业设计（论文）工作办法、装订及打印格式](https://ssis.suda.edu.cn/_upload/article/files/9c/fe/39e8a21c4d8cb8f549fba938f226/1036d39f-3840-40be-8871-5e50e7fc8550.pdf#page=19) |
| [South China University of Technology academic doctoral thesis](scut-academic-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology academic master thesis](scut-academic-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology professional doctoral thesis](scut-professional-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [South China University of Technology professional master thesis](scut-professional-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [Southeast University Undergraduate Thesis or Graduation Design](seu-undergraduate-2025) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学本科毕业设计（论文）参考模板（2025年3月修订）](https://jwc.seu.edu.cn/2025/0320/c21686a522328/page.htm) |
| [Springer Nature sn-jnl (double column)](springer-nature-sn-jnl-double) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Springer Nature sn-jnl (single column)](springer-nature-sn-jnl-single) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Sun Yat-sen University graduate thesis (August 2024 common format)](sysu-graduate-2024) | Zotero 中文样式 | [中山大学研究生学位论文格式要求（2024年8月修订），2026年9月通知附件7](https://zssom.sysu.edu.cn/article/12170) |
| [Sun Yat-sen University MPA thesis](sysu-mpa) | `apa-6th-edition` | [中山大学 MPA 学位论文格式规范（2023年12月修订）；2026年通知附件3](https://mpa.sysu.edu.cn/article/807) |
| [Sun Yat-sen University undergraduate thesis](sysu-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中山大学本科毕业论文（设计）写作与印制规范（2027 届通知附件）](https://seit.sysu.edu.cn/article/3111) |
| [Sun Yat-sen University Zhongshan School of Medicine doctoral thesis](sysu-medicine-doctor) | Zotero 中文样式 | [中山医学院 2026 年 9 月论文审核通知，附件7、8](https://zssom.sysu.edu.cn/article/12170) |
| [SUSTech English-language undergraduate thesis](sustech-undergraduate-english) | `china-national-standard-gb-t-7714-2015-numeric` | [南方科技大学本科生毕业设计（论文）撰写规范与英文封面](https://sustech.edu.cn/zh/investigate-and-treat.html#graduation-project) |
| [Taylor & Francis Interact largeformat single-column manuscript](tandf-interact-large) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [Taylor & Francis Interact standard single-column manuscript](tandf-interact-standard) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [TU Delft Doctoral Dissertation](tudelft-doctoral-dissertation) | `apa` | [TU Delft Graduate School: Doctoral Regulations and January 2026 Title Page Manuals](https://www.tudelft.nl/en/ae/research/ae-graduate-school/forms-regulations-documents) |
| [University College London Doctoral Thesis](ucl-doctoral-thesis) | `apa` | [UCL Doctoral School: Thesis preparation, submission and publishing](https://www.ucl.ac.uk/study/doctoral-school/regulations/essential-procedures-and-policies/thesis-preparation-submission-and-publishing) |
| [University of British Columbia Okanagan Graduate Thesis](ubc-okanagan-graduate-thesis) | `harvard-cite-them-right` | [UBC Okanagan College of Graduate Studies, Thesis Preparation and Committee Recommendation Form](https://gradstudies.ok.ubc.ca/academics/thesis-and-dissertation/preparation/) |
| [University of British Columbia Vancouver Graduate Thesis](ubc-vancouver-graduate-thesis) | `apa` | [UBC Vancouver current Graduate and Postdoctoral Studies formatting; Sample Thesis V4, 27 March 2026](https://www.grad.ubc.ca/current-students/dissertation-thesis-preparation/formatting-requirements) |
| [University of California, Berkeley Doctoral Dissertation](berkeley-doctoral-dissertation) | `apa` | [Berkeley Graduate Division Dissertation Writing and Filing, official standard, DE and joint examples](https://grad.berkeley.edu/academics/degree-progress/dissertation/) |
| [University of Cambridge Research Degree Thesis (Electronic)](cambridge-pgr-thesis) | `apa` | [Cambridge Students Research Degree Thesis Submission Checklist, March 2026](https://www.cambridgestudents.cam.ac.uk/files/pgr_thesis_submission_checklist.pdf) |
| [University of Edinburgh Postgraduate Research Thesis](edinburgh-pgr-thesis) | `apa` | [University of Edinburgh Postgraduate Research Thesis Guidance, effective 1 August 2026](https://registryservices.ed.ac.uk/sites/default/files/2026-08/Postgraduate%20Research%20Thesis%20Guidance.pdf) |
| [University of Illinois Urbana-Champaign Graduate Thesis](illinois-graduate-thesis) | `apa` | [Graduate College: Thesis Format Requirements](https://grad.illinois.edu/academics/thesis-dissertation/format-requirements) |
| [University of International Business and Economics Graduate Thesis](uibe-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学研究生学位论文写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/36d2c42e7c0b43d4b137ddcce50fb47c.htm) |
| [University of International Business and Economics Undergraduate Thesis](uibe-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学本科毕业论文（设计）写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/c41a7d0cc7964a1c9416a67598a4d653.htm) |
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
| [Westlake University doctoral dissertation](westlake-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西湖大学学位论文 LaTeX 模板 WestlakeThesis](https://ctan.org/pkg/westlakethesis) |
| [Wiley PDF Design single-column manuscript](wiley-pdf-design-single) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wiley PDF Design two-column manuscript](wiley-pdf-design-double) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Xidian University Chinese academic master’s and doctoral thesis](xidian-academic-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5087.htm) |
| [Xidian University Chinese professional master's thesis](xidian-professional-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5086.htm) |
| [Zhejiang Normal University undergraduate thesis (Chinese)](zjnu-undergraduate-thesis-zh) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（中文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [Zhejiang Normal University undergraduate thesis (English)](zjnu-undergraduate-thesis-en) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（英文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [Zhejiang University of Technology School of Computer Science graduate thesis](zjut-cs-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文格式规范与范例](https://cs.zjut.edu.cn/jsp/news.jsp?neId=8501) |
| [Zhejiang University of Technology School of Physics undergraduate thesis](zjut-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [毕业论文撰写规范和参考格式](https://wlxy.zjut.edu.cn/index.php/Index/file_news_read?id=9414&pid=4&mid=92) |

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
