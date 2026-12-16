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

共 100 套期刊、會議與學位論文範本，依上面的步驟放入即可使用。

| 範本 | 預設引文樣式 | 依據 |
|---|---|---|
| [AAAI-27 Conference Manuscript](aaai-27) | `apa` | [AAAI-27 official author kit and submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) |
| [ACS general LaTeX-layout manuscript](acs-manuscript) | `american-chemical-society` | [ACS Publications and Joseph Wright official LaTeX submission template](https://www.overleaf.com/latex/templates/latex-template-for-american-chemical-society-acs-journal-submissions/nzngbcrcptmm) |
| [Acta Chimica Sinica A4 Research Submission](acta-chimica-sinica-submission) | `american-chemical-society` | [《化学学报》编辑部作者指南 §3](https://sioc-journal.cn/Jwk_hxxb/CN/column/column58.shtml) |
| [Acta Electronica Sinica Manuscript for Double-blind Review](aes-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》官网投稿模板下载](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [Acta Meteorologica Sinica Chinese Submission](acta-meteorologica-sinica-cn-submission) | Zotero 中文样式 | [中国气象学会期刊《气象学报》官方征稿简则](https://pubs.cstam.org.cn/data/article/qxxb/preview/pdf/1-6-4-2-1-3-3-1-5-4-zgjz.pdf) |
| [Acta Psychologica Sinica Anonymous Submission](acta-psychologica-sinica-review) | Zotero 中文样式 | [《心理学报》编辑部投稿指南](https://journal.psych.ac.cn/xlxb/CN/column/column6.shtml) |
| [APA 7 professional manuscript](apa-7-professional) | `apa` | [APA Style: Professional Paper Format](https://apastyle.apa.org/style-grammar-guidelines/paper-format) |
| [APS Physical Review Accelerators and Beams preprint](aps-prab-preprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [APS Physical Review Accelerators and Beams reprint](aps-prab-reprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [Australian National University Higher Degree by Research Thesis](anu-hdr-thesis) | `apa` | [ANU HDR Submission and Examination Procedure, 5 August 2026](https://policies.anu.edu.au/ppl/document/ANUP_012815) |
| [Carnegie Mellon University College of Engineering Thesis](cmu-engineering-thesis) | `harvard-cite-them-right` | [CMU College of Engineering Thesis and Dissertation Standards and exact title page sample](https://engineering.cmu.edu/education/academic-policies/graduate-policies/thesis-dissertation.html) |
| [Cell Press STAR Methods final manuscript](cell-press-star-manuscript) | `cell` | [Cell Press article templates and STAR Methods author guide](https://www.cell.com/information-for-authors/article-templates) |
| [China Agricultural University natural sciences undergraduate thesis](cau-undergraduate-natural) | Zotero 中文样式 | [中国农业大学本科生毕业论文（设计）撰写基本规范与模板](https://jszx.cau.edu.cn/art/2025/9/2/art_30571_1079380.html) |
| [Chinese Annals of Mathematics, Series A, Initial Submission](chinese-annals-math-a-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学《数学年刊 A 辑》征稿简则](https://camath.fudan.edu.cn/camacn/ch/first_menu.aspx?parent_id=20081019192541001) |
| [Chinese Journal of Atmospheric Sciences Research Submission](chinese-journal-atmospheric-sciences-submission) | Zotero 中文样式 | [中国科学院大气科学期刊平台：《大气科学》征稿简则](https://www.iapjournals.ac.cn/dqkx/zgjz) |
| [Chinese University of Hong Kong Graduate Thesis](cuhk-graduate-thesis) | `harvard-cite-them-right` | [CUHK Graduate School – Chapter 6: Guide to Thesis Formatting](https://www.gs.cuhk.edu.hk/thesis/research-and-thesis-writing/ch6) |
| [Columbia University GSAS PhD Dissertation](columbia-gsas-phd) | `apa` | [Columbia University GSAS Formatting Guidelines and Dissertation Template](https://www.gsas.columbia.edu/content/formatting-guidelines-and-dissertation-template) |
| [Computer Engineering (China), 2026 Submission](computer-engineering-submission) | Zotero 中文样式 | [《计算机工程》编辑部下载中心：2026年7月投稿模板、图形与参考文献规范](https://www.ecice06.com/CN/column/column33.shtml) |
| [Cornell University Graduate Thesis and Dissertation](cornell-graduate-thesis) | `apa` | [Cornell Graduate School: Formatting Requirements](https://gradschool.cornell.edu/academic-progress/degrees-fields/research-degree-requirements/thesis-dissertation/writing-your-thesis-dissertation/formatting-requirements/) |
| [East China Normal University academic thesis](ecnu-academic-dissertation) | `china-national-standard-gb-t-7714-2015-note` | [华东师范大学研究生院学位论文基本格式](https://yjsy.ecnu.edu.cn/10/67/c42087a69735/page.htm) |
| [ECNU School of Ecological and Environmental Sciences undergraduate thesis](ecnu-ecology-undergraduate-2027) | `china-national-standard-gb-t-7714-2015-numeric` | [生态与环境科学学院2027届本科生毕业论文（设计）工作细则](https://sees.ecnu.edu.cn/14/d1/c41127a791761/page.htm) |
| [Elsevier CAS (double column)](elsevier-cas-dc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier CAS (single column)](elsevier-cas-sc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier elsarticle submission manuscript](elsevier-elsarticle-preprint) | `american-mathematical-society-numeric` | [Elsevier LaTeX instructions and elsarticle author package](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions) |
| [ETH Zurich Doctoral Thesis](eth-zurich-doctoral-thesis) | `apa` | [ETH Zurich Doctoral Thesis and Appendices 2–3](https://ethz.ch/students/en/doctorate/doctoral-thesis-examination.html) |
| [Frontiers Letter Word-layout manuscript](frontiers-word-manuscript) | `frontiers` | [Frontiers official Word templates and author guidelines](https://www.frontiersin.org/Design/zip/Frontiers_Word_Templates.zip) |
| [Frontiers standard single-column manuscript](frontiers-manuscript) | `frontiers` | [Frontiers author guidelines and official publication templates](https://www.frontiersin.org/guidelines/author-guidelines) |
| [Fuzzy Systems and Mathematics Research Submission](fuzzy-systems-mathematics-submission) | Zotero 中文样式 | [编辑部 2026 年 4 月征稿简则和编写格式规范](https://mohu.org/zh/%E5%BE%81%E7%A8%BF%E7%AE%80%E5%88%99) |
| [Harbin Institute of Technology Humanities and Social Sciences doctoral dissertation](hit-doctor-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology Humanities and Social Sciences master’s thesis](hit-master-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology STEM doctoral dissertation](hit-doctor-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [Harbin Institute of Technology STEM master’s thesis](hit-master-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [HICSS Submission and Proceedings Paper](hicss-proceedings) | `apa` | [HICSS Author Instructions and Initial/Final Format Specifications](https://hicss.hawaii.edu/authors/) |
| [HKU Literary and Cultural Studies MA Dissertation](hku-malcs-dissertation) | `modern-language-association` | [HKU MALCS Guidelines on the Presentation of Dissertations](https://complit.hku.hk/malcs/download/Guidelines%20on%20the%20Presentation%20of%20Dissertation%20Portfolio%20Individual%20Project.pdf) |
| [Hohai University undergraduate thesis (science and engineering)](hhu-undergraduate-stem) | Zotero 中文样式 | [河海大学本科毕业设计（论文）基本规范（理工科）及正式附件](https://hyxy.hhu.edu.cn/_upload/article/files/ae/77/2b8ef6ef424089223af47de3c858/2985c7ba-3b82-4045-9dd1-9f8dffbb3ca2.pdf) |
| [Hong Kong Polytechnic University RPg Thesis](polyu-rpg-thesis) | `apa` | [PolyU 2026/27 RPG Handbook – Regulations on Format and Presentation](https://www.polyu.edu.hk/gs/rpghandbook/ref-regulations-format-thesis/) |
| [ICLR 2027 Conference Paper](iclr-2027) | `apa` | [ICLR 2027 official author guidelines and conference author kit](https://iclr.cc/Conferences/2027/AuthorGuidelines) |
| [ICML 2027 Conference Paper](icml-2027) | `apa` | [ICML 2027 Author Instructions and official style package](https://icml.cc/Conferences/2027/AuthorInstructions) |
| [IEEE Access two-column manuscript](ieee-access) | `ieee` | [IEEE Access Guide and official Word template](https://ieeeaccess.ieee.org/authors/preparing-your-article/) |
| [IEEE VIS 2027 VGTC Conference Short Paper](ieee-vis-vgtc-short) | `association-for-computing-machinery` | [IEEE VIS 2027 Short Papers and VGTC Conference Formatting Guidelines](https://ieeevis.org/year/2027/info/call-participation/shortpapers/) |
| [IEEE/CVF Computer Vision Paper](cvf-conference-paper) | `ieee` | [CVPR 2027 official author kit and guidelines](https://cvpr.thecvf.com/Conferences/2027/AuthorGuidelines) |
| [Imperial College London Research Degree Thesis](imperial-research-degree-thesis) | `apa` | [Imperial College Research Degrees Thesis Submission Checklist](https://www.imperial.ac.uk/media/imperial-college/administration-and-support-services/registry/academic-governance/public/academic-policy/research-degree-examinations/Thesis-Submission-Checklist.pdf) |
| [IOP Publishing journal LaTeX manuscript](iop-journal-latex) | `institute-of-physics-numeric` | [IOP Publishing iopjournal template (publisher-authored Overleaf sample)](https://www.overleaf.com/latex/templates/template-for-iop-publishing-journals/dbftskdgszdz) |
| [Kyoto University Graduate School of Biostudies Doctoral Thesis](kyoto-biostudies-doctoral) | `apa` | [Kyoto University Biostudies: Doctoral Degree Applications and Thesis Samples](https://www.lif.kyoto-u.ac.jp/e/student/curriculum/) |
| [Massachusetts Institute of Technology Thesis](mit-institute-thesis) | `apa` | [MIT Libraries Specifications for Thesis Preparation and current institutional examples](https://libraries.mit.edu/distinctive-collections/thesis-specs/) |
| [Monash University Graduate Research Thesis](monash-graduate-research-thesis) | `apa` | [Monash graduate research approved preliminary pages, February 2026](https://www.monash.edu/__data/assets/word_doc/0020/2341424/Template-thesis-preliminary-pages-Feb-2026.docx) |
| [Nankai University general undergraduate thesis (2027)](nankai-undergraduate-2027) | `gb-t-7714-2015-numeric` | [南开大学本科毕业论文（设计）指导手册（2027），化学学院转发](https://chem.nankai.edu.cn/2026/1204/c24081a608302/page.htm) |
| [Nankai University, College of Life Sciences undergraduate thesis](nankai-life-sciences-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学生命科学学院本科毕业论文管理安排及院版编辑/注释模板](https://sky.nankai.edu.cn/2025/0929/c7808a579358/page.htm) |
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
| [PLOS ONE single-column manuscript](plos-one-manuscript) | `plos` | [PLOS ONE official initial submission guidance and v3.8 authoring kit](https://journals.plos.org/plosone/s/latex) |
| [Renmin University of China undergraduate thesis](ruc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国人民大学图书馆本科毕业论文官方模板](https://lib.ruc.edu.cn/docs/2026-06/d39e8e6dbd9f485d93a1e193344f78fa.docx) |
| [ROBOT Journal Named and Double-Blind Submission](robot-journal-submission) | Zotero 中文样式 | [中国科学院沈阳自动化所《机器人》投稿指南和官方 Word / LaTeX 下载](https://robot.sia.cn/xiazaizhongxin) |
| [Scientia Sinica Vitae Chinese Research Submission](scientia-sinica-vitae-cn-submission) | Zotero 中文样式 | [《中国科学：生命科学》中文官方稿件准备与投稿须知](https://www.scicloudcenter.com/SSV/fileNotLogin/instructions) |
| [SCUT School of Design undergraduate design thesis](scut-undergraduate-design-2026) | Zotero 中文样式 | [华南理工大学设计学院2026届创作规范、撰写规范及格式范例](https://www2.scut.edu.cn/design/2025/1125/c38633a611298/page.htm) |
| [Seoul National University Graduate Thesis and Dissertation](snu-graduate-thesis) | `apa` | [Seoul National University Library: Official Thesis Format and Submission](https://lib.snu.ac.kr/using/thesis/submission/s-guide/) |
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
| [University of Macau Doctoral Thesis (English)](um-doctoral-thesis-en) | `apa` | [UM Graduate School Doctoral Thesis Format r02](https://grs.um.edu.mo/wp-content/uploads/Guidelines-Governing-the-Format-of-PhD-Theses-Final.pdf) |
| [University of Manchester PGR Research Thesis](manchester-pgr-thesis) | `apa` | [University of Manchester Presentation of Theses Policy, March 2026 §§6–9](https://documents.manchester.ac.uk/display.aspx?DocID=7420) |
| [University of Melbourne Graduate Research Thesis](unimelb-research-thesis) | `apa` | [Preparation of Graduate Research Theses Process](https://gradresearch.unimelb.edu.au/processes/preparation-of-graduate-research-theses) |
| [University of Michigan Rackham Doctoral Dissertation](michigan-rackham-dissertation) | `apa` | [Rackham Graduate School: Doctoral Dissertation Formatting Guidelines](https://rackham.umich.edu/navigating-your-degree/formatting-guidelines/) |
| [University of Queensland HDR Thesis](uq-hdr-thesis) | `apa` | [UQ Thesis Preliminary Pages and current format rules](https://my.uq.edu.au/node/1707/5) |
| [University of Science and Technology of China undergraduate thesis](ustc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学技术大学本科毕业论文（设计）](https://www.teach.ustc.edu.cn/?attachment_id=13867) |
| [University of Sydney Higher Degree by Research Thesis (Examination)](sydney-hdr-thesis-exam) | `apa` | [University of Sydney – Preparing your thesis](https://www.sydney.edu.au/research/graduate-research/current-students/thesis-and-examination/preparing-your-thesis.html) |
| [University of Toronto SGS Graduate Thesis](utoronto-sgs-thesis) | `apa` | [University of Toronto SGS Producing Your Thesis and official Word template](https://www.sgs.utoronto.ca/current-students/program-completion/producing-your-thesis/) |
| [UNSW Sydney Higher Degree Research Thesis](unsw-hdr-thesis) | `apa` | [UNSW Thesis Format Guide – 3 August 2026](https://www.unsw.edu.au/content/dam/pdfs/research/higher-degree-research/thesis-format-guide.pdf) |
| [UTokyo Komaba GPEAK Doctoral Dissertation](utokyo-komaba-gpeak-doctoral) | `apa` | [UTokyo Komaba GPEAK 2026A Dissertation Guidelines and First Page](https://www.c.u-tokyo.ac.jp/eng_site/graduate/thesis/doctor/) |
| [Wiley PDF Design single-column manuscript](wiley-pdf-design-single) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wiley PDF Design two-column manuscript](wiley-pdf-design-double) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Xidian University Chinese academic master’s and doctoral thesis](xidian-academic-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5087.htm) |
| [Xidian University Chinese professional master's thesis](xidian-professional-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5086.htm) |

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
