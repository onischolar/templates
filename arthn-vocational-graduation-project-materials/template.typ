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
  let heads=([一、毕业设计任务书],[二、学生毕业设计成果],[三、毕业设计说明])
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:31.7mm,top:25mm,bottom:25mm),header:none,footer:none,numbering:none)
  set text(font:song,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
  let caption(t,size:14pt)=block(sticky:true,above:gap,below:gap,{
    set par(first-line-indent:0pt,justify:false)
    text(t,size:size)
  })
  let centred(t,size:14pt)=align(center,caption(t,size:size))
  if named {
    set text(font:sans,size:15pt)
    v(4mm);caption([附件 3-6],size:14pt);v(4mm)
    centred([湖南艺术职业学院],size:22pt);v(5mm)
    centred([#(if m("cohort")=="" {"2026"} else {m("cohort")}) 届毕业设计成果材料],size:22pt)
    v(6mm)
    align(center,block(width:84mm,{
      set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
      grid(columns:(26mm,1fr),row-gutter:14pt,
        [院　　部：],m("college"),[专　　业：],m("major"),[指导老师：],m("advisor"),
        [学　　生：],names.map(x=>box(x)).join([、]),[学　　号：],m("studentid"))
    }))
    v(55mm)
    centred([教务处],size:15pt)
    v(3mm);centred(if m("date")=="" {"2025 年 9 月"} else {m("date")},size:15pt);v(3mm)
    centred([目　录],size:15pt)
    for h in heads {caption(h,size:15pt);v(3mm)}
    pagebreak()
  }
  let identifiers()={
    set text(size:14pt)
    set par(first-line-indent:0pt,justify:false)
    table(columns:(34mm,1.55fr,34mm,.9fr),stroke:.55pt,inset:4pt,
      [毕业设计题目],meta.title,[毕业设计类型],m("project_type"),
      ..(if named {([学生姓名],names.map(x=>box(x)).join([、]),[指导老师],m("advisor"))} else {()}))
  }
  let row(cap,body)=block(width:100%,stroke:.5pt,inset:6pt,breakable:true,above:0pt,below:0pt,{
    block(sticky:true,above:0pt,below:gap,{
      set par(first-line-indent:0pt,justify:false)
      strong(cap)
    })
    if body==[] {v(12mm)} else {body}
  })
  let slot(k)=slots.at(k,default:[])
  let signatures()=if named {caption([指导老师（签字）：　　　　　　学院（签章）：],size:10.5pt)}
  caption(heads.at(0));identifiers()
  row([毕业设计任务及要求：],slot("tasks"))
  row([进程安排：],slot("timeline"))
  row([成果表现形式：],slot("format"));signatures()
  caption(heads.at(1));identifiers()
  row([学生毕业设计成果：],slot("result"));signatures()
  caption(heads.at(2));identifiers()
  row([毕业设计思路：],slot("design-approach"))
  row([毕业设计成果形成的过程及特点等：],slot("process"))
  {
    set heading(numbering:"1.1")
    show heading: set text(font:song,size:14pt,weight:"bold")
    show heading: set block(above:gap,below:gap)
    show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    row([毕业设计作品内容说明：],slots.body)
  }
  signatures()
  if slots.bibliography not in (none,[]) {caption([参考文献]);set text(size:10.5pt);set par(first-line-indent:0pt,leading:6pt,spacing:6pt);render-bib(slots.bibliography)}
}
