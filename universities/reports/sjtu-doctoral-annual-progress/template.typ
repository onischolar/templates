#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let g(k)=meta.at(k,default:"")
  let base=(paper:"a4",margin:(x:20mm,top:22mm,bottom:20mm))
  let cn=(..latin-serif,..zh-serif)
  let bi(a,b)=[#a #text(b,font:latin-serif)]
  let dual(a,b)=[#a#linebreak()#text(b,font:latin-serif)]
  let ctr(c,n:14pt,w:"bold")=align(center,text(c,font:cn,size:n,weight:w))
  let txt(c)=block(width:100%,{set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false);c})
  let br()=pagebreak(weak:true)
  let ch=bi([上海交通大学博士生年度进展报告],[Annual Progress Review for SJTU Doctoral Student])
  let run0=if blind{ctr(bi([博士生年度进展报告],[Annual Progress Report]),n:9pt,w:"regular")}else{ctr(ch,n:9pt,w:"regular")}
  let run=block(width:100%,stroke:(bottom:.45pt),inset:(bottom:2pt),run0)
  let cover-value(c)=block(width:94mm,inset:(bottom:3pt),stroke:(bottom:.45pt),txt(c))
  show:oni-academic-defaults
  set document(title:meta.title,author:names)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  if not blind{
    page(..base,header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,justify:false)
      align(center,image("university.png",alt:"上海交通大学校徽及中英文校名",width:283.2pt));v(11mm);ctr([博士研究生学位论文年度进展报告],n:26pt)
      v(4pt);ctr([Annual Progress Report for SJTU Doctoral Student],n:15pt)
      v(12mm)
      align(center,grid(columns:(45mm,94mm),row-gutter:4pt,align:left+horizon,
       txt(bi([学号],[Student ID:])),cover-value(g("student_id")),txt(bi([姓名],[Name:])),cover-value(names.join("、")),
       txt(bi([导师],[Supervisor(s):])),cover-value(g("advisor")),txt(bi([专业],[Major:])),cover-value(g("major")),
       txt(bi([学院],[School:])),cover-value(g("school")),txt(bi([入学方式],[Enrollment:])),cover-value(g("enrollment")),
       txt(bi([学生类别],[Degree Program:])),cover-value(g("degree_program")),txt(bi([考核日期],[Date:])),cover-value(g("date"))))
    })
    page(..base,header:run,header-ascent:9mm,footer:none,numbering:none,{
      pad(x:8mm,{
        ctr(bi([填报说明],[Instruction]),n:15pt);v(7mm)
        enum(
          [博士研究生通过数字交大在线提交年度进展报告申请及本表。如经研究生院事先同意，可用博士研究生年度进展报告评审表办理。#parbreak()
           Submit your doctoral annual progress review application and this report online via My SJTU. With prior graduate school approval the official review form may be used instead.],
          [用A4纸双面打印并左侧装订，各栏可按需续页。考核前提前一周将纸质报告送导师及专家审阅。#parbreak()
           Print double-sided on A4 and bind on the left. Add pages as needed and send the printed report to your supervisor and examiners at least a week in advance.],
          [考核通过后，定稿由研究生、导师分别存档，无需再上传系统。#parbreak()
           After passing the examination, the student and supervisor each archive the final version; it need not be uploaded again.],
        )
      })
    })
  }
  set page(..base,header:run,header-ascent:9mm,
    footer:context {
      let last=locate(<midterm-end>).page()
      let first=locate(<midterm-start>).page()
      ctr([#(here().page() - first + 1)/#(last - first + 1)],n:9pt,w:"regular")
    },footer-descent:9mm,numbering:none)
  [#metadata(none)<midterm-start>]
  ctr(bi([博士生年度进展报告],[Annual Progress Report]),n:14pt);v(4pt)
  let src=(
    ("国家自然科学基金课题","NSFC Research Grants"),
    ("国家社会科学基金","National Social Science Fund of China"),
    ("国家重大科研专项","National Key Research Projects"),
    ("其他纵向科研课题","Other Governmental Research Grants"),
    ("企业横向课题","R&D Projects from Industry"),
    ("自拟课题","Self-proposed Project"),
  )
  table(columns:(51mm,1fr),stroke:.55pt,inset:6pt,align:left+horizon,
    txt(dual([论文题目],[Dissertation Title])),txt(meta.title),
    txt(dual([研究课题来源],[Source of Research Project])),
    txt({
      bi([请在合适选项前画勾。],[Please select the proper option.])
      for (a,b) in src{parbreak();[#if g("project_source")==a{[☑]}else{[☐]} #bi(a,b)]}
    }),
    txt(dual([论文开题日期],[Dissertation Proposal Date])),txt(g("proposal_date")))
  v(10pt);txt(strong(bi([1、报告正文],[Report])))
  txt(bi([概述开题或上次年度进展报告以来的研究进展、阶段成果与下一年度计划，不少于3,000汉字。],
    [Summarize progress and achievements since the proposal or last annual review and next steps. At least 2,400 words in English.]))
  if "abstract" in slots{slots.abstract}
  if "abstract-en" in slots{slots.at("abstract-en")}
  slots.body
  if slots.bibliography not in (none,[]){
    txt(strong(bi([参考文献],[References])))
    render-bib(slots.bibliography,size:12pt,leading:8pt,entry-spacing:8pt)
  }
  if "appendix" in slots{txt(strong(bi([附录],[Appendix])));slots.appendix}
  if not blind or "publications-blind" in slots {br()};txt(strong(bi([2、成果清单],[List of Achievements])))
  let pub=if blind{slots.at("publications-blind",default:none)}else{slots.at("publications",default:none)}
  if pub!=none or not blind{
    txt(bi([列出开题或上次年度进展报告以来发表的论文、授权专利、会议报告或专著，并注明作者、题名、刊物、卷期与页码。],
      [List academic publications since the dissertation proposal or last annual review, including complete publication details.]))
  }
  if pub!=none{pub}
  if not blind{
    if "acknowledgements" in slots{slots.acknowledgements}
    v(20mm)
    bi([本人承诺：报告中的内容真实无误，若有不实，愿承担相应的责任和后果。],
      [I hereby declare and confirm that the details provided in this form are valid and accurate. If anything untruthful is found, I will bear the corresponding liabilities and consequences.])
    v(11mm);txt(grid(columns:(1fr,1fr),[学生签字 / Signature of Student：],align(right,[日期 / Date：#g("sign_date")])) )
  }
  [#metadata(none)<midterm-end>]
}
