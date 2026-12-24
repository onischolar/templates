#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let song=(..zh-serif,..latin-serif)
  let gap=9pt
  let sans=(..zh-sans,..latin-sans)
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.7mm,top:25.4mm,bottom:25.4mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  {
    set par(first-line-indent:0pt,justify:false)
    text([附件 10],font:sans,size:14pt)
    v(8mm)
    align(center,text([#(if m("cohort")=="" {"2026"} else {m("cohort")}) 届毕业设计中期检查报告],font:sans,size:22pt,weight:"bold"))
    v(4mm)
    set text(font:sans,size:14pt)
    table(columns:(34mm,1.2fr,35mm,.85fr),stroke:.65pt,inset:(x:5pt,y:4pt),
      align(center,[毕业设计题目]),table.cell(colspan:3)[#meta.title],
      ..(if named {(
        align(center,[学生姓名]),names.map(x=>box(x)).join([、]),align(center,[专业]),m("major"),
        align(center,[学号]),m("studentid"),align(center,[学院]),m("college")
      )} else {()}))
  }
  let row(cap,body,blank:8mm)=block(width:100%,stroke:.65pt,inset:5pt,breakable:true,above:0pt,below:0pt,{
    block(sticky:true,above:0pt,below:gap,{
      set par(first-line-indent:0pt,justify:false)
      text(cap,font:sans,size:14pt,weight:"bold")
    })
    if body==[] {v(blank)} else {body}
  })
  row([毕业设计进程安排：],slots.at("timeline",default:[]),blank:24mm)
  row([成果表现形式：],slots.at("format",default:[]),blank:30mm)
  row([毕业设计过程中遇到的问题：],slots.at("obstacles",default:[]),blank:23mm)
  {
    set heading(numbering:"1.1")
    show heading: set text(size:12pt,weight:"bold")
    show heading: set block(above:gap,below:gap)
    show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    row([阶段性成果展示：],slots.body)
  }
  if named {row([指导老师签字：　　　　　　　　学院签章：],[],blank:0mm)}
  if slots.bibliography not in (none,[]) {
    set text(size:10.5pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    row([参考文献],render-bib(slots.bibliography))
  }
}
