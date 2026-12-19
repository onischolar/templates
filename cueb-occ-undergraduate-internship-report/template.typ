#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let get(k)=meta.at(k,default:"")
  let pr(k)=if named {get(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hfont=zh-sans+latin-sans
  let n(..nn)={let p=nn.pos();if p.len()==1 {numbering("1",p.last())} else if p.len()==2 {numbering("1.1",..p)} else if p.len()==3 {[#p.last().]} else {[（#p.last()）]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:30mm,right:30mm,top:25.5mm,bottom:24mm),header-ascent:9mm,footer-descent:6mm)
  set text(font:cn,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:n)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  let mark(k,key:"kind")=if get(key)==k {[☑]} else {[□]}
  let bilingual(zh,en)=[#zh #linebreak() #en]
  align(center,{
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
    image("school-cover.png",width:106mm)
    v(19mm)
    block(text(font:hfont,size:24pt)[本科生实习（社会调查）报告])
    block(text(size:14pt)[Internship (Investigation) Report])
    v(8mm)
    grid(columns:(1fr,1fr,1fr),align:center,
      [#mark("cognition") 认知实习#linebreak() (Cognition)],
      [#mark("professional") 专业实习#linebreak() (Professional)],
      [#mark("graduation") 毕业实习#linebreak() (Graduation)])
    v(.75fr)
    let r=(
      ([学　　院 (College)],pr("college")),([专　　业 (Major)],pr("major")),
      ([班　　级 (Class)],pr("group")),([学　　号 (Student ID)],pr("student_no")),
      ([姓　　名 (Name)],names.join(", ")),([指导教师 (Instructor)],pr("instructor")))
    block(width:113mm,text(size:14pt,grid(columns:(auto,1fr),align:(left,left),column-gutter:26pt,row-gutter:15pt,
      ..r.map(x=>(x.first(),block(width:100%,stroke:(bottom:.7pt),inset:(bottom:2pt),x.last()))).flatten())))
    v(.75fr)
    text(size:14pt,if get("date")!="" {get("date")} else {[年　　 月　　 日]})
    v(17mm)
  })
  pagebreak(weak:true)
  let later-header=block(inset:(left:5mm,right:3mm),align(center,{image("school-header.png",width:41mm);v(-5pt);line(length:100%,stroke:.55pt)}))
  let later-footer=context {
    let first=query(<cueb-first>).first(default:none)
    let last=query(<cueb-last>).last(default:none)
    if first!=none and last!=none and here().page()>=first.location().page() {
      block(inset:(left:5mm,right:3mm),{
        line(length:100%,stroke:.5pt)
        v(1pt)
        grid(columns:(1fr,1fr),align:(left,right),text(size:8pt)[#box(baseline:20%,image("school-footer.png",width:5.5mm)) Overseas Chinese College],
          text(size:8pt)[Page #(here().page() - first.location().page() + 1) of #(last.location().page() - first.location().page() + 1)])
      })
    }
  }
  set page(margin:(left:26.7mm,right:28mm,top:29.6mm,bottom:24mm),header-ascent:4.3mm,footer-descent:0mm,header:later-header,footer:later-footer)
  [#metadata(none)<cueb-first>]
  let t(a,b)=align(center,text(weight:"bold",bilingual(a,b)))
  let row(label,body,min:0pt) = block(width:100%,stroke:.6pt,inset:6pt,above:0pt,below:0pt,breakable:true,{
    label
    if body==none {v(min)} else {parbreak();body}
  })
  let en-date(x)=if x!="" {x} else {"   /   /      "}
  let date-span=[年　 月　 日 至　 年　 月　 日 #linebreak() From #en-date(get("start_date")) to #en-date(get("end_date"))]
  table(columns:(1fr,1fr,1.65fr,.9fr,.67fr),stroke:.6pt,inset:6pt,align:center+horizon,
    bilingual([实习 #linebreak() (Internship)],[社会调查 #linebreak() (Investigation)]),bilingual([时间],[(Duration)]),
    table.cell(colspan:3,date-span),
    bilingual([实习 #linebreak() (Internship)],[社会调查 #linebreak() (Investigation)]),bilingual([单位名称],[(Organization)]),
    pr("organization"),bilingual([学院实习基地],[Practice Base]),
    [#mark("yes",key:"practice_base") 是 (Yes) #linebreak() #mark("no",key:"practice_base") 否 (No)])
  row(t([实习（社会调查）单位/项目简介],[Brief Introduction to the Organization or Project]),s("overview"),min:85pt)
  if named {
    pagebreak(weak:true)
    if get("company_evaluation_pdf")!="" {oni-embed-pdf-pages(get("company_evaluation_pdf"))}
    else {
      row(t([实习（社会调查）记录及所在单位评语],[Practice Content and Evaluation by the Organization]),none)
      row([实习记录 / Practice Content],s("practice-record"),min:150pt)
      table(columns:(1fr,1fr,1fr,1fr,1fr),stroke:.6pt,inset:6pt,align:center,
        table.cell(rowspan:2,bilingual([出勤（天）],[Attendance (Day)])), table.cell(colspan:4)[缺勤（天） / Absence (Day)],
        bilingual([事假],[Personal Leave]),bilingual([病假],[Sick Leave]),bilingual([旷工],[Absenteeism]),bilingual([合计],[Total]),
        get("attendance"),get("personal_leave"),get("sick_leave"),get("absenteeism"),get("absence_total"))
      row([表现评语 / Performance Comments],s("company-evaluation"),min:65pt)
      row([实习成绩 / Internship Results],{
        pr("company_grade")
        v(18pt)
        align(right,block(breakable:false,[
          实习单位盖章 (Seal)：　　　　　　#parbreak()
          负责人签字 (Signature)：　　　　　　#parbreak()
          年 (Year)　　 月 (Month)　　 日 (Day)
        ]))
      })
    }
  }
  pagebreak(weak:true)
  row(t([实习（社会调查）计划],[Internship/Investigation Plan]),s("internship-plan"),min:120pt)
  row(t([实习（社会调查）总结],[Internship (Investigation) Report]),{
    slots.body
    if slots.at("bib_entries",default:()).len()>0 {
      parbreak();strong[References]
      render-bib(slots.bibliography,size:10.5pt,leading:8pt,entry-spacing:8pt)
    }
  },min:130pt)
  if s("supporting-materials")!=none or s("appendix")!=none {
    pagebreak(weak:true)
    row(t([实习（社会调查）支撑材料粘贴处],[Supporting Materials]),{
      if s("supporting-materials")!=none {s("supporting-materials")}
      if s("appendix")!=none {s("appendix")}
    })
  }
  if named {
    pagebreak(weak:true)
    if get("college_evaluation_pdf")!="" {oni-embed-pdf-pages(get("college_evaluation_pdf"))}
    else {
      row(t([教师指导过程及评价意见],[Tutor Guide Process and Comments]),none)
      row([指导过程简介 / Guide Process],s("guide-process"),min:54pt)
      row([对实习报告的评价意见 / Comments on the Report],{
        if s("college-evaluation")!=none {s("college-evaluation")} else {v(50pt)}
        align(right,[教师签字 (Signature)：　　　　　　年　 月　 日])
      })
      table(columns:(1fr,1fr,1fr),stroke:.6pt,inset:7pt,align:center,
        bilingual([实习成绩（50%）],[Marks for the Internship/Investigation]),bilingual([实习报告成绩（50%）],[Marks for the Report]),bilingual([总成绩],[Total Marks]),
        pr("practical_score"),pr("report_score"),pr("overall_score"))
      row([院系意见 / Opinions from the College],{
        v(36pt)
        align(right,block(breakable:false,[
          教学副院长签字 (Signature)：　　　　　#parbreak()
          学院盖章 (Seal)：　　　　　 #parbreak()
          年　　 月　　 日
        ]))
      })
    }
  }
  [#metadata(none)<cueb-last>]
}
