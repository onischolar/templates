#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=if named {meta.at(k,default:"")} else {""}
  let s(k)=slots.at(k,default:none)
  let song=latin-serif.slice(0,2)+zh-serif+latin-serif
  let level(..nn)={let p=nn.pos();if p.len()==1 {[#numbering("一",p.last())、]} else if p.len()==2 {[（#numbering("一",p.last())）]} else if p.len()==3 {[#numbering("a",p.last()).]} else {[（#p.last()）]}}
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:21mm,right:27mm,top:26mm,bottom:26mm))
  set text(font:song,size:10.5pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:6pt,spacing:6pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:level)
  show heading: set text(size:11pt,weight:"bold")
  show heading: set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  align(center,text(font:zh-sans+latin-sans,size:16pt,weight:"bold")[河北师范大学本科生毕业论文（设计）开题报告书])
  v(18pt)
  {
    set par(first-line-indent:0pt,justify:false)
    table(columns:(66pt,66pt,43pt,44pt,43pt,52pt,57pt,1fr),stroke:.6pt,
      inset:(x:4pt,y:6pt),align:center+horizon,
      [姓　名],authors.join("、"),[学院],g("department"),[专业],g("major"),[年级（班）],g("group"),
      [论文题目],table.cell(colspan:5,align:left+horizon,meta.title),[指导教师],g("supervisor"))
  }
  let row(l,d,min) = table(columns:(29pt,1fr),align:(center+top,left+top),stroke:.6pt,inset:(x:6pt,y:7pt),
    {set par(first-line-indent:0pt,justify:false);stack(dir:ttb,spacing:19pt,..l.clusters())},
    table.cell(breakable:true,if d==none {v(min - 14pt)} else {context {
      let h=measure(d,width:420pt).height
      d
      if h < min - 14pt {v(min - 14pt - h)}
    }}))
  let research={
    if s("research")!=none {s("research")}
    if s("body")!=none {slots.body}
    if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
      parbreak()
      text(weight:"bold")[参考文献]
      render-bib(slots.bibliography,size:10.5pt,leading:5pt,entry-spacing:5pt)
    }
    if s("appendix")!=none {s("appendix")}
  }
  row("课题论证",research,125pt)
  row("方案设计",s("methods"),125pt)
  row("进度计划",s("timing"),124pt)
  if named {
    pagebreak(weak:true)
    let sig(slot,label)={
      if s(slot)!=none {s(slot)} else {v(48pt)}
      align(right,{set par(first-line-indent:0pt,justify:false);[#label：　　　　　　];v(19pt);[年　　 月　　 日]})
    }
    row("指导教师意见",sig("supervisor-review",[指导教师]),185pt)
    row("教研室意见",sig("department-review",[教研室主任]),155pt)
  }
}
