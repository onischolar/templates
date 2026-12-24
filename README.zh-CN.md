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

共 2380 套期刊、会议与学位论文模板，按上面的步骤放入即可使用。

| 模板 | 默认引文样式 | 依据 |
|---|---|---|
| [《3L: Language, Linguistics, Literature》投稿稿](3l-southeast-asian-english-language-studies-en-submission) | `apa` | [3L Submission Guidelines and Official Style Sheet](https://ejournal.ukm.my/3l/announcement/view/213) |
| [A0 竖版学术海报](academic-poster-a0-portrait) | `apa` | [University of York: Posters with a Powerful Point — Preparation](https://subjectguides.york.ac.uk/posters/preparation) |
| [国自然中日韩前瞻计划英文申请正文](nsfc-jsps-nrf-a3-foresight-research-narrative) | `elsevier-harvard` | [A3 Foresight Program, common English Form A, sections 5–6](https://www.jsps.go.jp/j-foresight/01_boshuyoko.html) |
| [AAAI-27 双栏会议论文](aaai-27) | `apa` | [AAAI-27 official author kit and submission instructions](https://aaai.org/conference/aaai/aaai-27/submission-instructions/) |
| [商务传播协会 Rogers／Anderson 研究基金申请书](abc-rogers-anderson-research-proposal) | `apa` | [Association for Business Communication — Rogers and Anderson Grant Requirements, 16 Dec 2025, pp. 3–4](https://higherlogicdownload.s3.amazonaws.com/TABC/2a6341d8-64a1-4735-9839-09a0094bc417/UploadedImages/Rogers_and_Anderson/Rogers_and_Anderson_Grants_16Dec25.pdf) |
| [学术月刊 投稿论文](academic-monthly-cn-submission) | Zotero 中文样式 | [《学术月刊》2026年投稿须知及2026年第2期刊文](https://www.xsyk021.com/news/tougaozhinan.htm) |
| [学术研究](academic-research-guangdong-cn-submission) | Zotero 中文样式 | [《学术研究》编辑部投稿指南及稿件样本](https://www.southacademic.com/dgzn/content/post_255933.html) |
| [会计与经济研究 投稿论文](accounting-and-economics-research-cn-submission) | Zotero 中文样式 | [《会计与经济研究》现行投稿指南、2020体例范文及2026年第4期刊文](https://aer.lixin.edu.cn/news/wenzhangtili.htm) |
| [《会计研究》投稿稿](accounting-research-cn-submission) | Zotero 中文样式 | [中国会计学会《会计研究》投稿须知](https://www.asc.net.cn/AccountingResearch/MagazineProfile.aspx?type=tgzn) |
| [ACL ARR 会议论文](acl-arr-conference-paper) | `association-for-computational-linguistics` | [ACL Rolling Review author instructions and official ACL author kit](https://aclrollingreview.org/authors) |
| [ACM CHI 单栏投稿稿](acm-chi-manuscript) | `association-for-computing-machinery` | [ACM CHI 2027 Publication Formats](https://chi2027.acm.org/chi-publication-formats/) |
| [ACM 双栏会议论文投稿稿](acm-sigconf-submission) | `acm-sig-proceedings-long-author-list` | [ACM proceedings template and KDD 2027 research-track format](https://kdd2027.kdd.org/research-track-call-for-papers/) |
| [ACM SIGPLAN 系统会议双栏投稿稿](acm-sigplan-systems-submission) | `association-for-computing-machinery` | [SOSP official SIGPLAN 10pt format and EuroSys submission requirements](https://www.sigops.org/s/conferences/sosp/2026/cfp.html) |
| [ACS 通用 LaTeX 单栏投稿稿](acs-manuscript) | `american-chemical-society` | [ACS Publications and Joseph Wright official LaTeX submission template](https://www.overleaf.com/latex/templates/latex-template-for-american-chemical-society-acs-journal-submissions/nzngbcrcptmm) |
| [《声学学报》投稿稿](acta-acustica-cn-submission) | Zotero 中文样式 | [《声学学报》编辑部投稿指南和下载中心论文模板](https://www.jac.ac.cn/tougaozhinan) |
| [《空气动力学学报》投稿稿](acta-aerodynamica-sinica-cn-submission) | Zotero 中文样式 | [《空气动力学学报》现行官方投稿指南及双盲要求](https://kqdlxxb.xml-journal.net/tougaozhinan) |
| [《航空学报》中文投稿稿](acta-aeronautica-et-astronautica-sinica-cn-submission) | Zotero 中文样式 | [《航空学报》官方投稿须知与2026年10月论文模板](https://hkxb.buaa.edu.cn/CN/column/column86.shtml) |
| [《江西农业大学学报》中文研究论文投稿稿](acta-agriculturae-universitatis-jiangxiensis-cn-submission) | Zotero 中文样式 | [江西农业大学《江西农业大学学报》论文模板附件2](https://yanjiusheng.jxau.edu.cn/info/1039/2368.htm) |
| [《浙江农业学报》投稿稿](acta-agriculturae-zhejiangensis-cn-submission) | Zotero 中文样式 | [浙江农业学报编辑部：投稿指南与论文格式](https://www.zjnyxb.cn/CN/instruction) |
| [《作物学报》投稿](acta-agronomica-sinica-submission) | `gb-t-7714-2015-numeric` | [《作物学报》编辑部投稿指南](https://zwxb.chinacrops.org/CN/column/column7.shtml) |
| [考古学报 投稿论文](acta-archaeologica-sinica-cn-submission) | Zotero 中文样式 | [考古杂志社2019年投稿须知及《考古学报》2026年第4期原刊](https://lsxb.ajcass.com/cn/article/184047639) |
| [兵工学报投稿](acta-armamentarii-cn-submission) | Zotero 中文样式 | [《兵工学报》现行投稿须知（2026年，GB/T 7714—2025版）](https://www.co-journal.com/zh/info/22067/) |
| [《天文学报》论文投稿稿](acta-astronomica-sinica-cn-submission) | `gb-t-7714-2015-numeric` | [中国科学院紫金山天文台《天文学报》论文投稿模板](https://pmo.cas.cn/xscbw/twxb/tgll/) |
| [《自动化学报》中文投稿稿](acta-automatica-sinica-cn-submission) | `ieee` | [《自动化学报》投稿须知及投稿排版建议](https://www.aas.net.cn/news/lunwenmoban.htm) |
| [《西北植物学报》投稿稿](acta-botanica-boreali-occidentalia-sinica-cn-submission) | Zotero 中文样式 | [《西北植物学报》2021年第9期编辑部投稿须知（参考网刊载）及2024年第44卷原刊](https://m.fx361.com/news/2021/0414/21421822.html) |
| [《化学学报》研究论文 A4 投稿](acta-chimica-sinica-submission) | `american-chemical-society` | [《化学学报》编辑部作者指南 §3](https://sioc-journal.cn/Jwk_hxxb/CN/column/column58.shtml) |
| [《生态学报》中文论文投稿](acta-ecologica-sinica-cn-submission) | Zotero 中文样式 | [《生态学报》官方投稿规范与随附论文模板](https://www.ecologica.cn/stxb/site/menu/20080722101552001) |
| [编辑学报](acta-editologica-cn-submission) | Zotero 中文样式 | [《编辑学报》编辑部论文格式规范](https://bjxb.ijournals.cn/ch/reader/view_news.aspx?id=20230302170710001) |
| [《电子学报》录用修改稿](aes-accepted-revision) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》录用稿件修改模板（2026-06-24）](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [《电子学报》单栏匿名投稿](aes-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《电子学报》官网投稿模板下载](https://ejournal.org.cn/cn/newsInfo/6274/0) |
| [昆虫学报投稿论文](acta-entomologica-sinica-cn-submission) | Zotero 中文样式 | [《昆虫学报》主办单位期刊介绍及2025年第7期真实刊文](https://www.ioz.cas.cn/gb2018/cbw/xsqk/201805/t20180507_5007416.html) |
| [测绘学报投稿](acta-geodaetica-et-cartographica-sinica-cn-submission) | Zotero 中文样式 | [《测绘学报》2026年第9期投稿指南及第10期版式](https://castjournals.cast.org.cn/joweb/chxb/CN/current) |
| [《地理学报》中文论文投稿](acta-geographica-sinica-cn-submission) | Zotero 中文样式 | [《地理学报》官网模板文章与投稿须知](https://www.geog.com.cn/CN/column/column2270.shtml) |
| [《地质学报》投稿稿](acta-geologica-sinica-cn-submission) | Zotero 中文样式 | [《地质学报》编辑部投稿指南](https://www.geojournals.cn/dzxb/ch/first_menu.aspx?parent_id=2008061202354001) |
| [《园艺学报》PDF 投稿稿](acta-horticulturae-sinica-cn-pdf-submission) | Zotero 中文样式 | [《园艺学报》官方论文模板与投稿指南](https://www.ahs.ac.cn/CN/column/column184.shtml) |
| [ACTA ILOCANDIA 英文投稿稿件](acta-ilocandia-en-submission) | `apa` | [Current submission guidelines and four official manuscript templates](https://drej.dmmmsu.edu.ph/index.php/DOJ/about/submissions) |
| [复合材料学报投稿](acta-materiae-compositae-sinica-cn-submission) | `gb-t-7714-2015-numeric` | [《复合材料学报》论文模板（2023-06，官网现行）](https://fhclxb.buaa.edu.cn/lunwenmuban) |
| [《数学物理学报（A辑）》投稿稿](acta-mathematica-scientia-a-cn-submission) | `gb-t-7714-2015-numeric` | [中国科学院《数学物理学报》官方稿约及2026年A辑投稿指南](https://apm.cas.cn/cbw/sxwlxb/gyxx/) |
| [《数学学报》中文投稿稿](acta-mathematica-sinica-cn-submission) | `elsevier-with-titles-alphabetical` | [《数学学报》中文版编辑部投稿指南](https://actamath.cjoe.ac.cn/Jwk_sxxb_cn/CN/column/column14.shtml) |
| [《应用数学学报》投稿稿](acta-mathematicae-applicatae-sinica-cn-submission) | `elsevier-with-titles-alphabetical` | [《应用数学学报》作者指南（2026年第4期，刊载内容转载）](https://www.eshukan.com/sci/scidisplayj.aspx?jid=711&jtype=0) |
| [《气象学报》中文版来稿](acta-meteorologica-sinica-cn-submission) | Zotero 中文样式 | [中国气象学会期刊《气象学报》官方征稿简则](https://pubs.cstam.org.cn/data/article/qxxb/preview/pdf/1-6-4-2-1-3-3-1-5-4-zgjz.pdf) |
| [Acta Oceanologica Sinica 投稿稿](acta-oceanologica-sinica-en-submission) | `springer-basic-author-date` | [Acta Oceanologica Sinica – Information for Authors](https://link.springer.com/journal/13131/submission-guidelines) |
| [《光学学报》纸刊研究论文投稿](acta-optica-sinica-print-research-submission) | Zotero 中文样式 | [《光学学报》纸刊投稿模板下载](https://www.opticsjournal.net/j/gxxb/news/pt120618000033lhnkq.html) |
| [土壤学报投稿论文](acta-pedologica-sinica-cn-submission) | Zotero 中文样式 | [中国科学院南京土壤研究所《土壤学报》投稿须知（2025-12-01）](https://issas.cas.cn/jgsz/zcxt/qkbjb/202512/t20251201_8019244.html) |
| [《石油学报》中文投稿稿](acta-petrolei-sinica-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《石油学报》编辑部现行投稿须知](https://www.syxb-cps.com.cn/CN/column/item9.shtml) |
| [岩石学报投稿](acta-petrologica-sinica-cn-submission) | Zotero 中文样式 | [《岩石学报》官网投稿须知（2022-12-27发布）](https://www.ysxb.ac.cn/aps/tgzn) |
| [药学学报投稿](acta-pharmaceutica-sinica-cn-submission) | Zotero 中文样式 | [《药学学报》2019年第1期投稿须知及2026年第61卷正式刊样](https://castjournals.cast.org.cn/joweb/yxxb/CN/2026/61/5) |
| [《物理学报》投稿稿](acta-physica-sinica-cn-submission) | Zotero 中文样式 | [《物理学报》官方 Word 写作模板](https://editorial.iphy.ac.cn/journalx_aps/basicinfo/viewHtmlFile.action?id=23) |
| [《物理化学学报》投稿稿](acta-physico-chimica-sinica-double-blind-submission) | `american-chemical-society` | [《物理化学学报》编辑部征稿简则](https://www.whxb.pku.edu.cn/journalx_wlhx/basicinfo/viewHtmlFile.action?id=8) |
| [《高分子学报》研究论文投稿稿](acta-polymerica-sinica-research-submission) | Zotero 中文样式 | [《高分子学报》征稿简则及摘要优化调整公告](https://www.gfzxb.org/cn/info/3756) |
| [Acta Polytechnica 与 CTU Proceedings 审稿稿](acta-polytechnica-ctu-en-review-submission) | `elsevier-with-titles` | [Czech Technical University — Acta Polytechnica submission templates](https://ojs.cvut.cz/ojs/index.php/ap/about/submissions) |
| [《心理学报》投稿与修改稿（匿名）](acta-psychologica-sinica-review) | Zotero 中文样式 | [《心理学报》编辑部投稿指南](https://journal.psych.ac.cn/xlxb/CN/column/column6.shtml) |
| [《环境科学学报》投稿稿](acta-scientiae-circumstantiae-cn-submission) | Zotero 中文样式 | [《环境科学学报》2026年10期正式论文版式（科学出版社）](https://files.sciengine.com/pdfs/0253-2468/34C1198FA74C44B09636F66A34B6CCB0-1792563238887.pdf) |
| [《北京大学学报（自然科学版）》投稿稿](peking-university-natural-sciences-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《北京大学学报（自然科学版）》投稿指南](https://xbna.pku.edu.cn/CN/column/column3.shtml) |
| [地震学报投稿论文](acta-seismologica-sinica-cn-submission) | Zotero 中文样式 | [《地震学报》2023年第4期征稿简则及2026官方期刊资料](https://www.eshukan.com/sci/scidisplayj.aspx?jid=1108&jtype=0) |
| [兽类学报投稿论文](acta-theriologica-sinica-cn-submission) | Zotero 中文样式 | [《兽类学报》官网投稿指南（现行论文模板指向）](https://www.mammal.cn/CN/column/column3.shtml) |
| [《安徽医科大学学报》论著投稿稿](anhui-medical-university-journal-original-article-cn-submission) | Zotero 中文样式 | [《安徽医科大学学报》编辑部论文写作模板及投稿须知](https://www.aydxb.cn/show.php?info_id=254) |
| [《畜牧兽医学报》中文论著投稿稿](acta-veterinaria-et-zootechnica-sinica-cn-submission) | `gb-t-7714-2015-numeric` | [期刊官网投稿须知与论文模板](https://www.xmsyxb.com/CN/0366-6964/home.shtml) |
| [行政论坛 投稿论文](administrative-tribune-cn-submission) | `gb-t-7714-2015-numeric` | [《行政论坛》编辑部2026年重点选题方向及投稿要求](https://m.wanweixueshu.com/Html/topic/202601/130839.html) |
| [Advanced Materials 修订投稿稿](advanced-materials-revised-submission) | `elsevier-with-titles` | [Advanced Materials author guidelines: Manuscript Preparation](https://onlinelibrary.wiley.com/page/journal/15214095/homepage/author-guidelines) |
| [《现代纺织技术》投稿稿](advanced-textile-technology-cn-submission) | Zotero 中文样式 | [浙江理工大学编辑部新官网公告及现刊投稿入口](https://news.zstu.edu.cn/info/1019/44685.htm) |
| [《心理科学进展》综述投稿稿](advances-in-psychological-science-cn-review-submission) | Zotero 中文样式 | [《心理科学进展》编辑部现行投稿指南](https://journal.psych.ac.cn/xlkxjz/CN/column/column6.shtml) |
| [《水利水电科技进展》投稿稿](advances-in-science-and-technology-of-water-resources-cn-submission) | Zotero 中文样式 | [河海大学：《水利水电科技进展》投稿须知](https://jour.hhu.edu.cn/slsdkjjz/site/menu/20140806045314001) |
| [Advances in Science and Technology Research Journal 投稿稿](advances-in-science-and-technology-research-journal-en-submission) | `elsevier-vancouver` | [Advances in Science and Technology Research Journal: Instructions for Authors and manuscript template](https://www.astrj.com/Instructions-for-authors,58.html) |
| [高校毕业生就业协会规划课题申报活页](afse-annual-planning-project-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [高就协〔2026〕21号及附件3](https://www.chinaafse.cn/info/1023/2831.htm) |
| [AGRITROP 英文投稿稿件](agritrop-agricultural-sciences-en-submission) | `apa` | [Current English submissions and official English Word template](https://ejurnal.unmuhjember.ac.id/index.php/AGRITROP/about/submissions) |
| [AGU 期刊初投稿](agu-journal-initial-manuscript) | `american-geophysical-union` | [AGU official manuscript submission checklist and AGUTeX template](https://www.agu.org/publications/authors/journals/submission-checklists) |
| [AGU 期刊 Wiley 样式投稿稿](agu-wiley-like-manuscript) | `american-geophysical-union` | [AGU official Wiley-like manuscript template](https://www.overleaf.com/latex/templates/agu-wiley-like-template-september-2025/dbnmsvjrmbnj) |
| [美国航空航天学会会议论文投稿稿](aiaa-technical-conference-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/preparation-of-papers-for-aiaa-technical-conferences/rsssbwthkptn) |
| [美国航空航天学会期刊论文投稿稿](aiaa-technical-journal-submission) | `american-institute-of-aeronautics-and-astronautics` | [Official AIAA manuscript preparation template](https://www.overleaf.com/latex/templates/latex-template-for-the-preparation-of-papers-for-aiaa-technical-journals/mqqbqqvyhtwm) |
| [AIP REVTeX 单栏研究论文初投稿](aip-revtex-numerical-preprint) | `nature-no-et-al` | [AIP general author instructions and REVTeX 4.2 preprint](https://pubs.aip.org/pages/author-instructions/) |
| [AISTATS 2027 会议投稿稿](aistats-2027) | `apa` | [AISTATS 2027 official formatting and submission FAQ](https://virtual.aistats.org/Conferences/2027/SubmissionFAQ) |
| [《American Economic Review》投稿稿](aer-research-submission) | `chicago-author-date` | [AER Submission Guidelines and AEA Templates](https://www.aeaweb.org/journals/aer/submissions) |
| [美国微生物学会（ASM）系列期刊投稿稿](asm-journals-submission) | `american-society-for-microbiology` | [ASM official Writing Your Paper and shared LaTeX sample v5 (current 2026-12-23)](https://journals.asm.org/writing-your-paper) |
| [贝鲁特美国大学 URB 教师科研基金申请正文](aub-urb-faculty-research-grant) | `apa` | [AUB URB Faculty Research Grants Program 2027–28](https://www.aub.edu.lb/urb/Pages/ResearchFundingGuidelines.aspx) |
| [美国大学硕博学位论文](american-university-graduate-thesis) | `apa` | [American University Electronic Theses and Dissertations Style Guide and November 2023 Appendix A official samples](https://www.american.edu/provost/ogps/graduate-studies/etd/etd-style-guide.cfm) |
| [Amfiteatru Economic 投稿稿](amfiteatru-economic-en-submission) | `apa` | [Amfiteatru Economic Author Guidelines and template](https://amfiteatrueconomic.ro/GhidulAutorilor_EN.aspx) |
| [美国气象学会期刊投稿稿](ams-journals-submission) | `american-meteorological-society` | [American Meteorological Society official Formatting and Manuscript Components](https://www.ametsoc.org/ams/publications/author-information/formatting-and-manuscript-components/) |
| [Angewandte Chemie International Edition 研究论文](angewandte-chemie-research-submission) | `ieee` | [Angewandte Chemie International Edition Notice to Authors](https://onlinelibrary.wiley.com/page/journal/15213773/homepage/notice-to-authors) |
| [安徽省教育厅人文社会科学类科研创新团队项目申请书](anhui-higher-education-humanities-innovation-team-application) | `gb-t-7714-2025-numeric` | [合肥理工学院2026年12月通知附安徽省教育厅申请书附件1之创新团队项目](https://www.hfit.edu.cn/2026/1211/c724a4541/page.htm) |
| [安徽省教育政策研究专项设计论证活页](anhui-education-policy-research-special-anonymous-rationale) | `gb-t-7714-2025-numeric` | [安徽省教育厅教育政策研究专项申报通知附件2（安徽文达信息工程学院转发）](https://www.wenda.edu.cn/kj/m/display_728.html) |
| [安徽省教育信息技术研究课题设计论证活页](anhui-education-info-technology-anonymous-rationale) | `gb-t-7714-2025-numeric` | [淮北教育局2026年度安徽省教育信息技术研究课题申报公告正式附件4](https://hbjy.huaibei.gov.cn/xwzx/tzgg/58032177.html) |
| [安徽省“五大文化”研究专项课题论证活页](anhui-five-cultures-special-project-rationale) | `gb-t-7714-2015-numeric` | [安徽省社科规划办2026年度“五大文化”研究专项课题论证活页（安徽文达同次转发附件2）](https://www.wenda.edu.cn/upload/file/20260323/20260323145127_12513.doc) |
| [安徽建筑大学艺术学院课程实习报告](ahjzu-art-course-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽建筑大学艺术学院：01艺术学院实习报告模板](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [安徽建筑大学暑期社会实践总结与调研报告](ahjzu-undergraduate-summer-practice-report) | `gb-t-7714-2015-numeric` | [安徽建筑大学校团委2026暑期社会实践成果征集通知：成果类型第一项](https://www.ahjzu.edu.cn/2026/0710/c14675a272669/page.htm) |
| [安徽省基础研究重大项目选题论证正文](anhui-major-basic-research-topic-narrative) | `gb-t-7714-2025-numeric` | [安徽省科学技术厅2026年度基础研究重大项目选题建议原Word](https://www.bbc.edu.cn/_t554/2026/0920/c3139a129846/page.psp) |
| [安徽医科大学《行为理论与行为干预实践》硕士课程综述](ahmu-m2016198-graduate-course-review) | `gb-t-7714-2015-numeric` | [安徽医科大学研究生院2026—2027学年秋学期研究生期末考试通知，公共卫生学院M2016198](https://yjsxy.ahmu.edu.cn/2026/1105/c7778a206469/page.htm) |
| [安徽医科大学《牙周病的病因与综合防治》专硕课程综述](ahmu-z2016014-periodontology-course-review) | `gb-t-7714-2025-numeric` | [安徽医科大学2026—2027学年研究生期末考试通知：Z2016014](https://yjsxy.ahmu.edu.cn/2026/1105/c7778a206469/page.htm) |
| [安徽省自然科学基金报告正文](anhui-natural-science-fund-2026-report-narrative) | `gb-t-7714-2015-numeric` | [皖科基秘〔2026〕248号通知及安徽省自然科学基金四类2026版申报书](https://kyc.chzu.edu.cn/2026/0920/c15890a351611/page.htm) |
| [安徽师范大学法学院成教专升本毕业论文](ahnu-law-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学法学院成教专升本毕业论文格式规范](https://law.ahnu.edu.cn/info/1261/42856.htm) |
| [安徽师范大学博士学位论文](ahnu-doctor-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学博士学位论文撰写规范](https://gs.ahnu.edu.cn/info/1024/1678.htm) |
| [安徽师范大学硕士学位论文](ahnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽师范大学硕士学位论文撰写规范](https://gs.ahnu.edu.cn/info/1024/1683.htm) |
| [安徽工程大学硕士学位论文](ahpu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [安徽工程大学硕士学位论文撰写要求](https://grs.ahpu.edu.cn/_t44/2023/0518/c935a194549/page.psp) |
| [安徽省社会科学规划年度项目课题论证活页](anhui-social-sciences-annual-project-rationale) | `gb-t-7714-2025-numeric` | [蚌埠学院转安徽省哲学社会科学规划办公室2026年申报通知附件5第2件](https://web.bbc.edu.cn/2026/0826/c3139a129270/page.htm) |
| [安徽省社会科学规划后期资助项目课题论证活页](anhui-social-sciences-late-stage-project-rationale) | `gb-t-7714-2025-numeric` | [蚌埠学院转安徽省哲学社会科学规划办公室2026年申报通知附件5第6件](https://web.bbc.edu.cn/2026/0826/c3139a129270/page.htm) |
| [安徽省社会科学规划重大项目课题论证活页](anhui-social-sciences-major-project-rationale) | `gb-t-7714-2025-numeric` | [蚌埠学院转安徽省哲学社会科学规划办公室2026年申报通知附件5第4件](https://web.bbc.edu.cn/2026/0826/c3139a129270/page.htm) |
| [安徽大学研究生学位论文](ahu-graduate-thesis) | Zotero 中文样式 | [安徽大学图书馆学位论文提交及撰写规定](https://lib.ahu.edu.cn/engine2/general/more?t=52B1CA2BA6C753E7855DB35040178E4F2BAF06D4C2A13A94FF25274CC39EAF12B0D668635231E4EB50A88391EF6FCAF4) |
| [安徽省高校哲学社会科学重大应用课题研究项目申请书](anhui-university-philosophy-social-science-major-applied-research-application) | `gb-t-7714-2025-numeric` | [合肥工业大学2026重大应用课题申请书附件1](https://jjxy.hfut.edu.cn/2026/0908/c10405a323150/page.htm) |
| [安徽大学本科毕业论文（设计、创作）](ahu-undergraduate-thesis) | Zotero 中文样式 | [安徽大学本科毕业论文（设计、创作）撰写规范](https://dqxy.ahu.edu.cn/_upload/article/files/f7/0f/5d56dd1e468283cc49ba17c21876/90e3f3ea-1e0e-4b46-bef5-05104eab19ea.pdf#page=59) |
| [安康学院现代农业与生物科技学院本科毕业论文](aku-agrobio-undergraduate-thesis) | Zotero 中文样式 | [现代农业与生物科技学院本科毕业论文撰写技术规范（修订）](https://nsy.aku.edu.cn/__local/C/67/0B/09791172BE3A55A3E5008189DF6_D18C48A8_1009B9.pdf#page=67) |
| [安康学院文学与传媒学院本科毕业论文](aku-literature-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [安康学院文学与传媒学院本科毕业论文（设计）中期检查表](aku-literature-undergraduate-interim-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [安康学院文学与传媒学院本科生开题报告](aku-literature-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://zwx.aku.edu.cn/info/1037/8519.htm) |
| [安康学院医学院本科毕业论文（设计）开题答辩记录表](aku-medical-proposal-defense-record) | `gb-t-7714-2015-numeric` | [安康学院医学院2027届本科毕业论文（设计）开题答辩通知附件三](https://yxy.aku.edu.cn/info/1040/5202.htm) |
| [安康学院医学院本科毕业论文（设计）题目变更申请表](aku-medicine-undergraduate-thesis-title-change) | `gb-t-7714-2015-numeric` | [安康学院医学院2027届本科毕业论文（设计）开题答辩通知附件二](https://yxy.aku.edu.cn/info/1040/5202.htm) |
| [《Annals of Statistics》投稿稿](annals-of-statistics-imsart-submission) | `ieee` | [IMS Annals of Statistics manuscript preparation and official imsart sample](https://imstat.org/journals-and-publications/annals-of-statistics/annals-of-statistics-manuscript-preparation/) |
| [Annals of Tropical Research 投稿](annals-of-tropical-research-en-submission) | `apa` | [Annals of Tropical Research current Instructions to Authors, Word template and detailed guide (2026)](https://atr.vsu.edu.ph/index.php/ATR/instruction-to-authors) |
| [Annual Review of Astronomy and Astrophysics 投稿稿](annual-review-of-astronomy-and-astrophysics-submission) | `annual-review-of-astronomy-and-astrophysics` | [Annual Reviews Author Handbook (harvard, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-harvard.pdf) |
| [Annual Review of Condensed Matter Physics 投稿稿](annual-review-of-condensed-matter-physics-submission) | `annual-reviews-without-titles` | [Annual Reviews Author Handbook (numbered, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-numbered.pdf) |
| [Annual Review of Linguistics 投稿稿](annual-review-of-linguistics-submission) | `annual-review-of-linguistics` | [Annual Reviews Author Handbook (linguistics, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-linguistics.pdf) |
| [Annual Review of Medicine 投稿稿](annual-review-of-medicine-submission) | `annual-review-of-medicine` | [Annual Reviews Author Handbook (numbered, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-numbered.pdf) |
| [Annual Review of Nuclear and Particle Science 投稿稿](annual-review-of-nuclear-and-particle-science-submission) | `annual-review-of-nuclear-and-particle-science` | [Annual Reviews Author Handbook (numbered, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-numbered.pdf) |
| [Annual Reviews 按姓氏排序数字引文投稿稿](annual-reviews-alphabetical-submission) | `annual-reviews-alphabetical` | [Annual Reviews Author Handbook (numbered, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-numbered.pdf) |
| [Annual Reviews 作者年份引文投稿稿](annual-reviews-harvard-submission) | `annual-reviews-author-date` | [Annual Reviews Author Handbook (harvard, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-harvard.pdf) |
| [Annual Reviews 按引用顺序数字引文投稿稿](annual-reviews-appearance-submission) | `annual-reviews` | [Annual Reviews Author Handbook (numbered, February 2020; current resource center verified 2026-12-23)](https://www.annualreviews.org/pb-assets/authors%20assets/authorhandbook-numbered.pdf) |
| [法国ANR协作研究项目英文预申请](anr-aapg-prc-preproposal-en) | `elsevier-harvard` | [ANR 2027 Generic Call and official English pre-proposal form](https://anr.fr/en/call-for-proposals-details/call/aapg-2027-generic-call-for-proposals/) |
| [澳大利亚国立大学人文与社会科学学院学位论文](anu-cass-coursework-thesis) | `apa` | [ANU CASS Masters (Advanced) & Honours Guide 2026, sections 8–9](https://cass.anu.edu.au/files/docs/honours-and-masters-guide-2026.pdf) |
| [安阳学院继续教育文科本科毕业论文（设计）](ayxy-ce-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [安阳学院2027届高等学历继续教育本科论文通知附件2（文科规范、Word）](https://www.ayxy.edu.cn/jxjyxy/contents/6274/713.html) |
| [安阳学院继续教育理科本科毕业论文（设计）](ayxy-ce-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [安阳学院2027届高等学历继续教育本科论文通知附件2（理科规范、Word）](https://www.ayxy.edu.cn/jxjyxy/contents/6274/713.html) |
| [安阳学院继续教育本科毕业论文（设计）开题报告](ayxy-ce-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [安阳学院继续教育学院2027届本科毕业论文（设计）工作通知·附件2开题报告](https://www.ayxy.edu.cn/jxjyxy/contents/6274/713.html) |
| [安阳学院继续教育本科毕业论文指导记录表](ayxy-ce-2027-undergraduate-adviser-record) | `gb-t-7714-2015-numeric` | [安阳学院继续教育学院2027届毕业论文（设计）材料模板（指导教师指导记录表）](https://www.ayxy.edu.cn/jxjyxy/contents/6274/713.html) |
| [APA 第 7 版投稿稿](apa-7-professional) | `apa` | [APA Style: Professional Paper Format](https://apastyle.apa.org/style-grammar-guidelines/paper-format) |
| [阿巴拉契亚州立大学硕博学位论文](appalachian-state-graduate-thesis) | `apa` | [Appalachian State Graduate Thesis and Dissertation Handbook, 2026–27](https://docs.google.com/document/d/1rZSY-as89rAr4gMjLLwWwNuyP6_kzfoB/edit) |
| [美国儿科项目主任协会专项基金完整申请书](appd-special-projects-full-proposal-2027) | `apa` | [APPD Request for Special Project Proposals 2027, full proposal guidelines](https://www.appd.org/wp-content/uploads/2026/02/APPD_RFP_for_Special_Projects2027.pdf) |
| [《语言文字应用》中文投稿稿](applied-linguistics-cn-submission) | `gb-t-7714-2015-numeric` | [《语言文字应用》编辑部投稿须知](https://yyyy.cbpt.cnki.net/EditorIN/PromptPageInfo.aspx?c=1&t=v) |
| [《Applied Mathematics and Mechanics (English Edition)》投稿稿](applied-mathematics-mechanics-english-submission) | `elsevier-with-titles` | [Applied Mathematics and Mechanics (English Edition) — Instruction for Authors](https://www.amm.shu.edu.cn/EN/column/column99.shtml) |
| [《高校应用数学学报 A 辑》投稿稿](amjcu-series-a-cn-submission) | Zotero 中文样式 | [浙江大学期刊平台《高校应用数学学报》LaTeX 模板](https://www.zjujournals.com/amjcua/CN/1000-4424/home.shtml) |
| [Applied Ontology 论文投稿稿](sage-applied-ontology-royal-submission) | `apa` | [Sage Applied Ontology Submission Guidelines: single-column Royal](https://journals.sagepub.com/author-instructions/APO) |
| [Applied Science and Engineering Progress](applied-science-and-engineering-progress-kmutnb-en-submission) | `ieee` | [Applied Science and Engineering Progress current Word template and author guidelines](https://ojs.kmutnb.ac.th/index.php/ijst/pages/view/Submissions) |
| [APS Physical Review Accelerators and Beams 单栏预印稿](aps-prab-preprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [APS Physical Review Accelerators and Beams 双栏近刊稿](aps-prab-reprint) | `american-physical-society-et-al` | [APS Physical Review Accelerators and Beams author instructions and REVTeX 4.2f class](https://journals.aps.org/prab/authors) |
| [AQUACOASTMARINE 英文投稿模板](aquacoastmarine-aquatic-and-fisheries-sciences-en-submission) | `apa` | [AQUACOASTMARINE Author Guidelines and Manuscript Template](https://talenta.usu.ac.id/aquacoastmarine/authorguidelines) |
| [考古与文物投稿](archaeology-and-cultural-relics-cn-submission) | `chinese-gb7714-2005-numeric` | [《考古与文物》官方投稿须知、2023年第6期修订重要启事及2026年第2/5期原刊转载](https://kgyw.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [考古 投稿论文](archaeology-cn-submission) | Zotero 中文样式 | [《考古》编辑部2019年投稿须知、2026年现行平台及刊文、2024年第10期原刊](https://skkg.publish.founderss.cn/cn) |
| [《档案管理》投稿稿](archives-management-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [河南省档案馆《档案管理》投稿指南与2026年原刊](https://www.hada.gov.cn/dagltgzn/) |
| [Archives of Acoustics](archives-of-acoustics-pan-en-submission) | `elsevier-harvard` | [Polish Academy of Sciences Archives of Acoustics author guidelines and manuscript template](https://acoustics.ippt.pan.pl/index.php/aa/author-guidelines) |
| [Archives of Mining Sciences 投稿稿](archives-of-mining-sciences-en-submission) | `elsevier-with-titles` | [Archives of Mining Sciences — Author Guidelines](https://wydawnictwo.pan.pl/index.php/ams/about/submissions) |
| [Archives of Transport 投稿稿](archives-of-transport-warsaw-en-submission) | `apa` | [Archives of Transport: Guidelines for Authors](https://www.archivesoftransport.com/index.php/aot/authorguidelines) |
| [档案学通讯 投稿论文](archives-science-bulletin-cn-submission) | `gb-t-7714-2015-note` | [《档案学通讯》来稿须知（2026现行）；中国科学院档案馆转载2024年第4期原刊](https://acas.ac.cn/xsyj/xscg/202408/P020240829389668507342.pdf) |
| [档案学研究 投稿论文](archives-science-study-cn-submission) | `gb-t-7714-2015-numeric` | [《档案学研究》现行投稿须知及2025年第6期刊文](https://daxyj.idangan.cn) |
| [亚利桑那州立大学硕博学位论文](arizona-state-university-graduate-thesis) | `apa` | [ASU Graduate College Format Manual, February 2022 (current public guide)](https://graduate.asu.edu/current-students/completing-your-degree/formatting-your-thesis-or-dissertation/asu-graduate-college) |
| [艺术设计研究（中英文） 投稿论文](art-and-design-research-cn-submission) | Zotero 中文样式 | [《艺术设计研究（中英文）》2021年5月起投稿须知及2026年4月17日AI声明](https://yssjyj.bift.edu.cn/#/FixedBody?ItemId=30) |
| [美术 投稿论文](art-magazine-cn-submission) | Zotero 中文样式 | [中国美术家协会《美术》杂志来稿须知（2022发布，2026公告复核）](https://www.caanet.org.cn/newsdetail.mx?id=8625) |
| [《音乐艺术》（上海音乐学院学报）投稿稿](art-of-music-cn-submission) | Zotero 中文样式 | [《音乐艺术》2026年版著录规范（转载）与上海音乐学院官方刊物信息](https://www.yeyulingfeng.com/a/1459522.html) |
| [美术研究 投稿论文](art-research-cn-submission) | Zotero 中文样式 | [中央美术学院《美术研究》常设专栏征稿启事（2016年第2期、2026投稿信息）；2026年第1期实际刊文](https://rwxy.hznu.edu.cn/c/2026-01-19/3172592.shtml) |
| [arXiv 单栏预印本](arxiv-single-column-preprint) | `apa` | [arXiv Submission Guidelines and Submit a PDF (verified 2026-12-23); author-submitted preprint arXiv:2608.17481](https://info.arxiv.org/help/submit_pdf.html) |
| [美国土木工程师学会期刊投稿稿](asce-journals-submission) | `american-society-of-civil-engineers` | [ASCE Official Overleaf Journal Submission Template](https://www.overleaf.com/latex/templates/template-for-preparing-your-submission-to-the-american-society-of-civil-engineers-asce/pbwcqsvndpty) |
| [ASEAN Journal of Education 英文研究论文投稿稿](asean-journal-of-education-en-research-submission) | `apa` | [AJE Author Guidelines and Research Article template](https://so01.tci-thaijo.org/index.php/AJE/guideline) |
| [《ASEAN Journal of Open and Distance Learning》投稿稿](ajodl-en-submission) | `apa` | [AJODL — Article Template 2026 v4](https://ajodl.oum.edu.my/wp-content/uploads/2026/06/Article_Template_2026_v4.doc) |
| [《亚太经济》投稿稿](asia-pacific-economic-review-cn-submission) | `gb-t-7714-2025-numeric` | [《亚太经济》投稿须知](https://ytjj.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [Asian Journal of Business Research 英文来稿](asian-journal-of-business-research-en-submission) | `harvard-cite-them-right` | [AJBR Submission Guideline and manuscript templates](https://ajbr.co.nz/submissionguideline) |
| [《亚洲专业与商业研究》英文投稿稿](asian-journal-of-professional-and-business-studies-en-submission) | `apa` | [AJPBS Authors Guidelines and official manuscript template](https://journal.uptm.edu.my/index.php/ajpbs/instructions-to-authors) |
| [《Asian Journal of University Education》投稿论文](ajue-en-submission) | `apa` | [AJUE — Guideline for Authors and 2026 submission template](https://ajue.uitm.edu.my/guideline-for-writers/) |
| [美国机械工程师学会期刊投稿稿](asme-journals-submission) | `american-society-of-mechanical-engineers` | [ASME Journal Resources & Templates: official Word manuscript template](https://www.asme.org/publications-submissions/journals/information-for-authors) |
| [《Atmospheric and Oceanic Science Letters》投稿稿](atmospheric-and-oceanic-science-letters-en-submission) | `elsevier-harvard` | [Atmospheric and Oceanic Science Letters — Guide for Authors and Word submission template](https://www.keaipublishing.com/en/journals/atmospheric-and-oceanic-science-letters/guide-for-authors/) |
| [原子能科学技术投稿论文](atomic-energy-science-and-technology-cn-submission) | Zotero 中文样式 | [《原子能科学技术》现行论文模版](https://yznkxjs.xml-journal.net/lunwnemoban) |
| [奥本大学硕士及博士学位论文](auburn-graduate-thesis) | `apa` | [Auburn Graduate School Electronic Thesis and Dissertation Guide and October 2026 Word Template](https://graduate.auburn.edu/current-students/academic-resources/etd.php) |
| [审计研究 投稿论文](auditing-research-cn-submission) | `gb-t-7714-2015-author-date` | [《审计研究》2026年投稿须知（第6期）；中国审计学会2026年第6期目录摘要样式](https://sjyz.cbpt.cnki.net/portal/journal/portal/client/paper/313659587109d9a92cf4edfd378839eb) |
| [《Australasian Journal of Educational Technology》投稿稿](australasian-journal-of-educational-technology-en-submission) | `apa` | [AJET Submission Requirements and official Word template](https://ajet.org.au/index.php/AJET/about/submissions) |
| [澳大利亚国立大学研究型学位论文](anu-hdr-thesis) | `apa` | [ANU HDR Submission and Examination Procedure, 5 August 2026](https://policies.anu.edu.au/ppl/document/ANUP_012815) |
| [Automatica 投稿稿](automatica-autart-submission) | `elsevier-with-titles` | [Automatica Guide for Authors (autart initial manuscript format)](https://www.sciencedirect.com/journal/automatica/publish/guide-for-authors) |
| [汽车工程投稿稿](automotive-engineering-cn-submission) | Zotero 中文样式 | [中国汽车工程学会《汽车工程》投稿流程及指南](https://img.sae-china.org/cms/file/20200107/202001070918.pdf) |
| [Babel 英文投稿稿](babel-international-journal-of-translation-en-submission) | `chicago-author-date` | [Babel – Guidelines for Authors](https://www.benjamins.com/catalog/babel/guidelines) |
| [内蒙古科技大学包头医学院本科生学士学位论文](btmc-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [包头医学院本科毕业生学士学位论文格式要求（2026-05-14）](https://www.btmc.edu.cn/jwc/info/1028/3339.htm) |
| [包头师范学院文学院本科毕业论文](bttc-literature-undergraduate-thesis) | `gb-t-7714-2015-note` | [包头师范学院文学院毕业论文规范说明与参考格式](https://wxy.bttc.edu.cn/__local/2/FA/01/98DA5C0B3152C150937766F0CE1_A5FFB9EF_5C998.pdf?e=.pdf) |
| [《基础教育》投稿稿](basic-education-ecnu-cn-submission) | Zotero 中文样式 | [华东师范大学《基础教育》编辑部：投稿须知](https://jss.ecnu.edu.cn/journalx_jcjy/basicinfo/viewHtmlFile.action?id=8) |
| [北京航空航天大学学术博士学位论文](buaa-doctor-academic) | `china-national-standard-gb-t-7714-2015-numeric` | [北京航空航天大学研究生学位论文撰写规范（二〇二五年九月）](https://graduate.buaa.edu.cn/__local/F/07/7D/C071175E3C3B55A01B9BE5961A6_8C8696D1_83B89.pdf) |
| [北京外国语大学研究生学位论文](bfsu-graduate-thesis) | `apa` | [北京外国语大学研究生学位论文与书写格式的基本要求](https://graduate.bfsu.edu.cn/info/1060/1313.htm) |
| [北京外国语大学普通本科毕业论文](bfsu-undergraduate-thesis) | `apa` | [北京外国语大学本科毕业论文（设计）工作规定](https://europe.bfsu.edu.cn/__local/F/F2/8A/3C03A1014CFADCB7D841A0B8A28_16A37BAC_9D263.pdf#page=9) |
| [北京林业大学研究生学位论文](bjfu-graduate-thesis) | Zotero 中文样式 | [北京林业大学研究生学位论文写作指南](https://graduate.bjfu.edu.cn/xwgl/xwlw/349457.html) |
| [北京林业大学理工农类本科毕业论文（设计）](bjfu-undergraduate-stem) | Zotero 中文样式 | [北京林业大学本科毕业论文（设计）撰写与印制规范](https://jwc.bjfu.edu.cn/xzzq/1efb89022b094b7a84c354b75e48b510.html) |
| [北京高校大学生就业创业课题研究报告](beijing-college-employment-entrepreneurship-research-report-2026) | `gb-t-7714-2015-numeric` | [2026年北京高校大学生就业创业研究课题通知：五、成果要求](https://jy.bsu.edu.cn/front/showContent.jspa?channelId=695&contentId=104724) |
| [北京信息科技大学本科毕业设计（论文）终稿](bistu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [北京信息科技大学教务处毕业设计（论文）工作手册第19节](https://jxgl.bistu.edu.cn/docs/2024-12/484d54d143d74840b3385e13cc306591.pdf#page=44) |
| [北京信息科技大学本科毕业设计（论文）开题报告](bistu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://jxgl.bistu.edu.cn/docs/2024-08/16003d5b36604c2584c481d87219b57b.pdf#page=42) |
| [北京印刷学院硕士学位论文](bigc-masters-thesis) | `gb-t-7714-2015-numeric` | [北京印刷学院2026年9月学位论文撰写规范及官方Word](https://gs.bigc.edu.cn/xzzx/yjsxwxzzl/09a13947a7c749a3acd9b9c0186215ac.htm) |
| [北京石油化工学院优秀本科毕业设计（论文）简介](bipt-undergraduate-excellent-thesis-introduction) | `gb-t-7714-2015-numeric` | [北京石油化工学院教务处优秀本科毕业设计（论文）评选通知附件3](https://www.bipt.edu.cn/pub/jwc/tzgg/80ce14f9a8bd41b980fb19857c9f2649.htm) |
| [北京石油化工学院本科毕业设计（论文）开题报告](bipt-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [北京石油化工学院教务处：开题报告格式及标注](https://www.bipt.edu.cn/publish/jwc/bgxz/jxyx/bysjlw/e7ff4d8fd6414270a70aa05566db0b2a.htm) |
| [北京理工大学研究生学位论文](bit-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [北京理工大学研究生院：研函〔2026〕024 号撰写规范](https://grd.bit.edu.cn/xwgz/xwgz2/wjxz_xwgz/b117825.htm) |
| [北京理工大学本科英文论文（全英文封面）](bit-undergraduate-english-cover) | `china-national-standard-gb-t-7714-2015-numeric` | [北京理工大学教务部2026届通知及附件3](https://jwb.bit.edu.cn/xs/xjgl_22/tzgg__22/c137bfc694414c9baa8407beabd88f9e.htm) |
| [北京理工大学本科毕业设计（论文）](bit-undergraduate-central-zh) | `china-national-standard-gb-t-7714-2015-numeric` | [北京理工大学教务部2026届通知及附件3](https://jwb.bit.edu.cn/xs/xjgl_22/tzgg__22/c137bfc694414c9baa8407beabd88f9e.htm) |
| [北京交通大学继续教育专科毕业实习与调研报告](bjtu-continuing-associate-practice-survey) | `gb-t-7714-2015-numeric` | [2026–2027学年首学期正式资料包附件1、2及院发〔2019〕34号](https://jxjy.bjtu.edu.cn/cms/bysxzn/128066.htm) |
| [北京交通大学硕士与博士学位论文](bjtu-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京交通大学研究生学位论文写作规范](https://gs.bjtu.edu.cn/glwj/xw/35aeeacb625243cd8297e13b332e32dc.htm) |
| [北京交通大学“交通强国”专题实践调研报告](bjtu-undergraduate-ideological-course-practice-report) | `gb-t-7714-2015-numeric` | [2026年思想政治理论课实践教学安排附件3：文字报告形式要求](https://mkszyxy.bjtu.edu.cn/docs/2026-06/b9bfcf60a35b49ce86eba388ed94c8d3.docx) |
| [北京交通大学本科毕业设计（论文）](bjtu-undergraduate-2027) | `gb-t-7714-2015-numeric` | [北京交通大学本科毕业设计（论文）规范与质量抽检办法](https://civil.bjtu.edu.cn/media/attachments/2026/11/20261102165521_58.pdf) |
| [北京师范大学网络教育高起专毕业报告](bnu-network-associate-graduation-report) | `gb-t-7714-2015-numeric` | [2026年7月通知附件2 高起专毕业报告格式要求与范例](https://web.bnude.cn/news/202671/n09681354.shtml) |
| [北京师范大学研究生学位论文](bnu-graduate-thesis) | Zotero 中文样式 | [北京师范大学研究生学位论文编写规则（2026版）](https://ss.graduate.bnu.edu.cn/core/ucontent/FmFile/r_xw_dbcl?attname=wj&attvalue=%2F2026%2F20260128-144540-261928-811f1b.pdf&name=1.+%E5%8C%97%E4%BA%AC%E5%B8%88%E8%8C%83%E5%A4%A7%E5%AD%A6%E7%A0%94%E7%A9%B6%E7%94%9F%E5%AD%A6%E4%BD%8D%E8%AE%BA%E6%96%87%E7%BC%96%E5%86%99%E8%A7%84%E5%88%99%EF%BC%882026%E7%89%88%EF%BC%89) |
| [北京师范大学政府管理学院MPA学位论文开题报告](bnu-mpa-thesis-proposal) | `gb-t-7714-2015-numeric` | [北京师范大学政府管理学院MPA教育中心2026年秋季学期学位论文开题安排](https://mpa.bnu.edu.cn/xwsd/tzgg/0b6213dd1bec4f76bfde4981a07176ea.htm) |
| [北京师范大学暑期社会实践指导记录表](bnu-summer-social-practice-guidance-record) | `gb-t-7714-2015-numeric` | [北京师范大学2026年学生暑期社会实践结项通知（附件3）](https://youth.bnu.edu.cn/tzgg/7587e9b407754ad2bd90bd5c1040c407.html) |
| [北京师范大学学生暑期社会实践调研报告](bnu-summer-social-practice-survey-report) | `gb-t-7714-2015-numeric` | [北京师范大学2026年学生暑期社会实践结项评审通知附件1](https://youth.bnu.edu.cn/tzgg/7587e9b407754ad2bd90bd5c1040c407.html) |
| [北京师范大学本科毕业论文](bnu-regular-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [校方本科毕业论文规范及样式](https://jwb.bnu.edu.cn/pygc/sjjx/bksbylw/ea468d00512f4cd4ac2eb7b8dca5fbe3.htm) |
| [北京师范大学本科毕业论文（设计）答辩记录表](bnu-undergraduate-thesis-defense-record) | `gb-t-7714-2015-numeric` | [北京师范大学2027届本科毕业论文工作通知附件1，手册印刷第29页](https://jwb.bnu.edu.cn/pygc/sjjx/bksbylw/ea468d00512f4cd4ac2eb7b8dca5fbe3.htm) |
| [北京师范大学本科毕业论文（设计）开题报告](bnu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校本科毕业论文手册原样](https://bs.bnu.edu.cn/docs/2026-02/a496abe1cede47ca8f6c387caa58c325.pdf#page=30) |
| [北京市社会科学基金决策咨询项目论证活页](beijing-social-science-fund-decision-consulting-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026北京市社会科学基金项目申报公告附件3](https://www.bjsk.org.cn/detail-1397-1482-16207.html) |
| [北京市社会科学基金规划项目论证活页](beijing-social-science-fund-planning-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026年北京市社会科学基金规划项目申报公告附件2](https://www.bjsk.org.cn/detail-1397-1482-16207.html) |
| [北京市社会科学基金理论研究专项课题论证活页](beijing-social-science-theory-special-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026北京市社会科学基金理论研究专项课题线下样表](https://www.bjsk.org.cn/detail-1397-1482-16383.html) |
| [北京工商大学继续教育本科毕业论文](btbu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [北京工商大学继续教育本科毕业论文官方模板与撰写规范](https://cj.btbu.edu.cn/tzggn/tzgg/066d29c682f842ee8718e45e9635a093.htm) |
| [北京工商大学继续教育本科毕业论文大纲](btbu-continuing-undergraduate-outline) | `china-national-standard-gb-t-7714-2015-numeric` | [北京工商大学继续教育本科毕业论文大纲官方模板与撰写规范](https://cj.btbu.edu.cn/tzggn/tzgg/066d29c682f842ee8718e45e9635a093.htm) |
| [北京工商大学硕士学位论文](btbu-masters-thesis-2026) | `gb-t-7714-2015-numeric` | [北京工商大学研究生院2026版硕士研究生论文模板（附件4）](https://yjs.btbu.edu.cn/xwgz/tzgg2/19eb508171544ab889a5ed4315c08cdc.htm) |
| [北京高等教育“本科教学改革创新项目”结题报告书](beijing-undergraduate-teaching-reform-innovation-final-report) | `gb-t-7714-2025-numeric` | [中国地质大学（北京）教务处2026年北京高等教育本科教学改革创新项目结题验收通知附件4](https://jwc.cugb.edu.cn/c/2026-04-15/847810.shtml) |
| [北京化工大学英语专业本科毕业论文](buct-english-undergraduate-thesis) | `harvard-cite-them-right` | [北京化工大学英语专业毕业论文有关规定](https://xxgk.buct.edu.cn/_upload/article/files/f1/8c/4d9f666547b3933b6576d9998496/89705d34-feec-490c-8385-9631945efe2a.pdf#page=30) |
| [北京化工大学硕士与博士学位论文](buct-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京化工大学研究生学位论文撰写规范](https://graduate.buct.edu.cn/_upload/article/files/84/75/dd7d50904149b49a54fa8f78b10b/34a3154b-6aed-453d-ae6d-f0ff5fc20e29.pdf) |
| [北京化工大学专业学位研究生专业实践总结报告](buct-professional-graduate-practice-report) | `gb-t-7714-2015-numeric` | [北京化工大学研究生院2026年专业实践答辩工作通知附件1、3](https://graduate.buct.edu.cn/2026/0701/c1397a221042/page.htm) |
| [北京化工大学本科毕业设计（论文）](buct-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [本科生毕业设计（论文）撰写规范](https://jiaowuchu.buct.edu.cn/2018/1009/c515a22046/page.htm) |
| [北京中医药大学哲学社会科学类学位论文](bucm-humanities-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=23) |
| [北京中医药大学自然科学类学位论文](bucm-natural-sciences-academic-thesis) | Zotero 中文样式 | [北京中医药大学学位授予工作实施细则（京中校发〔2025〕56号）](https://tizhi.bucm.edu.cn/docs/2026-09/13131c5c313b4c1c8a3910167d1a2de6.pdf#page=12) |
| [北京邮电大学理工科硕博学位论文](bupt-stem-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京邮电大学研究生学位论文写作与制作规范及理工科 Word 样张](https://github.com/ForestsKing/BUPT-Thesis-Template/tree/c7df05803a1d808af49265e1be691640fee202e9/materials) |
| [北京邮电大学普通本科毕业设计（论文）](bupt-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京邮电大学本科毕业设计（论文）指导手册](https://jwc.bupt.edu.cn/bkbysjlwzdsc.pdf#page=10) |
| [北京工业大学研究生学位论文](bjut-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京工业大学研究生学位论文撰写规范](https://graduate.bjut.edu.cn/beijinggongyedaxueyanjiushengxueweilunwenzhuanxieguifan2023.pdf) |
| [北京农业职业学院高职毕业论文](bvca-vocational-graduation-thesis) | `gb-t-7714-2015-numeric` | [北京农业职业学院毕业论文工作通知附件十（第44–47页）](https://www.bvca.edu.cn/__local/3/67/FE/2BE55E0738883AAAF6A15F3032D_A23DAB57_BA662.pdf#page=44) |
| [宾厄姆顿大学硕博学位论文](binghamton-graduate-thesis) | `chicago-author-date` | [Binghamton University Graduate School: thesis and dissertation requirements](https://www.binghamton.edu/grad-school/academic-support/submit-thesis-dissertation.html) |
| [滨州市社会科学规划课题申请书](binzhou-social-science-planning-annual-project-application) | `gb-t-7714-2025-numeric` | [2027年度滨州市社会科学规划课题申报通知附件1、2](https://tkxy.sdmpu.edu.cn/2026/1027/c4388a149274/page.htm) |
| [生物学教学投稿](biology-teaching-cn-submission) | `gb-t-7714-2015-numeric` | [《生物学教学》杂志2026年征稿简则](https://swxjx.ecnu.edu.cn/CN/column/column3.shtml) |
| [bioRxiv / medRxiv 通用预印本](biorxiv-medrxiv-preprint) | `vancouver` | [bioRxiv and medRxiv author PDF guidance (2022), current submission guidance and representative 2026 author PDFs](https://connect.biorxiv.org/news/2022/02/25/full_text_print) |
| [北京信息科技大学高教研究课题设计论证活页](bistu-higher-education-research-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [北京信息科技大学2025年度高教研究课题最新公开通知·附件3](https://gaojiao.bistu.edu.cn/tzgg/e36786e8e6824a66b11cc9c64eae7eba.htm) |
| [北京工业大学重点实验室面上基金科研正文](bjut-disaster-resilience-open-lab-narrative) | `gb-t-7714-2025-numeric` | [北京工业大学2027重点实验室开放课题官方附件2](https://cace.bjut.edu.cn/info/1233/4582.htm) |
| [《爆破》投稿稿](blasting-cn-submission) | Zotero 中文样式 | [《爆破》官方投稿须知与2026年第2期版式](https://bopo.cbpt.cnki.net/EditorDN/PromptPageInfo.aspx?c=1&t=v) |
| [BMVC 2026 会议论文](bmvc-2026) | `hand` | [BMVC 2026 Author Guidelines and Author Kit](https://bmvc2026.bmva.org/authors/author-guidelines/) |
| [北京师范大学水科学研究院学术学位论文](bnu-water-academic) | Zotero 中文样式 | [水科学研究院现行论文格式要求](https://cws.bnu.edu.cn/xwzx/cyxz/jxpy/9a0578c36fc74d3bb4e7a7dee1246743.htm) |
| [北京师范大学教育学部学生科研基金项目结项报告](bnu-education-student-research-fund-final) | `gb-t-7714-2025-numeric` | [北京师范大学教育学部2026年12月结项通知附件1](https://fe.bnu.edu.cn/jyjx/tzgg1/b4faafdf86bb4babbe7c2ad8fa5d74a2.htm) |
| [北京师范大学共青团研究课题成果报告](bnu-youth-research-project-results-report) | `gb-t-7714-2025-numeric` | [北京师范大学校团委成果报送通知附件1](https://youth.bnu.edu.cn/tzgg/543d5c97ccbd4d43a757d8f0ecd0a44f.html) |
| [博伊西州立大学硕博学位论文](boise-state-graduate-thesis) | `apa` | [Boise State Graduate College Thesis and Dissertation Template & Formatting](https://www.boisestate.edu/graduatecollege-success/thesis-and-dissertation/template-and-formatting/) |
| [北京化工大学有机无机复合材料全国重点实验室开放基金科研正文](buct-organic-inorganic-composites-open-fund-narrative) | `gb-t-7714-2015-numeric` | [北京化工大学2027开放科研基金原通知附件](https://oic.buct.edu.cn/2026/1020/c9965a223554/page.htm) |
| [《佛学研究》投稿稿](buddhist-studies-cn-submission) | Zotero 中文样式 | [《佛学研究》2026年第1期正式目录及2025年第2期原刊版式](https://www.ncpssd.org/journal/details?gch=87498X&langType=1&nav=1) |
| [《建筑结构》中文投稿稿](building-structure-cn-submission) | `gb-t-7714-2015-numeric` | [《建筑结构》编辑部投稿须知·五、稿件撰写基本要求](https://jcjg.build.com.cn/EditorDN/PromptPageInfo.aspx?c=1&t=v) |
| [《Built Environment Journal》英文投稿稿](built-environment-journal-en-submission) | `apa` | [UiTM Built Environment Journal – current author guidelines and two submission templates](https://journal.uitm.edu.my/index.php/BEJ/guidelines) |
| [地质科技通报](bulletin-of-geological-science-and-technology-cn-submission) | `gb-t-7714-2015-numeric` | [《地质科技通报》投稿论文要求及现行 Word 模板](https://dzkjtb.cug.edu.cn/news/zuozhezhongxin/8cb5195d-9564-4afd-bdd5-eeafb426562e.htm) |
| [《测绘通报》投稿稿](bulletin-of-surveying-and-mapping-cn-submission) | `gb-t-7714-2015-numeric` | [中国测绘学会：《测绘通报》论文格式模板（附件）](https://www.csgpc.org/detail/26912.html) |
| [《硅酸盐通报》投稿稿](bulletin-chinese-ceramic-society-cn-submission) | Zotero 中文样式 | [《硅酸盐通报》投稿须知（官网现行）](https://gsyt.cbpt.cnki.net/EditorDN/PromptPageInfo.aspx?c=1&t=v) |
| [《Bulletin of the Polish Academy of Sciences: Technical Sciences》投稿稿](bpa-technical-sciences-word-en-submission) | `ieee` | [BPASTS — Author Guidelines and Word Manuscript Template](https://wydawnictwo.pan.pl/index.php/bpasts/about/submissions) |
| [北京邮电大学实验报告](bupt-simple-lab-report) | `gb-t-7714-2015-numeric` | [清单指定的学生维护版式 simple-bupt-report](https://typst.app/universe/package/simple-bupt-report/) |
| [《经济管理》投稿稿](business-management-review-cn-double-blind-submission) | Zotero 中文样式 | [《经济管理》编辑部投稿指南及体例规范](https://jjgl.ajcass.com/Admin/UploadFile/SiteContent/FJList/201605310004/2022/4/20220307092807WU_FILE_0.pdf) |
| [《智能系统学报》投稿稿](transactions-intelligent-systems-cn-submission) | Zotero 中文样式 | [《智能系统学报》官方论文模板与版式说明](https://tis.hrbeu.edu.cn/docs/lwmb/default.aspx) |
| [加州州立理工大学圣路易斯奥比斯波分校硕士论文](cal-poly-slo-masters-thesis) | `apa` | [Cal Poly Master’s Thesis Formatting Guidelines, effective Fall 2026](https://cms.grad.calpoly.edu/wp-content/uploads/2026/11/Masters-Thesis-Formatting-Guidelines-Effective-Fall-2026.pdf) |
| [Cambridge Education Research e-Journal 投稿论文](cambridge-education-research-e-journal-en-submission) | `apa` | [CERJ volume 13 official submission template](https://cerj.educ.cam.ac.uk/submissions/) |
| [加拿大营养学研究基金会科研项目完整申请书](cfdr-full-research-grant-proposal-2027) | `canadian-journal-of-dietetic-practice-and-research` | [2026–2027 CFDR Research Proposal Guidelines](https://cfdr.ca/wp-content/uploads/2026/09/2026-2027-CFDR-ResearchProposalGuidelines-Final.pdf) |
| [加拿大女性健康基金会科研基金申请正文](cfwh-research-grant-proposal) | `apa` | [CFWH 2026–2027 General Research Grant and Kitty Carr Grant — Research Proposal Guidelines](https://cfwh.org/grants-and-awards/) |
| [首都医科大学硕士与博士学位论文](ccmu-graduate-thesis) | Zotero 中文样式 | [首都医科大学学位论文撰写与印制要求](https://yjsh.ccmu.edu.cn/xwgz/lwdb/65d371968cab4a54ad9a1531f3538700.htm) |
| [首都师范大学硕士与博士学位论文](cnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学研究生院学位论文要求与论文样例](https://grad.cnu.edu.cn/xw1/xwlw/boda_1612925085_1112.htm) |
| [首都师范大学本科生毕业论文（设计）](cnu-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [首都师范大学普通本科毕业论文格式规范](https://jwc.cnu.edu.cn/sjjx/glwj/9f3a1a4bb41247e2802e5296c9dc18f9.htm) |
| [卡尔顿大学硕博学位论文](carleton-graduate-thesis) | `apa` | [Carleton University Thesis Formatting Guidelines](https://gradstudents.carleton.ca/resources-page/thesis-requirements/formatting-guidelines/) |
| [卡内基梅隆大学计算机科学系博士论文](cmu-csd-phd-thesis) | `ieee` | [CMU CSD Thesis Document Format and published example](https://www.csd.cs.cmu.edu/academics/doctoral-resources/thesis-oral-defense-process) |
| [卡内基梅隆大学工程学院学位论文](cmu-engineering-thesis) | `harvard-cite-them-right` | [CMU College of Engineering Thesis and Dissertation Standards and exact title page sample](https://engineering.cmu.edu/education/academic-policies/graduate-policies/thesis-dissertation.html) |
| [卡内基梅隆大学限额科研预申请书](carnegie-mellon-limited-submission-research-preproposal) | `apa` | [Carnegie Mellon Office of Sponsored Programs: Limited Submissions current pre-proposal requirements](https://www.cmu.edu/osp/limited-submissions/index.html) |
| [Carpathian Journal of Mathematics 投稿稿](carpathian-journal-of-mathematics-en-submission) | `elsevier-with-titles-alphabetical` | [Carpathian Journal of Mathematics — Manuscript Submission](https://www.carpathian.cunbm.utcluj.ro/manuscript-submission/) |
| [凯斯西储大学跨学科种子基金申请书](cwru-breaking-boundaries-seed-grant-proposal) | `apa` | [Breaking Boundaries Seed Grants](https://case.edu/provost/initiatives/breaking-boundaries/breaking-boundaries-seed-grants) |
| [政治学研究 投稿论文](political-science-research-cn-submission) | Zotero 中文样式 | [《政治学研究》编辑部引文注释规范（2026年第5期）；2025年第6期正式排版](https://www.cqvip.com/doc/journal/7204832581) |
| [中国科协事业发展专题研究项目申报书正文](cnais-development-research-proposal-narrative) | `gb-t-7714-2015-numeric` | [中国科协创新战略研究院专题研究公告及附件2](https://www.cnais.org.cn/xwz/xwdt/tzgg/art/2026/art_3ca602430e0c4814a3b9583e73b3b7e1.html) |
| [中国农业大学草业科学与技术学院本科毕业论文中期检查报告](cau-grassland-undergraduate-midterm-check) | `gb-t-7714-2015-numeric` | [中国农业大学草业科学与技术学院本科毕业论文（设计）实施方案·附件5](https://cgst.cau.edu.cn/module/download/downfile.jsp?classid=0&filename=6104e510e458489d8c077b2618552acc.pdf#page=16) |
| [中国农业大学“科技小院行”暑期联合社会实践调研报告](cau-technology-garden-survey-report) | `gb-t-7714-2015-numeric` | [中国农业大学2026年科技小院行通知及附件5-1调研报告](https://zihuan.cau.edu.cn/art/2026/6/16/art_49176_1118619.html) |
| [区域国别与文化旅游中外人文交流专项课题论证活页](ccipe-area-studies-cultural-tourism-exchange-anonymous-rationale) | `gb-t-7714-2025-numeric` | [教育部中外人文交流中心专项通知及天津外国语大学科研处转发附件2（2027年度）](https://www.tjfsu.edu.cn/2026/1210/c18a12859/page.htm) |
| [区域国别与文化旅游中外人文交流专项课题立项申请书](ccipe-area-studies-cultural-tourism-exchange-application) | `gb-t-7714-2025-numeric` | [天津外国语大学科研处正式转发专项通知附件1](https://www.tjfsu.edu.cn/2026/1210/c18a12859/page.htm) |
| [CCSE 期刊投稿稿](ccse-journal-author-en-submission) | `apa` | [CCSE author guide for English Language Teaching, with shared manuscript and title-page templates](https://www.ccsenet.org/journal/index.php/elt/submission/authorGuide) |
| [成都理工大学地球物理学院本科毕业论文](cdut-geophysics-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都理工大学地球物理学院 2022 届本科 LaTeX 模板及使用指南](https://github.com/fumeng6/CDUT-Undergraduate-Thesis-Template) |
| [CELA Bob Cardoza CLASS 基金结题研究报告](cela-class-fund-final-research-report) | `apa` | [2026–27 Bob Cardoza CLASS Fund Research Grant Information Packet — Report submission format, pp. 5–6](https://thecela.org/wp-content/uploads/2026-27-CLASS-Fund-Info-Packet.pdf) |
| [Cell Press STAR Methods 终稿](cell-press-star-manuscript) | `cell` | [Cell Press article templates and STAR Methods author guide](https://www.cell.com/information-for-authors/article-templates) |
| [华中师范大学博士学位论文](ccnu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [华中师范大学硕士学位论文](ccnu-masters-thesis) | `gb-t-7714-2015-numeric` | [华中师范大学研究生学位论文规范](https://gs.ccnu.edu.cn/info/1058/1883.htm) |
| [中央社会主义学院专项研究课题论证活页](central-institute-socialism-special-research-anonymous-rationale) | `gb-t-7714-2025-numeric` | [中央社会主义学院统一战线智库2026年正式公告及附件](https://www.zysy.org.cn/article/4Tz7rx2OtEA) |
| [中南大学研究生学位论文](csu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中南大学研究生学位论文撰写规范（中大研字〔2022〕8号）](https://gra.csu.edu.cn/info/1021/41013.htm) |
| [中南大学大学生创新类项目中期检查报告](csu-undergraduate-innovation-research-midterm) | `gb-t-7714-2025-numeric` | [中南大学创新创业学院2026年中期检查通知附件2](https://equ.csu.edu.cn/article/detail/3/185) |
| [Ceramics-Silikáty 投稿稿](ceramics-silikaty-en-submission) | `elsevier-with-titles` | [Ceramics-Silikáty Author Guidelines](https://www.ceramics-silikaty.cz/index.php?page=cs_notes_for_contributors) |
| [《粮食与油脂》投稿稿](cereals-and-oils-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《粮食与油脂》编辑部现行投稿规范与模板](https://lsyy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [长春大学旅游学院实习（实训、实验）报告](tccu-placement-training-lab-report) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55197/page.htm) |
| [长春大学旅游学院本科毕业设计（论文）](tccu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55194/page.htm) |
| [长春大学旅游学院本科毕业论文开题报告](tccu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校或学院现行作者格式](https://www.tccu.edu.cn/bxslxy/2026/0416/c3202a55191/page.htm) |
| [常德市人大制度理论研究专项课题论证活页](changde-npc-system-theory-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [常德市社会科学界联合会2026年度人大制度理论研究专项通知附件3](https://www.cdsskl.cn/skzx/tzgg/content_3161459) |
| [长沙理工大学全日制专业硕士学位论文](csust-professional-masters-thesis) | `gb-t-7714-2015-numeric` | [长沙理工大学研究生学位论文撰写规范（2023年）及2026年下半年送审通知](https://www.csust.edu.cn/yjsy/info/1170/10826.htm) |
| [长沙理工大学本科毕业设计（论文）](csust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [长沙理工大学教务处本科毕业设计（论文）手册及继续教育学院撰写规范](https://www.csust.edu.cn/jwc/info/1156/5295.htm) |
| [常州大学商务英语专业本科毕业论文](cczu-business-english-undergraduate) | Zotero 中文样式 | [常州大学2025修订外语类规范：商务英语专业本科生毕业论文编排格式](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学美术与书法类本科毕业创作报告](cczu-fine-arts-undergraduate) | Zotero 中文样式 | [常州大学美术与设计类规范及模板（2025修订），附件1 美术与书法类毕业创作报告书排版细则](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学创新实践成果替代本科毕业论文（设计）报告](cczu-innovation-thesis-substitution-report) | `gb-t-7714-2015-numeric` | [常州大学2027届本科生毕业设计（论文）工作安排（附件5）](https://jsjx.cczu.edu.cn/2026/1102/c21178a424719/page.htm) |
| [常州大学药学院、生物与食品工程学院创新成果替代毕业论文（设计）申请书](cczu-innovation-thesis-substitution-application) | `gb-t-7714-2015-numeric` | [常州大学药学院、生物与食品工程学院2026校方通知附件1](https://life.cczu.edu.cn/2026/1029/c21345a424460/page.htm) |
| [常州大学日语专业本科毕业论文](cczu-japanese-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-note` | [常州大学美术外语类毕业论文撰写规范及模板，日语专业本科生毕业设计（论文）编排格式及范例](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学硕士学位论文开题报告](cczu-masters-thesis-proposal-narrative) | `gb-t-7714-2015-numeric` | [常州大学研究生院2026年开题答辩通知指向的硕士开题报告](https://gs.cczu.edu.cn/2024/0925/c1824a371327/page.htm) |
| [常州大学中文硕士学位论文](cczu-regular-masters) | Zotero 中文样式 | [常州大学硕士学位论文基本要求和格式规范（含学术、专业型封皮）](https://suc.cczu.edu.cn/2023/0320/c18657a321016/page.htm) |
| [常州大学西班牙语专业本科毕业论文](cczu-spanish-undergraduate-thesis) | Zotero 中文样式 | [常州大学外语类毕业论文撰写规范及模板，西班牙语专业本科生毕业设计（论文）编排格式](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学设计类本科毕业设计报告书](cczu-design-landscape-undergraduate) | `gb-t-7714-2015-numeric` | [美术与设计类本科毕业论文（设计）撰写规范及模板（2025修订），设计类](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学经管文法类本科毕业论文（设计）](cczu-humanities-undergraduate) | Zotero 中文样式 | [常州大学本科毕业论文（设计）撰写规范及模板（2025修订，经管文法类）](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [常州大学理工类本科毕业论文（设计）](cczu-stem-undergraduate) | Zotero 中文样式 | [常州大学本科毕业论文（设计）撰写规范及模板（2025修订，理工类）](https://jwc.cczu.edu.cn/2025/1119/c14599a404901/page.htm) |
| [长安大学硕士及博士学位论文](chd-graduate-thesis) | `gb-t-7714-2015-numeric` | [长安大学长大研〔2014〕58号](https://graduate.chd.edu.cn/xwgz/2014/0709/c10039a215016/page.htm) |
| [长安大学普通本科毕业设计（论文）](chd-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [长安大学教务〔2025〕1号](https://webplus.chd.edu.cn/_s164/2026/0509/c5515a260541/page.psp) |
| [原朝阳师范高等专科学校专科毕业论文](cynu-legacy-vocational-graduation-thesis) | `gb-t-7714-2015-numeric` | [朝阳师专教发〔2023〕10号：教务处公开专科毕业论文撰写要求及规范](https://jwc.cynu.edu.cn/__local/3/E5/1D/4A420333BB04A32F5FF57416191_D4A09456_1C086.pdf) |
| [Chemical Communications 短讯投稿稿](rsc-chemcomm-communication) | `royal-society-of-chemistry` | [RSC Communication template (ChemComm only)](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/article-templates) |
| [《化学工程》投稿稿](chemical-engineering-china-cn-submission) | `chinese-gb7714-2005-numeric` | [《化学工程》编辑部现行投稿体例与模板](https://imiy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [化工进展投稿论文](chemical-industry-and-engineering-progress-cn-submission) | Zotero 中文样式 | [《化工进展》论文模板（2026新版）](https://www.hgjz.com.cn/zh/news/497792/) |
| [《化学教学》投稿稿](chemistry-teaching-ecnu-cn-submission) | `gb-t-7714-2015-numeric` | [华东师范大学《化学教学》编辑部投稿指南](https://chemedu.ecnu.edu.cn/CN/column/column3.shtml) |
| [承德市社会科学发展研究课题结项研究报告](chengde-social-science-final-research-report-2026) | `gb-t-7714-2015-numeric` | [2026年度第一次结项通知及附件：最终成果材料填写装订要求](https://www.cdct.edu.cn/kyzx/2026/tzggao3_1015/671.html) |
| [成都文理学院高等学历继续教育专升本毕业论文](cdcas-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [成都文理学院高等学历继续教育专升本毕业论文官方模板与撰写规范](https://jxjy.cdcas.edu.cn/crjy/jxxx/webinfo/2026/09/1790907742615985.htm) |
| [成都外国语学院校级科研项目课题论证活页](cdisu-campus-research-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [成都外国语学院2027校级科研项目通知附件3](https://kyc.cdisu.edu.cn/item-1061/item-29125/item-32284/) |
| [成都大学电气、自动化和机器人工程本科毕业实习报告册](cdu-electrical-automation-internship-booklet) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://ele.cdu.edu.cn/info/1058/11005.htm) |
| [成都大学思想政治理论课社会实践项目报告](cdu-ideological-course-social-practice-project-report) | `gb-t-7714-2015-numeric` | [成都大学2026年思想政治理论课社会实践通知及附件3](https://news.cdu.edu.cn/info/1112/49086.htm) |
| [成都理工大学学术硕士学位论文](cdut-academic-master-thesis) | Zotero 中文样式 | [成都理工大学学术硕士学位论文 LaTeX 模板及使用指南](https://www.overleaf.com/latex/templates/cdut-master-thesis-latex-template-main/yqnxkwwdbjcp) |
| [Chicago 作者–年份制学生论文](chicago-turabian-author-date-paper) | `chicago-author-date` | [University of Chicago Press: Turabian Student Paper–Formatting Tip Sheets](https://www.chicagomanualofstyle.org/turabian/Student-Tip-Sheets.html) |
| [China & World Economy 投稿稿](china-and-world-economy-en-submission) | `elsevier-harvard` | [China & World Economy – Guidelines for Authors](https://journal.hep.com.cn/cwe/EN/guidelines) |
| [中国农业大学理学院化学类本科毕业论文（设计）开题报告](cau-chemistry-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [理学院2027届通知附件5 Word原样](https://sci.cau.edu.cn/art/2026/10/21/art_40525_1142038.html) |
| [中国农业大学信息与电气工程学院本科毕业论文（设计）开题报告](cau-ciee-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知所附正式 Word 格式](https://ciee.cau.edu.cn/art/2026/10/13/art_50390_1140368.html) |
| [中国农业大学资环学院与动物科技学院本科毕业论文开题报告](cau-environment-animal-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [资环学院2027届通知附件5，与动物科学技术学院同版](https://zihuan.cau.edu.cn/art/2026/10/16/art_49176_1140796.html) |
| [中国农业大学食品科学与营养工程学院本科毕业论文开题报告](cau-food-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [食品科学与营养工程学院2027届开题通知附件2 Word](https://spxy.cau.edu.cn/art/2026/10/8/art_51298_1139660.html) |
| [中国农业大学研究生学位论文](cau-graduate-thesis-2026) | `gb-t-7714-2015-author-date` | [中国农业大学研究生院：研究生学位论文格式及书写规范（2025 年修订）](https://gradsch1.cau.edu.cn/art/2025/8/13/art_53277_1097893.html) |
| [中国农业大学硕士研究生实践教育总结报告](cau-masters-practice-education-summary) | `gb-t-7714-2015-numeric` | [中国农业大学研究生院硕士培养环节考核用表附件1-3](https://gradsch1.cau.edu.cn/art/2026/5/25/art_38152_1115226.html) |
| [中国农业大学自然科学本科毕业论文（设计）](cau-undergraduate-natural) | Zotero 中文样式 | [中国农业大学本科生毕业论文（设计）撰写基本规范与模板](https://jszx.cau.edu.cn/art/2025/9/2/art_30571_1079380.html) |
| [中国农业大学植保专业认知实习报告](cau-plant-protection-placement-report) | `gb-t-7714-2015-numeric` | [学校/学院实习报告正式格式](https://cpp.cau.edu.cn/module/download/downfile.jsp?classid=0&filename=f1f228f242e54f2f825849d572f38670.pdf#page=4) |
| [中国农业大学本科课程论文](cau-undergraduate-course-paper) | `gb-t-7714-2025-numeric` | [中国农业大学统一课程论文封面与格式要求，2026年春季结课通知附件1](https://cft.cau.edu.cn/module/download/downfile.jsp?classid=0&filename=2b516c8864c649a281dc15a10cede86d.doc) |
| [中国档案投稿稿](china-archives-cn-submission) | Zotero 中文样式 | [《中国档案》2026年栏目介绍及征稿启事](https://zz.chinaarchives.cn/CN/news/news157.shtml) |
| [《中国流通经济》投稿稿](china-business-and-market-cn-submission) | `gb-t-7714-2015-numeric` | [《中国流通经济》投稿须知](https://zglt.cbpt.cnki.net/EditorB3N/PromptPageInfo.aspx?c=1&t=v) |
| [中国陶瓷](china-ceramics-cn-submission) | `gb-t-7714-2015-numeric` | [《中国陶瓷》编辑部论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/zgtc/media/web/2026/07/28/%E8%AE%BA%E6%96%87%E6%A8%A1%E6%9D%BF.doc) |
| [《土木工程学报》论文投稿](china-civil-engineering-journal-submission) | Zotero 中文样式 | [《土木工程学报》下载中心的内容模板](https://js.cstam.org.cn/tmgcxb/list/download_center) |
| [中国商业经济学会职业教育专项课题设计论证活页](ccse-vocational-education-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [中国商业经济学会2026年度职业教育专项课题设计论证活页（中商学会字〔2026〕4号附件3）](https://www.guangshaxy.com/xb/kyyshhz/kygl/kyxm/content_68348) |
| [中国残联残疾人事业综合研究课题研究计划](cdpf-disability-research-project-plan) | `gb-t-7714-2015-numeric` | [中国残联2026残疾人事业综合研究课题公告及申请书附件1](https://www.cdpf.org.cn/zwgk/ggtz1/5a0f1fb1ddaf4c61821efd3a5f36e8c7.htm) |
| [中国经济问题](china-economic-issues-cn-submission) | `gb-t-7714-2015-author-date` | [厦门大学《中国经济问题》论文标准格式及说明](https://ces.xmu.edu.cn/CN/item/downloadFile.jsp?filedisplay=20250331114314.doc) |
| [《经济学》（季刊）双盲论文投稿稿](china-economic-quarterly-cn-double-blind-submission) | Zotero 中文样式 | [北京大学《经济学》（季刊）现行投稿须知](https://www.oaj.pku.edu.cn/Journalx_jjx/basicinfo/viewHtmlFile.action?id=8) |
| [《中国编辑》投稿稿](china-editor-cn-submission) | Zotero 中文样式 | [中国编辑编辑部现行投稿须知](https://bjzg.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《中国电化教育》投稿稿](chinese-educational-technology-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国电化教育》官方投稿格式](https://zdjy.cbpt.cnki.net/portal/) |
| [《林产工业》投稿稿](china-forest-products-industry-cn-submission) | Zotero 中文样式 | [《林产工业》官方投稿指南（2023-10-18，现行）](https://lcgy.cbpt.cnki.net/portal/journal/portal/client/news/lcgy_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《中国高教研究》投稿稿](china-higher-education-research-cn-submission) | `gb-t-7714-2015-numeric` | [《中国高教研究》编辑部投稿须知](https://zggjyj.cahe.edu.cn/CN/news/news10005.shtml) |
| [《中国工业经济》学术论文投稿稿](china-industrial-economics-cn-submission) | Zotero 中文样式 | [中国工业经济编辑部投稿（修改）指南](https://ciejournal.ajcass.com/UploadFile/SiteResource/zqnj5npp.pdf) |
| [中国计量大学研究生学位论文](cjlu-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国计量大学研究生学位论文参考模板](https://yjsy.cjlu.edu.cn/info/1037/11144.htm) |
| [中国计量大学本科毕业设计（论文）](cjlu-undergraduate-thesis) | Zotero 中文样式 | [中国计量大学本科生毕业设计（论文）撰写规范](https://jwc.cjlu.edu.cn/wdzx/jsxgwd/bysj6.doc) |
| [《中国中药杂志》研究论文投稿稿](china-journal-of-chinese-materia-medica-cn-submission) | `gb-t-7714-2015-numeric` | [《中国中药杂志》编辑部投稿须知](https://zgzy.cbpt.cnki.net/EditorE3N/PromptPageInfo.aspx?c=1&t=v) |
| [《中国公路学报》匿名投稿稿](chinese-journal-of-highway-transport-blind-submission) | Zotero 中文样式 | [《中国公路学报》官网投稿模板（2022版）](https://zgglxb.chd.edu.cn/CN/column/column7.shtml) |
| [《中国测试》投稿稿](china-measurement-and-test-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国测试》官网投稿须知、官方论文模板及2026年第52卷第12期](https://sycs.cbpt.cnki.net/EditorE3N/PromptPageInfo.aspx?c=1&t=v) |
| [中国冶金投稿论文](china-metallurgy-cn-submission) | Zotero 中文样式 | [《中国冶金》官网投稿指南（撰写论文注意事项、参考文献著录方法）](https://www.chinamet.cn/gyby/zgyj/CN/column/column79.shtml) |
| [中国气象局大气化学重点开放实验室开放课题科研正文](cma-atmospheric-chemistry-open-fund-narrative) | `gb-t-7714-2015-numeric` | [中国气象科学研究院2026开放课题指南附件1](https://www.camscma.cn/article/5564.html) |
| [《中国癌症杂志》投稿稿](china-oncology-cn-submission) | Zotero 中文样式 | [《中国癌症杂志》稿约（2026年版）](https://www.china-oncology.com/zh/info/23755/) |
| [中国药科大学硕士与博士学位论文](cpu-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [中国药科大学 2026 年研究生学位论文格式规范](https://yjsy.cpu.edu.cn/94/0e/c6314a234510/page.htm) |
| [中国药科大学本科毕业论文（设计）](cpu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [中国药科大学本科毕业论文（设计）撰写规范（修订）](https://jwc.cpu.edu.cn/f1/b1/c844a192945/page.htm) |
| [《塑料工业》投稿稿](china-plastics-industry-cn-submission) | Zotero 中文样式 | [《塑料工业》现行官网投稿须知（2026年第7期刊内网址与既有在线投稿版互证；万维书刊官网信息转录）](https://www.eshukan.com/sci/scidisplayj.aspx?jid=6245&jtype=0) |
| [中国塑料投稿](china-plastics-cn-submission) | Zotero 中文样式 | [《中国塑料》稿件格式要求2027版、2026年最新参考文献著录要求](https://www.plaschina.com.cn/CN/news/news10112.shtml) |
| [中国人口·资源与环境](china-population-resources-and-environment-cn-submission) | Zotero 中文样式 | [《中国人口·资源与环境》编辑部初投稿及修回再审稿全文与匿名格式模板](https://zgrz.cbpt.cnki.net/portal/journal/portal/client/download/zgrz_54253c13-816a-4cda-85b4-048f7444fa78?title=%E4%B8%8B%E8%BD%BD%E4%B8%AD%E5%BF%83) |
| [中国博士后科学基金面上资助申请书正文](cpsf-general-funding-project-narrative) | `gb-t-7714-2025-numeric` | [中国博士后科学基金会 2026 年资助指南附录一（PDF 71–74 页）](https://www.chinapostdoctor.org.cn/prod-api/profile/info/fujian/20260104/824e4553-1677-42f4-b39a-54c965adb668.pdf#page=71) |
| [中国博士后科学基金优秀学术专著出版资助论证稿](cpsf-monograph-publication-narrative) | `gb-t-7714-2025-numeric` | [中国博士后科学基金2026年度指南优秀学术专著出版资助申请书第四部分](https://www.chinapostdoctor.org.cn/prod-api/profile/info/fujian/20260104/824e4553-1677-42f4-b39a-54c965adb668.pdf#page=122) |
| [中国博士后科学基金李政道研究所特别资助项目正文](cpsf-tdli-special-project-narrative) | `gb-t-7714-2025-numeric` | [2026年中国博士后科学基金资助指南李政道研究所特别资助申请书](https://www.chinapostdoctor.org.cn/prod-api/profile/info/fujian/20260105/6ff7cde3-6c55-4e42-a7ce-ec5d8ed19eed.pdf) |
| [《中国出版》投稿稿](china-publishing-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《中国出版》2026-03-17官方微信公众号投稿格式规范（公开转载）](https://www.eshukan.com/sci/scidisplayj.aspx?jid=8899&jtype=0) |
| [《中国造纸》投稿稿](china-pulp-and-paper-cn-submission) | Zotero 中文样式 | [《中国造纸》编辑部：投稿模板](https://zgzz.ijournals.cn/uploadfile/news_images/zgzz/2026-07-01/%E3%80%8A%E4%B8%AD%E5%9B%BD%E9%80%A0%E7%BA%B8%E3%80%8B%E6%8A%95%E7%A8%BF%E6%A8%A1%E7%89%88.pdf) |
| [《中国广播电视学刊》投稿稿](china-radio-tv-academic-journal-cn-submission) | Zotero 中文样式 | [《中国广播电视学刊》2026年第8期稿约及2025年第7期原刊论文](https://eshukan.com/sci/scidisplayj.aspx?jid=9036) |
| [国铁集团智能运输系统中心实验室基础研究申报正文](chinarail-its-laboratory-basic-research-narrative) | `gb-t-7714-2025-numeric` | [中国铁道科学研究院2026年国家铁路智能运输系统工程技术研究中心申报指南附件1](https://www.rails.cn/html/news/11/2026/20260716_69024.html) |
| [《政治经济学评论》投稿稿](china-review-of-political-economy-cn-submission) | Zotero 中文样式 | [《政治经济学评论》2025年3月最新稿约及引文注释规定](https://crpe.ruc.edu.cn/CN/column/item19.shtml) |
| [《中国农村经济》投稿稿](china-rural-economy-cn-submission) | Zotero 中文样式 | [《中国农村经济》编辑部体例规范](https://res.ajcass.com/UploadFile/SiteContent/FJList/201606270007/2026/8//20260818110837219WU_FILE_0.pdf) |
| [《中国农村观察》投稿稿](china-rural-survey-cn-submission) | Zotero 中文样式 | [《中国农村观察》编辑部体例规范](https://zgncgc.ajcass.com/Show/1185?itemID=160099) |
| [中国农村水利水电](china-rural-water-and-hydropower-cn-submission) | `gb-t-7714-2015-numeric` | [《中国农村水利水电》现行投稿指南](https://irrigate.whu.edu.cn/CN/column/column11.shtml) |
| [中国安全科学学报投稿](china-safety-science-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《中国安全科学学报》投稿须知（2025-07-08编辑部稿约）及2026年第36卷第5期正式刊页](https://castjournals.cast.org.cn/joweb/zgaqkxxb/CN/1278415709642396012) |
| [《中国软科学》投稿](china-soft-science-submission) | Zotero 中文样式 | [《中国软科学》编辑部投稿格式](https://www.cssm.com.cn/zgrkx/site/menu/20100925111205001) |
| [《体育科学》投稿稿](sports-science-cn-blind-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [《体育科学》编辑部投稿须知](https://tykx.xml-journal.net/instruction-for-authors) |
| [中国道教投稿稿](china-taoism-cn-submission) | Zotero 中文样式 | [中国道教协会刊物2025第4–6期文章及公开投稿说明](https://www.taoist.org.cn/static/content/djwh/whsy/2026-12-03/1578131505748774912.html) |
| [《中国电视》投稿稿](china-television-cn-submission) | Zotero 中文样式 | [《中国电视》2026版来稿规范（2026-08-07电视艺术公众号，万维书刊网转录）](https://www.eshukan.com/sci/scidisplayj.aspx?jid=8973&jtype=0) |
| [中国地质大学（北京）学术硕士与博士学位论文](cugb-academic-graduate-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [中国地质大学（北京）专业硕士学位论文](cugb-professional-master-thesis) | Zotero 中文样式 | [中国地质大学（北京）硕士学位论文模板及写作指南](https://sg.cugb.edu.cn/c/2026-02-27/844528.shtml) |
| [中国地质大学（武汉）本科毕业论文](cug-wuhan-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国地质大学（武汉）本科生院本科毕业论文通知](https://bksy.cug.edu.cn/info/1489/21944.htm) |
| [中国劳动关系学院法学院本科毕业实习报告](culr-law-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [本科毕业实习报告撰写要求](https://www.culr.edu.cn/pub/fxy/tzgg/33949.htm) |
| [中国矿业大学英语专业本科生学年论文](cumt-english-undergraduate-academic-year-paper) | `modern-language-association` | [中国矿业大学外国语言文化学院2023级《学年论文》课程要求和格式附件](https://sfs.cumt.edu.cn/8e/73/c21789a691827/page.htm) |
| [中国矿业大学人文社科类专业硕士学位论文](cumt-humanities-professional-master) | `gb-t-7714-2015-numeric` | [中国矿业大学研究生学位论文模板（人文社科类专业硕士）](https://mba.cumt.edu.cn/89/44/c14542a690500/page.htm) |
| [中国矿业大学数学学院本科毕业论文](cumt-math-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国矿业大学数学学院本科毕业论文模板](https://math.cumt.edu.cn/_t870/a5/70/c9058a697712/page.htm) |
| [中国矿业大学矿业工程学院课程设计说明书](cumt-mining-course-design) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cese.cumt.edu.cn/info/1171/7822.htm) |
| [中国矿业大学矿业工程学院实验报告](cumt-mining-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cese.cumt.edu.cn/info/1171/7822.htm) |
| [中国石油大学（北京）继续教育本科毕业论文](cup-beijing-continuing-undergraduate-thesis) | Zotero 中文样式 | [学校现行学位论文写作格式样本](https://www.cup.edu.cn/wljxjy/tzgg/7276a3ed19da480e9a7b6b6a4d45aafc.htm) |
| [中国石油大学（北京）硕博学位论文](cup-beijing-graduate-thesis) | Zotero 中文样式 | [学校现行学位论文写作格式样本](https://grs.cup.edu.cn/xw0102/89866.jhtml) |
| [中国石油大学（北京）本科毕业设计（论文）](cup-beijing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国石油大学（北京）2027 届本科毕业设计（论文）撰写规范](https://www.cup.edu.cn/jwc/sjjx1/41f7d3dfce8248b280411e1ecc06eab3.htm) |
| [中国石油大学（华东）研究生创新基金项目结题报告](upc-graduate-innovation-fund-project-final-report) | `gb-t-7714-2025-numeric` | [2026年度研究生创新基金到期项目结题验收通知附件1](https://gs.upc.edu.cn/2026/1112/c14664a506367/page.htm) |
| [中国石油大学（华东）研究生学位论文](upc-east-graduate-thesis) | `gb-t-7714-2015-numeric` | [中国石油大学（华东）研究生学位论文书写指南及模板](https://geori.upc.edu.cn/_t1434/yjsxwlwsxznhsxmb/list.htm) |
| [中国石油大学（华东）硕士学位论文开题报告与文献总结](upc-east-masters-proposal-review) | `gb-t-7714-2015-numeric` | [中国石油大学（华东）2026年研究生学位论文开题通知及学校原表](https://computer.upc.edu.cn/_t1903/2026/1021/c21968a503731/page.htm) |
| [中国石油大学（华东）社会实践优秀调研报告](upc-east-summer-social-practice-excellent-survey-report-2026) | `gb-t-7714-2025-numeric` | [2026年社会实践优秀调研报告撰写指南与格式规范，附件3](https://youth.upc.edu.cn/_upload/article/files/b0/a0/c0a8588a4afa93fc9af496d9453d/39b66f3a-11a1-415f-b041-11cce08d5161.docx) |
| [中国石油大学（华东）本科毕业设计（论文）](upc-east-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国石油大学（华东）2027届本科毕业设计工作通知附件3学校模板](https://ocean.upc.edu.cn/2026/1201/c15099a509512/page.htm) |
| [中国政法大学本科毕业论文](cupl-undergraduate-thesis) | Zotero 中文样式 | [中国政法大学本科毕业论文撰写格式规范](https://www.scribd.com/document/765658096) |
| [《中国高校科技》投稿稿](china-university-science-and-technology-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国高校科技》编辑部官方投稿模板](https://zgkc.cbpt.cnki.net/portal) |
| [《中国大学教学》投稿稿](china-university-teaching-cn-submission) | `gb-t-7714-2015-numeric` | [《中国大学教学》编辑部征稿简则（3）版式要求](https://jxcy.cbpt.cnki.net/portal/journal/portal/client/news/JXCY_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《中国水利》投稿稿](china-water-resources-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《中国水利》2026编辑部投稿须知与投稿模板](https://slzg.cbpt.cnki.net/portal/journal/portal/client/news/SLZG_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《中国边疆史地研究》投稿稿](china-borderland-history-and-geography-studies-cn-submission) | Zotero 中文样式 | [中国边疆史地研究：2026年现行官网、编辑部稿约及2018原刊版式辅助](https://skzgbjsdyj.publish.founderss.cn/cn/toc/288531?styleId=2) |
| [学术论文投稿通用稿（GB/T 7713.2）](gbt7713-academic-paper-cn) | `gb-t-7714-2025-numeric` | [国家标准 GB/T 7713.2—2022 学术论文编写规则](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=0B963916637B8F34B295FCF4A51A1BE5) |
| [中文学年论文与文献综述（通用）](chinese-general-academic-year-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: simple-nwu-year-paper](https://typst.app/universe/package/simple-nwu-year-paper/) |
| [《中国畜牧兽医》中文投稿稿](chinese-animal-husbandry-and-veterinary-medicine-cn-submission) | Zotero 中文样式 | [编辑部论文模板和投稿须知](https://stae.magtechjournal.com/zgxmsy/CN/downloads) |
| [《数学年刊 A 辑》中文初稿](chinese-annals-math-a-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学《数学年刊 A 辑》征稿简则](https://camath.fudan.edu.cn/camacn/ch/first_menu.aspx?parent_id=20081019192541001) |
| [《植物学报》研究论文投稿稿](chinese-bulletin-of-botany-research-submission) | `springer-basic-author-date-no-et-al` | [《植物学报》现行作者指南](https://www.sciengine.com/CBB/authorCenter) |
| [中国循环杂志投稿论文](chinese-circulation-journal-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国循环杂志》官网稿约（2018年12月修订）](https://chinacirculation.org/UploadFile/SiteContent/FJList/ei22irn4.pdf) |
| [《中国典籍与文化》投稿稿](chinese-classics-and-culture-cn-submission) | Zotero 中文样式 | [主办方北大中文系2025年第1期刊载文稿技术规范及现行投稿须知](https://chinese.pku.edu.cn/xsyj/xsqk/da6dfa47c7b543018fa83637753a54e7.htm) |
| [《中国全科医学》研究与综述投稿稿](chinese-general-practice-cn-manuscript-submission) | `gb-t-7714-2015-numeric` | [中国全科医学现行投稿指南及官网研究与综述格式规范](https://www.chinagp.net/CN/column/column31.shtml) |
| [Chinese Geographical Science 投稿稿](chinese-geographical-science-en-submission) | `springer-basic-author-date-no-et-al-with-issue` | [Chinese Geographical Science – Notes for Contributors](https://link.springer.com/journal/11769/submission-guidelines) |
| [中国医院](chinese-hospitals-cn-submission) | Zotero 中文样式 | [《中国医院》编辑部投稿须知及论文模板](https://zgyu.cbpt.cnki.net/EditorE3N/PromptPageInfo.aspx?c=1&t=v) |
| [《中国科技史杂志》投稿稿](chinese-journal-for-history-of-science-and-technology-cn-submission) | Zotero 中文样式 | [《中国科技史杂志》征稿简则（2024年6月修订，2026年第2期）](https://zgks.cbpt.cnki.net/portal/journal/portal/client/paper/0e22f751b379852b0a3a0e73b460d0cd) |
| [《分析试验室》投稿稿](chinese-journal-of-analysis-laboratory-cn-submission) | `chinese-gb7714-2005-numeric` | [《分析试验室》编辑部投稿稿格式模板](https://fxsy.cbpt.cnki.net/portal) |
| [《分析化学》中文论文投稿稿](chinese-journal-analytical-chemistry-submission) | Zotero 中文样式 | [《分析化学》编辑部官方投稿下载及投稿简则](https://www.scicloudcenter.com/CJAC/fileNotLogin/download) |
| [中国畜牧杂志投稿论文](chinese-journal-of-animal-science-cn-submission) | `gb-t-7714-2015-numeric` | [编辑部2024-02-29置顶投稿论文模板（2024-01-31修订）](https://zgxm.cbpt.cnki.net/portal/journal/portal/client/index) |
| [《应用昆虫学报》投稿稿](chinese-journal-of-applied-entomology-cn-submission) | Zotero 中文样式 | [《应用昆虫学报》官方稿约（公开转载）](https://eshukan.com/sci/scidisplayj.aspx?jid=672&jtype=0) |
| [《大气科学》普通研究论文投稿稿](chinese-journal-atmospheric-sciences-submission) | Zotero 中文样式 | [中国科学院大气科学期刊平台：《大气科学》征稿简则](https://www.iapjournals.ac.cn/dqkx/zgjz) |
| [《中国生物防治学报》投稿稿](chinese-journal-of-biological-control-cn-submission) | Zotero 中文样式 | [中国农业科学院：《中国生物防治学报》期刊（稿件依2026-11-19官网论文模板）](https://caas.cn/xxfw/zyfw/cqk/71ccb92e314b4c5bb96080931b3653d8.htm) |
| [《生物工程学报》中文投稿稿](cjb-chinese-submission) | `gb-t-7714-2015-numeric` | [《生物工程学报》编辑部中文写作模板](https://cjb.ijournals.cn/cjbcn/site/menu/20070610225538001) |
| [《催化学报》英文研究论文投稿稿](chinese-journal-catalysis-en-submission) | `elsevier-vancouver` | [《催化学报》投稿须知，3.1–3.16](https://www.cjcatal.com/CN/column/item8.shtml) |
| [《中国脑血管病杂志》投稿稿](chinese-journal-of-cerebrovascular-diseases-cn-submission) | Zotero 中文样式 | [《中国脑血管病杂志》2026年第4期正式论著（编辑部授权转载）](https://www.brainmed.com/info/detail?id=58636) |
| [化学教育（中英文）投稿论文](chinese-journal-of-chemical-education-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《化学教育（中英文）》2018官方论文模板及2026年学会通知](https://www.hxjy.chemsoc.org.cn/UserFiles/File/HXJYlunwenmuban2018.pdf) |
| [《色谱》研究论文投稿稿](chinese-journal-of-chromatography-cn-submission) | `gb-t-7714-2015-numeric` | [《色谱》投稿须知（2025）](https://www.chrom-china.com/attached/file/20241219/20241219213133_879.pdf) |
| [中国临床心理学杂志 投稿论文](chinese-journal-of-clinical-psychology-cn-submission) | Zotero 中文样式 | [《中国临床心理学杂志》稿约及2026年第4期正式论文（第945—949页）](https://clinicalpsychojournal.boyuancb.com/) |
| [《计算机学报》投稿稿](chinese-journal-of-computers-cn-submission) | Zotero 中文样式 | [《计算机学报》稿件模板与征稿指南](https://ict.cas.cn/xscbw/jsjxb/) |
| [《中国工程机械学报》投稿稿](chinese-journal-of-construction-machinery-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国工程机械学报》编辑部投稿规范与模板](https://gche.cbpt.cnki.net/portal) |
| [中国当代儿科杂志投稿稿](chinese-journal-of-contemporary-pediatrics-cn-submission) | Zotero 中文样式 | [《中国当代儿科杂志》2025-05-08现行稿约](https://www.zgddek.com/CN/column/column6.shtml) |
| [《中国皮肤性病学杂志》投稿稿](chinese-journal-of-dermatovenereology-cn-submission) | Zotero 中文样式 | [《中国皮肤性病学杂志》2022年第1期稿约完整转载](https://hexin.jiankanzhijia.com/journal/detail/1739) |
| [生态学杂志投稿论文](chinese-journal-of-ecology-cn-submission) | Zotero 中文样式 | [《生态学杂志》论文模板（2026-12-03官网更新）及2026年11月修订投稿须知](https://www.cje.net.cn/fileup/1000-4890/ITEM/20261203124231.docx) |
| [Chinese Journal of Electronics 英文投稿稿](chinese-journal-of-electronics-en-submission) | `ieee` | [Chinese Journal of Electronics author instructions and manuscript samples](https://www.sciopen.com/journal/join_journal/submission_guidelines?id=1889956098400243714&issn=1022-4653) |
| [《工程地球物理学报》投稿稿](chinese-journal-of-engineering-geophysics-submission) | `chinese-gb7714-2005-numeric` | [《工程地球物理学报》稿件模板及投稿须知（编辑部2025-10-31）](https://gcdq.cbpt.cnki.net/portal) |
| [环境工程学报](chinese-journal-of-environmental-engineering-cn-submission) | `gb-t-7714-2025-numeric` | [《环境工程学报》编辑部投稿模板](https://www.sciengine.com/cfs/files/files/upfile/1927257841744216064) |
| [《中国循证医学杂志》中文投稿稿](chinese-journal-of-evidence-based-medicine-cn-submission) | `chinese-gb7714-2005-numeric` | [华西期刊社：《中国循证医学杂志》投稿指南](https://one.hxyx.com/journal/3N8ZV81g/guide) |
| [《火炸药学报》投稿稿](chinese-journal-of-explosives-and-propellants-cn-submission) | Zotero 中文样式 | [《火炸药学报》现行文稿要求（编辑部原文转载；官方Word最后保存2026-01-09）](https://eshukan.com/sci/scidisplayj.aspx?jid=7164&jtype=0) |
| [《地球物理学报》投稿稿](chinese-journal-geophysics-cn-submission) | Zotero 中文样式 | [《地球物理学报》论文投稿模板](https://www.geophy.cn/cjg/list/tgzx) |
| [岩土工程学报投稿稿](cjge-cn-submission) | Zotero 中文样式 | [岩土工程学报编辑部论文模板](https://pubs.cstam.org.cn/cjge/list/download_center) |
| [《中国卫生政策研究》投稿稿](chinese-journal-of-health-policy-cn-submission) | Zotero 中文样式 | [《中国卫生政策研究》官方投稿指南及2026年第8期原刊](https://journal.healthpolicy.cn/ch/common_item.aspx?is_three_menu=0&menu_id=20130514104825001&parent_id=20130514104239001) |
| [中国无机分析化学](chinese-journal-of-inorganic-analytical-chemistry-cn-submission) | `gb-t-7714-2015-numeric` | [《中国无机分析化学》编辑部论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/wjfx/media/web/2024/12/18/%E8%AE%BA%E6%96%87%E6%A8%A1%E7%89%88.pdf) |
| [《无机化学学报》中文投稿稿](chinese-journal-of-inorganic-chemistry-cn-submission) | `gb-t-7714-2025-numeric` | [中国化学会：期刊官网入口（2010年公告）](https://img.chemsoc.org.cn/file/2010/3/11th%20CSSCIS-first%20circular.pdf#page=1) |
| [《中国国际法学刊》英文投稿稿](chinese-journal-of-international-law-en-submission) | Zotero 中文样式 | [Chinese JIL style guide and official Word template](https://www.chinesejil.org/style.htm) |
| [国际新闻界 投稿论文](chinese-journal-of-journalism-and-communication-cn-submission) | Zotero 中文样式 | [《国际新闻界》格式规范（2025年版，2024-12-11发布）；2026年第6期实际原刊首图](https://cjjc.ruc.edu.cn/CN/column/column4.shtml) |
| [法学研究 投稿论文](chinese-journal-of-law-cn-submission) | Zotero 中文样式 | [《法学研究》现行投稿须知及注释体例](https://faxueyanjiu.ajcass.com/CommonBlock/GEtSitedescribeDetail/12784?pChannelID=12775&channelid=12784) |
| [中国管理科学 投稿稿](chinese-journal-management-science-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国管理科学》编辑部论文写作要求](https://www.zgglkx.com/CN/column/column17.shtml) |
| [管理学报投稿](chinese-journal-of-management-cn-submission) | `chinese-gb7714-2005-numeric` | [《管理学报》官方现行投稿指南、官方参考文献要求及2026年第23卷第2期正式论文](https://manu68.magtech.com.cn/glxb/CN/column/column3.shtml) |
| [《网络与信息安全学报》投稿稿](chinese-journal-network-information-security-cn-submission) | Zotero 中文样式 | [《网络与信息安全学报》官方格式规范与Word模板](https://www.cjnis.com.cn/cn/info/10765) |
| [《中华护理杂志》双盲研究论文投稿稿](chinese-journal-of-nursing-cn-double-blind-submission) | `gb-t-7714-2015-numeric` | [中华护理杂志社现行投稿指南](https://zh.zhhlzzs.com/CN/column/column13.shtml) |
| [中华眼科杂志投稿](chinese-journal-of-ophthalmology-cn-submission) | Zotero 中文样式 | [《中华眼科杂志》现行稿约第2、3节（2026年12月作者须知）](https://cs.medjournals.cn/cn/zhykzz/authors) |
| [《有机化学》研究论文投稿](chinese-journal-organic-chemistry-submission) | Zotero 中文样式 | [《有机化学》编辑部投稿须知](https://sioc-journal.cn/Jwk_yjhx/CN/item/showItemList.do?columnId=78) |
| [《中国疼痛医学杂志》论著投稿稿](chinese-journal-of-pain-medicine-original-article-cn-submission) | `gb-t-7714-2015-numeric` | [《中国疼痛医学杂志》编辑部：论文写作规范](https://casp.ijournals.cn/zgttyx/site/menu/20090517113527001) |
| [《中国寄生虫学与寄生虫病杂志》投稿稿](chinese-journal-of-parasitology-and-parasitic-diseases-cn-submission) | `gb-t-7714-2015-numeric` | [《中国寄生虫学与寄生虫病杂志》编辑部论文模板（2025-04-08附件）](https://www.jsczz.cn/CN/column/column11.shtml) |
| [《中国病理生理杂志》投稿稿](chinese-journal-of-pathophysiology-cn-submission) | Zotero 中文样式 | [《中国病理生理杂志》2024年第1期投稿须知（正式转载）](https://www.fx361.com/page/2024/0314/23075734.shtml) |
| [《中华儿科杂志》双盲论著投稿稿](cjp-double-blind-cn-submission) | Zotero 中文样式 | [中华儿科杂志编辑部作者须知](https://cs.medjournals.cn/cn/zhekzz/authors) |
| [《药物分析杂志》投稿稿](chinese-journal-of-pharmaceutical-analysis-cn-submission) | Zotero 中文样式 | [《药物分析杂志》2026年官方研究类、综述类论文模板](https://ywfx.nidc.org.cn/CN/column/column6.shtml) |
| [植物生态学报投稿](chinese-journal-of-plant-ecology-cn-submission) | Zotero 中文样式 | [《植物生态学报》征稿简则、参考文献著录格式（官网现行页面）](https://www.plant-ecology.com/CN/column/column109.shtml) |
| [中国人口科学 投稿论文](chinese-journal-of-population-science-cn-submission) | Zotero 中文样式 | [《中国人口科学》官网现行投稿须知、体例要求及2026年第1期](https://zgrkkx.ajcass.com/html/tgyq.html) |
| [《中国实用妇科与产科杂志》论著投稿稿](chinese-journal-of-practical-gynecology-and-obstetrics-cn-submission) | Zotero 中文样式 | [《中国实用妇科与产科杂志》投稿须知（现行，含2024版核心目录及卓越行动计划二期）](https://www.zgsyz.com/zgsyfck/CN/column/column3.shtml) |
| [《中国实用儿科杂志》投稿稿](chinese-journal-of-practical-pediatrics-cn-submission) | `gb-t-7714-2015-numeric` | [《中国实用儿科杂志》官方投稿指南（另按2025-04-29官方微信新版稿约）](https://www.zgsyz.com/zgsyek/CN/column/item2.shtml) |
| [中国实用外科杂志投稿稿](chinese-journal-of-practical-surgery-cn-submission) | Zotero 中文样式 | [《中国实用外科杂志》现行稿约及2026论著](https://www.zgsyz.com/zgsywk/CN/column/item17.shtml) |
| [电波科学学报](cjors-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [中国电子学会《电波科学学报》官方入口](https://www.cie.org.cn/site/content/4353.html) |
| [《中国康复医学杂志》投稿稿](chinese-journal-of-rehabilitation-medicine-cn-submission) | Zotero 中文样式 | [《中国康复医学杂志》官方临床、基础、专家共识及综述模板与2026年第41卷刊样](https://rehabi.ijournals.cn/ch/first_menu.aspx?parent_id=20080427191115001) |
| [岩石力学与工程学报投稿](chinese-journal-of-rock-mechanics-and-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《岩石力学与工程学报》论文模板（2025-11-21，2026版）](https://rockmech.whrsm.ac.cn/CN/column/column17.shtml) |
| [中国科技期刊研究 投稿论文](chinese-journal-of-scientific-and-technical-periodicals-cn-submission) | Zotero 中文样式 | [《中国科技期刊研究》论文模板（2019-03-19发布）；2026年第7期正式论文](https://www.cjstp.cn/CN/column/column9.shtml) |
| [《仪器仪表学报》投稿稿](cjsi-cn-submission) | Zotero 中文样式 | [《仪器仪表学报》2026投稿须知及论文模板](https://yqyb.cis.org.cn/yqyb/site/menu/20160125120939077) |
| [《传感技术学报》投稿稿](chinese-journal-of-sensors-and-actuators-cn-submission) | `gb-t-7714-2015-numeric` | [《传感技术学报》编辑部2026v期刊投稿模版](https://chinatransducers.seu.edu.cn/ch/index.aspx) |
| [《中国舰船研究》投稿稿](chinese-journal-of-ship-research-cn-submission) | Zotero 中文样式 | [《中国舰船研究》论文投稿模板（2026年版，2026-06-04修订）](https://ship-research.com/xiazaizhongxin) |
| [《中国特殊教育》中文投稿稿](chinese-journal-of-special-education-cn-submission) | `gb-t-7714-2025-numeric` | [《中国特殊教育》编辑部投稿须知](https://zgtsjy.cnaes.edu.cn/post/62) |
| [《中国运动医学杂志》投稿稿](chinese-journal-of-sports-medicine-cn-submission) | Zotero 中文样式 | [《中国运动医学杂志》编辑部投稿须知](https://ydyx.cbpt.cnki.net/EditorDN/PromptPageInfo.aspx?c=1&t=v) |
| [中华口腔医学杂志投稿论文](chinese-journal-of-stomatology-cn-submission) | Zotero 中文样式 | [《中华口腔医学杂志》现行作者须知（2023年新版采编系统）](https://cs.medjournals.cn/cn/zhkqyxzz/authors) |
| [《力学学报》普通论文投稿稿](acta-mechanica-sinica-cn-submission) | Zotero 中文样式 | [《力学学报》官方投稿须知](https://www.scicloudcenter.com/LXXB/fileNotLogin/instructions) |
| [中华结核和呼吸杂志投稿](chinese-journal-of-tuberculosis-and-respiratory-diseases-cn-submission) | Zotero 中文样式 | [中华结核和呼吸杂志官网现行作者须知及2026年第49卷第11期原刊全文](https://cs.medjournals.cn/cn/zhjhhhxzz/authors) |
| [地下空间与工程学报](chinese-journal-of-underground-space-and-engineering-cn-submission) | Zotero 中文样式 | [《地下空间与工程学报》编辑部投稿须知与论文模版](https://dxkjxb.cqu.edu.cn/CN/column/column10.shtml) |
| [真空科学与技术学报投稿](chinese-journal-of-vacuum-science-and-technology-cn-submission) | Zotero 中文样式 | [《真空科学与技术学报》编辑部投稿模板（2026年7月9日）](https://zkkx.cbpt.cnki.net/portal/journal/portal/client/news/zkkx_da17c68a-847c-48a2-b7ea-1f89b11848e6) |
| [木材科学与技术投稿](chinese-journal-of-wood-science-and-technology-cn-submission) | `gb-t-7714-2015-numeric` | [《木材科学与技术》2021-02-01现行论文写作格式及文稿出版格式Word](https://www.mckx.net/academicDetail?columnId=605&columnName=%E8%B5%84%E8%AE%AF&lang=zh) |
| [中国园林](chinese-landscape-architecture-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国园林》编辑部投稿排版模板](https://jchla.ijournals.cn/ch/reader/view_news.aspx?id=20170719034414823) |
| [汉语学习](chinese-language-learning-cn-submission) | `gb-t-7714-2015-author-date` | [延边大学《汉语学习》编辑部投稿须知及2026年第5期刊样](https://hyxx.ybu.edu.cn/info/1035/1006.htm) |
| [中国法学 投稿论文](chinese-legal-science-cn-submission) | Zotero 中文样式 | [《中国法学》官网投稿要求、注释体例；2026年第2期正式刊文及第5期全文](https://clsjp.chinalaw.org.cn/portal/page/index.html?id=11424) |
| [中国医学伦理学投稿论文](chinese-medical-ethics-cn-submission) | Zotero 中文样式 | [《中国医学伦理学》2026年3月稿约](https://www.eshukan.com/sci/scidisplayj.aspx?jid=7606&jtype=0) |
| [中国心理卫生杂志投稿论文](chinese-mental-health-journal-cn-submission) | Zotero 中文样式 | [《中国心理卫生杂志》2026年12月1日官方稿约及投稿须知](https://publishmedia.cbpt.cnki.net/portal/minio/webs/zxws/media/web/2026/12/01/%E3%80%8A%E4%B8%AD%E5%9B%BD%E5%BF%83%E7%90%86%E5%8D%AB%E7%94%9F%E6%9D%82%E5%BF%97%E3%80%8B%E7%A8%BF%E7%BA%A6.pdf) |
| [《中国博物馆》投稿稿](chinese-museum-cn-submission) | `gb-t-7714-2015-numeric` | [中国博物馆协会：《中国博物馆》2026年征稿启事](https://www.chinamuseum.org.cn/cma/detail.html?contentId=14529&id=29) |
| [《中国音乐》投稿稿](chinese-music-cn-submission) | Zotero 中文样式 | [中国音乐学院《中国音乐》编辑部稿件体例规范](https://cmj.ccmusic.edu.cn/zh/info/11924/) |
| [中国护理管理双盲投稿稿](chinese-nursing-management-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国护理管理》2026年1月14日稿约](https://www.zghlgl.com/CN/column/item6.shtml) |
| [中国光学（中英文）投稿论文（中文）](chinese-optics-cn-submission) | `gb-t-7714-2015-numeric` | [《中国光学（中英文）》编辑部中文模板、2026年第1期投稿须知及2026年第5期样刊](https://chineseoptics.net.cn/news_list.htm?column=tougaosuoxu) |
| [中国光学（中英文）投稿论文（英文）](chinese-optics-en-submission) | `gb-t-7714-2015-numeric` | [Chinese Optics English Template（官网现行下载，内部2018-01-24）](https://chineseoptics.net.cn/news_list.htm?column=tougaosuoxu) |
| [《中国药学杂志》投稿稿](chinese-pharmaceutical-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《中国药学杂志》官网2024年第1期稿约、2026年第10期实际刊样](https://journal11.magtechjournal.com/Jwk_zgyxzz/CN/item/downloadFile.do?id=4) |
| [《中国药理学通报》论著投稿稿](chinese-pharmacological-bulletin-cn-original-submission) | `gb-t-7714-2015-numeric` | [中国药理学通报编辑部投稿与阅读须知](https://sns.wanfangdata.com.cn/third-web/per/perio/notices?currentUser=&perioId=zgylxtb) |
| [中国行政管理 投稿论文](chinese-public-administration-cn-submission) | Zotero 中文样式 | [《中国行政管理》2026年6月26日投稿须知及2026年第3期原刊](https://www.eshukan.com/sci/scidisplayj.aspx?jid=1992&jtype=0) |
| [《稀土》投稿稿](chinese-rare-earths-cn-submission) | `chinese-gb7714-2005-numeric` | [《稀土》编辑部投稿稿格式模板](https://xtzz.cbpt.cnki.net/portal) |
| [科学通报（中文版）投稿](chinese-science-bulletin-cn-submission) | Zotero 中文样式 | [《科学通报》2027现行投稿指南、2025-09-23官方Word撰稿模板与2026年第71卷第11期](https://dc.sciengine.com/sci-resource-library/tinymceView/2132370009668849664.pdf) |
| [世界汉语教学 投稿论文](chinese-teaching-in-the-world-cn-submission) | Zotero 中文样式 | [《世界汉语教学》官网投稿须知及2026年第1期正式刊文](https://sjhy.cbpt.cnki.net/EditorC2N/PromptPageInfo.aspx?c=1&t=v) |
| [戏曲艺术 投稿论文](chinese-theatre-arts-cn-submission) | Zotero 中文样式 | [《戏曲艺术》2024年第2期刊内投稿须知及2025年第2期原刊](https://www.kanzhiwang.com/archives/17944) |
| [《中草药》研究论文投稿稿](chinese-traditional-and-herbal-drugs-cn-submission) | `gb-t-7714-2025-numeric` | [《中草药》编辑部投稿须知](https://www.tiprpress.com/zcy/site/menu/20100127170328001) |
| [《中国翻译》投稿稿](chinese-translators-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [中国翻译协会：《中国翻译》投稿与匿名封页](https://www.tac-online.org.cn/2025-08/12/content_42917361.html) |
| [香港中文大学研究生学位论文](cuhk-graduate-thesis) | `harvard-cite-them-right` | [CUHK Graduate School – Chapter 6: Guide to Thesis Formatting](https://www.gs.cuhk.edu.hk/thesis/research-and-thesis-writing/ch6) |
| [中国职业技术教育投稿](chinese-vocational-and-technical-education-cn-submission) | `chinese-gb7714-2005-numeric` | [《中国职业技术教育》2025-02-17现行投稿须知与2026年第17/18期原刊](https://zone.cbpt.cnki.net/portal/journal/portal/client/news/ZONE_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [中华职业教育社规划课题申报活页](chinese-vocational-education-association-planning-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [中华职业教育社《社发〔2026〕10号》附件2](https://kyc.shafc.edu.cn/_upload/article/files/33/8b/3ac623b041d38bd99a63caf3c9cf/280c6523-66bb-4a43-98bf-0de30ff79ad7.pdf#page=18) |
| [重庆市发展改革委重大决策咨询研究课题申报书正文](chongqing-development-reform-decision-research-narrative) | `gb-t-7714-2025-numeric` | [重庆市发展改革委课题研究承担单位比选公告附件1](https://fzggw.cq.gov.cn/zwxx/tzgg/202607/t20260717_15831698_wap.html) |
| [重庆市教育科学规划课题申报书（撰写稿）](chongqing-education-science-planning-project-application) | `gb-t-7714-2025-numeric` | [长江师范学院科研处2026年度官方通知附件3](https://yznu.edu.cn/2026/0703/c8289a283514/page.htm) |
| [《重庆高教研究》中文投稿稿](chongqing-higher-education-research-cn-submission) | `gb-t-7714-2025-numeric` | [《重庆高教研究》编辑部2027投稿模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/yxxy/media/web/2026/11/04/%E3%80%8A%E9%87%8D%E5%BA%86%E9%AB%98%E6%95%99%E7%A0%94%E7%A9%B6%E3%80%8B%E6%8A%95%E7%A8%BF%E6%A8%A1%E6%9D%BF2027.doc) |
| [重庆市社会科学规划合作项目论证活页](chongqing-social-science-cooperative-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [重庆市社会科学界联合会2026年度合作项目申报通知附件3](https://www.cqskl.com/web/article/1575536060735627264/web/content_1575536060735627264.html) |
| [重庆市社会科学规划社会组织项目活页](chongqing-social-science-social-organization-project-rationale) | `gb-t-7714-2025-numeric` | [重庆市社会科学界联合会2026年度社会组织项目申报通知附件3](https://www.cqskl.com/web/article/1540013215794683904/web/content_1540013215794683904.html) |
| [重庆大学博士、硕士学位论文](cqu-graduate-thesis) | Zotero 中文样式 | [重庆大学学位论文格式标准及学院近版学生维护参考](https://github.com/YuexinMu/Chongqing-University-Dissertation-Template/tree/47766972aab6c6059cfc17bed0dc1155b5038f80) |
| [重庆邮电大学研究生学位论文](cqupt-graduate-thesis) | Zotero 中文样式 | [重庆邮电大学研究生学位论文模板（2022版）](https://github.com/Echoleung/latex_template/tree/abd5c8bef0586ffddb445c575471c17be84bc5ce) |
| [重庆理工大学硕士学位论文](cqut-masters-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学学位论文格式规范（国科大重庆学院2022-03-24转载，2014调整通知及学硕/专硕封面示例）](https://www.cqucas.ac.cn/Education/GraduateEdu/peiyangyuxuewei/zhongqingligongdaxue2/peiyangfangan3/1755.html) |
| [重庆理工大学普通本科毕业论文](cqut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆理工大学本科毕业论文维护样版](https://typst.app/universe/package/modern-cqut-thesis) |
| [重庆大学网络教育学院本科毕业设计（论文）](cqu-network-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆大学网络教育学院毕业设计（论文）标准格式模板](https://www.5any.com/PortalSite/WebUI/Common/DownloadIndex/58) |
| [重庆大学普通本科毕业论文（设计）](cqu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [重庆大学普通本科毕业论文（设计）LaTeX范本](https://github.com/CQULeaf/CQU_Undergraduate_Thesis_LaTeX_Template) |
| [滁州学院数学与金融学院非师范生毕业实习总结鉴定表](chzu-math-finance-nonteacher-internship-evaluation) | `gb-t-7714-2015-numeric` | [数学与金融学院2027届毕业／教育实习工作通知（附件5）](https://sxx.chzu.edu.cn/2026/0911/c10449a351162/page.htm) |
| [《化工学报》中文论文投稿](ciesc-journal-cn-submission) | Zotero 中文样式 | [《化工学报》编辑部论文模板及最新著录规则](https://www.hgxb.com.cn/) |
| [Civil and Environmental Engineering Reports](civil-and-environmental-engineering-reports-en-submission) | `elsevier-with-titles-alphabetical` | [Civil and Environmental Engineering Reports current instructions and author manuscript](https://www.ceer.com.pl/Instructions-to-Authors,4127.html) |
| [Civil and Environmental Engineering 投稿稿](civil-and-environmental-engineering-uniza-en-submission) | `apa` | [Civil and Environmental Engineering: For authors and current Word manuscript template](https://www.svf.uniza.sk/cee/index.php/for-authors) |
| [Civil Engineering Journal 投稿稿](civil-engineering-journal-en-submission) | `elsevier-with-titles` | [Civil Engineering Journal — Author Guidelines](https://civilejournal.org/index.php/cej/author-index) |
| [克莱姆森大学硕博学位论文](clemson-graduate-thesis) | `apa` | [Clemson Graduate School ETD Formatting Requirements and March 2026 Example Manuscript](https://www.clemson.edu/graduate/academics/theses-dissertations/formatting-requirements.html) |
| [中华医学会中文论著投稿稿（文后图表）](cjim-submission) | Zotero 中文样式 | [中华内科杂志及中华心血管病杂志作者须知](https://cs.medjournals.cn/cn/zhnkzz/authors) |
| [中华医学会中文论著投稿稿（文后图表）](cma-endmatter-cn-research-submission) | Zotero 中文样式 | [中华危重病急救医学、中华放射学杂志、中华皮肤科杂志、中华神经科杂志、中华精神科杂志、中华小儿外科杂志、中华胃肠外科杂志现行作者须知及中华医学会官方稿件格式样例、中华消化外科杂志现行投稿须知（2026，图表双语题）](https://cs.medjournals.cn/cn/zhwzbjjyx/authors) |
| [中华医学会中文论著投稿稿（随文图表）](cma-inline-cn-research-submission) | Zotero 中文样式 | [中华医学会期刊投稿格式样例与各刊现行作者须知（含2025年8月《中华围产医学杂志》稿约及《中华骨科杂志》现行作者须知、2025年1月20日《中华行为医学与脑科学杂志》稿约及《中华眼底病杂志》华西现行投稿指南）、中华实验眼科杂志现行作者须知（含2025-12-27文字规范修订）、中华糖尿病杂志现行投稿稿约、中华耳鼻咽喉头颈外科杂志现行作者须知及2026年第6期、中华实用儿科临床杂志现行作者须知及2026年第3、11期](https://cs.medjournals.cn/cn/zhfckzz/authors) |
| [国家知识产权局软科学研究项目论证表](cnipa-soft-science-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [国家知识产权局办公室年度课题研究通知附件3](https://www.cnipa.gov.cn/art/2026/2/13/art_75_204678.html) |
| [煤田地质与勘探投稿论文](coal-geology-and-exploration-cn-submission) | `gb-t-7714-2025-numeric` | [《煤田地质与勘探》论文模板（2026年启用，2026年11月30日文件更新）](https://www.mtdzykt.com/xiazaizhongxin) |
| [CogSci 2027 完整会议论文](cogsci-2027-full-paper) | `apa` | [Cognitive Science Society 2027 full paper author kit](https://github.com/neilbramley/cogscisoc) |
| [史学集刊](collected-papers-of-history-studies-cn-submission) | `chicago-notes-bibliography` | [《史学集刊》编辑部投稿须知和引文注释要求](https://shxz.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《中国历史地理论丛》投稿稿](collections-of-essays-on-chinese-historical-geography-cn-submission) | Zotero 中文样式 | [《中国历史地理论丛》编辑部：投稿须知](https://zgld.cbpt.cnki.net/EditorCN/PromptPageInfo.aspx?c=1&t=v) |
| [科罗拉多矿业学院硕博学位论文](colorado-school-of-mines-thesis) | `ieee` | [Mines OGS Thesis Formatting Checklist, Spring 2025](https://graduatestudies.mines.edu/wp-content/uploads/sites/60/2025/04/Thesis-Formatting-Checklist_Mines_OGS_Spring-2025.docx) |
| [科罗拉多州立大学硕士及博士学位论文](colorado-state-graduate-thesis) | `apa` | [Colorado State University Graduate School: Organizing and Formatting Your Thesis and Dissertation](https://graduateschool.colostate.edu/thesis-dissertation/organizing-and-formatting-your-thesis-and-dissertation/) |
| [哥伦比亚大学 GSAS 博士学位论文](columbia-gsas-phd) | `apa` | [Columbia University GSAS Formatting Guidelines and Dissertation Template](https://www.gsas.columbia.edu/content/formatting-guidelines-and-dissertation-template) |
| [《财会通讯》投稿稿](finance-accounting-communication-cn-submission) | Zotero 中文样式 | [《财会通讯》官方稿约（2021-01-15）及2025年第17期刊样](https://www.cktx.net/CN/column/column170.shtml) |
| [中国传媒大学宁夏自考本科毕业论文](cuc-ningxia-self-study-thesis) | `gb-t-7714-2015-numeric` | [中国传媒大学宁夏高等教育自学考试本科毕业论文写作要求（实施细则附件一）](https://m.zikao365.com/ningxia/news/zh20211130103659.shtml) |
| [Community and Social Development Journal 英文投稿稿](community-and-social-development-journal-en-submission) | `apa` | [CSDJ author guidelines and research article template](https://so05.tci-thaijo.org/index.php/cmruresearch/Download) |
| [经济社会体制比较](comparative-economic-and-social-systems-cn-submission) | Zotero 中文样式 | [《经济社会体制比较》编辑部投稿须知](https://jjsh.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《计算机工程》2026 投稿](computer-engineering-submission) | Zotero 中文样式 | [《计算机工程》编辑部下载中心：2026年7月投稿模板、图形与参考文献规范](https://www.ecice06.com/CN/column/column33.shtml) |
| [《计算机科学》投稿稿](computer-science-jsjkx-cn-submission) | Zotero 中文样式 | [《计算机科学》编辑部投稿指南与所列 Word 模板](https://www.jsjkx.com/CN/column/column12.shtml) |
| [计算机辅助语言学习电子期刊](computer-assisted-language-learning-electronic-journal-en-submission) | `apa` | [CALL-EJ official manuscript Word template and review instructions](https://callej.org/index.php/journal/template) |
| [Comunicação Pública 英文投稿稿](comunicacao-publica-en-submission) | `apa` | [Comunicação Pública current submission guidelines and official Word manuscript template](https://journals.ipl.pt/cpublica/pt/about/submissions) |
| [康考迪亚大学硕博学位论文](concordia-university-graduate-thesis) | `apa` | [Concordia October 2026 Thesis Preparation Guide](https://www.concordia.ca/content/dam/sgs/docs/handbooks/thesispreparationguide.pdf) |
| [消费经济](consumer-economics-cn-submission) | `gb-t-7714-2015-author-date` | [《消费经济》编辑部体例模板（2025版）](https://xfjy.cbpt.cnki.net/journal/portal/xfjy/client/index) |
| [当代电影 投稿论文](contemporary-cinema-cn-submission) | Zotero 中文样式 | [《当代电影》2025年1月作者自校格式及2026年第3期刊文](https://sjc.bnu.edu.cn/docs/2026-05/919dde1aabfb4047958fa43ecfff31c1.pdf) |
| [《当代传播》投稿稿](contemporary-communication-cn-submission) | Zotero 中文样式 | [《当代传播》2025年第4期本刊声明（刊载内容转载）及历版投稿体例](https://www.eshukan.com/sci/scidisplayj.aspx?jid=8934) |
| [《当代经济管理》投稿稿](contemporary-economic-management-cn-submission) | `gb-t-7714-2015-numeric` | [《当代经济管理》编辑部现行投稿规范与模板](https://xscbzx.hgu.edu.cn/info/1054/1152.htm) |
| [《当代教育科学》投稿稿](contemporary-education-sciences-cn-submission) | Zotero 中文样式 | [编辑部《来稿格式规范》（2022年第8期、2025年版）与现行投稿平台](https://journal-sdjky.sdei.edu.cn/) |
| [《当代语言学》投稿稿](contemporary-linguistics-cn-submission) | Zotero 中文样式 | [《当代语言学》2022年第1期投稿稿约（2026年2月转载互证）](https://journal.yuanpingjia.com.cn/Journal/Details/13061) |
| [当代修辞学](contemporary-rhetoric-cn-submission) | `chicago-author-date` | [《当代修辞学》编辑部投稿须知暨稿件体例](https://xcxx.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《当代世界与社会主义》投稿稿](contemporary-world-and-socialism-cn-submission) | Zotero 中文样式 | [编辑部2024年第6期投稿须知、官方投稿指南](https://ddsj.cbpt.cnki.net/portal/journal/portal/client/paper/86765126a037f64aeb99fec2d44bd8dc) |
| [《文艺争鸣》投稿稿](contention-in-literature-and-art-cn-submission) | Zotero 中文样式 | [《文艺争鸣》2026年第5期投稿须知及官网详细稿约（万维书刊网转录）](https://eshukan.com/sci/scidisplayj.aspx?jid=9542&jtype=0) |
| [《控制与决策》投稿](control-and-decision-cn-submission) | Zotero 中文样式 | [《控制与决策》编辑部初稿和终稿模板](https://kzyjc.alljournals.cn/kzyjc/news/view/20161231030247369) |
| [《控制理论与应用》投稿稿](control-theory-applications-submission) | Zotero 中文样式 | [《控制理论与应用》投稿模板](https://jcta.alljournals.cn/cta_cn/ch/first_menu.aspx?parent_id=20070717102007001) |
| [Copernicus / EGU 期刊投稿稿](copernicus-egu-initial-manuscript) | `copernicus-publications` | [Copernicus Publications official manuscript preparation and Word template](https://publications.copernicus.org/for_authors/manuscript_preparation.html) |
| [CoRL 2026 会议论文](corl-2026) | `elsevier-with-titles` | [CoRL 2026 Instructions for Authors](https://2026.corl.org/contributions/instruction-for-authors) |
| [康奈尔大学研究生学位论文](cornell-graduate-thesis) | `apa` | [Cornell Graduate School: Formatting Requirements](https://gradschool.cornell.edu/academic-progress/degrees-fields/research-degree-requirements/thesis-dissertation/writing-your-thesis-dissertation/formatting-requirements/) |
| [中国博士后基金联合资助科研正文](cpsf-joint-fund-project-narrative) | `gb-t-7714-2015-numeric` | [中国博士后科学基金会正版联合资助申请书样式](https://www.chinapostdoctor.org.cn/prod-api/profile/info/fujian/20260105/02a7ea97-11ad-43e3-9cf7-41cb54c00f63.pdf) |
| [中国博士后科学基金特别资助申请书正文](cpsf-special-funding-project-narrative) | `gb-t-7714-2025-numeric` | [中国博士后科学基金会 2026 年资助指南附录一（PDF 71–74 页）](https://www.chinapostdoctor.org.cn/prod-api/profile/info/fujian/20260104/824e4553-1677-42f4-b39a-54c965adb668.pdf#page=94) |
| [重庆邮电大学本科毕业设计（论文）](cqupt-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [重庆邮电大学教务处与计算机学院 LaTeX 样式及附载校样](https://github.com/coding-tan/CQUPTtex/tree/2adbffba3180c89a8f977eaefbaa644638c04bc2) |
| [《低温与超导》投稿稿](cryogenics-and-superconductivity-cn-submission) | Zotero 中文样式 | [《低温与超导》官方投稿须知、参考文献著录要求（2020更新，2023-12-08现行网站）](https://dwyc.cbpt.cnki.net/portal/journal/portal/client/news/DWYC_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《CSEE Journal of Power and Energy Systems》常规稿](csee-jpes-en-regular-submission) | `ieee` | [CSEE JPES — Information for Authors](https://www.csee.org.cn/english/InformationForAuthors/) |
| [长沙理工大学课程设计说明书](csust-course-design-report) | `gb-t-7714-2015-numeric` | [长沙理工大学课程设计管理规定：附件1](https://www.csust.edu.cn/dq/info/1358/12739.htm) |
| [首都经济贸易大学华侨学院本科生实习（社会调查）报告](cueb-occ-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [华侨学院 2026 实习通知附件1及附件2](https://occ.cueb.edu.cn/jwtz/780d3d933156451aa8b7756939dfc598.htm) |
| [中央财经大学硕士与博士学位论文](cufe-graduate-thesis) | Zotero 中文样式 | [中央财经大学研究生院学位论文写作及格式规定](https://gs.cufe.edu.cn/info/1063/4053.htm) |
| [中央财经大学本科毕业论文（设计）](cufe-regular-undergraduate) | `china-national-standard-gb-t-7714-2015-author-date` | [中央财经大学 2026 维护版及随附全校本科格式要求](https://github.com/Tianyu-Tian/CUFE_Undergraduate_Template/tree/04a75052b698bde43d86819ade7294d4a36b6570) |
| [中国地质大学（北京）暑期社会实践调研报告](cugb-summer-social-practice-survey-report) | `gb-t-7714-2015-numeric` | [校方2026年暑期社会实践通知及附件4、5](https://bm.cugb.edu.cn/twx/c/2026-04-27/848662.shtml) |
| [中国地质大学（北京）科学研究院研究生学位论文开题报告](cugb-research-institute-graduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [科学研究院2026研究生开题通知附件3](https://cms.cugb.edu.cn/kxyjy/c/2026-10-16/859290.shtml) |
| [文物 投稿论文](cultural-relics-cn-submission) | Zotero 中文样式 | [《文物》2026年1期、11期出版社投稿说明及2026年第1期刊文](https://www.wenwu.com/newsinfo/11408572.html) |
| [纽约市立大学研究生中心硕博士学位论文](cuny-graduate-center-thesis) | `apa` | [CUNY Graduate Center Format Requirements, updated 2026-12-18; Manuscript Format Checklist December 2025 and February 2026 official Word sample](https://libguides.gc.cuny.edu/dissertations/format) |
| [中国石油大学（北京）克拉玛依校区青马班寒假调研实践报告](cupk-young-marxist-winter-survey-report) | `gb-t-7714-2015-numeric` | [克拉玛依校区团委寒假社会实践通知及附件2调研报告模板](https://www.cupk.edu.cn/gqt/c/2025-01-02/526340.shtml) |
| [Cureus 医学期刊投稿准备稿](cureus-medical-science-submission) | `cureus` | [Cureus Author Guide: Submitting an Article, Text Formatting, Subheaders, and References (accessed 2026-12-23)](https://www.cureus.com/author_guide/author-instructions/submitting-an-article) |
| [课程·教材·教法 投稿论文](curriculum-teaching-material-and-method-cn-submission) | `gb-t-7714-2015-numeric` | [人民教育出版社期刊投稿须知及参考文献规范（2025-01-01）；2026年第10期版式](https://www.pep.com.cn/bks/kcjcjf/201711/t20171129_1920922.shtml) |
| [大连海事大学研究生学位论文](dlmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学研究生院：研究生学位论文／毕业论文撰写规范](https://grs.dlmu.edu.cn/info/1146/6511.htm) |
| [大连海事大学数学系本科毕业论文](dlmu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [大连海事大学数学系本科毕业论文 LaTeX 模板和封面](https://github.com/XWEster97/DLMU-Bachelor-Thesis-Template/tree/812900a7452def1fd4b5a0759b52034b078ed50b) |
| [大连理工大学中文硕士学位论文](dlut-regular-masters-thesis) | `gb-t-7714-2015-numeric` | [大连理工大学学位论文格式规范](https://gs.dlut.edu.cn/info/1210/13916.htm) |
| [Daluang 图书馆与信息科学期刊投稿稿件](daluang-library-information-science-en-submission) | `apa` | [Daluang Author Guidelines and Article Template](https://journal.walisongo.ac.id/index.php/daluang/author-guideline) |
| [De Gruyter Brill 医学期刊投稿稿](de-gruyter-brill-medical-manuscript) | `vancouver` | [De Gruyter Brill official Medical Journal Manuscript Templates](https://www.degruyterbrill.com/publishing/for-authors/for-journal-authors/publish-your-article/manuscript-templates) |
| [德州科技职业学院继续教育学院毕业实习报告](dztvc-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [德州科技职业学院继续教育学院2024级成教专科毕业实习通知附件2（2026补考通知附件3同版）](https://www.dztvc.edu.cn/yx-bkjy/students/2026-09-15/14912.html) |
| [德州科技职业学院继续教育学院专科毕业论文](dztvc-continuing-vocational-thesis) | `gb-t-7714-2015-numeric` | [德州科技职业学院继续教育学院2024级高起专2026通知附件2毕业论文格式Word样张](https://www.dztvc.edu.cn/yx-bkjy/students/2026-09-15/14912.html) |
| [Dimensia 社会学研究期刊英文投稿](dimensia-jurnal-kajian-sosiologi-en-submission) | `apa` | [Dimensia Manuscript Template](https://journal.uny.ac.id/index.php/dimensia/manuscript-template) |
| [《中国远程教育》投稿稿](distance-education-in-china-cn-submission) | `apa` | [《中国远程教育》编辑部文稿写作规范](https://ddjy.cbpt.cnki.net/EditorHN/DownloadWebFiles.aspx?fid=309319e6-8f33-4960-a034-a2847d833aad) |
| [图书情报知识投稿论文](documentation-information-and-knowledge-cn-submission) | Zotero 中文样式 | [《图书情报知识》2021修订格式及2022年发布官方论文模板](https://dik.whu.edu.cn/jwk3/attached/file/20220513/20220513103120_373.pdf) |
| [东北财经大学高等学历继续教育本科毕业论文开题报告](dufe-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [东北财经大学高等学历继续教育本科毕业论文开题报告官方模板](https://sce.dufe.edu.cn/pages/wenzhang/2026-09-23_gaodeng-xueli-jixujiaoyu-biyelunwen-xiezuo-tongzhi.html) |
| [东北财经大学工商管理学院本科毕业论文](dufe-business-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [东北财经大学工商管理学院毕业论文工作通知与附件4、5](https://sba.dufe.edu.cn/content_101380.html) |
| [东北财经大学大学生创业项目立项申报书](dufe-undergraduate-entrepreneurship-project-application) | `gb-t-7714-2025-numeric` | [东北财经大学创新创业学院2027年度立项申报通知附件2、3](https://ies.dufe.edu.cn/content_102200.html) |
| [东北财经大学大学生创新训练项目立项申报书](dufe-undergraduate-innovation-training-application) | `gb-t-7714-2025-numeric` | [东北财经大学创新创业学院2027年度立项申报通知附件1](https://ies.dufe.edu.cn/content_102200.html) |
| [东莞理工学院实验报告](dgut-undergraduate-laboratory-report) | `gb-t-7714-2015-numeric` | [东莞理工学院教务部实验报告原表（A4双面）](https://jwb.dgut.edu.cn/info/1281/20291.htm) |
| [东莞理工学院普通本科毕业论文与实证调查报告](dgut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东莞理工学院本科毕业设计（论文）撰写规范](https://jwb.dgut.edu.cn/info/1221/19351.htm) |
| [上海张江数学研究院东华大学分院“数学+”开放课题科研正文](dhu-zhangjiang-mathematics-plus-open-research-narrative) | `gb-t-7714-2015-numeric` | [上海张江数学研究院东华大学分院“数学+”开放课题公告与正式申请书](https://maths.dhu.edu.cn/2026/1102/c23088a384054/page.htm) |
| [东华大学先进纤维材料全国重点实验室开放课题科研正文](dhu-advanced-fiber-open-research-narrative) | `gb-t-7714-2015-numeric` | [东华大学先进纤维材料全国重点实验室开放课题指南及中文Word附件](https://xxgk.dhu.edu.cn/2026/0727/c1482a379171/page.htm) |
| [东华大学本科教育教学改革项目申报书（专创融合）](dhu-entrepreneurship-integrated-undergraduate-teaching-reform-application) | `gb-t-7714-2025-numeric` | [东华大学专创融合教改立项通知附件2](https://news.dhu.edu.cn/2026/1103/c9188a427669/page.htm) |
| [东华大学研究生学位论文](dhu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东华大学研究生学位论文的格式要求、版权申明](https://gs.dhu.edu.cn/2015/0413/c9678a141061/page.htm) |
| [东华大学纺织学院本科毕业论文（设计）开题报告书](dhu-textile-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [东华大学纺织学院本科生文件下载·毕业论文（设计）开题报告书（2027届）](https://texcol.dhu.edu.cn/wxxzxgwj/list.htm) |
| [东华大学本科生毕业论文（设计）](dhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [东华大学本科毕业论文（设计）参考模版](https://jw.dhu.edu.cn/2026/1117/c9978a384714/page.htm) |
| [东华大学工会与妇女理论研究课题结题报告](dhu-union-women-research-final-report-2026) | `gb-t-7714-2025-numeric` | [东华大学工会理论研究会2026年度通知（三、申报与结题）](https://gh.dhu.edu.cn/2026/0303/c7874a371912/page.htm) |
| [《戏剧》（中央戏剧学院学报）投稿稿](drama-central-academy-cn-submission) | Zotero 中文样式 | [《戏剧》2025年第2期投稿须知（万维书刊网刊内原文转录）](https://eshukan.com/sci/scidisplayj.aspx?jid=9418) |
| [戏剧文学投稿稿](drama-literature-cn-submission) | Zotero 中文样式 | [《戏剧文学》2026年征稿启事与2025年第7期文章转载](https://eshukan.com/sci/scidisplayj.aspx?jid=9415&jtype=0) |
| [东北财经大学工商管理学院本科毕业论文（设计）开题报告](dufe-business-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届通知附件6 Word原样](https://sba.dufe.edu.cn/content_101380.html) |
| [杜克大学硕博学位论文](duke-graduate-thesis) | `apa` | [Duke Graduate School: thesis and dissertation preparation](https://gradschool.duke.edu/academics/theses-and-dissertations/) |
| [E&M Economics and Management 投稿稿](em-economics-and-management-liberec-en-submission) | `apa` | [E&M Economics and Management – Instructions and official author template](https://rizeni.ekonomie-management.cz/en/cms/review-process/paper-formatting-validity-confirmation) |
| [电化教育研究 投稿论文](electrified-education-research-cn-submission) | `gb-t-7714-2015-numeric` | [《电化教育研究》稿件撰写规范及2026年第10期刊文](https://aver.nwnu.edu.cn/CKFinderJava/userfiles/files/%E3%80%8A%E7%94%B5%E5%8C%96%E6%95%99%E8%82%B2%E7%A0%94%E7%A9%B6%E3%80%8B%E6%9D%82%E5%BF%97%E7%A8%BF%E4%BB%B6%E6%92%B0%E5%86%99%E8%A7%84%E8%8C%83.pdf) |
| [Early Childhood Education and Development Journal 投稿](early-childhood-education-and-development-journal-submission) | `apa` | [ECEDJ current author guidelines and official submission template (2026)](https://jurnal.uns.ac.id/ecedj/about/submissions) |
| [地学前缘投稿论文](earth-science-frontiers-cn-submission) | Zotero 中文样式 | [《地学前缘》官方投稿指南及2025网络首发实际样稿](https://www.earthsciencefrontiers.net.cn/CN/column/column6.shtml) |
| [东卡罗来纳大学水资源中心种子基金申请书](ecu-water-resources-center-seed-grant-proposal) | `apa` | [ECU Water Resources Center Seed Grants](https://water.ecu.edu/activities/seedgrants/) |
| [《华东经济管理》投稿稿](east-china-economic-management-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《华东经济管理》编辑部现行投稿规范与模板](https://hdjj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [华东师范大学学术学位论文](ecnu-academic-dissertation) | `china-national-standard-gb-t-7714-2015-note` | [华东师范大学研究生院学位论文基本格式](https://yjsy.ecnu.edu.cn/10/67/c42087a69735/page.htm) |
| [华东政法大学英文学位论文（硕士）](ecupl-english-masters-thesis) | `chicago-notes-bibliography` | [华东政法大学研究生学位论文形式要求](https://gs.ecupl.edu.cn/13407/list.htm) |
| [华东理工大学硕士和博士学位论文](ecust-graduate-thesis) | `gb-t-7714-2015-numeric` | [华东理工大学研究生学位论文撰写格式的统一要求](https://gschool.ecust.edu.cn/2016/1207/c12723a58972/page.htm) |
| [华东理工大学本科毕业论文（设计）](ecust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [华东理工大学本科生毕业论文格式规范及模板](https://jwc.ecust.edu.cn/2023/1128/c3975a163108/page.htm) |
| [东华理工大学高等学历继续教育本科毕业论文（设计）](ecut-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东华理工大学高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://jxjy.ecut.edu.cn/1b/60/c9322a138080/page.htm) |
| [东田纳西州立大学学位论文（APA标准格式）](east-tennessee-state-graduate-thesis) | `apa` | [ETSU Thesis and Dissertation Guide](https://oupub.etsu.edu/gradschool/etd/documents/etdguide.pdf) |
| [ECCV 2026 投稿稿](eccv-2026-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [ECCV 2026 official author template and guidelines](https://eccv.ecva.net/Conferences/2026/SubmissionPolicies) |
| [华东师范大学生态与环境科学学院本科毕业论文（设计）](ecnu-ecology-undergraduate-2027) | `china-national-standard-gb-t-7714-2015-numeric` | [生态与环境科学学院2027届本科生毕业论文（设计）工作细则](https://sees.ecnu.edu.cn/14/d1/c41127a791761/page.htm) |
| [《生态经济》中文投稿稿](ecological-economy-cn-submission) | `gb-t-7714-2015-numeric` | [《生态经济》编辑部投稿须知·稿件规范要求](https://stjj.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《计量经济学》论文投稿稿](econometrica-submission) | `econometrica` | [Econometric Society Econometrica author support and initial submission template](https://vtex-soft.github.io/texsupport.econometricsociety-ecta/) |
| [Economic Computation and Economic Cybernetics Studies and Research 投稿稿](economic-computation-and-economic-cybernetics-studies-and-research-en-submission) | `elsevier-with-titles-alphabetical` | [ECECSR Author Guidelines and Manuscript Template](https://ojs.ecocyb.ase.ro/index.php/ECOCYB/about/submissions) |
| [《经济地理》中文投稿稿](economic-geography-cn-submission) | `gb-t-7714-2015-numeric` | [《经济地理》编辑部2025版投稿须知](https://www.jjdl.com.cn/CN/column/column146.shtml) |
| [Economic Geology 投稿论文](economic-geology-en-submission) | `economic-geology` | [Economic Geology Instructions to Authors, 2026 (vol. 121, pp. 243–246)](https://www.segweb.org/Common/Uploaded%20Files/pdf/publications/economic-geology/Instructions-to-Authors.pdf) |
| [《经济学动态》投稿稿](economic-perspectives-cn-submission) | Zotero 中文样式 | [《经济学动态》官网投稿指南及2026年8月刊发文章体例、稿件样本](https://jjxdt.ajcass.com/#/detail?id=84821&channelId=11890) |
| [《经济研究》投稿](economic-research-journal-submission) | Zotero 中文样式 | [《经济研究》稿件体例要求](https://erj.ajcass.com/detail?id=158633&channelId=12815) |
| [《经济评论》投稿稿](whu-economic-review-cn-submission) | `gb-t-7714-2015-author-date` | [《经济评论》2026年刊内投稿须知转载及2026年第6期题录](https://eshukan.com/sci/scidisplayj.aspx?jid=4374&jtype=0) |
| [《经济纵横》投稿稿](economic-review-cn-submission) | `gb-t-7714-2025-numeric` | [《经济纵横》投稿须知](https://jjzh.cbpt.cnki.net/EditorB2N/PromptPageInfo.aspx?c=1&t=v) |
| [《经济科学》投稿稿](pku-economic-science-cn-submission) | Zotero 中文样式 | [北京大学《经济科学》刊用稿体例](https://www.oaj.pku.edu.cn/Journalx_jjkx/basicinfo/viewHtmlFile.action?id=23) |
| [《经济经纬》中文投稿稿](economic-survey-cn-submission) | `gb-t-7714-2025-author-date` | [《经济经纬》编辑部《论文投稿要点及规范提示》](https://jjjw.cbpt.cnki.net/portal/journal/portal/client/news/jjjw_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《经济理论与经济管理》投稿稿](economic-theory-and-business-management-cn-submission) | Zotero 中文样式 | [《经济理论与经济管理》2019年起版式要求（2020-09-17官网发布）](https://jjll.ruc.edu.cn/CN/column/item59.shtml) |
| [《经济学家》投稿稿](economist-swufe-cn-submission) | `gb-t-7714-2025-numeric` | [《经济学家》投稿指南及参考文献著录规范](https://jjxj.swufe.edu.cn/CN/column/column6.shtml) |
| [编辑之友 投稿论文](editorial-friend-cn-submission) | `gb-t-7714-2025-numeric` | [《编辑之友》2026年12月11日稿件格式基本规范及2026年第11期原刊](https://www.yeyulingfeng.com/a/1715694.html) |
| [教育与经济](education-and-economy-cn-submission) | Zotero 中文样式 | [《教育与经济》编辑部投稿须知](https://jyji.cbpt.cnki.net/EditorH3N/PromptPageInfo.aspx?c=1&t=v) |
| [《教育与职业》投稿稿](education-and-vocation-cn-submission) | `gb-t-7714-2015-numeric` | [《教育与职业》2025-09-05编辑部稿约及2026年第20期刊样](https://jyyz.cbpt.cnki.net/portal/journal/portal/client/news/JYYZ_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《教育科学》投稿稿](lnnu-education-science-cn-submission) | `gb-t-7714-2015-numeric` | [辽宁师范大学《教育科学》投稿指南](https://jykx.lnnu.edu.cn/CN/column/column9.shtml) |
| [《教育研究》投稿稿](educational-research-cnaes-cn-submission) | Zotero 中文样式 | [《教育研究》投稿须知和编辑部论文模板](https://jyyj.cnaes.edu.cn/post/2) |
| [教育研究与实验](educational-research-and-experiment-cn-submission) | Zotero 中文样式 | [《教育研究与实验》现行投稿须知](https://yjsy.cbpt.cnki.net/EditorHN/PromptPageInfo.aspx?c=1&t=v) |
| [Educational Technology & Society 投稿稿](ets-en-submission) | `apa` | [ET&S current Author Guidelines and official APA 7 Word manuscript](https://www.j-ets.net/author_guide) |
| [Eksponen 英文投稿模板](eksponen-journal-en-submission) | `apa` | [Eksponen official submission guide](https://jurnal.umko.ac.id/index.php/eksponen/about/submissions) |
| [电力建设](electric-power-construction-cn-submission) | `gb-t-7714-2025-numeric` | [《电力建设》编辑部论文格式模板及 Word 样本](https://www.cepc.com.cn/CN/column/column11.shtml) |
| [《电加工与模具》投稿稿](electromachining-and-mould-cn-submission) | `gb-t-7714-2015-numeric` | [《电加工与模具》官方投稿指南（2024-01-31）](https://djgu.cbpt.cnki.net/portal/journal/portal/client/news/djgu_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [电子元件与材料](electronic-components-and-materials-cn-submission) | `gb-t-7714-2025-numeric` | [《电子元件与材料》编辑部2026年投稿模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/dzal/media/web/2026/01/06/2026%E5%B9%B4%E7%94%B5%E5%AD%90%E5%85%83%E4%BB%B6%E4%B8%8E%E6%9D%90%E6%96%99%E6%8A%95%E7%A8%BF%E6%A8%A1%E6%9D%BF.doc) |
| [Electronic Journal of Differential Equations 研究论文投稿稿](electronic-journal-of-differential-equations-en-submission) | `elsevier-with-titles-alphabetical` | [EJDE — Instructions to Authors (AMS-LaTeX author format)](https://ejde.math.txstate.edu/i2authors.html) |
| [南京晓庄学院电子工程学院本科毕业设计（论文）](njxzc-electronics-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [2027届南京晓庄学院电子工程学院附件3：单面打印论文模板](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [南京晓庄学院电子工程学院本科毕业设计（论文）开题报告](njxzc-electronics-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [南京晓庄学院电子工程学院2027毕业设计工作安排附件8](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [eLife 投稿稿](elife-initial-manuscript) | `elife` | [eLife author guide and current LaTeX template](https://reviewer.elifesciences.org/author-guide/editorial-process) |
| [Elsevier CAS（双栏）](elsevier-cas-dc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier CAS（单栏）](elsevier-cas-sc) | `elsevier-harvard` | [Elsevier CAS official samples (CTAN)](https://ctan.org/pkg/els-cas-templates) |
| [Elsevier elsarticle 投稿稿](elsevier-elsarticle-preprint) | `american-mathematical-society-numeric` | [Elsevier LaTeX instructions and elsarticle author package](https://www.elsevier.com/researcher/author/policies-and-guidelines/latex-instructions) |
| [Emerald 期刊结构式摘要投稿稿](emerald-structured-journal-submission) | `emerald-harvard` | [Emerald journal manuscript requirements for structured abstracts, headings and tables](https://www.emeraldgrouppublishing.com/journal/cc) |
| [Emerging Technologies and Engineering Journal 英文投稿模板](emerging-technologies-and-engineering-journal-en-submission) | `ieee` | [ETeJ author guidelines](https://engiscience.com/index.php/etej/about/submissions) |
| [ENGINEERING Management 投稿稿](engineering-management-hep-en-submission) | `springer-basic-author-date` | [ENGINEERING Management – Instructions for Authors](https://link.springer.com/journal/42524/submission-guidelines) |
| [《工程力学》投稿稿](engineering-mechanics-cn-submission) | Zotero 中文样式 | [《工程力学》官方下载中心及参考文献书写规定](https://pubs-data.cstam.org.cn/lxqkw-upload/common/img/202112251413460.pdf) |
| [《工程塑料应用》投稿稿](engineering-plastics-application-cn-submission) | Zotero 中文样式 | [《工程塑料应用》官网投稿须知（现行）](https://www.epa1973.net/zh/info/12598/) |
| [Engineering Transactions](engineering-transactions-pan-en-submission) | `ieee` | [Engineering Transactions official author guidelines](https://et.ippt.gov.pl/index.php/et/author-guidelines) |
| [Engineering, Technology & Applied Science Research 投稿稿](engineering-technology-applied-science-research-en-submission) | `ieee` | [ETASR submission guidelines and current Live Template](https://www.etasr.com/index.php/ETASR/about/submissions) |
| [英文课程论文](english-coursework-paper) | `apa` | [The Open University: Formatting your assignment](https://help.open.ac.uk/formatting-your-assignment) |
| [中小学英语教学与研究投稿](english-teaching-research-notes-cn-submission) | Zotero 中文样式 | [《中小学英语教学与研究》论文格式要求（2022-02-26，官网现行）](https://etrn.ecnu.edu.cn/CN/column/item8.shtml) |
| [《企业经济》投稿稿](enterprise-economy-cn-submission) | Zotero 中文样式 | [《企业经济》投稿须知](https://quit.cbpt.cnki.net/EditorIN/PromptPageInfo.aspx?c=1&t=v) |
| [Entrepreneurial Business and Economics Review 投稿稿](entrepreneurial-business-and-economics-review-en-submission) | `apa-6th-edition` | [EBER – Author Guidelines and 2025 manuscript template](https://eber.uek.krakow.pl/index.php/eber/about/submissions) |
| [《环境科学》中文投稿稿](environmental-science-cn-submission) | `gb-t-7714-2015-numeric` | [《环境科学》征稿简则和图表格式要求](https://hjkx.ijournals.cn/hjkx/ch/common_item.aspx?parent_id=20060622000000001&menu_id=20060622000000001&is_three_menu=0) |
| [欧洲研究委员会概念验证基金研究申请书（Part B）](erc-proof-of-concept-part-b) | `apa` | [European Research Council Proof of Concept 2027 — Part B, application form v6.0](https://ec.europa.eu/info/funding-tenders/opportunities/docs/2021-2027/horizon/temp-form/af/af_he-erc-poc_en.pdf#page=19) |
| [苏黎世联邦理工学院 ETH 博士学位论文](eth-zurich-doctoral-thesis) | `apa` | [ETH Zurich Doctoral Thesis and Appendices 2–3](https://ethz.ch/students/en/doctorate/doctoral-thesis-examination.html) |
| [苏黎世联邦理工学院 CADMO 学位论文](eth-zurich-cadmo-thesis) | `springer-lecture-notes-in-computer-science-alphabetical` | [ETH Zürich CADMO: Thesis Template](https://cadmo.ethz.ch/education/thesis/template.html) |
| [民族研究 投稿论文](ethno-national-studies-cn-submission) | Zotero 中文样式 | [《民族研究》2026年2月投稿须知；2026年第3期刊文首页；2024年第4期正式刊文](https://www.tibetology.ac.cn/2026-02/23/content_43359063.htm) |
| [ETS TOEFL COE 科研资助申请书](ets-toefl-coe-research-proposal) | `apa` | [ETS TOEFL COE application instructions and official proposal Word template](https://www.ets.org/content/dam/ets-org/pdfs/toefl/toefl-coe-grant-proposal-template.docx) |
| [合肥大学优秀毕业设计（论文）概要](hfuu-excellent-thesis-digest) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：4.1 优秀毕业设计（论文）概要格式要求](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [《实验技术与管理》中文投稿稿](experimental-technology-and-management-cn-submission) | `gb-t-7714-2025-numeric` | [《实验技术与管理》编辑部2026年投稿模板](https://syjl.cbpt.cnki.net/portal/journal/portal/client/download/SYJL_a6ca31d7-fa4f-4f3d-a30c-bfb23189f0ea) |
| [《探索与争鸣》投稿稿](exploration-and-free-views-cn-submission) | Zotero 中文样式 | [《探索与争鸣》官网投稿须知及2026年第1期原刊样张](https://www.tsyzm.cn/CN/column/column6.shtml) |
| [爆炸与冲击投稿论文](explosion-and-shock-waves-cn-submission) | Zotero 中文样式 | [《爆炸与冲击》官网下载中心论文模板](https://www.bzycj.cn/news_list.htm?column=xiazaizhongxin) |
| [F1000Research 研究论文投稿稿](f1000research-research-article) | `f1000research` | [F1000Research current Research Article guidelines and Word template (2026-12-23)](https://f1000research-files.f1000.com/resources/Research_article_template.docx) |
| [巴西圣保罗州研究基金会公共政策研究项目完整提案](fapesp-public-policy-full-research-proposal) | `apa` | [FAPESP PPP — Normas vigentes; Anexo 1 — Roteiro do Projeto Completo](https://fapesp.br/files/upload/17811/anexo1roteiro2.pdf) |
| [Faraday Discussions 研究论文投稿稿](rsc-faraday-discussions-submission) | `royal-society-of-chemistry` | [Royal Society of Chemistry: Faraday Discussions article template](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/faraday-discussions) |
| [《饲料工业》试验研究论文投稿稿](feed-industry-cn-research-submission) | `gb-t-7714-2025-numeric` | [《饲料工业》编辑部：现行投稿模板](https://feed.cbpt.cnki.net/portal/journal/portal/client/news/ebf96f3af0d033753ffbfda3a4c1e899) |
| [电影艺术 投稿论文](film-art-cn-submission) | Zotero 中文样式 | [《电影艺术》2025年第2期征稿启事；2026年第2、4期公开刊文](https://eshukan.com/sci/scidisplayj.aspx?jid=9318&jtype=0) |
| [财贸经济 投稿稿](finance-and-trade-economics-cn-submission) | Zotero 中文样式 | [《财贸经济》投稿须知与下载中心](https://cmjj.ajcass.com/CommonBlock/SiteContentList?ChannelID=12767) |
| [《财会月刊》投稿稿](finance-and-accounting-monthly-cn-submission) | `gb-t-7714-2015-author-date` | [《财会月刊》投稿指南及作者信息表](https://ckyk.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《财政研究》中文投稿稿](finance-research-cn-submission) | Zotero 中文样式 | [《财政研究》编辑部投稿须知和体例要求](https://czyj.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [金融经济学研究 投稿论文](financial-economics-research-cn-submission) | `gb-t-7714-2015-author-date` | [《金融经济学研究》现行投稿须知及2024-09-30投稿模板入口](https://jiro.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《金融监管研究》投稿稿](financial-regulation-research-cn-submission) | Zotero 中文样式 | [《金融监管研究》官网（投稿须知、稿件格式规范）](https://jrjg.cbpt.cnki.net/WKB2/WebPublication/index.aspx?mid=jrjg) |
| [佛罗里达州立大学硕博学位论文](florida-state-university-graduate-thesis) | `apa` | [Florida State University Graduate School Formatting Guidelines & Requirements](https://gradschool.fsu.edu/current-students/thesis-treatise-and-dissertation/formatting-guidelines) |
| [佛罗里达理工学院硕博学位论文](florida-tech-graduate-thesis) | `apa` | [Florida Tech Thesis and Dissertation Process](https://www.fit.edu/office-of-graduate-programs/thesis-and-dissertation-process/) |
| [食品与发酵工业](food-and-fermentation-industries-cn-submission) | `gb-t-7714-2025-numeric` | [《食品与发酵工业》2026-09-20投稿模板及写作规范](https://spfx.cbpt.cnki.net/EditorC3N/PromptPageInfo.aspx?c=1&t=v) |
| [外交评论（外交学院学报） 投稿论文](foreign-affairs-review-cn-submission) | Zotero 中文样式 | [《外交评论》2025年1月修订注释体例及2026年刊文](https://wjxy.chinajournal.net.cn/wkh/WebPublication/index.aspx?mid=wjxy) |
| [《外国经济与管理》投稿稿](foreign-economics-and-management-cn-submission) | `gb-t-7714-2015-author-date` | [上海财经大学期刊社投稿指南与论文模板](https://wjgl.sufe.edu.cn/J/WJGL/Menu/32) |
| [《外国语文》中文投稿稿](sisu-foreign-language-and-literature-cn-submission) | `gb-t-7714-2015-author-date` | [四川外国语大学期刊社：《外国语文》投稿须知](https://qks.sisu.edu.cn/zlxz/55de7242dc0b4032aeb238ba293cb98d.htm) |
| [外语教学投稿论文](foreign-language-education-cn-submission) | Zotero 中文样式 | [《外语教学》官网现行投稿须知及正式刊物](https://teac.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [外语教学与研究 投稿论文](foreign-language-teaching-and-research-cn-submission) | Zotero 中文样式 | [《外语教学与研究》投稿须知（2025年第5期稿约与现行须知）；2026年第4期原刊实图](https://wjyy.publish.founderss.cn/zh/article/85699866/?viewType=HTML) |
| [《中小学外语教学》（中学篇）投稿稿](foreign-language-teaching-in-schools-secondary-cn-submission) | Zotero 中文样式 | [《中小学外语教学》（中学篇）稿件格式要求（2026-08-25）](https://flts.bnu.edu.cn/index.php/node/86) |
| [外语界 投稿论文](foreign-language-world-cn-submission) | Zotero 中文样式 | [上海外语教育出版社《外语界》2026年6月5日来稿要求及2026年第2期原刊](https://www.sflep.com/show-26-3-1.html) |
| [《外语与外语教学》投稿稿](foreign-languages-and-their-teaching-cn-submission) | Zotero 中文样式 | [《外语与外语教学》编辑部官方网站及2026年现刊](https://wywj.cbpt.cnki.net/WKA/WebPublication/index.aspx?mid=wywj) |
| [中国外语投稿](foreign-languages-in-china-cn-submission) | Zotero 中文样式 | [《中国外语》来稿要求（2024-01-12）](https://zgwe.cbpt.cnki.net/portal/journal/portal/client/news/zgwe_5bbf5485-1381-4f57-a889-da7ef80a3b54) |
| [《外国文学评论》投稿稿](foreign-literature-review-cn-submission) | Zotero 中文样式 | [《外国文学评论》官方投稿系统、2025年7月5日稿约及2026年现刊](https://literarycritik.ajcass.com/) |
| [外国文学研究投稿稿](foreign-literature-studies-cn-submission) | `modern-language-association` | [《外国文学研究》官方投稿平台及武汉大学图书馆稿约](https://lib.chinese.pku.edu.cn/journal/156496) |
| [森林工程](forest-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《森林工程》编辑部森林工程模板最新版](https://slgc.nefu.edu.cn/fileup/1006-8023/NEWS/20240627152939_NewsFile_73.pdf) |
| [《林业科学研究》投稿稿](forest-research-cn-submission) | Zotero 中文样式 | [《林业科学研究》论文写作格式模板2024版和稿件写作要求2024（官方2024-08-27下载中心现行版）](https://www.aeeisp.com/lykxyj/download-center) |
| [Forum Acusticum 2027 会议论文投稿稿](forum-acusticum-2027) | `ieee` | [Forum Acusticum 2027 official submission templates](https://acoustics27.com/index.php/paper-submission-to-forum-acusticum-2027-proceedings/) |
| [《世界经济与政治论坛》投稿稿](forum-of-world-economics-and-politics-cn-submission) | Zotero 中文样式 | [《世界经济与政治论坛》官方投稿须知及注释参考文献规范（2025年起修订）](https://www.jsass.org.cn/skzy/xsqk/sjjjyzz/tgxz/) |
| [《中国科技论坛》投稿稿](forum-on-science-and-technology-in-china-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《中国科技论坛》2026年投稿须知（编辑部官网信息转载）](https://www.eshukan.com/sci/scidisplayj.aspx?jid=318&jtype=0) |
| [佛山大学高等学历继续教育毕业实习鉴定表](fosu-continuing-graduation-internship-evaluation) | `gb-t-7714-2015-numeric` | [佛山大学2027届高等学历继续教育毕业实习通知：附件1通用鉴定表](https://www.fosu.edu.cn/chengjiao/gdxljxjy/jxgl/jwgz/29617.html) |
| [《会计之友》投稿稿](friends-of-accounting-cn-submission) | `gb-t-7714-2025-numeric` | [《会计之友》2026年第3期原刊（投稿格式依据官网现行GB/T 7714—2025稿件要求）](https://xbbjb.nau.edu.cn/sjyjjyj/article/pdf/20260203002) |
| [Frontiers Word 兼容 Letter 投稿版](frontiers-word-manuscript) | `frontiers` | [Frontiers official Word templates and author guidelines](https://www.frontiersin.org/Design/zip/Frontiers_Word_Templates.zip) |
| [《Frontiers of Computer Science》投稿稿](frontiers-of-computer-science-hep-word-en-submission) | `ieee` | [FCS — Author Guidelines and Word Manuscript Template](https://journal.hep.com.cn/fcs/EN/guidelines) |
| [Frontiers of Digital Education 投稿稿](frontiers-of-digital-education-en-submission) | `apa-6th-edition` | [Frontiers of Digital Education – Instructions for Authors](https://journal.hep.com.cn/fde/EN/guidelines) |
| [Frontiers 通用单栏投稿稿](frontiers-manuscript) | `frontiers` | [Frontiers author guidelines and official publication templates](https://www.frontiersin.org/guidelines/author-guidelines) |
| [FSE 研究论文单栏投稿稿](fse-acmsmall-research) | `association-for-computing-machinery` | [ACM FSE 2027 Research Track and official acmsmall submission format](https://conf.researchr.org/track/fse-2027/fse-2027-papers) |
| [复旦教育论坛](fudan-education-forum-cn-submission) | `gb-t-7714-2025-numeric` | [《复旦教育论坛》2026年8月编排规范](https://fef.fudan.edu.cn/wfdjyltwbpgf/list.htm) |
| [复旦大学夜大学本科毕业论文](fudan-cce-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [复旦大学终身教育学院夜大学2027年春季毕业论文安排、封套及正文规定](https://cce.fudan.edu.cn/10/97/c14015a790679/page.htm) |
| [复旦大学高等学历继续教育本科生毕业论文（设计）开题报告](fudan-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学高等学历继续教育本科生毕业论文（设计）开题报告官方模板](https://cce.fudan.edu.cn/28/0f/c14108a796687/page.htm) |
| [复旦大学博士／硕士学位论文（2026年6月版）](fudan-graduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [复旦大学博士、硕士学位论文规范（2026.06修订版）](https://gs.fudan.edu.cn/6b/9f/c2806a27551/page.htm) |
| [《复旦学报（医学版）》论著投稿稿](fudan-medical-sciences-regular-article-cn-submission) | `gb-t-7714-2025-numeric` | [《复旦学报（医学版）》编辑部投稿指南](https://jms.fudan.edu.cn/CN/column/column6.shtml) |
| [复旦大学护理学专升本自学考试毕业论文](fudan-nursing-selfstudy-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [复旦大学护理学专升本自学考试毕业论文官方模板](https://cce.fudan.edu.cn/28/0f/c14108a796687/page.htm) |
| [复旦大学本科毕业论文（数学科学学院）](fudan-undergraduate-math) | `chinese-gb7714-2005-numeric` | [复旦大学数学科学学院 2026 年毕业论文模板](https://math.fudan.edu.cn/2b/0d/c30360a666381/page.htm) |
| [复旦大学本科毕业论文／设计（未来信息创新学院）](fudan-undergraduate-fit) | `china-national-standard-gb-t-7714-2015-numeric` | [未来信息创新学院本科毕业论文（设计）格式规范要求及格式样例](https://fit.fudan.edu.cn/Data/View/5002) |
| [Fuji Technology Press 四刊 Word 投稿稿](fuji-technology-press-four-journals-word-en-submission) | `ieee` | [Fuji Technology Press — Author Guidelines and Word Manuscript Templates](https://www.fujipress.jp/jdr/dr-authors/) |
| [福建省教育科学规划课题重要事项变更申请表](fujian-education-science-planning-important-change) | `gb-t-7714-2025-numeric` | [福建省教育科学规划领导小组办公室2026年10月发布空白申请表](https://jyt.fj.gov.cn/ztzl/fjsjykxyjs/tzgg/202610/t20261026_7240451.htm) |
| [福建省教育科学规划课题设计与论证活页](fujian-education-science-planning-anonymous-rationale) | `gb-t-7714-2025-numeric` | [福建省教育科学规划2026年度课题及考试招生专项正式活页（同版）](https://iccs.fjnu.edu.cn/ec/1e/c6577a453662/page.htm) |
| [福建省教育系统哲学社会科学研究项目结项报告书](fujian-education-system-philosophy-social-science-final) | `gb-t-7714-2025-numeric` | [福建师范大学社科处2026年度项目结题通知附件2（福建省教育厅制）](https://iccs.fjnu.edu.cn/ec/2b/c6577a453675/page.htm) |
| [福建省民族与宗教事务厅科研项目课题论证活页](fujian-ethnic-religious-affairs-research-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [福建省民族与宗教事务厅2026招标科研项目通知及附件2](https://mzzjt.fj.gov.cn/xxgk/tzgg/202604/t20260402_7118893.htm) |
| [福建江夏学院普通本科文管类毕业论文（设计）](fjjxu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [福建江夏学院本科毕业论文（设计）工作管理办法（教务处当届通知附件2）](https://jwc.fjjxu.edu.cn/2026/1009/c2875a124008/page.htm) |
| [教育部福建师范大学基础教育课程研究中心开放课题结项审批书](fjnu-basic-curriculum-open-research-completion) | `gb-t-7714-2025-numeric` | [教育部福建师范大学基础教育课程研究中心2026年下半年结题通知附件4（202606修订版）](https://jybkczx.fjnu.edu.cn/fb/a2/c18143a457634/page.htm) |
| [福建师范大学协和学院本科毕业论文（设计）开题报告](fjnu-concord-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [福建师范大学协和学院2027届毕业论文（设计）工作资料](https://cuc.fjnu.edu.cn/jw/2026/0904/c796a44643/page.htm) |
| [福建师范大学研究生学位论文](fjnu-graduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学研究生院：研究生学位论文基本要求与书写格式（修订）](https://yjsy.fjnu.edu.cn/f5/dd/c4251a194013/page.htm) |
| [福建师范大学艺术硕士学位论文](fjnu-mfa-thesis) | `chicago-notes-bibliography` | [福建师范大学研究生院：艺术硕士规范与专业学位论文模板](https://yjsy.fjnu.edu.cn/15/76/c4249a71030/page.htm) |
| [福建师范大学本科毕业论文](fjnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [福建师范大学本科毕业论文（设计）工作手册与书写规范](https://jwc.fjnu.edu.cn/4f/92/c9648a413586/page.htm) |
| [福建省社科规划应用研究项目论证活页](fujian-social-sciences-applied-research-project-rationale) | `gb-t-7714-2025-numeric` | [仰恩大学科研处转2026年度福建省社会科学基金项目通知附件4](https://keyanchu.yeu.edu.cn/2025/1226/c1233a54247/page.htm) |
| [福建省社科规划基础研究项目论证活页](fujian-social-sciences-basic-research-project-rationale) | `gb-t-7714-2025-numeric` | [仰恩大学科研处转2026年度福建省社会科学基金项目通知附件2](https://keyanchu.yeu.edu.cn/2025/1226/c1233a54247/page.htm) |
| [福建省社会科学普及基地申报表](fujian-social-science-popularization-base-application) | `gb-t-7714-2025-numeric` | [福建江夏学院科研处，福建省社会科学普及基地申报附件1](https://kyc.fjjxu.edu.cn/2025/0818/c2549a114991/page.htm) |
| [福建理工大学学术学位研究生实践总结报告](fjut-academic-masters-practice-report) | `gb-t-7714-2025-numeric` | [福建理工大学研究生处官方Word：学术学位研究生实践总结报告](https://yjsc.fjut.edu.cn/2025/1015/c1415a259121/page.htm) |
| [福建理工大学硕士研究生学位论文中期检查表](fjut-masters-thesis-interim) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年正式通知：硕士研究生学位论文中期检查表Word原件](https://yjsc.fjut.edu.cn/2026/0911/c10165a271364/page.htm) |
| [福建理工大学硕士学位论文](fjut-masters-degree-thesis) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年硕士学位论文Word参考模板；2026-09送审通知附件1《格式及要求》](https://yjsc.fjut.edu.cn/2026/0331/c1406a265752/page.htm) |
| [福建理工大学硕士研究生学位论文开题报告](fjut-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [福建理工大学研究生处2026年正式通知：硕士研究生学位论文开题报告Word原件](https://yjsc.fjut.edu.cn/2026/1110/c10165a273438/page.htm) |
| [福建理工大学专业学位研究生实践活动资料册](fjut-professional-masters-practice-booklet) | `gb-t-7714-2025-numeric` | [福建理工大学研究生处官方Word：专业学位研究生实践活动资料册](https://yjsc.fjut.edu.cn/2025/1015/c1415a259124/page.htm) |
| [福建农业职业技术学院校外实习检查记录表](fjny-off-campus-internship-inspection-record) | `gb-t-7714-2015-numeric` | [福建农业职业技术学院教务处期初教学检查通知（附件6）](https://www.fjny.edu.cn/jwc/info/1147/3401.htm) |
| [福建省职业教育研究课题成果摘要](fujian-vocational-education-research-outcome-summary-2026) | `gb-t-7714-2025-numeric` | [福建省教育厅2026年职业教育研究课题结题通知附件4](https://jyt.fujian.gov.cn/ztzl/fjszyjsjyzx/tzgg/202607/t20260702_7170545.htm) |
| [《家具与室内装饰》投稿稿](furniture-interior-design-cn-submission) | Zotero 中文样式 | [《家具与室内装饰》官网投稿须知（版式参照2024年12月公开网络首发样稿）](https://jjzs.cbpt.cnki.net/EditorD2N/PromptPageInfo.aspx?c=1&t=v) |
| [福州市社会科学规划项目论证活页](fuzhou-social-science-planning-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [福州市社会科学界联合会2027年度社会科学规划项目申报公告论证活页](https://skc.fjnu.edu.cn/_upload/article/files/4a/ec/599070914b4097a4466dfd8cf909/39c39689-6278-4581-936e-af63ca77bdc2.doc) |
| [福州市社会科学规划项目申请书](fuzhou-social-science-planning-project-application) | `gb-t-7714-2025-numeric` | [福州市社会科学规划项目2027年度申报公告附件1](https://cuc.fjnu.edu.cn/kyb/2026/1210/c261a46731/page.htm) |
| [福州大学研究生学位论文（通用）](fzu-general-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [福州大学研究生学位论文规范、封面、声明及盲审要求（2026–2027学年第1批）](https://jgxy.fzu.edu.cn/info/1070/25474.htm) |
| [福州大学法学院硕士学位论文](fzu-law-school-master-thesis) | `china-national-standard-gb-t-7714-2015-note` | [福州大学法学院2026年9月硕士学位论文写作规范](https://law.fzu.edu.cn/fuzhoudaxuefaxueyuanshuoshixueweilunwenxiezuoguifan2026nian9yuexiudingban.pdf) |
| [《模糊系统与数学》研究稿](fuzzy-systems-mathematics-submission) | Zotero 中文样式 | [编辑部 2026 年 4 月征稿简则和编写格式规范](https://mohu.org/zh/%E5%BE%81%E7%A8%BF%E7%AE%80%E5%88%99) |
| [GB/T 7713.3 科技报告](gbt-7713-3-technical-report) | `gb-t-7714-2015-numeric` | [GB/T 7713.3—2014 科技报告编写规则](https://openstd.samr.gov.cn/bzgk/std/newGbInfo?hcno=E2BA32B0F5E570E5844A9E7E2D42393F) |
| [广东茂名农林科技职业学院高职毕业设计（论文）](gdafc-vocational-graduation-thesis) | `gb-t-7714-2015-numeric` | [广东茂名农林科技职业学院教务部：广茂农〔2023〕82号附件1、4](https://www.gdafc.edu.cn/jwb/info/1062/1160.htm) |
| [《GEMA Online Journal of Language Studies》投稿稿](gema-online-language-studies-en-submission) | `apa` | [GEMA Technical Guidelines and Style Sheet 2026](https://ejournal.ukm.my/gema/pages/view/tg) |
| [国家体育总局科技创新项目科研申报正文](gas-science-innovation-project-research-narrative) | `gb-t-7714-2025-numeric` | [国家体育总局2026年科技创新项目公告附件3研究正文及附表1–2](https://www.sport.gov.cn/kjs/n5081/c29583451/content.html) |
| [中文课程论文（通用）](chinese-general-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: modern-bnu-course-paper](https://typst.app/universe/package/modern-bnu-course-paper/) |
| [中文实验报告（通用）](chinese-general-laboratory-report) | `china-national-standard-gb-t-7714-2015-numeric` | [Typst Universe: semi-report](https://typst.app/universe/package/semi-report/) |
| [《地理研究》投稿与终审稿](geographical-research-cn-submission) | Zotero 中文样式 | [《地理研究》2026年最新论文模板及来稿规范](https://www.dlyj.ac.cn/CN/column/item199.shtml) |
| [《地理与地理信息科学》中文投稿稿](geography-and-geo-information-science-cn-submission) | `gb-t-7714-2015-numeric` | [《地理与地理信息科学》编辑部撰稿要求与论文模板](https://dlgt.cbpt.cnki.net/portal/journal/portal/client/download/dlgt_54253c13-816a-4cda-85b4-048f7444fa78) |
| [地理教学投稿](geography-teaching-cn-submission) | `chinese-gb7714-2005-numeric` | [《地理教学》投稿要求和格式规范（官网现行下载，版本号20140101）](https://dljx.ecnu.edu.cn/attached/file/20250406/20250406071246_64.pdf) |
| [Geophysical Journal International 投稿审稿稿](geophysical-journal-international-en-submission) | `geophysical-journal-international` | [Oxford Academic — Geophysical Journal International: Instructions to Authors](https://academic.oup.com/gji/pages/General_Instructions) |
| [乔治梅森大学硕博学位论文](george-mason-graduate-thesis) | `apa` | [George Mason UDTS All New Accessible Traditional Word Template, December 2026](https://udts.gmu.edu/udts-templates/) |
| [佐治亚南方大学硕博学位论文](georgia-southern-graduate-thesis) | `apa` | [Georgia Southern University 2026 ETD Manual](https://drive.google.com/file/d/1XF5-lhd0dzyFD508A1ARoTtz4oQm8TR4/view) |
| [佐治亚理工学院博士／硕士学位论文](georgia-tech-dissertation-thesis) | `apa` | [Georgia Tech Graduate Education — Word Thesis Template (July 2026)](https://grad.gatech.edu/sites/default/files/documents/gatechthesis_word_-_08262016.docx) |
| [《全球教育展望》投稿稿](global-education-cn-submission) | `gb-t-7714-2015-numeric` | [《全球教育展望》官方网站投稿指南及2025年第10期实刊](https://wgjn.cbpt.cnki.net/portal/journal/portal/client/news/wgjn_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [Global Nursing Insights 投稿稿](global-nursing-insights-en-submission) | `apa` | [Global Nursing Insights Author Guidelines and official research and title-page Word templates](https://dergipark.org.tr/en/pub/globnursinsights/writing-rules) |
| [安徽建筑大学艺术学院毕业实习报告](ahjzu-art-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [03-艺术学院毕业实习报告2024](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [南京晓庄学院电子工程学院毕业设计（论文）外文资料翻译](njxzc-electronics-undergraduate-literature-translation) | `china-national-standard-gb-t-7714-2015-numeric` | [2027届南京晓庄学院电子工程学院附件9：毕业设计（论文）外文资料翻译](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [格林沃尔基金会生命伦理研究基金意向书正文](greenwall-making-a-difference-loi-narrative) | `apa` | [Greenwall Foundation Making a Difference Spring 2027 RFP](https://greenwall.org/making-a-difference-grants/request-for-proposals-mad-spring-2027) |
| [广东省文化和旅游政策研究课题论证活页](guangdong-culture-tourism-policy-research-rationale) | `gb-t-7714-2025-numeric` | [广东省文化和旅游厅2026年度课题申报通知附件3](https://whly.gd.gov.cn/open_newggl/content/post_4840274.html) |
| [广东省文化和旅游公共服务研究课题申报书](guangdong-culture-tourism-public-service-application) | `gb-t-7714-2025-numeric` | [华南理工大学社会科学处2027–2028年度申报通知所附广东省文化和旅游厅附件2](https://www2.scut.edu.cn/socialsci/2026/1204/c19657a642105/page.htm) |
| [广东省哲学社会科学规划项目鉴定结项审批书（非系统项目）](guangdong-philosophy-social-sciences-planning-nonsystem-final) | `gb-t-7714-2025-numeric` | [广东财经大学科研部2026年度正式通知附件1](https://kyc.gdufe.edu.cn/2026/0414/c115a237359/page.htm) |
| [广东职业技术学院继续教育毕业综合实践报告（方案）](gdpt-continuing-vocational-comprehensive-practice-report) | `gb-t-7714-2015-numeric` | [广东职业技术学院继续教育学院2024级数字经济产业学院毕业综合实践通知与附件](https://www.gdpt.edu.cn/a_4/482) |
| [广东省哲学社会科学规划年度项目论证活页](guangdong-philosophy-social-sciences-annual-project-rationale) | `gb-t-7714-2025-numeric` | [华南理工大学社会科学处2027年度申报通知附件1：论证活页](https://www2.scut.edu.cn/socialsci/2026/0810/c19674a633377/page.htm) |
| [广东财经大学继续教育学院自考本科毕业论文（设计）开题报告](gdufe-continuing-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027年上半年自考本科毕业论文（设计）·附件5 开题报告模板](https://ae.gdufe.edu.cn/2026/1216/c4855a246845/page.htm) |
| [广东财经大学继续教育学院自考本科毕业论文（设计）](gdufe-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [2027年上半年自考本科毕业论文（设计）·附件4 格式要求及模板](https://ae.gdufe.edu.cn/2026/1216/c4855a246845/page.htm) |
| [广东财经大学理工类本科毕业论文（设计）](gdufe-stem-undergraduate-thesis) | Zotero 中文样式 | [教务处理工类本科毕业论文写作规范及格式模板](https://dlyhjjjxy.gdufe.edu.cn/2025/0515/c11532a219944/page.htm) |
| [广东财经大学本科生实习记录本](gdufe-undergraduate-internship-log) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.gdufe.edu.cn/2026/1020/c4133a244199/page.htm) |
| [广东财经大学本科毕业实习报告](gdufe-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [广东财经大学教务〔2026〕120号附件2：实习报告模板](https://jwc.gdufe.edu.cn/2026/1020/c4176a244199/page.htm) |
| [广东工业大学本科毕业设计（论文）](gdut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广东工业大学本科生毕业设计（论文）格式规范及样张](https://jwc.gdut.edu.cn/__local/7/47/04/DE5863E84842A35904A682C2BBC_FB62B53E_3ADEF2.pdf#page=16) |
| [广东省青少年研究共建课题论证活页](guangdong-youth-research-joint-project-rationale) | `gb-t-7714-2025-numeric` | [团省委2026年度申报通知附件3（华南师范大学团委转发）](https://youth.scnu.edu.cn/announce/2026/0922/19287.html) |
| [广西艺术学院硕士学位论文](gxau-masters-thesis) | Zotero 中文样式 | [广西艺术学院硕士研究生学位论文格式要求及附件](https://yjsc.gxau.edu.cn/yjspy/xwlw/content_189687) |
| [广西教育科学规划课题结题申请书](guangxi-education-science-planning-project-final-application) | `gb-t-7714-2025-numeric` | [广西师范大学2026年下半年结题通知附件4](https://www.gxnu.edu.cn/2026/0920/c4327a350113/page.htm) |
| [广西民族研究 投稿论文](guangxi-ethnic-studies-cn-submission) | `gb-t-7714-2015-numeric` | [《广西民族研究》2025年12月2日投稿须知及2025年第6期原刊首页](https://eshukan.com/sci/scidisplayj.aspx?jid=13428&jtype=0) |
| [广西人文社会科学发展研究中心项目鉴定结项审批书](guangxi-humanities-social-sciences-center-project-final) | `gb-t-7714-2025-numeric` | [广西文科中心2026年下半年项目结题通知附件1](https://www.gxnu.edu.cn/2026/0817/c4327a348388/page.htm) |
| [广西“四新”研究与实践项目结题申请表](guangxi-new-disciplines-research-practice-final-application) | `gb-t-7714-2025-numeric` | [广西师范大学2026年自治区级“四新”项目结题通知附件3](https://www.gxnu.edu.cn/2026/1215/c1441a355531/page.htm) |
| [广西师范大学图书情报研究生学位论文选题报告](gxnu-mlis-masters-thesis-proposal) | Zotero 中文样式 | [广西师范大学图书情报研究所2026年学位论文开题报告附件3](https://mlis.gxnu.edu.cn/2026/0508/c10530a341629/page.htm) |
| [广西哲学社会科学研究年度课题论证活页](guangxi-philosophy-social-science-annual-project-rationale) | `gb-t-7714-2025-numeric` | [广西哲学社会科学工作办公室2026年年度课题申报公告附件2](https://gxskjj.myclub2.com/content/index/3a220f06-b2e5-5f9c-a694-e195dac3c6f5) |
| [广西大学研究生学位论文](gxu-graduate-thesis) | `china-national-standard-gb-t-7714-2025-numeric` | [广西大学研究生手册暨导师手册（2026版）](https://yjsc.gxu.edu.cn/info/1054/4936.htm) |
| [广西科技大学普通本科毕业设计（论文）](gxust-regular-undergraduate-thesis) | Zotero 中文样式 | [科大教发〔2024〕32号 本科毕业设计（论文）规范](https://www.gxust.edu.cn/__local/2/F1/AC/A9347782250547D27D7030D44E1_9DAAA7FF_3541DF.pdf#page=1) |
| [广西大学本科毕业设计（论文）](gxu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [广西大学本科生毕业设计（论文）基本规范要求](https://jwc.gxu.edu.cn/info/1418/3006.htm) |
| [广西职业教育教学改革研究项目论证活页](guangxi-vocational-education-teaching-reform-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [桂教职成〔2026〕10号附件2（广西工程职业学院转发）](https://www.gxgcedu.com/jxjg/jwc/notices/2026-05-08/8546.html) |
| [广州城市理工学院课程论文](gcut-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.gcut.edu.cn/2026/0828/c2235a213872/page.htm) |
| [广州商学院高等学历继续教育本科毕业论文](gcc-continuing-education-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广州商学院继续教育学院2027届毕业论文规范及正文参考模板（附件2）](https://cec.gcc.edu.cn/tzgg/ac285984222e4170b980e8e6c2fbcede.htm) |
| [广州商学院高等学历继续教育本科毕业论文（设计）开题报告](gcc-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [广州商学院高等学历继续教育本科毕业论文（设计）开题报告官方模板](https://cec.gcc.edu.cn/tzgg/ac285984222e4170b980e8e6c2fbcede.htm) |
| [广州商学院实验报告册](gcc-experiment-report-booklet) | `china-national-standard-gb-t-7714-2015-numeric` | [教务处公开附件5实验报告模板](https://jxc.gcc.edu.cn/sjjxyxqhz/sysxjx/5b292ec9c9f54907b4642b5d5cf5cd61.htm) |
| [广州市教育科学规划重点课题论证活页](guangzhou-education-science-key-project-rationale) | `gb-t-7714-2025-numeric` | [广州市教育局2027年度申报通知附件6](https://jyj.gz.gov.cn/gk/zfxxgkml/bmwj/qtwj/content/post_10942011.html) |
| [广州华立学院本科毕业实习报告书](hualixy-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [广州华立学院教务处2027届校外实习附件5手册·附表E](https://www.hualixy.edu.cn/jwc/tzgg/content_78818) |
| [广州华立学院本科生毕业论文（设计）](hualixy-undergraduate-thesis) | Zotero 中文样式 | [广州华立学院本科生毕业论文（设计）书写格式](https://www.hualixy.edu.cn/upload/jwc/contentmanage/article/file/2025/11/6dbde/202511111016539902.pdf#page=14) |
| [广州大学硕士及博士学位论文](gzhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://yjsy.gzhu.edu.cn/jjy_files/xw5.pdf) |
| [广州大学普通本科毕业论文（设计）](gzhu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [广州大学官方排版规范](https://maths.gzhu.edu.cn/info/1197/4281.htm) |
| [贵州省教育厅思想政治教育研究课题论证活页](guizhou-education-department-ideological-education-research-rationale) | `gb-t-7714-2025-numeric` | [贵州省教育厅2027年度思想政治教育研究课题论证活页（贵州大学官方通知附件3）](https://hss.gzu.edu.cn/_upload/article/files/b9/fa/0020911244b291bdb529765c5b8e/3067af1d-9797-4445-9f8f-42408c665a9c.docx) |
| [贵州省教育厅思想政治教育研究课题申报书](guizhou-education-department-ideological-education-research-application) | `gb-t-7714-2025-numeric` | [贵州大学人文社科处2026年12月7日转发2027年度申报通知附件2](https://hss.gzu.edu.cn/2026/1207/c1317a283424/page.htm) |
| [《贵州民族研究》投稿稿](guizhou-ethnic-studies-cn-submission) | `gb-t-7714-2015-numeric` | [《贵州民族研究》官方投稿须知（现行网站）](https://gzny.cbpt.cnki.net/EditorCN/PromptPageInfo.aspx?c=1&t=v) |
| [贵州轻工职业技术学院毕业设计（论文）](gzqy-graduation-design) | `gb-t-7714-2015-numeric` | [贵州轻工职业技术学院毕业设计论文维护版](https://typst.app/universe/package/community-gzqy-thesis/) |
| [贵州民族大学继续教育本科毕业论文](gzmu-adult-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [贵州民族大学2026秋季论文评审通知附件1：毕业论文规范化要求](https://gzxy.gzmu.edu.cn/xljy/jxgl/content_87596) |
| [贵州省哲学社会科学规划年度课题论证活页](guizhou-philosophy-social-sciences-annual-project-rationale) | `gb-t-7714-2015-numeric` | [贵州省2026年哲学社会科学规划年度课题论证活页（贵州大学同次申报通知附件3）](https://hss.gzu.edu.cn/_upload/article/files/bc/fe/5acfa4dc424c9aeb066bd51419da/c22198d6-0907-49fd-a960-33992bfe86f1.docx) |
| [贵州大学普通本科毕业论文（设计）](gzu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [贵州大学本科生毕业论文（设计）撰写规范](https://aa.gzu.edu.cn/2025/0425/c795a249292/page.htm) |
| [广州城建职业学院信息工程学院教学资源检查评价表](gzccc-ite-teaching-resource-evaluation) | `gb-t-7714-2015-numeric` | [广州城建职业学院城建信工教〔2025〕6号附件2](https://xxgc.gzccc.edu.cn/__local/B/15/0F/A87526E0CA320EB7BA456994CC8_AD88E750_3775F.pdf#page=10) |
| [海南省高等学校科学研究项目论证活页](hainan-university-research-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [琼教高〔2026〕106号同次高校通知附件8论证活页](https://kyc.hntbc.edu.cn/2026_11/10_15/content-25978.html) |
| [海南省高校教改与科研项目结题报告书](hainan-university-research-project-final) | `gb-t-7714-2025-numeric` | [琼教高〔2026〕95号附件2：结题报告书](https://kyc.sanyau.edu.cn/2026/1105/c1320a460664/page.htm) |
| [海南师范大学本科毕业论文（设计）](hainnu-undergraduate-thesis) | Zotero 中文样式 | [本科毕业论文（设计）管理办法（2024年修订）附件13–14](https://f.hainnu.edu.cn/2025/0115/20250115112512793.pdf#page=36) |
| [海南师范大学本科毕业论文（设计）开题报告](hainnu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [海南师范大学本科毕业论文（设计）管理办法（2024年修订）附件5](https://f.hainnu.edu.cn/2025/0115/20250115112512793.pdf) |
| [海南省哲学社会科学规划课题论证活页正文](hainan-philosophy-social-sciences-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [海南省社科联2026年度申报通知附作者论证活页（三亚学院转载附件2）](https://kyc.sanyau.edu.cn/2026/0108/c1320a409840/page.htm) |
| [海南热带海洋学院外语类英语本科毕业论文](hntou-english-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件6、16](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院新工科、新农科、新文科研究与实践项目申报书](hntou-new-disciplines-research-practice-application) | `gb-t-7714-2025-numeric` | [海南热带海洋学院2027年度教改通知附件5](https://jwc.hntou.edu.cn/jwtz/202612/t20261201_108094.html) |
| [海南热带海洋学院体美劳教育教学改革研究与实践项目申报书](hntou-physical-art-labor-education-reform-application) | `gb-t-7714-2025-numeric` | [海南热带海洋学院2027年度教改通知附件6](https://jwc.hntou.edu.cn/jwtz/202612/t20261201_108094.html) |
| [海南热带海洋学院教育教学改革研究项目申请书正文](hntou-teaching-reform-project-application) | `gb-t-7714-2025-numeric` | [海南热带海洋学院教务处2027年度教改通知附件4](https://jwc.hntou.edu.cn/jwtz/202612/t20261201_108094.html) |
| [海南热带海洋学院艺术类本科毕业设计说明书](hntou-arts-undergraduate-design-portfolio) | `gb-t-7714-2015-numeric` | [海南热带海洋学院教务处2027届毕业设计通知附件17](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院本科毕业论文（设计）](hntou-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件6、14、15](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院本科毕业设计（论文）中期报告](hntou-undergraduate-interim-report) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件5](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南热带海洋学院本科毕业设计（论文）开题报告](hntou-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [教务处：2027届本科毕业论文（设计）指导工作通知·附件4](https://jwc.hntou.edu.cn/jwtz/202610/t20261010_106672.html) |
| [海南大学硕士、博士学位论文](hainanu-graduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学研究生学位论文撰写规范（修订）](https://gs.hainanu.edu.cn/__local/0/8B/C8/0541134A995A9BF2E36CF0819B6_5FD8A57D_2507F2.pdf) |
| [海南省高等学校科学研究项目申请书](hainan-university-research-project-application) | `gb-t-7714-2025-numeric` | [三亚学院科研处2027年度当前征集附件2](https://kyc.sanyau.edu.cn/2026/1110/c1320a460826/page.htm) |
| [海南大学自学考试本科毕业论文](hainanu-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [海南大学继续教育学院：毕业论文（设计）排版打印格式](https://hd.hainanu.edu.cn/jxjy/info/1017/1488.htm) |
| [海南科技职业大学期中教学检查教师自查报告](hvust-teaching-midterm-self-audit-report) | `gb-t-7714-2015-numeric` | [海南科技职业大学2026—2027学年第一学期期中教学检查通知（附件1）](https://www.hvust.edu.cn/news/newsDetail/32517) |
| [海洋学报（中文版）投稿](haiyang-xuebao-cn-submission) | Zotero 中文样式 | [《海洋学报》2026-07-01投稿要求及2026年第1期版式](https://www.hyxbocean.cn/news/xinxigonggao/4d6b2f54-bf1e-4f70-9faa-c518a329c980.htm) |
| [杭州电子科技大学研究生学位论文](hdu-graduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学研究生学位论文格式要求及2027年学位申请附件](https://grs.hdu.edu.cn/2026/1125/c13270a303193/page.htm) |
| [杭州电子科技大学信息工程学院财会与工商管理类本科毕业论文](hziee-management-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [杭州电子科技大学信息工程学院2027届毕业设计（论文）附件1：财会系、工管系毕业论文模板](https://www.hziee.edu.cn/jwc/2026/0624/c335a31278/page.htm) |
| [杭州电子科技大学信息工程学院理工类本科毕业设计](hziee-stem-undergraduate-design) | `gb-t-7714-2015-numeric` | [杭州电子科技大学信息工程学院2027届毕业设计（论文）附件1：理工类专业毕业设计模板](https://www.hziee.edu.cn/jwc/2026/0624/c335a31278/page.htm) |
| [杭州电子科技大学圣光机学院本科毕业论文（设计）](hdu-itmo-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://itmo.hdu.edu.cn/2026/0520/c12472a295625/page.htm) |
| [杭州电子科技大学会计学院本科毕业论文（设计）](hdu-accounting-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://acc.hdu.edu.cn/2025/1027/c12799a286850/page.htm) |
| [杭州电子科技大学继续教育学院本科毕业论文](hdu-continuing-education-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [杭州电子科技大学论文规范及当届官方模板](https://con.hdu.edu.cn/2026/1013/c12585a301404/page.htm) |
| [杭州师范大学课程考核论文](hznu-undergraduate-course-paper) | `gb-t-7714-2015-numeric` | [杭州师范大学生命与环境科学学院期末通知及附件3内课程论文考核格式](https://cls.hznu.edu.cn/c/2026-11-19/3222160.shtml) |
| [哈尔滨工程大学学术硕博学位论文](hrbeu-academic-graduate-thesis) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学研究生学位论文撰写规范](https://yjsy.hrbeu.edu.cn/2026/0122/c11369a345500/page.htm) |
| [哈尔滨工程大学继续教育与自考本科毕业论文](hrbeu-continuing-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育学士学位论文撰写规范](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [哈尔滨工程大学高等学历继续教育本科毕业论文（设计）开题报告与任务书](hrbeu-continuing-undergraduate-proposal-assignment) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工程大学高等学历继续教育本科毕业论文（设计）开题报告与任务书官方模板](https://heucfe.hrbeu.edu.cn/2026/0924/c13301a352520/page.htm) |
| [哈尔滨工程大学普通本科毕业论文](hrbeu-regular-undergraduate) | `gb-t-7714-2015-numeric` | [哈尔滨工程大学本科撰写规范与本科 LaTeX 参考版式](https://github.com/Li-Wenhui/HeuThesis/tree/001958a57847d43d2cf486f33ccc48e72a10ba41) |
| [哈尔滨工程大学寒假“返家乡”社会实践调研报告](hrbeu-winter-homecoming-team-research-report) | `gb-t-7714-2015-numeric` | [启航网 2026 年寒假社会实践通知，相关附件2](https://qihang.hrbeu.edu.cn/2026/0114/c959a345348/page.htm) |
| [哈尔滨工业大学人文社科类博士学位论文](hit-doctor-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨工业大学人文社科类硕士学位论文](hit-master-humanities) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（人文社科类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨工业大学机电工程学院硕士学位开题报告](hit-sme-masters-proposal-2026) | Zotero 中文样式 | [哈尔滨工业大学机电工程学院硕士学位开题报告模板（2026）](https://sme.hit.edu.cn/2023/0905/c17970a332234/page.htm) |
| [哈尔滨工业大学机电工程学院研究生课程论文（报告）](hit-sme-graduate-course-paper) | `gb-t-7714-2015-numeric` | [哈尔滨工业大学机电工程学院研究生课程考试（核）工作要点附件8（课程论文、报告）](https://sme.hit.edu.cn/2026/1210/c18444a409166/page.htm) |
| [哈尔滨工业大学理工类博士学位论文](hit-doctor-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨工业大学理工类硕士学位论文](hit-master-stem) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨工业大学研究生学位论文写作指南（理工类）](https://hitgs.hit.edu.cn/2025/0331/c17546a365618/page.htm) |
| [哈尔滨医科大学硕士及博士学位论文](hrbmu-graduate-thesis) | Zotero 中文样式 | [哈尔滨医科大学研究生学位论文撰写指南与当期答辩通知](https://yjsy.hrbmu.edu.cn/info/1030/3555.htm) |
| [哈尔滨理工大学高等学历继续教育本科毕业论文（设计）](hrbust-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨理工大学高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://jxjy.hrbust.edu.cn/2026/1202/c110a109846/page.htm) |
| [哈尔滨理工大学高等学历继续教育本科毕业论文任务书与开题报告](hrbust-continuing-undergraduate-project-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [哈尔滨理工大学高等学历继续教育本科毕业论文任务书与开题报告官方模板](https://jxjy.hrbust.edu.cn/2026/1202/c110a109846/page.htm) |
| [湖南应用技术学院本科毕业设计（论文）](hatu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖南应用技术学院教务处：本科毕业设计（论文）撰写规范及参考格式](https://jwc.hatu.edu.cn/main/upload/202510/16/202510161721102342.pdf#page=33) |
| [湖南应用技术学院本科开题报告书](hatu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南应用技术学院教务处：毕业设计（论文）工作手册附件5](https://jwc.hatu.edu.cn/main/upload/202510/16/202510161721102342.pdf#page=47) |
| [湖北经济学院法商学院外语本科学位论文](hbfs-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [湖北经济学院法商学院文法系正式论文模板，附件7](https://www.hbfs.edu.cn/wyx/81/48/c6864a360776/pagem.htm) |
| [湖北经济学院法商学院外语本科开题报告书](hbfs-english-undergraduate-proposal) | `gb-t-7714-2015-author-date` | [湖北经济学院法商学院文法系2026附件3、4](https://www.hbfs.edu.cn/wyx/81/48/c6864a360776/pagem.htm) |
| [湖北经济学院法商学院普通本科毕业论文（设计）](hbfs-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖北经济学院法商学院本科毕业论文规范（通用版）及附件2、3、6](https://www.hbfs.edu.cn/jwjx/7d/9c/c4364a359836/pagem.htm) |
| [湖北经济学院法商学院毕业实习报告](hbfs-internship-report) | `gb-t-7714-2015-numeric` | [湖北经济学院法商学院文法系：2027届毕业实习附件2](https://www.hbfs.edu.cn/wyx/be/fb/c6864a376571/pagem.htm) |
| [河北省教育科学规划课题设计论证活页](hebei-education-science-planning-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [2026年度河北省教育科学十五五规划非重大课题申报通知及活页](https://www.sjzc.edu.cn/columns/cbf99fe3-63cd-495c-b0de-9a6d40737f68/202609/18/0d7a136e-747e-4508-98a7-e25223c85846.html) |
| [河北省高校党建研究课题结题研究报告](hebei-university-party-building-final-research-report-2026) | `gb-t-7714-2015-numeric` | [2025年度河北省高校党建课题结题及2026年度课题申报的通知：一（三）2](https://zzb.xttc.edu.cn/info/1581/2651.htm) |
| [河北省人力资源社会保障研究课题论证活页](hebei-human-resources-social-security-research-anonymous-rationale-2026) | `gb-t-7714-2015-numeric` | [河北省人力资源和社会保障厅2026年申报通知·附件3](https://mzxy.hebtu.edu.cn/a/2026/09/07/75334FF37BB94A158071176067D2BAB1.html) |
| [河北机电职业技术学院毕业设计（论文）答辩委员会评语](hbjd-vocational-thesis-defense-board-comment) | `gb-t-7714-2015-numeric` | [河北机电职业技术学院院教〔2021〕27号《毕业设计（论文）工作管理规定》附件4](https://jwc.hbjd.edu.cn/__local/C/F4/F5/CC3F1B85A5A704A7D7B748F5DE3_EB45FA5F_7B408.pdf#page=47) |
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
| [黑龙江省哲学社会科学研究规划项目课题论证活页](heilongjiang-social-sciences-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026年黑龙江省社科规划年度项目附件4、专题项目附件2（齐齐哈尔医学院转发）](https://www.qmu.edu.cn/2026/0407/c726a204373/page.htm) |
| [黑龙江省博士后择优资助申报项目科研正文](heilongjiang-postdoctoral-selected-funding-narrative) | `gb-t-7714-2015-numeric` | [黑龙江省2026年博士后择优资助通知附件1](https://postdoctor.hrbeu.edu.cn/2026/0924/c3106a352514/page.htm) |
| [河南农业大学植物保护学院农业纳米技术课程论文](henau-plant-protection-course-paper) | `gb-t-7714-2015-numeric` | [河南农业大学植物保护学院《农业纳米技术考核大纲》附录2（纸内第493页）](https://zhibao.henau.edu.cn/uploads/soft/231008/1-23100R03K1.pdf#page=494) |
| [河南农业大学本科学位论文](henau-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南农业大学：本科学位论文撰写格式、打印要求](https://xinxi.henau.edu.cn/__local/F/3D/58/1C05BDFF599E61D79D1E357F3BA_96B29535_9D85F.pdf?e=.pdf#page=1) |
| [河南省教育对外开放研究课题立项申请书](henan-education-opening-research-project-application) | `gb-t-7714-2025-numeric` | [焦作师范高等专科学校转发2027年河南省教育厅正式附件1](https://www.jzsz.edu.cn/2026/0930/c40a53452/page.htm) |
| [河南省教育对外开放研究课题论证活页](henan-education-opening-research-project-rationale) | `gb-t-7714-2025-numeric` | [河南省教育厅教办外〔2026〕267号附件2](https://www.jzsz.edu.cn/2026/0930/c40a53452/page.htm) |
| [河南省教育科学规划一般课题设计论证活页](henan-education-planning-general-project-design-rationale) | `gb-t-7714-2015-numeric` | [河南省教育厅办公室教办教科〔2026〕62号，附件2](https://jtj.pds.gov.cn/upload/files/2026/3/7bcc683c74c0490ca5d02971dc1f3f0d.pdf) |
| [河南省教育科学规划重点课题设计论证活页](henan-education-planning-key-project-design-rationale) | `gb-t-7714-2015-numeric` | [河南省教育科学规划2027年度重大、重点课题申报通知同次真件](https://www.zbu.edu.cn/kyc/2026/0710/c979a113426/page.htm) |
| [河南省教育科学规划重大课题投标书科研正文](henan-education-planning-major-project-bid-narrative) | `gb-t-7714-2015-numeric` | [河南省2027教育科学规划重大课题投标书原件](https://www.zbu.edu.cn/kyc/2026/0710/c979a113426/page.htm) |
| [河南省教育科学规划课题结项研究报告](henan-education-science-project-final-research-report-2026) | `gb-t-7714-2025-numeric` | [河南省教育厅2026年课题结项通知附件2研究报告格式](https://jtj.pds.gov.cn/upload/files/2026/4/ba01d6abe0e155699b81ca14304aa90e.pdf#page=17) |
| [河南林业职业学院商务学院专业考察教学实习计划表](hnfvc-business-field-inspection-internship-plan) | `gb-t-7714-2015-numeric` | [河南林业职业学院商务学院教学实习计划表（专业考察）](https://hnfvc.edu.cn/swxy/xzzx/jxgl/content_23028) |
| [河南省普通高校就业创业课题结项研究报告](henan-college-employment-entrepreneurship-final-research-report-2026) | `gb-t-7714-2015-numeric` | [教办学〔2026〕281号附件2：课题研究报告文本格式](https://kjc.ztbu.edu.cn/attachment/sites/item/2026_10/19_09/5780cf91c3425c2c.docx) |
| [河南师范大学英语专业本科毕业论文（语言学、文化传播及翻译）](htu-english-linguistics-culture-translation-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院2026年9月修订英语专业本科论文模板](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学研究生科研与实践创新项目中期进度报告表](htu-graduate-research-innovation-midterm) | `gb-t-7714-2025-numeric` | [河南师范大学研究生院2026年11月24日中期检查通知附件3](https://www.htu.edu.cn/yjsxy/2026/1124/c13945a414480/page.htm) |
| [河南师范大学英语专业语言学方向本科毕业论文](htu-english-linguistics-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院《本科毕业论文模板（语言学方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学英语专业文学方向本科毕业论文](htu-english-literature-undergraduate-thesis) | `modern-language-association` | [河南师范大学外国语学院《本科毕业论文模板（文学方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学英语专业教学研究本科毕业论文](htu-english-action-research-undergraduate-thesis) | `apa` | [河南师范大学外国语学院《本科毕业论文模板（教学研究方向）》，2026年9月版](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学本科课程期末考试试卷](htu-undergraduate-public-course-exam) | `gb-t-7714-2015-numeric` | [河南师范大学2026—2027学年第一学期期末考试工作安排（附件9）](https://www.htu.edu.cn/teaching/2026/1216/c14835a418140/page.htm) |
| [河南师范大学法语专业本科毕业论文](htu-french-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南师范大学外国语学院《本科毕业论文模板（法语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学日语专业本科毕业论文](htu-japanese-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南师范大学外国语学院《本科毕业论文模板（日语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学本科毕业论文（设计）中期检查表](htu-undergraduate-midterm-check) | `gb-t-7714-2015-numeric` | [河南师范大学教务处2027届本科毕业论文（设计）工作通知附件4](https://www.htu.edu.cn/teaching/2026/0917/c3251a404656/page.htm) |
| [河南师范大学俄语专业本科毕业论文](htu-russian-undergraduate-thesis) | `gb-t-7714-2015-note` | [河南师范大学外国语学院《本科毕业论文模板（俄语专业）》](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南师范大学本科毕业论文（设计）开题报告](htu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [河南师范大学教务处：2027届本科毕业论文（设计）工作通知附件1](https://www.htu.edu.cn/teaching/2026/0917/c3251a404656/page.htm) |
| [河南师范大学本科毕业论文（设计）修改说明](htu-undergraduate-revision-statement) | `gb-t-7714-2015-numeric` | [河南师范大学2027届本科毕业论文（设计）校级通知附件7](https://www.htu.edu.cn/teaching/2026/0917/c3251a404656/page.htm) |
| [河南师范大学翻译专业本科翻译实践报告](htu-translation-practice-thesis) | `gb-t-7714-2015-author-date` | [河南师范大学外国语学院：《翻译专业本科毕业论文模板》，2026年4月](https://www.htu.edu.cn/fl/2026/0419/c3455a380380/page.htm) |
| [河南理工大学测绘本科毕业设计（论文）英文文献翻译](hpu-surveying-undergraduate-literature-translation) | `gb-t-7714-2015-numeric` | [河南理工大学测绘教〔2024〕1号附件2：外文文献翻译封皮及排版要求](https://chxy.hpu.edu.cn/info/1141/5256.htm) |
| [河南省民办教育协会调研课题结项研究报告](henan-private-education-final-research-report-2026) | `gb-t-7714-2015-numeric` | [豫民教协〔2026〕2号，第二至三页](https://www.zzvcae.edu.cn/_upload/article/files/17/d2/ece8b22841dd9a68e796ee1ebc90/250edcdb-d264-49f2-98ac-8cd20f46a706.pdf#page=2) |
| [河南省哲学社会科学规划项目论证活页（一般、青年、文化专项）](henan-social-sciences-general-project-rationale) | `gb-t-7714-2025-numeric` | [河南师范大学转2026年河南省哲学社会科学规划项目公告附件内一般、青年、文化专项论证活页](https://www.htu.edu.cn/fl/2026/0728/c13817a401505/page.htm) |
| [河南省教师教育课程改革研究项目立项申请书](henan-teacher-education-curriculum-reform-2027-application) | `gb-t-7714-2025-numeric` | [教办师〔2026〕256号，河南师范大学2027申报通知附件6](https://www.htu.edu.cn/pysy/2026/0917/c22192a404702/page.htm) |
| [河南大学数学与统计学院本科毕业论文](henu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学数学与统计学院本科生论文格式规范要求（5.7补充终版）](https://github.com/Icey-One/HENU-Bachelor-LaTeX-Template/blob/main/本科生论文格式规范要求(5.7补充终版).pdf) |
| [河南科技大学硕士学位论文](haust-masters-thesis) | Zotero 中文样式 | [河南科技大学研究生院：硕士学位论文格式的暂行规定](https://yjsc.haust.edu.cn/info/1074/2664.htm) |
| [河南大学物理与电子学院本科毕业论文](henu-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [河南大学物理与电子学院学士学位论文撰写规范](https://github.com/davidgao666/HedaBachelorTemplate/blob/master/河南大学物理与电子学院-学士学位论文撰写规范.pdf) |
| [衡阳师范学院硕士学位论文](hynu-masters-thesis) | `chinese-gb7714-2005-numeric` | [衡阳师范学院硕士研究生学位论文撰写规范（2026）](https://msxy.hynu.edu.cn/info/1198/3594.htm) |
| [《遗传》中文投稿稿](hereditas-beijing-cn-submission) | `elsevier-vancouver` | [《遗传》编辑部论文模板](https://www.chinagene.cn/CN/column/column81.shtml) |
| [河西学院经济管理学院本科毕业论文（设计）](hxu-economics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [经济管理学院本科生毕业论文（设计）撰写规范与要求（2024年4月修订）](https://jgxy.hxu.edu.cn/info/1178/3245.htm) |
| [HICSS 初审与会议终稿](hicss-proceedings) | `apa` | [HICSS Author Instructions and Initial/Final Format Specifications](https://hicss.hawaii.edu/authors/) |
| [历史研究 投稿论文](historical-research-cn-submission) | Zotero 中文样式 | [中国历史研究院历史研究杂志社2026年论坛征稿体例要求；《历史研究》2020引文注释规范及2026年第2期正式版式](https://lsx.jnu.edu.cn/2026/0313/c1990a851639/page.htm) |
| [史林](historical-review-shilin-cn-submission) | `chicago-notes-bibliography` | [上海社会科学院历史研究所《史林》电子稿格式说明](https://ih.sass.org.cn/2022/0909/c6638a467380/page.htm) |
| [中国哲学史 投稿论文](history-of-chinese-philosophy-cn-submission) | Zotero 中文样式 | [《中国哲学史》2026年11月25日来稿格式与注释要求及2026年第1期](https://zzxs.cbpt.cnki.net/portal/journal/portal/client/paper/d6400c8c7bb7675fb81f111d27b2ada6) |
| [历史教学（上半月）投稿论文](history-teaching-first-half-cn-submission) | Zotero 中文样式 | [《历史教学》官方投稿系统及2024年6月1日生效投稿须知](https://qk.tjcbcm.com/lsjx/) |
| [香港大学文学与文化研究硕士学位论文](hku-malcs-dissertation) | `modern-language-association` | [HKU MALCS Guidelines on the Presentation of Dissertations](https://complit.hku.hk/malcs/download/Guidelines%20on%20the%20Presentation%20of%20Dissertation%20Portfolio%20Individual%20Project.pdf) |
| [香港科技大学计算机科学及工程学系本科毕业设计／论文最终报告](hkust-cse-undergraduate-final-report) | `ieee` | [HKUST CSE Final Report Structure](https://cse.hkust.edu.hk/ct/fyp/reports/report_structure.html) |
| [香港科技大学研究型研究生学位论文](hkust-research-postgraduate-thesis) | `apa` | [HKUST Graduate School: Guidelines on Thesis Preparation](https://fytgs.hkust.edu.hk/academics/Academic-Regulations-and-Requirements/Handbook-for-Research-Postgraduate-Studies/guidelines-thesis-preparation) |
| [湖南城市学院本科毕业设计开题报告书](hncu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南城市学院教务处：学生毕业设计（论文）开题报告书](https://jwc.hncu.edu.cn/info/1114/1861.htm) |
| [湖南第一师范学院计算机类课程设计报告](hnfnu-computing-course-design-report) | `gb-t-7714-2015-numeric` | [湖南第一师范学院计算机学院：课程设计管理规定附录写作规范](https://itd.hnfnu.edu.cn/info/1068/2377.htm) |
| [河南工业贸易职业学院粮食工程岗位实习报告](hngm-grain-internship-report) | `gb-t-7714-2015-numeric` | [河南工业贸易职业学院粮食工程学院：岗位实习报告撰写格式](https://www.hngm.edu.cn/lsgcxy/info/1061/1706.htm) |
| [湖南工学院本科毕业设计（论文）开题报告](hnit-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南工学院教务处：2027届及后期开题报告附表二](https://www.hnit.edu.cn/jwc/info/1064/12245.htm) |
| [河海大学电子政务概论（实践）课程调研报告](hhu-e-government-practice-survey) | `gb-t-7714-2015-numeric` | [河海大学终身教育学院03334电子政务概论（实践）调研报告模版](https://jjy.hhu.edu.cn/2026/0613/c4595a327940/page.htm) |
| [河海大学研究生学位论文](hhu-graduate-thesis) | `gb-t-7714-2015-numeric` | [河海大学学位论文编写格式规定及最新版学术与专业学位模板](https://hyxy.hhu.edu.cn/2021/0512/c15617a223494/page.htm) |
| [河海大学工程管理硕士学位论文计划及开题报告书](hhu-mem-thesis-proposal) | `gb-t-7714-2015-numeric` | [河海大学MEM教育中心2025级学位论文开题通知附件3](https://mem.hhu.edu.cn/2026/0629/c17094a330755/page.htm) |
| [河海大学理工科本科毕业论文](hhu-undergraduate-stem) | Zotero 中文样式 | [河海大学本科毕业设计（论文）基本规范（理工科）及正式附件](https://hyxy.hhu.edu.cn/_upload/article/files/ae/77/2b8ef6ef424089223af47de3c858/2985c7ba-3b82-4045-9dd1-9f8dffbb3ca2.pdf) |
| [香港理工大学研究型研究生学位论文](polyu-rpg-thesis) | `apa` | [PolyU 2026/27 RPG Handbook – Regulations on Format and Presentation](https://www.polyu.edu.hk/gs/rpghandbook/ref-regulations-format-thesis/) |
| [红河州哲学社会科学规划课题论证活页](honghe-social-science-planning-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [红社联字〔2026〕4号通知及附件3](https://www.hh.gov.cn/info/1241/1257802.htm) |
| [HPCA 2027 论文投稿稿](hpca-2027-research) | `springer-lecture-notes-in-computer-science-alphabetical` | [HPCA 2027 official formatting guidelines and sample manuscript](https://conf.researchr.org/track/hpca-2027/hpca-2027-main-conference/) |
| [常州大学怀德学院思想政治理论与实践研究会课题中期检查表](cczu-huaide-theory-practice-research-project-midterm) | `gb-t-7714-2025-numeric` | [2026年常州大学怀德学院思想政治理论与实践研究会课题结项通知附件2](https://hdc.cczu.edu.cn/2026/1117/c13455a425800/page.htm) |
| [怀化职业技术学院岗位实习报告](hhvtc-vocational-position-internship-report) | `gb-t-7714-2015-numeric` | [教务处《岗位实习手册》第46–48页学生岗位实习报告](https://jwc.hhvtc.com.cn/column/zlxz/content/1523407448825914.shtml) |
| [怀化职业技术学院学生岗位实习周报表与月报表](hhvtc-vocational-position-internship-periodic) | `gb-t-7714-2015-numeric` | [教务处《岗位实习手册》第16页和第40页岗位实习周报表及月报表](https://jwc.hhvtc.com.cn/column/zlxz/content/1523407448825914.shtml) |
| [黄炎培职业教育思想研究规划课题活页](huang-yanpei-vocational-education-research-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [中华职业教育社社发〔2026〕19号及随附活页](https://kyc.kfvc.edu.cn/2026/0824/c104a10494/page.htm) |
| [黄河交通学院继续教育毕业实习报告](zjtu-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [黄河交通学院继续教育学院2026届高起专毕业通知附件1](https://jxjyxy.zjtu.edu.cn/content/ggtz/202601/1247.html) |
| [黄山学院经济管理学院毕业实习报告](hsu-economics-management-graduation-internship-report) | `gb-t-7714-2025-numeric` | [黄山学院经济管理学院2027届毕业实习工作方案：附件4毕业实习报告](https://jg.hsu.edu.cn/2026/1026/c3693a218087/page.psp) |
| [黄山学院暑期“三下乡”社会实践调研报告](hsu-summer-social-practice-team-research-report) | `gb-t-7714-2015-numeric` | [黄山学院2026年暑期“三下乡”工作总结通知·附件6调研报告格式要求第一、二节](https://www.hsu.edu.cn/4a/42/c3718a215618/page.htm) |
| [华侨大学普通本科毕业论文](hqu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华侨大学普通本科毕业论文工作管理办法与现行封面](https://jwc.hqu.edu.cn/info/1147/32144.htm) |
| [华中农业大学学士学位论文](hzau-undergraduate-thesis) | Zotero 中文样式 | [华中农业大学学位（毕业）论文撰写规范（自然科学类）、学校本科工作手册](https://bksy.hzau.edu.cn/info/1043/4504.htm) |
| [华中科技大学学术学位论文](hust-academic-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [华中科技大学研究生院 校研〔2009〕39号撰写规定](https://gs.hust.edu.cn/info/1022/1027.htm) |
| [湖北省教育厅哲学社会科学研究项目鉴定结项审批书](hubei-education-department-philosophy-social-sciences-final-appraisal) | `gb-t-7714-2025-numeric` | [湖北省教育厅哲学社会科学研究项目2026年结题通知附件3](https://kyc.hbue.edu.cn/9c/07/c2905a367623/page.htm) |
| [湖北省教育科学规划课题论证活页](hubei-education-science-planning-anonymous-rationale) | `gb-t-7714-2015-numeric` | [湖北省教育厅2026年教育科学规划课题申报通知所附课题论证活页](https://kyc.jhun.edu.cn/92/3b/c3032a234043/pagem.htm) |
| [湖北省自然科学基金面上项目申报书正文](hubei-natural-science-general-project-narrative) | `gb-t-7714-2015-numeric` | [湖北省科技厅2027年度省自然科学基金通知及面上申报书编写提纲](https://kjt.hubei.gov.cn/kjdt/tzgg/202611/t20261119_6128125.shtml) |
| [湖北省自然科学基金联合基金项目申报书正文](hubei-natural-science-joint-fund-2027-narrative) | `gb-t-7714-2015-numeric` | [湖北省科技厅2027年度省自然科学基金联合基金指南及申报书第七部分](https://kjt.hubei.gov.cn/kjdt/tzgg/202611/t20261119_6128097.shtml) |
| [湖北省自然科学基金非共识项目申报书正文](hubei-natural-science-nonconsensus-project-narrative) | `gb-t-7714-2015-numeric` | [湖北省科技厅2027年度省自然科学基金通知附件2-6](https://kjt.hubei.gov.cn/kjdt/tzgg/202611/t20261119_6128125.shtml) |
| [湖北理工学院成人高等教育与自考本科毕业设计（论文）](hbpu-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖北理工学院继续教育学院2027届毕业设计（论文）工作安排附件1和附件3](https://jxjy.hbpu.edu.cn/info/1022/1990.htm) |
| [湖北省社会科学基金习近平党建思想专项课题论证活页](hubei-social-science-fund-party-building-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [2026年湖北省社科基金专项课题申报公告及活页](https://szkb.wsyu.edu.cn/2026/1012/c884a179120/pagem.htm) |
| [湖北第二师范学院校级教学研究项目结题报告书](hue-campus-teaching-research-project-final) | `gb-t-7714-2025-numeric` | [湖北第二师范学院教务处校级教研结项通知附件1](https://jwc.hue.edu.cn/2026/1022/c9502a205119/page.htm) |
| [湖北医药学院本科毕业论文（设计）开题报告](hbmu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖北医药学院本科毕业论文工作管理办法附件2](https://dylcxy.hbmu.edu.cn/_upload/article/files/1e/5c/788ed8a347b7927763021192fecb/cec8f407-e104-4bfc-9558-bd05d1c309a5.pdf#page=5) |
| [湖北省高等学校教学研究项目结题报告书](hubei-university-teaching-research-project-final) | `gb-t-7714-2025-numeric` | [湖北第二师范学院2026年下半年结题通知附件2](https://jwc.hue.edu.cn/2026/1022/c9502a205119/page.htm) |
| [湖北省长江国家文化公园研究课题论证设计活页](hubei-yangtze-national-cultural-park-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [湖北省文化和旅游厅2026年度申报通知附件3（江汉大学科研处转发原件）](https://kyc.jhun.edu.cn/_upload/article/files/69/31/6d9906de4b89836d2ac590667d2c/81a34c83-8f22-48f6-96f0-2bcccf8f58ed.docx) |
| [湖北省长江国家文化公园研究课题立项申报书](hubei-yangtze-national-cultural-park-research-application) | `gb-t-7714-2025-numeric` | [湖北省文化和旅游厅2026年度长江国家文化公园研究课题申报通知：立项申报书](https://wlt.hubei.gov.cn/zfxxgk/zc/qtzdgkwj/202611/t20261117_6125433.shtml) |
| [HUIT Journal of Science 英文投稿](huit-journal-of-science-en-submission) | `ieee` | [HUIT Journal of Science Submission Guidelines](https://huitjournal.vn/index.php/huit-j-sci/en/about/submissions) |
| [惠州学院研究生期末考查封面](hzu-graduate-course-assessment-cover) | `gb-t-7714-2015-numeric` | [惠州学院研究生部2025—2026学年第二学期期末考试通知附件8](https://kyc.hzu.edu.cn/2026/0420/c8395a276810/page.htm) |
| [人文地理投稿论文](human-geography-cn-submission) | Zotero 中文样式 | [《人文地理》官方稿件格式要求（2021转载）及2025年实际原刊](https://www.xuekanba.com/news/qikannews/25-1304.html) |
| [中国人力资源开发 投稿论文](human-resources-development-of-china-cn-submission) | Zotero 中文样式 | [《中国人力资源开发》2024-01-22投稿指南（现官网）](https://zrzk.cbpt.cnki.net/portal/journal/portal/client/news/zrzk_95e154aa-d696-4804-8092-8d68eca4b8f7) |
| [泉州师范学院人文社科类专业硕士学位论文开题报告](qztc-humanities-professional-masters-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [泉州师范学院2026年硕士学位论文开题报告附件1](https://www.qztc.edu.cn/yjsc/_t62/2026/1016/c1506a295921/page.htm) |
| [湖南省民政厅研究课题论证报告](hunan-civil-affairs-research-project-rationale) | `gb-t-7714-2025-numeric` | [湖南省民政厅年度课题研究公告附件1课题论证报告](https://mzt.hunan.gov.cn/mzt/xxgk/tzgg/202604/t20260403_33947743.html) |
| [湖南省教育数字化研究课题论证活页](hunan-education-digitalization-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [湖南省教育厅2026年度教育数字化课题申报正式文件，附表1匿名活页（物理页31–32）](https://www.hnsdfz.org/upload/main/contentmanage/article/pdf/2026/04/30/202604301711118649.pdf#page=31) |
| [湖南省学位与研究生教育教学改革研究项目结题报告书](hunan-graduate-teaching-reform-project-final) | `gb-t-7714-2025-numeric` | [湘教通〔2026〕143号，湖南科技大学当期附件5中的结题报告书](https://graduate.hnust.edu.cn/pygz/jxgg/2d17b6610987443bbd2ed1be290b4034.htm) |
| [湖南工程学院2026届非卓越理工本科毕业设计（论文）](hnie-2026-regular-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [XurongLiu：按湖南工程学院2026届非卓越理工原规范编写的LaTeX模板](https://github.com/XurongLiu/HNIE-Thesis-LaTeX-Template) |
| [湖南工学院本科毕业设计（论文）课题任务书](hnit-undergraduate-task-letter) | `gb-t-7714-2015-numeric` | [湖南工学院教务处2027届及后期毕业设计（论文）表格附件：附表一](https://www.hnit.edu.cn/jwc/info/1064/12245.htm) |
| [湖南省自然科学基金青年学生基础研究项目申请书正文](hunan-natural-science-student-basic-research-narrative) | `gb-t-7714-2025-numeric` | [吉首大学科研管理处：2027年度湖南省自然科学基金青年学生基础研究项目申报书模板（附件2）](https://kejichu.jsu.edu.cn/tzgg/f4bcd4dd7d174771bc5b9d283ed9d56c.htm) |
| [湖南师范大学自然科学硕博学位论文](hunnu-natural-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [湖南师范大学社会科学硕博学位论文](hunnu-social-sciences-graduate-thesis) | Zotero 中文样式 | [湖南师范大学研究生学位论文的撰写格式](https://yjsy.hunnu.edu.cn/__local/3/04/8A/26688DAF90A1EDD477ADBE21D15_88680BF7_56B1F.pdf) |
| [湖南省委社会工作部研究课题论证活页](hunan-party-social-work-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [2026年度研究课题申报通知附件3](https://www.hnshgz.gov.cn/content/646049/52/15925791.html) |
| [湖南省委政策研究室决策咨询研究课题论证活页](hunan-provincial-policy-decision-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [中共湖南省委政策研究室2026年决策咨询研究课题申报公告附件3（长沙理工大学正式转发）](https://www.csust.edu.cn/rwshkx/info/1116/11283.htm) |
| [湖南三一工业职业技术学院高职毕业设计](sany-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [教务处2026届毕业设计标准（机电一体化技术专业、应用英语专业）含成果真样](https://jwc.sanyedu.com/html/jwc/shijianjiaoxue/biyesheji/2102922582103265281.html) |
| [湖南省社会科学基金项目课题论证活页](hunan-social-science-fund-project-rationale) | `gb-t-7714-2025-numeric` | [湖南省哲学社会科学工作办公室2026年度项目申报通知附件3](https://sk.rednet.cn/nograb/646043/62/16326711.html) |
| [湖南科技大学高等学历继续教育本科生学位论文](hnust-continuing-undergraduate-degree-thesis) | `gb-t-7714-2015-numeric` | [湖南科技大学继续教育办公室继教〔2026〕12号附件3](https://jxjyxy.hnust.edu.cn/docs/2026-07/47da79bc60d948f29cc13cbfb0f778c1.pdf) |
| [湖南科技大学大学生创新训练计划项目申请书](hnust-innovation-training-application) | `gb-t-7714-2015-numeric` | [湖南科技大学2026大学生创新创业训练计划申报与结题官方通知](https://cxcyxy.hnust.edu.cn/cxcysj/dxscxcyxljh/75a78e7dce424ebc8e6fa6c61cb4cea7.htm) |
| [湖南科技大学大学生创新创业训练项目结题报告](hnust-innovation-training-final) | `gb-t-7714-2015-numeric` | [湖南科技大学2026大学生创新创业训练计划申报与结题官方通知](https://cxcyxy.hnust.edu.cn/cxcysj/dxscxcyxljh/75a78e7dce424ebc8e6fa6c61cb4cea7.htm) |
| [湖南工商大学本科生学年论文（课程设计）](hutb-academic-year-course-report) | `gb-t-7714-2015-numeric` | [湖南工商大学教务处：学年论文（课程设计）格式规范](https://jwc.hutb.edu.cn/xzzx/sjjx1/content_64566) |
| [湖南工商大学高等学历继续教育本科毕业生学士学位论文](hutb-continuing-undergraduate-degree-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南工商大学高等学历继续教育本科毕业生学士学位论文官方模板与撰写规范](https://sce.hutb.edu.cn/xxzx/xjxw/content_79009) |
| [湖南工商大学高等学历继续教育本科毕业生学士学位论文开题报告](hutb-continuing-undergraduate-degree-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南工商大学高等学历继续教育本科毕业生学士学位论文开题报告官方模板](https://sce.hutb.edu.cn/xxzx/xjxw/content_79009) |
| [湖南工商大学硕士研究生课程论文](hutb-graduate-course-paper) | `gb-t-7714-2015-numeric` | [湖南工商大学研究生课程期末考核通知及附件8](https://gra.hutb.edu.cn/tzgg/content_102304) |
| [湖南工商大学本科实习报告](hutb-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [湖南工商大学教务处：毕业、认知实习报告规范及原样](https://jwc.hutb.edu.cn/tzgg/content_65890) |
| [湖南工商大学本科毕业论文（设计）](hutb-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [湖南工商大学本科生毕业论文管理规范汇总及撰写样式](https://pjb.hutb.edu.cn/zljk/zlbz/content_83887) |
| [湖南工商大学本科毕业论文（设计）开题报告](hutb-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [湖南工商大学本科毕业论文管理规范汇总：毕业论文（设计）开题报告](https://pjb.hutb.edu.cn/zljk/zlbz/content_83887) |
| [湖南大学专业硕士学位论文](hnu-professional-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学研究生学位论文或实践成果撰写规范](https://arch.hnu.edu.cn/info/1339/5544.htm) |
| [湖南大学大理类本科毕业论文（设计）](hnu-stem-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [湖南大学本科毕业论文大理类撰写规范与样张](https://github.com/XayahSuSuSu/Latex-HNUThesisTemplate/tree/a8ccd793c18f2ecd735bd7741b21603dab044155/specification) |
| [湖南艺术职业学院高职毕业设计中期检查报告](arthn-vocational-graduation-midterm-report) | `gb-t-7714-2015-numeric` | [艺教通〔2025〕026号校教务处 2026 届高职毕业设计通知附件 10](https://jwc.arthn.com/2025_11/07_12/content-39507.html) |
| [湖南艺术职业学院高职毕业设计成果材料](arthn-vocational-graduation-project-materials) | `gb-t-7714-2015-numeric` | [艺教通〔2025〕026号校教务处 2026 届高职毕业设计通知附件 3-6](https://jwc.arthn.com/2025_11/07_12/content-39507.html) |
| [湖南工程职业技术学院建筑经济信息化管理专业毕业设计](hngczy-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [湖南工程职业技术学院建筑经济信息化管理专业毕业设计标准附件7.2–7.4](https://www.hngczy.cn/updateFile/file/20241008/20241008083035_0336.pdf#page=12) |
| [湖南理工职业技术学院风力发电工程技术毕业设计说明书](xlgy-wind-power-vocational-design) | `gb-t-7714-2015-numeric` | [湖南理工职业技术学院风力发电工程技术专业毕业设计标准附1、附2、附7](https://www.xlgy.com/uploadfiles/202409/2024092415314113420.pdf) |
| [湖南女子学院实验实训课程报告](hnwu-undergraduate-laboratory-course-report) | `gb-t-7714-2015-numeric` | [湖南女子学院教务处《关于规范使用校内实验实训课程文本材料的通知》附件](https://jwc.hnwu.edu.cn/2024_06/24_10/content-70650.html) |
| [《艺术百家》投稿稿](hundred-schools-in-arts-cn-submission) | Zotero 中文样式 | [《艺术百家》2025年第3期来稿须知（刊内转录）及2026年第3期正式成刊原图](https://cci.nua.edu.cn/2026/0728/c4111a122261/page.htm) |
| [华中科技大学计算机课程设计报告](hust-cs-course-design-report) | `gb-t-7714-2015-numeric` | [清单指定的学生维护版式 modern-hust-cs-report](https://typst.app/universe/package/modern-hust-cs-report/) |
| [《华中科技大学学报（社会科学版）》投稿稿](hust-social-sciences-journal-cn-submission) | Zotero 中文样式 | [《华中科技大学学报（社会科学版）》投稿须知](https://hzls.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [湖州学院本科毕业论文（设计）](hzuc-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湖州学院2027届毕业论文工作材料：校发规范及过程材料模板](https://jwc.zjhzu.edu.cn/2026/1028/c1804a45986/page.htm) |
| [湖州学院本科毕业论文（设计）开题报告](hzuc-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [湖州学院2027届毕业论文工作材料：校发规范及过程材料模板](https://jwc.zjhzu.edu.cn/2026/1028/c1804a45986/page.htm) |
| [湖州师范大学硕士研究生学位论文开题报告](huznu-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [湖州师范大学研究生院2026年开题论证通知·附件1](https://yjsy.huznu.edu.cn/2026/0921/c1815a255647/page.htm) |
| [湖州师范大学理学院本科毕业论文（设计）开题报告](huznu-lxy-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [湖州师范大学理学院2027届本科毕业论文（设计）模板及用表·附件1](https://lxy.huznu.edu.cn/2026/0415/c7136a249236/page.htm) |
| [湖州学院优秀本科毕业论文（设计）推荐表](zjhzu-undergraduate-excellent-thesis-recommendation) | `gb-t-7714-2015-numeric` | [湖州学院教务处优秀本科毕业论文（设计）评选通知附件1](https://jwc.zjhzu.edu.cn/2026/0520/c661a42063/page.htm) |
| [湖州学院本科生毕业实习报告](hzuc-undergraduate-internship-report) | `gb-t-7714-2025-numeric` | [湖州学院教务处2027届本科毕业实习材料，附件7《湖州学院本科生毕业实习报告》Word](https://jwc.zjhzu.edu.cn/2026/1125/c669a46967/page.htm) |
| [《湿法冶金》投稿稿](hydrometallurgy-of-china-cn-submission) | `chinese-gb7714-2005-numeric` | [《湿法冶金》编辑部2026-11官方投稿模板](https://sfyj.cbpt.cnki.net/portal) |
| [IAES 教育期刊投稿稿](iaes-ijere-edulearn-word-en-submission) | `ieee` | [IJERE official Word author kit; EduLearn Word via IPMU publisher catalogue](https://ijere.iaescore.com/index.php/IJERE/about/submissions) |
| [《IAFOR Journal of Education》英文投稿稿](iafor-journal-of-education-en-submission) | `apa` | [IAFOR Journal of Education 2026 article template and author guidelines](https://iafor.org/journal/iafor-journal-of-education/author-guidelines/) |
| [ICALP 2027 Track A 匿名稿](icalp-2027-track-a-review) | `ieee` | [ICALP 2027 Track A Submission Guidelines](https://2027.icalp.org/track-a/) |
| [ICE Transport 投稿稿](ice-engineering-transport-en-submission) | `emerald-harvard` | [ICE Engineering – Author Guidelines](https://www.emerald.com/journals/author-guidance/1632/ice-engineering-author-guidelines) |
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
| [IELTS 联合研究资助匿名研究计划书](ielts-joint-research-funding-anonymous-proposal) | `apa` | [IELTS Joint Funded Research Program official guidance and sample proposal](https://ielts.org/researchers/funding-and-awards/research-funding/guidelines-for-applying-for-joint-research-funding) |
| [IFAC 技术会议论文](ifac-technical-meeting-paper) | `elsevier-harvard` | [IFAC official technical meeting Author Guide and ifacconf package](https://ifac-control.org/conferences/author-guide/) |
| [IGI Global 期刊与书章稿](igi-global-manuscript) | `apa` | [IGI Global Before You Write manuscript submission guidelines, November 24, 2026](https://www.igi-global.com/publish/contributor-resources/before-you-write/) |
| [IJCAI-27 双栏会议论文](ijcai-27) | `elsevier-harvard` | [IJCAI 2027 official author kit](https://ijcai.org/authors_kit/) |
| [IJIMAI 研究论文投稿稿](ijimai-research-article-submission) | `ieee` | [IJIMAI official author guidelines and Typst article layout](https://drupal.ijimai.org/journal/author-guidelines) |
| [伊利诺伊州立大学硕士及博士学位论文（APA）](illinois-state-graduate-thesis-apa) | `apa` | [Illinois State University Graduate School: Writing, APA 7 template and 2026 guide](https://grad.illinoisstate.edu/students/thesis-dissertation/writing/) |
| [美国管理会计师协会学术研究基金匿名申请正文](ima-academic-research-grant-proposal) | `apa` | [IMA Research Foundation — Guidelines for Submitting Research Proposals, Required Content §2](https://prodcm.sfmagazine.com/-/media/IMA/Files/Home/Legacy-Site/Academics/Research-Foundation/IMA_ResearchFoundation_Guidelines_2022.ashx) |
| [IMOD研究中心种子基金新项目申请书](imod-stc-seed-grant-new-project-proposal-2026-27) | `apa` | [IMOD Seed Proposal Year 6 official call and submission requirements](https://imod-stc.org/wp-content/uploads/2026/03/IMOD-Call-for-Seed-Proposals_2026_YR6.pdf) |
| [帝国理工学院研究型学位论文](imperial-research-degree-thesis) | `apa` | [Imperial College Research Degrees Thesis Submission Checklist](https://www.imperial.ac.uk/media/imperial-college/administration-and-support-services/registry/academic-governance/public/academic-policy/research-degree-examinations/Thesis-Submission-Checklist.pdf) |
| [产业经济研究](industrial-economics-research-cn-submission) | Zotero 中文样式 | [《产业经济研究》现行投稿须知](https://cyjj.cbpt.cnki.net/EditorBN/PromptPageInfo.aspx?c=1&t=v) |
| [Informatica（斯洛文尼亚信息学会）](informatica-slovene-society-en-submission) | `ieee` | [Informatica current author guide, 2026 Word template and official sample](https://www.informatica.si/index.php/informatica/about/submissions/1000) |
| [《情报资料工作》投稿稿](information-and-documentation-services-cn-submission) | `gb-t-7714-2025-numeric` | [中国人民大学《情报资料工作》论文写作模板](https://qbzl.ruc.edu.cn/CN/column/column8.shtml) |
| [《情报理论与实践》投稿稿](information-studies-theory-application-cn-submission) | `gb-t-7714-2015-numeric` | [《情报理论与实践》2026年第1、2期及11月网络首发（原版PDF，作者公开），并对照编辑部投稿指南转载](https://alexjieyang.github.io/publications/) |
| [红外与激光工程投稿论文](infrared-and-laser-engineering-cn-submission) | `gb-t-7714-2025-numeric` | [编辑部2026年4月论文模板、英文长摘要模板与现行投稿须知、参考文献标准](https://www.sciengine.com/IRLA/authorCenter) |
| [内蒙古艺术学院本科毕业设计（创作）开题报告](imac-undergraduate-creative-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://jwc.imac.edu.cn/u/cms/www.jwc/202310/181520546nzg.pdf#page=17) |
| [内蒙古艺术学院本科毕业论文开题报告](imac-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://jwc.imac.edu.cn/u/cms/www.jwc/202310/181520546nzg.pdf#page=11) |
| [内蒙古自治区社科规划项目课题论证活页](inner-mongolia-social-science-planning-anonymous-rationale) | `gb-t-7714-2015-numeric` | [内蒙古自治区社科规划项目课题论证活页（2026年）](https://nmgskghw.nmgnews.com.cn/system/2026/10/21/030414593.shtml) |
| [内蒙古工业大学本科毕业论文（设计）](imut-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教字〔2019〕47号《本科生毕业设计说明书（论文）撰写规范（修订）》](https://jwch.imut.edu.cn/info/1038/1978.htm) |
| [内蒙古大学本科毕业论文](imu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [内大教字〔2024〕98号附件1：内蒙古大学本科毕业论文（设计）撰写规范](https://uaa.imu.edu.cn/info/1029/1235.htm) |
| [内蒙古大学本科毕业论文（设计）开题报告记录单](imu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校教务处正式制度附表（原样）](https://uaa.imu.edu.cn/__local/A/4C/6D/22FE1372B2FD6DF3F68CEB676CA_D07086E2_EE658.pdf#page=15) |
| [《无机盐工业》投稿稿](inorganic-chemicals-industry-cn-submission) | Zotero 中文样式 | [《无机盐工业》官网投稿须知（2024-02-20）及2025年第7期刊载详细稿约](https://wjygy.magtechjournal.com/CN/column/column15.shtml) |
| [经济问题探索 投稿论文](inquiry-into-economic-issues-cn-submission) | Zotero 中文样式 | [《经济问题探索》投稿须知（2024年11月22日）](https://www.jjwtts.com) |
| [防灾科技学院本科毕业论文（设计）](cidp-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处2026届毕设通知附件及撰写规范](https://dean.cidp.edu.cn/info/1040/8164.htm) |
| [中国科学院青藏高原研究所博士后研究计划](itpcas-postdoc-research-plan) | `gb-t-7714-2015-numeric` | [中国科学院青藏高原研究所2026年特别研究助理岗位招聘公告及申请书](https://itpcas.cas.cn/new_zp/202603/t20260312_8158745.html) |
| [保险研究投稿](insurance-studies-cn-submission) | Zotero 中文样式 | [《保险研究》官方编辑规范和体例要求、投稿须知及2026年第2期刊样](https://bxyj.cbpt.cnki.net/wkh2/WebPublication/index.aspx?mid=bxyj) |
| [《国际商务——对外经济贸易大学学报》投稿稿](uibe-international-business-cn-submission) | `gb-t-7714-2015-author-date` | [《国际商务——对外经济贸易大学学报》写作规范及示例](https://dwmy.cbpt.cnki.net/portal/journal/portal/client/index) |
| [国际经济评论 投稿论文](international-economic-review-cn-submission) | Zotero 中文样式 | [《国际经济评论》编辑部2025年联合征文规范及2026年第1、2期原刊](https://cssn.cn/dkzgxp/zgxp_xpq/xpq_zx/202503/t20250328_5865530.shtml) |
| [国际经贸探索 投稿论文](international-economics-and-trade-research-cn-submission) | Zotero 中文样式 | [《国际经贸探索》现行官网投稿须知及刊文体例](https://gjts.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《International Journal of Affective Engineering》投稿稿](international-journal-affective-engineering-en-submission) | `apa` | [IJAE — For Authors and Manuscript Template](https://kansei.org/authors.html) |
| [International Journal of Business and Society 英文投稿稿](international-journal-of-business-and-society-en-submission) | `apa` | [IJBS manuscript preparation instructions and template](https://publisher.unimas.my/ojs/index.php/IJBS/about/submissions) |
| [International Journal of Chinese and English Translation & Interpreting 投稿稿](international-journal-of-chinese-and-english-translation-and-interpreting-en-submission) | `apa` | [IJCETI author guidelines and article template](https://ijceti.at-journals.com/ojs/index.php/description/about/submissions) |
| [《国际汉语教学学报》英文投稿稿](international-journal-of-chinese-language-teaching-en-submission) | `apa` | [IJCLT Style Guide for English Manuscripts](https://www.clt-international.org/instructions_for_authors/) |
| [International Journal of Education and Practice](international-journal-of-education-and-practice-en-submission) | `apa` | [Conscientia Beam’s current International Journal of Education and Practice instructions for authors](https://conscientiabeam.com/journal/61/instructions-for-authors.html) |
| [International Journal of Integrated Engineering 投稿稿](uthm-international-journal-of-integrated-engineering-en-submission) | `ieee` | [International Journal of Integrated Engineering: Author Guidelines and IJIE Template](https://journal.uthm.edu.my/index.php/ijie/about/submissions) |
| [International Journal of Simulation Modelling 投稿稿](international-journal-of-simulation-modelling-en-submission) | `ieee` | [International Journal of Simulation Modelling: Notes for Contributors and manuscript template](https://www.ijsimm.com/notes_for_contributors.html) |
| [《国际口腔医学杂志》投稿稿](international-journal-of-stomatology-cn-submission) | Zotero 中文样式 | [《国际口腔医学杂志》2025年3月官网稿约及2026年正式原刊](https://www.gjkqyxzz.cn/EN/item/downloadFile.jsp?filedisplay=20250331101821.pdf) |
| [International Journal of Theoretical and Applied Finance 投稿稿](world-scientific-ijtaf-submission) | `chicago-author-date` | [World Scientific: IJTAF instructions for typesetting manuscripts](https://worldscientific.com/sda/1037/ws-ijtaf.pdf) |
| [International Journal of Transformative Teaching and Learning in Higher Education 投稿稿](ijttl-en-submission) | `apa` | [Current IJTTL policies and manuscript template](https://commons.library.stonybrook.edu/ijttl/policies.html) |
| [International Review for Spatial Planning and Sustainable Development 投稿稿](international-review-for-spatial-planning-and-sustainable-development-en-submission) | `chicago-author-date` | [IRSPSD International – Manuscript Submission](https://www.spsdpress.org/manuscript-submission) |
| [国际问题研究投稿](international-studies-cn-submission) | Zotero 中文样式 | [《国际问题研究》2026年第5期：投稿注意事项、论文样刊](https://www.ciis.org.cn/gjwtyj/qkml/202611/P020261120367374767867.pdf#page=135) |
| [《国际税收》投稿稿](international-taxation-in-china-cn-submission) | Zotero 中文样式 | [《国际税收》编辑部撰稿须知（2020官方微信文、2026投稿平台更新）](https://eshukan.com/sci/scidisplayj.aspx?jid=7006&jtype=0) |
| [Interspeech 2027 会议论文](interspeech-2027) | `ieee` | [Interspeech 2027 Paper Kit and author instructions](https://interspeech2027.org/for_authors/prepare-a-submission/) |
| [国际贸易投稿](international-trade-cn-submission) | Zotero 中文样式 | [商务部国际贸易经济合作研究院《国际贸易》投稿规范及2026年3月6日更新的写作规范Word](https://www.caitec.org.cn/n9/sy_zkmt_gjmy/json/6260.html) |
| [IOP Publishing 通用 LaTeX 期刊投稿版](iop-journal-latex) | `institute-of-physics-numeric` | [IOP Publishing iopjournal template (publisher-authored Overleaf sample)](https://www.overleaf.com/latex/templates/template-for-iop-publishing-journals/dbftskdgszdz) |
| [ISPRS Annals 与 Archives 英文全文稿](isprs-annals-archives-full-paper-en-submission) | `copernicus-publications` | [ISPRS Orange Book Appendix 5 — Full Paper](https://www.isprs.org/documents/orangebook/app5.aspx) |
| [农业经济问题](issues-in-agricultural-economy-cn-submission) | Zotero 中文样式 | [《农业经济问题》编辑部现行体例规范](https://iaecn.cbpt.cnki.net/portal/journal/portal/client/news/0952058042057b0161c8c1b9fa5a9906) |
| [JACoW 双栏会议论文](jacow-proceedings-paper) | `ieee` | [JACoW Author Templates and Style Guides](https://www.jacow.org/Authors/Templates) |
| [International Journal of Agriculture, Environment and Food Sciences 英文投稿](jaefs-en-submission) | `apa` | [JAEFS 2026 现行英文投稿指南及Manuscript Template](https://dergipark.org.tr/en/pub/jaefs/writing-rules) |
| [《Journal of Artificial Intelligence Research》投稿稿](jair-research-article-submission) | `chicago-author-date` | [JAIR current Author Kit and manuscript submission rules](https://jair.org/index.php/jair/about/submissions#formatting-submission) |
| [《美国医学会杂志》原创研究论文投稿稿](jama-original-investigation-submission) | `american-medical-association` | [JAMA Instructions for Authors](https://jamanetwork.com/journals/jama/pages/instructions-for-authors/) |
| [JBTI 英文投稿模板](jurnal-bisnis-teori-dan-implementasi-en-submission) | `apa` | [JBTI Author Guidelines](https://journal.umy.ac.id/index.php/bti/ag) |
| [Journal of Hydrology and Hydromechanics 投稿稿](journal-of-hydrology-and-hydromechanics-en-submission) | `elsevier-harvard` | [Journal of Hydrology and Hydromechanics — Instructions for Authors and template](https://www.uh.sav.sk/jhh/Journal-information/Instructions-for-authors) |
| [《江汉考古》投稿稿](jianghan-archaeology-cn-submission) | Zotero 中文样式 | [《江汉考古》投稿指南](https://m-www.hbkgy.com/bkjs) |
| [《江淮论坛》投稿稿](jianghuai-forum-cn-submission) | `gb-t-7714-2015-numeric` | [《江淮论坛》作者投稿指南](https://jhlz.cbpt.cnki.net/portal/journal/portal/client/news/jhlz_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [江南大学设计学院本科毕业论文（设计）](jiangnan-design-school-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江南大学设计学院毕业论文（设计）模板](https://sodcn.jiangnan.edu.cn/info/1020/2327.htm) |
| [江苏省卓越博士后计划科研正文](jiangsu-excellent-postdoc-research-narrative) | `gb-t-7714-2015-numeric` | [江苏省卓越博士后计划2026申报通知及正式申请书](https://hr.nju.edu.cn/ab/e9/c6304a830441/page.htm) |
| [《江苏高教》投稿稿](jiangsu-higher-education-cn-submission) | `gb-t-7714-2015-numeric` | [《江苏高教》编辑部投稿指南](https://jsgj.cbpt.cnki.net/journal/portal/jsgj/client/news/JSGJ_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [江苏海事职业技术学院经济管理学院学生岗位实习报告](jmi-business-vocational-internship-report) | `gb-t-7714-2015-numeric` | [江苏海事职业技术学院经济管理学院2026届岗位实习通知附件7](https://jg.jmi.edu.cn/a2/60/c1629a107104/page.htm) |
| [江苏海事职业技术学院创新创业学院岗位实习报告](jmi-innovation-vocational-internship-report) | `gb-t-7714-2015-numeric` | [江苏海事职业技术学院创新创业学院2027届实习通知附件13](https://scxy.jmi.edu.cn/bc/f7/c3909a113911/page.htm) |
| [江苏省审计学会研究课题结项审批书](jiangsu-audit-society-research-final-approval) | `gb-t-7714-2025-numeric` | [江苏省审计厅发布江苏省审计学会2026—2027年度研究课题通知附件3](https://jssjt.jiangsu.gov.cn/art/2026/6/25/art_999_11794741.html) |
| [江苏省社会科学基金年度项目课题论证活页](jiangsu-social-science-fund-annual-project-rationale) | `gb-t-7714-2025-numeric` | [江苏省社会科学基金2026年年度项目官方申报公告附件3](https://www.jsxc.gov.cn/zxsk/tzgg/202606/t20260625_93730.shtml) |
| [江苏省统战理论政策研究课题论证活页](jiangsu-united-front-theory-policy-anonymous-rationale) | `gb-t-7714-2015-numeric` | [2026江苏省统战理论政策研究课题附件3](https://tzb.jsut.edu.cn/2026/0421/c5180a211216/page.htm) |
| [江苏大学硕士、博士学位论文](jsu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [江苏大学研究生院研究生学位论文撰写格式要求](https://yjsy.ujs.edu.cn/__local/C/84/B8/DC94BB722F487D557358252B146_2EC72683_4DEDB.pdf) |
| [江苏科技大学研究生学位论文](just-graduate-thesis) | Zotero 中文样式 | [江苏科技大学研究生院学位论文撰写要求及格式规范](https://yjsb.just.edu.cn/2014/0510/c7143a67880/page.htm) |
| [江苏科技大学理工类本科毕业设计（论文）](just-stem-undergraduate) | Zotero 中文样式 | [江苏科技大学本科毕业设计（论文）撰写规范（理工类）与维护样稿](https://github.com/huangwb8/ChineseResearchLaTeX/issues/40) |
| [江苏理工学院硕士研究生学位论文开题报告](jsut-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [江苏理工学院研究生院2025级研究生学位论文开题通知](https://yjsc.jsut.edu.cn/2026/0722/c4696a215877/page.htm) |
| [江苏理工学院学生教育管理研究课题结题报告书](jsut-student-education-management-research-project-final) | `gb-t-7714-2025-numeric` | [江苏理工学院学生教育管理研究课题结项通知附件1](https://xgc.jsut.edu.cn/2026/1210/c1570a220709/page.htm) |
| [江苏高校哲学社会科学研究项目课题论证活页](jiangsu-university-philosophy-social-science-project-rationale) | `gb-t-7714-2015-numeric` | [江苏省教育厅办公室2026年高校哲学社会科学研究项目申报通知附件4](https://xxgk.seu.edu.cn/_upload/article/files/09/7b/2ba063584021a1b021868496622b/1e69559d-94aa-4f0b-a7d4-ca3825783111.doc) |
| [江苏大学本科毕业设计（论文）（理工农医教）](ujs-2026-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江苏大学教务处2026版规范及理工农医教附件3的合规维护稿](https://github.com/Infinitems599/UJSThesis2026/tree/cee0d933d3201a14fae3057c7ebb60effe464c27) |
| [江苏财会职业学院毕业设计（论文）中期检查表](jscfa-vocational-thesis-midterm) | `gb-t-7714-2015-numeric` | [江苏财会职业学院毕业设计（论文）管理办法附件7](https://www.jscfa.edu.cn/jwc/2022/0105/c1006a22489/page.htm) |
| [江苏建筑职业技术学院终身教育学院专科毕业实习报告](jsviat-continuing-vocational-internship-report) | `gb-t-7714-2015-numeric` | [终身教育学院2026年专科实习报告撰写要求及附件 Word](https://cjxy.jsviat.edu.cn/_t32/2026/0114/c665a151582/page.htm) |
| [江西省教育科学规划常规课题申报书活页](jiangxi-education-science-regular-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026年江西省教育科学规划常规课题申报通知所附活页](https://kyc.jxue.edu.cn/2026/1002/c198a48108/page.htm) |
| [江西科技师范大学理工类本科毕业论文（设计）](jxstnu-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西科技师范大学教务处附件1理工类格式范本](https://jwc.jxstnu.edu.cn/info/1020/1891.htm) |
| [江西省社科基金江西发展对策研究专项课题论证活页](jiangxi-social-science-fund-development-policy-special-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [江西师大转发2026年江西发展对策研究专项课题招标公告附件2](https://skc.jxnu.edu.cn/2026/1123/c1043a299780/page.htm) |
| [江西省社会科学基金项目鉴定结项审批书](jiangxi-social-science-fund-final-appraisal) | `gb-t-7714-2025-numeric` | [江西财经大学科研处2026年更新下载区的现行结项表](https://kyc.jxufe.edu.cn/news-show-8825.html) |
| [江西省社会科学基金项目《课题论证》活页](jiangxi-social-science-fund-annual-project-rationale) | `gb-t-7714-2025-numeric` | [南昌应用技术师范学院转江西省社会科学“十五五”（2026年）基金项目通知论证活页](https://jwc.nncat.edu.cn/news-1435-show.shtml) |
| [江西中医药大学实验报告](jxutcm-laboratory-report) | `gb-t-7714-2015-numeric` | [江西中医药大学教务处：实验教学管理规定附件4](https://jwc.jxutcm.edu.cn/__local/B/96/F5/F6487349B282885EBA43B523539_51B220AF_11E706.pdf#page=11) |
| [江西工程学院本科实验报告](jxue-undergraduate-lab-report) | `gb-t-7714-2015-numeric` | [江西工程学院实验实训中心：实验教学资料工作标准及附件1](https://sysxzx.jxue.edu.cn/2026/0119/c527a44115/page.htm) |
| [江西财经大学继续教育工科本科毕业论文（顺序编码制）](jxufe-ce-engineering-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西财经大学2026高等学历继续教育学位论文通知附3撰写规范、附4参考样式](https://cjxy.jxufe.edu.cn/news-show-2564.html) |
| [江西财经大学硕士学位论文](jxufe-master-thesis) | `folia-morphologia` | [江西财经大学博士、硕士学位论文撰写规范](https://grs.jxufe.edu.cn/news-show-3761.html) |
| [江西理工大学本科毕业论文（设计）开题报告](jxust-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [江西理工大学2026届毕业论文（设计）相关表格（所附学校原件附件3）](https://github.com/huangwb8/ChineseResearchLaTeX/issues/49) |
| [江西理工大学本科毕业论文（设计）](jxust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西理工大学2026届毕业论文（设计）学校原件（附件5、6）](https://github.com/huangwb8/ChineseResearchLaTeX/issues/49) |
| [吉林农业大学研究生学位论文](jlau-graduate-thesis) | `gb-t-7714-2015-numeric` | [吉林农业大学研究生学位论文写作规范（2026年1月）](https://tdxl.jlau.edu.cn/article/FIEL0Tsy4j) |
| [吉林省教育科学规划课题论证活页](jilin-education-science-planning-anonymous-rationale) | `gb-t-7714-2015-numeric` | [2026 吉林省教育科学规划课题申报公告附件3](https://jky.jlipedu.cn/tzgg/20260618/7ef5bfa97be747eaac81befa3b434d8a.html) |
| [吉林省高等教育教学改革研究课题结题验收书（一般、专项及非省属重点）](jilin-higher-education-teaching-reform-general-final-acceptance) | `gb-t-7714-2025-numeric` | [吉林农业大学教务处2026年度结题附件（一般课题、专项课题）](https://jwc.jlau.edu.cn/portal/index/article?id=bec25d5b37e04f1b89abc76fb7b1f7c4&position=0d16cab92f0e405183a9a28b206a40ed) |
| [吉林省高等教育教学改革研究课题结题验收书（省属高校重点课题）](jilin-higher-education-teaching-reform-final-acceptance) | `gb-t-7714-2025-numeric` | [吉林农业大学教务处2026年度结题附件（重点课题）](https://jwc.jlau.edu.cn/portal/index/article?id=bec25d5b37e04f1b89abc76fb7b1f7c4&position=0d16cab92f0e405183a9a28b206a40ed) |
| [吉林外国语大学汉学院本科开题报告表](jisu-chinese-studies-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [吉林外国语大学汉学院本科毕业论文指导手册，附件五](https://jyxy.jisu.edu.cn/__local/E/3C/C4/1311C5171E9C5E11685B2C06FD4_28BD9369_E316E.pdf#page=39) |
| [吉林省高等教育（本科）教学成果奖申报书](jilin-higher-education-undergraduate-teaching-award-application) | `gb-t-7714-2025-numeric` | [吉人社联〔2026〕6号附件4-1（第59–73页）](https://www.ccvch.com/uploads/关于组织开展吉林省教学成果奖评选表彰工作的通知.pdf#page=59) |
| [吉林大学生物基础实验报告](jlu-basic-biology-lab-report) | `gb-t-7714-2015-numeric` | [吉林大学生物基础国家级实验教学示范中心《学生实验报告要求》](https://swzx.jlu.edu.cn/info/1007/5739.htm) |
| [吉林大学继续教育实践类课程学习心得](jlu-ce-practical-course-reflection) | `gb-t-7714-2015-numeric` | [吉林大学继续教育学院2026–2027学年第一学期成人教育实践类课程考核通知及附件](https://dec.jlu.edu.cn/html/xljy/tzgg/tzggjwbgs/202610131491.html) |
| [《吉林大学社会科学学报》投稿稿](jilin-university-social-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《吉林大学社会科学学报》投稿须知](https://jldb.cbpt.cnki.net/EditorA2N/PromptPageInfo.aspx?c=1&t=v) |
| [吉林大学硕士学位论文](jlu-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [吉林大学研究生院学位论文撰写及装帧规范](https://yjsy.jlu.edu.cn/xzzq.htm) |
| [济南市哲学社会科学规划研究项目结项研究报告](jinan-philosophy-social-science-final-research-report-2026) | `vancouver` | [2026年度结项附件1：研究报告参考格式](https://skc.qlu.edu.cn/_upload/article/files/b1/b6/a9b3ee4346558eadb17816d30683/af0549a5-6e73-4080-99cb-42cfcc1dd132.doc) |
| [济南市哲学社会科学规划研究项目设计论证活页](jinan-philosophy-social-sciences-planning-project-rationale) | `gb-t-7714-2015-numeric` | [2027年度济南市哲学社会科学规划研究项目设计论证活页（齐鲁工业大学官方通知附件3）](https://som.qlu.edu.cn/_upload/article/files/a0/38/e74323fa4e4799469577b351b65b/ea33a554-f9ad-4b41-aa9e-c93599a0829f.doc) |
| [暨南大学艺术学院研究生课程作业](jnu-arts-graduate-course-assignment) | `gb-t-7714-2015-numeric` | [暨南大学艺术学院《研究生课程论文/课程作业（模板）》2026年课程作业附件](https://arts.jnu.edu.cn/2026/0528/c10801a856291/page.htm) |
| [暨南大学研究生课程论文](jnu-graduate-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [暨南大学艺术学院2026研究生课程论文模板及撰写格式](https://arts.jnu.edu.cn/2026/0528/c10801a856291/page.htm) |
| [暨南大学硕士和博士学位论文](jnu-graduate-thesis) | Zotero 中文样式 | [暨南大学研究生学位论文格式要求及硕博士首页样式](https://gs.jnu.edu.cn/2016/0419/c11870a131006/page.psp) |
| [暨南大学文学院师范教育实习报告](jnu-teacher-education-practicum-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [暨南大学文学院师范教育实习周记](jnu-teacher-education-practicum-weekly-log) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [暨南大学高等教育自学考试本科毕业论文](jnu-self-exam-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2027年上半年高等教育自学考试本科毕业论文格式规范（附件8，2026年10月15日发布）](https://jyxy.jnu.edu.cn/2026/1014/c28105a864535/page.htm) |
| [暨南大学文学院师范教育实习教学设计](jnu-teacher-education-lesson-design) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://wxy.jnu.edu.cn/2026/0915/c23807a863122/page.htm) |
| [暨南大学本科生课程论文](jnu-undergraduate-course-paper) | `gb-t-7714-2015-numeric` | [暨南大学本科生课程论文 Word 原件及同期 LaTeX 排版对照](https://github.com/LiGonghao3/jnu-academic-skills/tree/aa7139d8b23a23f9587730793ca860d885fc0933/jnu-thesis-latex/assets/official) |
| [暨南大学本科实验报告（A4 纵向）](jnu-undergraduate-laboratory-report-a4) | `china-national-standard-gb-t-7714-2015-numeric` | [暨南大学教务处本科实验报告专用纸（A4 纵向）](https://jwc.jnu.edu.cn/2021/0313/c6758a601041/page.htm) |
| [暨南大学本科毕业论文（设计）](jnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [暨南大学2027届本科毕业论文撰写规范及原始模板](https://zhjw.jnu.edu.cn/2026/1102/c7164a865867/page.htm) |
| [金湾区哲学社会科学规划课题申报书](zhuhai-jinwan-social-science-planning-project-application) | `gb-t-7714-2025-numeric` | [金湾区社会科学界联合会2026–2027年度课题申报通知附件1](https://www.jinwan.gov.cn/jinwan/zwgk/rdzt/skgz/content/post_3905992.html) |
| [九江学院成人本科学术毕业论文（设计）](jju-ce-academic-thesis) | `gb-t-7714-2015-numeric` | [九江学院继续教育学院：成人本科学术毕业论文（设计）统一格式说明及附件1](https://jjxy.jju.edu.cn/assets/download/Academicpapers.docx) |
| [JMIR Publications 期刊投稿稿](jmir-publications-submission) | `journal-of-medical-internet-research` | [JMIR Publications Instructions for Authors and standard article Word template](https://www.jmir.org/author-information/instructions-for-authors/) |
| [《Journal of Machine Learning Research》投稿稿](jmlr-research-article-submission) | `chicago-author-date` | [JMLR formatting instructions and official jmlr2e manuscript source](https://jmlr.org/format/format.html) |
| [JoiTechs 投稿稿](joitechs-en-submission) | `apa` | [JoiTechs current Author Guidelines and linked Word template (ISSN 3123-5638)](https://jurnal.uym.ac.id/index.php/JoiTechs/authorguideline) |
| [大学图书馆学报投稿](journal-of-academic-library-cn-submission) | `gb-t-7714-2015-numeric` | [《大学图书馆学报》2026年第6期论文样刊](https://ccj.pku.edu.cn/Article/DownLoad?id=884830918127685&type=ArticleFile) |
| [Journal of Advanced Concrete Technology 科学论文初投稿](jact-scientific-paper-en-submission) | `apa` | [Japan Concrete Institute — Submission to JACT (current initial Word template)](https://www.j-act.org/submission.html) |
| [《农机化研究》中文投稿稿](journal-of-agricultural-mechanization-research-cn-submission) | `gb-t-7714-2015-numeric` | [《农机化研究》编辑部投稿指南与稿样下载](https://njyj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [《延边大学农学学报》投稿稿](yanbian-university-agriculture-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《延边大学农学学报》编辑部《投稿指南（2026年）》](https://ydnx.cbpt.cnki.net/portal/journal/portal/client/news/ydnx_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《农林经济管理学报》中文论文投稿稿](journal-of-agro-forestry-economics-and-management-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [江西农业大学《农林经济管理学报》论文模板附件1](https://yanjiusheng.jxau.edu.cn/info/1039/2368.htm) |
| [《农业技术经济》投稿稿](journal-of-agrotechnical-economics-cn-submission) | Zotero 中文样式 | [中国农科院农经所杂志社《农业技术经济》体例规范及原稿样](https://iaecn.cbpt.cnki.net/portal/journal/portal/client/news/0952058042057b0161c8c1b9fa5a9906) |
| [Journal of Algebra and Its Applications 投稿稿](world-scientific-jaa-submission) | `springer-mathphys-brackets` | [World Scientific official Journal of Algebra and Its Applications LaTeX layout instructions](https://worldscientific.com/sda/1037/ws-jaa.pdf) |
| [《应用声学》投稿稿](journal-of-applied-acoustics-cn-submission) | Zotero 中文样式 | [《应用声学》征稿简则（2026年第1期），2026年第4期论文版式](https://yysx.cnjournals.cn/) |
| [《Journal of Applied Fluid Mechanics》投稿稿](journal-of-applied-fluid-mechanics-jafm-en-submission) | `apa` | [JAFM — Author Guidelines and Author Manuscript Template](https://www.jafmonline.net/page_3.html) |
| [淡江《理工學刊》投稿稿](tamkang-journal-of-applied-science-and-engineering-en-submission) | `elsevier-with-titles` | [Journal of Applied Science and Engineering — Instructions for Authors](https://jase.tku.edu.tw/jase/?page_id=562) |
| [《应用科学学报》投稿稿](journal-of-applied-sciences-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《应用科学学报》编辑部投稿规范与模板](https://www.jas.shu.edu.cn/CN/column/item602.shtml) |
| [数理统计与管理投稿](journal-of-applied-statistics-and-management-cn-submission) | `chinese-gb7714-2005-numeric` | [《数理统计与管理》主办方现行投稿者须知及2010-05-24官方排版样张](https://www.caas-net.org.cn/c142) |
| [亚洲地理学期刊英文投稿](journal-of-asian-geography-en-submission) | `apa` | [Journal of Asian Geography Author Guidelines and Microsoft Word Template](https://ejournal.usm.my/jag/about/submissions) |
| [《听力学及言语疾病杂志》投稿稿](journal-of-audiology-and-speech-pathology-cn-submission) | `gb-t-7714-2015-numeric` | [《听力学及言语疾病杂志》2026官网稿约和论文撰写要求](https://jasptl.haoyicn.cn/content?type=lwmb) |
| [弹道学报投稿论文](journal-of-ballistics-cn-submission) | `gb-t-7714-2015-numeric` | [《弹道学报》2025年第1期征稿简则、2026年第3期出版版式](https://www.eshukan.com/sci/scidisplayj.aspx?jid=767&jtype=0) |
| [《北京航空航天大学学报》投稿稿](journal-beihang-university-cn-submission) | `gb-t-7714-2015-numeric` | [《北京航空航天大学学报》编辑部征稿简则](https://bhxb.buaa.edu.cn/Journalx_bhxb/basicinfo/viewHtmlFile.action?id=8) |
| [《北京舞蹈学院学报》投稿稿](journal-of-beijing-dance-academy-cn-submission) | Zotero 中文样式 | [《北京舞蹈学院学报》学报格式标准与文献引证标注规定](https://bjwd.cbpt.cnki.net/portal/journal/portal/client/download/bjwd_54253c13-816a-4cda-85b4-048f7444fa78) |
| [北京电影学院学报 投稿论文](journal-of-beijing-film-academy-cn-submission) | Zotero 中文样式 | [《北京电影学院学报》2026年1月23日投稿须知及2026年第5期原刊](https://eshukan.com/sci/scidisplayj.aspx?jid=7950&jtype=0) |
| [《北京林业大学学报》投稿稿](journal-of-beijing-forestry-university-cn-submission) | Zotero 中文样式 | [《北京林业大学学报》论文写作规范（官网现行，2025年11月修订）](https://j.bjfu.edu.cn/fileBJLYDXXB/news/bjlydxxb/59fb1a2c-79f3-4f5a-b458-a5d8a17d5239.doc) |
| [《北京理工大学学报（社会科学版）》投稿稿](bit-social-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [北京理工大学学报（社会科学版）社科学报论文模板](https://journal.bit.edu.cn/sk/xgxz) |
| [《北京体育大学学报》投稿稿](beijing-sport-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《北京体育大学学报》官方投稿须知](https://bjtd.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《北京工业大学学报》中文投稿稿](journal-of-beijing-university-of-technology-cn-submission) | `gb-t-7714-2025-numeric` | [《北京工业大学学报》现行作者模板与征稿简则](https://journal.bjut.edu.cn/bjgydxxb/xiazaizhongxin) |
| [《建筑结构学报》中文投稿稿](journal-building-structures-cn-submission) | `gb-t-7714-2015-numeric` | [《建筑结构学报》论文排版要求及附载模板](https://files.sciconf.cn/upload/file/20240617/20240617141407_32950.pdf) |
| [《商业经济与管理》投稿稿](journal-of-business-economics-cn-submission) | Zotero 中文样式 | [浙江工商大学杂志社2026年5月20日发布的《商业经济与管理》编排格式模板](https://zzs.zjgsu.edu.cn/2026/0520/c4533a223180/page.htm) |
| [《首都医科大学学报》论著投稿稿](capital-medical-university-regular-article-cn-submission) | `gb-t-7714-2015-numeric` | [《首都医科大学学报》编辑部投稿稿约](https://journal03.magtech.org.cn/Jweb_sdykdxxb/CN/column/column6.shtml) |
| [华中师范大学学报（人文社会科学版）](ccnu-humanities-social-sciences-journal-cn-submission) | Zotero 中文样式 | [华中师范大学学报人文社科版投稿须知](https://journal.ccnu.edu.cn/sk/CN/column/item87.shtml) |
| [《中南大学学报（自然科学版）》投稿稿](central-south-university-natural-science-cn-submission) | Zotero 中文样式 | [《中南大学学报（自然科学版）》来稿须知](https://tougao.csu.edu.cn/journalx_xb/basicinfo/viewHtmlFile.action?id=8) |
| [《中南林业科技大学学报》投稿稿](central-south-university-of-forestry-and-technology-journal-cn-submission) | Zotero 中文样式 | [《中南林业科技大学学报》编辑部投稿须知](https://zkxb.csuft.edu.cn/Upload/Park/dcb68a1e-c847-41d5-8abf-f253f6f82542.pdf) |
| [《中央财经大学学报》投稿稿](journal-of-cufe-cn-submission) | Zotero 中文样式 | [《中央财经大学学报》现行投稿指南（2026-01-04官方征稿引述）](https://xbbjb.cufe.edu.cn/CN/column/column6.shtml) |
| [Journal of Chemical Process Engineering 英文投稿稿件](journal-of-chemical-process-engineering-en-submission) | `ieee` | [Current JCPE author guidelines and Word manuscript template](https://jurnal.fti.umi.ac.id/index.php/JCPE/Author_Guidelines) |
| [中国农业大学学报（自然科学版）](cau-natural-sciences-journal-cn-submission) | Zotero 中文样式 | [《中国农业大学学报》官网下载专区（投稿模板）](https://nydx.publish.founderss.cn/cn/newsInfo/12257/0) |
| [《煤炭学报》投稿稿](journal-of-china-coal-society-submission) | `gb-t-7714-2015-numeric` | [《煤炭学报》编辑部投稿须知](https://mtxb.cbpt.cnki.net/EditorB2N/PromptPageInfo.aspx?c=1&t=v) |
| [《中国矿业大学学报》中文投稿稿](journal-of-china-university-of-mining-and-technology-cn-submission) | Zotero 中文样式 | [中国矿业大学学报编辑部论文模板](https://kdxb.cumt.edu.cn/info/1066/1248.htm) |
| [中国建筑与城市规划杂志（英文）](journal-of-chinese-architecture-and-urbanism-en-submission) | `apa` | [AccScience official JCAU author instructions and Word templates](https://accscience.com/journal/JCAU/instructions) |
| [中华文化论坛投稿](journal-of-chinese-culture-cn-submission) | Zotero 中文样式 | [2026年第5期《中华文化论坛》注释标引规范及正式论文](https://zhwl.cbpt.cnki.net/portal/journal/portal/client/paper/8fee4c828cc4ccf20de70278eeba7966) |
| [中国史研究投稿论文](journal-of-chinese-historical-studies-cn-submission) | Zotero 中文样式 | [《中国史研究》2026年新平台及2024年10月10日来稿须知](https://lsxb.ajcass.com/cn/skzgsyj) |
| [《中文信息学报》投稿稿](jcip-cn-submission) | Zotero 中文样式 | [中文信息学报正刊投稿模板与2026参考文献规范](https://jcip.cipsc.org.cn/download-center) |
| [《中国食品学报》投稿稿](journal-of-chinese-institute-of-food-science-and-technology-cn-submission) | `gb-t-7714-2015-numeric` | [中国食品科学技术学会：《中国食品学报》征稿简则](https://www.cifst.org.cn/index.php?c=show&id=997) |
| [《动力工程学报》投稿稿](journal-of-chinese-society-of-power-engineering-cn-submission) | Zotero 中文样式 | [《动力工程学报》作者中心官方投稿须知](https://jcspe1.speri.com.cn/Journalx_dlgcxb/basicinfo/viewHtmlFile.action?id=8) |
| [妇女研究论丛投稿](journal-of-chinese-womens-studies-cn-submission) | Zotero 中文样式 | [《妇女研究论丛》2026年第4期正式版式及编辑部现行投稿指南（官方原格式规范未开放获取）](https://szxy.ahu.edu.cn/_upload/article/files/16/64/d7e0f4e54cec95dc7ca0a44dc955/37214694-6147-4a3c-99b1-1b45b042bb53.pdf) |
| [《重庆交通大学学报（自然科学版）》投稿稿](journal-of-chongqing-jiaotong-university-natural-science-cn-submission) | Zotero 中文样式 | [《重庆交通大学学报（自然科学版）》投稿须知（编辑部2023-08-10，2026-06-17声明同页）](https://eshukan.com/sci/scidisplayj.aspx?jid=2857&jtype=0) |
| [《临床皮肤科杂志》投稿稿](journal-of-clinical-dermatology-cn-submission) | Zotero 中文样式 | [《临床皮肤科杂志》2026年12月8日发布新稿约（2027年改版）](https://www.linpi.com.cn/upload/2026/12/08/34898cb9b9064e38b6f5b8c45010da04.pdf) |
| [《临床耳鼻咽喉头颈外科杂志》投稿稿](journal-of-clinical-otorhinolaryngology-cn-submission) | Zotero 中文样式 | [华中科技大学同济医学院附属协和医院杂志社统一稿约](https://lceh.whuhzzs.com/whxhyy-upload/news/index/2022614172111157.pdf) |
| [临床放射学杂志投稿稿](journal-of-clinical-radiology-cn-submission) | Zotero 中文样式 | [《临床放射学杂志》现行投稿须知（2025-09-02）](https://www.lcfsxzz.com/CN/column/item8.shtml) |
| [传播科学研究期刊投稿模板](journal-of-communication-science-researches-submission) | `apa` | [JCSR 2026 official manuscript writing rules](https://dergipark.org.tr/en/pub/ibadergi/writing-rules) |
| [比较教育学报](journal-of-comparative-education-cn-submission) | Zotero 中文样式 | [《比较教育学报》现行投稿须知；2026年第2期原刊引文（脚注按页重编号）](https://wgzx.cbpt.cnki.net/portal/journal/portal/client/news/wgzx_f177d75c-ec49-40a3-9374-0705d790befb) |
| [比较法研究投稿](journal-of-comparative-law-cn-submission) | Zotero 中文样式 | [《比较法研究》现行投稿须知与注释体例](https://bjfy.cbpt.cnki.net/EditorIN/PromptPageInfo.aspx?c=1&t=v) |
| [《计算机应用》正刊 PDF 初投稿](joca-cn-pdf-initial-submission) | Zotero 中文样式 | [《计算机应用》正刊 2026 作者投稿模板](https://www.joca.cn/CN/column/column9.shtml) |
| [计算机研究与发展投稿稿](crad-cn-submission) | Zotero 中文样式 | [《计算机研究与发展》编辑部正刊模板](https://crad.ict.ac.cn/ziliaoxiazai) |
| [《计算机辅助设计与图形学学报》投稿稿](jcad-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [编辑部论文写作模板与投稿指南](https://www.jcad.cn/news/185) |
| [当代亚太 投稿论文](contemporary-asia-pacific-studies-cn-submission) | Zotero 中文样式 | [《当代亚太》2024年12月31日投稿须知、2025年6月26日匿名化通知及2026年第1期](https://journal34.magtechjournal.com/ddyt/CN/folder/1/news) |
| [《密码学报（中英文）》中文投稿稿](jcr-cryptologic-research-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《密码学报》当前投稿须知及同版中文 LaTeX 样张](https://www.jcr.cacrnet.org.cn/CN/column/column10.shtml) |
| [大连海事大学学报](journal-of-dalian-maritime-university-cn-submission) | `gb-t-7714-2025-numeric` | [《大连海事大学学报》编辑部最终版论文模板](https://xb.dlmu.edu.cn/CN/item/downloadFile.do?id=10) |
| [《大连理工大学学报（社会科学版）》投稿稿](dlut-social-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《大连理工大学学报（社会科学版）》论文格式](https://xbsk.dlut.edu.cn/info/1919/4141.htm) |
| [《数据采集与处理》中文投稿稿](data-acquisition-and-processing-cn-submission) | `gb-t-7714-2015-numeric` | [编辑部：英文长摘要、关键词及 Highlights 写作提示](https://sjcj.nuaa.edu.cn/sjcjycl/news/view/20260317090452001) |
| [自然辩证法通讯投稿](journal-of-dialectics-of-nature-cn-submission) | `gb-t-7714-2015-numeric` | [《自然辩证法通讯》现行投稿须知及2026年第48卷第10期、提前发布的2027年第49卷第1期](https://jdn.ucas.ac.cn/home/tougao/index) |
| [远程教育杂志 投稿论文](journal-of-distance-education-cn-submission) | `gb-t-7714-2025-author-date` | [《远程教育杂志》2026年第4期参考文献著录示例（2026-07-01起）；2026年第5期正式刊文](https://www.cqvip.com/doc/journal/7204112319?expireTime=1811613170736&resourceId=7204112319&sign=150405053dc3f7478e28b8024e582a9720ab46a1f3120bf75ac7cc316dc83e07&type=1) |
| [《东华大学学报（自然科学版）》投稿稿](donghua-university-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [东华大学学报（自然科学版）编辑部《稿件模板2026》](https://dhdz.cbpt.cnki.net/portal) |
| [《排灌机械工程学报》投稿稿](journal-of-drainage-and-irrigation-machinery-engineering-cn-submission) | `gb-t-7714-2015-author-date` | [《排灌机械工程学报》2021-12-01官方作者指南（现行页面）](https://zzs.ujs.edu.cn/pgjxgcxb/CN/column/item280.shtml) |
| [Journal of Earth System Science](journal-of-earth-system-science-en-submission) | `springer-mathphys-author-date` | [Springer Journal of Earth System Science official Information for Authors](https://link.springer.com/journal/12040/submission-guidelines) |
| [华东师范大学学报（教育科学版） 投稿论文](ecnu-journal-education-sciences-cn-submission) | `apa` | [《华东师范大学学报（教育科学版）》投稿指南（2023年4月27日）](https://www.xb.ecnu.edu.cn/c9/fa/c40460a510458/page.htm) |
| [《华东师范大学学报（哲学社会科学版）》中文投稿稿](ecnu-philosophy-and-social-sciences-journal-cn-submission) | Zotero 中文样式 | [华东师范大学学报期刊社哲学社会科学版投稿须知与文献引证技术规范](https://www.xb.ecnu.edu.cn/69/d9/c27902a289241/page.htm) |
| [Journal of Ecological Engineering](journal-of-ecological-engineering-en-submission) | `apa` | [Journal of Ecological Engineering author guidelines and official manuscript template](https://www.jeeng.net/Instructions-for-Authors,25.html) |
| [经济与管理学刊（卡托维兹经济大学）](journal-of-economics-and-management-katowice-en-submission) | `apa` | [JEM official Word template for submission and revision](https://www.ue.katowice.pl/fileadmin/user_upload/jem/JEM_Template_for_SUBMISSION_and_REVISION.docx) |
| [Journal of Education and e-Learning Research 投稿稿](journal-of-education-and-e-learning-research-en-submission) | `apa` | [Journal of Education and e-Learning Research Instructions for Authors](https://asianonlinejournals.com/index.php/JEELR/Instructions) |
| [教育学报投稿稿](journal-of-educational-studies-cn-submission) | Zotero 中文样式 | [《教育学报》现行官方投稿须知与2025年第3期样刊](https://xkjy.cbpt.cnki.net/EditorHN/PromptPageInfo.aspx?c=1&t=v) |
| [Journal of Educational Technology and Online Learning 投稿稿](jetol-en-submission) | `apa` | [JETOL Author Guidelines and official submission templates, 2026-12-21](https://dergipark.org.tr/en/pub/jetol/writing-rules) |
| [《电子与信息学报》匿名投稿](jeit-cn-review-submission) | `gb-t-7714-2015-numeric` | [《电子与信息学报》编辑部投稿指南和投稿细则](https://www.jeit.ac.cn/news/zhinan.htm) |
| [JEATech 英文投稿稿件](journal-of-engineering-and-applied-technology-en-submission) | `ieee` | [Author Guidelines and official manuscript template](https://journal.uny.ac.id/index.php/jeatech/author-guidelines) |
| [《Journal of Engineering Education》投稿稿](journal-of-engineering-education-en-submission) | `apa` | [Wiley/ASEE Journal of Engineering Education — Author Guidelines](https://onlinelibrary.wiley.com/page/journal/21689830/homepage/ForAuthors.html) |
| [《Journal of English Language and Linguistics》投稿稿](jel-buriram-research-en-submission) | `apa` | [JEL Research Article Template and Author Guidelines](https://so17.tci-thaijo.org/index.php/JEL/Article-Template) |
| [Journal of Environmental Science and Sustainable Development 英文投稿模板](journal-of-environmental-science-and-sustainable-development-en-submission) | `apa` | [Official submission style guide](https://scholarhub.ui.ac.id/jessd/styleguide.html) |
| [Journal of Ethnic and Cultural Studies 投稿稿](jecs-en-submission-2027) | `apa` | [JECS author guidelines and official issue 1 (2027) templates](https://ejecs.org/index.php/JECS/about/submissions) |
| [财经研究](journal-of-finance-and-economics-sufe-cn-submission) | `gb-t-7714-2015-author-date` | [上海财经大学《财经研究》投稿指南](https://qks.sufe.edu.cn/J/CJYJ/SubmissionGuidelines) |
| [《金融研究》投稿稿](journal-financial-research-cn-double-blind-submission) | Zotero 中文样式 | [《金融研究》编辑部投稿体例](https://www.jryj.org.cn/CN/column/column3.shtml) |
| [水产学报投稿](journal-of-fisheries-of-china-cn-submission) | Zotero 中文样式 | [《水产学报》投稿须知及2026-04-09写作模板](https://www.china-fishery.com/uploadfile/news_images/scxuebao/2026-04-09/%E6%B0%B4%E4%BA%A7%E5%AD%A6%E6%8A%A5%E6%A8%A1%E6%9D%BF.pdf) |
| [《中国水产科学》中文研究论文投稿稿](journal-of-fishery-sciences-of-china-cn-submission) | Zotero 中文样式 | [《中国水产科学》官方投稿指南及写作模板](https://www.fishscichina.com/zgsckx/site/menu/20200305130147001) |
| [Journal of Fluid Mechanics 常规投稿稿](journal-of-fluid-mechanics-en-standard-submission) | `chicago-author-date` | [Journal of Fluid Mechanics — Preparing your materials](https://www.cambridge.org/core/journals/journal-of-fluid-mechanics/information/author-instructions/preparing-your-materials) |
| [《外国语（上海外国语大学学报）》投稿稿](journal-of-foreign-languages-cn-submission) | `gb-t-7714-2015-author-date` | [上海外语教育出版社《外国语》投稿须知](https://www.sflep.com/show-26-6-1.html) |
| [果树学报投稿论文](journal-of-fruit-science-cn-submission) | Zotero 中文样式 | [《果树学报》2026年1月修订投稿须知与论文模板](https://gskk.cbpt.cnki.net/EditorAN/PromptPageInfo.aspx?c=1&t=v) |
| [燃料化学学报（中英文）投稿论文](journal-of-fuel-chemistry-and-technology-cn-submission) | Zotero 中文样式 | [《燃料化学学报（中英文）》2026年第54卷第3期正式论文](https://files.sciengine.com/pdfs/2097-213X/490B0BCBAD8246008D0F0C16E9F03540.pdf) |
| [《福州大学学报（自然科学版）》投稿稿](fuzhou-university-journal-natural-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [福州大学学报编辑部《自然科学版》论文文稿基本构成与写作要求](https://xbzrb1.fzu.edu.cn/ch/common_item.aspx?menu_id=20130107011853001&parent_id=20121122032211001) |
| [《甘肃农业大学学报》中文投稿稿](gansu-agricultural-university-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《甘肃农业大学学报》编辑部投稿须知、参考文献规范](https://xb.gsau.edu.cn/CN/column/column8.shtml) |
| [Journal of Geographical Sciences 投稿稿](journal-of-geographical-sciences-en-submission) | Zotero 中文样式 | [Journal of Geographical Sciences – Information for Authors](https://link.springer.com/journal/11442/submission-guidelines) |
| [《测绘地理信息》中文投稿稿](geospatial-information-and-surveying-cn-submission) | `gb-t-7714-2015-numeric` | [《测绘地理信息》编辑部通用论文模板](https://chxg.cbpt.cnki.net/portal/journal/portal/client/download/chxg_54253c13-816a-4cda-85b4-048f7444fa78?t=%E4%B8%8B%E8%BD%BD%E4%B8%AD%E5%BF%83) |
| [地质力学学报](journal-of-geomechanics-cn-submission) | `gb-t-7714-2015-author-date` | [《地质力学学报》编辑部文稿书写细则与模板](https://journal.geomech.ac.cn/fileDZLXXB/cms/news/info/2023/03/916536cd691e45ff8fe38a60b25ddf7b/%E5%9C%B0%E8%B4%A8%E5%8A%9B%E5%AD%A6%E5%AD%A6%E6%8A%A5%E6%96%87%E7%A8%BF%E4%B9%A6%E5%86%99%E7%BB%86%E5%88%99%202023.pdf) |
| [《全球能源互联网》中文投稿稿](journal-of-global-energy-interconnection-cn-submission) | Zotero 中文样式 | [编辑部当前链接《全球能源互联网》模板与编写指南2023版](https://www.gei-journal.com/others/%E3%80%8A%E5%85%A8%E7%90%83%E8%83%BD%E6%BA%90%E4%BA%92%E8%81%94%E7%BD%91%E3%80%8B%E6%A8%A1%E6%9D%BF%E4%B8%8E%E7%BC%96%E5%86%99%E6%8C%87%E5%8D%972023%E7%89%88.doc) |
| [《研究生教育研究》中文投稿稿](graduate-education-research-cn-submission) | `gb-t-7714-2015-numeric` | [《研究生教育研究》编辑部投稿模板与征稿细则](https://journal.ustc.edu.cn/ch/first_menu.aspx?parent_id=20141009015925001) |
| [图学学报投稿](journal-of-graphics-cn-submission) | `gb-t-7714-2015-numeric` | [《图学学报》官方投稿模板（中国图学学会2026年大会征文通知附件1）](https://www.cgn.net.cn/cms/news/100000/0000000021/34904ab4378f48719d2962b8fe46614d.shtml) |
| [《地下水科学与工程》英文投稿稿](journal-of-groundwater-science-and-engineering-en-submission) | `elsevier-harvard` | [JGSE Guidelines for authors and Word template](https://journal.hep.com.cn/jgse/EN/guidelines) |
| [广东财经大学学报](journal-of-guangdong-university-of-finance-and-economics-cn-submission) | `gb-t-7714-2025-numeric` | [广东财经大学学报编辑部来稿格式要求](https://xb.gdufe.edu.cn/news/gonggao/0343e978-455f-4f7c-8d1c-84d25e3f9bc9.htm) |
| [《广西大学学报（自然科学版）》投稿稿](guangxi-university-journal-natural-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [《广西大学学报（自然科学版）》编辑部2026征稿简则](https://gxkz.cbpt.cnki.net/portal/journal/portal/client/news/gxkz_edca67f1-933b-4333-9a17-bef1ed66abd7) |
| [《贵州财经大学学报》投稿稿](journal-of-guizhou-university-of-finance-and-economics-cn-submission) | Zotero 中文样式 | [《贵州财经大学学报》编辑部：投稿指南](https://gcxb.gufe.edu.cn/CN/column/column12.shtml) |
| [《哈尔滨工业大学学报》中文投稿稿](journal-of-hit-cn-submission) | `gb-t-7714-2015-numeric` | [哈尔滨工业大学学术期刊中心：《哈尔滨工业大学学报》投稿要求](https://jc.hit.edu.cn/2023/1201/c18701a335738/page.htm) |
| [合肥工业大学学报（自然科学版）](hfut-natural-science-journal-cn-submission) | `gb-t-7714-2025-numeric` | [《合肥工业大学学报（自然科学版）》编辑部排版格式及相关要求](https://xbzzs.hfut.edu.cn/xbzk/downloads/index.html?id=415) |
| [《河南农业大学学报》投稿稿](henan-agricultural-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《河南农业大学学报》编辑部投稿稿格式模板](https://nnxb.cbpt.cnki.net/portal) |
| [《河南师范大学学报（自然科学版）》投稿稿](htu-natural-science-journal-submission) | `gb-t-7714-2015-numeric` | [《河南师范大学学报（自然科学版）》投稿需知](https://www.htu.edu.cn/nature/tgxz/list.htm) |
| [《河南理工大学学报（自然科学版）》投稿稿](hpu-natural-science-cn-submission) | Zotero 中文样式 | [河南理工大学·编辑部格式规范与投稿模板](https://xuebao.hpu.edu.cn/info/10440/85936.htm) |
| [《河南科技大学学报（自然科学版）》投稿稿](haust-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [《河南科技大学学报（自然科学版）》编辑部投稿稿格式模板](https://lygx.cbpt.cnki.net/portal/journal/portal/client/news/LYGX_98b47930-5e45-4f40-8d24-47949651169e) |
| [《河南工业大学学报（社会科学版）》投稿稿](haut-journal-social-sciences-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《河南工业大学学报（社会科学版）》编辑部投稿稿格式模板](https://zzgz.cbpt.cnki.net/portal/journal/portal/client/download/zzgz_31c34a3d-9f23-4456-80ca-f5001b2a0180) |
| [高等教育研究 投稿论文](journal-of-higher-education-cn-submission) | `gb-t-7714-2015-numeric` | [《高等教育研究》官网来稿须知、2026-03-14网络首发及2025年第2期原刊](https://high.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [高校教育管理 投稿论文](journal-of-higher-education-management-cn-submission) | Zotero 中文样式 | [《高校教育管理》2026年征稿启事及2026年第3期原刊](https://zzs.ujs.edu.cn/gxjygl/CN/column/item300.shtml) |
| [《公路交通科技》投稿稿](journal-of-highway-and-transportation-research-and-development-cn-submission) | Zotero 中文样式 | [《公路交通科技》2023-01-02现行投稿指南（与2026年第1卷期原刊对照）](https://www.gljtkj.com/CN/column/item10.shtml) |
| [《史学月刊》投稿稿](journal-of-historical-science-cn-submission) | Zotero 中文样式 | [河南大学《史学月刊》官网2018年第7期注释规范与现挂敬告作者、2025年第5期正式样刊](https://sxyk.henu.edu.cn/info/1017/1904.htm) |
| [湖北民族大学学报（哲学社会科学版）投稿](journal-of-hubei-minzu-university-philosophy-social-sciences-cn-submission) | Zotero 中文样式 | [《湖北民族大学学报（哲学社会科学版）》注释及文献引证规范（2022-11-18）](https://hbza.cbpt.cnki.net/portal/journal/portal/client/news/hbza_dec37dc4-4dd7-4669-bce7-d1a4cde4b4a2) |
| [水利学报投稿](journal-of-hydraulic-engineering-cn-submission) | Zotero 中文样式 | [《水利学报》现行投稿须知、2026-09-30论文样板及版式要求](https://www.sciengine.com/JHE/authorCenter) |
| [《水力发电学报》投稿稿](journal-of-hydroelectric-engineering-cn-submission) | Zotero 中文样式 | [《水力发电学报》现行投稿须知（编辑部原文转载；排版依2022-11官Word）](https://eshukan.com/sci/scidisplayj.aspx?jid=4462&jtype=0) |
| [《中国图象图形学报》投稿稿](cjig-cn-submission) | Zotero 中文样式 | [《中国图象图形学报》现行撰稿要求与官方2026体例](https://www.cjig.cn/zh/info/13448/) |
| [管理工程学报投稿](journal-of-industrial-engineering-and-engineering-management-cn-submission) | `gb-t-7714-2015-numeric` | [《管理工程学报》官方投稿规范（2023修订）与投稿版Word模板，2026现行作者须知](https://glgu.cbpt.cnki.net/EditorGN/DownloadWebFiles.aspx?fid=8c967fb3-3d72-4f46-99a7-2df7f53dbace) |
| [《信息安全研究》投稿稿](journal-of-information-security-research-cn-submission) | Zotero 中文样式 | [《信息安全研究》现行官网正刊论文模板及投稿须知，2026年检索](https://www.sicris.cn/CN/column/column8.shtml) |
| [Journal of Information Technology in Construction 投稿论文](itcon-en-submission) | `apa` | [ITcon formatting guide for authors and 2027 template](https://www.itcon.org/for-authors) |
| [《红外与毫米波学报》投稿稿](jimw-cn-submission) | Zotero 中文样式 | [《红外与毫米波学报》编辑委员会征稿简则](https://journal.sitp.ac.cn/hwyhmb/hwyhmbcn/site/menu/20090104132528001) |
| [JICE 土木工程英文投稿稿件](journal-of-infrastructural-in-civil-engineering-en-submission) | `ieee` | [Author Guidelines and official manuscript templates](https://publikasi.teknokrat.ac.id/index.php/jice/authorguidelines) |
| [《集成电路与嵌入式系统》投稿稿](journal-integrated-circuits-embedded-systems-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《集成电路与嵌入式系统》编辑部正式投稿稿模板](https://jices.buaa.edu.cn/xzzx.htm) |
| [《Journal of Integrated Elementary Education》研究论文投稿稿](journal-of-integrated-elementary-education-en-submission) | `apa` | [JIEEd official article template, 20 November 2026](https://journal.walisongo.ac.id/index.php/jieed/article-template) |
| [Journal of International Studies（CSR）投稿稿](journal-of-international-studies-csr-en-submission) | `apa` | [Journal of International Studies (CSR) Instructions for Authors](https://www.jois.eu/index.php?en_instructions-for-authors,4=) |
| [国际贸易问题 投稿论文](journal-of-international-trade-cn-submission) | `gb-t-7714-2025-numeric` | [《国际贸易问题》2026-08-19官网投稿指南与2026年第1期正文](https://gjmw.cbpt.cnki.net/portal/journal/portal/client/news/GJMW_2b1566e1-05d8-4eed-bb49-a8a4bf984967) |
| [《Journal of Internet Technology》投稿稿](journal-of-internet-technology-ndhu-en-submission) | `ieee` | [Journal of Internet Technology — Author Guidelines and submission template](https://jit.ndhu.edu.tw/about/submissions) |
| [《吉林大学学报（工学版）》投稿稿](jilin-university-engineering-journal-cn-submission) | Zotero 中文样式 | [《吉林大学学报（工学版）》编辑部公开稿约和稿件模板](https://xbgxb.jlu.edu.cn/cn/newsInfo/597/0) |
| [《中国图书馆学报》投稿稿](journal-library-science-china-cn-submission) | `gb-t-7714-2015-numeric` | [《中国图书馆学报》编辑部投稿指南](https://www.jlis.cn/jtlsc/ch/first_menu.aspx?parent_id=20080416210958001) |
| [管理与经济研究期刊英文投稿模板](journal-of-management-and-economics-research-en-submission) | `apa` | [YEAD 2026 official manuscript instructions and anonymous Word](https://dergipark.org.tr/en/pub/yead/writing-rules) |
| [《Journal of Management Information Systems》投稿稿](jmis-research-submission) | `journal-of-management-information-systems` | [Journal of Management Information Systems Information for Contributors](https://www.jmis-web.org/info-for-contributors) |
| [《管理科学学报》投稿稿](journal-management-sciences-china-cn-blind-submission) | `gb-t-7714-2015-numeric` | [天津大学《管理科学学报》编辑部投稿指南](https://jmsc.tju.edu.cn/jmsc/site/menu/20070624153255001) |
| [《Journal of Marine Science and Technology–Taiwan》投稿稿](journal-of-marine-science-technology-ntou-en-submission) | `ieee` | [NTOU JMST–Taiwan — Guide for Contributors and Word Template](https://jmstt.ntou.edu.tw/journal/contributor_guide.html) |
| [《材料与冶金学报》投稿稿](journal-of-materials-and-metallurgy-cn-submission) | `gb-t-7714-2015-numeric` | [《材料与冶金学报》编辑部投稿指南和官网下载中心论文样稿](https://huji.cbpt.cnki.net/portal) |
| [《材料工程》投稿稿](journal-of-materials-engineering-cn-submission) | Zotero 中文样式 | [《材料工程》官方论文模板（2025-12-23更新）及投稿须知](https://jme.biam.ac.cn/CN/column/column14.shtml) |
| [《数学杂志》（武汉大学）中文投稿稿](whu-journal-of-mathematics-cn-submission) | `gb-t-7714-2015-numeric` | [《数学杂志》投稿须知及中英文模板](https://sxzz.whu.edu.cn/sxzz/ch/common_item.aspx?menu_id=20120428142122001&parent_id=20120428114816001) |
| [数学教育学报投稿](journal-of-mathematics-education-cn-submission) | `gb-t-7714-2015-numeric` | [《数学教育学报》2023-09-11现行投稿须知](https://jyxb.tjnu.edu.cn/info/1148/3185.htm) |
| [Journal of Mechanical Engineering and Sciences 研究论文投稿稿](jmes-research-article-en-submission) | `ieee` | [UMPSA Press — JMES Guide for Authors](https://journal.ump.edu.my/index.php/jmes/guideline) |
| [机械工程学报投稿](journal-of-mechanical-engineering-cn-submission) | Zotero 中文样式 | [《机械工程学报》论文投稿模板、写作要求及重点提示（南京航空航天大学2022-03-24发布）](https://mlvc.nuaa.edu.cn/2022/0324/c15522a278265/page.htm) |
| [Journal of Mechanical Science and Technology 投稿稿](journal-of-mechanical-science-and-technology-en-submission) | `ieee` | [JMST Instructions for Authors (August 2026) and KSME Word template](https://link.springer.com/journal/12206/submission-guidelines) |
| [采矿与安全工程学报投稿](journal-of-mining-and-safety-engineering-cn-submission) | Zotero 中文样式 | [《采矿与安全工程学报》2026征稿简则；官网现行投稿指南及论文格式说明（HTTP column3/column5、2020-07-20下载版）](https://coaa.istic.ac.cn/openjournal/periodicalArticle/0120261102684445) |
| [Journal of Mining and Metallurgy, Section B: Metallurgy 投稿稿](journal-of-mining-and-metallurgy-section-b-en-submission) | `elsevier-with-titles` | [JMMB — Instructions for Authors](https://jmmab.com/instructions-for-authors/) |
| [《现代金融研究》（原《金融论坛》）投稿稿](journal-of-modern-finance-cn-submission) | Zotero 中文样式 | [《现代金融研究》2025年第5期封三投稿体例（编辑部原稿约转载）](https://eshukan.com/sci/scidisplayj.aspx?jid=7082) |
| [《南京大学学报（自然科学版）》中文投稿稿](nanjing-university-natural-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [《南京大学学报（自然科学版）》编辑部论文写作模板](https://jns.nju.edu.cn/CN/item/downloadFile.do?id=80) |
| [南京艺术学院学报（美术与设计版） 投稿论文](nua-fine-arts-design-cn-submission) | Zotero 中文样式 | [南京艺术学院官网2024-08-29投稿须知；2026年第2期原貌阅读对照](https://www.nua.edu.cn/2024/0829/c6154a108531/page.htm) |
| [国家教育行政学院学报](naea-journal-cn-submission) | `gb-t-7714-2015-numeric` | [国家教育行政学院《稿件格式要求》](https://www.naea.edu.cn/eportal/fileDir/library/resource/cms/article/82787/108224/2023060209523675071.pdf#page=2) |
| [《中国国家博物馆馆刊》投稿稿](journal-of-national-museum-of-china-cn-submission) | `gb-t-7714-2015-note` | [中国国家博物馆馆刊征稿启事](https://www.chnmuseum.cn/yj/kydt/202009/t20200918_247720.shtml) |
| [自然资源学报](journal-of-natural-resources-cn-submission) | `gb-t-7714-2015-numeric` | [《自然资源学报》编辑部投稿指南及投稿须知](https://www.jnr.ac.cn/CN/column/column76.shtml) |
| [《湖南师范大学自然科学学报》投稿稿](hunan-normal-university-natural-science-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《湖南师范大学自然科学学报》编辑部投稿须知](https://hnsz.cbpt.cnki.net/EditorE2N/PromptPageInfo.aspx?c=1&t=v) |
| [《神经解剖学杂志》论著投稿稿](journal-of-neuroanatomy-original-article-cn-submission) | `gb-t-7714-2015-numeric` | [《神经解剖学杂志》编辑部投稿须知](https://sjjp.cbpt.cnki.net/portal/journal/portal/client/news/sjjp_d748e890-40b3-42c5-bb34-1fe2a1274882) |
| [《华北电力大学学报（自然科学版）》投稿稿](ncepu-journal-natural-sciences-cn-submission) | `chinese-gb7714-2005-numeric` | [《华北电力大学学报（自然科学版）》编辑部投稿稿格式模板](https://hbdl.cbpt.cnki.net/portal/journal/portal/client/download/HBDL_54253c13-816a-4cda-85b4-048f7444fa78) |
| [《华北水利水电大学学报（自然科学版）》投稿稿](north-china-water-resources-electric-power-journal-cn-submission) | `gb-t-7714-2025-numeric` | [《华北水利水电大学学报（自然科学版）》编辑部现行投稿规范与模板](https://hbsl.cbpt.cnki.net/portal/journal/portal/client/news/ba6bd16404d974c6e52f27348b84b79b) |
| [北方民族大学学报（哲学社会科学版）投稿稿](north-minzu-university-journal-social-sciences-cn-submission) | Zotero 中文样式 | [《北方民族大学学报》（哲社版）2025年1期原刊及2026现行投稿须知](https://www.ims.sdu.edu.cn/__local/9/3B/BE/F90AC616339FE6A75F648A8985D_B0FCA1F1_20545C.pdf) |
| [《西北农林科技大学学报（社会科学版）》投稿稿](journal-of-northwest-af-university-social-science-cn-submission) | Zotero 中文样式 | [主办方期刊目录与2025第4期刊内来稿须知、2026年10月网络首发版式](https://kyy.nwsuaf.edu.cn/kjqk/xbqk/index.htm) |
| [西北民族研究 投稿论文](journal-of-northwestern-ethnic-studies-cn-submission) | `chinese-gb7714-2005-numeric` | [《西北民族研究》投稿须知（2025年1月1日）](https://www.xbmu.edu.cn/xbmzyj/info/1081/1131.htm) |
| [《护理学杂志》护理研究投稿稿](journal-of-nursing-science-cn-blind-submission) | `gb-t-7714-2015-numeric` | [同济医学院《护理学杂志》编辑部稿约](https://hlxzz.tjh.com.cn/ch/first_menu.aspx?parent_id=20170607041215097) |
| [Journal of Nusantara Studies 投稿稿](journal-of-nusantara-studies-en-submission) | `apa-6th-edition` | [Journal of Nusantara Studies Author Guidelines](https://journal.unisza.edu.my/jonus/index.php/jonus/about/submissions) |
| [Journal of Ocean University of China 投稿稿](journal-of-ocean-university-of-china-en-submission) | `springer-basic-author-date-no-et-al-with-issue` | [Journal of Ocean University of China – Instructions for Authors](https://link.springer.com/journal/11802/submission-guidelines) |
| [北京大学学报（哲学社会科学版）投稿](journal-of-peking-university-philosophy-and-social-sciences-cn-submission) | Zotero 中文样式 | [《北京大学学报（哲学社会科学版）》官方现行论文模板与编排规范、2026年第6期](https://bdzk.cbpt.cnki.net/EditorAN/PromptPageInfo.aspx?c=3&t=v) |
| [体育学刊投稿稿](journal-of-physical-education-cn-submission) | `chinese-gb7714-2005-numeric` | [《体育学刊》现行来稿格式与撰写要求（修订版）](https://tyxk.scnu.edu.cn/tougaoxuzhi/geshiyaoqiu/) |
| [《植物遗传资源学报》中文投稿稿](journal-of-plant-genetic-resources-cn-submission) | Zotero 中文样式 | [《植物遗传资源学报》编辑部论文模板](https://www.zwyczy.cn/zwyczyxb/site/menus/20201113094600001) |
| [《植物保护学报》投稿稿](journal-of-plant-protection-cn-submission) | Zotero 中文样式 | [《植物保护学报》官网现行投稿指南及2016-12-26最新参考文献格式](https://zwbhxb.ijournals.cn/ch/first_menu.aspx?parent_id=20081122190830001) |
| [《塑性工程学报》投稿稿](journal-of-plasticity-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《塑性工程学报》编辑部《中文模板》及《论文写作要求》](https://sxgc.cbpt.cnki.net/portal) |
| [Journal of Population and Social Studies 投稿稿](journal-of-population-and-social-studies-en-submission) | `apa` | [Journal of Population and Social Studies: Guidelines for Preparing Manuscripts](https://so03.tci-thaijo.org/index.php/jpss/manuscripts_guidelines) |
| [实用口腔医学杂志投稿论文](journal-of-practical-stomatology-cn-submission) | Zotero 中文样式 | [《实用口腔医学杂志》2024年第1期稿约及2025年第4期原刊](https://www.fx361.com/page/2024/0508/23789009.shtml) |
| [《心理科学》投稿稿](journal-of-psychological-science-cn-submission) | Zotero 中文样式 | [《心理科学》官方投稿须知](https://jps.ecnu.edu.cn/CN/column/column3.shtml) |
| [《公共管理学报》投稿稿](journal-of-public-management-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《公共管理学报》现行投稿须知](https://gggl.cbpt.cnki.net/portal/) |
| [《数量经济技术经济研究》投稿稿](journal-quantitative-technical-economics-cn-submission) | `gb-t-7714-2015-author-date` | [《数量经济技术经济研究》官方投稿须知与体例](https://www.jqte.net/sljjjsjjyj/ch/index.aspx) |
| [雷达学报投稿](journal-of-radars-cn-submission) | Zotero 中文样式 | [《雷达学报》现行投稿须知及官方论文格式（2021年7月）](https://radars.ac.cn/news/tougaoxuzhi.htm) |
| [制冷学报投稿论文](journal-of-refrigeration-cn-submission) | Zotero 中文样式 | [《制冷学报》官网投稿须知（2026现行版）](https://www.zhilengxuebao.com/zh/info/13410/) |
| [中国人民大学学报 投稿论文](journal-of-renmin-university-of-china-cn-submission) | Zotero 中文样式 | [《中国人民大学学报》体例要求（2021年7月26日）](https://xuebao.ruc.edu.cn/CN/column/item19.shtml) |
| [民族教育研究 投稿论文](journal-of-research-on-education-for-ethnic-minorities-cn-submission) | `gb-t-7714-2015-numeric` | [《民族教育研究》2025年第4期敬告读者及2026年第1期原刊全文](https://eshukan.com/sci/scidisplayj.aspx?jid=10241&jtype=0) |
| [美食研究投稿论文](journal-of-researches-on-dietetic-science-and-culture-cn-submission) | Zotero 中文样式 | [扬州大学《美食研究》投稿格式要求（现行公开版）](https://lyxy.yzu.edu.cn/__local/4/AF/EC/7E3CDDAAB46974B9686066C53D6_B793D182_550BE.pdf) |
| [Journal of Resources and Ecology 投稿稿](journal-of-resources-and-ecology-en-submission) | `springer-basic-author-date-no-et-al-with-issue` | [Journal of Resources and Ecology – Instructions to Authors](https://www.jorae.cn/EN/column/column86.shtml) |
| [《安全与环境学报》投稿稿](journal-of-safety-and-environment-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《安全与环境学报》投稿须知及GB/T 7714—2025参考文献著录格式](https://aqhj.cbpt.cnki.net/portal/journal/portal/client/news/AQHJ_011127bd-74c1-48b3-bed7-30349045a7d4) |
| [《中国安全生产科学技术》投稿稿](journal-of-safety-science-and-technology-cn-submission) | Zotero 中文样式 | [编辑部2026年稿约及防冒名声明（万维书刊网转载；官方Word下载源见说明）](https://eshukan.com/sci/scidisplayj.aspx?jid=6805&jtype=0) |
| [《泥沙研究》投稿稿](journal-sediment-research-cn-submission) | `gb-t-7714-2025-numeric` | [《泥沙研究》编辑部现行投稿模板](https://nsyj.cbpt.cnki.net/portal) |
| [《陕西师范大学学报（哲学社会科学版）》投稿稿](snnu-humanities-social-sciences-journal-cn-submission) | Zotero 中文样式 | [陕西师范大学学报期刊社2026年9月征稿启事](https://www.xuebao.snnu.edu.cn/info/1017/13156.htm) |
| [山东大学学报（工学版）](sdu-engineering-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [《山东大学学报（工学版）》官方论文模板](https://gxbwk.njournal.sdu.edu.cn/CN/column/column24.shtml) |
| [《山东大学学报（理学版）》投稿稿](shandong-university-journal-natural-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [山东大学学报（理学版）编辑部：稿约](https://lxbwk.njournal.sdu.edu.cn/CN/column/item59.shtml) |
| [《山东科技大学学报（自然科学版）》投稿稿](shandong-university-of-science-and-technology-journal-natural-sciences-cn-submission) | Zotero 中文样式 | [山东科技大学学术期刊网：《山东科技大学学报（自然科学版）》投稿须知](https://xuebao.sdust.edu.cn/info/1035/1426.htm) |
| [《上海交通大学学报》投稿稿](journal-shanghai-jiaotong-university-cn-submission) | `gb-t-7714-2015-numeric` | [上海交通大学学报编辑部 2026 年投稿模板](https://xuebao.sjtu.edu.cn/fileup/1006-2467/ITEM/20260330091011.doc) |
| [《上海大学学报（自然科学版）》投稿稿](shanghai-university-natural-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《上海大学学报（自然科学版）》编辑部：现行论文模板](https://www.journal.shu.edu.cn/CN/column/column31.shtml) |
| [《沈阳农业大学学报》投稿稿](journal-of-syau-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《沈阳农业大学学报》编辑部投稿规范与模板](https://syny.cbpt.cnki.net/portal) |
| [《船舶力学》论文投稿](journal-of-ship-mechanics-submission) | Zotero 中文样式 | [《船舶力学》官网下载中心置顶论文模板](https://cblx.cbpt.cnki.net/portal/journal/portal/client/index) |
| [《信号处理》投稿稿](signal-processing-cn-submission) | Zotero 中文样式 | [《信号处理》投稿指南及论文模板](https://signal.ejournal.org.cn/xiazaizhongxin) |
| [Journal of Sinology（Mae Fah Luang University）](journal-of-sinology-mae-fah-luang-en-submission) | `apa` | [Journal of Sinology English author guidelines and 2026 English manuscript template](https://so16.tci-thaijo.org/index.php/JSINO/guide-eng) |
| [《社会发展研究》投稿稿](journal-of-social-development-cn-submission) | Zotero 中文样式 | [《社会发展研究》2025年第1期稿约及2026年第2期正式版式](https://m.mcdurieux.com/displayj.aspx?jid=15379) |
| [《软件学报》中文投稿稿](journal-of-software-cn-submission) | `gb-t-7714-2015-numeric` | [《软件学报》作者指南及排版样例2025年版](https://www.jos.org.cn/jos/site/menu/20210909102616001?id=20210909102616001) |
| [《华南农业大学学报》中文投稿稿](south-china-agricultural-university-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《华南农业大学学报》投稿论文格式](https://journal.scau.edu.cn/tglwgs) |
| [《南方医科大学学报》论著投稿稿](southern-medical-university-journal-original-article-cn-submission) | `gb-t-7714-2015-numeric` | [《南方医科大学学报》编辑部投稿指南](https://www.j-smu.com/CN/column/column57.shtml) |
| [《西南交通大学学报》投稿稿](journal-southwest-jiaotong-university-cn-submission) | Zotero 中文样式 | [《西南交通大学学报》编辑部公开稿约和稿件模板](https://xnjdxb.swjtu.edu.cn/news/tougaozhinan.htm) |
| [《西南大学学报（自然科学版）》投稿稿](southwest-university-journal-natural-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [西南大学出版集团期刊社《西南大学学报（自然科学版）》征稿启事](https://xbbjb.swu.edu.cn/qkjs/xndxxb_zrkxb/zgqs.htm) |
| [《统计软件杂志》论文投稿稿](journal-of-statistical-software-article) | `chicago-author-date-17th-edition` | [Journal of Statistical Software official article template and style guide](https://www.jstatsoft.org/style) |
| [《地层学杂志》投稿稿](journal-of-stratigraphy-cn-submission) | `china-national-standard-gb-t-7714-2015-author-date` | [《地层学杂志》编辑部投稿稿格式模板](https://dcxz.cbpt.cnki.net/portal) |
| [中山大学学报（社会科学版）人文学科投稿稿](sysu-journal-humanities-footnote-submission) | Zotero 中文样式 | [中山大学学报（社会科学版）投稿须知](https://xuebaosk.sysu.edu.cn/zh/info/10660/) |
| [中山大学学报（社会科学版）社会科学投稿稿](sysu-journal-social-science-author-date-submission) | Zotero 中文样式 | [中山大学学报（社会科学版）投稿须知](https://xuebaosk.sysu.edu.cn/zh/info/10660/) |
| [《系统工程学报》投稿稿](journal-of-systems-engineering-cn-submission) | Zotero 中文样式 | [天津大学《系统工程学报》编辑部LaTeX排版要求](https://jse.tju.edu.cn/ch/first_menu.aspx?parent_id=20070624153439001) |
| [系统科学与数学投稿稿](journal-of-systems-science-and-mathematical-sciences-cn-submission) | Zotero 中文样式 | [《系统科学与数学》官方投稿指南及2026年第8期文章](https://sysmath.cjoe.ac.cn/jweb_xtkxysx/CN/column/column77.shtml) |
| [Journal of Technology Management & Innovation 投稿稿](jotmi-en-submission) | `apa` | [JOTMI Author Guidelines and official Word templates](https://www.jotmi.org/index.php/GT/about/submissions) |
| [纺织学报投稿](journal-of-textile-research-cn-submission) | `chinese-gb7714-2005-numeric` | [《纺织学报》2025刊内投稿指南与文献著录规则、公开稿件标准模板镜像](https://www.fzxb.org.cn/) |
| [《Journal of the Association for Information Systems》投稿稿](jais-research-submission) | `apa-6th-edition` | [JAIS initial submission format and author style guide](https://aisel.aisnet.org/jais/format.html) |
| [《中共中央党校（国家行政学院）学报》投稿稿](journal-of-ccps-cag-cn-submission) | Zotero 中文样式 | [《中共中央党校（国家行政学院）学报》官方投稿须知与2026年第30卷第2期刊样](https://zgxb.cbpt.cnki.net/EditorHN/PromptPageInfo.aspx?c=1&t=v) |
| [《中央音乐学院学报》投稿稿](central-conservatory-of-music-journal-cn-submission) | Zotero 中文样式 | [《中央音乐学院学报》投稿须知及著录规范](https://xuebao.ccom.edu.cn/CN/column/column7.shtml) |
| [《铁道学报》投稿稿](journal-of-china-railway-society-cn-submission) | `gb-t-7714-2015-numeric` | [《铁道学报》编辑部稿件排版格式要求和投稿须知](https://tdxb.cbpt.cnki.net/portal) |
| [《情报学报》投稿稿](jcst-information-science-cn-submission) | Zotero 中文样式 | [中国科学技术信息研究所《情报学报》投稿要求及论文模板](https://qbxb.istic.ac.cn/Journalx_qbxb/basicinfo/viewHtmlFile.action?id=23) |
| [硅酸盐学报投稿](journal-of-the-chinese-ceramic-society-cn-submission) | Zotero 中文样式 | [《硅酸盐学报》2026-05-13论文撰写模板及2026-05-20投稿指南](https://jccsoc.cbpt.cnki.net/portal/journal/portal/client/download/gxyb_54253c13-816a-4cda-85b4-048f7444fa78?title=%E4%B8%8B%E8%BD%BD%E4%B8%AD%E5%BF%83) |
| [《天津师范大学学报（基础教育版）》投稿稿](journal-of-tianjin-normal-university-elementary-education-cn-submission) | `gb-t-7714-2015-numeric` | [《天津师范大学学报（基础教育版）》官方投稿须知](https://tsjy.cbpt.cnki.net/EditorD2N/PromptPageInfo.aspx?c=1&t=v) |
| [《天津大学学报（自然科学与工程技术版）》中文投稿稿](tju-natural-sciences-journal-cn-submission) | `gb-t-7714-2015-numeric` | [天津大学学报作者园地：《论文模板》](https://xbzrb.tju.edu.cn/#/DocumentList?ColumnId=7) |
| [《天津体育学院学报》中文投稿稿](tianjin-university-of-sport-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《天津体育学院学报》编辑部论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/Editor/2019/0517/tjty/72ef8d2d-85e0-4bf2-b157-fd9b31eddba0.doc) |
| [《同济大学学报（自然科学版）》投稿稿](tongji-university-natural-science-cn-submission) | Zotero 中文样式 | [《同济大学学报（自然科学版）》编辑部公开稿约和稿件模板](https://tjxb.tongji.edu.cn/lwzxmb.htm) |
| [《同济大学学报（社会科学版）》投稿稿](tongji-university-social-science-cn-submission) | `gb-t-7714-2015-numeric` | [同济大学学报（社会科学版）格式规范](https://wkxuebao.tongji.edu.cn/tgzn/gsgf.htm) |
| [《中医杂志》投稿稿](journal-of-traditional-chinese-medicine-cn-submission) | Zotero 中文样式 | [《中医杂志》官方稿约（2022年1月修订）及2026年第2、15、24期](https://zzyz.cbpt.cnki.net/EditorD3N/PromptPageInfo.aspx?c=1&t=v) |
| [《交通运输工程学报》投稿](journal-traffic-and-transportation-engineering-cn-submission) | Zotero 中文样式 | [《交通运输工程学报》征稿启事与投稿模板](https://transport.chd.edu.cn/news/zgqs.htm) |
| [Journal of Transport and Land Use 投稿稿](jtlu-en-submission) | `apa` | [Current JTLU submissions and 2026 formatting guide](https://jtlu.org/index.php/jtlu/about/submissions) |
| [《清华大学学报（自然科学版）》投稿稿](tsinghua-natural-sciences-journal-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《清华大学学报（自然科学版）》2026征稿简则](https://jst.tsinghuajournals.com/CN/column/column11.shtml) |
| [《电子科技大学学报》投稿稿](journal-of-uestc-cn-submission) | `gb-t-7714-2025-numeric` | [电子科技大学学报编辑部 Word 模板与投稿须知](https://www.juestc.uestc.edu.cn/zzxz) |
| [《济南大学学报（自然科学版）》投稿稿](university-of-jinan-journal-natural-science-cn-submission) | `chinese-gb7714-2005-numeric` | [《济南大学学报（自然科学版）》编辑部现行投稿体例与模板](https://sdjc.cbpt.cnki.net/portal) |
| [《振动工程学报》投稿稿](journal-of-vibration-engineering-cn-submission) | Zotero 中文样式 | [《振动工程学报》现行投稿指南及其附件《振动工程学报论文样本-2027.docx》](https://zdgcxb.csve.org.cn/submission-guidelines) |
| [《职教论坛》投稿稿](vocational-education-forum-cn-submission) | `gb-t-7714-2025-numeric` | [江西科技师范大学期刊社：《职教论坛》投稿须知](https://qks.jxstnu.edu.cn/info/1030/1337.htm) |
| [世界民族投稿论文](journal-of-world-peoples-studies-cn-submission) | Zotero 中文样式 | [《世界民族》行文规范和体例（2021年12月1日）](https://sjmz.ajcass.com/Home/Show/?itemid=148437&ChannelID=11873) |
| [武汉体育学院学报 投稿论文](journal-of-wuhan-sports-university-cn-submission) | `gb-t-7714-2025-numeric` | [《武汉体育学院学报》投稿细则、2026年4月29日期刊社新参考文献标准通知及2026年第4期原刊](https://qks.whsu.edu.cn/info/1076/5979.htm) |
| [《新疆农业大学学报》投稿稿](xinjiang-agricultural-university-journal-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《新疆农业大学学报》编辑部现行投稿规范与模板](https://xjny.cbpt.cnki.net/portal/journal/portal/client/news/XJNY_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《西安交通大学学报》投稿稿](journal-xian-jiaotong-university-cn-submission) | Zotero 中文样式 | [《西安交通大学学报》编辑部公开稿约和稿件模板](https://zkxb.xjtu.edu.cn/zh/info/16335/) |
| [西安理工大学学报](xian-university-of-technology-journal-cn-submission) | `gb-t-7714-2025-numeric` | [《西安理工大学学报》编辑部征稿简则](https://xuebao.xaut.edu.cn/zgjz.htm) |
| [《浙江农林大学学报》中文投稿稿](zhejiang-af-university-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《浙江农林大学学报》编辑部论文模板](https://zlxb.zafu.edu.cn/news/downloads.htm) |
| [《浙江工商大学学报》中文投稿稿](zhejiang-gongshang-university-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《浙江工商大学学报》编辑部论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/zjzf/media/web/2024/06/26/%E8%AE%BA%E6%96%87%E6%A8%A1%E6%9D%BF.doc) |
| [《浙江大学学报（英文版）A辑》初投稿](journal-of-zhejiang-university-science-a-en-initial-submission) | `elsevier-harvard` | [JZUS-A Word template for submission stage](https://jzus.zju.edu.cn/Download.php) |
| [《郑州大学学报（理学版）》投稿稿](zhengzhou-university-journal-natural-sciences-cn-submission) | Zotero 中文样式 | [《郑州大学学报（理学版）》编辑部：论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/zzdz/media/web/2025/06/19/%E8%AE%BA%E6%96%87%E6%A8%A1%E6%9D%BF.docx) |
| [通信学报](journal-on-communications-cn-submission) | Zotero 中文样式 | [《通信学报》稿件格式要求](https://www.joconline.com.cn/zh/info/15279/) |
| [Journal on English as a Foreign Language 投稿稿](journal-on-english-as-a-foreign-language-en-submission) | `apa` | [JEFL Author Guidelines and submission requirements](https://jurnal.uin-palangkaraya.ac.id/jefl/about/submissions) |
| [《新闻与传播研究》投稿稿](journalism-and-communication-research-cn-submission) | Zotero 中文样式 | [《新闻与传播研究》编辑部来稿格式及引文注释规范](https://www.cssn.cn/dkzgxp/zgxp_xpq/xpq_zx/202503/t20250325_5859799.shtml) |
| [《新闻大学》投稿稿](journalism-research-cn-submission) | Zotero 中文样式 | [《新闻大学》官方在线投稿须知与稿件格式（2022年1月启用，2023年发布）](https://xwxy.fudan.edu.cn/ab/9f/c51869a502687/page.htm) |
| [Journal of Rock Mechanics and Geotechnical Engineering 投稿稿](journal-of-rock-mechanics-and-geotechnical-engineering-en-submission) | `elsevier-harvard` | [JRMGE Guide for Authors](https://www.sciencedirect.com/journal/journal-of-rock-mechanics-and-geotechnical-engineering/publish/guide-for-authors) |
| [JSPS 国际先导研究 S-64(2) 英文科研正文](jsps-kakenhi-international-leading-research-s64-2-narrative) | `apa` | [JSPS FY2026 International Leading Research official English S-64(2) form](https://www.jsps.go.jp/j-grantsinaid/35_kokusai/05_sendou/koubo.html) |
| [民主与地方政治期刊投稿模板](jurnal-demokrasi-dan-politik-lokal-submission) | `apa-6th-edition` | [JDPL official current Author Guidelines and submission template](https://jdpl.fisip.unand.ac.id/index.php/jdpl/AuthorGuidelines) |
| [Jurnal Ecopsy 英文投稿模板](jurnal-ecopsy-en-submission) | `apa` | [Jurnal Ecopsy Submission Guidelines](https://ppjp.ulm.ac.id/journal/index.php/ecopsy/about/submissions) |
| [Jurnal Epidemiologi Kesehatan Indonesia 英文投稿模板](jurnal-epidemiologi-kesehatan-indonesia-en-submission) | `nlm-citation-sequence` | [EpidKes official style guide](https://scholarhub.ui.ac.id/epidkes/styleguide.html) |
| [《Jurnal Guru Dikmen dan Diksus》研究论文投稿稿](jurnal-guru-dikmen-diksus-en-submission) | `apa` | [Official JGDD 2026 article template and author guidelines](https://jgdd.kemendikdasmen.go.id/index.php/jgdd/about/submissions) |
| [Jurnal Indo-Islamika 英文投稿](jurnal-indo-islamika-en-submission) | `apa` | [Jurnal Indo-Islamika Author Guidelines](https://journal.uinjkt.ac.id/index.php/indo-islamika/AuthorGuidelines) |
| [Jurnal Kejuruteraan 投稿稿](jurnal-kejuruteraan-ukm-en-submission) | `chicago-author-date` | [Jurnal Kejuruteraan 2026 manuscript templates](https://www.ukm.my/jkukm/manuscript-templates-and-important-forms/) |
| [Jurnal Riset Ekonomi dan Bisnis 英文投稿稿件](jurnal-riset-ekonomi-dan-bisnis-en-submission) | `apa` | [Current English submission guidelines and manuscript template (2025–2026)](https://journals.usm.ac.id/index.php/jreb/Author_Guidelines) |
| [JUSTC 研究论文首次投稿稿](justc-research-article-en-submission) | `elsevier-vancouver` | [JUSTC for Authors — Word template for Research Articles](https://just.ustc.edu.cn/forauthors) |
| [江西师范大学英语专业本科开题报告](jxnu-english-undergraduate-proposal) | `gb-t-7714-2015-author-date` | [江西师范大学外国语学院：英语本科开题报告样本（2026-03公告）](https://flc.jxnu.edu.cn/_t214/2011/1220/c3327a104251/page.htm) |
| [江西中医药大学护理学院本科毕业论文](jxutcm-nursing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [江西中医药大学护理学院2026本科论文管理规定第八章、第三十八条](https://hlxy.jxutcm.edu.cn/info/3572/17201.htm) |
| [开封市哲学社会科学规划调研课题结项报告](kaifeng-philosophy-social-science-survey-final-report-2026) | `gb-t-7714-2025-numeric` | [开封市2026哲学社会科学规划课题结项通知附件1](https://kjc.ztbu.edu.cn/2026_06/10_08/content-73400.html) |
| [堪萨斯州立大学硕博士学位论文](kansas-state-etdr-thesis) | `apa` | [K-State 2023 ETDR Handbook and current official 2024 Word templates, 2026-11-09](https://www.k-state.edu/grad/academics/etdr/template/) |
| [Kinesiology 投稿稿](kinesiology-zagreb-en-submission) | `apa-6th-edition` | [Kinesiology: Author Guidelines](https://ojs.srce.hr/kinesiology/about/submissions) |
| [伦敦国王学院信息学系博士学位论文](kcl-informatics-phd-thesis) | `apa` | [Humphrey Curtis, King's College London PhD Thesis Template (2026)](https://github.com/HumphreyCurtis/KCL-PhD-Thesis-Template) |
| [昆明城市学院专科毕业设计任务书](kmcc-vocational-design-assignment) | `gb-t-7714-2015-numeric` | [昆明城市学院教学事务部专科毕业设计相关表格附件4](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [昆明城市学院专科毕业设计](kmcc-2026-vocational-graduation-design) | `gb-t-7714-2015-numeric` | [昆明城市学院教学事务部：2026届专科毕业设计规范、封面及格式模板](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [昆明城市学院专科毕业设计开题报告](kmcc-vocational-graduation-proposal) | `gb-t-7714-2015-numeric` | [昆明城市学院2026届专科毕业设计相关表格附件5开题报告](https://www.kmcc.edu.cn/index.php/Home/Jxswb/content/id/46705.html) |
| [昆明市社科联科研项目（云南经济管理学院专项）评审活页](kunming-ynjgy-social-science-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [昆明市社科联科研项目（云南经济管理学院专项）申报通知附件3](https://kyc.ynjgy.edu.cn/index.aspx?c=download&from=annex&id=446143&name=%E9%99%84%E4%BB%B63%EF%BC%9A%E6%98%86%E6%98%8E%E7%A4%BE%E7%A7%91%E8%81%94%E7%A7%91%E7%A0%94%E9%A1%B9%E7%9B%AE%EF%BC%88%E4%BA%91%E5%8D%97%E7%BB%8F%E6%B5%8E%E7%AE%A1%E7%90%86%E5%AD%A6%E9%99%A2%E4%B8%93%E9%A1%B9%EF%BC%89-%E6%B4%BB%E9%A1%B5.doc) |
| [昆明理工大学刑事法中心本科毕业论文](kmust-criminal-law-undergraduate-thesis) | Zotero 中文样式 | [昆明理工大学法学院刑事法中心本科生毕业论文撰写基本规范及附件](https://law.kust.edu.cn/info/1137/2471.htm) |
| [昆明理工大学医学部硕博学位论文](kmust-medicine-graduate-thesis) | Zotero 中文样式 | [昆明理工大学医学部博士硕士通用学位论文版式与 Word 批注摘录（维护者项目）](https://github.com/nasus9527/KUST_Thesis_Latex) |
| [昆明理工大学理工类研究生学位论文](kmust-science-engineering-graduate-thesis) | Zotero 中文样式 | [昆明理工大学研究生学位论文统一理工模板通知；KUSTThesis 实际理工样张](https://yjs.kust.edu.cn/info/1264/4251.htm) |
| [山东昆嵛山站（森林）开放课题科研正文](kunyu-forest-ecological-monitoring-open-research-narrative) | `gb-t-7714-2015-numeric` | [生态环境部南京环境科学研究所刊载2027开放课题指南及申请书附件](https://www.nies.org/xwyl/tzgg/zytz/202610/t20261014_1182946.html) |
| [Kybernetika](kybernetika-czech-academy-en-submission) | `elsevier-with-titles-alphabetical` | [Kybernetika official instructions and manuscript preview template](https://www.kybernetika.cz/for_authors.html) |
| [京都大学理学研究科化学硕士论文](kyoto-chemistry-masters-thesis) | `american-chemical-society` | [京都大学理学研究科化学専攻：修士論文の形式について](https://www.kuchem.kyoto-u.ac.jp/m_thesis.html) |
| [京都大学生命科学研究科博士论文](kyoto-biostudies-doctoral) | `apa` | [Kyoto University Biostudies: Doctoral Degree Applications and Thesis Samples](https://www.lif.kyoto-u.ac.jp/e/student/curriculum/) |
| [合肥大学设计学院劳动教育实践活动登记手册](hfuu-design-labor-practice-record) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学设计学院：劳动实践教育活动登记手册（2024.10）](https://www.hfuu.edu.cn/ysx/e6/15/c10403a124437/page.htm) |
| [《风景园林》论文投稿稿](landscape-architecture-cn-submission) | Zotero 中文样式 | [《风景园林》投稿系统官方2026写作模板](https://www.scicloudcenter.com/LA/fileNotLogin/download) |
| [《語言暨語言學》英文投稿稿](language-and-linguistics-sinica-en-submission) | `generic-style-rules-for-linguistics` | [Language and Linguistics English Papers Submission](https://www.ling.sinica.edu.tw/main/en?code=list&ids=58) |
| [《语文建设》投稿稿](language-planning-cn-submission) | `gb-t-7714-2015-numeric` | [《语文建设》2025-06-24官网投稿须知（刊内信息互证）及2026年近期文章](https://www.eshukan.com/displayj.aspx?jid=10058&jtype=0) |
| [语言教学与研究 投稿论文](language-teaching-and-linguistic-studies-cn-submission) | Zotero 中文样式 | [《语言教学与研究》2025年6月30日投稿指南及2025年10月来稿须知、2026年第3期刊文](https://yyjx.blcu.edu.cn/tgzn.htm) |
| [兰州大学研究生学位论文](lzu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [兰州大学研究生院学位论文写作参考规范](https://ge.lzu.edu.cn/xueweishouyu/guizhangzhidu/lunwenguanli/2020/1223/158947.html) |
| [兰州大学管理学院博士研究生科研计划书](lzu-som-doctoral-research-plan-2027) | `gb-t-7714-2015-numeric` | [兰州大学管理学院2027年博士研究生招生实施方案（2026-11-26，附件6科研计划书）](https://ms.lzu.edu.cn/zsxx2/content_18248) |
| [兰州大学本科毕业论文（设计）](lzu-regular-undergraduate) | Zotero 中文样式 | [兰州大学本科毕业论文（设计）写作规范](https://ms.lzu.edu.cn/jxxm/bk/tzgg/content_17740) |
| [兰州大学本科毕业论文（设计）开题报告登记表](lzu-undergraduate-thesis-proposal-registration) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://atmos.lzu.edu.cn/html/dqxy/lddqxy/shouye/tongzhigg/1796723247111179368.html) |
| [Latin American Journal of Solids and Structures 投稿稿](latin-american-journal-of-solids-and-structures-en-submission) | `elsevier-harvard` | [LAJSS current Author Guidelines and official Word template ZIP](https://lajss.org/LAJSS/about/submissions) |
| [《法学》投稿稿](law-science-cn-submission) | Zotero 中文样式 | [《法学》2025年第8期刊内投稿须知（2025年9月转载）及2021年第8期注释体例](https://eshukan.com/sci/scidisplayj.aspx?jid=1849&jtype=0) |
| [LEARN Journal 投稿稿](learn-journal-en-submission) | `apa` | [LEARN Journal — Author and Submission Guidelines](https://so04.tci-thaijo.org/index.php/LEARN/about/submissions) |
| [皮革科学与工程投稿](leather-science-and-engineering-cn-submission) | Zotero 中文样式 | [《皮革科学与工程》投稿模板（2026年版）及投稿指南（2024-11-06）](https://www.scupgkg.cn/filePGKXYGC/news/pgkxygc/77ae8d51-3ea9-4e88-98b2-ee427260021a.docx) |
| [连云港市社会科学基金项目课题论证活页](lianyungang-social-science-fund-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [2026—2027年度连云港市社科基金项目申报公告附件3（南京医科大学康达学院转发）](https://kdky.njmu.edu.cn/_upload/article/files/44/b2/0c57e493496e915f78a2b08a01e2/96b4e4cf-f207-4013-9023-608dec467198.docx) |
| [辽宁传媒学院本科毕业设计创作报告](lncu-undergraduate-creative-design-report) | `gb-t-7714-2015-numeric` | [教务处2027届工作通知附件9及附件10](https://www.lncu.edu.cn/jiaoxue/24545.html) |
| [辽宁传媒学院本科毕业论文](lncu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务处2027届工作通知附件8及附件10](https://www.lncu.edu.cn/jiaoxue/24545.html) |
| [辽宁省决策咨询和新型智库专项研究课题活页](liaoning-new-thinktank-research-anonymous-rationale) | `gb-t-7714-2025-numeric` | [辽宁省委、省政府决策咨询委员会办公室公开申报附件2（东北财经大学科研处转发）](https://kyc.dufe.edu.cn/content_99864.html) |
| [辽宁省教育科学规划课题结题鉴定申请书](liaoning-education-science-planning-final-application) | `gb-t-7714-2025-numeric` | [东北财经大学科研处2026年下半年结题通知附件1（省教育科学规划办2026版）](https://kyc.dufe.edu.cn/content_101493.html) |
| [辽宁省财政科研基金课题设计论证活页](liaoning-fiscal-research-fund-anonymous-rationale) | `gb-t-7714-2015-numeric` | [东北财经大学科研处转发辽宁省财政科研基金2026年度项目通知附件3](https://kyc.dufe.edu.cn/content_98272.html) |
| [辽宁省职业教育研究院科研课题论证活页](liaoning-vocational-education-institute-research-rationale) | `gb-t-7714-2015-numeric` | [辽宁省职业教育研究院2027年度科研课题论证活页（辽宁农业职业技术学院当届通知附件3）](https://www.lnnzy.ln.cn/static/upload/kindeditor/file/20261203/20261203084125_93106.doc) |
| [辽宁石化职业技术学院顶岗实习报告](lnpc-placement-report) | `gb-t-7714-2015-numeric` | [学院正式报告格式](https://www.lnpc.edu.cn/sxc/2021/1115/c792a16501/page.htm) |
| [辽宁省社会科学规划基金项目论证活页](liaoning-social-science-fund-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026年度辽宁省社会科学规划基金项目申报公告附件4（辽宁传媒学院转发）](https://www.lncu.edu.cn/keyan/24559.html) |
| [辽宁大学学历继续教育本科毕业论文（文科类）](lnu-continuing-education-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（文科类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [辽宁大学学历继续教育本科毕业论文（理工类）](lnu-continuing-education-stem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [辽宁大学2027年上半年学历继续教育本科毕业论文样本（理工类）](https://sce.lnu.edu.cn/info/13168/2143.htm) |
| [辽宁大学自然科学类博士学位论文](lnu-natural-sciences-doctoral-thesis) | Zotero 中文样式 | [辽宁大学自然科学类博士论文格式要求](https://grs.lnu.edu.cn/info/12194/63798.htm) |
| [《图书情报工作》投稿稿](library-and-information-service-cn-submission) | `gb-t-7714-2015-numeric` | [《图书情报工作》官方论文写作模板](https://www.lis.ac.cn/CN/column/column41.shtml) |
| [《图书与情报》投稿稿](library-and-information-cn-submission) | Zotero 中文样式 | [《图书与情报》2026年8月27日官方投稿须知](https://tsyqb.gslib.com.cn/CN/news/news85.shtml) |
| [《图书馆论坛》投稿稿](library-tribune-cn-submission) | `gb-t-7714-2015-numeric` | [《图书馆论坛》2024年5月14日网络首发原刊（南京大学转载原PDF）](https://ccrm.nju.edu.cn/DFS/file/2024/06/25/20240625224735147n52tdd.pdf) |
| [LIPIcs 会议论文终稿](lipics-proceedings-final) | `springer-lecture-notes-in-computer-science-alphabetical` | [Dagstuhl Publishing: official LIPIcs author files](https://www.dagstuhl.de/publishing/series/details/lipics) |
| [Lippincott AHA/ASA 系列期刊投稿稿](lippincott-aha-asa-journals-submission) | `stroke` | [AHA/ASA Journal Submission Guidelines (current shared original research format, 2026-12-23)](https://www.ahajournals.org/submission-guidelines) |
| [丽水职业技术学院高等学历继续教育毕业实践报告](lszjy-continuing-graduation-practice-report) | `gb-t-7714-2015-numeric` | [2026届附件4《毕业实践报告模版》封面、目录和首正文](https://lzpx.lszjy.com/2025/1224/c865a74782/page.htm) |
| [丽水职业技术学院高等学历继续教育毕业实践工作月总结](lszjy-continuing-graduation-practice-monthly) | `gb-t-7714-2015-numeric` | [2026届附件2《毕业实践工作月总结》首页表格和正文](https://lzpx.lszjy.com/2025/1224/c865a74782/page.htm) |
| [文学遗产 投稿论文](literary-heritage-cn-submission) | Zotero 中文样式 | [《文学遗产》2024年4月来稿技术规范及2026年第2期原刊](https://eshukan.com/sci/scidisplayj.aspx?jid=15315&jtype=0) |
| [文学评论 投稿论文](literary-review-cn-submission) | Zotero 中文样式 | [《文学评论》2026年1月投稿须知；2026年第2期正式刊文](https://wxpl.ajcass.com/) |
| [《文艺研究》投稿稿](literature-and-art-studies-cn-submission) | Zotero 中文样式 | [《文艺研究》2026年第5期原刊稿约与论文版式（杭州师范大学科研论文存档）](https://www.hznu.edu.cn/upload/resources/file/2026/05/27/K62XQQ3WKNXKKPPKEQ5XWQ31KQ2XU.pdf) |
| [文史哲](literature-history-philosophy-cn-submission) | `chicago-notes-bibliography` | [山东大学《文史哲》编辑部撰稿格式](https://www.lhp.sdu.edu.cn/info/1011/1396.htm) |
| [路易斯安那理工大学学位论文](louisiana-tech-graduate-thesis) | `apa` | [Louisiana Tech University Thesis and Dissertation Guidelines](https://www.latech.edu/documents/academics/thesis-guidelines.pdf) |
| [《鲁迅研究月刊》中文投稿稿](lu-xun-research-monthly-cn-submission) | Zotero 中文样式 | [《鲁迅研究月刊》编辑部投稿须知](https://lxyj.cbpt.cnki.net/portal/journal/portal/client/news/LXYJ_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [洛阳师范学院本科开题报告](lynu-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [洛阳师范学院本科毕业论文工作文件：附表3 开题报告](https://sites.lynu.edu.cn/__local/E/4C/4B/9371ACCCAE09A0198A58F52388F_0A4ED42A_1BB37F.pdf#page=17) |
| [Malaysian Journal of Business and Economics 投稿稿](malaysian-journal-of-business-and-economics-en-submission) | `apa` | [MJBE Manuscript Preparation: Submissions §§2.1–2.8](https://jurcon.ums.edu.my/ojums/index.php/mjbe/about/submissions) |
| [《Malaysian Journal of Learning and Instruction》英文投稿稿](malaysian-journal-of-learning-and-instruction-en-submission) | `apa` | [MJLI manuscript and author guidelines (Universiti Utara Malaysia)](https://e-journal.uum.edu.my/index.php/mjli/author-guideline) |
| [Malaysian Journal of Syariah and Law 英文投稿](malaysian-journal-of-syariah-and-law-en-submission) | `apa` | [MJSL Submission Guidelines](https://mjsl.usim.edu.my/index.php/jurnalmjsl/about/submissions) |
| [Malaysian Online Journal of Educational Technology 投稿稿](mojet-en-submission) | `apa` | [Current MOJET submission guidelines and two official Word templates](https://mojet.net/index.php/mojet/guideliness) |
| [Management and Production Engineering Review 投稿稿](management-and-production-engineering-review-en-submission) | `apa` | [MPER submissions, Guidelines and Article Template](https://wydawnictwo.pan.pl/index.php/mper/about/submissions) |
| [《管理评论》投稿稿](management-review-cn-submission) | `gb-t-7714-2015-numeric` | [中国科学院大学：《管理评论》征稿简则](https://www.ucas.ac.cn/kxyj/xsqk/xsqk1/glpl/zgjyw/be601a80fa394fe68b589fe2210ad6ce.htm) |
| [《Management Science》投稿稿](management-science-submission) | `management-science` | [INFORMS Management Science submission guidelines and journal template](https://pubsonline.informs.org/page/mnsc/submission-guidelines) |
| [《管理世界》投稿](management-world-submission) | Zotero 中文样式 | [《管理世界》杂志社投稿格式要求](https://web.archive.org/web/20210411000618/http://mwm.net.cn/web/Format) |
| [Manufacturing Technology 投稿稿](manufacturing-technology-cz-en-submission) | `ieee` | [Manufacturing Technology: Instructions for Authors and Word manuscript template](https://journalmt.com/artkey/inf-990000-0700_Instructions-for-Authors.php) |
| [《海洋地质前沿》中文投稿稿](marine-geology-frontiers-cn-submission) | `gb-t-7714-2015-numeric` | [《海洋地质前沿》编辑部征稿简则及下载中心论文模板](https://hydt.cbpt.cnki.net/portal/journal/portal/client/news/hydt_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [海洋科学与技术通报英文投稿模板](marine-science-and-technology-bulletin-en-submission) | `apa` | [MASTEB current submission guidelines and official Full Paper Template](https://dergipark.org.tr/en/pub/masteb/writing-rules) |
| [《海洋通报》投稿稿](marine-science-bulletin-cn-submission) | Zotero 中文样式 | [《海洋通报》编辑部现行投稿指南](https://hytb.ijournals.cn/ch/first_menu.aspx?parent_id=20110117114354001) |
| [马凯特大学学位论文](marquette-graduate-thesis) | `apa` | [Marquette Graduate School thesis and dissertation directives, current listed forms](https://www.marquette.edu/grad/forms.php) |
| [麻省理工学院 MIT 学位论文](mit-institute-thesis) | `apa` | [MIT Libraries Specifications for Thesis Preparation and current institutional examples](https://libraries.mit.edu/distinctive-collections/thesis-specs/) |
| [《材料导报》投稿稿](materials-reports-cn-submission) | Zotero 中文样式 | [《材料导报》2026年第40卷第22期网络首发原刊PDF（作者公开存档）](https://www.researchgate.net/profile/Chenglong-Yu-11/publication/403035245_Effect_of_Crystalline_Waterproofing_Admixture_on_the_Performance_of_Tunnel_Lining_Concrete/links/69c0d9319f53d47411bf2a85/Effect-of-Crystalline-Waterproofing-Admixture-on-the-Performance-of-Tunnel-Lining-Concrete.pdf) |
| [Materials Science – Medžiagotyra 投稿稿](ktu-materials-science-medziagotyra-en-submission) | `elsevier-vancouver` | [Materials Science – Medžiagotyra: Author Guidelines and Word manuscript template](https://www.matsc.ktu.lt/index.php/MatSc/about/submissions) |
| [《计算数学》中文投稿稿](computational-mathematics-cn-submission) | `chinese-gb7714-2005-numeric` | [中国科学院数学与系统科学研究院期刊网《计算数学》投稿指南](https://computmath.cjoe.ac.cn/jssx/CN/column/column94.shtml) |
| [数学通报](mathematics-bulletin-cn-submission) | `gb-t-7714-2015-numeric` | [《数学通报》编辑部论文模板](https://shxtb.bnu.edu.cn/xzzx/index.htm) |
| [《Mathematics of Operations Research》投稿稿](informs-mor-research-submission) | `elsevier-with-titles-alphabetical` | [INFORMS Mathematics of Operations Research Submission Guidelines and MOR-template](https://pubsonline.informs.org/page/moor/submission-guidelines) |
| [麦克马斯特大学硕博学位论文](mcmaster-graduate-thesis) | `apa` | [McMaster University Preparation Guide, October 2023 edition currently linked](https://gs.mcmaster.ca/app/uploads/2019/10/Prep_Guide_Masters_and_Doctoral_Theses_August-2021.pdf) |
| [MDPI 期刊投稿稿](mdpi-journal-manuscript) | `multidisciplinary-digital-publishing-institute` | [MDPI official LaTeX manuscript template](https://www.mdpi.com/authors/latex) |
| [医学与哲学](medicine-and-philosophy-cn-submission) | Zotero 中文样式 | [《医学与哲学》编辑部官方论文模板](https://yizhe.dmu.edu.cn/dlykdx-upload/news/yxyzx/202448131956641.docx) |
| [《医学与社会》投稿稿](medicine-and-society-cn-submission) | Zotero 中文样式 | [华中科技大学同济医学院编辑部现挂征稿启事及样稿、2019投稿须知、2026正式期刊](https://yxysh.hust.edu.cn/info/1005/1043.htm) |
| [MELTA《The English Teacher》《MaJER》英文投稿](melta-english-teacher-majer-en-submission) | `apa` | [MELTA 现行共用投稿规范与官方模板](https://meltajournals.com/index.php/majer/about/submissions) |
| [纽芬兰纪念大学硕博学位论文](memorial-graduate-thesis) | `apa` | [Memorial University Theses and Reports](https://mun.ca/sgs/faculty-and-staff/theses-and-reports/) |
| [金属矿山投稿论文](metal-mine-cn-submission) | Zotero 中文样式 | [主办方2026年第6期正式刊样；2014年第1期编辑部投稿须知及2026稿约转载交叉核对](https://www.chinamet.cn/jsks/cn/article/pdf/preview/10.19614/j.cnki.jsks.202606018.pdf) |
| [Metalurgija](metalurgija-en-submission) | `ieee` | [Metalurgija official author instructions and manuscript template](https://metalurgija-journal.com/guides-for-authors/) |
| [迈阿密大学（俄亥俄州）硕博学位论文](miami-ohio-graduate-thesis) | `apa` | [Miami University Graduate School formatting and current Word templates](https://miamioh.edu/graduate-school/student-resources/theses-dissertations.html) |
| [绵阳师范学院专业硕士学位论文](mtc-professional-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://xwb.mtc.edu.cn/info/1037/3079.htm) |
| [MICCAI 2026 投稿稿](miccai-2026-lncs) | `springer-lecture-notes-in-computer-science-alphabetical` | [MICCAI 2026 official author template and guidelines](https://www.miccai2026.org/en/PAPER-SUBMISSION-GUIDELINES.html) |
| [密歇根理工大学博士／硕士学位论文](michigan-tech-graduate-thesis) | `apa` | [Michigan Tech Guide to Preparing a Dissertation, Thesis, or Report (2024 Summer Revision)](https://www.mtu.edu/gradschool/policies-procedures/theses-dissertations/pdfs/guide.pdf) |
| [MICRO 2026 论文投稿稿](micro-2026-research) | `acm-sig-proceedings-long-author-list` | [MICRO 2026 official formatting guidelines and sample manuscript](https://microarch.org/micro59/submit/guidelines.php) |
| [中学语文教学投稿](middle-school-chinese-teaching-cn-submission) | `gb-t-7714-2015-numeric` | [《中学语文教学》2026年8月编辑部征稿条件、2017年第7期刊载投稿规范及2026年第10期论文](https://oa.cqvip.com/journal/81937X) |
| [明达职业技术学院现代服务与经贸学院实习报告](mdut-business-vocational-internship-report) | `gb-t-7714-2015-numeric` | [现代服务与经贸学院资料下载附件8 实习报告原件与版式说明](https://mdjmx.mdut.cn/zlxz/webinfo/2025/03/1744004450044530.htm) |
| [《Mining Science》投稿稿](mining-science-pwr-word-en-submission) | `apa` | [Mining Science — Guidelines for authors and manuscript template](https://www.miningscience.pwr.edu.pl/Guidelines-for-authors,166.html) |
| [农业农村部软科学课题评审材料](moa-soft-science-research-plan-anonymous-review) | `gb-t-7714-2015-numeric` | [农业农村部2026年度软科学课题研究公告原计划书第二部分](https://zcggs.moa.gov.cn/tzgg/202603/t20260327_6482752.htm) |
| [民政部社会事务司研究课题申报书](mca-social-affairs-research-project-application) | `gb-t-7714-2025-numeric` | [民政部社会事务司2026年度研究课题征集公告及北京科技大学申报通知附件](https://research.ustb.edu.cn/kyxm/rwskxm/rwstzgg/f90755039be04c36ba5f2b36d9b56f2c.htm) |
| [文化和旅游部文化和旅游数智化研究课题活页](mct-digital-culture-tourism-research-anonymous-rationale) | `gb-t-7714-2025-numeric` | [文化和旅游部信息中心课题申报公告附件2](https://www.mct.gov.cn/whzx/zsdw/whbxxzx_bnsj/202604/t20260413_965413.html) |
| [财政部预算评审中心课题申报正文](mof-budget-review-center-research-narrative) | `gb-t-7714-2025-numeric` | [财政部预算评审中心2026年度征集公告附件研究正文第二至第五节](https://m.mof.gov.cn/tzgg/202608/t20260825_3996043.htm) |
| [财政部部省共建联合研究课题申报科研正文](mof-provincial-joint-research-narrative) | `gb-t-7714-2015-numeric` | [东北财经大学2027年申报通知与附件2申报书](https://www.dufe.edu.cn/content_102995.html) |
| [自然资源部浅层地热能重点实验室开放课题科研正文](nr-shallow-geothermal-open-fund-research-narrative) | `gb-t-7714-2015-numeric` | [北京市地质矿产勘查院2027年度开放课题公告附件1](https://www.bjsdky.cn/html/1/567/584/9898.html) |
| [退役军人事务部课题论证活页](mva-research-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [退役军人事务部2026年度课题研究公告及活页](https://www.mva.gov.cn/sy/xx/tzgg/202602/t20260224_531559.html) |
| [闽江大学工商管理硕士学位论文](mju-mba-thesis) | Zotero 中文样式 | [闽江大学MBA送审通知·闽大研〔2026〕9号及模板](https://nbs.mju.edu.cn/2026/0928/c6470a224821/page.htm) |
| [闽江大学工商管理硕士学位论文开题报告](mju-mba-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [闽江大学硕士研究生开题报告表（MBA）](https://nbs.mju.edu.cn/2026/0928/c6470a224822/page.htm) |
| [闽江学院本科课程实训报告／作业](mju-undergraduate-practicum-report) | `gb-t-7714-2015-numeric` | [闽江学院教务处《实训教学管理办法》校教务〔2024〕10号附件](https://idec.mju.edu.cn/_upload/article/files/85/1c/0c4eac3245c4bb4569f9e7758b08/e900da83-ac28-4957-86e2-0cb529b064ea.pdf#page=10) |
| [《民族语文》中文投稿稿](minority-languages-of-china-cn-submission) | `gb-t-7714-2015-author-date` | [《民族语文》投稿须知细则（更新）与投稿模板](https://mzyw.ajcass.com/Home/Show/?itemid=146879&ChannelID=11998) |
| [自然资源部东南丘陵土地整治野外站开放课题科研正文](mnr-southeast-hilly-land-consolidation-field-station-research-narrative) | `gb-t-7714-2015-numeric` | [福建省自然资源厅2026开放课题申请指南附件2](https://zrzyt.fujian.gov.cn/zwgk/gsgg/202609/t20260928_7219278.htm) |
| [近代史研究 投稿论文](modern-chinese-history-studies-cn-submission) | Zotero 中文样式 | [《近代史研究》技术处理规定（2022年4月最新修订）](https://history.bnu.edu.cn/docs/2022-10/4a376b178bd9455fb05a8604a7c0adfc.pdf) |
| [中国现代文学研究丛刊 投稿论文](modern-chinese-literature-studies-cn-submission) | Zotero 中文样式 | [《中国现代文学研究丛刊》现行投稿须知](https://www.wxg.org.cn/tgxz.jhtml) |
| [《现代传播（中国传媒大学学报）》中文投稿稿](modern-communication-cuc-journal-cn-submission) | Zotero 中文样式 | [《现代传播》编辑部《来稿要求》第3页](https://image.cnapc.cn/20221130/2730067fa2784395bf0e4dd5eb6ba871.pdf#page=3) |
| [现代远距离教育](modern-distance-education-cn-submission) | `gb-t-7714-2015-numeric` | [《现代远距离教育》编辑部投稿须知](https://yuan.cbpt.cnki.net/portal/journal/portal/client/news/yuan_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [现代远程教育研究投稿](modern-distance-education-research-cn-submission) | Zotero 中文样式 | [《现代远程教育研究》2025年投稿须知及2026年第3期原刊](https://m.mcdurieux.com/displayj.aspx?jid=12588&jtype=0) |
| [《现代电子技术》投稿稿](modern-electronic-technique-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《现代电子技术》编辑部投稿模板](https://xddj.cbpt.cnki.net/portal/journal/portal/client/index) |
| [《现代财经（天津财经大学学报）》投稿稿](modern-finance-tianjin-cn-submission) | `gb-t-7714-2015-author-date` | [《现代财经（天津财经大学学报）》投稿须知](https://xcxb.cbpt.cnki.net/portal/journal/portal/client/news/3152506363f4f20dc4542010c4279b60) |
| [现代外语](modern-foreign-languages-cn-submission) | `chicago-author-date` | [《现代外语》编辑部本刊论文格式体例](https://publishmedia.cbpt.cnki.net/portal/minio/webs/Editor/2021/1125/xdwy/bb00718b-aa95-4910-964e-06daa636b8dd.docx) |
| [现代国际关系投稿论文](modern-international-relations-cn-submission) | Zotero 中文样式 | [《现代国际关系》2026年投稿须知及2024年第1期正式原刊](https://eshukan.com/sci/scidisplayj.aspx?jid=4179&jtype=0) |
| [现代大学教育](modern-university-education-cn-submission) | `gb-t-7714-2015-numeric` | [《现代大学教育》投稿须知及编校范式](https://mue.csu.edu.cn/news/tougaoxuzhi.htm) |
| [教育部人文社会科学研究一般项目申请评审书正文](moe-humanities-general-project-review-draft) | `gb-t-7714-2025-numeric` | [教育部人文社科管理平台 2026 年申请评审书](https://sinoss.moe.edu.cn/indexAction%21to_articleView.action?articleId=2c90883c870710ab01870e31be4c1a23) |
| [教育部高校思政课概论课程研究项目申请评审书](moe-ideological-intro-course-research-application) | `gb-t-7714-2025-numeric` | [浙江大学社科院转发教育部2026年度高校思政课教师研究专项附件1原件](https://rwsk.zju.edu.cn/2026/0615/c28727a3178878/page.htm) |
| [教育部高校思想政治工作创新发展中心（武汉东湖学院）专项研究课题论证活页](moe-wuhan-donghu-ideological-work-innovation-special-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [教育部高校思想政治工作创新发展中心（武汉东湖学院）2026年度专项研究课题论证活页（附件3）](https://www.dtsz.edu.cn/web/articleShow?artId=6684) |
| [教育部哲学社会科学研究重大课题攻关项目投标评审书正文](moe-philosophy-social-sciences-major-bid-narrative) | `gb-t-7714-2025-numeric` | [教育部办公厅2026年招标工作通知附件2：投标评审书](https://www.moe.gov.cn/srcsite/A13/moe_2557/moe_2558/202610/t20261021_1455439.html) |
| [莫纳什大学研究生学位论文](monash-graduate-research-thesis) | `apa` | [Monash graduate research approved preliminary pages, February 2026](https://www.monash.edu/__data/assets/word_doc/0020/2341424/Template-thesis-preliminary-pages-Feb-2026.docx) |
| [蒙大拿州立大学硕博学位论文（标准格式）](montana-state-graduate-thesis) | `apa` | [Montana State University Graduate School Standard Option Sample Pages and Formatting Rules](https://www.montana.edu/etd/formatting/standard-option.html) |
| [Montenegrin Journal of Economics 投稿稿](montenegrin-journal-of-economics-en-submission) | `emerald-harvard` | [Montenegrin Journal of Economics – Guidelines for Authors](https://www.mnje.com/guidelines_for_authors) |
| [道德与文明投稿论文](morality-and-civilization-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《道德与文明》投稿须知及本刊2026年公开全文](https://eshukan.com/sci/scidisplayj.aspx?jid=2772&jtype=0) |
| [音乐研究 投稿论文](music-research-cn-submission) | Zotero 中文样式 | [《音乐研究》2026年第2期刊内启事、官方投稿系统与2024年第4期刊文](https://www.manuscripts.com.cn/yinyyj) |
| [中国音乐学投稿](musicology-in-china-cn-submission) | Zotero 中文样式 | [中国艺术研究院《中国音乐学》2026目录及2022年第1期样刊](https://www.zgysyjy.org.cn/pub_detail/50.html) |
| [南昌应用技术师范学院校级教学改革研究课题结题鉴定表](nncat-campus-teaching-reform-project-final) | `gb-t-7714-2025-numeric` | [南昌应用技术师范学院教务处校级结题通知附件3中的结题鉴定表](https://jwc.nncat.edu.cn/news-1514-show.shtml) |
| [南昌应用技术师范学院一流本科建设课程培育项目验收报告（校企合作课程）](nncat-first-class-undergraduate-course-acceptance-report) | `gb-t-7714-2025-numeric` | [南昌应用技术师范学院教务处验收通知附件4之3-5](https://jwc.nncat.edu.cn/news-1514-show.shtml) |
| [南昌影视传播职业学院继续教育毕业实践报告](ncyscbxy-continuing-vocational-practice-report) | `gb-t-7714-2015-numeric` | [继续教育学院2026届毕业实践通知附件2](https://cjxy.ncyscbxy.cn/2026/0605/c447a6374/page.htm) |
| [南昌航空大学继续教育本科毕业设计（论文）](nchu-ce-2027-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南昌航空大学继续教育2027上半年毕业设计通知附6本科毕业设计（论文）手册](https://jxjy.nchu.edu.cn/jxgl/jwdt/content_196559) |
| [南昌理工学院实验报告](nut-general-laboratory-report) | `gb-t-7714-2015-numeric` | [南昌理工学院教务处《南昌理工学院实验报告规范》末附校级样本](https://jwc.nut.edu.cn/index.php/cms/item-view-id-826.shtml) |
| [南昌大学高等学历继续教育本科毕业论文（设计）](ncu-continuing-education-thesis) | `gb-t-7714-2015-numeric` | [继续教育毕业论文书写式样及写作要求](https://sce.ncu.edu.cn/zszx/crjy/tzgg/6015a0e33a7647889fef84e99983fdfc.htm) |
| [南昌大学硕士和博士学位论文](ncu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文写作规范](https://jxmu.ncu.edu.cn/article.jsp?urltype=news.NewsContentUrl&wbnewsid=17391&wbtreeid=1581) |
| [南充市哲学社会科学研究规划项目课题设计论证活页](nanchong-social-science-planning-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [南充市社会科学界联合会2027年度申报通知（南社联〔2026〕14号）附件3独立Word](https://kyc.ncvcct.edu.cn/attachment/sites/item/2026_12/16_10/9fa4d09f226fd4c0.doc) |
| [南充文化旅游职业学院学生毕业设计成果](ncvcct-graduation-design-portfolio) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生毕业设计成果（模板）](https://jwc.ncvcct.edu.cn/2024_11/11_15/content-22959.html) |
| [南充文化旅游职业学院综合实训报告](ncvcct-integrated-training-report) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2025_05/14_18/content-24210.html) |
| [南充文化旅游职业学院学生认识实习报告](ncvcct-recognition-internship-report) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2025_05/21_17/content-24279.html) |
| [南充文化旅游职业学院学生实习报告册](ncvcct-internship-logbook) | `gb-t-7714-2015-numeric` | [南充文化旅游职业学院教务处学生服务：正式Word样张](https://jwc.ncvcct.edu.cn/2024_11/11_15/content-22960.html) |
| [南京农业大学人文社科类硕士与博士学位论文](njau-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（人文社科类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [南京农业大学自然科学类硕士与博士学位论文](njau-natural-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [南京农业大学研究生学位论文格式规范（自然科学类）](https://grasch.njau.edu.cn/info/1011/4128.htm) |
| [南京审计大学期刊论文投稿稿](journal-of-audit-and-economics-cn-submission) | `gb-t-7714-2015-numeric` | [南京审计大学《审计与经济研究》《南京审计大学学报》投稿须知（第7条版式规定相同）](https://xbbjb.nau.edu.cn/sjyjjyj/site/menu/20100522140618001) |
| [南京城市职业学院实验实训报告本](ncc-vocational-practicum-report) | `gb-t-7714-2015-numeric` | [南京城市职业学院教务处实训报告模板2原始Word](https://jwc.ncc.edu.cn/2026/1030/c6091a60763/page.htm) |
| [南京林业大学学术学位研究生论文](njfu-academic-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京林业大学研究生院博士及学术型硕士定稿排版格式](https://gsnfu.njfu.edu.cn/xwgz/xwsy/20230322/i269231.html) |
| [南京林业大学硕士专业学位研究生专业实践计划及考核登记表](njfu-professional-masters-practice-plan-assessment) | `gb-t-7714-2015-numeric` | [南京林业大学研究生院2026届硕士专业学位研究生专业实践指导意见附件1](https://gsnfu.njfu.edu.cn/tzgg/20260113/i352204.html) |
| [南京林业大学本科毕业论文（设计）](njfu-undergraduate-thesis) | Zotero 中文样式 | [南京林业大学本科毕业论文（设计）撰写规范及排版格式](https://jwc.njfu.edu.cn/xzzq/20241118/i323595.html) |
| [《南京社会科学》投稿稿](nanjing-journal-of-social-sciences-cn-submission) | Zotero 中文样式 | [《南京社会科学》官网注释及参考文献规范、2026年投稿须知](https://njsh.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [南京医科大学研究生学位论文](njmu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京医科大学研究生院学位论文撰写格式及印制要求](https://yjsy.njmu.edu.cn/2019/0319/c19220a257147/page.htm) |
| [南京医科大学本科毕业论文（设计）](njmu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南京医科大学学位论文撰写格式](https://gwxy.njmu.edu.cn/2024/0611/c9391a265753/page.htm) |
| [南京师范大学硕士学位论文](njnu-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学博硕士论文格式及硕士封面原件镜像](https://github.com/markliuchina/NNU_Master_Thesis_SJTUTex/tree/9259d171d91839ebe432ffeea5ec780092ff4022/nnu_thesis_format_ref) |
| [南京师范大学理工类本科毕业论文（设计）](njnu-undergraduate-stem-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南京师范大学本科理工科毕业论文 LaTeX 模板](https://www.overleaf.com/latex/templates/nan-jing-shi-fan-da-xue-ben-ke-bi-ye-lun-wen-mo-ban/pfwjkmbvykdx) |
| [南京工业大学英文本科毕业论文](njtech-english-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南工校教〔2026〕66号及 2027 届要求，撰写规范二（英文版式）](https://jwc.njtech.edu.cn/info/1160/7049.htm) |
| [南京工业大学本科毕业设计（论文）](njtech-undergraduate-thesis-2027) | `china-national-standard-gb-t-7714-2025-numeric` | [南京工业大学本科毕业设计（论文）撰写规范及官方样式](https://jwc.njtech.edu.cn/info/1048/7076.htm) |
| [南京大学博士／硕士学位论文（2026年12月）](nju-graduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [南京大学博士／硕士学位论文（2026年12月）](https://grawww.nju.edu.cn/ef/74/c905a847732/page.htm) |
| [南京大学思想政治理论课社会实践报告](nju-undergraduate-ideological-courses-social-practice-report) | `gb-t-7714-2015-numeric` | [南京大学本科生院2026年12月实践教学要求第4—5节及随页封面](https://jw.nju.edu.cn/fa/7d/c26263a850557/page.htm) |
| [南京航空航天大学硕士与博士学位论文](nuaa-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学研究生学位论文撰写要求和模板](https://cepe.nuaa.edu.cn/2026/1208/c15759a419866/page.htm) |
| [南京航空航天大学本科生企业项目式实习结题报告](nuaa-undergraduate-enterprise-internship-final-report) | `gb-t-7714-2025-numeric` | [南京航空航天大学2026年度本科生实习教学通知：附件7（2026年5月修订）](https://aao.nuaa.edu.cn/2026/0512/c8222a398976/page.htm) |
| [南京航空航天大学本科生实习报告](nuaa-undergraduate-internship-report) | `gb-t-7714-2025-numeric` | [南京航空航天大学2026年度本科生实习教学通知：附件6（2026年5月修订）](https://aao.nuaa.edu.cn/2026/0512/c8222a398976/page.htm) |
| [南京航空航天大学本科毕业设计（论文）开题答辩记录表](nuaa-undergraduate-proposal-defense-record) | `gb-t-7714-2015-numeric` | [南京航空航天大学教务部2027届本科毕业设计（论文）开题通知附件5](https://aao.nuaa.edu.cn/2025/1217/c8230a420313/page.htm) |
| [南京航空航天大学本科毕业设计（论文）](nuaa-undergraduate-2026) | `gb-t-7714-2015-numeric` | [南京航空航天大学本科毕业设计（论文）撰写规范及模板](https://cs.nuaa.edu.cn/2026/0603/c10850a400820/page.htm) |
| [南京中医药大学寒假返家乡社会实践调研报告](njucm-winter-homecoming-survey-report) | `gb-t-7714-2015-numeric` | [南京中医药大学校团委2026年寒假“返家乡”社会实践总结通知附件3《优秀调研报告格式规范》](https://xygq.njucm.edu.cn/2026/0316/c5782a166397/page.htm) |
| [南京财经大学红山学院本科实验课程规范要求和评分标准](nufe-hongshan-undergraduate-laboratory-rubric) | `gb-t-7714-2015-numeric` | [南京财经大学红山学院教务处本科实验报告规范与评分标准](https://hs.nufe.edu.cn/jwc/zlxz/listm.htm) |
| [南京财经大学红山学院教学改革课题申报书](nufe-hongshan-teaching-reform-application) | `gb-t-7714-2025-numeric` | [南京财经大学红山学院教务处2027年度立项申报通知附件2](https://hs.nufe.edu.cn/jwc/2026/1106/c156a28524/pagem.htm) |
| [南京信息工程大学高等学历继续教育本科毕业论文（设计）开题报告](nuist-continuing-undergraduate-2027-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [南京信息工程大学高等学历继续教育本科毕业论文（设计）开题报告官方模板](https://jxjy.nuist.edu.cn/2026/1120/c9321a303545/page.htm) |
| [南京信息工程大学硕博学位论文](nuist-graduate-thesis-2026) | `gb-t-7714-2025-numeric` | [南京信息工程大学研究生学位论文撰写规范](https://yjs.nuist.edu.cn/info/1013/4445.htm) |
| [南京邮电大学人文社科类硕士学位论文](njupt-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [南京邮电大学自然科学类硕博学位论文](njupt-natural-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [南京邮电大学研究生学位论文模板](https://pg.njupt.edu.cn/_t118/2025/0530/c978a284783/page.htm) |
| [南京理工大学硕士与博士学位论文](njust-graduate-thesis) | `chinese-gb7714-2005-numeric` | [南京理工大学论文撰写格式](https://gs.njust.edu.cn/57/08/c13822a87816/page.htm) |
| [南京理工大学本科毕业设计（论文）报告](njust-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [南京理工大学论文撰写格式](https://bysj.njust.edu.cn/NewsDetail.aspx?ConfigurationID=n5IuBXqj3nE%3D&HomePageManagementID=dfVN%2FGIodGo%3D) |
| [南京艺术学院美术学院本科毕业论文开题报告](nua-fine-arts-practice-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [南京艺术学院美术学院本科生毕业论文（创作）表格本 实践类 第5–8页](https://ac.nua.edu.cn/_upload/article/files/3e/64/234bf4174f7da04e7cfc8c39d8b9/a4360425-c797-47b2-8410-505b448d2cc1.pdf#page=5) |
| [南京大学本科校际交流总结](nju-undergraduate-exchange-summary) | `gb-t-7714-2015-numeric` | [南京大学国际化工作处学生交流办公室《交流期结束须知》](https://stuex.nju.edu.cn/2575/list.htm) |
| [南京大学本科毕业论文（设计）](nju-undergraduate-2026) | `china-national-standard-gb-t-7714-2025-numeric` | [南京大学本科毕业论文（设计）](https://jw.nju.edu.cn/a9/86/c24683a633222/page.htm) |
| [南京晓庄学院电子工程学院本科毕业设计（论文）任务书](njxzc-electronics-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [南京晓庄学院电子工程学院2027届毕业设计（论文）通知附件6：任务书](https://pe.njxzc.edu.cn/38/92/c1518a145554/page.htm) |
| [南京晓庄学院研究生课程论文（报告）](njxzc-graduate-course-paper) | `gb-t-7714-2015-numeric` | [南京晓庄学院2026—2027学年第一学期研究生课程考核通知附件3](https://yjsc.njxzc.edu.cn/48/34/c9483a149556/page.htm) |
| [《南开管理评论》投稿稿](nankai-business-review-cn-blind-submission) | `gb-t-7714-2015-numeric` | [《南开管理评论》编辑部投稿指南](https://nbr.nankai.edu.cn/nkglpl/site/menu/20250409113634001) |
| [南开大学计算机学院、密码与网络空间安全学院本科毕业论文](nankai-cs-cyber-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学本科生学位论文排版规范（计算机学院、网络空间安全学院）](https://github.com/Tr0py/NKU-thesis-template-2020/files/11620969/2023V2.pdf) |
| [南开大学本科毕业论文（设计）通用版（2027）](nankai-undergraduate-2027) | `gb-t-7714-2015-numeric` | [南开大学本科毕业论文（设计）指导手册（2027），化学学院转发](https://chem.nankai.edu.cn/2026/1204/c24081a608302/page.htm) |
| [南开大学研究生学位论文](nankai-graduate-thesis) | `gb-t-7714-2015-numeric` | [南开大学研究生学位论文写作规范（2026年9月）](https://economics.nankai.edu.cn/2026/0911/c16001a602443/page.htm) |
| [南开大学生命科学学院本科毕业论文](nankai-life-sciences-undergraduate) | `gb-t-7714-2015-numeric` | [南开大学生命科学学院本科毕业论文管理安排及院版编辑/注释模板](https://sky.nankai.edu.cn/2025/0929/c7808a579358/page.htm) |
| [南宁市哲学社会科学研究课题论证活页](nanning-philosophy-social-science-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [广西财经学院公开的2026年课题附件3](https://www.gxufe.edu.cn/wwwservice/download?client=pc&fileid=643721d7-d85e-40ac-a8ec-cdf1e4946e4f.doc&open=true) |
| [南通市社科研究课题（艺术学专项）申报书](nantong-social-science-arts-special-project-application) | `gb-t-7714-2025-numeric` | [2026年度南通市社科研究课题（艺术学专项）申报通知附件2](https://xlxy.ntu.edu.cn/2026/0916/c3057a298964/page.htm) |
| [南通大学博硕士学位论文](nantong-university-graduate-thesis) | `gb-t-7714-2015-numeric` | [南通大学研究生院博硕士学位论文格式要求及模板](https://yjs.ntu.edu.cn/2026/0305/c7679a286694/page.htm) |
| [南通大学教育科学学院硕士学位论文开题报告](nantong-education-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [南通大学教育科学学院2026开题通知附件4及5](https://jky.ntu.edu.cn/2026/1013/c3798a300298/page.htm) |
| [南通大学师范专业本科毕业设计](ntu-teacher-education-undergraduate-design) | Zotero 中文样式 | [南通大学教师教育学院：南通大学师范专业毕业设计格式（本科生用）](https://jsjy.ntu.edu.cn/main.htm) |
| [南通大学化学化工学院本科毕业论文（设计）](ntu-chem-undergraduate-thesis) | Zotero 中文样式 | [南通大学化学化工学院本科毕业设计（论文）官方格式](https://hgxy.ntu.edu.cn/2024/1010/c9282a251080/page.htm) |
| [南通大学生命科学学院和机械工程学院本科毕业论文（设计）](ntu-life-undergraduate-thesis) | Zotero 中文样式 | [南通大学生命科学学院和机械工程学院本科毕业设计（论文）官方格式](https://smkxxy.ntu.edu.cn/2024/0621/c2314a240363/page.htm) |
| [南通大学杏林学院创新创业课程建设项目结项报告书](ntu-xinglin-innovation-entrepreneurship-course-final) | `gb-t-7714-2025-numeric` | [南通大学杏林学院教务处项目结项通知附件2](https://xlxy.ntu.edu.cn/2026/1123/c3071a303215/page.htm) |
| [南通大学杏林学院机械工程本科毕业设计（论文）开题报告](ntu-xinglin-mechanical-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [南通大学机械工程学院：杏林学院机械工程专业本科毕业设计（论文）附件模板](https://sme.ntu.edu.cn/2023/0515/c1251a212339/page.htm) |
| [南阳师范学院高等学历继续教育本科学生实习报告](nynu-continuing-undergraduate-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [南阳师范学院高等学历继续教育本科学生实习报告官方模板](https://www2.nynu.edu.cn/xzbm/chjy/info/1004/1881.htm) |
| [南阳师范学院高等学历继续教育本科毕业论文（设计）](nynu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [南阳师范学院高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://www2.nynu.edu.cn/xzbm/chjy/info/1004/1881.htm) |
| [民族艺术 投稿论文](national-arts-cn-submission) | Zotero 中文样式 | [《民族艺术》刊内投稿须知；2026年第1期实际刊文及2021年第4期版面](https://eshukan.com/sci/scidisplayj.aspx?jid=9333) |
| [全国大学生化学实验创新设计大赛论文](national-chemistry-experiment-innovation-paper) | `american-chemical-society` | [第六届大赛组委会发布的附件1–3论文模板及附件5论文写作说明（天津商业大学转载）](https://www.tjcu.edu.cn/info/1080/31819.htm) |
| [全国大学生节能减排竞赛社会实践调查报告](national-energy-conservation-social-research-report) | `gb-t-7714-2015-numeric` | [全国大学生节能减排竞赛第十九届通知附件5（社会实践类）](https://www.jienengjianpai.org/nd.jsp?id=36) |
| [全国大学生节能减排竞赛科技作品设计说明书](national-energy-conservation-technology-design) | `gb-t-7714-2015-numeric` | [全国大学生节能减排竞赛第十九届通知附件4（科技作品类）](https://www.jienengjianpai.org/nd.jsp?id=36) |
| [全国大学生冶金科技竞赛作品说明书](national-metallurgy-innovation-project-report) | `gb-t-7714-2015-numeric` | [中国金属学会第九届大赛通知，附件5参赛作品说明书格式规范](https://www.csm.org.cn/col/col6291/art/2026/art_a2c7fffaba614ded893020a092878872.html) |
| [全国大学生智能汽车竞赛技术报告](national-smart-car-technical-report-2026) | `gb-t-7714-2015-numeric` | [全国竞赛秘书处主任发布的第二十一届技术报告要求细则、字体页边表和封面及授权附录](https://gitcode.csdn.net/6aa0e4a71a35784c8420b06d.html) |
| [全国大学生统计建模大赛参赛论文](national-statistical-modeling-competition-2026) | `gb-t-7714-2015-numeric` | [中国统计教育学会第十二届大赛通知及附件5（排版格式和示例）](https://www.cmathc.org.cn/tjjmds/news/412.html) |
| [全国大学生水利创新设计大赛作品说明书](national-water-conservancy-design-report) | `gb-t-7714-2015-numeric` | [中国水利教育协会第九届大赛通知，附件3参赛作品说明书格式规范](https://water.cau.edu.cn/art/2025/3/24/art_45241_1057010.html) |
| [国家教育考试科研规划课题设计论证活页](neea-education-examinations-research-project-rationale) | `gb-t-7714-2015-numeric` | [教育部教育考试院2026年申报公告附件4](https://ntce.neea.edu.cn/html1/report/2604/112-1.htm) |
| [全国教育科学规划年度项目申请书正文](onsgep-annual-education-project-proposal) | `gb-t-7714-2025-numeric` | [全国教育科学规划领导小组办公室2026年申报公告附件2及附件3](https://onsgep.moe.edu.cn/post/view/1848) |
| [国家民委民族研究项目课题论证活页](neac-ethnic-studies-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [国家民委民族研究项目2026年度申报通知附件2](https://kyc.jnmc.edu.cn/2026/0605/c1654a181608/pagem.htm) |
| [国家哲学社会科学成果文库成果概要活页](npss-achievement-library-anonymous-synopsis) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室2026年申报公告附件3](https://www.nopss.gov.cn/n1/2026/0708/c431033-40756042.html) |
| [《中华医学杂志》论著投稿](national-medical-journal-of-china-submission) | Zotero 中文样式 | [《中华医学杂志》官方作者须知](https://cs.medjournals.cn/cn/zhyxzz/authors/for-authors) |
| [国家资助博士后科研业绩评估考核资助申报书正文](cpsf-national-postdoctoral-performance-narrative) | `gb-t-7714-2025-numeric` | [博管办〔2026〕3号附件3-1（长安大学博士后工作站转载）](https://postdoctor.chd.edu.cn/info/1008/1071.htm) |
| [《遥感学报》中文论文投稿](journal-of-remote-sensing-cn-submission) | Zotero 中文样式 | [《遥感学报》2025年3月中文稿件模板](https://www.ygxb.ac.cn/cn/information/detail/1623) |
| [国家社科基金中华学术外译项目申请书正文](nssfc-chinese-academic-translation-project-application) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室2026年9月中华学术外译项目申报公告附件1](https://www.nopss.gov.cn/n1/2026/0910/c431031-40796372.html) |
| [国家社会科学基金年度项目申请书正文](nssfc-annual-project-application-draft) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室2026年度申报公告，附件2、3](https://www.nopss.gov.cn/n1/2026/0506/c431027-40714613.html) |
| [国家社会科学基金后期资助项目申请书正文](nssfc-late-stage-project-application-narrative) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室2026年7月申报公告附件1](https://www.nopss.gov.cn/n1/2026/0708/c431030-40756095.html) |
| [国家社会科学基金重大项目投标书正文](nssfc-major-project-bid-narrative) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室2026年11月重大项目招标公告附件2，表4–10](https://www.nopss.gov.cn/n1/2026/1109/c431028-40830766.html) |
| [國立臺灣大學碩博士學位論文](ntu-taiwan-graduate-thesis) | `harvard-cite-them-right` | [國立臺灣大學碩、博士學位論文格式規範及115年補充附件](https://www.lib.ntu.edu.tw/doc/cl/1150009478.pdf) |
| [國立臺灣科技大學碩博士學位論文](ntust-graduate-thesis) | `apa` | [國立臺灣科技大學博碩士學位論文撰寫要點](https://mba.ntust.edu.tw/var/file/13/1013/img/3511/311074754.pdf) |
| [全国交通运输及轨道交通竞赛作品说明书](national-transport-innovation-project-report) | `gb-t-7714-2015-numeric` | [轨道交通科技创新大赛原规范（另两赛事按其同版通知）](https://www.crs.org.cn/u/cms/www/202604/30160319gavk.pdf#page=12) |
| [國立清華大學碩博士學位論文](nthu-hsinchu-graduate-thesis) | `apa` | [國立清華大學研究生畢業論文格式條例](https://registra.site.nthu.edu.tw/var/file/211/1211/img/153498830.pdf) |
| [国防科技大学硕士与博士学位论文](nudt-graduate-thesis) | `gb-t-7714-2015-numeric` | [国防科技大学研究生论文 LaTeX 排版参考](https://github.com/Ballad1214/nudtpaper/tree/e9e5f22f9252750c61e8c0d949fafb80631a89e0) |
| [天然气工业投稿论文](natural-gas-industry-cn-submission) | Zotero 中文样式 | [编辑部现行下载中心《投稿模板》（2020年3月更新）及2021年4月投稿须知](https://www.cngascn.com/index/lists/downloads.html) |
| [Natural Hazards Center 快速响应研究提案](natural-hazards-center-quick-response-proposal-narrative) | `apa` | [Natural Hazards Center Quick Response Research Award Program Proposal Template (updated December 2025)](https://hazards.colorado.edu/quick-response-program/guidelines) |
| [《Natural Language Processing》投稿稿](cambridge-natural-language-processing-submission) | `chicago-author-date` | [Natural Language Processing Preparing Your Materials and Cambridge Medium class](https://www.cambridge.org/core/journals/natural-language-processing/information/author-instructions/preparing-your-materials) |
| [《Nature》研究论文初投稿](nature-article-initial-submission) | `nature` | [Nature initial submission and Article formatting guide](https://www.nature.com/nature/for-authors/initial-submission) |
| [《Nature Communications》研究论文初投稿](nature-communications-article-initial) | `nature` | [Nature Communications formatting instructions and submission guide](https://www.nature.com/ncomms/submit/how-to-submit) |
| [NBER 工作论文](nber-working-paper) | `apa` | [NBER Working Papers, disclosure policy and issued working paper 35027 (2026)](https://www.nber.org/papers) |
| [北卡罗来纳州立大学 GES 种子基金申请书](ncsu-ges-center-seed-funding-proposal-2026-27) | `apa` | [NC State GES Seed Funding Call 2026–27](https://ges.research.ncsu.edu/2026/05/ges-seed-funding-call-for-proposals-2026-2027-academic-year/) |
| [北卡罗来纳州立大学自然与健康种子基金申请书](ncsu-nature-health-seed-grant-proposal) | `apa` | [Nature & Health Seed Grant RFP](https://provost.ncsu.edu/global-one-health-academy/wp-content/uploads/sites/3/2026/10/26-27-Nature-Health-Seed-Grant-RFP-1.pdf) |
| [北卡罗来纳州立大学硕博学位论文](ncsu-graduate-thesis) | `apa` | [NC State Graduate School Electronic Theses and Dissertations Guide](https://grad.ncsu.edu/students/etd/etd-guide/) |
| [国家文物政策理论研究课题项目申报书正文](ncha-cultural-relic-policy-research-application-narrative) | `gb-t-7714-2025-numeric` | [国家文物局课题申报通知附件2（中国海洋大学文科处转发）](https://wkc.ouc.edu.cn/2026/0806/c19691a535237/page.htm) |
| [南昌航空大学物理实验报告](nchu-physics-lab-report) | `gb-t-7714-2015-numeric` | [南昌航空大学物理实验中心：实验报告格式](https://pec.nchu.edu.cn/syjx/kcgf/content_102020) |
| [国家发展改革委国民经济综合司研究课题申报正文](ndrc-national-economy-research-project-narrative) | `gb-t-7714-2025-numeric` | [国家发展改革委国民经济综合司2026年度研究课题征集公告附件](https://www.ndrc.gov.cn/xwdt/tzgg/202604/t20260413_1404646.html) |
| [国家发展改革委社会发展司研究课题申报正文](ndrc-social-development-division-research-project-narrative) | `gb-t-7714-2025-numeric` | [国家发展改革委社会发展司2026年研究课题征集公告附件](https://www.ndrc.gov.cn/xwdt/tzgg/202604/t20260416_1404717_ext.html) |
| [NDSS 2027 会议论文](ndss-conference) | `ieee` | [NDSS Symposium 2027 Call for Papers and conference template](https://www.ndss-symposium.org/ndss2027/submissions/templates/) |
| [《新英格兰医学杂志》原创研究论文初投稿](nejm-original-article-initial) | `the-new-england-journal-of-medicine` | [NEJM New Manuscripts and Article Types](https://www.nejm.org/author-center/new-manuscripts) |
| [信息网络安全投稿](netinfo-security-cn-submission) | Zotero 中文样式 | [《信息网络安全》2025-02-17修订官方写作要求与2026年26卷10期（HTTP原件可达）](https://netinfo-security.org/fileup/1671-1122/ITEM/20250227141541.doc) |
| [广东东软学院本科毕业设计（论文）](nuit-undergraduate-thesis) | Zotero 中文样式 | [东软学院校〔2025〕118号](https://www.nuit.edu.cn/jwb/jxgl/gzzd1/xxjxglgzzd/content_11679) |
| [新型炭材料（中英文）投稿稿](new-carbon-materials-bilingual-submission) | Zotero 中文样式 | [ScienceEngine《New Carbon Materials》现行作者指南及2026原刊](https://www.sciengine.com/NCM/authorCenter?scroll=section_2) |
| [电影新作投稿论文](new-films-cn-submission) | Zotero 中文样式 | [2021年3月17日编辑部公众号投稿须知转载；2020年原刊与2024、2026文本互证](https://journal.yuanpingjia.com.cn/Journal/Details/11706) |
| [New Zealand Journal of Forestry Science 研究论文投稿稿](new-zealand-journal-of-forestry-science-en-research-submission) | Zotero 中文样式 | [New Zealand Journal of Forestry Science author guidelines and manuscript template](https://nzjforestryscience.nz/index.php/nzjfs/about/submissions) |
| [《新闻与写作》中文投稿稿](news-and-writing-cn-submission) | Zotero 中文样式 | [《新闻与写作》编辑部论文格式与匿名来稿规则](https://news.bjd.com.cn/common/writing.html) |
| [宁波大学本科毕业设计（论文）](nbu-undergraduate-thesis) | Zotero 中文样式 | [宁波大学本科论文 LaTeX 模板（马千里整理）](https://github.com/Yuki-zik/nbu-bachelor-thesis-template/tree/e106d2b691d0fabf800884e696dd3ee8eaa83f0e) |
| [宁夏大学研究生学位论文](nxu-graduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学研究生学位论文格式规范](https://graduate.nxu.edu.cn/info/1100/8427.htm) |
| [宁夏大学数学统计学院本科毕业论文](nxu-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [宁夏大学数学统计学院本科生毕业论文撰写规范及封面、附表](https://sxtj.nxu.edu.cn/__local/5/BA/98/432B0990A6E49EB9604268A2098_D4711E8B_60E9C.pdf?e=.pdf) |
| [南京农业大学工学院本科毕业设计](njau-engineering-undergraduate-design) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业设计指导手册](https://coe.njau.edu.cn/__local/1/D6/9B/CAB2EB0EA52EE22C10C67550374_349DD79A_7B645.pdf) |
| [南京农业大学普通本科毕业论文](njau-regular-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京农业大学本科毕业论文撰写规范与自然科学当届通知](https://nx.njau.edu.cn/info/1112/10915.htm) |
| [新泽西理工学院博士／硕士学位论文](njit-dissertation-thesis) | `apa` | [NJIT Office of Graduate Studies MS Theses and PhD Dissertations](https://www.njit.edu/graduatestudies/thesis.php) |
| [南京邮电大学理工及教育类本科毕业设计（论文）](njupt-engineering-undergraduate-thesis) | Zotero 中文样式 | [南京邮电大学2026届本科毕业设计（论文）工作规定 · 附件三](https://cm.njupt.edu.cn/2026/0916/c2394a308519/page.htm) |
| [南京师范大学中北学院美术与设计学院本科毕业论文（设计）](nnudy-arts-design-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [美术与设计学院本科生毕业设计（论文）撰写参考规范及模版](https://msx.nnudy.edu.cn/c701/20250430/i40403.html) |
| [噪声与振动控制投稿论文](noise-and-vibration-control-cn-submission) | Zotero 中文样式 | [《噪声与振动控制》2024年4月1日修订官方论文模板](https://nvc.sjtu.edu.cn/CN/column/column18.shtml) |
| [华北电力大学博士学位论文](ncepu-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学博士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/d1235822dbde49f095df4e83581c235b.htm) |
| [华北电力大学国际学生英文学术博士学位论文](ncepu-international-doctoral-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学国际学生博士学位论文书写范例](https://studyatncepu.ncepu.edu.cn/docs/2025-07/8d18515b1979495fa05fad470cb3b3a6.pdf) |
| [华北电力大学硕士学位论文](ncepu-masters-thesis) | `chinese-gb7714-2005-numeric` | [华北电力大学硕士学位论文撰写规范及范例](https://yjsy.ncepu.edu.cn/zyxw/xwlw/61ab20431ff443ef989f81215c2d5973.htm) |
| [华北电力大学本科实习报告书](ncepu-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [教务处学生服务手册附表原样](https://cese.ncepu.edu.cn/docs/2022-06/934b7f46c86f4a81b9bba91e7ef6b780.pdf#page=24) |
| [华北电力大学本科毕业设计（论文）](ncepu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华北电力大学本科毕业论文 LaTeX 排版参考](https://github.com/obster-y/NCEPU-thesis/tree/c3a0192c07efbfbe4065885f070b3c4985fa2995) |
| [北达科他州立大学学位论文](north-dakota-state-graduate-disquisition) | `apa` | [NDSU Publication Guidelines and Disquisition Templates](https://www.ndsu.edu/cfwriters/disquisitions/templates-forms) |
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
| [北亚利桑那大学学位论文](northern-arizona-graduate-thesis) | `apa` | [ETD Format Checklist Guide](https://in.nau.edu/wp-content/uploads/sites/320/ETD-Format-Checklist-Guide.pdf) |
| [北方园艺投稿论文](northern-horticulture-cn-submission) | Zotero 中文样式 | [《北方园艺》2025年第13期刊内征稿简则](https://eshukan.com/sci/scidisplayj.aspx?jid=3053&jtype=0) |
| [北伊利诺伊大学硕士与博士学位论文](niu-graduate-thesis-2026) | `apa` | [Northern Illinois University Graduate School: formatting requirements for Fall 2026 and later](https://www.niu.edu/grad/thesis/formatting.shtml) |
| [北方岩画研究基地课题设计论证活页](honder-northern-rock-art-research-2026-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026年度课题申报公告及附件2](https://www.honder.com/bfyhyjs/news/info28189.html) |
| [西北农林科技大学研究生学位论文](nwafu-graduate-thesis) | Zotero 中文样式 | [西北农林科技大学研究生学位论文撰写规范指导意见及其格式示例](https://yjshy.nwafu.edu.cn/xwgl/xwsy/xwlwxzgf/8ae4dda6e6be4ac6895f509d84bc68c3.htm) |
| [西北农林科技大学资源环境学院本科毕业论文（设计）立题审批表](nwafu-undergraduate-topic-approval) | `gb-t-7714-2015-numeric` | [西北农林科技大学资源环境学院2027届选题及开题论证通知附件1](https://zhxy.nwsuaf.edu.cn/tzgg/e6cc118ed1264071a6253947ebdb1985.htm) |
| [西北农林科技大学本科毕业论文（设计）](nwafu-undergraduate-thesis) | Zotero 中文样式 | [教务〔2026〕3号：本科毕业论文（设计）撰写规范与编排要求](https://zhxy.nwsuaf.edu.cn/docs/2026-04/aeb209c835db475f86f5b81c60e2deb9.pdf) |
| [西北师范大学高等学历继续教育本科毕业论文（设计）](nwnu-ce-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西北师范大学继续教育学院：2026年春高等学历继续教育毕业论文通知附件3（写作规范及原封面）](https://jxjy.nwnu.edu.cn/index.php/adult/articles/MA7bnp73d/cr-jxgz) |
| [西北大学博士学位论文](nwu-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西北大学研究生学位论文撰写规范（研字〔2019〕7号）](https://yjs.nwu.edu.cn/info/1078/4512.htm) |
| [西北大学本科毕业论文（设计）](nwu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西北大学本科毕业论文（设计）写作与印制规范](https://ems.nwu.edu.cn/info/1047/11089.htm) |
| [西北地质](northwestern-geology-cn-submission) | Zotero 中文样式 | [《西北地质》编辑部现行论文模板](https://xbdz.net.cn/lunwenmuban) |
| [西北工业大学本科毕业设计（论文）](nwpu-undergraduate-thesis) | Zotero 中文样式 | [西北工业大学本科毕业论文维护版及其校方依据](https://github.com/JiayiYan2001/nwputhesis/tree/a49643fe7b577beeb7cc071f1df44edffafe6604) |
| [国家自然科学基金卓越研究群体项目申请书正文](nsfc-excellent-research-group-application-narrative) | `gb-t-7714-2025-numeric` | [国家自然科学基金卓越研究群体项目2026年填报说明和撰写提纲](https://www.nsfc.gov.cn/p1/2931/3971/3995/zyyjqtxm2026.html) |
| [国家自然科学基金优秀青年科学基金（海外）申报科研正文](nsfc-overseas-excellent-young-scientists-research-narrative) | `gb-t-7714-2025-numeric` | [基金委海外优青项目指南及科学基金网络信息系统正式2026版申请书](https://www.nsfc.gov.cn/p1/3381/2824/121517.html) |
| [国家自然科学基金资助项目计划书报告正文](nsfc-funded-project-plan-narrative-2026) | `gb-t-7714-2025-numeric` | [国家自然科学基金项目计划书填报操作指南及2026年度预算制、包干制计划书填报说明](https://grants.nsfc.gov.cn/egrantres/handbook/tianbaoxiangmujihuashu_fzr.pdf) |
| [国家自然科学基金面上项目和青年科学基金（C类）申请书正文](nsfc-general-young-c-application-maintext) | `gb-t-7714-2015-numeric` | [国家自然科学基金委2026年度申请书改版通知与提纲](https://www.nsfc.gov.cn/p1/3381/2821/99242.html) |
| [国家自然科学基金委高技术中心战略研究课题申报正文](nsfc-htrdc-strategic-research-narrative) | `gb-t-7714-2025-numeric` | [国家自然科学基金委高技术研究发展中心2026年度第一批战略研究课题公告附件](https://www.nsfc.gov.cn/p1/3381/2824/140189.html) |
| [国家自然科学基金创新研究群体项目申请书正文](nsfc-innovative-research-group-application-narrative) | `gb-t-7714-2025-numeric` | [2026年创新研究群体项目填报说明与撰写提纲](https://www.ahslyy.com.cn/upload/cn/file/2026-01/1769130484547.zip) |
| [国家自然科学基金组织间合作研究项目报告正文](nsfc-international-organizational-cooperation-research-narrative) | `gb-t-7714-2025-numeric` | [2026年度内地与香港联合科研资助基金合作研究重点项目附件报告正文撰写提纲](https://www.nsfc.gov.cn/p1/3381/2824/98214.html) |
| [国家自然科学基金重大科研仪器研制项目自由申请正文](nsfc-major-scientific-instrument-free-research-narrative) | `gb-t-7714-2025-numeric` | [国家自然科学基金2026年国家重大科研仪器研制项目自由申请填报说明与撰写提纲](https://www.nsfc.gov.cn/p1/2931/3971/3997/gjzdkyyqyzxm2026.html) |
| [国家自然科学基金地区科学基金及重点项目申请书正文](nsfc-regional-key-application-maintext) | `gb-t-7714-2015-numeric` | [国家自然科学基金委2026年度申请通告；地区与重点正文原样分别参照 fylimas/nsfc 和 YimianDai/iNSFC 的2026存档](https://www.nsfc.gov.cn/p1/3381/2824/99667.html) |
| [国家自然科学基金外国优秀与资深学者研究基金英文正文](nsfc-rfis-excellent-senior-application-narrative) | `apa` | [NSFC RFIS 2026 Edition Research Proposal E/S](https://www.nsfc.gov.cn/p1/3381/2824/100065.html) |
| [国家自然科学基金外国青年学者研究基金英文申请正文](nsfc-rfis-young-application-narrative) | `apa` | [NSFC RFIS 2026 Edition Research Proposal for Young Scientists](https://www.nsfc.gov.cn/p1/3381/2824/100065.html) |
| [国家自然科学基金战略性合作研究项目英文正文](nsfc-sdic-strategic-cooperation-research-narrative) | `apa` | [国家自然科学基金2026年度第二批SDIC官方申报公告附件1](https://www.nsfc.gov.cn/p1/3381/2824/136760.html) |
| [国家自然科学基金青年科学基金项目（A类、B类）申请书正文](nsfc-young-ab-application-maintext) | `gb-t-7714-2015-numeric` | [国家自然科学基金委2026年度集中接收通告及 A／B 类正文](https://www.nsfc.gov.cn/p1/3381/2824/99667.html) |
| [国自然与香港研资局合作重点及青年项目英文申请正文](nsfc-rgc-crs-yrs-full-proposal-narrative) | `elsevier-harvard` | [NSFC/RGC CRS 1 and YRS 1 (Nov 26), Part II, items 1–2](https://www.ugc.edu.hk/eng/rgc/funding_opport/nsfc_crs/how_to_apply.html) |
| [国自然与香港研资局联合科研英文预申请正文](nsfc-rgc-jrs-preliminary-proposal-narrative) | `apa` | [RGC Joint Research Scheme, NSFC/RGC 1a (Nov 26), items 4–6](https://www.ugc.edu.hk/eng/rgc/funding_opport/nsfc/how_to_apply.html) |
| [国家自然科学基金中西合作项目英文科研申请正文](nsfc-aei-bilateral-scientific-technical-proposal) | `gb-t-7714-2025-numeric` | [国家自然科学基金委2026年可持续发展国际合作科学计划首批指南附件3第2–5节](https://www.nsfc.gov.cn/p1/3381/2824/121525.html) |
| [国家自然科学基金中埃合作项目英文申请 Part B](nsfc-asrt-bilateral-research-proposal-part-b) | `gb-t-7714-2025-numeric` | [NSFC–ASRT 2026合作研究正式指南附件1 Part B](https://www.nsfc.gov.cn/p1/3381/2824/139888.html) |
| [国家自然科学基金中伊合作项目英文科研申请正文](nsfc-insf-cooperative-research-narrative) | `apa` | [国家自然科学基金委2026年度中伊合作研究项目指南附件1](https://www.nsfc.gov.cn/p1/3381/2824/137823.html) |
| [国自然中日双边研讨会英文申请正文](nsfc-jsps-joint-seminar-research-narrative) | `elsevier-harvard` | [NSFC–JSPS joint seminar application, official Annex 2, page 2](https://www.nsfc.gov.cn/p1/3381/2824/136593.html) |
| [国家自然科学基金中波联合研究英文申请书正文](nsfc-ncn-joint-project-description-narrative) | `apa` | [NSFC–NCN 2027 call, Annex 1; SHENG 5 Joint Project Description](https://www.nsfc.gov.cn/p1/3381/2824/147575.html) |
| [国自然中韩合作研究英文申请正文](nsfc-nrf-china-korea-research-narrative) | `elsevier-harvard` | [NSFC–NRF China–Korea Joint Research Program, official English Annex 2](https://www.nsfc.gov.cn/p1/3381/2824/137822.html) |
| [国家自然科学基金中俄联合研究英文申请书正文](nsfc-rsf-joint-project-description-narrative) | `apa` | [2026 NSFC–RSF bilingual call, Annex 1, Table_R06](https://www.nsfc.gov.cn/p1/3381/2824/100469.html) |
| [国家自然科学基金中塞联合研究英文申请书正文](nsfc-sfrs-joint-research-proposal-narrative) | `apa` | [基金委2026年中塞合作研究项目正式指南附件1](https://www.nsfc.gov.cn/p1/3381/2824/140949.html) |
| [国家社会科学基金教育学重大项目投标书：项目设计论证](nssfc-education-major-project-design-narrative) | `gb-t-7714-2025-numeric` | [全国教育科学规划领导小组办公室2026年招标公告附件2](https://onsgep.moe.edu.cn/post/view/1847) |
| [国家社科基金冷门绝学研究专项学术团队申请书正文](nssfc-rare-disciplines-team-application-narrative) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室申报公告附件1：学术团队项目申请书](https://www.nopss.gov.cn/n1/2026/0716/c431029-40761983.html) |
| [国家社科基金冷门绝学研究专项学者个人申请书正文](nssfc-rare-disciplines-individual-application-narrative) | `gb-t-7714-2025-numeric` | [全国哲学社会科学工作办公室申报公告附件2：学者个人项目申请书](https://www.nopss.gov.cn/n1/2026/0716/c431029-40761983.html) |
| [南洋理工大學機械與航太工程學院授課型碩士論文](ntu-singapore-mae-coursework-msc-dissertation) | `ieee` | [NTU Singapore MAE Guidelines for Students Writing MSc Dissertations](https://www.ntu.edu.sg/media/docs/librariesprovider122/curriculum/guidelines-for-students-writing-msc-dissertations(v-2_250226).pdf?Status=Master) |
| [南京航空航天大学本科毕业设计（论文）任务书](nuaa-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务部2027届开题通知附件1：本科毕业设计（论文）任务书Word原件](https://aao.nuaa.edu.cn/_t753/2025/1217/c11066a420313/page.htm) |
| [南京航空航天大学本科毕业设计（论文）中期检查表](nuaa-undergraduate-thesis-interim) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务处本科毕业设计（论文）资料：中期检查表（学生用表）现行Word](https://aao.nuaa.edu.cn/2024/0621/c19620a347605/page.htm) |
| [南京航空航天大学本科毕业设计（论文）开题报告](nuaa-undergraduate-thesis-proposal) | `gb-t-7714-2025-numeric` | [南京航空航天大学教务部2027届开题通知附件3：本科毕业设计（论文）开题报告Word原件](https://aao.nuaa.edu.cn/_t753/2025/1217/c11066a420313/page.htm) |
| [《核科学与工程》投稿稿](nuclear-science-and-engineering-china-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《核科学与工程》编辑部正式投稿稿模板](https://hkxy.cbpt.cnki.net/portal/journal/portal/client/news/3a66164c501edb0dc31675d02b85aed4) |
| [核技术投稿论文](nuclear-techniques-cn-submission) | Zotero 中文样式 | [《核技术》现行投稿指南](https://hjsu.publish.founderss.cn/zh/info/3595/) |
| [南京信息工程大学继续教育本科毕业论文（设计）](nuist-continuing-undergraduate-2027) | `gb-t-7714-2015-numeric` | [2027届继续教育专升本论文（设计）附录10、11](https://webs.nuist.edu.cn/_s35/2026/1120/c9321a303545/page.psp) |
| [南京信息工程大学英语专业本科毕业论文](nuist-english-undergraduate-thesis) | `apa` | [南京信息工程大学英语系本科学位论文写作规范与论文模板](https://cla.nuist.edu.cn/997/list.htm) |
| [南京信息工程大学日语专业本科毕业论文](nuist-japanese-undergraduate-thesis) | Zotero 中文样式 | [南京信息工程大学本科生毕业论文（日语专业）排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [南京信息工程大学普通本科毕业论文（设计）](nuist-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [南京信息工程大学本科生毕业论文（设计）撰写排版规范](https://cla.nuist.edu.cn/997/list.htm) |
| [新加坡國立大學英國文學榮譽本科論文](nus-english-literature-honours-thesis) | `modern-language-association` | [NUS ELTS: The Honours Thesis (English Literature), AY 2026–27](https://fass.nus.edu.sg/elts/wp-content/uploads/sites/5/2026/10/HT_Format_EN_AY2026-27.pdf) |
| [西北农林科技大学化学与药学院本科毕业论文开题报告](nwafu-chemistry-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [化学与药学院2027届本科毕业论文开题通知·开题报告模板](https://hxyyxy.nwafu.edu.cn/tzggxyB/2e56de9daa374f99b85d7c4f80fbbe66.htm) |
| [西北农林科技大学汉语国际教育本科毕业论文开题报告](nwafu-chinese-education-undergraduate-proposal) | Zotero 中文样式 | [语言文化学院2027届本科毕业论文开题答辩通知·附件6-2](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [西北农林科技大学经济管理学院本科毕业论文开题报告](nwafu-economics-undergraduate-proposal) | Zotero 中文样式 | [西北农林科技大学经济管理学院2027届开题通知·附件3内容及封面规范](https://cem.nwafu.edu.cn/tzgg/33c1e588af49414b96115366d3e2cdd6.htm) |
| [西北农林科技大学风景园林艺术学院本科毕业论文任务书](nwafu-landscape-undergraduate-thesis-assignment) | `gb-t-7714-2015-numeric` | [西北农林科技大学风景园林艺术学院2027届本科毕业论文开题论证通知附件2](https://ylxy.nwafu.edu.cn/tzgg/4bb00de13ac24c038cca19374100d1d0.htm) |
| [西北农林科技大学英语专业本科毕业论文开题报告](nwafu-english-undergraduate-proposal) | `apa` | [语言文化学院2027届开题工作通知·附件6-1](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [西北农林科技大学风景园林艺术学院本科毕业论文开题报告](nwafu-landscape-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [风景园林艺术学院2027届开题论证通知·附件3](https://ylxy.nwafu.edu.cn/tzgg/4bb00de13ac24c038cca19374100d1d0.htm) |
| [西北农林科技大学俄语专业本科毕业论文开题报告](nwafu-russian-undergraduate-proposal) | `gost-r-7-0-5-2008` | [语言文化学院2027届开题工作通知·附件6-3](https://fld.nwsuaf.edu.cn/tzgg/d8b90103599d454b9a02d6887ab0e182.htm) |
| [西北工业大学材料学院专业硕士学位论文](nwpu-materials-professional-master) | Zotero 中文样式 | [西北工业大学研究生院写作指南（2025版）](https://gs.nwpu.edu.cn/info/2283/30467.htm) |
| [中国海洋大学高等学历继续教育本科毕业论文（设计）开题报告](ouc-continuing-education-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2026工作通知与现行管理规定附件2完整官样](https://jxjy.ouc.edu.cn/2026/0108/c30124a514716/page.htm) |
| [中国海洋大学食品科学与工程学院实验报告](ouc-food-science-lab-report) | `gb-t-7714-2015-numeric` | [官方实验教学/课程格式](https://cfse.ouc.edu.cn/spjx/2023/1204/c30177a449386/page.htm) |
| [中国海洋大学人文社科类研究生学位论文](ouc-humanities-graduate-thesis) | `china-national-standard-gb-t-7714-2015-author-date` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [《中国海洋大学学报（自然科学版）》中文研究稿](ocean-university-of-china-natural-sciences-journal-cn-submission) | Zotero 中文样式 | [中国海洋大学期刊社：《中国海洋大学学报（自然科学版）》投稿须知](https://xuebao.ouc.edu.cn/17728/list.htm) |
| [中国海洋大学优秀通识教育课程论文](ouc-undergraduate-general-education-paper-award) | `gb-t-7714-2015-numeric` | [中国海洋大学2026年优秀通识教育课程作品评选通知：二（一）、三（二）](https://jwc.ouc.edu.cn/2026/0630/c6517a533325/page.htm) |
| [中国海洋大学理工农医类研究生学位论文](ouc-stem-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [中国海洋大学研究生学位论文书写格式统一要求](https://grad.ouc.edu.cn/2026/0915/c13024a537215/page.htm) |
| [中国海洋大学本科毕业论文（设计）](ouc-undergraduate-2027) | `gb-t-7714-2015-numeric` | [中国海洋大学2027届本科毕业论文（设计）撰写规范及附表](https://jwc.ouc.edu.cn/2026/1023/c6517a540119/page.htm) |
| [俄亥俄大学原创研究奖项目申请书](ohio-university-original-work-award-research-proposal) | `apa` | [Ohio University Graduate College Original Work Award current proposal guidelines](https://www.ohio.edu/graduate/funding/original-work-award-guidelines) |
| [《石油与天然气地质》投稿稿](oil-and-gas-geology-cn-submission) | Zotero 中文样式 | [编辑部论文模板（2026年11月17日更新）](https://ogg.pepris.com/cn/newsInfo/21509/0) |
| [老道明大学硕博学位论文](old-dominion-graduate-thesis) | `apa` | [Old Dominion University Thesis and Dissertation Guide and Sample](https://www.odu.edu/graduateschool/thesis-dissertation-preparation-submission) |
| [《Online Learning Journal》投稿稿](online-learning-journal-en-submission) | `apa` | [Online Learning Journal — Author Formatting Guide and Template](https://olj.onlinelearningconsortium.org/index.php/olj/libraryFiles/downloadPublic/8) |
| [Online-Journals.org 英文投稿稿](online-journals-ijet-ijim-ijep-ijoe-en-submission) | `ieee` | [Shared Online-Journals.org manuscript style and template](https://online-journals.org/index.php/i-jet/libraryFiles/downloadPublic/69) |
| [《开放教育研究》投稿稿](open-education-research-cn-submission) | Zotero 中文样式 | [《开放教育研究》官方投稿格式](https://openedu.sou.edu.cn/frontsite/paper.aspx) |
| [Open Geosciences](open-geosciences-en-initial-submission) | `elsevier-vancouver` | [Open Geosciences official author instructions and manuscript template](https://www.degruyterbrill.com/journal/key/geo/html) |
| [国家开放大学科研项目论证活页](open-university-of-china-research-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [国家开放大学国开研函〔2026〕1号附件3，物理第17页](https://www.oucc.edu.cn/uploads/files/20261028/52a6e1c2e0f4e512cf0eaa9942c92324.pdf#page=17) |
| [《运筹学学报（中英文）》中文投稿稿](operations-research-transactions-cn-submission) | Zotero 中文样式 | [《运筹学学报（中英文）》官方论文模板](https://www.ort.shu.edu.cn/CN/column/column7.shtml) |
| [Optica Applicata 英文投稿稿](optica-applicata-en-submission) | `elsevier-with-titles` | [Optica Applicata — Instruction for the manuscript preparation](https://opticaapplicata.pwr.edu.pl/docs/OA_instruction.pdf) |
| [Optica 期刊通用投稿稿](optica-universal-manuscript) | `optics-express` | [Optica Publishing Group official universal manuscript template](https://opg.optica.org/content/author/portal/item/templates-default/) |
| [Optics Letters 与 Optica 短稿长度核对版](optica-letters-length-check) | `optics-letters` | [Optica Publishing Group official length-check LaTeX template](https://www.overleaf.com/latex/templates/length-check-latex-template-for-preparing-an-article-for-submission-to-optica-publishing-group-journals-ao-jocn-josa-a-josa-b-ol-optica-and-prj/gwchqxxvdhsb) |
| [俄勒冈州立大学农业研究基金会竞争性项目申请正文](osu-arf-competitive-grants-proposal-body) | `apa` | [ARF 2027–29 Request for Proposals, instructions and proposal-body template](https://agresearchfoundation.oregonstate.edu/sites/agresearchfoundation.oregonstate.edu/files/2026-08/ARF%20Competitive%20Grant%20RFP%202027-29_3.pdf) |
| [俄勒冈州立大学 TERA 跨学科科研种子基金申请正文](oregon-state-tera-academy-seed-narrative) | `apa` | [Oregon State University 2027 TERA Academy Seed Funds — Narrative Plan](https://research.oregonstate.edu/ora/tera-academy/academy-seed-funds) |
| [俄勒冈州立大学硕博学位论文](oregon-state-graduate-thesis) | `apa` | [Oregon State OGE Formatting Guide and April 2025 Word Pretext Pages](https://graduate.oregonstate.edu/current-students/thesis-guide/formatting-thesis-or-dissertation) |
| [OUP 当代大开本](oup-contemporary-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 现代大开本](oup-modern-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 现代中开本](oup-modern-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 现代小开本](oup-modern-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 传统大开本](oup-traditional-large) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 传统中开本](oup-traditional-medium) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [OUP 传统小开本](oup-traditional-small) | `oxford-journals-scimed-author-date` | [Oxford University Press publisher guidelines and supported-journal matrix; source v1.5](https://academic.oup.com/journals/pages/authors/preparing_your_manuscript) |
| [牛津大学互联网研究所 DPhil 学位论文](oxford-oii-dphil) | `apa` | [Oxford Internet Institute 2026–27 DPhil Handbook, §§7.1 and 7.3](https://www.oii.ox.ac.uk/wp-content/uploads/2026/10/OII-DPhil-Handbook-2026-27-final-v1.0.pdf) |
| [牛津大学数学研究所 DPhil 学位论文](oxford-mathematics-dphil) | `springer-lecture-notes-in-computer-science-alphabetical` | [University of Oxford Mathematical Institute, A Thesis Class (ociamthesis)](https://www.maths.ox.ac.uk/members/it/faqs/latex/thesis-class) |
| [《涂料工业》投稿稿](paint-and-coatings-industry-cn-submission) | `gb-t-7714-2015-numeric` | [《涂料工业》2024-04-09投稿须知（2026年第7期同规）](https://www.cn-pci.com/CN/column/column5.shtml) |
| [PAJAIS 英文投稿稿](pajais-research-article-en-submission) | `apa-6th-edition` | [PAJAIS Guide for Authors](https://aisel.aisnet.org/pajais/styleguide.html) |
| [《故宫博物院院刊》中文投稿稿](palace-museum-journal-cn-submission) | Zotero 中文样式 | [《故宫博物院院刊》来稿规范及官方 DOCX](https://ggbw.cbpt.cnki.net/EditorCN/PromptPageInfo.aspx?c=3&t=v) |
| [Panoeconomicus 投稿稿](panoeconomicus-en-submission) | `chicago-author-date` | [Panoeconomicus: Author Guidelines and instructions](https://panoeconomicus.org/index.php/jorunal/about/submissions) |
| [PAROLE 语言学与教育杂志投稿模板](parole-journal-of-linguistics-and-education-en-submission) | `apa` | [PAROLE author guidelines](https://ejournal.undip.ac.id/index.php/parole/about/submissions) |
| [《模式识别与人工智能》投稿稿](prai-journal-submission) | Zotero 中文样式 | [《模式识别与人工智能》作者中心《论文模板》及《投稿须知》](https://manu35.magtech.com.cn/JournalX_prai/basicinfo/viewHtmlFile.action?id=23) |
| [Peer Community In 预印本投稿稿](peer-community-in-preprint-submission) | `elsevier-harvard` | [Peer Community In preprint submission template (PCI first-page mode)](https://www.overleaf.com/latex/templates/pci-and-peer-community-journal/htqvgtcwzxxz) |
| [PeerJ 系列期刊投稿稿](peerj-manuscript) | `peerj` | [PeerJ Author Instructions and shared Research Manuscript and Literature Review templates](https://peerj.com/journals/peerj/author-instructions/) |
| [北京协和医学院硕士与博士学位论文](pumc-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京协和医学院研究生学位论文写作规范](https://graduate.pumc.edu.cn/pyb/info/1102/1464.htm) |
| [北京大学博雅博士后研究计划](pku-boya-postdoc-research-plan) | `gb-t-7714-2015-numeric` | [北京大学博士后办公室2026年博雅博士后申报通知及官方申请书](https://postdocs.pku.edu.cn/tzgg/3bb64ae6881c498eb74a84c5267d5617.htm) |
| [北京大学才斋讲堂研究生课程论文](pku-caizhai-graduate-course-paper) | `gb-t-7714-2015-numeric` | [北京大学研究生院2026—2027学年第一学期“才斋讲堂”课程考核说明](https://grs.pku.edu.cn/tzgg/4037864e3f7046448d2ac96a1b914a8b.htm) |
| [北京大学教育评论投稿](peking-university-education-review-cn-submission) | `gb-t-7714-2015-numeric` | [《北京大学教育评论》2026年第24卷第4期实刊及官网投稿说明](https://ccj.pku.edu.cn/journal/info?jid=93664&viid=889368135938117) |
| [北京大学研究生学位论文](pku-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [北京大学研究生院学位论文模板及现行终稿提交要求](https://grs.pku.edu.cn/xwgz11/xwsy11/bsxw111/gztz09/59697373f2ba40acbc95918ac3fb9d36.htm) |
| [中外法学 投稿论文](peking-university-law-journal-cn-submission) | Zotero 中文样式 | [《中外法学》2026年第3期引证体例及2026年第1期原刊](https://ccj.pku.edu.cn/article/info?aid=394043565) |
| [北京大学公共卫生学院研究生开题报告](pku-sph-graduate-proposal-2026) | `gb-t-7714-2025-numeric` | [北京大学公共卫生学院2026-12-11研究生开题规定，附件2开题报告模板](https://sph.pku.edu.cn/info/1119/48781.htm) |
| [宾夕法尼亚州立大学硕博学位论文](penn-state-graduate-thesis) | `apa` | [Penn State Fox Graduate School Thesis and Dissertation Handbook, August 2026](https://gradschool.psu.edu/assets/uploads/documents/Thesis-and-Dissertation-Handbook08272026.pdf) |
| [《Pertanika Journal of Social Sciences & Humanities》投稿稿](pertanika-jssh-english-research-submission) | `apa` | [PJSSH Submission Guidelines and Instructions to Authors](https://pertanika.upm.edu.my/pjssh/submission/regular-guideline) |
| [《石油勘探与开发》中文投稿稿](petroleum-exploration-development-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《石油勘探与开发》编辑部现行投稿须知](https://www.cpedm.com/CN/column/column5.shtml) |
| [《哲学分析》投稿稿](philosophical-analysis-cn-submission) | Zotero 中文样式 | [上海社科院哲学所现行《哲学分析》文章体例及注释规范](https://ip.sass.org.cn/wztl/list.htm) |
| [《哲学研究》投稿稿](philosophical-research-cn-submission) | Zotero 中文样式 | [《哲学研究》编辑部投稿须知](https://zxyj.cbpt.cnki.net/portal/journal/portal/client/news/zxyj_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [哲学动态 投稿论文](philosophical-trends-cn-submission) | Zotero 中文样式 | [《哲学动态》现行投稿须知（2022年起新体例）](https://zxdt.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《物理教师》投稿稿](physics-teacher-suda-cn-submission) | `gb-t-7714-2015-numeric` | [苏州大学《物理教师》编辑部投稿指南](https://physicsteacher.suda.edu.cn/CN/column/column3.shtml) |
| [《物理教学》投稿稿](physics-teaching-cn-submission) | `gb-t-7714-2015-numeric` | [《物理教学》编辑部投稿须知、2021-03-28投稿文章模板及2026年1月规范重申](https://wljx.ecnu.edu.cn/Data/List/tgxq) |
| [平顶山学院信息工程学院课程论文（设计）](pdsu-information-engineering-course-paper) | `gb-t-7714-2015-numeric` | [平顶山学院信息工程学院课程论文（设计）撰写基本规范（含封面）](https://xgy.pdsu.edu.cn/info/1096/2600.htm) |
| [北京大学工学院0033课程报告（专用封面）](pku-engineering-0033-course-report) | `gb-t-7714-2015-numeric` | [北京大学工学院课程报告专用封面（0033课程）](https://www.coe.pku.edu.cn/undergraduates/changyong_tutor/10817.html) |
| [植物保护投稿](plant-protection-cn-submission) | Zotero 中文样式 | [《植物保护》投稿格式规范（2023-09-25，现行2026-09-28官网下载）及2025-12征稿简约与官方论文模板](https://zwbh.ijournals.cn/zwbh/site/menus/20260907135631001) |
| [《植物科学学报》投稿稿](plant-science-journal-cn-submission) | Zotero 中文样式 | [《植物科学学报》投稿模板（2014版，官网2022年11月17日提供）](https://plantscience.cn/fileZWKXXB/common/img/424bfd99-8b6d-4d1d-8347-eeabd26b5101.pdf) |
| [塑料科技投稿稿](plastics-science-and-technology-cn-submission) | Zotero 中文样式 | [《塑料科技》2026年正式刊载稿约（GB/T 7714—2015）](https://slkj.publish.founderss.cn) |
| [《塑料》投稿稿](plastics-cn-submission) | `gb-t-7714-2015-numeric` | [《塑料》官方投稿指南（现行栏目）](https://www.plasticsci.com.cn/CN/column/item75.shtml) |
| [《高原气象》投稿稿](plateau-meteorology-cn-submission) | Zotero 中文样式 | [《高原气象》征稿简则（2025年第3期官方电子刊；2022稿件模板现行下载）](https://ebook.xml-journal.net/gyqx/2025/03/files/basic-html/page275.html) |
| [电镀与精饰投稿稿](plating-and-finishing-cn-submission) | `chinese-gb7714-2005-numeric` | [《电镀与精饰》官方投稿须知及2026年刊目](https://dyji.cbpt.cnki.net/EditorE2N/PromptPageInfo.aspx?c=1&t=v) |
| [PLOS ONE 单栏投稿稿](plos-one-manuscript) | `plos` | [PLOS ONE official initial submission guidance and v3.8 authoring kit](https://journals.plos.org/plosone/s/latex) |
| [《美国国家科学院院刊》研究论文投稿稿](pnas-research-report-submission) | `pnas` | [PNAS official research report submission template](https://www.overleaf.com/latex/templates/template-for-preparing-your-research-report-submission-to-pnas-using-overleaf-2023/whbdryzwztnd) |
| [《高分子材料科学与工程》投稿稿](polymer-materials-science-and-engineering-cn-submission) | Zotero 中文样式 | [《高分子材料科学与工程》官方论文模板2026及投稿须知](https://pmse.scu.edu.cn/gfzclkxygc/site/menu/20130416084529001) |
| [香港理工大学电子及资讯工程理学硕士论文](polyu-eie-msc-dissertation) | `apa` | [PolyU MSc EIE 2026–27 Programme Requirement Document: Appendix II §4](https://www.polyu.edu.hk/eee/-/media/department/eee/content/study/programme-documents/msc/msc_eie_46011_prd_2026-27.pdf?hash=948085D5516891997DCCDEE5BD61616D&rev=941d21951f5f4485b6afa5376e1c45f2#page=133) |
| [《人口与经济》投稿稿](population-and-economics-cn-submission) | `gb-t-7714-2015-numeric` | [《人口与经济》编辑部：投稿须知](https://rkyjj.cueb.edu.cn/tgzn/tgjz/index.htm) |
| [人口与发展投稿](population-and-development-cn-submission) | Zotero 中文样式 | [《人口与发展》官网投稿须知（2024示例、2026年第1—3期）](https://www.oaj.pku.edu.cn/Journalx_rkyfz/basicinfo/viewHtmlFile.action?id=23) |
| [人口学刊 投稿论文](population-journal-cn-submission) | `gb-t-7714-2015-numeric` | [《人口学刊》官网投稿须知、2026年第3期征订/征稿启事及2026年第2期原刊首页](https://rkxk.cbpt.cnki.net/EditorH3N/PromptPageInfo.aspx?c=1&t=v) |
| [《人口研究》投稿稿](population-research-cn-submission) | Zotero 中文样式 | [《人口研究》投稿须知（2027）](https://rkyj.ruc.edu.cn/CN/item/downloadFile.jsp?filedisplay=20261211092020.pdf) |
| [Porta Linguarum 英文投稿稿](porta-linguarum-en-submission) | `apa` | [Universidad de Granada Porta Linguarum official submission guidelines](https://www.ugr.es/~portalin/documentos%20inicio/PAPER%20SUBMISSION%20GUIDELINES_OJS_v9.htm) |
| [波特兰州立大学硕博学位论文](portland-state-graduate-thesis) | `apa` | [Portland State University ETD Formatting and Format Review Handbook, March 2026](https://www.pdx.edu/gradschool/sites/gradschool.web.wdt.pdx.edu/files/2026-03/ETD_Formatting_Requirements_and_Format_Review_Handbook_March_2026.pdf) |
| [博士后创新人才支持计划A档研究计划](postdoc-innovation-a-research-plan) | `gb-t-7714-2025-numeric` | [2026年度博士后创新人才支持计划（国家资助A档）申报指南，附件申请书第三部分，第15–16页](https://rst.xinjiang.gov.cn/xjrst/c112487/202603/b1798426cee64f4083567b1c1eb9b3a0/files/%E9%99%84%E4%BB%B61%EF%BC%9A2026%E5%B9%B4%E5%BA%A6%E5%8D%9A%E5%A3%AB%E5%90%8E%E5%88%9B%E6%96%B0%E4%BA%BA%E6%89%8D%E6%94%AF%E6%8C%81%E8%AE%A1%E5%88%92%EF%BC%88%E5%9B%BD%E5%AE%B6%E8%B5%84%E5%8A%A9%E5%8D%9A%E5%A3%AB%E5%90%8E%E7%A0%94%E7%A9%B6%E4%BA%BA%E5%91%98%E8%AE%A1%E5%88%92A%E6%A1%A3%EF%BC%89%E7%94%B3%E6%8A%A5%E6%8C%87%E5%8D%97.pdf#page=15) |
| [马铃薯主粮化战略研究中心课题论证活页](sichuan-potato-staple-strategy-research-anonymous-rationale-2026) | `gb-t-7714-2015-numeric` | [2026年度马铃薯主粮化战略研究中心申报通知·附件3](https://www.xcc.edu.cn/mlsyjzx/423256/847588/index.html) |
| [《电力电子技术》投稿稿](power-electronics-journal-cn-submission) | `gb-t-7714-2025-numeric` | [《电力电子技术》编辑部投稿模板（Word、PDF）](https://dldz.cbpt.cnki.net/portal/journal/portal/client/news/34baf9f851967235d895d52a13e707aa) |
| [《电网技术》中文投稿稿](power-system-technology-cn-submission) | `gb-t-7714-2015-numeric` | [中国电机工程学会：期刊官网入口](https://www.csee.org.cn/portal/xhnbtzgg/20260417/37473.html) |
| [工程管理科技前沿投稿稿](practice-of-science-and-technology-of-engineering-management-cn-submission) | Zotero 中文样式 | [《工程管理科技前沿》2026年官方期刊及双向匿名审稿说明](https://news.xupt.edu.cn/info/1004/28447.htm) |
| [Prague Economic Papers 投稿稿](prague-economic-papers-en-submission) | `apa-6th-edition` | [Prague Economic Papers – Formal Requirements](https://pep.vse.cz/pro-autory/aut-990000-1000_Formalni-pozadavky.php) |
| [《草业科学》投稿稿](pratacultural-science-cn-submission) | Zotero 中文样式 | [《草业科学》官方论文撰写要求](https://www.integrativebiology.ac.cn/cykx/CN/column/column373.shtml) |
| [《贵金属》中文投稿稿](precious-metals-cn-submission) | Zotero 中文样式 | [《贵金属》编辑部投稿模板](https://gjsz.cbpt.cnki.net/portal) |
| [《新闻界》投稿稿](press-circles-cn-submission) | `gb-t-7714-2015-numeric` | [《新闻界》编辑部论文模板：参考文献、摘要与注释](https://news.cbpt.cnki.net/EditorH3N/PromptPageInfo.aspx?c=3&t=v) |
| [《价格理论与实践》投稿稿](price-theory-and-practice-cn-submission) | `gb-t-7714-2015-numeric` | [价格理论与实践编辑部：投稿须知](https://jgls.cbpt.cnki.net/EditorDN/PromptPageInfo.aspx?c=1&t=v) |
| [普林斯顿大学能源与环境创新研究基金申请书](princeton-andlinger-innovative-energy-environment-grant-proposal) | `apa` | [Princeton Andlinger 2026 fall 2027 funding call](https://acee.princeton.edu/research/grants-for-innovative-research/call-for-proposals/) |
| [普林斯顿大学工程与应用科学学院创新及种子基金申请书](princeton-seas-innovation-seed-grant-proposal) | `apa` | [Princeton SEAS 2026 current Innovation and Seed grant guidelines](https://engineering.princeton.edu/resources/funding/innovation-grants) |
| [印刷与数字媒体技术研究投稿论文](printing-and-digital-media-technology-study-cn-submission) | Zotero 中文样式 | [《印刷与数字媒体技术研究》2026年征稿启事](https://publishmedia.cbpt.cnki.net/portal/minio/webs/szys/media/web/2026/04/20/%E5%BE%81%E7%A8%BF%E5%90%AF%E4%BA%8B.pdf) |
| [《探索》投稿稿](probe-cn-submission) | Zotero 中文样式 | [《探索》官方格式规范要求及2026年第1期](https://www.cqdx.gov.cn/stacteresource/30056/REPRINT/SIMPLE/DOCUMENT/2025/9/5/3abf51e7bfd34504b389efa4e15ee591.pdf#page=195) |
| [《Proceedings of the American Mathematical Society》投稿稿](ams-proceedings-mathematics-submission) | `elsevier-with-titles-alphabetical` | [American Mathematical Society official PROC author template](https://www.overleaf.com/latex/templates/latex-template-for-the-proceedings-of-the-american-mathematical-society-proc/cgzwtjhcqtwf) |
| [《中国电机工程学报》投稿稿](proceedings-csee-cn-submission) | Zotero 中文样式 | [《中国电机工程学报》编辑部正式论文版式与投稿说明](https://epjournal.csee.org.cn/zh/news/526892/) |
| [《电力系统及其自动化学报》投稿稿](proceedings-csu-epsa-cn-submission) | `gb-t-7714-2015-numeric` | [《电力系统及其自动化学报》官网下载中心论文模板、参考文献规范与2026-06-22投稿须知](https://dlzd.cbpt.cnki.net/portal/journal/portal/client/download/dlzd_eaf499e4-5e56-4b65-bf00-a5305c9c5eaf) |
| [法国—香港PROCORE联合研究项目建议书](rgc-procore-france-hong-kong-travel-project-proposal) | `elsevier-harvard` | [RGC PROCORE 2026/27 call circular and travel grant form, Appendix 1](https://www.ugc.edu.hk/eng/rgc/funding_opport/fr_hk_jrs/call_letter.html) |
| [Production Engineering Archives](production-engineering-archives-en-submission) | `apa` | [Production Engineering Archives current author manuscript template](https://pea-journal.eu/documents.html) |
| [《天文学进展》投稿稿](progress-in-astronomy-cn-submission) | `gb-t-7714-2015-numeric` | [中国科学院上海天文台《天文学进展》投稿模板](https://shao.cas.cn/twxjz/tgmb/) |
| [《心理发展与教育》投稿稿](psychological-development-and-education-cn-submission) | Zotero 中文样式 | [《心理发展与教育》官方投稿须知](https://devpsy.bnu.edu.cn/CN/column/column3.shtml) |
| [心理学探新](psychological-exploration-cn-submission) | Zotero 中文样式 | [《心理学探新》编辑部投稿指南](https://psytxjx.jxnu.edu.cn/Corp/40.aspx) |
| [Psychometrika 研究稿](psychometrika-research-submission) | `apa` | [Cambridge University Press Psychometrika Word cover and anonymised manuscript templates](https://www.cambridge.org/core/journals/psychometrika/information/author-instructions/preparing-your-materials) |
| [《出版发行研究》投稿稿](publishing-and-distribution-research-cn-submission) | `gb-t-7714-2015-numeric` | [《出版发行研究》编辑部：投稿须知](https://cbfx.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《出版科学》投稿稿](publishing-journal-cn-submission) | Zotero 中文样式 | [武汉大学《出版科学》稿件格式规范](https://cbkx.whu.edu.cn/jwk3/cbkx/CN/column/item4.shtml) |
| [PVLDB / VLDB 双栏投稿稿](pvldb-v20-submission) | `association-for-computing-machinery` | [VLDB 2027 / PVLDB Vol. 20 official formatting guidelines and manuscript template](https://www.vldb.org/2027/formatting-guidelines.html) |
| [齐鲁工业大学艺术学院实验报告](qlu-art-undergraduate-laboratory-report) | `gb-t-7714-2015-numeric` | [齐鲁工业大学艺术学院发布的实验报告模板](https://ysxy.qlu.edu.cn/2025/0627/c1646a259003/page.htm) |
| [齐鲁工业大学普通类本科毕业论文（设计）](qlu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [齐鲁工业大学2026版毕业论文模板附件A（普通类）](https://ysxy.qlu.edu.cn/2026/0305/c1646a272679/page.htm) |
| [青岛科技大学环境与安全工程学院假期专业自主实习报告](qust-environment-holiday-internship-report) | `gb-t-7714-2015-numeric` | [学院现行下载中心的假期专业自主实习报告Word](https://ha.qust.edu.cn/info/1034/2757.htm) |
| [青岛科技大学本科毕业设计（论文）开题报告](qust-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [2027届教务处通知附件1，青科大字〔2026〕165号表2](https://jw.qust.edu.cn/info/1069/10262.htm) |
| [青岛大学普通本科毕业论文（设计）](qdu-regular-undergraduate) | Zotero 中文样式 | [青岛大学本科毕业论文（设计）基本规范要求](https://qdzgxy.qdu.edu.cn/info/1237/1667.htm) |
| [青海大学中文硕博学位论文](qhu-graduate-thesis) | Zotero 中文样式 | [青大研院字〔2019〕14号 青海大学研究生学位论文写作规范及封面声明样式](https://mks.qhu.edu.cn/xzzq/9b89e885462a4bc996867351141b0034.htm) |
| [青海大学普通本科毕业论文（设计）](qhu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [青海大学本科生毕业论文（设计）指导手册](https://jwc1.qhu.edu.cn/docs/2025-09/0d469f37bb724173aedd5af52d5513cf.pdf) |
| [齐齐哈尔医学院医学技术学院本科毕业论文（设计）开题报告](qmu-meditech-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知所附正式 Word 格式](https://meditech.qmu.edu.cn/2026/1211/c1461a212985/page.htm) |
| [泉州海洋职业学院岗位实习报告](qzoi-work-placement-report) | `china-national-standard-gb-t-7714-2015-numeric` | [泉州海洋职业学院实习实施手册：岗位实习报告](https://www.qzoi.edu.cn/__local/5/26/3C/A6E18CEEB2FDDDE6DCF5758FE22_EEB5235E_165719.pdf) |
| [国际政治科学投稿论文](quarterly-journal-of-international-politics-cn-submission) | Zotero 中文样式 | [《国际政治科学》清华大学研究院投稿要求及注释体例](https://www.tuiir.tsinghua.edu.cn/jgsz/_gjzzkx_bjb.htm) |
| [女王大学硕博学位论文](queens-university-graduate-thesis) | `apa` | [Queen’s University Graduate Thesis and Dissertation format guidelines](https://www.queensu.ca/grad-postdoc/grad-studies/completion/thesis-formatting) |
| [放射学实践投稿论文](radiologic-practice-cn-submission) | Zotero 中文样式 | [《放射学实践》编辑部投稿须知（官网现行页面；2026年第12期论文对照）](https://fsxsj.tjh.com.cn/ch/view_wei_xin_menu.aspx?flag=1&menu_id=for_authors) |
| [拉赫巴尔牙科学院研究计划书正文](rahbar-college-dentistry-research-proposal) | `vancouver` | [Rahbar College of Dentistry research proposal template, current December 2025 version](https://rcod.com.pk/wp-content/uploads/2025/12/Research-Proposal-Template-2025.pdf) |
| [《铁道建筑》投稿稿](railway-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《铁道建筑》期刊官网 2026-04-08 论文模板](https://tdjz.cbpt.cnki.net/portal) |
| [《铁道机车车辆》投稿稿](railway-locomotive-and-car-cn-submission) | `gb-t-7714-2025-numeric` | [《铁道机车车辆》编辑部现行投稿模板](https://tdjc.cbpt.cnki.net/portal/journal/portal/client/download/TDJC_a6ca31d7-fa4f-4f3d-a30c-bfb23189f0ea) |
| [《铁道标准设计》中文投稿稿](railway-standard-design-cn-submission) | `gb-t-7714-2015-numeric` | [《铁道标准设计》编辑部2026年论文模板](https://tdbs.cbpt.cnki.net/EditorC3N/PromptPageInfo.aspx?c=3&t=v) |
| [RERI 房地产研究基金申请书](reri-research-proposal-2027) | `apa` | [RERI 2027 Request for Research Proposals — Research Proposal Requirements](https://my.reviewr.com/s2/site/RERI_RFP) |
| [《ReCALL》投稿稿](recall-cambridge-en-submission) | `apa` | [ReCALL — Preparing your materials](https://www.cambridge.org/core/journals/recall/information/author-instructions/preparing-your-materials) |
| [眼科新进展投稿论文](recent-advances-in-ophthalmology-cn-submission) | Zotero 中文样式 | [编辑部现行投稿须知、For Authors与2026年第8期正式样刊](https://www.ykxjz.com/#/FixedBody?ItemId=30) |
| [改革／重庆社会科学 投稿论文](reform-chongqing-social-sciences-cn-submission) | `gb-t-7714-2025-numeric` | [《改革》杂志社2026年1月1日统一投稿体例](https://www.reform.net.cn/web/article/1538862773490913280/web/content_1538862773490913280.html) |
| [Reinforcement Learning Journal 论文](reinforcement-learning-journal-submission) | `association-for-computational-linguistics` | [Reinforcement Learning Journal author instructions and style files](https://rlj.org/authors-guide) |
| [宗教学研究 投稿论文](religious-studies-cn-submission) | Zotero 中文样式 | [《宗教学研究》2024年11月投稿稿约及现行稿件格式要求](https://daoism.scu.edu.cn/info/1036/1038.htm) |
| [中国人民大学本科毕业论文（设计）](ruc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国人民大学图书馆本科毕业论文官方模板](https://lib.ruc.edu.cn/docs/2026-06/d39e8e6dbd9f485d93a1e193344f78fa.docx) |
| [Research and Education 英文投稿稿件](research-and-education-en-submission) | `apa` | [Current Instructions for Authors, September 2026](https://researchandeducation.ro/instructions-for-authors) |
| [Research and Practice in Technology Enhanced Learning 投稿稿](rptel-en-submission) | `apa` | [RPTEL manuscript preparation and 2026 submission templates](https://rptel.apsce.net/index.php/rptel/preparation) |
| [古汉语研究](ancient-chinese-language-studies-cn-submission) | `chicago-author-date` | [湖南师范大学《古汉语研究》稿约](https://sdwxy.hunnu.edu.cn/info/1020/1149.htm) |
| [《教育发展研究》投稿稿](research-in-educational-development-cn-submission) | Zotero 中文样式 | [上海市教育科学研究院《教育发展研究》投稿格式（2020-06-17）](https://www.cnsaes.org.cn/news?id=13573&orgId=33) |
| [高等工程教育研究投稿](research-in-higher-education-of-engineering-cn-submission) | Zotero 中文样式 | [华中科技大学2025-04-01投稿须知及2026年第2期发表样刊](https://jky.hust.edu.cn/info/1116/4174.htm) |
| [《农业现代化研究》中文论文投稿稿](research-of-agricultural-modernization-cn-submission) | Zotero 中文样式 | [《农业现代化研究》编辑部下载中心：农业现代化研究投稿模板、投稿须知](https://nyxdhyj.isa.ac.cn/download-center) |
| [环境科学研究投稿论文](research-of-environmental-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [《环境科学研究》投稿格式及要求（2021年版，2026-08-19官网发布）](https://sthjqkjq.cesp.com.cn/cn/hjkxyj/newsInfo/27091/0) |
| [《经济与管理研究》中文投稿稿](research-on-economics-and-management-cn-submission) | `gb-t-7714-2025-author-date` | [《经济与管理研究》编辑部2026年12月论文排版体例](https://rem.cueb.edu.cn/docs/2026-12/e138eb3af6f44ff3adf1afe6e4f8be67.doc) |
| [《财经问题研究》中文投稿稿](research-on-financial-and-economic-issues-cn-submission) | `gb-t-7714-2015-numeric` | [《财经问题研究》编辑部投稿模板](https://zzs.dufe.edu.cn/content_48878.html) |
| [中国经济史研究投稿论文](researches-in-chinese-economic-history-cn-submission) | Zotero 中文样式 | [《中国经济史研究》文稿体例及注释格式规定（2019年起，现行）](https://zgjjsyj.ajcass.com/Journal/769) |
| [图书馆学研究](researches-in-library-science-cn-submission) | `gb-t-7714-2015-numeric` | [吉林省图书馆《图书馆学研究》投稿须知](https://www.jilinlib.cn/tsgxyj/tgxz/) |
| [《地球与行星物理论评》英文投稿稿](reviews-of-geophysics-and-planetary-physics-en-submission) | `elsevier-harvard` | [Reviews of Geophysics and Planetary Physics | Author guidelines and manuscript template](https://journal.hep.com.cn/rgpp/EN/guidelines) |
| [莱斯大学博士／硕士学位论文](rice-dissertation-thesis) | `chicago-author-date` | [Rice University Thesis Format Guidelines (Updated August 2026)](https://graduate.rice.edu/academics/candidacy-defense-thesis-submission/thesisformat) |
| [Richtmann 期刊英文投稿稿](richtmann-journals-en-research-submission) | `apa` | [Richtmann Journal of Educational and Social Research Submission Guidelines](https://www.richtmann.org/journal/index.php/jesr/about/submissions) |
| [《机器人》具名投稿与双盲稿](robot-journal-submission) | Zotero 中文样式 | [中国科学院沈阳自动化所《机器人》投稿指南和官方 Word / LaTeX 下载](https://robot.sia.cn/xiazaizhongxin) |
| [RSS 2027 会议论文](rss-2027-submission) | `springer-lecture-notes-in-computer-science-alphabetical` | [Robotics: Science and Systems 2027 official paper format and author template](https://roboticsconference.org/information/cfp/) |
| [《岩土力学》投稿稿](rock-and-soil-mechanics-cn-submission) | Zotero 中文样式 | [《岩土力学》官网投稿指南、现行Word模板（2018-11-27）及2026年第1期原刊](https://ytlx.whrsm.ac.cn/CN/column/column3.shtml) |
| [英国皇家化学会期刊研究论文投稿稿](rsc-article-submission) | `royal-society-of-chemistry` | [Royal Society of Chemistry Article templates](https://www.rsc.org/publishing/publish-with-us/publish-a-journal-article/article-templates) |
| [《农村经济》投稿稿](rural-economy-cn-submission) | Zotero 中文样式 | [《农村经济》2026年第5期原刊及2025年第1期刊内投稿须知](https://oss.aisixiang.com/download/d98865819e30e70b7eb3153607ba0ba9.pdf) |
| [罗格斯大学国际合作科研基金申请正文](rutgers-international-collaborative-research-proposal) | `apa` | [Rutgers Global Grants 2027 — International Collaborative Research Application Instructions](https://global.rutgers.edu/global-grants) |
| [罗格斯大学研究生院硕博学位论文](rutgers-sgs-graduate-thesis) | `apa` | [Rutgers School of Graduate Studies Electronic Thesis and Dissertation Style Guide](https://grad.rutgers.edu/academics/graduation/electronic-thesis-and-dissertation-style-guide) |
| [《安全与环境工程》投稿稿](safety-and-environmental-engineering-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《安全与环境工程》编辑部投稿指南与论文模板](https://ktaq.cbpt.cnki.net/portal) |
| [Sage A4 双栏投稿（Harvard）](sage-a4-harvard-submission) | `sage-harvard` | [Sage Author Gateway and official Sage class guide](https://www.sagepub.com/journals/information-for-authors/preparing-your-manuscript) |
| [旧金山州立大学硕士论文与教育博士论文](san-francisco-state-graduate-thesis) | `apa` | [San Francisco State University Graduate Studies: Thesis and Dissertation Guidelines and Word Templates](https://www.sfsu.edu/departments/graduate-studies/graduate-studies-current-students/graduate-studies-thesis-dissertation-guidelines) |
| [沈阳航空航天大学材料科学与工程学院本科中期进展报告](sau-materials-undergraduate-midterm-report) | `gb-t-7714-2015-numeric` | [材料科学与工程学院本科教学管理文件汇编·毕设论文中期进展报告格式](https://clxy.sau.edu.cn/info/1062/1205.htm) |
| [华南农业大学公共管理学院实验报告](scau-public-administration-lab-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://ggglxy.scau.edu.cn/2024/0307/c11882a367777/page.htm) |
| [《科技进步与对策》中文投稿稿](science-technology-progress-and-policy-cn-submission) | `gb-t-7714-2015-numeric` | [《科技进步与对策》编辑部格式规范](https://www.kjjb.org/CN/column/column8.shtml) |
| [《Science Advances》研究论文初投稿](science-advances-research-article-initial) | `science` | [Science Advances initial manuscript and supplement instructions](https://www.science.org/content/page/science-advances-information-authors) |
| [《科学与社会》投稿稿](science-and-society-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《科学与社会》编辑部当前稿件格式模板](https://kxsy.cbpt.cnki.net/portal/journal/portal/client/download/kxsy_1c8301ae-e7e3-4213-af6d-7401fedd8bf0) |
| [《食品工业科技》中文投稿稿](science-and-technology-of-food-industry-cn-submission) | Zotero 中文样式 | [《食品工业科技》编辑部投稿写作模板](https://www.spgykj.com/supplement/preview/a2c39452-a4d8-4f78-b329-28f9aa7d1c05) |
| [科学教育协同创新专项课题申报书正文](cutech-science-education-innovation-narrative) | `gb-t-7714-2015-numeric` | [教育部高等学校科学研究发展中心2026专项通知和附件2](https://www.cutech.edu.cn/detail/64-680) |
| [科学学与科学技术管理投稿](science-of-science-and-management-of-st-cn-submission) | Zotero 中文样式 | [《科学学与科学技术管理》2025年第6期稿约、2025-12-19网络首发定稿及2025年第12期原刊](https://cohd.cau.edu.cn/module/download/downfile.jsp?classid=0&filename=9cbc35d22f1840c8b4b8bf207612e7ed.pdf) |
| [《Science》研究论文投稿稿](science-research-article-submission) | `science` | [AAAS Science-family LaTeX manuscript template](https://www.overleaf.com/latex/templates/latex-template-for-science-family-journals/kjytmmfyxthd) |
| [科技与出版投稿论文](science-technology-and-publication-cn-submission) | `china-national-standard-gb-t-7714-2015-numeric` | [《科技与出版》投稿指南（现行官网转载）](https://eshukan.com/sci/scidisplayj.aspx?jid=9009&jtype=0) |
| [ScienceAsia 投稿稿](scienceasia-en-submission) | `elsevier-with-titles` | [ScienceAsia — Instructions for Authors](https://scienceasia.org/instruction_authors.php) |
| [《中国农业科学》普通中文研究论文来稿](scientia-agricultura-sinica-cn-submission) | Zotero 中文样式 | [《中国农业科学》编辑部征稿简则](https://www.chinaagrisci.com/CN/column/column5.shtml) |
| [《地理科学》中文投稿稿](scientia-geographica-sinica-cn-submission) | Zotero 中文样式 | [《地理科学》编辑部投稿指南、修改规范与论文模板](https://www.geog.com.cn/CN/column/column116.shtml) |
| [《林业科学》中文研究论文投稿稿](scientia-silvae-sinicae-cn-research-submission) | Zotero 中文样式 | [编辑部投稿须知与2025投稿参考样式](https://www.linyekexue.net/CN/column/column11.shtml) |
| [《中国科学：信息科学》中文投稿](scientia-sinica-informationis-cn-submission) | Zotero 中文样式 | [《中国科学：信息科学》中文版投稿模板与指南](https://scis.scichina.com/) |
| [《中国科学：数学》投稿稿](scientia-sinica-mathematica-cn-research-submission) | `association-for-computing-machinery` | [《中国科学：数学》官方中文LaTeX投稿模板](https://www.scicloudcenter.com/SSM/fileNotLogin/download) |
| [中国科学：物理学 力学 天文学初投稿](scientia-sinica-physics-cn-initial) | Zotero 中文样式 | [《中国科学：物理学 力学 天文学》中文初投稿须知及模板](https://www.scicloudcenter.com/SSPMA/fileNotLogin/download) |
| [《中国科学：技术科学》中文投稿](scientia-sinica-technologica-cn-submission) | Zotero 中文样式 | [《中国科学：技术科学》编辑部论文模板](https://www.scicloudcenter.com/SST/fileNotLogin/download) |
| [《中国科学：生命科学》中文研究论文投稿](scientia-sinica-vitae-cn-submission) | Zotero 中文样式 | [《中国科学：生命科学》中文官方稿件准备与投稿须知](https://www.scicloudcenter.com/SSV/fileNotLogin/instructions) |
| [《科学管理研究》投稿稿](scientific-management-research-cn-submission) | Zotero 中文样式 | [《科学管理研究》现行期刊门户及2026年第5期](https://kxgy.cbpt.cnki.net/portal) |
| [Scientific Review Engineering and Environmental Sciences 投稿论文](scientific-review-engineering-environmental-sciences-en-submission) | `apa` | [Official submission template and APA 7 author guidelines](https://srees.sggw.edu.pl/templates/) |
| [华南理工大学设计学院本科毕业设计说明书](scut-undergraduate-design-2026) | Zotero 中文样式 | [华南理工大学设计学院2026届创作规范、撰写规范及格式范例](https://www2.scut.edu.cn/design/2025/1125/c38633a611298/page.htm) |
| [华南理工大学海洋科学与工程学院研究生课程论文](scut-marine-graduate-course-paper) | `gb-t-7714-2015-numeric` | [华南理工大学海洋科学与工程学院研究生培养及学位管理：研究生课程论文模板](https://www2.scut.edu.cn/marine/xzzq/list.psp) |
| [华南理工大学本科《形势与政策》课程论文](scut-situation-policy-course-paper) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原Word模板](https://www2.scut.edu.cn/politics/2026/0928/c14258a636593/page.htm) |
| [山东工商学院会计学院本科实习报告](sdtbu-accounting-internship-report) | `gb-t-7714-2015-numeric` | [山东工商学院会计学院毕业或专业实习报告封面及内容与格式要求](https://kj.sdtbu.edu.cn/info/1331/3832.htm) |
| [山东科技大学工学硕士学位论文](sdust-engineering-masters-thesis) | `gb-t-7714-2015-numeric` | [山东科技大学研究生学位论文撰写规定](https://yjsy.sdust.edu.cn/info/1128/2717.htm) |
| [《证券市场导报》投稿稿](securities-market-herald-cn-submission) | Zotero 中文样式 | [《证券市场导报》现行官网投稿须知与官方稿件模板，2026年5月刊样](https://zqscdb.szse.cn/submission-guidelines) |
| [《求是学刊》投稿稿](seeking-truth-journal-cn-submission) | Zotero 中文样式 | [黑龙江大学《求是学刊》编辑部：投稿须知](https://qsxk.hlju.edu.cn/info/2018/1163.htm) |
| [《地震地质》投稿稿](seismology-and-geology-cn-submission) | Zotero 中文样式 | [《地震地质》官网论文模板](https://www.dzdz.ac.cn/fileup/0253-4967/ITEM/20220623161734.pdf) |
| [首尔大学硕博士学位论文](snu-graduate-thesis) | `apa` | [Seoul National University Library: Official Thesis Format and Submission](https://lib.snu.ac.kr/using/thesis/submission/s-guide/) |
| [美国环境、人口与保护心理学会科研资助匿名提案](sepcp-research-grant-in-aid-proposal) | `apa` | [SEPCP Research Grant-in-Aid, 2027 — How to Apply](https://www.sepcp.org/research-grant) |
| [东南大学机械工程学院暑期社会实践调研报告](seu-me-summer-social-practice-survey-report-2026) | `gb-t-7714-2025-numeric` | [东南大学机械工程学院2025—2026学年暑期社会实践答辩通知：实践报告](https://me.seu.edu.cn/2026/0910/c1359a582755/pagem.htm) |
| [陕西师范大学学术硕士学位论文](snnu-academic-masters-thesis) | `gb-t-7714-2015-numeric` | [陕西师范大学博士、硕士学位论文规范（2023年修订）](https://newyjs.snnu.edu.cn/info/1030/6410.htm) |
| [陕西师范大学历史文化学院本科毕业论文（设计）](snnu-history-undergraduate-thesis) | Zotero 中文样式 | [历史文化学院本科毕业论文（设计）写作规范及引文规定](https://his.snnu.edu.cn/info/1052/325701.htm) |
| [陕西省哲学社会科学研究专项论证活页](shaanxi-social-science-special-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [陕西省社科联2027年度研究专项一般项目、青年项目通知附件3（沿用2026版）](https://fld.nwafu.edu.cn/kygz/kydt/862500eb77e049038a465184f78a8cfa.htm) |
| [陕西省博士后科研资助项目科研正文](shaanxi-postdoctoral-research-funding-narrative) | `gb-t-7714-2015-numeric` | [陕西省2026年博士后科研资助项目通知附件1](https://jgrsrc.xidian.edu.cn/info/1067/18178.htm) |
| [陕西省社会科学基金项目课题论证活页正文](shaanxi-social-science-fund-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [2026年陕西省社科基金项目申报附件3、6（长安大学转发）](https://webplus.chd.edu.cn/_s254/2026/0622/c11418a261510/page.psp) |
| [《山东农业科学》投稿稿](shandong-agricultural-sciences-cn-submission) | `gb-t-7714-2025-numeric` | [山东农业科学编辑部：投稿指南](https://agri.cbpt.cnki.net/portal/journal/portal/client/news/AGRI_b7620c1d-2548-49b2-92fc-7d76367918f6) |
| [山东省教育教学研究课题论证活页](shandong-education-teaching-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [山东省教育科学研究院2026年度山东省教育教学研究课题论证活页（济宁医学院现行通知附件4）](https://jsfzzx.jnmc.edu.cn/_upload/article/files/a5/f5/6ece6c534337ac1ee0eb2b0a3b89/c5adc620-8ea7-4453-a719-bf4a91167193.doc) |
| [山东省研究生优质教育教学资源项目结题报告书](shandong-graduate-education-quality-improvement-project-final) | `gb-t-7714-2025-numeric` | [山东体育学院研究生教育学院2026年结题通知附件2](https://yjsxy.sdpei.edu.cn/2026/1209/c18a101456/page.htm) |
| [山东建筑大学研究生学位论文](sdjzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [山东建筑大学研究生处2026版撰写指南与撰写模板](https://www.sdjzu.edu.cn/yjsc/info/1048/3141.htm) |
| [山东省语言文字科研项目申报书](shandong-language-and-writing-research-project-application) | `gb-t-7714-2025-numeric` | [山东体育学院科技处转发本年度山东省语言文字科研项目申报通知附件2](https://kyc.sdpei.edu.cn/2026/1029/c1067a91081/page.htm) |
| [山东医药大学校级教学改革与研究立项项目结题报告书](sdmpu-campus-teaching-reform-project-final) | `gb-t-7714-2025-numeric` | [山东医药大学教务处2026年校级教改结题验收通知附件3](https://jwc.sdmpu.edu.cn/2026/1210/c483a150137/page.htm) |
| [山东师范大学研究生学位论文](sdnu-graduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学研究生学位论文基本格式要求（山东师大研字〔2019〕32号）](https://www.yjs.sdnu.edu.cn/info/1026/3921.htm) |
| [山东师范大学本科生毕业论文](sdnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山东师范大学本科生学位论文基本格式要求及维护版1.1完整样](https://github.com/RuYunW/SDNU-LaTeX-bachelor-2021) |
| [山东第二医科大学校级教育教学改革与研究项目中期检查报告书](sdsmu-education-teaching-reform-interim-report) | `gb-t-7714-2025-numeric` | [山东第二医科大学教学质量监控与评估处2026年度教研课题中期检查通知附件4](https://jpzx.sdsmu.edu.cn/2026/0630/c1701a179054/page.htm) |
| [山东省社会科学规划年度项目课题论证活页](shandong-social-sciences-annual-project-rationale) | `gb-t-7714-2025-numeric` | [山东省哲学社会科学工作办公室2026年申报公告附件3](https://www.sdxc.gov.cn/llwz/skgz/202606/t20260603_17802157.htm) |
| [山东省社会科学规划人文经济学研究专项申请书](shandong-humanistic-economics-research-special-application) | `gb-t-7714-2025-numeric` | [齐鲁工业大学2026年人文经济学研究专项申报通知附件](https://som.qlu.edu.cn/_t636/2026/0313/c4731a274228/page.htm) |
| [山东省统计科研课题申报书](shandong-statistics-research-project-application) | `gb-t-7714-2025-numeric` | [2026年度山东省统计科研课题申报通知附件3](https://kych.sdsmu.edu.cn/2026/0429/c9261a164321/page.htm) |
| [山东工商学院会计学院实验报告](sdtbu-accounting-lab-report) | `gb-t-7714-2015-numeric` | [学院正式报告格式](https://kj.sdtbu.edu.cn/info/1331/3837.htm) |
| [山东省本科教学改革研究项目结题验收报告](shandong-undergraduate-teaching-reform-final) | `gb-t-7714-2025-numeric` | [鲁教高函〔2026〕21号校方公开转发附件5：结题验收报告](https://jxxy.sdut.edu.cn/_t2207/2026/1109/c4356a576222/page.htm) |
| [山东大学高等学历继续教育本科毕业论文](sdu-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [山东大学高等学历继续教育本科毕业论文官方模板与撰写规范](https://www.onlines.sdu.edu.cn/mh/news/info?_enctoken=e6fd5b33fd1ce94d4fb411014972f8f9&id=5112&pid=1&typeid=3) |
| [山东大学高等学历继续教育本科毕业论文开题报告](sdu-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [山东大学高等学历继续教育本科毕业论文开题报告官方模板](https://www.onlines.sdu.edu.cn/mh/news/info?_enctoken=e6fd5b33fd1ce94d4fb411014972f8f9&id=5112&pid=1&typeid=3) |
| [山东大学环境科学与工程学院本科毕业论文（设计）](sdu-environment-undergraduate-thesis) | Zotero 中文样式 | [校方本科毕业论文规范及样式](https://huanke.sdu.edu.cn/info/1024/6133.htm) |
| [山东大学实验报告](sdu-simple-lab-report) | `gb-t-7714-2015-numeric` | [清单指定的山东大学学生维护版式](https://typst.app/universe/package/unofficial-sdu-lab-report/) |
| [山东航空学院航空宇航与机械实验教学中心实验报告册](sdua-mechanical-lab-report) | `gb-t-7714-2015-numeric` | [山东航空学院航空宇航与机械实验教学中心2026年实验报告模板](https://jdgcsy.sdua.edu.cn/2023/0614/c14633a250497/page.htm) |
| [山东科技大学本科电子实验报告](sdust-undergraduate-electronic-lab-report) | `gb-t-7714-2015-numeric` | [山东科技大学《实验室工作文件汇编》实践教学环节课程考核资料（一）](https://aqjxzx.sdust.edu.cn/__local/C/CC/1A/2704456D76FC83891B8C97A1BA5_3B12397A_52F546.pdf#page=25) |
| [山东科技大学文法学院硕士学位论文](sdust-wenfa-master-thesis) | `gb-t-7714-2015-note` | [山东科技大学文法学院硕士学位论文排版打印格式规范](https://wenfa.sdust.edu.cn/info/1087/2934.htm) |
| [山东科技大学普通本科毕业设计（论文）](sdust-regular-undergraduate) | Zotero 中文样式 | [山东科技大学2026届本科毕业设计（论文）工作通知及附件7规范格式](https://jwc.sdust.edu.cn/info/1012/4395.htm) |
| [山东理工大学计算机科学与技术学院本科毕业论文（设计）](sdut-computing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [计算机科学与技术学院毕业设计（论文）撰写规范](https://jsjxy.sdut.edu.cn/2024/0603/c7529a517524/page.htm) |
| [上海市艺术科学规划项目设计论证活页](shanghai-art-science-planning-anonymous-rationale-2026) | `gb-t-7714-2025-numeric` | [上海市文旅局2026年度艺术科学规划公告及附件2](https://whlyj.sh.gov.cn/zxzj/20260922/810c34cb12b04027a49b4fd29445d97e.html) |
| [上海商学院高等学历继续教育本科毕业论文（设计）](sbs-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海商学院高等学历继续教育本科毕业论文（设计）官方模板与撰写规范](https://cj.sbs.edu.cn/tzgg/bd975bb58f8443a2a586dd42bc13a4dc.htm) |
| [上海商学院高等学历继续教育本科毕业论文开题报告](sbs-continuing-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海商学院高等学历继续教育本科毕业论文开题报告官方模板](https://cj.sbs.edu.cn/tzgg/bd975bb58f8443a2a586dd42bc13a4dc.htm) |
| [上海商学院继续教育学院专科调查报告](sbs-continuing-vocational-survey-report) | `gb-t-7714-2015-numeric` | [上海商学院继续教育学院2027届专科调查报告工作包文件01及02](https://cj.sbs.edu.cn/xljy/xljytzgg/a960f2de0fab4c14844d407e129f268c.htm) |
| [上海商学院研究生课程论文](sbs-graduate-course-paper) | `gb-t-7714-2015-numeric` | [上海商学院研究生课程论文官方模板](https://yjs.sbs.edu.cn/xzzx/pygzxz/777434fe80de4980a3558a84c64c61b7.htm) |
| [上海电机学院研究生专业实践总结报告](sdju-professional-practice-report) | `gb-t-7714-2015-numeric` | [学校发布的上海电机学院研究生专业实践总结报告模板](https://yjs.sdju.edu.cn/2022/0909/c525a100163/page.htm) |
| [上海电机学院硕士研究生学位论文开题报告](sdju-masters-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海电机学院硕士研究生学位论文开题报告官方模板](https://yjs.sdju.edu.cn/2022/0909/c525a100165/page.htm) |
| [上海电机学院本科课程设计答辩记录表](sdju-undergraduate-course-design-defense-record) | `gb-t-7714-2015-numeric` | [上海电机学院教务处实践类课程规范 §2.2.3 及附件12（印刷第55页）](https://jwc.sdju.edu.cn/_upload/article/files/50/ea/fed8de844d1f9358fb4f310c63ec/9af791e2-90ae-42fa-b243-96001d182629.pdf#page=61) |
| [上海东海职业技术学院毕业实习报告](esu-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [上海东海职业技术学院毕业实习工作管理办法附件2：毕业实习报告撰写规范](https://xxgk.esu.edu.cn/2025/1028/c6189a78620/page.htm) |
| [上海东海职业技术学院高职毕业实习报告](esu-vocational-graduation-internship-report) | `gb-t-7714-2015-numeric` | [上海东海职业技术学院毕业综合实践教学管理规定（附件3）](https://jwc.esu.edu.cn/2023/0926/c494a75156/page.htm) |
| [上海市教育科学研究项目论证活页](shanghai-education-research-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [上海市教育科学研究项目2027年度申报通知附件2–4](https://www.shupl.edu.cn/_t179/2026/0602/c1337a149611/page.psp) |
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
| [上海交通大学心理学院《学术报告与研讨会》课程报告记录表](sjtu-psychology-graduate-seminar-report) | `gb-t-7714-2015-numeric` | [上海交通大学心理学院2026级《学术报告与研讨会》课程通知附件](https://psychology.sjtu.edu.cn/pyfa/671.html) |
| [上海经济研究投稿](shanghai-journal-of-economics-cn-submission) | Zotero 中文样式 | [《上海经济研究》现行投稿系统论文格式及2025年第9期原刊](https://hsyj.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《上海翻译》投稿稿](shanghai-journal-of-translators-cn-submission) | Zotero 中文样式 | [2026年第4期《上海翻译》用稿体例公开转载、官网2026第1期刊样](https://eshukan.com/sci/scidisplayj.aspx?jid=13391) |
| [新闻记者 投稿论文](shanghai-journalism-review-cn-submission) | Zotero 中文样式 | [《新闻记者》2026年第2期投稿须知及2026年第4、8期原刊](https://eshukan.com/sci/scidisplayj.aspx?jid=8961&jtype=0) |
| [上海立信会计金融学院本科毕业论文开题报告](lixin-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海立信会计金融学院普通本科毕业论文（设计）管理办法·附件2](https://www.lixin.edu.cn/gk/xxgklm/hjjbqk/zchgzzd/2021gzzd/105252.htm) |
| [上海海事大学硕士学位论文](shmtu-masters-thesis) | Zotero 中文样式 | [上海海事大学研究生院学位论文撰写规范、硕士封面及声明](https://gs.shmtu.edu.cn/2024/0606/c8089a235186/page.htm) |
| [上海海事大学经济管理学院本科毕业论文（设计）](shmtu-sem-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海海事大学经济管理学院：本科毕业论文参考样例及撰写规范（附件1、2）](https://sem.shmtu.edu.cn/ug/2024/1112/c10991a240252/page.htm) |
| [上海海事大学经济管理学院本科开题报告](shmtu-sem-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [学校发布的上海海事大学经济管理学院本科开题报告模板](https://sem.shmtu.edu.cn/ug/2024/1112/c10991a240252/page.htm) |
| [上海师范大学硕博学位论文](shnu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学研究生学位论文撰写规范](https://yjsc.shnu.edu.cn/67/21/c17213a747297/page.psp) |
| [上海师范大学文科本科毕业论文](shnu-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海师范大学教务处：本科毕业论文撰写规范及文科模板](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [上海师范大学理工科本科毕业论文（设计）](shnu-science-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海师范大学本科毕业论文（设计）撰写与装订要求及理工科参考样式](https://jwc.shnu.edu.cn/e9/96/c17031a846230/page.htm) |
| [上海市超级博士后激励计划科研项目介绍](shanghai-super-postdoc-research-narrative) | `gb-t-7714-2015-numeric` | [上海市超级博士后激励计划2026申报通知及附件1](https://www.sh-italent.com/Article/202609/202609300001.shtml) |
| [上海高校本科教育教学改革项目申报书](shanghai-higher-education-undergraduate-reform-application) | `gb-t-7714-2025-numeric` | [沪教委高〔2026〕30号通知上海工程技术大学教务处公开附件2](https://www.sues.edu.cn/9b/a9/c271a301993/page.htm) |
| [上海电力大学博士学位论文](shiep-doctoral-thesis) | `gb-t-7714-2015-numeric` | [上海电力大学现行研究生学位论文写作规范](https://xxgk.shiep.edu.cn/_upload/article/files/2e/9b/09e1a2f14f0d9a037f58db3e6a0a/ee54c293-7138-44d8-b2b9-67b939c9afb2.pdf) |
| [上海电力大学创新创业课程建设项目中期检查报告](shiep-innovation-entrepreneurship-course-midterm) | `gb-t-7714-2025-numeric` | [上海电力大学创新创业学院中期检查通知附件1](https://ieetc.shiep.edu.cn/56/1c/c6747a284188/page.htm) |
| [上海电力大学硕士学位论文](shiep-masters-thesis) | `gb-t-7714-2015-numeric` | [上海电力大学现行研究生学位论文写作规范](https://xxgk.shiep.edu.cn/_upload/article/files/2e/9b/09e1a2f14f0d9a037f58db3e6a0a/ee54c293-7138-44d8-b2b9-67b939c9afb2.pdf) |
| [上海工程技术大学本科生毕业设计（论文）答辩成绩评定表](sues-undergraduate-thesis-assessment-sheet) | `gb-t-7714-2015-numeric` | [上海工程技术大学教务处2027届毕业设计（论文）配套材料第9项](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [上海工程技术大学本科毕业设计（论文）](sues-2027-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [上海工程技术大学 2027 届本科毕业设计（论文）工作安排，附件3第18–21项](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [上海工程技术大学本科毕业设计（论文）开题报告](sues-2027-undergraduate-proposal) | `chinese-gb7714-2005-numeric` | [上海工程技术大学 2027 届本科毕业设计（论文）工作安排及附件3](https://jwc.sues.edu.cn/98/9a/c24064a301210/page.htm) |
| [上海财经大学研究生学位论文](sufe-graduate-thesis) | Zotero 中文样式 | [上海财经大学研究生学位论文写作规范](https://gs.sufe.edu.cn/Home/Detail/5559) |
| [上海财经大学数学学院研究生学位论文开题报告](sufe-math-graduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学数学学院毕业论文与开题模板下载：研究生开题报告模板](https://math.sufe.edu.cn/ab/2f/c4135a240431/page.htm) |
| [上海财经大学计算机与人工智能学院硕士学位论文](sufe-scai-master-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海财经大学计算机与人工智能学院学位论文模板](https://scai.sufe.edu.cn/ca/24/c19196a248356/page.htm) |
| [上海财经大学本科毕业论文（设计）](sufe-undergraduate-thesis) | Zotero 中文样式 | [上海财经大学教务处毕业论文规定及材料](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [上海政法学院硕士学位论文](shupl-masters-thesis) | `gb-t-7714-2015-numeric` | [上海政法学院研究生学位论文写作指南](https://www.shupl.edu.cn/yywhxy/2026/1103/c1804a154326/page.htm) |
| [上海政法学院本科毕业论文](shupl-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海政法学院本科毕业论文撰写基本格式与2027届统一封面](https://www.shupl.edu.cn/jwc/2023/0110/c2108a118375/page.htm) |
| [上海中医药大学研究生学位论文](shutcm-graduate-thesis) | `gb-t-7714-2015-numeric` | [上海中医药大学研究生院：研究生学位论文写作指南](https://yjsy.shutcm.edu.cn/2024/0923/c1150a162167/page.htm) |
| [上海大学本科毕业论文（设计）](shu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [上海大学本科生院本科毕业论文（设计）格式模板](https://cj.shu.edu.cn/DataInterface/%E4%B8%8A%E6%B5%B7%E5%A4%A7%E5%AD%A6%E6%9C%AC%E7%A7%91%E6%AF%95%E4%B8%9A%E8%AE%BA%E6%96%87%EF%BC%88%E8%AE%BE%E8%AE%A1%EF%BC%89%E6%92%B0%E5%86%99%E6%A0%BC%E5%BC%8F%E6%A8%A1%E6%9D%BF.pdf) |
| [《上海城市规划》投稿稿](shanghai-urban-planning-review-cn-submission) | Zotero 中文样式 | [《上海城市规划》官方稿件要求与稿件规范](https://www.shplanning.com.cn/index/deliver.html) |
| [上海科学技术职业学院毕业综合实践报告](scst-integrated-practice-report) | `china-national-standard-gb-t-7714-2015-numeric` | [上海科学技术职业学院毕业综合实践报告撰写规范](https://webplus.scst.edu.cn/_s50/47/52/c2113a18258/page.psp) |
| [上海科技大学信息学院本科论文格式审查归档表](shanghaitech-sist-undergraduate-thesis-format-review) | `gb-t-7714-2015-numeric` | [上海科技大学信息学院2027届毕设流程：论文格式审查表（学院归档页）](https://faculty.sist.shanghaitech.edu.cn/office/Academics/Undergraduate/Course/Undergraduate_final_project.htm) |
| [上海科技大学硕士和博士学位论文](shanghaitech-graduate-thesis) | `gb-t-7714-2015-author-date` | [上海科技大学论文撰写要求及封面](https://github.com/lirundong/shtthesis/tree/8b8218740552633825364cc0fb4b2f93871fe6ad) |
| [上海科技大学本科毕业论文（设计）](shanghaitech-undergraduate-thesis) | Zotero 中文样式 | [上海科技大学论文撰写要求及封面](https://faculty.sist.shanghaitech.edu.cn/office/Academics/Undergraduate/Course/Undergraduate_final_project.htm) |
| [汕头大学本科毕业论文（设计）](stu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [汕头大学本科毕业论文（设计）工作管理办法及本科撰写版式](https://jwc.stu.edu.cn/info/1393/3997.htm) |
| [山西档案投稿稿](shanxi-archives-cn-submission) | `gb-t-7714-2015-numeric` | [《山西档案》编辑部2023年12月来稿体例及2024年1月答疑](https://eshukan.com/sci/scidisplayj.aspx?jid=9689&jtype=0) |
| [山西大同大学高等学历继续教育本科毕业论文（设计）](sxdtdx-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山西大同大学高等学历继续教育本科毕业论文（设计）格式要求（2026）](https://jxjy.sxdtdx.edu.cn/news-show-816.html) |
| [山西省人力资源高质量发展重大专项研究课题论证活页](shanxi-human-resources-development-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [山西省社会科学院等2026年度专项通知附件3（大同师范高等专科学校官方转发）](https://www.dtsz.edu.cn/web/articleShow?artId=8130) |
| [山西能源学院学生实习报告](sxie-student-internship-report) | `gb-t-7714-2015-numeric` | [山西能源学院实习工作管理办法·附件10 学生实习报告](https://www.sxie.edu.cn/nyydlgcx/info/1092/1264.htm) |
| [山西职业技术学院工商管理系岗位实习报告](sxzy-business-placement-report) | `gb-t-7714-2015-numeric` | [工商管理系岗位实习下载专区及实习报告格式要求](https://www.sxzy.edu.cn/gsglx/xzzx.htm) |
| [山西省社科联金融高质量发展专项课题论证活页](shanxi-social-science-financial-development-anonymous) | `gb-t-7714-2015-numeric` | [晋社联字〔2026〕66号通知第17页](https://www.dtsz.edu.cn/web/showFile?fileId=657&i=1&imgUrl=jykyc%2Fjkygz_tzgg%2F1795742325606%2F1795742853081.pdf&sn=17957428530294375) |
| [山西大学高等学历继续教育本科论文](sxu-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学高等学历继续教育毕业论文写作要求与模板](https://jxjyxy.sxu.edu.cn/xljy/xljytzgg/9cd6ee0e66644d34b03ff3851e6ccc47.htm) |
| [山西大学研究生学位论文英文版](sxu-english-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及英文版参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [山西大学人文社科类研究生学位论文](sxu-humanities-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及人文社科类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [山西大学普通本科毕业论文（设计）](sxu-regular-undergraduate-thesis) | Zotero 中文样式 | [山西大学本科毕业论文（设计）打印与装订格式（参考）](https://jwc.sxu.edu.cn/sjjx/sxsx/8d559ab053f44007a326526909772f29.htm) |
| [山西大学高等教育自学考试英语专业本科毕业论文](sxu-self-study-english-undergraduate-thesis) | `gb-t-7714-2015-author-date` | [山西大学高等教育自学考试英语专业论文格式要求](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [山西大学高等教育自学考试本科毕业论文](sxu-self-study-undergraduate-thesis) | `gb-t-7714-2015-note` | [山西大学高等教育自学考试毕业论文撰写规范及模板](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [山西大学高等教育自学考试本科毕业论文（设计）开题报告](sxu-self-study-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [山西大学继续教育学院2027上半年通知附件2](https://jxjyxy.sxu.edu.cn/zxks/tzgg1/660b7909438845ce9bdb5ddbfeea2683.htm) |
| [山西大学理工农医类研究生学位论文](sxu-science-graduate-thesis) | `gb-t-7714-2015-numeric` | [山西大学研究生学位论文撰写规范及理工农医类参考模板](https://gs.sxu.edu.cn/xzzq/bgxz/xwgzyb/eafebb24285843dcb9e319ad9b80ebfa.htm) |
| [沈阳航空航天大学材料学院本科开题报告](sau-materials-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [材料科学与工程学院本科教学管理文件汇编：毕设论文开题报告格式及附件2](https://clxy.sau.edu.cn/info/1062/1205.htm) |
| [沈阳科技学院本科毕业设计（论文）工作手册封皮](syist-undergraduate-thesis-workbook) | `gb-t-7714-2015-numeric` | [沈阳科技学院教务处2026届本科生毕业设计（论文）存档通知附1](https://benke.syist.edu.cn/article/details/id/1075.html) |
| [深圳大学本科毕业论文（设计）](szu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [深圳大学教务部本科毕业论文（设计）撰写规范及要求](https://jwb.szu.edu.cn/info/1358/2010.htm) |
| [上海电力大学计算机科学与技术学院本科毕业实习报告](shiep-computing-undergraduate-graduation-internship-report) | `gb-t-7714-2015-numeric` | [上海电力大学计算机科学与技术学院毕业实习报告 Word 原件（两个专业方向）](https://jsjxy.shiep.edu.cn/_t189/9b/78/c3790a236408/page.htm) |
| [上海电力大学优秀毕业设计小论文](shiep-undergraduate-capstone-short-paper) | `gb-t-7714-2015-numeric` | [上海电力大学《优秀毕业设计小论文》学校 Word 样张](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [上海电力大学本科毕业设计（论文）中期检查表](shiep-undergraduate-thesis-midterm-report) | `gb-t-7714-2015-numeric` | [上海电力大学电气工程学院《本科毕业设计（论文）中期检查表》新版 Word 原件](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [上海电力大学本科毕业设计（论文）开题报告](shiep-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海电力大学电气工程学院《本科毕业设计（论文）开题报告》新版 Word 原件](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [上海电力大学本科毕业设计（论文）](shiep-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海电力大学本科生毕业设计（论文）撰写规范、示范文本、正式封面及声明](https://dqxb.shiep.edu.cn/21/f2/c2515a270834/page.htm) |
| [石河子大学研究生学位论文](shzu-graduate-thesis) | Zotero 中文样式 | [石河子大学学位论文格式要求与写作规范](https://yjsh.shzu.edu.cn/2021/0315/c9076a154304/page.htm) |
| [石河子大学药学院全日制专业硕士实践考核表](shzu-pharmacy-masters-practice-assessment) | `gb-t-7714-2015-numeric` | [石河子大学药学院2026年硕士中期及专业实践考核通知附件](https://yaoxy.shzu.edu.cn/2024/0821/c1204a221857/page.htm) |
| [石河子大学本科教育教学改革研究项目立项申报书](shzu-undergraduate-teaching-reform-application) | `gb-t-7714-2025-numeric` | [石河子大学教务处2026年度立项通知附件2](https://jwc.shzu.edu.cn/2026/0904/c12120a235467/page.htm) |
| [石河子大学水利建筑工程学院本科毕业论文（设计）](shzu-water-civil-undergraduate-thesis) | Zotero 中文样式 | [石河子大学本科毕业论文（设计）格式、书写规范](https://sjxy.shzu.edu.cn/2024/0428/c6912a201855/page.htm) |
| [石家庄市哲学社会科学规划课题立项申请书](shijiazhuang-social-science-planning-application) | `gb-t-7714-2025-numeric` | [石家庄学院科研处2026年度申报通知附件2](https://www.sjzc.edu.cn/columns/cbf99fe3-63cd-495c-b0de-9a6d40737f68/202611/30/08722344-9574-471d-8708-c79b84068bdd.html) |
| [石家庄学院教学实习报告](sjzcu-practical-placement-report) | `gb-t-7714-2015-numeric` | [学校/学院实习报告正式格式](https://lxy.sjzc.edu.cn/columns/2354aabc-d4d7-42d5-8b09-c88ff7d7d621/202304/21/23c28efe-ed00-422d-81cd-b688631bece5.html) |
| [船舶工程](ship-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《船舶工程》编辑部2026最新版论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/canb/media/web/2026/09/08/%E3%80%8A%E8%88%B9%E8%88%B6%E5%B7%A5%E7%A8%8B%E3%80%8B%E8%AE%BA%E6%96%87%E6%A8%A1%E6%9D%BF%EF%BC%882026%E6%9C%80%E6%96%B0%E7%89%88%EF%BC%89%20.doc) |
| [中国造船投稿](shipbuilding-of-china-cn-submission) | Zotero 中文样式 | [《中国造船》2026版投稿模板和稿件版面质量要求](https://zgzc.cbpt.cnki.net/EditorD3N/PromptPageInfo.aspx?c=3&t=v) |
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
| [四川农业大学《概论》课程社会实践调查报告正文](sicau-marxism-intro-social-research-course-paper) | `gb-t-7714-2015-numeric` | [四川农业大学马克思主义学院：课程社会实践调查报告格式规范 §二、§四](https://mkszyxy.sicau.edu.cn/info/1303/3042.htm) |
| [四川省核心素养教育研究中心项目论证活页](sichuan-core-literacy-education-research-project-rationale) | `gb-t-7714-2025-numeric` | [四川省教育厅高校人文社会科学重点研究基地2026年度申报公告附件3](https://es.sicnu.edu.cn/p/36/?StId=st_app_news_i_x639258410079367737) |
| [《四川戏剧》中文投稿稿](sichuan-drama-cn-submission) | Zotero 中文样式 | [四川省艺术研究院《四川戏剧》现行投稿须知](https://www.scyishu.org.cn/index.php?a=lists&c=index&catid=67&m=content) |
| [四川省生态化教育研究中心课题论证活页](sichuan-ecological-education-center-anonymous-rationale) | `gb-t-7714-2025-numeric` | [四川省生态化教育研究中心2026年现行课题申报活页](https://stjy.njtc.edu.cn/info/1121/5399.htm) |
| [四川省教育科学规划课题论证活页](sichuan-education-science-planning-anonymous-rationale-2026) | `gb-t-7714-2015-numeric` | [四川省教育科学规划领导小组办公室2026年度申报通知·附件4](https://kjc.scitc.edu.cn/content-5927-70517.html) |
| [四川师范大学生命科学学院实验报告册](sicnu-life-sciences-laboratory-book) | `china-national-standard-gb-t-7714-2015-numeric` | [生命科学学院实验报告模板（2026 实验作业通知附件）](https://bio.sicnu.edu.cn/_wx/_wx_home_news_i.aspx?iid=639106512927452976&said=635149202830329297) |
| [四川省哲学社会科学规划课题论证活页](sichuan-social-science-planning-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [四川省哲学社会科学基金年度项目与规划专项课题论证活页（2026年）](https://kych.sdsmu.edu.cn/2026/0508/c9261a164558/page.htm) |
| [四川省博士后科研项目特别资助申报正文](sichuan-postdoctoral-special-research-project-narrative) | `gb-t-7714-2025-numeric` | [四川省人力资源和社会保障厅2026年通知附件1及附件2](https://rst.sc.gov.cn/rst/gsgg/2026/5/21/1d26b73dc3fa47ab83c018cce414aa25.shtml) |
| [四川省教师教育研究中心课题论证活页](sichuan-teacher-education-center-research-project-anonymous-rationale-2026) | `gb-t-7714-2015-numeric` | [2026年度教师教育研究中心项目通知·附件3](https://scteacher.sicnu.edu.cn/p/16/?StId=st_app_news_i_x639082459827521151) |
| [四川工商学院本科毕业论文（设计）](stbu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [数字艺术与设计学院2027届本科毕业论文（设计）撰写、编辑说明及格式模版](https://ysxy.stbu.edu.cn/info/1441/91531.htm) |
| [四川大学成人教育本科毕业论文（设计）](scu-adult-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [四川大学继续教育学院成人教育本科学位申请论文格式样本](https://cce.scu.edu.cn/mana/view/home/news.do?id=5869) |
| [四川大学商学院工程管理与会计硕士学位论文](scu-business-professional-master-thesis) | `gb-t-7714-2015-numeric` | [四川大学商学院工程管理与会计硕士论文格式](https://me.scu.edu.cn/index/news/download/?id=75d7f3df404648ce86ea1d5462822c72) |
| [四川大学计算机学院本科毕业论文（设计）](scu-computer-undergraduate-thesis-2026) | `gb-t-7714-2015-numeric` | [四川大学计算机学院2026届Word范本及学生维护的LaTeX复核参考](https://github.com/DavidZHY/SCU-Undergraduate-Thesis-Template/tree/f1ecd22aa3703addcbf95287d76ffd8af2edb6af) |
| [四川大学工程管理硕士学位论文开题报告](scu-mem-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [四川大学商学院工程管理硕士下载中心《开题报告模板》（2026-01-13）](https://me.scu.edu.cn/uploads/20260917/6859a835bc4fb8531488ed7946dfc0cc.docx) |
| [四川轻化工大学高等学历继续教育本科毕业论文（设计）](suse-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [四川轻化工大学继续教育学院2026年下半年资料规范、毕业论文（设计）原文格式模板](https://jjy.suse.edu.cn/2026/1026/c3078a218080/page.htm) |
| [西蒙斯基金会数学与物理科学合作项目申请正文](simons-mps-collaboration-full-research-proposal) | `apa` | [Simons Collaborations in Mathematics and the Physical Sciences 2028 — Full Proposal Instructions](https://www.simonsfoundation.org/funding/simons-collaborations-in-mathematics-and-the-physical-sciences-2028/how-to-apply/) |
| [SIOP 国际研究与合作小额基金申请书](siop-irc-small-grant-proposal) | `apa` | [SIOP International Research and Collaboration (IRC) Small Grant — Format of Proposals](https://www.siop.org/award/siop-international-research-and-collaboration-irc-small-grant/) |
| [四川外国语大学中国语言文化学院硕士学位论文](sisu-chinese-language-culture-2026-masters-thesis) | `gb-t-7714-2025-numeric` | [四川外国语大学研究生院硕士论文格式汇总：学院05（2026）、通用封面与声明](https://graduate.sisu.edu.cn/xzzx/0d2127b5f0274978a1fc0a6fbda5acf2.htm) |
| [四川外国语大学硕士研究生课程论文](sisu-graduate-course-paper) | `gb-t-7714-2015-numeric` | [四川外国语大学研究生院：研究生课程论文封面](https://graduate.sisu.edu.cn/xzzx/d82e627bfce1439ea5819329e11b3ba6.htm) |
| [上海交通大学卓越工程师教育改革项目申报书](sjtu-engineering-doctor-practice-degree-reform-application) | `gb-t-7714-2025-numeric` | [上海交通大学国家卓越工程师学院申报通知附件](https://ngcee.sjtu.edu.cn/post/315) |
| [上海交通大学本科毕业设计（论文）任务书](sjtu-undergraduate-capstone-assignment) | `gb-t-7714-2015-numeric` | [上海交通大学本科毕业设计（论文）2026 版任务书 Word 原件](https://sais.sjtu.edu.cn/bks_xzzq/554.html) |
| [上海交通大学本科毕业设计（论文）中期检查报告](sjtu-undergraduate-capstone-midterm) | `gb-t-7714-2015-numeric` | [上海交通大学本科毕业设计（论文）2026 版中期检查报告 Word 原件](https://sais.sjtu.edu.cn/bks_xzzq/554.html) |
| [上海海事大学本科课程设计与实践报告](shmtu-undergraduate-course-practice-report) | `gb-t-7714-2015-numeric` | [上海海事大学经济管理学院：本科常用表格公布的课程设计、实习与实训实践报告 Word 原件](https://sem.shmtu.edu.cn/ug/10997/list.htm) |
| [《中国社会科学》投稿稿](social-sciences-in-china-cn-submission) | Zotero 中文样式 | [中国社会科学杂志社投稿须知（第一项）](https://sscp.cssn.cn/tsgpt/202510/t20251031_5922424.shtml) |
| [社会学评论 投稿论文](sociological-review-of-china-cn-submission) | Zotero 中文样式 | [《社会学评论》现行投稿指南、2024年1月27日注释体例说明](https://src.ruc.edu.cn/CN/column/column3.shtml) |
| [《社会学研究》投稿稿](sociological-studies-cn-submission) | Zotero 中文样式 | [《社会学研究》编辑部投稿指南](https://shxyj.ajcass.com/Home/channel?ChannelUrl=tgyq) |
| [《软科学》投稿稿](soft-science-cn-submission) | Zotero 中文样式 | [《软科学》稿件格式要求（官网论文模板）](https://xuxi.cbpt.cnki.net/EditorIN/PromptPageInfo.aspx?c=3&t=v) |
| [《土壤》投稿稿](soils-cn-submission) | Zotero 中文样式 | [中国科学院南京土壤研究所《土壤》征稿简则（另按官网2022-10-08现行投稿Word模板）](https://www.issas.ac.cn/jgsz/zcxt/qkbjb/200908/t20090823_2432827.html) |
| [苏州大学立德树人机制综合改革专项课题结项报告书](suda-undergraduate-education-system-reform-special-project-final) | `gb-t-7714-2025-numeric` | [苏州大学立德树人机制综合改革专项课题结项通知附件1](https://xsc.suda.edu.cn/ae/a9/c5665a700073/page.htm) |
| [苏州大学人文类硕博学位论文](suda-humanities-graduate-thesis-2026) | Zotero 中文样式 | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [苏州大学理工类硕博学位论文](suda-stem-graduate-thesis-2026) | `gb-t-7714-2015-numeric` | [苏州大学研究生学位论文编写规范](https://energy.suda.edu.cn/a3/cc/c10427a697292/page.htm) |
| [苏州大学本科毕业设计（论文）](suda-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [苏州大学本科毕业设计（论文）工作办法、装订及打印格式](https://ssis.suda.edu.cn/_upload/article/files/9c/fe/39e8a21c4d8cb8f549fba938f226/1036d39f-3840-40be-8871-5e50e7fc8550.pdf#page=19) |
| [华南农业大学博士学位论文](scau-doctoral-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [华南农业大学硕士学位论文](scau-master-thesis) | Zotero 中文样式 | [华南农业大学研究生学位论文写作指南与现行匿名模板](https://yjsy.scau.edu.cn/2025/0115/c235a398074/page.htm) |
| [华南农业大学本科毕业论文（设计）AI工具使用情况说明表](scau-undergraduate-ai-use-declaration) | `gb-t-7714-2015-numeric` | [华南农业大学2027届本科毕业论文（设计）校级通知附件5](https://dongke.scau.edu.cn/2026/1116/c711a451608/page.htm) |
| [华南农业大学本科毕业论文（设计）](scau-undergraduate-thesis) | Zotero 中文样式 | [华南农办〔2024〕56号及2027届通知附件3](https://dongke.scau.edu.cn/2026/1116/c711a451608/page.htm) |
| [《南方金融》中文投稿稿](south-china-finance-cn-submission) | `gb-t-7714-2025-author-date` | [《南方金融》编辑部投稿指南](https://gdjr.cbpt.cnki.net/portal/journal/portal/client/news/GDJR_0a96be87-490b-49ff-90aa-bee7b5d1b2cc) |
| [《南方水产科学》投稿稿](south-china-fisheries-science-cn-submission) | Zotero 中文样式 | [《南方水产科学》2026-10-27稿约、2026-01-26论文模板](https://www.schinafish.cn/benkanyuegao) |
| [《中国南方果树》研究报告投稿稿](south-china-fruits-research-report-cn-submission) | `gb-t-7714-2025-numeric` | [《中国南方果树》编辑部投稿指南和研究报告模板](https://tsg.swu.edu.cn/zgnfgs/ch/reader/view_fixed_content.aspx?id=tgzn) |
| [华南师范大学计算机学科学术学位论文](scnu-computing-academic-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0812 计算机科学与技术规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666256542032.zip) |
| [华南师范大学电子信息专业硕士学位论文](scnu-electronic-information-professional-masters) | `gb-t-7714-2015-numeric` | [华南师范大学研究生院 0854 电子信息规范及模板](https://statics.scnu.edu.cn/pics/yjsy/2026/0710/1783666077974369.zip) |
| [华南师范大学本科毕业论文](scnu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华南师范大学本科毕业论文（设计）撰写基本规范](https://statics.scnu.edu.cn/pics/life/2025/0321/1742528095935821.pdf) |
| [《南海学刊》投稿稿](south-china-sea-journal-cn-submission) | `chinese-gb7714-2005-numeric` | [《南海学刊》编辑部现行投稿体例与模板](https://nhxk.cbpt.cnki.net/portal/journal/portal/client/news/be2e447069c828e094c7c6781c35a900) |
| [华南理工大学学术型博士学位论文](scut-academic-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学学术型硕士学位论文](scut-academic-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学专业学位博士学位论文](scut-professional-doctor) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学专业学位硕士学位论文](scut-professional-master) | Zotero 中文样式 | [研究生院官方撰写规范（2022年11月修订）](https://www2.scut.edu.cn/graduate/2022/0223/c15624a460943/page.htm) |
| [华南理工大学高等教育自学考试本科毕业论文（设计）](scut-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [华南理工大学自考毕业论文考核通知附2撰写规范与附3本科封面原件](https://sce.scut.edu.cn/zkpx/2026/0727/c25782a633082/page.htm) |
| [Southeast Asian Journal of Agriculture and Allied Sciences 投稿](southeast-asian-journal-of-agriculture-and-allied-sciences-en-submission) | `apa` | [SAJAAS current submission guidelines and official title-page and manuscript templates (2026)](https://sajaas.basc.edu.ph/index.php/sajaas/about/submissions) |
| [东南大学研究生学位论文](seu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学研究生院《研究生学位论文格式规定》](https://seugs.seu.edu.cn/2023/0424/c28878a442680/page.htm) |
| [东南大学机械工程学院本科毕业设计（论文）开题报告](seu-me-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [东南大学机械工程学院2026—2027学年本科毕业设计（论文）通知·附件2](https://me.seu.edu.cn/2026/1127/c68736a591073/page.htm) |
| [东南大学本科毕业设计（论文）](seu-undergraduate-2025) | `china-national-standard-gb-t-7714-2015-numeric` | [东南大学本科毕业设计（论文）参考模板（2025年3月修订）](https://jwc.seu.edu.cn/2025/0320/c21686a522328/page.htm) |
| [南伊利诺伊大学卡本代尔分校硕博学位论文](southern-illinois-carbondale-graduate-thesis) | `apa` | [Southern Illinois University Carbondale Graduate Thesis and Dissertation format guidelines](https://siu.edu/admissions/graduate/academic-support/thesis-dissertation-research/etd/etd-format.php) |
| [南伊利诺伊大学爱德华兹维尔分校学位论文](southern-illinois-edwardsville-graduate-thesis) | `apa` | [SIUE Graduate School Formatting Resources](https://www.siue.edu/graduate-students/completing-your-degree/formatting-resources.shtml) |
| [南方医科大学研究生学位论文](smu-graduate-thesis) | `gb-t-7714-2015-numeric` | [南方医科大学研究生学位论文格式规定](https://portal.smu.edu.cn/yxy/info/1036/12812.htm) |
| [南方医科大学高等教育自学考试本科毕业论文](smu-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [南方医科大学高等教育自学考试毕业论文（设计）撰写规范](https://portal.smu.edu.cn/__local/E/AB/F2/2E517FADD05688E5A5974C24498_85AEA240_3BA06.pdf) |
| [西南交通大学本科教育教学研究与改革项目立项申报书正文](swjtu-undergraduate-teaching-reform-project-application) | `gb-t-7714-2025-numeric` | [西南交通大学本科生院2026—2028年立项申报通知附件3](https://bksy.swjtu.edu.cn/info/1191/22531.htm) |
| [西南交通大学本科毕业设计（论文）](swjtu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西南交通大学本科毕业设计（论文）撰写规范](https://bksy.swjtu.edu.cn/__local/2/58/B5/CF2BFE2EED9D4513844A2434A46_C8752CBA_17400.doc?e=.doc) |
| [西南石油大学硕士学位论文](swpu-masters-thesis) | `gb-t-7714-2015-numeric` | [西南石油大学论文写作规范](https://www.swpu.edu.cn/gs/info/1084/6910.htm) |
| [西南石油大学本科毕业设计（论文）](swpu-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [西南石油大学论文写作规范](https://www.swpu.edu.cn/dean/info/3180/12371.htm) |
| [西南大学博士及学术学位硕士论文](swu-academic-graduate-thesis) | Zotero 中文样式 | [西南大学博士、学术学位硕士学位论文规范](https://gjxy.swu.edu.cn/wd/xinandaxueboshishuoshixueweilunwenguifan-202407.doc) |
| [西南大学专业学位硕士研究论文](swu-professional-masters-research-thesis) | Zotero 中文样式 | [西南大学专业学位硕士论文规范与评价标准](https://gjxy.swu.edu.cn/xinandaxuezhuanyexueweishuoshilunwenguifanyupingjiabiaozhun-202407.doc) |
| [西南大学本科毕业论文（设计）](swu-standard-undergraduate-thesis) | Zotero 中文样式 | [西南大学本科生院毕业论文规范与2026年检测公告](https://ugs.swu.edu.cn/info/1012/4309.htm) |
| [西南财经大学学术硕士学位论文](swufe-academic-master-thesis) | `gb-t-7714-2015-note` | [西南财经大学关于研究生学位论文形式与格式的基本要求及附件](https://kj.swufe.edu.cn/__local/E/A6/D9/6DE37478D766DA06C84CBFFC9E7_6B682A2E_82BE6.pdf#page=16) |
| [西南财经大学本科毕业论文（设计）](swufe-undergraduate-thesis) | Zotero 中文样式 | [西南财经大学本科生毕业论文（设计）撰写与印制规范（附件3）](https://jinrong.swufe.edu.cn/info/1097/33787.htm) |
| [Space: Science & Technology 英文投稿稿](space-science-and-technology-en-submission) | `nlm-citation-sequence-brackets-no-et-al` | [Space: Science & Technology author guidelines and manuscript template](https://www.sciopen.com/journal/join_journal/submission_guidelines?id=1797895589748969474&issn=2692-7659) |
| [SPATIAL 地理学期刊投稿稿件](spatial-wahana-geografi-en-submission) | `apa` | [SPATIAL 2026 Manuscript Templates and Author Guidelines](https://journal.unj.ac.id/unj/index.php/spatial/manuscripttemplate) |
| [SPIE 期刊投稿稿](spie-journals-submission) | `spie-journals` | [SPIE official journal manuscript template](https://www.overleaf.com/latex/templates/spie-journal-papers-sample-manuscript-showing-style-and-formatting-specifications/vdydzwfvfvqg) |
| [《体育与科学》投稿稿](sports-and-science-cn-submission) | `gb-t-7714-2015-numeric` | [《体育与科学》现行投稿须知（GB/T 7714—2015）](https://tyyk.cbpt.cnki.net/EditorHN/PromptPageInfo.aspx?c=1&t=v) |
| [体育文化决策咨询研究项目论证活页](gas-sports-culture-policy-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [国家体育总局体育文化发展中心2026年度体育文化决策咨询研究项目申报通知附件3](https://www.sport.gov.cn/whzx/n15244/c29756400/part/29756413.docx) |
| [Springer Nature sn-jnl 双栏投稿稿](springer-nature-sn-jnl-double) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [Springer Nature sn-jnl 单栏投稿稿](springer-nature-sn-jnl-single) | `springer-basic-author-date` | [Springer Nature journal authoring template, December 2024](https://www.springernature.com/gp/authors/campaigns/latex-author-support) |
| [上海第二工业大学工科硕士实践成果开题报告](sspu-engineering-masters-practice-proposal) | `gb-t-7714-2015-numeric` | [上海第二工业大学资源与环境工程学院2026年秋季开题通知附件1](https://zihuan.sspu.edu.cn/2026/1113/c2230a173722/page.htm) |
| [SSRN 通用工作论文](ssrn-working-paper) | `apa` | [SSRN Submission Requirements and 2024–2026 submission guidance (verified 2026-12-23)](https://blog.ssrn.com/2022/09/02/want-to-submit-to-ssrn/) |
| [斯坦福大学教学人工智能实证创新项目申请书](stanford-innovation-with-evidence-proposal) | `apa` | [Stanford Seed Funding — Innovation with Evidence Grants, 2026 RFP: Submission Guidelines](https://seedfunding.stanford.edu/opportunities/ai-teaching-and-learning-stanford-innovation-evidence-grants) |
| [斯坦福大学 Axess 博士／工程师学位论文](stanford-axess-thesis) | `apa` | [Stanford Registrar: format requirements and PhD / Engineer title-page samples](https://studentservices.stanford.edu/my-academics/earn-my-degree/graduate-degree-progress/dissertations-and-theses/prepare-your-work-0) |
| [光子传输与通信全国重点实验室开放课题科研正文](ofcl-open-fund-research-narrative) | `gb-t-7714-2015-numeric` | [光子传输与通信全国重点实验室2027年度开放课题基金申报通知](https://ofcl.pku.edu.cn/info/1006/3512.htm) |
| [《统计研究》投稿稿](statistical-research-cn-submission) | `gb-t-7714-2015-author-date` | [《统计研究》投稿须知与基本版式](https://tjyj.cbpt.cnki.net/portal) |
| [统计与决策](statistics-and-decision-cn-submission) | `gb-t-7714-2015-numeric` | [《统计与决策》编辑部论文模板](https://tjjc.cbpt.cnki.net/EditorHN/PromptPageInfo.aspx?c=3&t=v) |
| [统计与信息论坛](statistics-and-information-forum-cn-submission) | `gb-t-7714-2025-numeric` | [《统计与信息论坛》编辑部模板与最新投稿须知](https://tjlt.cbpt.cnki.net/portal/journal/portal/client/download/TJLT_a6ca31d7-fa4f-4f3d-a30c-bfb23189f0ea?title=%E4%B8%8B%E8%BD%BD%E4%B8%AD%E5%BF%83) |
| [《炼钢》投稿稿](steelmaking-cn-submission) | Zotero 中文样式 | [中国金属学会《炼钢》官方投稿入口（2026年第4期稿约及官网投稿须知、著录格式）](https://qk.csm.org.cn/show-112.html) |
| [石溪大学硕士及博士学位论文](stony-brook-graduate-thesis) | `apa` | [Stony Brook University Thesis and Dissertation Guidelines (June 2026)](https://www.stonybrook.edu/grad/academics/student-resources/graduation-information/dissertation-and-thesis-submission.html) |
| [中国工程科学](strategic-study-of-cae-cn-submission) | Zotero 中文样式 | [《中国工程科学》编辑部稿件规范与附件4](https://www.engineering.org.cn/sscae/CN/templates) |
| [Strojniški vestnik – Journal of Mechanical Engineering 投稿稿](strojniski-vestnik-journal-of-mechanical-engineering-en-submission) | `elsevier-vancouver` | [Guide for Authors and Article Template](https://www.sv-jme.eu/guide-for-authors/) |
| [自然辩证法研究](studies-in-dialectics-of-nature-cn-submission) | `gb-t-7714-2015-numeric` | [《自然辩证法研究》编辑部投稿须知及下载中心论文规范](https://zrbz.cbpt.cnki.net/portal/journal/portal/client/news/zrbz_98b47930-5e45-4f40-8d24-47949651169e) |
| [学前教育研究 投稿论文](studies-in-early-childhood-education-cn-submission) | `gb-t-7714-2015-numeric` | [《学前教育研究》现行投稿须知（官网2026年核对）](https://xqjy.cbpt.cnki.net/EditorD3N/PromptPageInfo.aspx?c=1&t=v) |
| [《伦理学研究》投稿稿](studies-in-ethics-cn-submission) | Zotero 中文样式 | [《伦理学研究》官网2022-11-16投稿指南及2022-05-06征稿启事](https://llx.hunnu.edu.cn/CN/column/column6.shtml) |
| [《语言研究》中文投稿稿](hust-linguistics-research-cn-submission) | `gb-t-7714-2015-author-date` | [《语言研究》编辑部2025投稿Word和稿约](https://yyyj.cbpt.cnki.net/portal/journal/portal/client/download/YYYJ_eaf499e4-5e56-4b65-bf00-a5305c9c5eaf) |
| [法商研究投稿稿](studies-in-law-and-business-cn-submission) | Zotero 中文样式 | [《法商研究》现行投稿指南及2018年9月20日修订引证体例](https://fsyj.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《科学技术哲学研究》投稿稿](studies-in-philosophy-of-science-and-technology-cn-submission) | Zotero 中文样式 | [《科学技术哲学研究》编辑部2026年12月14日投稿须知（2027年1月1日起）](https://kxbz.cbpt.cnki.net/portal/journal/portal/client/download/kxbz_eaf499e4-5e56-4b65-bf00-a5305c9c5eaf) |
| [科学学研究 投稿论文](studies-in-science-of-science-cn-submission) | Zotero 中文样式 | [《科学学研究》官网2024-12-24投稿须知、官网论文模板、2026年第44卷正式刊文](https://kxxyj.magtechjournal.com/kxxyj/CN/column/column22.shtml) |
| [Studies in Second Language Learning and Teaching 投稿稿](ssllt-en-submission) | `apa` | [Current SSLLT author guidelines and APA 7 manuscript format](https://pressto.amu.edu.pl/ssllt/about/submissions) |
| [《自然科学史研究》投稿稿](studies-in-history-of-natural-sciences-cn-submission) | `gb-t-7714-2015-numeric` | [中国科学院自然科学史研究所《自然科学史研究》来稿规范](https://ihns.cas.cn/xsqk/zrkxsyj/202212/W020221207766177835299.docx) |
| [世界宗教研究 投稿论文](studies-in-world-religions-cn-submission) | Zotero 中文样式 | [《世界宗教研究》投稿须知及引文注释规定（2025）；2026年第3期实际核红样](https://worl.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [国际金融研究 投稿论文](studies-of-international-finance-cn-submission) | Zotero 中文样式 | [《国际金融研究》现行官网投稿指南、2023-12-18投稿模板](https://www.gjjryj.org.cn/CN/column/column2.shtml) |
| [《心理与行为研究》投稿稿](studies-of-psychology-and-behavior-cn-submission) | Zotero 中文样式 | [《心理与行为研究》投稿指南（2022-01-10）、官方论文模板和参考文献著录格式（2023-07-01）](https://psybeh.tjnu.edu.cn/CN/column/column6.shtml) |
| [中国语文 投稿论文](studies-of-the-chinese-language-cn-submission) | Zotero 中文样式 | [《中国语文》官网来稿事项（北大系图转载）及2026年改版刊文](https://lib.chinese.pku.edu.cn/news/notice/17684) |
| [周易研究投稿论文](studies-of-zhouyi-cn-submission) | Zotero 中文样式 | [《周易研究》2025年10月24日投稿格式及官方稿件模板](https://zhouyi.sdu.edu.cn/info/1140/1491.htm) |
| [《科普研究》中文投稿稿](studies-on-science-popularization-cn-submission) | `gb-t-7714-2025-numeric` | [《科普研究》编辑部论文模板与投稿指南](https://castjournals.cast.org.cn/joweb/kpyj/CN/tgzn) |
| [上海财经大学本科毕业论文开题报告](sufe-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [上海财经大学教务处《本科毕业论文开题报告》现行 Word 表单](https://jwc.sufe.edu.cn/25/03/c5126a206083/page.htm) |
| [中山大学研究生学位论文（2024年8月通用规范）](sysu-graduate-2024) | Zotero 中文样式 | [中山大学研究生学位论文格式要求（2024年8月修订），2026年9月通知附件7](https://zssom.sysu.edu.cn/article/12170) |
| [中山大学公共管理硕士（MPA）学位论文](sysu-mpa) | `apa-6th-edition` | [中山大学 MPA 学位论文格式规范（2023年12月修订）；2026年通知附件3](https://mpa.sysu.edu.cn/article/807) |
| [中山大学理学院生产实习报告及考评表](sysu-science-production-internship-report) | `gb-t-7714-2015-numeric` | [中山大学理学院实习申请表和实习报告模板·生产实习报告表](https://science.sysu.edu.cn/article/488) |
| [中山大学旅游学院实习日志](sysu-tourism-internship-log) | `gb-t-7714-2015-numeric` | [中山大学旅游学院本科毕业实习安排·实习日志原模板](https://stm.sysu.edu.cn/node/2949) |
| [中山大学电子与信息工程学院本科毕业论文（设计）](sysu-seit-undergraduate-thesis-2027) | `gb-t-7714-2015-numeric` | [中山大学本科生毕业论文（设计）写作与印制规范；电子与信息工程学院2027届通知](https://seit.sysu.edu.cn/article/3111) |
| [中山大学本科生实习报告书](sysu-undergraduate-internship-report) | `gb-t-7714-2015-numeric` | [现行官方格式模板](https://lingnan.sysu.edu.cn/undergraduateprogram/article/625) |
| [中山大学本科毕业论文（设计）](sysu-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中山大学本科毕业论文（设计）写作与印制规范（2027 届通知附件）](https://seit.sysu.edu.cn/article/3111) |
| [中山大学本科生毕业论文（设计）开题报告](sysu-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [现行官方格式模板](https://stm.sysu.edu.cn/article/5618) |
| [中山大学中山医学院博士学位论文](sysu-medicine-doctor) | Zotero 中文样式 | [中山医学院 2026 年 9 月论文审核通知，附件7、8](https://zssom.sysu.edu.cn/article/12170) |
| [最高人民法院司法研究重大课题论证活页](spc-judicial-major-research-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [最高人民法院年度重大课题招标公告附件2](https://www.court.gov.cn/zixun/xiangqing/510831.html) |
| [南方科技大学自动化与智能制造学院研究生开题报告](sustech-aim-graduate-proposal) | `gb-t-7714-2015-numeric` | [南方科技大学自动化与智能制造学院官方开题下载](https://aim.sustech.edu.cn/Article-index-id-793-typeid-5.html) |
| [南方科技大学英文本科毕业设计（论文）](sustech-undergraduate-english) | `china-national-standard-gb-t-7714-2015-numeric` | [南方科技大学本科生毕业设计（论文）撰写规范与英文封面](https://sustech.edu.cn/zh/investigate-and-treat.html#graduation-project) |
| [苏州百年职业学院江苏高校哲学社会科学研究项目开题报告](jiangsu-university-philosophy-social-science-project-opening) | `gb-t-7714-2025-numeric` | [苏州百年职业学院2026年度江苏高校哲学社会科学研究项目开题通知附件1](https://www.scc.edu.cn/2026/1117/c116a8659/page.htm) |
| [苏州百年职业学院校级教育教学改革研究项目结项报告书](scc-education-teaching-reform-project-final) | `gb-t-7714-2025-numeric` | [苏州百年职业学院结项通知附件1](https://www.scc.edu.cn/2026/1117/c116a8658/page.htm) |
| [苏州城市学院毕业实习报告](szcu-graduation-internship-report) | `china-national-standard-gb-t-7714-2015-numeric` | [苏州城市学院毕业实习手册：答同学问及毕业实习报告封面](https://www.szcu.edu.cn/_upload/article/files/1f/60/30fab9ee48ab91dcd18fc3511c76/d65a6a1c-d686-42d6-a131-400e6f243464.pdf) |
| [苏州城市学院本科课程论文](szcu-undergraduate-course-paper) | `gb-t-7714-2015-numeric` | [苏州城市学院《课程考核管理办法》（苏城院教〔2024〕7号）附件3](https://www.szcu.edu.cn/_upload/article/files/67/c8/91fe9467460ab0cc49ba416db486/e10889e8-dacc-4d78-97f5-baee8b468442.pdf#page=14) |
| [苏州科技大学数学科学学院本科毕业设计（论文）](usts-math-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [苏州科技大学教务处教通〔2024〕114号（2026年10月在用）与学校毕业设计（论文）样式](https://bylw.usts.edu.cn/bysj/NewsDetail.aspx?ConfigurationID=8F0lgC4y7Ho%3D&HomePageManagementID=9lTW4iMBktQ%3D) |
| [瑞士—拉丁美洲 Consolidation Grant 联合科研申请正文](swiss-latin-america-consolidation-grant-proposal) | `apa` | [Swiss Leading House Latin America — Consolidation Grant 2026 Call, Annex I, p. 4](https://latinamerica.unisg.ch/fileadmin/user_upload/HSG_ROOT/Institut_Latinamerica/Leading_House/Consolidation_Grant_2026/Consolidation_Grant_2026_-_Call.pdf) |
| [西南交通大学计算机与人工智能学院本科毕业设计开题报告](swjtu-scai-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [计算机与人工智能学院2027届本科毕业设计相关模板·附件1](https://scai.swjtu.edu.cn/web/page-newsDetail.html?nid=a91e73b6-4753-4515-a7c3-67750f47bf91) |
| [西南交通大学“行知中国”研究生调研报告](swjtu-graduate-xingzhi-practice-report) | `gb-t-7714-2015-numeric` | [西南交通大学党委研究生工作部2026年“行知中国”研究生主题实践调研通知第四节](https://ygb.swjtu.edu.cn/info/2331/5641.htm) |
| [西南财经大学继续教育本科毕业（学位）论文](swufe-continuing-education-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西南财经大学继续教育学院毕业（学位）论文内容与格式规范及示例（附件2、3）](https://xczx.swufe.edu.cn/info/1029/13881.htm) |
| [西南财经大学计算机与人工智能学院本科生实习报告](swufe-computing-undergraduate-internship-handbook) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://it.swufe.edu.cn/info/1166/22798.htm) |
| [西南财经大学财政税务学院本科实习报告](swufe-public-finance-internship-report) | `gb-t-7714-2015-numeric` | [西南财经大学财政税务学院本科生毕业实习工作方案（第五节及报告Word）](https://spft.swufe.edu.cn/info/1044/29733.htm) |
| [《系统工程理论与实践》投稿稿](systems-engineering-theory-practice-cn-submission) | Zotero 中文样式 | [《系统工程理论与实践》编辑部格式规范与下载区](https://sysengi.cjoe.ac.cn/CN/column/item55.shtml) |
| [泰山学院土木与建筑工程学院本科毕业论文（设计）任务书](taishan-civil-undergraduate-thesis-assignment) | `gb-t-7714-2015-numeric` | [泰山学院土木与建筑工程学院本科毕业设计文件03（2026）](https://tmgc.tsu.edu.cn/2026/0109/c8190a132519/page.htm) |
| [太原工业学院本科毕业论文（设计）](tit-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [教务部本科毕业设计（论文）撰写规范](https://jwc.tit.edu.cn/info/1056/1138.htm) |
| [太原理工大学本科毕业设计（论文）](tyut-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [太原理工大学毕业设计（论文）撰写规范](https://math.tyut.edu.cn/info/1085/3476.htm) |
| [《税务与经济》投稿稿](taxation-and-economy-cn-submission) | `gb-t-7714-2015-numeric` | [《税务与经济》编辑部：投稿须知及参考文献著录规则](https://swyj.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [税务研究 投稿论文](taxation-research-cn-submission) | Zotero 中文样式 | [《税务研究》中国税务杂志社投稿须知及2026年4、8期公开刊文](https://www.ctax.org.cn/bsfm/qkgl/201704/t20170417_1056578.shtml) |
| [Taylor & Francis Interact 宽版单栏稿件](tandf-interact-large) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [Taylor & Francis Interact 标准单栏稿件](tandf-interact-standard) | `apa` | [Taylor & Francis official Interact APA kit and author instructions](https://files.taylorandfrancis.com/InteractAPALaTeX.zip) |
| [Taylor & Francis 通用期刊投稿稿](taylor-francis-standard-word-submission) | `apa` | [Taylor & Francis Author Services: Formatting and templates (Word 2016 & 2019)](https://authorservices.taylorandfrancis.com/publishing-your-research/writing-your-paper/formatting-and-templates/) |
| [教师教育研究](teacher-education-research-cn-submission) | `gb-t-7714-2015-numeric` | [《教师教育研究》编辑部投稿须知](https://gdsz.cbpt.cnki.net/EditorH2N/PromptPageInfo.aspx?c=1&t=v) |
| [声学技术投稿](technical-acoustics-cn-submission) | `gb-t-7714-2015-numeric` | [《声学技术》投稿指南（2024-12-03）](https://www.sxjs.ac.cn/submission-guidelines) |
| [Techno-Press 英文期刊投稿稿](techno-press-en-journal-submission) | `ieee` | [Techno-Press — Authors’ Guide](https://www.techno-press.com/documents/authors-guide) |
| [Technological and Economic Development of Economy 投稿稿](technological-and-economic-development-of-economy-en-submission) | `apa` | [Technological and Economic Development of Economy: Guidelines for Authors](https://journals.vilniustech.lt/index.php/TEDE/guidelinesforauthors) |
| [《技术经济》中文投稿稿](technology-economics-cn-submission) | `gb-t-7714-2015-numeric` | [《技术经济》官方稿件模板与编排要求](https://jsjj.ijournals.cn/technology_economics/site/menus/20091012151754001) |
| [外语电化教学投稿稿](technology-enhanced-foreign-language-education-cn-submission) | Zotero 中文样式 | [《外语电化教学》编辑部投稿须知及2025–2026原刊](https://wydhjx.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《电讯技术》投稿稿](telecommunication-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《电讯技术》官方投稿入口《电讯技术来稿版式要求》Word模板](https://www.teleonline.cn/dxjs/ch/author/register_note.aspx) |
| [TEM Journal](tem-journal-en-submission) | `ieee` | [TEM Journal official author guide and manuscript Word template](https://www.temjournal.com/instruction/guide.html) |
| [天普大学理工学院 Boost Funds 科研项目申请书](temple-cst-boost-funds-research-proposal) | `apa` | [Temple University CST Boost Funds for New Research Directions proposal guidelines §3.1](https://cst.temple.edu/sites/cst/files/documents/Boostfunds.pdf) |
| [田纳西理工大学硕博学位论文](tennessee-tech-graduate-thesis) | `apa` | [Tennessee Tech College of Graduate Studies: General Formatting](https://www.tntech.edu/graduatestudies/etd/general.php) |
| [TESL-EJ 研究论文投稿稿](tesl-ej-en-research-submission) | `apa` | [TESL-EJ Submission Procedures and current linked Style Sheet for Authors](https://tesl-ej.org/wordpress/sub_howto/submit-proc/) |
| [得州农工大学 RESI 跨学科教师种子基金申请书](tamu-resi-interdisciplinary-faculty-seed-grant-proposal-2026-27) | `apa` | [2026–27 RESI Interdisciplinary Faculty Seed Grant official call](https://liberalarts.tamu.edu/resi/all-funding-opportunities/interdisciplinary-faculty-seed-grant/) |
| [得克萨斯农工大学跨学科科研项目筹备基金申请书](tamu-tpt-proposal-planning-grant-proposal) | `apa` | [Texas A&M Targeted Proposal Teams current Proposal Planning Grants](https://research.tamu.edu/funding/targeted-proposal-teams/proposal-planning-grants/) |
| [得州农工大学系统协作发现基金申请书](tamus-collaborative-discovery-grant-proposal) | `apa` | [Texas A&M University System Collaborative Discovery Grants](https://hub.tamus.edu/research/research-excellence-fund/collaborative-discovery-grants/) |
| [得州农工大学系统科研设备基金申请书](tamus-research-equipment-grant-proposal) | `apa` | [Texas A&M University System Research Equipment Grants](https://hub.tamus.edu/research/research-excellence-fund/research-equipment-grants/) |
| [得克萨斯州立大学硕博学位论文](texas-state-graduate-thesis) | `apa` | [Texas State University Thesis and Dissertation formatting guidelines](https://www.gradcollege.txst.edu/students/research-thesis-dissertation/thesis-dissertation/word-template-guide.html) |
| [得克萨斯理工大学硕博学位论文](texas-tech-graduate-thesis) | `apa` | [Texas Tech University Thesis and Dissertation formatting guidelines](https://www.depts.ttu.edu/gradschool/academic/thesis_diss/defend_format_submit/formatting/FormattingGuidelines.php) |
| [《英国医学杂志》原创研究论文投稿稿](bmj-research-article-submission) | `bmj` | [The BMJ Article Types and Preparation](https://www.bmj.com/about-bmj/resources-authors/article-types) |
| [The China Quarterly 投稿稿](the-china-quarterly-en-submission) | `chicago-author-date` | [The China Quarterly – Preparing your materials](https://www.cambridge.org/core/journals/china-quarterly/information/author-instructions/preparing-your-materials) |
| [中国有色金属学报投稿稿](chinese-journal-of-nonferrous-metals-submission) | Zotero 中文样式 | [中国有色金属学报作者投稿须知](https://ysjsxbuser.manuscriptcloud.com/showActivePage?activeId=instructionforsubmission&journalId=287e376fb0354ce8b0c937a2c7ca5595) |
| [The EarthXplorer Journal 英文投稿稿件](the-earthxplorer-journal-en-submission) | `elsevier-harvard` | [Current author guidelines and official 2026 Word template](https://jurnal.unsoed.ac.id/index.php/exj/en/about/submissions) |
| [《Journal of Finance》投稿稿](journal-of-finance-submission) | `journal-of-finance` | [The Journal of Finance submission rules and style](https://afajof.org/wp-content/uploads/JF_Submission_Guidelines.pdf) |
| [《国际政治研究》投稿稿](journal-of-international-studies-cn-submission) | Zotero 中文样式 | [《国际政治研究》官方投稿须知及2024写作规范：注释体例](https://www.jis.pku.edu.cn/Zhushi1407/1104743cn61951382765.htm) |
| [《实用医学杂志》论著投稿稿](journal-of-practical-medicine-cn-original-article) | `gb-t-7714-2015-numeric` | [《实用医学杂志》编辑部：现行稿约](https://www.syyxzz.com/CN/column/column5.shtml) |
| [世界经济 投稿论文](world-economy-cn-submission) | `gb-t-7714-2015-author-date` | [《世界经济》编辑部投稿须知；2026年第11期版式](https://sjjj.magtech.com.cn/CN/column/column6.shtml) |
| [法学家投稿论文](the-jurist-cn-submission) | Zotero 中文样式 | [《法学家》官网投稿指南及来稿注释体例](https://faxuejia.ruc.edu.cn/CN/column/column12.shtml) |
| [《柳叶刀》原创研究论文投稿稿](the-lancet-original-research-submission) | `american-medical-association` | [The Lancet Information for Authors](https://els-jbs-prod-cdn.jbs.elsevierhealth.com/pb/assets/raw/Lancet/authors/tl-info-for-authors.pdf) |
| [清史研究 投稿论文](qing-history-journal-cn-submission) | Zotero 中文样式 | [《清史研究》2026年11月3日引文注释规范、征稿简则及2026年第5期](https://qsyj.ruc.edu.cn/CN/column/item10.shtml) |
| [思想政治课教学投稿](ideological-and-political-teaching-cn-submission) | Zotero 中文样式 | [《思想政治课教学》2026年第11期投稿须知](https://sxzk.cbpt.cnki.net/portal/journal/portal/client/paper/c1f96e9142a3701d35287023752c7eb9) |
| [阿克伦大学学位论文](university-of-akron-graduate-thesis) | `apa` | [University of Akron September 2026 Thesis and Dissertation Guidelines](https://www.uakron.edu/graduate/thesis-dissertation) |
| [香港大学研究型研究生学位论文](hku-research-degree-thesis) | `apa` | [HKU Calendar 2026–2027: Regulations for Higher Degrees by Research](https://calendar.hku.hk/regulations-governing-the-format-binding-and-presentation-of-theses-for-higher-degrees-by-research/) |
| [西域研究](western-regions-studies-cn-submission) | `chicago-notes-bibliography` | [《西域研究》编辑部2026年投稿须知、论文投稿模板和期刊引文注释规定](https://xyyj.cbpt.cnki.net/portal) |
| [世界宗教文化 投稿论文](world-religious-cultures-cn-submission) | Zotero 中文样式 | [《世界宗教文化》现行投稿须知、引文注释规定及2026年第1期原刊](https://reli.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [戏剧艺术投稿](theatre-arts-cn-submission) | Zotero 中文样式 | [《戏剧艺术》稿件格式规范（2024-12-17）及2026年第5期](https://www.sta.edu.cn/f2/80/c1576a127616/page.htm) |
| [《文艺理论研究》投稿稿](theoretical-studies-in-literature-and-art-cn-submission) | `modern-language-association` | [《文艺理论研究》编辑部投稿须知](https://wyll.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《Thermal Science》投稿稿](thermal-science-vinca-en-submission) | `elsevier-with-titles` | [Thermal Science — Guidelines for Authors](https://thermalscience.rs/Guidelines) |
| [Thieme 神经外科系列期刊投稿稿](thieme-neurological-surgery-submission) | `american-medical-association` | [Thieme JNLS Part A/B/Reports Author Guidelines, November 2026 revision](https://connect.thieme.com/en/journals/journal-of-neurological-surgery-part-a/author-guidelines) |
| [汤姆森河大学硕士学位论文](thompson-rivers-masters-thesis) | `apa` | [Thompson Rivers University current Thesis Style Guide and official Appendix A samples](https://www.tru.ca/research/graduate-studies/resources-for-graduate-students/thesis-style-guide.html) |
| [天津工业大学研究生学位论文](tiangong-graduate-thesis) | `gb-t-7714-2015-numeric` | [天津工业大学研究生院正式扉页 Word；正文按校方现行撰写规范](https://yjsb.tiangong.edu.cn/2023/0519/c2713a85602/page.htm) |
| [天津工业大学高等教育自学考试本科毕业论文](tiangong-self-study-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [天津工业大学继续教育学院2026年下半年自考申请通知附件5](https://jxjy.tiangong.edu.cn/2026/0916/c7218a117524/page.htm) |
| [天津医科大学硕博学位论文](tmu-graduate-thesis) | Zotero 中文样式 | [天津医科大学研究生院答辩与学位申请相关材料及硕博学位论文模板](https://gs.tmu.edu.cn/2023/0224/c3124a63881/page.htm) |
| [天津师范大学公共管理硕士学位论文](tjnu-mpa-thesis) | `chicago-notes-bibliography` | [天津师范大学公共管理硕士（MPA）研究生学位论文撰写要求](https://mpa.tjnu.edu.cn/info/1045/1067.htm) |
| [天津市哲学社会科学规划年度项目课题论证活页](tianjin-philosophy-social-sciences-annual-project-rationale) | `gb-t-7714-2025-numeric` | [天津工业大学2026年度申报通知附件3：课题论证活页](https://www.tiangong.edu.cn/2026/0805/c8679a116716/page.htm) |
| [天津大学地球系统科学学院研究生学位论文](tju-earth-graduate-thesis) | `gb-t-7714-2015-numeric` | [天津大学地科院博士、硕士研究生学位论文统一格式的规定](https://earth.tju.edu.cn/ThesisTemplate.pdf) |
| [天津科技大学本科毕业设计（论文）](tust-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [天津科技大学普通本科生毕业设计（论文）撰写规范](https://zdh.tust.edu.cn/docs/2024-05/2a769a7ed5594227a6b24ffa97e3a7a6.pdf) |
| [天津大学本科毕业论文（设计）](tju-undergraduate-current) | `gb-t-7714-2015-numeric` | [天津大学2026届学生维护模板（按2025修订版规范）](https://github.com/OmegaAndre/TJUThesis-2026-Graduation-Bachelor/tree/6879f80f55ec252c403f18122684b875fc77a27a) |
| [西藏自治区教育科学研究课题论证活页](tibet-education-science-research-anonymous-rationale-2026) | `gb-t-7714-2015-numeric` | [2026年度西藏自治区教育科学研究课题论证活页（附件3）](https://mzxy.hebtu.edu.cn/a/2026/07/08/C269A1C22B7B49EEB0E1F854BD48AD8E.html) |
| [西藏大学硕士、博士学位论文](xzu-graduate-thesis) | `gb-t-7714-2015-numeric` | [西藏大学硕博论文 LaTeX 模板](https://gitee.com/ylxdxx/ZD-SS-template) |
| [TMLR 期刊论文](tmlr) | `apa` | [Transactions on Machine Learning Research Author Guide](https://www.jmlr.org/tmlr/author-guide.html) |
| [烟草科技投稿](tobacco-science-and-technology-cn-submission) | Zotero 中文样式 | [《烟草科技》编辑部试验、技术类写作模板（2025-08）及投稿须知](https://yckj.cbpt.cnki.net/EditorD2N/PromptPageInfo.aspx?c=3&t=v) |
| [同济大学“挑战杯”校内选拔赛论文](tongji-challenge-cup-paper) | `gb-t-7714-2015-numeric` | [同济大学2027“挑战杯”校内选拔赛现行通知与附件8](https://student-tjdi.tongji.edu.cn/detail.do?id=990) |
| [同济大学研究生学位论文](tongji-graduate-thesis) | Zotero 中文样式 | [同济大学研究生院 2025年10月学位论文写作规范与参考示例](https://gs.tongji.edu.cn/content.jsp?urltype=news.NewsContentUrl&wbnewsid=1754&wbtreeid=1063) |
| [铜陵学院本科毕业论文（设计）装订内页](tlu-undergraduate-thesis-inner-pages) | `gb-t-7714-2015-numeric` | [铜陵学院教发〔2024〕18号及2027届本科毕业论文（设计）工作通知](https://jwc.tlu.edu.cn/2024/0911/c1804a105975/page.htm) |
| [多伦多都会大学硕博学位论文](torontomu-graduate-thesis) | `apa` | [Toronto Metropolitan University Thesis, MRP and Dissertation Guidelines](https://www.torontomu.ca/content/dam/graduate/student-guide/academic-matters/dissertation-thesis-exams/Thesis_MRP_Dissertation_Guidelines-Apr-25.pdf) |
| [旅游科学](tourism-science-cn-submission) | `gb-t-7714-2015-author-date` | [《旅游科学》编辑部2026年6月3日投稿指南](https://www.geores.com.cn/lykx/CN/column/column2290.shtml) |
| [《旅游学刊》投稿稿](tourism-tribune-submission) | Zotero 中文样式 | [《旅游学刊》编辑部投稿须知](https://lyxk.cbpt.cnki.net/EditorGN/PromptPageInfo.aspx?c=1&t=v) |
| [《电工技术学报》中文论文投稿](transactions-china-electrotechnical-society-cn-submission) | Zotero 中文样式 | [中国电工技术学会《电工技术学报》论文模板与写作注意事项](https://www.cesmedia.cn/xhtml/folder/19030585-1.htm) |
| [中国造纸学报投稿](transactions-of-china-pulp-and-paper-cn-submission) | `gb-t-7714-2015-numeric` | [《中国造纸学报》刊内投稿须知及2026年第2、3期题录](https://www.cppmp.com/qikan.html) |
| [Transactions of FAMENA](transactions-of-famena-en-submission) | `ieee` | [Transactions of FAMENA official author guides and manuscript template](https://famena.fsb.hr/guides-for-authors/) |
| [《材料热处理学报》投稿稿](transactions-materials-and-heat-treatment-cn-submission) | `chinese-gb7714-2005-numeric` | [《材料热处理学报》编辑部投稿稿格式模板](https://jscl.cbpt.cnki.net/portal) |
| [《焊接学报》投稿稿](transactions-china-welding-institution-cn-submission) | `gb-t-7714-2015-numeric` | [《焊接学报》编辑部论文模板及投稿指南](https://hjxb.hwi.com.cn/hjxb/news_list.htm?column=xiazaizhongxin) |
| [《农业机械学报》中文投稿稿](transactions-csam-cn-submission) | Zotero 中文样式 | [《农业机械学报》编辑部2026论文写作模板](https://nyjxxb.ijournals.cn/uploadfile/news_images/jcsam/2026-07-02/%E8%AE%BA%E6%96%87%E5%86%99%E4%BD%9C%E6%A8%A1%E6%9D%BF%EF%BC%882026%EF%BC%89.pdf) |
| [农业工程学报研究论文投稿稿](tcsae-research-article-submission) | Zotero 中文样式 | [农业工程学报编辑部投稿须知](https://nygcxb.ijournals.cn/nygcxb/site/menus/4) |
| [Transport Problems 英文投稿稿](transport-problems-en-submission) | `ieee` | [Transport Problems — Instruction for Authors](https://portal.polsl.pl/transportproblems/en/for-authors/) |
| [Transport 投稿稿](vilniustech-transport-en-submission) | `apa` | [Transport: Guidelines for Authors and Word templates](https://journals.vilniustech.lt/index.php/Transport/guidelinesforauthors) |
| [《摩擦学学报（中英文）》中文投稿稿](tribology-cn-submission) | Zotero 中文样式 | [《摩擦学学报》2019年39卷官方投稿指南（2026年现刊及2026年转载格式互证）](https://www.sciengine.com/doi/pdf/FE5CCA896B144254862B2B09EA1796FD) |
| [政法论坛](tribune-of-political-science-and-law-cn-submission) | `chicago-notes-bibliography` | [《政法论坛》编辑部2026年投稿须知、注释规范及论文模板](https://zflt.cbpt.cnki.net/portal/journal/portal/client/index) |
| [清华大学教育研究 投稿论文](tsinghua-journal-of-education-cn-submission) | Zotero 中文样式 | [《清华大学教育研究》现行官网投稿须知（GB/T 7714—2025）](https://tje.ioe.tsinghua.edu.cn/Upload/Park/37aec0ae-a74c-4848-9948-3c78cc51ac13.docx) |
| [清华大学热科学与动力工程教育部重点实验室开放基金科研正文](tsinghua-thermal-science-open-fund-narrative) | `gb-t-7714-2015-numeric` | [热科学与动力工程教育部重点实验室2026开放基金公开通知和申请书](https://tspe.tsinghua.edu.cn/info/1038/1327.htm) |
| [清华大学研究生学位论文](tsinghua-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [清华大学研究生学位论文写作指南（2025年3月版）](https://www.dhs.tsinghua.edu.cn/wp-content/uploads/2023/12/2025032107444819.pdf) |
| [代尔夫特理工大学本科与硕士学位论文](tudelft-bsc-msc-report) | `ieee` | [TU Delft institutional gallery: TU Delft report by Novanext](https://www.overleaf.com/latex/templates/tud-report/qrntwbrqpckw) |
| [代尔夫特理工大学博士学位论文](tudelft-doctoral-dissertation) | `apa` | [TU Delft Graduate School: Doctoral Regulations and January 2026 Title Page Manuals](https://www.tudelft.nl/en/ae/research/ae-graduate-school/forms-regulations-documents) |
| [《隧道建设（中英文）》投稿稿](tunnel-construction-cn-submission) | Zotero 中文样式 | [《隧道建设（中英文）》排版模板（2026第24届两岸研讨会正式转载）](https://ctta.org/zh-TW/blogs/313) |
| [Turistica 意大利旅游期刊投稿稿件](turistica-italian-journal-of-tourism-en-submission) | `apa` | [Turistica – Italian Journal of Tourism Submission Guidelines and Official Word Templates](https://www.turistica.it/journal/index.php/turistica/about/submissions) |
| [电视研究 投稿论文](tv-research-cn-submission) | `gb-t-7714-2015-note` | [中央广播电视总台《电视研究》征稿启事（2022）；2026年第6期正式原刊首图](https://news.cctv.com/2022/04/22/ARTIlLSylRVVlTzSwtXRxIOl220422.shtml) |
| [UAI 2027 会议论文](uai-conference-2027) | `apa` | [UAI 2027 official submission instructions](https://www.auai.org/uai2027/submission_instructions) |
| [加州大学尔湾分校硕博学位论文](uc-irvine-graduate-thesis) | `apa` | [UC Irvine Libraries Thesis / Dissertation Formatting Manual (2026), September 24, 2026 update](https://guides.lib.uci.edu/gradmanual) |
| [加州大学圣迭戈分校博士／硕士学位论文](ucsd-dissertation-thesis) | `american-sociological-association` | [UC San Diego Dissertation and Thesis Formatting Manual (2025–2026)](https://grad.ucsd.edu/_files/academics/formattingmanual.pdf) |
| [英国研究与创新署 R4RI 叙事学术简历](ukri-r4ri-narrative-academic-cv) | `apa` | [UKRI official Résumé for Research and Innovation template](https://www.ukri.org/publications/resume-for-research-and-innovation-r4ri-template/) |
| [北卡罗来纳大学教堂山分校硕博学位论文](unc-chapel-hill-graduate-thesis) | `apa` | [UNC–Chapel Hill Graduate School Thesis and Dissertation Guide](https://gradschool.unc.edu/academics/thesis-diss/guide/) |
| [北卡罗来纳大学夏洛特分校硕博学位论文](unc-charlotte-dissertation-thesis) | `apa` | [UNC Charlotte ETD General Formatting Requirements, official January 2026 file](https://graduateschool.charlotte.edu/wp-content/uploads/sites/1427/2026/01/Electronic-Thesis-and-Dissertation-ETD-General-Formatting-Requirements-1.pdf) |
| [安徽建筑大学艺术学院本科毕业设计开题报告](ahjzu-art-undergraduate-design-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [02-艺术学院毕业设计开题报告模版2024](https://www.ahjzu.edu.cn/ysxy/2024/1205/c14267a246156/page.htm) |
| [合肥大学本科毕业设计（论文）](hfuu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：5.1 封面、5.2 撰写规范、5.3 模板、6.1–6.2 声明](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [芜湖学院本科毕业设计（论文）](uwh-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [芜湖学院毕业设计（论文）撰写规范2026：芜湖学院格式范例](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [合肥大学本科毕业设计（论文）开题报告](hfuu-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [合肥大学教务处实践科：1.2 毕业设计（论文）开题报告](https://www.hfuu.edu.cn/jwc/12/46/c644a4678/page.htm) |
| [芜湖学院本科毕业设计（论文）开题报告](uwh-undergraduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [芜湖学院2026年过程性材料模板：开题报告书](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [印度尼西亚大学博士后 Global Reach 研究计划书](universitas-indonesia-postdoctoral-global-reach-proposal) | `apa` | [Universitas Indonesia Postdoctoral Global Reach 2026 Batch 2, official guide, pp. 7 and 11](https://research.ui.ac.id/wp-content/uploads/sites/58/2026/09/Panduan-Postdoctoral-Global-Reach_batch-2_final.pdf) |
| [伦敦大学学院博士学位论文](ucl-doctoral-thesis) | `apa` | [UCL Doctoral School: Thesis preparation, submission and publishing](https://www.ucl.ac.uk/study/doctoral-school/regulations/essential-procedures-and-policies/thesis-preparation-submission-and-publishing) |
| [阿拉巴马大学伯明翰分校硕博学位论文](alabama-birmingham-graduate-thesis) | `apa` | [UAB Graduate School Thesis and Dissertation Format Manual and Templates](https://www.uab.edu/graduate/images/documents/resources/current_students/FormatManual.pdf) |
| [阿拉巴马大学硕士及博士学位论文](university-of-alabama-graduate-thesis) | `apa` | [University of Alabama Graduate School Thesis and Dissertation Formatting Checklist and annotated sample](https://graduate.ua.edu/students/thesis-and-dissertation/) |
| [阿拉斯加大学费尔班克斯分校学位论文（专著式）](uaf-dissertation-thesis) | `apa` | [UAF Graduate School AY 2026–27 Monograph Style official sample](https://www.uaf.edu/gradschool/current-students/formatting/monograph-template-26-27.pdf) |
| [波恩大学跨学科研究加速器项目申请书](uni-bonn-transdisciplinary-research-accelerator-proposal-2027) | `apa` | [2027 Transdisciplinary Research Accelerator call and official application template](https://www.uni-bonn.de/en/research-and-teaching/research-profile/transdisciplinary-research-areas/ctb_call) |
| [英属哥伦比亚大学奥肯那根校区学位论文](ubc-okanagan-graduate-thesis) | `harvard-cite-them-right` | [UBC Okanagan College of Graduate Studies, Thesis Preparation and Committee Recommendation Form](https://gradstudies.ok.ubc.ca/academics/thesis-and-dissertation/preparation/) |
| [英属哥伦比亚大学温哥华校区研究生学位论文](ubc-vancouver-graduate-thesis) | `apa` | [UBC Vancouver current Graduate and Postdoctoral Studies formatting; Sample Thesis V4, 27 March 2026](https://www.grad.ubc.ca/current-students/dissertation-thesis-preparation/formatting-requirements) |
| [卡尔加里大学硕博学位论文](ucalgary-graduate-thesis) | `apa` | [University of Calgary Thesis Formatting Guidelines](https://grad.ucalgary.ca/sites/default/files/teams/3/Thesis%20Formatting%20Guidelines_05-12-2023.pdf) |
| [加州大学伯克利分校博士学位论文](berkeley-doctoral-dissertation) | `apa` | [Berkeley Graduate Division Dissertation Writing and Filing, official standard, DE and joint examples](https://grad.berkeley.edu/academics/degree-progress/dissertation/) |
| [剑桥大学研究学位论文（电子版）](cambridge-pgr-thesis) | `apa` | [Cambridge Students Research Degree Thesis Submission Checklist, March 2026](https://www.cambridgestudents.cam.ac.uk/files/pgr_thesis_submission_checklist.pdf) |
| [中国科学院大学研究生学位论文](ucas-graduate) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学院大学研究生学位论文模板（2024年10月更新）](https://edu.iphy.ac.cn/?id=46742&q=moredetail) |
| [中国科学院大学本科毕业论文（设计）](ucas-undergraduate) | `china-national-standard-gb-t-7714-2015-numeric` | [本科部毕业论文（设计）撰写规范指导意见（2023年10月修订）](https://bkjy.ucas.ac.cn/index.php/jyjx/pyhj/3943-2018-03-16-03-03-31) |
| [辛辛那提大学硕士及博士学位论文](university-of-cincinnati-graduate-thesis) | `apa` | [University of Cincinnati Graduate College ETD Page Order and Formatting Guidelines](https://www.grad.uc.edu/student-life/etd/page-order.html) |
| [康涅狄格大学硕博学位论文](uconn-graduate-thesis) | `apa` | [University of Connecticut Office of the Registrar — Digital Accessibility Standards and July 2026 samples](https://registrar.uconn.edu/graduation/digital-accessibility-standards/) |
| [特拉华大学硕博学位论文](university-of-delaware-graduate-thesis) | `apa` | [University of Delaware Thesis and Dissertation Manual, January 2026](https://www.udel.edu/content/dam/udelImages/grad-college/graduate-college-pdfs/UD-Thesis-Manual-1-21.pdf) |
| [丹佛大学硕士及博士学位论文](denver-graduate-thesis) | `apa` | [University of Denver Graduate Education Formatting Guidelines and 2026 Template](https://www.du.edu/graduate-education/current-student-resources/dissertation-thesis-information/formatting-dissertation-or-thesis) |
| [爱丁堡大学研究型学位论文](edinburgh-pgr-thesis) | `apa` | [University of Edinburgh Postgraduate Research Thesis Guidance, effective 1 August 2026](https://registryservices.ed.ac.uk/sites/default/files/2026-08/Postgraduate%20Research%20Thesis%20Guidance.pdf) |
| [电子科技大学研究生学位论文](uestc-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [电子科技大学研究生院《研究生学位论文撰写规范》与四类封面原件](https://gr.uestc.edu.cn/xiazai/114/3917) |
| [佐治亚大学硕博学位论文](university-of-georgia-graduate-thesis) | `apa` | [University of Georgia Graduate School August 2025 Style Manual and October 2026 Word templates](https://grad.uga.edu/wp-content/uploads/2025/08/theses_and_dissertations-STYLE-GUIDE_2025.pdf) |
| [圭尔夫大学硕博学位论文](guelph-graduate-thesis) | `apa` | [University of Guelph Preparation of Your Thesis](https://graduatestudies.uoguelph.ca/current-students/preparation-your-thesis) |
| [伊利诺伊大学芝加哥分校硕博学位论文](uic-graduate-thesis) | `apa` | [UIC Graduate College current online Thesis Manual and Electronic Thesis and Dissertation Format, checked 2026-12-22; official title-page samples A–D](https://grad.uic.edu/academic-support/thesis/thesis-manual/) |
| [伊利诺伊大学厄巴纳－香槟分校研究生学位论文](illinois-graduate-thesis) | `apa` | [Graduate College: Thesis Format Requirements](https://grad.illinois.edu/academics/thesis-dissertation/format-requirements) |
| [对外经济贸易大学研究生学位论文](uibe-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学研究生学位论文写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/36d2c42e7c0b43d4b137ddcce50fb47c.htm) |
| [对外经济贸易大学本科毕业论文（设计）](uibe-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [对外经济贸易大学本科毕业论文（设计）写作规范](https://xxgk.uibe.edu.cn/xfjs/xfjs2/xzgfzd/c41a7d0cc7964a1c9416a67598a4d653.htm) |
| [爱荷华大学硕博学位论文](university-of-iowa-graduate-thesis) | `apa` | [University of Iowa Graduate College Readability Standards, fall 2026; official August 2026 Word templates](https://grad.uiowa.edu/academics/thesis-and-dissertation/readability-standards-thesis-and-dissertation) |
| [济南大学成人高等教育本科毕业论文](ujn-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [济南大学成人高等教育本科生毕业论文（设计）撰写规范](https://sce.ujn.edu.cn/info/1014/1293.htm) |
| [堪萨斯大学劳伦斯校区硕博学位论文（APA）](university-of-kansas-lawrence-thesis-apa) | `apa` | [University of Kansas ETD Formatting Requirements and KU Lawrence APA 7 template](https://graduate.ku.edu/sites/graduate/files/files/ETD%20Forms/ETD%20Guidelines_2025%20Final.pdf) |
| [路易斯安那大学拉斐特分校学位论文](ul-lafayette-graduate-thesis) | `apa` | [University of Louisiana at Lafayette Fall 2026 Graduate School Guidelines](https://louisiana.edu/sites/default/files/2026-09/Guidelines%20for%20the%20Preparation%20and%20Submission%20of%20Theses%2C%20Dissertations%2C%20and%20Synthesis%20Projects%20%281%29.pdf) |
| [路易维尔大学学位论文](university-of-louisville-graduate-thesis) | `apa` | [University of Louisville Thesis and Dissertation Guidelines, current graduate school revision](https://graduate.louisville.edu/faculty-staff-resources/policies-procedures/thesis-and-dissertation-advising) |
| [澳门大学博士学位论文（英文）](um-doctoral-thesis-en) | `apa` | [UM Graduate School Doctoral Thesis Format r02](https://grs.um.edu.mo/wp-content/uploads/Guidelines-Governing-the-Format-of-PhD-Theses-Final.pdf) |
| [缅因大学硕博学位论文](umaine-graduate-thesis) | `apa` | [University of Maine Graduate School thesis and dissertation resources](https://umaine.edu/graduate/students/progress/thesis-resources/) |
| [曼彻斯特大学 PGR 研究型学位论文](manchester-pgr-thesis) | `apa` | [University of Manchester Presentation of Theses Policy, March 2026 §§6–9](https://documents.manchester.ac.uk/display.aspx?DocID=7420) |
| [曼尼托巴大学硕博学位论文及硕士实践报告](umanitoba-graduate-thesis) | `apa` | [University of Manitoba Format Your Thesis or Practicum](https://www.umanitoba.ca/graduate-studies/student-experience/thesis-and-practicum/format-your-thesis-or-practicum) |
| [曼尼托巴大学护理与健康研究中心基金申请正文](umanitoba-mcnhr-research-grant-proposal) | `vancouver` | [University of Manitoba MCNHR current research funding opportunities and proposal guidelines](https://www.umanitoba.ca/nursing/research/manitoba-centre-nursing-and-health-research-mcnhr/research-funding-opportunities) |
| [马里兰大学帕克分校硕博学位论文](umd-college-park-graduate-thesis) | `apa` | [University of Maryland Graduate School ETD Style Guide 2025](https://gradschool.umd.edu/sites/default/files/2026-01/ETDStyleGuide2025.pdf) |
| [马萨诸塞大学阿默斯特分校硕博学位论文](umass-amherst-graduate-thesis) | `apa` | [UMass Amherst Graduate School thesis and dissertation guidelines](https://www.umass.edu/graduate/documents/guidelines-masters-theses-and-doctoral-dissertations) |
| [马萨诸塞大学达特茅斯分校学位论文](umass-dartmouth-graduate-thesis) | `harvard-cite-them-right` | [UMass Dartmouth Graduate Studies Electronic Thesis Submission and Word Templates](https://www.umassd.edu/graduate/student-resources/research/submission/) |
| [墨尔本大学研究型研究生学位论文](unimelb-research-thesis) | `apa` | [Preparation of Graduate Research Theses Process](https://gradresearch.unimelb.edu.au/processes/preparation-of-graduate-research-theses) |
| [孟菲斯大学学位论文](university-of-memphis-graduate-thesis) | `apa` | [University of Memphis Thesis and Dissertation Preparation](https://www.memphis.edu/graduateschool/current_students/td-prep.php) |
| [密歇根大学 Rackham 音乐创作博士学位论文](michigan-rackham-dma-composition) | `apa` | [Rackham Graduate School: D.M.A. Formatting Guidelines](https://rackham.umich.edu/wp-content/uploads/2022/11/dma-formatting-guidelines.pdf) |
| [密歇根大学 Rackham 博士学位论文](michigan-rackham-dissertation) | `apa` | [Rackham Graduate School: Doctoral Dissertation Formatting Guidelines](https://rackham.umich.edu/navigating-your-degree/formatting-guidelines/) |
| [密西西比大学硕士及博士学位论文](university-of-mississippi-graduate-thesis) | `apa` | [University of Mississippi Graduate School Thesis and Dissertation Preparation](https://gradschool.olemiss.edu/academics-and-admissions/current-students/thesis-and-dissertation-preparation/) |
| [密苏里大学哥伦比亚分校学位论文](university-of-missouri-graduate-thesis) | `apa` | [University of Missouri Graduate School - Formatting Your Thesis or Dissertation](https://gradschool.missouri.edu/academics/thesis-dissertation/formatting-guidelines/) |
| [密苏里大学圣路易斯分校 Extension Faculty Innovation Fund 研究计划书](umsl-extension-faculty-innovation-fund-research-proposal) | `apa` | [University of Missouri–St. Louis Creating Whole Communities, Extension Faculty Innovation Fund 2026 application requirements](https://www.umsl.edu/recd/ecd/community-development/cwc/research/extension-funds.html) |
| [密苏里大学圣路易斯分校硕士及博士学位论文](umsl-graduate-thesis) | `apa` | [UMSL Graduate School Dissertation Formatting Procedures](https://www.umsl.edu/gradschool/currentstudents/dissertation.html) |
| [内布拉斯加大学林肯分校硕士及博士学位论文](university-of-nebraska-lincoln-graduate-thesis) | `apa` | [University of Nebraska–Lincoln Graduate Studies: Formatting a Thesis or Dissertation](https://graduate.unl.edu/preparing-thesis-or-dissertation/format/) |
| [内华达大学拉斯维加斯分校学位论文](unlv-graduate-thesis) | `apa` | [University of Nevada, Las Vegas Graduate College Thesis and Dissertation Guidelines](https://www.unlv.edu/graduatecollege/thesis) |
| [内华达大学里诺分校硕博学位论文](university-of-nevada-reno-graduate-thesis) | `apa` | [University of Nevada, Reno Graduate School Thesis and Doctoral Filing Guidelines](https://www.unr.edu/grad/current-students/filing-guidelines) |
| [新不伦瑞克大学硕博学位论文](unb-graduate-thesis) | `apa` | [University of New Brunswick Graduate Thesis and Dissertation format guidelines](https://www.unb.ca/gradstudies/current/resources/regulations-and-guidelines/thesis_preparation.html) |
| [新墨西哥大学博士／硕士学位论文](unm-dissertation-thesis) | `apa` | [University of New Mexico Graduate Studies Thesis and Dissertation Formatting Guidelines](https://grad.unm.edu/degree-completion/thesis-dissertations/guidelines_thesis_dissertation_formatting.html) |
| [北德克萨斯大学传统硕博学位论文](university-of-north-texas-graduate-thesis) | `apa` | [UNT Thesis and Dissertation Handbook](https://www.unt.edu/graduate/files_images/etd-handbook.pdf) |
| [北爱荷华大学学位论文](university-of-northern-iowa-graduate-thesis) | `apa` | [University of Northern Iowa Thesis and Dissertation Manual, Revised May 2026](https://guides.lib.uni.edu/ld.php?content_id=85036209) |
| [俄克拉荷马大学硕博学位论文](university-of-oklahoma-graduate-thesis) | `apa` | [University of Oklahoma Graduate College Thesis/Dissertation Instruction Packet, October 2026](https://www.ou.edu/content/dam/gradcollege/docs/gc-thesis-dissertation-instruction-packet.pdf) |
| [俄勒冈大学硕博学位论文](uo-dissertation-thesis) | `apa` | [University of Oregon Thesis and Dissertation Style and Policy Manual, Revised December 2023](https://graduatestudies.uoregon.edu/sites/default/files/2023-07/2023-style-manual.pdf) |
| [渥太华大学外科系科研基金申请书](uottawa-surgery-research-grant-proposal) | `apa` | [University of Ottawa Department of Surgery — Big Data and Surgical Seed Grant submission templates](https://www.uottawa.ca/faculty-medicine/surgery/research/grants) |
| [匹兹堡大学马斯卡罗可持续创新中心种子基金申请书](university-of-pittsburgh-mcsi-research-seed-grant-proposal) | `apa` | [University of Pittsburgh MCSI 2027 research seed funding call](https://www.sustainabilityinstitute.pitt.edu/sites/default/files/2026-12/MCSI_2027_Funding_Call%20FINAL%2012%202026.pdf) |
| [昆士兰大学研究型学位论文](uq-hdr-thesis) | `apa` | [UQ Thesis Preliminary Pages and current format rules](https://my.uq.edu.au/node/1707/5) |
| [里贾纳大学硕博学位论文](uregina-graduate-thesis) | `apa` | [University of Regina current thesis writing guidelines, official Word sample and title pages](https://www.uregina.ca/graduate-studies-research/thesis-project-prac/writing.html) |
| [罗德岛大学学位论文](university-of-rhode-island-graduate-thesis) | `harvard-cite-them-right` | [University of Rhode Island Graduate School Thesis and Dissertation Formatting Guidelines](https://web.uri.edu/graduate-school/academics/thesis-dissertation/formatting/) |
| [萨斯喀彻温大学硕博学位论文](usask-graduate-thesis) | `apa` | [University of Saskatchewan Academic Policies and Thesis Requirements](https://cgps.usask.ca/policy-and-procedure/Academics/program-progression.php) |
| [北京科技大学优秀本科毕业设计（论文）摘要](ustb-undergraduate-excellent-thesis-summary) | `gb-t-7714-2015-numeric` | [北京科技大学教务处优秀本科毕业设计（论文）评选通知附件5](https://jwc.ustb.edu.cn/tztg/a2eda635375a459bbd877111a815cc1d.htm) |
| [北京科技大学本科生毕业设计（论文）选题报告](ustb-undergraduate-topic-report) | `gb-t-7714-2015-numeric` | [教务处选题报告样板页汇集（正式打印样）](https://jwc.ustb.edu.cn/fylm/xs/pyfahkcsz/bysh/xgxzc/e799336511254ffca8f0da2ce15711c4.htm) |
| [中国科学技术大学研究生学位论文](ustc-graduate-thesis-2026) | Zotero 中文样式 | [中国科学技术大学研究生院官方写作模板](https://gradschool.ustc.edu.cn/column/190) |
| [中国科学技术大学本科毕业论文（设计）](ustc-undergraduate-2026) | `china-national-standard-gb-t-7714-2015-numeric` | [中国科学技术大学本科毕业论文（设计）](https://www.teach.ustc.edu.cn/?attachment_id=13867) |
| [中国科学技术大学本科毕业论文（设计）开题任务书](ustc-undergraduate-opening-task) | `gb-t-7714-2015-numeric` | [中国科学技术大学教务处2027届本科开题通知附件1](https://www.teach.ustc.edu.cn/notice/notice-teaching/20535.html) |
| [上海理工大学研究生学位论文开题报告](usst-graduate-thesis-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [上海理工大学研究生学位论文开题报告原表](https://sea.usst.edu.cn/_upload/article/files/3e/64/006228ee4901a9709b4b9b53798f/c2eb524f-814f-485c-8d12-66ff219a9f9e.pdf) |
| [上海理工大学专业硕士学位论文](usst-professional-masters-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学专业学位教育中心：学位论文格式要求](https://pdec.usst.edu.cn/2026/0916/c17295a370602/page.htm) |
| [上海理工大学本科毕业论文（设计）](usst-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [上海理工大学本科毕业论文（设计）撰写规范及样本](https://chxy.usst.edu.cn/2026/0312/c17378a357249/page.htm) |
| [南佛罗里达大学硕博学位论文](usf-dissertation-thesis) | `apa` | [USF OGS ETD Formatting Requirements and Spring 2026 Word Template](https://www.usf.edu/graduate-studies/students/electronic-thesis-dissertation/etd-formatting-requirements/index.aspx) |
| [悉尼大学研究型学位论文（送审稿）](sydney-hdr-thesis-exam) | `apa` | [University of Sydney – Preparing your thesis](https://www.sydney.edu.au/research/graduate-research/current-students/thesis-and-examination/preparing-your-thesis.html) |
| [田纳西大学诺克斯维尔分校硕博学位论文](tennessee-knoxville-graduate-thesis) | `apa` | [UT Knoxville Guide to the Preparation of Theses and Dissertations, 2026–27](https://gradschool.utk.edu/documents/2023/07/preparation-guide-for-theses-and-dissertations.pdf/) |
| [得克萨斯大学埃尔帕索分校硕博学位论文](utep-graduate-thesis) | `apa` | [University of Texas at El Paso 2026 Thesis and Dissertation Guide](https://www.utep.edu/graduate/future-students/td%20format_2026.pdf) |
| [东京大学公共政策大学院博士学位论文](utokyo-graspp-doctoral-thesis) | `chicago-author-date` | [The University of Tokyo GraSPP: AY2026 Guidelines for Thesis Submission](https://www.pp.u-tokyo.ac.jp/en/current-students/courses-grading/for-phd/) |
| [托莱多大学硕博学位论文](university-of-toledo-graduate-thesis) | `apa` | [University of Toledo Thesis and Dissertation Preparation and official Word templates](https://www.utoledo.edu/graduate/success-center/etd.html) |
| [多伦多大学研究生学位论文](utoronto-sgs-thesis) | `apa` | [University of Toronto SGS Producing Your Thesis and official Word template](https://www.sgs.utoronto.ca/current-students/program-completion/producing-your-thesis/) |
| [犹他大学硕博学位论文](utah-graduate-thesis) | `apa` | [University of Utah Thesis Handbook & Word Template v13 (February 2026)](https://gradschool.utah.edu/thesis/templates-guides-samples/index.php) |
| [佛蒙特大学硕博学位论文](uvm-graduate-thesis) | `apa` | [University of Vermont Graduate College Thesis/Dissertation Template and ETD Guidelines](https://www.uvm.edu/graduate/academic-resources) |
| [温莎大学硕博学位论文及硕士研究报告](windsor-graduate-thesis) | `apa` | [University of Windsor thesis formatting instructions](https://www.uwindsor.ca/graduate-studies/2999/formatting-template-how-prepare) |
| [威斯康星大学密尔沃基分校学位论文](university-of-wisconsin-milwaukee-graduate-thesis) | `apa` | [Master's Thesis and Doctoral Dissertation Format Requirements, December 2026](https://uwm.edu/graduateschool/wp-content/uploads/sites/646/2024/12/Thesis-Dissertation-Formatting-Booklet-12.2026.docx) |
| [苏黎世大学 Candoc／Postdoc 基金研究计划书](uzh-candoc-postdoc-grant-research-proposal) | `american-sociological-association` | [UZH Candoc Grant 2027 and Postdoc Grant 2027 Guidelines §5.1](https://www.research.uzh.ch/dam/jcr%3A6621936e-e276-4d84-9560-c47689ecbb2f/UZH%20Candoc%20Grant%20WL_2027_en.pdf) |
| [新南威尔士大学研究型学位论文](unsw-hdr-thesis) | `apa` | [UNSW Thesis Format Guide – 3 August 2026](https://www.unsw.edu.au/content/dam/pdfs/research/higher-degree-research/thesis-format-guide.pdf) |
| [中国石油大学（华东）海洋与空间信息学院本科毕业设计（论文）开题报告](upc-east-ocean-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [2027届工作通知附件2 Word原样](https://ocean.upc.edu.cn/2026/1201/c15098a509512/page.htm) |
| [《铀矿冶》投稿稿](uranium-mining-and-metallurgy-cn-submission) | `gb-t-7714-2025-numeric` | [《铀矿冶》编辑部正式投稿稿模板](https://ykyi.cbpt.cnki.net/portal/journal/portal/client/news/72fbe4ad3a8020dd868bee65b6d7e470) |
| [《城市轨道交通研究》投稿稿](urban-mass-transit-cn-submission) | `gb-t-7714-2015-numeric` | [同济大学《城市轨道交通研究》文稿格式要求](https://umt1998.tongji.edu.cn/download-center) |
| [《城市规划学刊》投稿稿](urban-planning-forum-cn-submission) | Zotero 中文样式 | [《城市规划学刊》投稿注意事项](https://upforum.wupen.org/Data/List/zysx) |
| [《国际城市规划》投稿稿](urban-planning-international-cn-submission) | `gb-t-7714-2015-numeric` | [《国际城市规划》编辑部：投稿须知](https://www.upi-planning.org.cn/Articles/Submission.aspx?ID=1091&ParentID=111124044522687&mid=111124044522687) |
| [城市问题投稿论文](urban-problems-cn-submission) | Zotero 中文样式 | [编辑部当前官方下载《城市问题》投稿模板（2023-05-11修订）](https://cswt.bass.org.cn/CN/item/downloadFile.do?uuid=cc56d04ffe134abe9a68589cbd8ac6a4) |
| [USENIX 通用双栏论文](usenix-conference-paper) | `springer-lecture-notes-in-computer-science-alphabetical` | [USENIX Conference Paper Templates and USENIX Security 2027 Author Kit](https://www.usenix.org/conferences/author-resources/paper-templates) |
| [北京科技大学硕士与博士学位论文](ustb-graduate-thesis) | `gb-t-7714-2015-numeric` | [北京科技大学研究生院学位论文模板与撰写规范](https://gs.ustb.edu.cn/index.php/cms/item-view-id-3319.shtml) |
| [北京科技大学文法学院硕士学位论文](ustb-humanities-law-masters-thesis) | Zotero 中文样式 | [北京科技大学文法学院硕士学位论文模板](https://wenfa.ustb.edu.cn/xzzx/zlxz/e69768507b794e628aa4868ab77a6bf8.htm) |
| [北京科技大学本科毕业设计（论文）](ustb-regular-undergraduate) | `gb-t-7714-2015-numeric` | [北京科技大学教务处当届毕业设计（论文）工作通知](https://jwc.ustb.edu.cn/tztg/dc78f7df29194c67b9c96e6b82562a2b.htm) |
| [中国科学技术大学学术学位开题报告](ustc-academic-degree-proposal) | `gb-t-7714-2015-numeric` | [中国科学技术大学研究生院学术学位开题报告样表、评审表](https://gradschool.ustc.edu.cn/article/3133) |
| [中国科学技术大学先进技术研究院专业硕士开题报告](ustc-iat-professional-proposal) | `gb-t-7714-2015-numeric` | [先进技术研究院2026年秋季开题通知及附件1](https://iat.ustc.edu.cn/iat/x198/20261030/8164.html) |
| [德克萨斯大学阿灵顿分校硕博学位论文](ut-arlington-graduate-thesis) | `apa` | [UT Arlington Graduate School Monograph Manual](https://resources.uta.edu/gradschool/advisors/thesis-and-dissertation-forms.php) |
| [得克萨斯大学达拉斯分校跨学科研究种子基金申请书](ut-dallas-spire-interdisciplinary-research-proposal) | `apa` | [UT Dallas SPIRe 2027 official proposal guidance](https://research.utdallas.edu/grants-contracts/internal-funding/seed-program-for-interdisciplinary-research) |
| [得克萨斯大学达拉斯分校硕士及博士学位论文（APA）](ut-dallas-graduate-thesis) | `apa` | [UT Dallas OGE Dissertation and Thesis Formatting Guide and June 2026 Sample Pages](https://graduate.utdallas.edu/new-and-current-students/dissertation-and-thesis/formatting-guide/) |
| [德克萨斯大学圣安东尼奥分校硕博学位论文](ut-san-antonio-graduate-thesis) | `apa` | [University of Texas at San Antonio Thesis and Dissertation formatting guidelines](https://graduateschool.utsa.edu/gps/formatting-requirements.html) |
| [东京大学驹场综合文化研究科 GPEAK 博士论文](utokyo-komaba-gpeak-doctoral) | `apa` | [UTokyo Komaba GPEAK 2026A Dissertation Guidelines and First Page](https://www.c.u-tokyo.ac.jp/eng_site/graduate/thesis/doctor/) |
| [弗吉尼亚大学环境研究所 Spark 种子基金申请书](uva-environmental-institute-spark-grant-proposal) | `apa` | [UVA Environmental Institute Spark Grant official application instructions, 2027 funding round](https://environment.virginia.edu/spark-grants) |
| [威斯康星大学拉克罗斯分校教师科研基金申请正文](uw-la-crosse-faculty-research-grant-proposal-narrative) | `apa` | [UW–La Crosse Faculty Research Grants official narrative and current guidelines](https://www.uwlax.edu/grants/faculty-research-grants/) |
| [Villum 基金会 Experiment 研究计划书](villum-experiment-research-proposal) | `apa` | [Villum Experiment 2027 — Proposal guidelines and independent anonymous full proposal](https://villumfonden.dk/sites/default/files/group/field_downloads/c_proposal_guidelines_2027_1.pdf) |
| [弗吉尼亚理工大学硕博学位论文](virginia-tech-graduate-thesis) | `apa` | [Virginia Tech Graduate School Title II ETD Front Matter Template, September 2026](https://vtechworks.lib.vt.edu/items/2cdbb115-639b-483a-99ec-270771f3f1fb) |
| [华盛顿州立大学 Big Ideas 研究计划书](washington-state-big-ideas-research-proposal) | `apa` | [Washington State University President’s Big Ideas Initiative FY27 Track 2 and Track 3 proposal instructions](https://research.wsu.edu/advancement/funding/internal/big-ideas-initiative/track-2/) |
| [《给水排水》论文投稿](water-and-wastewater-engineering-cn-submission) | `gb-t-7714-2015-numeric` | [《给水排水》官网论文模板](https://jzjs.build.com.cn/WKA/WebPublication/wkTextContent.aspx?navigationContentID=6f928c30-05ab-48c6-974d-e52d61675f5b) |
| [《净水技术》投稿稿](water-treatment-technology-cn-submission) | `chinese-gb7714-2005-numeric` | [《净水技术》编辑部投稿规范与模板](https://www.jsjs1982.com/portal/page/index.html?id=12) |
| [《水利水电技术（中英文）》投稿稿](water-resources-and-hydropower-engineering-cn-submission) | `chinese-gb7714-2005-numeric` | [《水利水电技术（中英文）》编辑部现行投稿体例与模板](https://sjwj.cbpt.cnki.net/portal) |
| [《水资源保护》中文投稿稿](water-resources-protection-cn-submission) | Zotero 中文样式 | [河海大学期刊部《水资源保护》投稿须知](https://jour.hhu.edu.cn/szybh/site/menus/20261217220437001) |
| [《节水灌溉》中文投稿稿](water-saving-irrigation-cn-submission) | `gb-t-7714-2015-numeric` | [《节水灌溉》编辑部论文格式模板](https://irrigate.whu.edu.cn/jsgg/CN/column/column7.shtml) |
| [武汉东湖学院学生实习报告](wdu-student-internship-report) | `gb-t-7714-2015-numeric` | [武汉东湖学院教务处：《实习教学管理规定》附表6](https://www.wdu.edu.cn/gljg/jwc/gzzd/202604/P020260409589843852308.pdf#page=27) |
| [潍坊工程职业学院教师教育学院毕业论文](wfec-teacher-education-vocational-thesis) | `gb-t-7714-2015-numeric` | [潍坊工程职业学院教师教育学院毕业论文撰写规范及附页封面](https://xqjy.wfec.edu.cn/info/1070/3522.htm) |
| [潍坊学院计算机与人工智能学院课程设计报告](wfu-cs-course-design-report) | `gb-t-7714-2015-numeric` | [潍坊学院计算机与人工智能学院实践环节：课程设计报告](https://cs.wfu.edu.cn/2025/0606/c5420a243845/page.htm) |
| [潍坊学院计算机与人工智能学院毕业实习报告](wfu-cs-undergraduate-graduation-internship-report) | `gb-t-7714-2015-numeric` | [潍坊学院计算机与人工智能学院实践环节报告模板：毕业实习报告](https://cs.wfu.edu.cn/2025/0606/c5420a243845/page.htm) |
| [Wellcome Open Research 投稿稿](wellcome-open-research-submission) | `f1000research` | [Wellcome Open Research current Article Guidelines and Word Article Template (2026-12-23)](https://wellcomeopenresearch-files.f1000.com/resources/Wellcome_Open_Research_Article_Template.docx) |
| [文献](philological-studies-wenxian-cn-submission) | Zotero 中文样式 | [国家图书馆《文献》杂志稿约](https://www.nlc.cn/pcab/zx/xw/20250915_2647928.shtml) |
| [温州商学院金融贸易学院专科毕业实习报告（设计）](wzbc-finance-associate-internship-design) | `gb-t-7714-2015-numeric` | [金融贸易学院专科实习附件10参考模版及附件11撰写标准](https://szjj.wzbc.edu.cn/Art/Art_2435/Art_2435_134266.aspx) |
| [温州医科大学研究生学位论文](wmu-graduate-thesis) | `gb-t-7714-2015-numeric` | [温州医科大学研究生学位论文编排及打印格式要求](https://yjsy.wmu.edu.cn/info/3731/162844.htm) |
| [温州理工学院本科毕业设计（论文）文献综述](wzut-2027-undergraduate-literature-review) | `gb-t-7714-2015-numeric` | [温州理工学院2027届本科毕业设计（论文）工作手册 · C-2](https://civil.wzut.edu.cn/art/art_222/art_119858.html) |
| [温州理工学院本科毕业设计（论文）任务书](wzut-2027-undergraduate-thesis-assignment) | `gb-t-7714-2015-numeric` | [温州理工学院2027届本科毕业设计（论文）工作手册附件3 B-1](https://civil.wzut.edu.cn/art/art_222/art_119858.html) |
| [温州理工学院本科毕业设计（论文）开题报告](wzut-2027-undergraduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [温州理工学院2027届本科毕业设计（论文）工作手册 · C-1](https://civil.wzut.edu.cn/art/art_222/art_119858.html) |
| [华西口腔医学杂志投稿论文](west-china-journal-of-stomatology-cn-submission) | Zotero 中文样式 | [《华西口腔医学杂志》现行作者须知](https://journal06.magtech.org.cn/Journalx_hxkqyx/basicinfo/viewHtmlFile.action?id=8) |
| [西德克萨斯农工大学硕博士学位论文](west-texas-am-graduate-thesis) | `apa` | [West Texas A&M Graduate School Thesis Guide, August 2026; Dissertation Guide, January 2017 (currently linked)](https://www.wtamu.edu/academics/graduate-school/graduate-forms.html) |
| [西伊利诺伊大学研究委员会基金申请正文](western-illinois-urc-grant-project-narrative) | `apa` | [Western Illinois University URC FY26 Grant Guidelines (latest linked guideline)](https://www.wiu.edu/sponsored_projects/urc/FY26_URC-Guidelines-Updated.pdf) |
| [西肯塔基大学学位论文](western-kentucky-graduate-thesis) | `apa` | [WKU Graduate School Thesis Resources](https://www.wku.edu/graduate/students/thesis/index.php) |
| [西安大略大学博士／硕士学位论文](western-university-graduate-thesis) | `apa` | [Western University Senate — Procedure for Thesis Formats and Content, effective June 5, 2026](https://www.uwo.ca/univsec/pdf/academic_policies/grad_postdoc/thesis_procedures_format.pdf) |
| [西华盛顿大学硕博士学位论文](western-washington-thesis) | `apa` | [WWU Graduate School thesis information and official v2026 Word template](https://gradschool.wwu.edu/thesis-information) |
| [西湖大学博士学位论文](westlake-doctoral-thesis) | `gb-t-7714-2015-numeric` | [西湖大学学位论文 LaTeX 模板 WestlakeThesis](https://ctan.org/pkg/westlakethesis) |
| [惠顿学院科学实验报告](wheaton-science-lab-report) | `apa` | [Wheaton College Writing Center: Lab Report in the Sciences](https://www.wheaton.edu/academics/services/writing-center/writing-resources/lab-report-in-the-sciences) |
| [武汉大学极地环境监测与公共治理重点实验室开放基金科研正文](whu-polar-monitoring-public-governance-open-fund-narrative) | `gb-t-7714-2015-numeric` | [武汉大学极地环境监测与公共治理教育部重点实验室2027开放基金指南及Word附件](https://pole.whu.edu.cn/cn/news/140065.html) |
| [Wiley PDF Design 单栏投稿稿](wiley-pdf-design-single) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [Wiley PDF Design 双栏投稿稿](wiley-pdf-design-double) | `ieee` | [Wiley New Journal Design download and 2026 PDF Design author guide](https://authorservices.wiley.com/author-resources/Journal-Authors/Prepare/new-journal-design.html) |
| [毛纺科技投稿论文](wool-textile-journal-cn-submission) | Zotero 中文样式 | [中国纺织工程学会2026年5月7日第43届毛纺年会正式附件（由《毛纺科技》论文模板拼接）](https://www.ctes.com.cn/ZYTZ/art/2026/art_a10c8629ba9a4360b1920d42abb7b1bf.html) |
| [《世界农业》投稿稿](world-agriculture-cn-submission) | `china-national-standard-gb-t-7714-2025-numeric` | [《世界农业》编辑部现行投稿体例与模板](https://sjny.cbpt.cnki.net/portal) |
| [世界建筑](world-architecture-cn-submission) | `gb-t-7714-2015-numeric` | [《世界建筑》编辑部2026年论文模板](https://publishmedia.cbpt.cnki.net/portal/minio/webs/sjzj/media/web/2026/03/30/%E4%B8%96%E7%95%8C%E5%BB%BA%E7%AD%91%E8%AE%BA%E6%96%87%E6%A8%A1%E6%9D%BF-20260330.docx) |
| [《世界经济文汇》投稿稿](world-economic-papers-cn-submission) | Zotero 中文样式 | [《世界经济文汇》官方投稿系统投稿须知及2026年第4期真实首页](https://journal06.magtech.org.cn/Journalx_wrp/basicinfo/viewHtmlFile.action?id=8) |
| [世界经济与政治 投稿论文](world-economics-and-politics-cn-submission) | Zotero 中文样式 | [《世界经济与政治》编辑部引文注释规范（2019年第4期，中山大学2024附件）；2022投稿指南；2026年第11期正式版式](https://sir.sysu.edu.cn/article/83) |
| [世界经济研究 投稿论文](world-economy-studies-cn-submission) | Zotero 中文样式 | [《世界经济研究》现行官网投稿须知及2026年第5、9期刊文](https://jing.cbpt.cnki.net/portal/journal/portal/client/news/jing_98b47930-5e45-4f40-8d24-47949651169e) |
| [世界哲学投稿论文](world-philosophy-cn-submission) | Zotero 中文样式 | [《世界哲学》2020来稿须知及2025年第3期、2026年第1期刊文](https://www.ncpssd.org/journal/details.aspx?gch=80458A&langType=1&nav=1) |
| [《世界地理研究》中文投稿稿](world-regional-studies-cn-submission) | Zotero 中文样式 | [《世界地理研究》编辑部官方论文撰写要求及格式](https://sjdlyj.ecnu.edu.cn/fileup/1004-9479/ITEM/20260121160645.doc) |
| [伍斯特理工学院校长催化科研种子基金申请书](wpi-presidents-catalyst-research-seed-proposal) | `apa` | [WPI Internal Grant Programs: 2026 President’s Catalyst Research Seed Grant Program](https://www.wpi.edu/offices/vice-provost-research/internal-grant-programs) |
| [莱特州立大学硕士及博士学位论文](wright-state-graduate-thesis) | `chicago-notes-bibliography` | [Wright State University Thesis and Dissertation Handbook](https://www.wright.edu/graduate-studies/forms-policies-and-resources/graduate-programs-thesis-and-dissertation-handbook) |
| [武汉工商学院非理工科实验报告](wtbu-nonstem-lab-report) | `gb-t-7714-2015-numeric` | [武汉工商学院实验教学中心：附件5 非理工科实验报告模板](https://www.wtbu.edu.cn/experiment/2024/0423/c1429a127139/page.htm) |
| [武汉工商学院理工类实验报告](wtbu-stem-lab-report) | `gb-t-7714-2015-numeric` | [武汉工商学院实验报告批阅及存档工作规范附件6理工类学生实验报告](https://www.wtbu.edu.cn/experiment/2024/0423/c1429a127139/page.htm) |
| [《武汉大学学报（哲学社会科学版）》投稿稿](wuhan-university-journal-philosophy-social-sciences-cn-submission) | Zotero 中文样式 | [《武汉大学学报（哲学社会科学版）》投稿及出版格式规范（2022-06-21）](https://wujhss.whu.edu.cn/tgzn/qikanchubanguifan/2022-06-21/101.html) |
| [武汉大学新闻与传播学院研究生学位论文](whu-journalism-graduate-thesis) | `chinese-gb7714-2005-author-date` | [武汉大学新闻与传播学院 2026 届研究生论文版式及模板](https://journal.whu.edu.cn/graduate/notice/20251218qgky) |
| [武汉理工大学硕博学位论文](whut-graduate-thesis) | `gb-t-7714-2015-numeric` | [武汉理工大学学位论文（印刷）参考格式](https://github.com/lxidea/WHUT-dissertation-latex/tree/4b14674498c91d16f9b7d26ccf387dc0c39cf9b0/official-format) |
| [武汉理工大学本科毕业设计（论文）](whut-bachelor-thesis) | Zotero 中文样式 | [武汉理工大学本科生毕业设计（论文）撰写规范](https://stle.whut.edu.cn/bks/jxwj/202412/P020241231655117071212.pdf#page=41) |
| [芜湖学院本科毕业设计（论文）任务书](uwh-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [芜湖学院2026年过程性材料的本科毕业设计（论文）任务书](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [芜湖学院本科毕业设计（论文）中期检查表（学生）](uwh-undergraduate-thesis-interim-report) | `gb-t-7714-2025-numeric` | [芜湖学院2026年过程性材料的本科毕业设计（论文）中期检查表（学生）](https://www.uwh.edu.cn/jwc/downloads/practice/01a074b2-e66e-7df2-b944-f1b8ee1300ca) |
| [武汉科技大学汽车与交通工程学院实习手册](wust-automotive-internship-handbook) | `gb-t-7714-2015-numeric` | [武汉科技大学汽车与交通工程学院：实习教学资料手册](https://qcyjt.wust.edu.cn/__local/5/94/90/8E00A5B670A754062EFB2E0EE65_D185D580_2624EB.pdf#page=138) |
| [五邑大学本科毕业设计说明书](wyu-undergraduate-design-report) | `gb-t-7714-2015-numeric` | [五邑大学教务处：本科生毕业设计（论文）格式规范·毕业设计说明书](https://www.wyu.edu.cn/jwc/wyubysjgf_2023.02.pdf) |
| [西安建筑科技大学自然科学类硕博学位论文](xauat-natural-science-graduate-thesis) | Zotero 中文样式 | [西建大研〔2023〕7号研究生学位论文撰写标准及模板](https://gs.xauat.edu.cn/info/1023/3637.htm) |
| [“习近平在厦门”系列理论研究第五批专项课题论证活页](xiamen-social-science-theory-special-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [厦门市社科联2026年第五批专项通知附件2](https://www.xmsk.cn/a/4-1512.html) |
| [西安翻译学院普通本科毕业论文（设计）](xafu-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西安翻译学院本科毕业论文（设计）写作技术规范](https://sxy.xafu.edu.cn/info/1042/3795.htm) |
| [西安翻译学院本科实习记录表](xafu-undergraduate-internship-record) | `gb-t-7714-2015-numeric` | [西安翻译学院实习工作管理办法（附件4）](https://xxgcxy.xafu.edu.cn/info/1341/10081.htm) |
| [西安交通大学本科毕业设计（论文）](xjtu-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西安交通大学 2026 届维护 LaTeX 与附载校本 2025 修订 Word](https://github.com/bbrroo321/XJTU_LaTeX_2026) |
| [厦门大学本科毕业论文（设计）](xmu-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [厦门大学本科毕业论文（设计）规范（厦大教〔2016〕5号）](https://jwc.xmu.edu.cn/info/2301/64141.htm) |
| [湘潭大学商学院本科毕业论文](xtu-business-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [湘潭大学商学院 2027 届本科毕业论文正文模板及撰写要求（附件4）](https://business.xtu.edu.cn/index.jsp?ac=view&cd=news&id=202609300001) |
| [西昌学院中华传统文化学院科研项目结项审批书](xcc-traditional-chinese-culture-research-final-approval) | `gb-t-7714-2025-numeric` | [西昌学院中华传统文化学院2026年下半年结题通知附件1](https://www.xcc.edu.cn/zhctwhxy/tzgg72/884197/index.html) |
| [西安电子科技大学中文博士与学术硕士学位论文](xidian-academic-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5087.htm) |
| [西安电子科技大学中文硕士专业学位论文](xidian-professional-thesis-zh) | Zotero 中文样式 | [西安电子科技大学2025.01修订学位论文模板](https://gr.xidian.edu.cn/info/1047/5086.htm) |
| [浙江师范大学行知学院文史类本科毕业论文](zjxz-2027-humanities-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学行知学院2027届文史类本科毕业论文写作手册](https://www.zjxz.edu.cn/2026/0930/c37a28535/page.htm) |
| [新疆农业大学研究生论文开题报告](xjau-graduate-proposal) | `gb-t-7714-2015-numeric` | [新疆农业大学学术及专业学位研究生开题报告（化学化工学院发布）](https://hgxy.xjau.edu.cn/1344/list6.htm) |
| [新疆农业大学机电工程学院毕业实习（调研）报告](xjau-engineering-internship-report) | `gb-t-7714-2015-numeric` | [本科生毕业设计相关资料·附件16 毕业实习（调研）报告参考格式](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [新疆农业大学本科毕业论文（设计）](xjau-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [本科毕业设计相关资料·附件4 本科毕业论文（设计）撰写规范及范本](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [新疆农业大学本科毕业论文（设计）开题报告](xjau-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [本科毕业设计相关资料·附件1 本科开题报告](https://mee.xjau.edu.cn/2025/0228/c4983a106103/page.htm) |
| [新疆维吾尔自治区文化和旅游调研课题论证活页](xinjiang-culture-tourism-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [2026年度自治区文化和旅游调研课题申报通知论证活页](https://wlt.xinjiang.gov.cn/wlt/tzgg/202605/895ccd64bc1940e79cab96d8e6a87a73.shtml) |
| [新疆大学理工类学术硕士学位论文](xju-science-academic-master-thesis) | Zotero 中文样式 | [新疆大学研究生学位论文写作指南](https://gcsxy.xju.edu.cn/info/1025/1026.htm) |
| [新疆大学普通本科毕业论文（设计）](xju-undergraduate-thesis) | `chinese-gb7714-2005-numeric` | [新疆大学本科毕业论文规范及格式](https://dkxy.xju.edu.cn/info/1490/3569.htm) |
| [西安美术学院美术史论系本科毕业论文](xafa-art-history-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [西安美术学院美术史论系学位论文格式要求](https://shilun.xafa.edu.cn/info/1147/4988.htm) |
| [西安航空学院本科毕业设计（论文）](xaau-undergraduate-thesis) | Zotero 中文样式 | [西安航空学院本科毕业设计（论文）撰写规范（修订）](https://jwc.xaau.edu.cn/info/1201/2427.htm) |
| [西安体育学院本科生毕业论文（设计）中期检查报告](xaipe-undergraduate-interim-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://www.xaipe.edu.cn/jwc/info/1391/18736.htm) |
| [西安体育学院本科生毕业论文（设计）开题报告](xaipe-undergraduate-proposal) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://www.xaipe.edu.cn/jwc/info/1391/18736.htm) |
| [西安工程大学学术学位硕士论文](xpu-academic-masters-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://mkszy.xpu.edu.cn/info/1120/3332.htm) |
| [西安石油大学本科毕业设计（论文）](xsyu-undergraduate-thesis) | Zotero 中文样式 | [西安石油大学本科毕业设计（论文）撰写规范](https://lxy.xsyu.edu.cn/info/1035/1804.htm) |
| [西安邮电大学高等学历继续教育本科毕业设计（论文）](xupt-continuing-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [西安邮电大学高等学历继续教育本科毕业设计（论文）官方模板与撰写规范](https://sce.xupt.edu.cn/info/1156/4046.htm) |
| [徐州工程学院普通本科毕业论文](xzit-2027-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [徐州工程学院教务处2027届通知附件2毕业论文正式Word](https://jwc.xzit.edu.cn/2e/4d/c6056a208461/page.htm) |
| [延边大学继续教育学院本科毕业论文](ybu-adult-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [延边大学继续教育学院毕业论文（设计）撰写规范](https://chengjiao.ybu.edu.cn/html/2025/tzgg_0928/493.html) |
| [延边大学研究生学位论文](ybu-graduate-thesis) | Zotero 中文样式 | [延边大学博/硕士学位论文撰写规范](https://mppa.ybu.edu.cn/info/1020/1084.htm) |
| [盐城工学院本科生优秀毕业设计（论文）压缩稿](ycit-excellent-thesis-digest) | `china-national-standard-gb-t-7714-2015-numeric` | [盐城工学院本科生优秀毕业设计（论文）压缩稿格式规范](https://dianqi.ycit.edu.cn/neirong.jsp?urltype=news.NewsContentUrl&wbnewsid=19215&wbtreeid=3234) |
| [仰恩大学课程教学大纲](yeu-undergraduate-course-syllabus) | `gb-t-7714-2015-numeric` | [仰恩大学课程教学大纲制（修）订管理办法（修订）附件](https://zhipingchu.yeu.edu.cn/2026/0817/c1520a58145/page.htm) |
| [长江师范学院专业学位研究生学位论文开题报告](yznu-professional-masters-proposal) | Zotero 中文样式 | [长江师范学院研究生处2026年11月开题通知附件1](https://sszt.yznu.edu.cn/2026/1106/c8911a288560/page.htm) |
| [长江大学本科毕业论文](yangtzeu-undergraduate-thesis) | `gb-t-7714-2025-numeric` | [长江大学本科生院：本科生毕业论文（设计）规范化要求](https://bks.yangtzeu.edu.cn/info/1053/5004.htm) |
| [扬州大学研究生学位论文](yzu-graduate-thesis) | Zotero 中文样式 | [扬州大学研究生学位论文格式规范（修订）及附录](https://mpa.yzu.edu.cn/uploadfile/2026102110005046900.pdf) |
| [扬州大学本科毕业论文](yzu-undergraduate-thesis) | Zotero 中文样式 | [扬州大学本科生毕业设计（论文）工作条例·附件一](https://jwc.yzu.edu.cn/__local/4/08/A3/F5173A6F19FF955F737B3200438_4E76D327_2F000.doc) |
| [燕山大学研究生学位论文](ysu-graduate-thesis) | `gb-t-7714-2015-numeric` | [燕山大学研究生学位论文撰写规范](https://gs.ysu.edu.cn/__local/2/15/24/08012D3A912D9F0F9876ACC4F9C_58B3EE2B_147F39.pdf) |
| [烟台大学文学与新闻传播学院学年论文](ytu-humanities-annual-paper) | `gb-t-7714-2015-numeric` | [烟台大学文学与新闻传播学院学年论文写作规范细则](https://renwen.ytu.edu.cn/info/1015/4310.htm) |
| [《人民黄河》投稿稿](yellow-river-cn-submission) | `gb-t-7714-2025-numeric` | [《人民黄河》编辑部2027版论文模板及投稿必读](https://rmhh.cbpt.cnki.net/portal) |
| [宜宾市社科基金项目设计论证活页](yibin-social-science-fund-project-anonymous-rationale) | `gb-t-7714-2025-numeric` | [宜宾学院科研处2026年度申报通知所附附件3](https://kjc.yibinu.edu.cn/info/1074/8914.htm) |
| [宜宾学院实验报告](yibinu-laboratory-report) | `china-national-standard-gb-t-7714-2015-numeric` | [院校发布的原始Word模板](https://jwc.yibinu.edu.cn/info/1090/3155.htm) |
| [宜春学院普通本科毕业论文](jxycu-2027-regular-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [宜春学院教务处 2027 届毕业论文附件4](https://jwc.jxycu.edu.cn/2026/1204/c3185a157283/page.htm) |
| [《青年研究》投稿稿](youth-studies-cn-submission) | Zotero 中文样式 | [编辑部投稿平台；2026年第1期实际成刊体例与2026年投稿指南索引](https://qnyj.ajcass.com/) |
| [云南省哲学社会科学规划年度项目论证活页](yunnan-social-science-annual-project-rationale) | `gb-t-7714-2015-numeric` | [云南省委宣传部2027年度项目通知附件2](https://www.ynxc.gov.cn/html/2026/ggzslm_1012/3038261.html) |
| [云南艺术基金艺术人才培训资助项目申报表](yunnan-art-fund-training-application) | `gb-t-7714-2025-numeric` | [云南艺术基金2027年度申报指南附件3之附1，昆明城市学院科技处转载](https://www.kmcc.edu.cn/index.php/Home/Kjc/content/id/48543.html) |
| [云南艺术基金传播交流推广资助项目申报表](yunnan-art-fund-dissemination-application) | `gb-t-7714-2025-numeric` | [云南艺术基金2027年度传播交流推广申报指南附件1](https://www.kmcc.edu.cn/index.php/Home/Kjc/content/id/48543.html) |
| [云南艺术基金舞台艺术创作资助项目申报表](yunnan-art-fund-stage-creation-application) | `gb-t-7714-2025-numeric` | [云南艺术基金2027年度舞台艺术创作申报指南附件1之附1，昆明城市学院科技处转载](https://www.kmcc.edu.cn/index.php/Home/Kjc/content/id/48543.html) |
| [云南艺术学院本科毕业论文](ynart-undergraduate-thesis) | Zotero 中文样式 | [本科生毕业论文管理办法·附件1](https://jwc.ynart.edu.cn/info/1012/3321.htm) |
| [云南省生态文明教育、科学教育研究课题申报论证活页](yunnan-ecological-science-education-research-anonymous-rationale) | `gb-t-7714-2015-numeric` | [云南省教育厅2027年度通知附件2（云南艺术学院文华学院官方转发）](https://cukjwc.cukm.edu.cn/rootfiles/2026/11/24/1795553869981325-1795553872090440.docx) |
| [云南省生态文明教育、科学教育研究课题申报书](yunnan-ecological-science-education-research-application) | `gb-t-7714-2025-numeric` | [云南艺术学院文华学院转发2027年云南省教育厅正式附件1](https://cukjwc.cukm.edu.cn/tzgg/webinfo/2026/11/1795553869981325.htm) |
| [云南省教育厅科学研究基金教师类论证活页](yunnan-education-research-fund-anonymous-narrative) | `gb-t-7714-2015-numeric` | [2027年度云南省教育厅基金申报通知与项目论证活页](https://www.kmcc.edu.cn/index.php/Home/Kjc/content/id/50191.html) |
| [云南师范大学高等学历继续教育本科毕业论文（设计）](ynnu-continuing-undergraduate-thesis) | Zotero 中文样式 | [云南师范大学高等学历继续教育本科毕业论文（设计）规范要求（2021年11月修订）](https://wxy.ynnu.edu.cn/info/1054/3838.htm) |
| [云南省哲学社会科学规划社会智库项目论证活页](yunnan-philosophy-social-sciences-social-thinktank-project-rationale) | `gb-t-7714-2025-numeric` | [云南省社会科学界联合会2026年申报通知附件2](https://www.ynxc.gov.cn/html/2026/ggzslm_0721/3035872.html) |
| [云南大学研究生学位论文](ynu-graduate-thesis) | Zotero 中文样式 | [云南大学研究生学位论文写作规范及原始范本](https://office.ynu.edu.cn/info/1080/1701.htm) |
| [云南大学本科毕业论文（设计）](ynu-standard-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [云南大学本科毕业论文（设计）当期通知及写作规范](https://www.jwc.ynu.edu.cn/info/1009/4398.htm) |
| [枣庄学院成人高等教育本科毕业论文（设计）](uzz-continuing-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [成人高等教育本科生毕业论文（设计）工作管理规定，附件1–4](https://jxjy.uzz.edu.cn/info/1008/1088.htm) |
| [吉首大学张家界学院本科毕业论文（设计）](zjjc-2027-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [吉首大学张家界学院本科毕业论文（设计）撰写规范](https://jxkyc.zjjc.edu.cn/m99/zdwj/20261008/67587.html) |
| [肇庆学院本科毕业论文（设计）](zqu-undergraduate-thesis) | Zotero 中文样式 | [肇庆学院本科毕业论文（设计）写作与印制规范（2025）](https://lyxy.zqu.edu.cn/info/1066/11306.htm) |
| [浙江农林大学研究生学位论文](zafu-graduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江农林大学研究生学位论文编写规则](https://yjsb.zafu.edu.cn/info/1079/7849.htm) |
| [浙江农林大学风景园林与建筑学院本科毕业论文（设计）](zafu-landscape-architecture-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江农林大学风景园林与建筑学院本科毕业论文（设计）撰写规范](https://laas.zafu.edu.cn/info/1147/5276.htm) |
| [浙江省文旅厅科研项目论证活页](zhejiang-culture-tourism-research-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [浙江省文化广电和旅游厅科研项目论证活页（2026–2027年度，浙文广旅科教〔2026〕9号）](https://rwsk.zju.edu.cn/2026/0814/c40200a3194935/page.htm) |
| [浙江工商大学 2027 届本科毕业论文（设计）](zjgsu-undergraduate-2027) | Zotero 中文样式 | [浙江工商大学教务处 2027 届本科毕业论文（设计）通知及正文模板](https://jww.zjgsu.edu.cn/2026/1012/c1331a232672/page.htm) |
| [浙江工商大学继续教育学院非英语专业本科毕业论文开题报告](zjgsu-ce-undergraduate-proposal) | `gb-t-7714-2015-numeric` | [浙江工商大学继续教育学院成教本科论文模板：非英语专业开题报告（2024版）](https://jxjy.zjgsu.edu.cn/2024/0109/c2593a155600/page.htm) |
| [浙江工商大学研究生学位论文](zjgsu-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生院：《浙江工商大学研究生学位论文格式规范》及当期封面、声明](https://yjs.zjgsu.edu.cn/2019/1127/c3843a151616/page.htm) |
| [浙江工商大学工商管理硕士（MBA）学位论文](zjgsu-mba-masters-thesis) | Zotero 中文样式 | [浙江工商大学MBA学院论文规范、统一封面及2027人工智能声明](https://mbaxy.zjgsu.edu.cn/2026/1124/c216a235462/pagem.htm) |
| [浙江工商大学暑期社会实践优秀调研报告](zjgsu-summer-social-practice-survey-report) | `gb-t-7714-2015-numeric` | [统计与数据科学学院2026年通知及附件格式要求、示例](https://tjjy.zjgsu.edu.cn/2026/0928/c4388a232052/page.htm) |
| [浙江工商大学本科课程实验报告](zjgsu-undergraduate-lab-report) | `gb-t-7714-2025-numeric` | [浙江工商大学教务处2026—2027第一学期实验教学通知附件2《浙江工商大学实验报告模版》Word](https://jww.zjgsu.edu.cn/2026/0921/c1335a231693/page.htm) |
| [浙江省高等教育学会研究课题论证活页](zhejiang-higher-education-society-anonymous-rationale) | `gb-t-7714-2025-numeric` | [浙江省高等教育学会2026年度高等教育研究及人工智能专项同版正式附件](https://www.zjxz.edu.cn/2026/0420/c42a27442/page.htm) |
| [浙江经贸职业技术学院毕业论文（设计）](zjiet-vocational-graduation-thesis) | `gb-t-7714-2015-numeric` | [浙江经贸职业技术学院教务处理工类和文经管类毕业论文2024年样张及格式说明](https://jwc.zjiet.edu.cn/2060/list.htm) |
| [浙江省自然科学基金项目申请正文](zjnsf-project-application-narrative) | `gb-t-7714-2015-numeric` | [浙江省科技厅2027年度浙江省自然科学基金项目申请书正文撰写提纲](https://zjnsf.kjt.zj.gov.cn/insiis7/api/site/v1/post/detail?categoryId=2018915&postId=1528036452380704768) |
| [浙江师范大学研究生学位论文开题报告书](zjnu-graduate-thesis-proposal) | `gb-t-7714-2015-numeric` | [浙江师范大学研究生院2026年学位论文开题通知附件1](https://wdxy.zjnu.edu.cn/2026/1028/c11643a592576/page.htm) |
| [浙江师范大学硕士学位论文](zjnu-general-masters-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学教师教育学院：硕士学位论文模板与统一封面](https://jky.zjnu.edu.cn/2025/0928/c4104a528477/page.htm) |
| [浙江师范大学公共管理硕士学位论文](zjnu-mpa-thesis) | `gb-t-7714-2015-numeric` | [浙江师范大学公共管理硕士教育中心：2026年学位论文格式及规范](https://my.zjnu.edu.cn/mpa/2026/0302/c13465a547530/page.htm) |
| [浙江师范大学物电学院本科毕业论文（设计）任务书](zjnu-physics-undergraduate-thesis-assignment) | `gb-t-7714-2025-numeric` | [浙江师范大学物理与电子信息工程学院2027届本科毕业设计（论文）：附件3中英版](https://wdxy.zjnu.edu.cn/2026/1008/c11607a590933/page.htm) |
| [浙江师范大学物电学院本科毕业论文（设计）开题报告](zjnu-physics-undergraduate-thesis-proposal) | `gb-t-7714-2025-numeric` | [浙江师范大学物理与电子信息工程学院2027届本科毕业设计（论文）：附件4中英版](https://wdxy.zjnu.edu.cn/2026/1008/c11607a590933/page.htm) |
| [浙江师范大学本科毕业论文（中文）](zjnu-undergraduate-thesis-zh) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（中文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [浙江师范大学本科毕业论文（英文）](zjnu-undergraduate-thesis-en) | `gb-t-7714-2015-numeric` | [浙江师范大学本科毕业论文（设计）格式规范（英文）](https://wdxy.zjnu.edu.cn/2026/0331/c11607a550357/page.htm) |
| [浙江师范大学行知学院教师科研经费资助大学生人才培养项目结题报告书](zjxz-faculty-funded-student-research-project-final) | `gb-t-7714-2025-numeric` | [浙江师范大学行知学院科研部结题通知页尾附件3](https://www.zjxz.edu.cn/2026/1207/c42a29775/page.htm) |
| [浙江省社科社会组织年度课题论证活页](zhejiang-social-organization-annual-project-anonymous-rationale) | `gb-t-7714-2015-numeric` | [浙江省社科联浙社科联发〔2026〕14号（2027年度）附件2](https://www.zjskw.gov.cn/col/col1229556989/art/2026/art_4e260eb12f6bd4c379d0c67b7099ac85.html) |
| [浙江省高等教育本科教学改革项目结题验收报告](zhejiang-undergraduate-teaching-reform-final) | `gb-t-7714-2025-numeric` | [衢州学院教务处2026年“十四五”第二批本科省级教改结题验收通知附件2](https://jwc.qzc.edu.cn/_t24/2026/1126/c847a85871/page.psp) |
| [浙江省级大学生创新创业训练计划项目结题报告（湖州师范大学）](zhejiang-undergraduate-innovation-project-final) | `gb-t-7714-2025-numeric` | [湖州师范大学2026年结题通知：省级项目结题材料附件2](https://ysxy.huznu.edu.cn/2026/0521/c1886a251325/page.htm) |
| [浙江大学研究生学位论文](zju-graduate-thesis) | `chinese-gb7714-2005-numeric` | [浙江大学研究生学位论文编写规则，2027年春季学位通知附件](https://ls.zju.edu.cn/2026/1130/c65190a3232511/page.htm) |
| [浙江大学应用心理专业硕士实践报告](zju-map-professional-practice-report) | `gb-t-7714-2025-numeric` | [浙江大学心理与行为科学系2026年MAP实践答辩通知：附件1](https://psymap.zju.edu.cn/2026/1201/c63987a3233020/page.htm) |
| [浙江大学材料科学与工程学院本科生毕业论文（设计）](zju-materials-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院本科生毕业论文（设计）模板](https://mse.zju.edu.cn/_upload/article/files/ff/29/481e9ab348b5ac2b645c0b76858c/730418b3-a6d5-46dc-92f9-3a2ea7f4f1e5.pdf) |
| [浙江大学材料科学与工程学院本科开题三合一文档](zju-materials-undergraduate-proposal-portfolio) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院2025更新开题三合一模板（2027届沿用）](https://mse.zju.edu.cn/2022/0302/c57178a2502456/page.htm) |
| [浙江大学材料学院本科毕业论文中期检查表](zju-materials-undergraduate-midterm-check) | `gb-t-7714-2015-numeric` | [浙江大学材料科学与工程学院毕设材料（附件6）](https://mse.zju.edu.cn/2022/0302/c57178a2502456/page.htm) |
| [浙江财经大学本科毕业论文（设计）](zufe-2027-undergraduate-thesis) | `china-national-standard-gb-t-7714-2015-numeric` | [浙江财经大学本科毕业论文（设计）撰写规范](https://ds.zufe.edu.cn/info/1030/15626.htm) |
| [浙江工业大学计算机学院硕士和博士学位论文](zjut-cs-graduate-thesis) | `gb-t-7714-2015-numeric` | [研究生学位论文格式规范与范例](https://cs.zjut.edu.cn/jsp/news.jsp?neId=8501) |
| [浙江工业大学物理学院本科毕业论文（设计）](zjut-physics-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [毕业论文撰写规范和参考格式](https://wlxy.zjut.edu.cn/index.php/Index/file_news_read?id=9414&pid=4&mid=92) |
| [浙江大学求是博士后研究计划](zju-qiushi-postdoc-research-plan) | `gb-t-7714-2015-numeric` | [浙江大学人力资源处求是博士后申请书](https://hr.zju.edu.cn/postdoctor/zssqb/list.htm) |
| [浙江越秀外国语学院继续教育中文本科毕业论文（设计）](zyufl-ce-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [浙江越秀外国语学院继续教育学院2026届计划附1规范、附3模板](https://cj.zyufl.edu.cn/2025/1106/c3311a78147/page.htm) |
| [郑州工商学院本科毕业论文（设计）](ztbu-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [郑州工商学院本科毕业论文（设计）撰写规范及正式样张](https://www.ztbu.edu.cn/uploadfile/files/2023/05/06/20230506200046586001.pdf#page=53) |
| [郑州大学材料科学与工程学院本科毕业论文（设计）](zzu-materials-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [郑州大学本科生毕业论文（设计）工作要求](https://www5.zzu.edu.cn/jwc/info/1125/5488.htm) |
| [郑州轻工业大学工会理论与实践研究结题稿](zzuli-union-theory-practice-research-report) | `gb-t-7714-2015-numeric` | [校工会2026年度工会理论与实践研究立项课题通知第一、二节](https://info.zzuli.edu.cn/_t2315/2026/1209/c2464a365706/page.htm) |
| [仲恺农业工程学院本科毕业论文（设计）](zhku-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [仲恺农业工程学院毕业论文（设计）工作手册·格式规范](https://jwc.zhku.edu.cn/__local/D/10/D5/4B2898EE05B4BE8A297F8A0090D_A1EE984A_1125AF.pdf#page=11) |
| [中南财经政法大学经济学部研究生学位论文](zuel-economics-graduate-thesis) | `gb-t-7714-2015-author-date` | [中南财经政法大学《经济学部研究生学位论文规范》](https://mkszyxy.zuel.edu.cn/_upload/article/files/fe/92/c554a5c14053bb29baebfe6e70a7/38b5a8e0-e55f-46a3-9f08-8fac40b8fc6f.pdf) |
| [《装饰》投稿稿](zhuangshi-design-journal-submission) | `gb-t-7714-2025-note` | [《装饰》杂志社投稿须知](https://www.izhsh.com.cn/about/tougaoxuzhi) |
| [珠海科技学院计算机学院本科毕业论文](zcst-cs-undergraduate-thesis) | `gb-t-7714-2015-numeric` | [珠海科技学院计算机学院公开学生维护稿所附同款 Word 和 PDF](https://github.com/ZCST-OpenCS/thesis-template/tree/2b3eb3340e4c7f5862300d74caa458665dd994dc) |
| [珠海市金湾区哲学社会科学规划课题设计论证活页](jinwan-philosophy-social-science-project-rationale) | `gb-t-7714-2025-numeric` | [金湾区2026–2027年度哲学社会科学规划课题申报公告附件2](https://www.jinwan.gov.cn/jinwan/zwgk/rdzt/skgz/content/post_3905992.html) |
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
