#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let protected(k)=if named {g(k)} else {""}
  let s(k)=slots.at(k,default:none)
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let fang=zh-fangsong+latin-serif
  let head(..ss)={
    let ns=ss.pos()
    if ns.len()==1 {[#numbering("一",ns.last())、]}
    else if ns.len()==2 {[（#numbering("一",ns.last())）]}
    else if ns.len()==3 {[#ns.last().]}
    else if ns.len()==4 {[（#ns.last()）]}
    else {[#ns.last())]}
  }
  set document(title:meta.title,author:authors)
  set page(paper:"a4",margin:(left:30mm,right:23mm,top:23mm,bottom:26mm),header-ascent:8mm,footer-descent:9mm)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:6.5pt,spacing:6.5pt,first-line-indent:(amount:2em,all:true),justify:true)
  set heading(numbering:head)
  show heading: set text(font:hei,size:12pt,weight:"regular")
  show heading: set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt,justify:false)
  show heading: set block(above:9pt,below:9pt)
  show heading.where(level:1): set text(size:16pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set block(above:17pt,below:17pt)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:2): h=>block(inset:(left:28pt),h)
  show heading.where(level:3): h=>block(inset:(left:24pt),h)
  show heading.where(level:4): set text(size:12pt,font:cn)
  show heading.where(level:4): set block(above:6.5pt,below:6.5pt)
  show heading.where(level:4): h=>block(inset:(left:24pt),h)
  let chapfig(k)=context {
    let hs=counter(heading).get()
    [#calc.max(1,hs.at(0,default:1)).#calc.max(1,hs.at(1,default:1))-#k]
  }
  show figure.where(kind:image): set figure(numbering:chapfig)
  show figure.where(kind:table): set figure(numbering:chapfig)
  set figure.caption(separator:[：])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:hei,size:10.5pt,weight:"regular")
  show figure.caption: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(font:cn,size:10.5pt)
  show table: set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  {
    set page(margin:(x:24mm,top:23mm,bottom:26mm))
    align(center,{
      set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
      v(16mm)
      image("official-cover-heading.png",width:156mm)
      v(19mm)
      block(text(font:hei,size:18pt,weight:"regular",meta.title))
      if g("subtitle")!="" {block(text(font:fang,size:14pt)[——#g("subtitle")])}
      v(.55fr)
      let fields=(
       ([学　　部],protected("department")),([专　　业],protected("major")),
       ([年级班级],protected("group")),([姓　　名],authors.join("、")),
       ([学　　号],protected("student_no")),([指导教师],protected("supervisor")))
      block(width:110mm,text(size:18pt,grid(columns:(auto,1fr),align:(left,center),row-gutter:12pt,column-gutter:19pt,
        ..fields.map(x=>(strong(x.first()),block(width:100%,stroke:(bottom:.45pt),strong(x.last())))).flatten())))
      v(.55fr)
      text(size:18pt,weight:"bold")[辽 宁 传 媒 学 院]
      parbreak()
      text(size:18pt,weight:"bold",if g("date")!="" {g("date")} else {[年　　 月　　 日]})
      v(11mm)
    })
  }
  pagebreak(weak:true)
  if named and g("declaration_pdf")!="" {
    oni-embed-pdf-pages(g("declaration_pdf"));pagebreak(weak:true)
  } else if named and s("declaration")!=none {
    heading(outlined:false,numbering:none)[毕业论文（设计、创作）原创性声明]
    s("declaration")
    pagebreak(weak:true)
  }
    block({
    heading(outlined:false,numbering:none)[毕业设计创作报告基本信息]
    set par(first-line-indent:0pt,justify:false)
    let r(label,val)=([#label],table.cell(colspan:5,align:left+horizon,val))
    let author-row(i)=([作者姓名#(i+1)],authors.at(i,default:""),[担任职责],
      table.cell(colspan:3,protected("role_"+str(i+1))))
    table(columns:(auto,1fr,auto,1fr,auto,.95fr),stroke:.6pt,inset:6pt,align:left+horizon,
      ..r([创作报告题目],meta.title),..r([创作报告作品题目],g("work_title")),
      [作品类别],g("work_kind"),[创作时间],g("creation_time"),[创作小组人数],g("group_size"),
      [指导教师姓名],protected("supervisor"),[指导教师职称],table.cell(colspan:3,protected("supervisor_rank")),
      ..range(calc.max(3,authors.len())).map(author-row).flatten())
    block(width:100%,stroke:.6pt,inset:6pt,above:0pt,breakable:true,{
      [简介]
      if s("work-introduction")!=none {parbreak();s("work-introduction")} else {v(30pt)}
    })
  })
  pagebreak(weak:true)
  let folio()=context align(center,text(font:latin-serif,size:9pt,counter(page).display()))
  set page(numbering:"I",footer:folio())
  counter(page).update(1)
  let terms(k,l,sep)={
    let ks=meta.at(k,default:())
    if ks.len()>0 {parbreak();v(6.5pt);[#strong(l)#ks.join(sep)]}
  }
  if s("abstract")!=none {
    heading(outlined:false,numbering:none)[摘　要];s("abstract");terms("keywords_list",[关键词：],"；");pagebreak(weak:true)
  }
  if s("abstract-en")!=none {
    heading(outlined:false,numbering:none)[#text(font:latin-serif)[ABSTRACT]];s("abstract-en");terms("keywords_en_list",[Keywords: ],"; ");pagebreak(weak:true)
  }
  set page(numbering:none,footer:none)
  heading(outlined:false,numbering:none)[目　录]
  {set par(first-line-indent:0pt,leading:6.5pt,spacing:6.5pt);outline(title:none,depth:2,indent:2em)}
  pagebreak(weak:true)
  set page(numbering:"1",footer:folio(),header:align(center,{
    text(size:10.5pt)[辽宁传媒学院本科毕业设计创作报告];v(0pt);line(length:100%,stroke:.5pt)
  }))
  counter(page).update(1)
  if s("introduction")!=none {v(26pt);heading(numbering:none)[绪　论];v(12pt);s("introduction");pagebreak(weak:true)}
  {
    show heading.where(level:1): h=>{
      if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      h
    }
    show heading.where(level:2): h=>{
      if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)}
      h
    }
    slots.body
  }
  if s("conclusion")!=none { pagebreak(weak:true);v(26pt);heading(numbering:none)[结　语];v(12pt);s("conclusion") }
  if slots.at("bib_entries",default:()).len()>0 {
    pagebreak(weak:true);heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)
  }
  if s("appendix")!=none {pagebreak(weak:true);heading(numbering:none)[附　录];s("appendix")}
  if named and s("acknowledgements")!=none {pagebreak(weak:true);heading(numbering:none)[致　谢];s("acknowledgements")}
  if s("back-cover")!=none {pagebreak(weak:true);set page(numbering:none,header:none,footer:none);s("back-cover")}
}
