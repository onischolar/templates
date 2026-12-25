#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let vstr(k) = {
    let a=meta.at(k,default:"")
    if a==none {""} else {a}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let sv=meta.at("lang_code",default:"sv")=="sv"
  let tr(a,b)=if sv {a} else {b}
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let paper=vstr("paper")
  let width=if paper=="e5" {155mm} else if paper=="a4" {210mm} else {169mm}
  let height=if paper=="e5" {220mm} else if paper=="a4" {297mm} else {239mm}
  let margin=if paper=="e5" {17mm} else if paper=="a4" {30mm} else {20mm}
  let body-font=("Times New Roman",)+latin-serif
  let small-font=("Arial",)+latin-sans
  let numbered=vstr("numbering")=="numbered"
  let compile=vstr("form")!="monograph"
  let work=("abstract","copyright","dedication","acknowledgements","preface","summary-en","summary-sv","popular-summary","abbreviations","papers","contributions","body","bibliography","appendix","vita","publications").any(has)
  let lines(k)={
    for item in vstr(k).split(regex(";[ ]*")).filter(a=>a!="") {block(item)}
  }
  let logo()=if has("university-logo"){
    {
      show figure:set figure(numbering:none,outlined:false)
      show figure.caption:_=>none
      show figure:set align(center)
      show image:set image(height:32mm,width:auto,fit:"contain")
      s("university-logo")
    }
  } else {block(height:32mm)}
  let title-group()={
    align(center,{
      v(if paper=="e5" {9mm} else {17mm})
      block(text(size:24pt,meta.title))
      if meta.at("subtitle",default:"") not in (none,"",[]) {
        v(10pt)
        block(text(size:16pt,meta.subtitle))
      }
      if names.len()>0 {v(if paper=="e5" {13mm} else {24mm});block(text(size:12pt,names.join(", ")))}
      v(if paper=="e5" {8mm} else {12mm})
      logo()
    })
  }
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,"",[]) {[Lund University Doctoral Dissertation]} else {meta.title},author:names)
  set text(font:body-font,size:11pt,lang:tr("sv","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:width,height:height,margin:(top:margin,bottom:margin+5mm,left:margin,right:margin),numbering:"1",number-align:right+bottom,footer:context align(if calc.odd(here().page()) {right} else {left},counter(page).display()))
  set par(justify:true,leading:2pt,spacing:8pt)
  show link:set text(fill:black)
  if work and vstr("half_title")=="on" {
    v(42mm)
    align(center,meta.title)
    pagebreak(weak:true)
    v(1fr)
    pagebreak(weak:true)
  }
  {
    set par(justify:false,leading:2pt,spacing:6pt)
    title-group()
    v(if paper=="e5" {6mm} else {8mm})
    align(center,{
      block([DOCTORAL DISSERTATION])
      if vstr("degree")!="" or vstr("faculty")!="" {
        block([Doctoral dissertation #if vstr("degree")!="" {[for the degree of #vstr("degree")]} #if vstr("faculty")!="" {[at the #vstr("faculty")]} at Lund University#if vstr("defence")!="" {[ to be publicly defended on #vstr("defence")]}#if vstr("venue")!="" {[ in #vstr("venue")]}])
      }
      if named and vstr("opponent")!="" {block(emph([Faculty opponent]));block(vstr("opponent"))}
    })
  }
  if work {
    pagebreak(weak:true)
    {
      set text(font:small-font,size:8pt,lang:"en")
      set par(justify:false,leading:1.2pt,spacing:3pt)
      let cell(title,content)=block([#strong(title) #content])
      let row(a,b)=grid(columns:(1fr,1fr),column-gutter:8pt,align:left+top,a,b)
      block([#strong([Organization:]) LUND UNIVERSITY])
      row(cell([Document name:],[DOCTORAL DISSERTATION]),cell([Date of issue:],vstr("issue_date")))
      row(cell([Author(s):],names.join(", ")),cell([Sponsoring organization:],if named {vstr("funding")} else {""}))
      cell([Title and subtitle:],[#meta.title #if meta.at("subtitle",default:"") not in (none,"",[]) {meta.subtitle}])
      block(strong([Abstract:]))
      if has("abstract") {set par(justify:false,leading:2pt,spacing:3pt);s("abstract")}
      v(1fr)
      cell([Key words:],vstr("keywords"))
      row(cell([Classification system and/or index terms:],vstr("classification")),cell([Supplementary bibliographical information:],vstr("data_details")))
      row(cell([Language:],tr([Swedish],[English])),cell([Number of pages:],context counter(page).final().first()))
      cell([ISSN and key title:],vstr("issn"))
      cell([ISBN:],vstr("isbn"))
      grid(columns:(1fr,0.5fr,1fr),column-gutter:6pt,align:left+top,cell([Recipient’s notes:],vstr("recipient_notes")),cell([Price:],vstr("price")),cell([Security classification:],vstr("security")))
      v(10pt)
      block([I, the undersigned, being the copyright owner of the abstract of the above-mentioned dissertation, hereby grant to all reference sources permission to publish and disseminate the abstract of the above-mentioned dissertation.])
      v(14pt)
      row([Signature #line(length:24mm,stroke:.4pt)],[Date #vstr("signature_date")])
    }
    pagebreak(weak:true)
    {
      set par(justify:false,leading:2pt,spacing:6pt)
      title-group()
    }
    pagebreak(weak:true)
    {
      set text(font:small-font,size:8pt)
      set par(justify:false,leading:1.5pt,spacing:5pt)
      v(33mm)
      block(text(weight:"bold",tr([Upphovsrätt],[Copyright])))
      if named and vstr("copyright")!="" {lines("copyright")}
      if has("copyright") {s("copyright")}
      if vstr("cover_credit")!="" {v(6pt);block([#tr([Omslagsbild:],[Cover image:]) #vstr("cover_credit")])}
      v(12pt)
      block(tr([Utgiven av:],[Published by:]))
      if vstr("department")!="" {block(vstr("department"))}
      if vstr("faculty")!="" {block(vstr("faculty"))}
      block(tr([Lunds universitet],[Lund University]))
      if vstr("publication_year")!="" {block([Lund #vstr("publication_year")])}
      if vstr("isbn")!="" {v(12pt);block([ISBN #vstr("isbn")])}
      if vstr("issn")!="" {block(vstr("issn"))}
    }
    pagebreak(weak:true)
    if named and has("dedication"){v(40mm);align(right,emph(s("dedication")));pagebreak(weak:true)}
    set heading(numbering:if numbered {"1.1"} else {none})
    show heading:set text(font:body-font,weight:"regular")
    show heading.where(level:1):set text(size:24pt)
    show heading.where(level:1):set block(above:0pt,below:75pt)
    show heading.where(level:2):set text(size:16pt)
    show heading.where(level:2):set block(above:30pt,below:12pt)
    show heading.where(level:3):set text(size:12pt,weight:"bold")
    show heading.where(level:3):set block(above:24pt,below:8pt)
    show heading.where(level:4):set text(size:11pt,style:"italic")
    show heading.where(level:4):set block(above:12pt,below:8pt)
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    let sec(k,title)=if has(k){heading(level:1,numbering:none,title);s(k)}
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Innehållsförteckning],[Table of Contents]))
      outline(title:none,depth:3)
    }
    context {
      let images=query(figure.where(kind:image)).filter(f=>f.outlined and f.caption!=none)
      let tables=query(figure.where(kind:table)).filter(f=>f.outlined and f.caption!=none)
      if images.len()>0 or tables.len()>0 {
        pagebreak(weak:true)
        if images.len()>0 {heading(level:2,numbering:none,outlined:true,tr([Figurförteckning],[List of figures]));outline(title:none,target:figure.where(kind:image))}
        if tables.len()>0 {heading(level:2,numbering:none,outlined:true,tr([Tabellförteckning],[List of tables]));outline(title:none,target:figure.where(kind:table))}
      }
    }
    sec("summary-en",[Abstract])
    sec("summary-sv",[Sammanfattning])
    sec("popular-summary",[Populärvetenskaplig sammanfattning])
    sec("abbreviations",tr([Förkortningar],[Abbreviations]))
    if named {
      sec("preface",tr([Förord],[Preface]))
      sec("acknowledgements",tr([Tack],[Acknowledgements]))
    }
    if compile {sec("papers",tr([Ingående arbeten],[List of appended papers]))}
    sec("contributions",tr([Författarens bidrag],[Author’s contribution to listed publications]))
    set figure(numbering:"1",gap:8pt)
    show figure.where(kind:image):set figure(supplement:tr([Figur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabell],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(font:small-font,size:8pt,weight:"bold")
    show figure.caption:set block(width:100%,sticky:true)
    show figure.caption:set align(left)
    show figure.caption:set par(justify:false,leading:2pt)
    show figure:set align(left)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(font:small-font,size:8pt)
    show table.cell.where(y:0):set table.cell(fill:rgb("#bad3dc"))
    set math.equation(numbering:"(1)",number-align:right)
    show footnote.entry:set text(size:9pt)
    if has("body"){s("body")}
    if has("bibliography"){
      heading(level:1,numbering:none,tr([Referenser],[References]))
      render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt,hanging-indent:8mm)
    }
    if has("appendix"){
      counter(heading).update(0)
      set heading(numbering:if numbered {"A.1"} else {none},supplement:tr([Bilaga],[Appendix]))
      if numbered {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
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
      s("appendix")
    }
    if named {sec("publications",tr([Publikationer],[Publications]));sec("vita",[Curriculum vitae])}
  }
}
