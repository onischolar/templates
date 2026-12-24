#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=str(meta.at(k,default:""))
  let pr(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let song=zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:17mm,top:25mm,bottom:22mm))
  set text(font:song,size:11pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:7pt,spacing:7pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    text(font:hei,weight:"bold",size:17pt)[食品科学与营养工程学院]
    parbreak()
    text(font:hei,weight:"bold",size:16pt)[本科生毕业论文开题报告（2026版）]
  })
  v(11pt)
  {
    set par(first-line-indent:0pt,justify:false)
    let t(d)=table.cell(align:left+horizon,d)
    table(columns:(1fr,)*8,stroke:.55pt,inset:(x:5pt,y:8pt),align:left+horizon,
      table.cell(colspan:2)[毕业论文题目（中文）],table.cell(colspan:6,meta.title),
      table.cell(colspan:2)[毕业论文题目（英文）],table.cell(colspan:6,g("title_en")),
      t([学生姓名]),t(names.join("、")),t([学号]),t(pr("student_no")),
      t([班级]),t(pr("class_group")),t([指导教师]),t(pr("supervisor")))
  }
  let field(label,d,pad:false,sticky:false)=block(width:100%,stroke:.55pt,inset:(x:5pt,y:7pt),above:0pt,below:0pt,breakable:true,sticky:sticky,{
    block(sticky:true,breakable:false,{set par(first-line-indent:0pt);label})
    if d==none {v(87pt)} else if pad {
      context {
        let h=measure(d,width:176mm - 10pt).height
        d
        if h < 87pt {v(87pt - h)}
      }
    } else {d}
  })
  let structured=("rationale","research","methods","schedule").any(k=>s(k)!=none)
  field([选题背景与意义（500 字以内）],if structured {s("rationale")} else {s("body")},pad:structured)
  field([研究目标与研究内容（500 字以内）],s("research"),pad:true)
  field([研究方法与技术路线（500 字以内）],s("methods"),pad:true)
  field([进度计划],s("schedule"),pad:true)
  if structured and s("body")!=none {s("body")}
  if slots.bibliography not in (none,[],[ ]) {
    field([参考文献], render-bib(slots.bibliography,size:10.5pt,leading:7pt,entry-spacing:7pt),sticky:named and s("appendix")==none)
  }
  if s("appendix")!=none {block(width:100%,breakable:true,sticky:named,s("appendix"))}
  if named {
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,breakable:false,table(columns:(.8fr,1.25fr,1.25fr),stroke:.55pt,inset:6pt,align:left+horizon,
      table.cell(align:center+horizon,[指导教师意见 #parbreak() #if s("supervisor-review")!=none {s("supervisor-review");parbreak()} □ 同 意 #linebreak() □ 不同意]),
      [指导教师签字：],[系主任签字：]))
  }
}
