#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let val(k) = {
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let sv=meta.at("lang_code",default:"sv")=="sv"
  let tr(a,b)=if sv {a} else {b}
  let names=if not meta.is_blind {meta.authors.map(a=>a.name).filter(x=>x!="")} else {()}
  let named=not meta.is_blind
  let numbered=val("heading_mode")=="numbered"
  let work=("abstract","dedication","acknowledgements","preface","papers","abbreviations","body","bibliography","appendix","summary-sv","summary-en","vita").any(has)
  let degree=if val("degree")=="licentiate" {tr([Licentiatavhandling],[Licentiate Thesis])} else {tr([Doktorsavhandling],[Doctoral Thesis])}
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[Uppsala University Thesis]} else {meta.title},author:names)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:165mm,height:242mm,margin:(left:22.5mm,right:22.5mm,top:18mm,bottom:22mm),binding:left,numbering:none)
  set par(justify:true,leading:3pt,spacing:3pt,first-line-indent:12.75pt)
  show link:set text(fill:black)
  {
    set par(justify:false,leading:3pt,first-line-indent:0pt)
    align(center,{
      if val("series")!="" {
        block(text(size:11pt,[#val("series") #val("series_number")]))
        v(15mm)
      }
      block(text(size:20pt,meta.title))
      if meta.at("subtitle",default:"") not in ("",none,[]) {v(3mm);block(text(size:15pt,meta.subtitle))}
      v(15mm)
      if names.len()>0 {block(text(size:13pt,names.join(", ")))}
      v(1fr)
      block(degree)
      if val("department")!="" {block(val("department"))}
      block(tr([Uppsala universitet],[Uppsala University]))
      if val("year")!="" {v(3mm);val("year")}
    })
  }
  if work {
    pagebreak(weak:true)
    {
      set par(justify:false,first-line-indent:0pt,leading:3pt)
      if val("defence")!="" {block([#tr([Disputation:],[Public examination:]) #val("defence")])}
      if named and val("examiner")!="" {block([#tr([Opponent:],[Faculty examiner:]) #val("examiner")])}
      v(6mm)
      block(text(size:15pt,weight:"bold",tr([Sammanfattning],[Abstract])))
      if has("abstract") {v(4mm);s("abstract")}
      if meta.keywords_list.len()>0 {
        block([#text(style:"italic",tr([Nyckelord:],[Keywords:])) #meta.keywords_list.join(", ")])
      }
      if named and names.len()>0 and val("department")!="" {
        block(text(style:"italic",[#names.join(", "), #val("department"), #tr([Uppsala universitet],[Uppsala University])]))
      }
      if named and val("year")!="" and names.len()>0 {block([© #names.join(", ") #val("year")])}
      if val("isbn")!="" {block([ISBN #val("isbn")])}
      if val("urn")!="" {block([URN #val("urn")])}
    }
    pagebreak(to:"odd",weak:true)
    if named and has("dedication") {
      v(3fr)
      align(right,text(style:"italic",s("dedication")))
      v(1fr)
      pagebreak(to:"odd",weak:true)
    }
    let front(k,t)=if has(k) {
      block(text(size:18pt,t))
      v(84pt)
      s(k)
      pagebreak(to:"odd",weak:true)
    }
    if named {front("acknowledgements",tr([Tack],[Acknowledgements]));front("preface",tr([Förord],[Preface]))}
    if val("thesis_type")!="monograph" and has("papers") {
      {
        set par(first-line-indent:0pt)
        set enum(numbering:"I.")
        block(text(size:18pt,tr([Lista över delarbeten],[List of Papers])))
        v(84pt)
        s("papers")
      }
      pagebreak(to:"odd",weak:true)
    }
    set heading(numbering:if numbered {"1.1"} else {none})
    show heading.where(level:1):set text(size:18pt,weight:"regular")
    show heading.where(level:1):set block(above:0pt,below:84pt)
    show heading.where(level:2):set text(size:15pt,weight:"regular")
    show heading.where(level:2):set block(above:30pt,below:5pt)
    show heading.where(level:3):set text(size:13pt,weight:"regular")
    show heading.where(level:3):set block(above:20pt,below:5pt)
    show heading.where(level:4):set text(size:11pt,weight:"bold")
    show heading.where(level:4):set block(above:11pt,below:5pt)
    show heading.where(level:5):set text(size:11pt,style:"italic")
    show heading.where(level:5):set block(above:11pt,below:5pt)
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Innehåll],[Contents]))
      outline(title:none,depth:3)
    }
    if has("abbreviations") {
      pagebreak(weak:true)
      block(text(size:18pt,tr([Förkortningar],[Abbreviations])))
      v(84pt)
      s("abbreviations")
    }
    pagebreak(to:"odd",weak:true)
    set page(numbering:"1",footer:context align(if calc.odd(here().page()) {right} else {left},counter(page).display()))
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show figure:set block(above:9pt,below:9pt)
    set figure(numbering:if numbered {n=>[#counter(heading).get().first().#n]} else {"1"},gap:6pt)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(justify:false,leading:1pt,first-line-indent:0pt)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:1pt,first-line-indent:0pt)
    set table(inset:4pt,align:left+top)
    set math.equation(numbering:if numbered {n=>[(#counter(heading).get().first().#n)]} else {"(1)"},number-align:right)
    if has("body") {s("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Referenser],[References]))
      render-bib(s("bibliography"),size:10pt,leading:1pt,entry-spacing:3pt,hanging-indent:10mm)
    }
    if has("appendix") {
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:tr([Bilaga],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      s("appendix")
    }
    let sec(k,t)=if has(k) {heading(level:1,numbering:none,t);s(k)}
    sec("summary-sv",[Sammanfattning på svenska])
    sec("summary-en",[Summary in English])
    if named {sec("vita",[Curriculum vitae])}
  }
}
