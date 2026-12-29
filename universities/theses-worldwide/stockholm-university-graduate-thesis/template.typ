#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let strval(k)={
    let a=meta.at(k,default:"")
    if a==none {""} else {a}
  }
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let sv=meta.at("lang_code",default:"sv")=="sv"
  let tr(a,b)=if sv {a} else {b}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let draft=strval("output")=="review"
  let a4=strval("paper")=="a4"
  let numbered=strval("numbering")=="numbered"
  let rom=strval("front_numbering")=="roman"
  let kind=if strval("degree")=="licentiate" {tr([Licentiatavhandling],[Licentiate Thesis])} else {tr([Doktorsavhandling],[Doctoral Dissertation])}
  let work=("abstract","summary-en","summary-sv","acknowledgements","preface","papers","contributions","abbreviations","body","bibliography","appendix","vita","publications").any(has)
  let body-font=("Times New Roman",)+latin-serif
  let contents-font=("Arial",)+latin-sans
  show:oni-academic-defaults.with(quote-inset:(left:12.75pt,right:12.75pt,top:0pt,bottom:0pt))
  show:oni-figures
  set document(title:if meta.title in (none,"",[]) {[Stockholm University Thesis]} else {meta.title},author:names)
  set text(font:body-font,size:11pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:if a4 {210mm} else {165mm},height:if a4 {297mm} else {242mm},margin:(top:18mm,bottom:22mm,left:22.5mm,right:22.5mm),numbering:none,binding:left)
  set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:12.75pt)
  show link:set text(fill:black)
  if draft or not work {
    {
      set par(justify:false,leading:3pt,first-line-indent:0pt)
      align(center,{
        v(30mm)
        block(text(size:20pt,meta.title))
        if meta.at("subtitle",default:"") not in (none,"",[]) {v(6pt);block(text(size:15pt,meta.subtitle))}
        v(18pt)
        if names.len()>0 {block(text(size:13pt,names.join(", ")))}
        v(1fr)
        block(kind)
        if strval("department")!="" {block(strval("department"))}
        block(tr([Stockholms universitet],[Stockholm University]))
        if strval("year")!="" {block(strval("year"))}
      })
    }
    if work {pagebreak(weak:true)}
  }
  if work {
    set heading(numbering:if numbered {"1.1"} else {none})
    show heading:set text(font:body-font,weight:"regular")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set block(above:0pt,below:84pt)
    show heading.where(level:2):set text(size:15pt)
    show heading.where(level:2):set block(above:30pt,below:5pt)
    show heading.where(level:3):set text(size:13pt)
    show heading.where(level:3):set block(above:20pt,below:4pt)
    show heading.where(level:4):set text(size:11pt,weight:"bold")
    show heading.where(level:4):set block(above:11pt,below:2pt)
    show heading.where(level:5):set text(size:11pt,style:"italic")
    show heading.where(level:5):set block(above:11pt,below:2pt)
    if rom {counter(page).update(1)}
    set page(numbering:if rom {"i"} else {none},footer:if rom {context align(if calc.odd(counter(page).get().first()) {right} else {left},counter(page).display())} else {none})
    context if query(heading.where(outlined:true)).len()>0 or has("body") {
      heading(level:1,numbering:none,outlined:false,tr([Innehåll],[Contents]))
      {
        set text(font:contents-font,size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
        show outline.entry.where(level:1):set text(size:10pt)
        show outline.entry.where(level:2):set text(size:8.5pt)
        show outline.entry.where(level:3):set text(size:8.5pt)
        show outline.entry.where(level:4):set text(size:8.5pt)
        show outline.entry.where(level:5):set text(size:8.5pt)
        outline(title:none,depth:5,indent:12.75pt)
      }
      pagebreak(weak:true)
    }
    let front(k,t)=if has(k) {
      heading(level:1,numbering:none,outlined:false,t)
      get(k)
      pagebreak(weak:true)
    }
    front("abstract",[Abstract])
    front("summary-en",[Summary])
    front("summary-sv",[Sammanfattning])
    if named {
      front("preface",tr([Förord],[Preface]))
      front("acknowledgements",tr([Tack],[Acknowledgements]))
    }
    if strval("form")!="monograph" {front("papers",tr([Lista över delarbeten],[List of papers]))}
    front("contributions",tr([Författarens bidrag],[Author contributions]))
    front("abbreviations",tr([Förkortningar],[Abbreviations]))
    if has("body") or has("bibliography") or has("appendix") or has("publications") or has("vita") {
      pagebreak(weak:true)
      counter(page).update(1)
      set page(numbering:"1",footer:context align(if calc.odd(counter(page).get().first()) {right} else {left},counter(page).display()))
      show heading.where(level:1): h=>{pagebreak(weak:true);h}
      show heading:set par(first-line-indent:0pt,justify:false)
      show quote:set text(size:10pt)
      show quote.where(block:true):set block(above:13pt,below:13pt)
      show figure:set block(above:13pt,below:10pt)
      set figure(numbering:"1",gap:7pt)
      show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
      show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.caption:set text(size:10pt,style:"italic")
      show figure.caption:set par(justify:false,leading:1pt,first-line-indent:0pt)
      show figure.caption:set block(sticky:true)
      show footnote.entry:set text(size:9pt)
      show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
      set table(inset:4pt,align:left+top)
      set math.equation(numbering:"(1)",number-align:right)
      if has("body"){get("body")}
      if has("bibliography"){
        heading(level:1,numbering:none,tr([Referenser],[References]))
        render-bib(get("bibliography"),size:10pt,leading:1pt,entry-spacing:3pt,hanging-indent:17pt)
      }
      if has("appendix"){
        counter(heading).update(0)
        if numbered {
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
        }
        set heading(numbering:if numbered {"A.1"} else {none},supplement:tr([Bilaga],[Appendix]))
        show heading.where(level:1):h=>{
          if numbered and h.numbering!=none {
            counter(figure.where(kind:image)).update(0)
            counter(figure.where(kind:table)).update(0)
            counter(math.equation).update(0)
          }
          h
        }
        set figure(numbering:if numbered {n=>[#numbering("A",counter(heading).get().first()).#n]} else {"1"})
        set math.equation(numbering:if numbered {n=>[(#numbering("A",counter(heading).get().first()).#n)]} else {"(1)"})
        get("appendix")
      }
      if named {
        if has("publications"){heading(level:1,numbering:none,tr([Publikationer],[Publications]));get("publications")}
        if has("vita"){heading(level:1,numbering:none,[Curriculum vitae]);get("vita")}
      }
    }
  }
}
