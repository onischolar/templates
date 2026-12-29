#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let cn=latin-serif.slice(0,2)+zh-serif+latin-serif
  let hei=zh-sans+latin-sans
  let fang=zh-fangsong+latin-serif
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let chapter(..nn)={let n=nn.pos();if n.len()==1 {[第#n.first()章　]} else {numbering("1.1",..n)+[　]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:25mm,bottom:20mm),header-ascent:10mm,footer-descent:2.5mm)
  set text(font:cn,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh",region:"CN")
  set par(leading:8pt,spacing:8pt,justify:true,first-line-indent:(amount:2em,all:true))
  set heading(numbering:chapter)
  show heading: set text(font:hei,weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt,justify:false,spacing:8pt,leading:8pt)
  show heading: set block(above:12pt,below:6pt)
  show heading.where(level:1): set text(size:15pt)
  show heading.where(level:1): set align(center)
  show heading.where(level:1): set block(above:40pt,below:20pt)
  show heading.where(level:2): set text(size:14pt)
  show heading.where(level:2): set block(above:24pt,below:6pt)
  show heading.where(level:3): set text(size:13pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:11pt,font:hei)
  show figure.caption: set par(first-line-indent:0pt,spacing:4pt,leading:4pt)
  show table: set text(size:11pt)
  show table: set par(first-line-indent:0pt,spacing:3pt,leading:3pt)
  set figure(numbering:"1")
  set figure.caption(separator:[　])
  set math.equation(numbering:"(1)",number-align:end)
  let page-title(title,en:false) = {
    v(40pt,weak:false)
    align(center,text(font:if en {latin-sans} else {hei},weight:"bold",size:15pt,title))
    v(20pt)
  }
  let footer()=context align(center,text(size:10.5pt,font:latin-serif,counter(page).display()))
  {
    align(center,{
      set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      v(30mm)
      image("school-name.png",width:116mm, alt: "河北北方学院标志及中英文校名")
      v(6mm)
      block(text(font:hei,size:28pt)[学士学位论文（设计）])
      v(6mm)
      align(left,grid(columns:(auto,1fr),column-gutter:4pt,align:(left,left),
        text(font:hei,size:26pt,weight:"bold")[题目：],block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),text(font:hei,size:26pt,weight:"bold",meta.title))))
      if g("subtitle")!="" {block(text(font:hei,size:24pt,weight:"bold",g("subtitle")))}
      v(.8fr)
      let rows=(
        ([姓　　名],names.join("、"),fang),
        ([学　　号],if named {g("student_no")} else {""},latin-serif),
        ([院　　系],if named {g("department")} else {""},fang),
        ([专　　业],if named {g("major")} else {""},fang),
        ([指导教师],if named {g("supervisor")} else {""},fang),
      )
      block(width:92mm,{set text(size:16pt,font:fang);grid(columns:(auto,1fr),row-gutter:8pt,column-gutter:13pt,align:(left,center),
        ..rows.map(r=>(r.at(0),block(width:100%,stroke:(bottom:.4pt),text(font:r.at(2),r.at(1))))).flatten())})
      v(.8fr)
      text(size:16pt,if g("date")!="" {g("date")} else {[年　　 月　　 日]})
      v(10mm)
    })
    if named and g("declaration_pdf")!="" {
      pagebreak(weak:true);oni-embed-pdf-pages(g("declaration_pdf"))
    } else if named and s("declaration")!=none {
      pagebreak(weak:true);page-title([学位论文原创性声明及版权使用授权书]);s("declaration")
    }
  }
  pagebreak(weak:true)
  set page(numbering:"I",footer:footer())
  counter(page).update(1)
  let terms(k,l,sep) = {
    let ks=meta.at(k,default:())
    if ks.len()>0 {parbreak();v(8pt);block({set par(first-line-indent:0pt);[#l#ks.join(sep)]})}
  }
  if s("abstract")!=none {
    page-title([摘　　要]);s("abstract");terms("keywords_list",[关键词：],"；");pagebreak(weak:true)
  }
  if s("abstract-en")!=none {
    page-title([ABSTRACT],en:true);s("abstract-en");terms("keywords_en_list",[Key Words: ],"; ");pagebreak(weak:true)
  }
  page-title([目　　录])
  {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    show outline.entry.where(level:1): set text(font:hei)
    show outline.entry.where(level:1): set block(above:6pt)
    block(inset:(x:11mm),outline(title:none,indent:2em,depth:3))
  }
  pagebreak(weak:true)
  set page(numbering:"1",footer:footer(),
    header:align(center,{ text(font:cn,size:10.5pt)[河北北方学院学士学位论文]; v(0pt); line(length:100%,stroke:.45pt) }))
  counter(page).update(1)
  slots.body
  if slots.bibliography not in (none,[],[ ]) {
    pagebreak(weak:true)
    heading(numbering:none)[参考文献]
    render-bib(slots.bibliography,size:11pt,leading:7pt,entry-spacing:7pt)
  }
  if named and s("acknowledgements")!=none {pagebreak(weak:true);heading(numbering:none)[致　　谢];s("acknowledgements")}
  if s("appendix")!=none {pagebreak(weak:true);heading(numbering:none)[附　　录];s("appendix")}
}
