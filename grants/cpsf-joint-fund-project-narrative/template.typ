#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show raw:set text(font:mono-stack,size:0.9em)
  show raw.where(block:true):set par(justify:false,leading:0.45em)
  show raw.where(block:true):oni-raw-block
  let title=meta.at("project_title",default:"")
  set document(title:if title=="" {meta.title} else {title},author:())
  let folio=align(top+center,block(above:0pt,below:0pt,{
    v(13.89pt)
    text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt,context counter(page).display("1"))
  }))
  set page(paper:"a4",margin:(left:70.7pt,right:70.68pt,top:72.48pt,bottom:96.61pt),
    header:none,footer:folio,footer-descent:0pt,numbering:none)
  counter(page).update(6)
  let song=latin-serif.slice(0,2)+zh-serif
  set text(font:song,size:10.45pt,lang:"zh",top-edge:10.45pt,bottom-edge:0pt,overhang:false)
  set par(leading:5.15pt,spacing:5.15pt,first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true)
  set heading(numbering:none)
  show std.heading: set text(size:10.45pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image):it=>context {
    let gap=text.size+par.leading
    if it.placement==none {block(above:gap,below:gap,it)}
    else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
  }
  let prose(c)={
    set par(first-line-indent: (amount: 20.9pt, all: true))
    show heading: set par(first-line-indent: 0pt)
    show table.cell: set par(first-line-indent: 0pt)
    show figure.caption: set par(first-line-indent: 0pt)
    c
  }
  let hinted(k,limit,bib:false)={
    block(above:0pt,below:0pt,sticky:true,pad(left:4.5pt,text(size:9pt,top-edge:9pt)[（限#limit 字）]))
    let b=slots.at(k,default:[])
    if b!=[] {parbreak();prose(b)}
    if bib and (slots.at("bibliography", default: none) not in (none, [], [ ])) {
      heading(numbering:none,[参考文献])
      render-bib(slots.bibliography,size:9pt,leading:5.1pt,entry-spacing:5.1pt)
    }
  }
  let reserving(h,c)=context {
    let ht=measure(block(width:387.75pt,above:0pt,below:0pt,c)).height
    block(above:0pt,below:0pt,c)
    if ht < h {v(h - ht)}
  }
  let row(label,k,limit,h,bib:false)=(
    table.cell(align:left+horizon,breakable:true,stack(spacing:8.08pt,..label.map(x=>text(size:10.45pt,top-edge:7.52pt,x)))),
    table.cell(align:left+top,breakable:true,inset:(left:5.45pt,right:5.45pt,top:2.53pt,bottom:4pt),reserving(h - 6.53pt,hinted(k,limit,bib:bib))),
  )
  table(columns:(55.25pt,398.65pt),stroke:.96pt,inset:(x:5.38pt,y:0pt),
    table.header(repeat:false,table.cell(colspan:2,align:left+top,inset:(left:11.38pt,right:5.38pt,top:8.21pt,bottom:11.99pt),
      text(font:song,size:12pt,weight:"bold",top-edge:12pt)[（二）项目内容])),
    ..row(([项目内容],),"body",5000,567.3pt,bib:true))
  pagebreak(weak:true)
  table(columns:(55.25pt,398.65pt),stroke:.96pt,inset:(x:5.38pt,y:0pt),
    ..row(([研究基础],),"foundation",1000,328.6pt),
    ..row(([申报项目],[对所属学],[科领域的],[推动作用]),"disciplinary-impact",1000,344.2pt))
}
