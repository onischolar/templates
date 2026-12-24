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
  let college=[青岛科技大学环境与安全工程学院]
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:32mm,top:28mm,bottom:27mm))
  set text(font:song,size:14pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set text(font:hei,size:14pt,weight:"regular")
  show heading: set block(above:17pt,below:8pt)
  show heading: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt)
  {
    set par(leading:5pt,spacing:5pt)
    align(center,text(font:hei,size:22pt,college))
    v(34mm)
    align(center,text(font:hei,size:22pt)[假期专业自主实习报告])
    v(1fr)
    let ff=(([学生姓名：],names.join("、")),([所在班级：],pr("class_group")),([实习单位：],pr("employer")),
      ([实习时间：],[#g("date_from")　至　#g("date_to")]))
    align(center,block(width:145mm,grid(columns:(auto,1fr),align:left+top,row-gutter:21pt,column-gutter:4pt,
      ..ff.map(f=>(text(font:hei,size:16pt,f.first()),text(font:song,size:16pt,f.last()))).flatten())))
    v(.6fr)
    align(center,text(font:hei,size:14pt,college))
    v(14mm)
  }
  pagebreak(weak:true)
  if s("abstract")!=none {
    heading(level:1)[实习摘要]
    s("abstract")
    let kws=meta.at("keywords",default:"")
    if kws!="" {parbreak();[关键词：#kws]}
  }
  if s("organization")!=none {heading(level:1)[实习单位概况];s("organization")}
  if s("internship")!=none {heading(level:1)[实习内容];s("internship")}
  if s("body")!=none {slots.body}
  if s("summary")!=none {heading(level:1)[实习总结];s("summary")}
  if slots.at("bibliography",default:none) not in (none,[]) {
    heading(level:1,numbering:none)[参考文献]
    render-bib(slots.bibliography,size:10.5pt,leading:6pt,entry-spacing:6pt)
  }
  if s("appendix")!=none {s("appendix")}
  if named {
    pagebreak(weak:true)
    block(width:100%,sticky:true,text(font:hei)[实习单位评语])
    if s("employer-review")!=none {s("employer-review")} else {v(77mm)}
    align(center,block(breakable:false,[实习单位名称：#pr("employer") #parbreak() （实习单位印章）]))
  }
}
