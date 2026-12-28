#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let mems=false
  let face=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:())
  let paper=if mems and g("paper_size",d:"letter")=="letter"{"us-letter"}else{"a4"}
  let margins=if mems{(top:1in,bottom:1in,left:.8in,right:.8in)}else{(top:1in,bottom:1in,left:.75in,right:.75in)}
  set page(paper:paper,margin:margins,columns:if mems{1}else{2},numbering:none,
    header-ascent:12mm,
    header:context if counter(page).get().first()==1{
      set text(font:face,size:10pt,weight:"bold")
      grid(columns:(1fr,1fr,1fr),align:(left,center,right),gutter:3mm,g("category"),if g("poster",d:false){[Poster]}else{[]},g("abstract_id"))
    })
  set columns(gutter:.25in)
  set text(font:face,size:if mems{10pt}else{11pt},lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:if mems{0pt}else{.25in},justify:true,leading:2pt,spacing:2pt)
  set heading(numbering:none)
  show heading:set text(font:face,size:if mems{11pt}else{11pt},weight:if mems{"regular"}else{"bold"})
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if mems{15pt}else{9pt},below:5pt,sticky:true)
  show heading:underline
  set figure(gap:4pt)
  set figure.caption(separator:[: ])
  show figure:set block(above:6pt,below:6pt)
  show figure.caption:set text(font:face,size:10pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  set table(inset:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:9pt)
  let title=block(width:100%,align(center,text(size:if mems{14pt}else{12pt},weight:"bold",upper(meta.title))))
  if mems{title;v(10pt)}else{place(top,scope:"parent",float:true,block(width:100%,{title;v(10pt)}))}
  if has(s("abstract")){
    block(above:8pt,below:5pt,sticky:true,strong(underline([Novelty / Progress Claim(s)])))
    strong(s("abstract"))
    parbreak()
  }
  slots.body
  if has(g("word_count")){
    v(8pt)
    block(strong([Word count: #g("word_count")]))
  }
  if has(s("ai-disclosure")){
    heading(numbering:none)[Use of AI]
    s("ai-disclosure")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    block(above:8pt,below:4pt,sticky:true,strong([References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:if mems{10pt}else{11pt},leading:2pt,entry-spacing:2pt)}
    else if has(s("bib_manual")){render-bib(s("bib_manual"),size:if mems{10pt}else{11pt},leading:2pt,entry-spacing:2pt)}
  }
  if has(s("figures")){
    if mems{
      set page(columns:2)
      s("figures")
    }else{
      pagebreak(weak:true)
      s("figures")
    }
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
}

