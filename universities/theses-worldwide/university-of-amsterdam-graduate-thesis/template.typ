#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let nl=meta.at("lang_code",default:"nl")=="nl"
  let tr(a,b)=if nl {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let full=val("output")!="manuscript"
  let a4=val("paper")=="a4"
  let size=if a4 {12pt} else {10pt}
  let base=if a4 {18pt} else {14pt}
  let leading=base - size
  let work=("preface","papers","contributions","abbreviations","body","bibliography","appendix","abstract","summary-nl","summary-en","vita","acknowledgements","publications").any(has)
  let committee-line(s)=s.split("\n").filter(x=>x!="").map(x=>{
    let p=x.split("|")
    (p.first(),if p.len()>1 {p.slice(1).join("|")} else {""})
  })
  let group(label,s)=if s!="" {
    let rows=committee-line(s)
    rows.enumerate().map(item=>{
      let (i,row)=item
      (if i==0 {emph(label)} else {[]},row.first(),row.last())
    })
  } else {()}
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,"",[]) {[University of Amsterdam Thesis]} else {meta.title},author:authors)
  set text(font:latin-serif,size:size,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:if a4 {210mm} else {170mm},height:if a4 {297mm} else {240mm},margin:(top:if a4 {27mm} else {25mm},bottom:if a4 {25mm} else {20mm},inside:27mm,outside:20mm),binding:left,numbering:none)
  set par(justify:true,leading:leading,spacing:leading,first-line-indent:12pt)
  show link:set text(fill:black)
  let titlepage()={
    set text(font:latin-serif,lang:"nl",size:if a4 {11pt} else {8.91pt})
    set par(justify:false,first-line-indent:0pt,leading:if a4 {5pt} else {6.46pt})
    align(center,{
      v(if a4 {30mm} else {18mm})
      block(text(size:if a4 {14pt} else {11.34pt},meta.title))
      if val("subtitle")!="" {block(text(size:if a4 {13pt} else {11.34pt},meta.subtitle))}
      v(if a4 {32mm} else {29mm})
      block(text(size:if a4 {15pt} else {12.96pt},[ACADEMISCH PROEFSCHRIFT]))
      v(12pt)
      [ter verkrijging van de graad van doctor\ aan de Universiteit van Amsterdam\ op gezag van de Rector Magnificus\ ten overstaan van een door het College voor Promoties ingestelde commissie,]
      if val("defense_venue")!="" {linebreak();[in het openbaar te verdedigen #val("defense_venue")]}
      if val("defense_date")!="" {linebreak();[op #val("defense_date")]}
      v(18pt)
      if authors.len()>0 {block([door #authors.join(", ")])}
      if named and val("place_birth")!="" {block([geboren te #val("place_birth")])}
    })
  }
  if not work {
    titlepage()
  }
  if work {
    if full {
      {
        set par(first-line-indent:0pt,justify:false,leading:5pt)
        align(center,{
          v(27mm)
          block(text(font:latin-sans,size:if a4 {24pt} else {20pt},weight:"bold",meta.title))
          if val("subtitle")!="" {v(base);block(text(font:latin-sans,size:if a4 {17pt} else {15pt},meta.subtitle))}
          v(5*base)
          if authors.len()>0 {block(text(font:latin-sans,size:15pt,authors.join(", ")))}
        })
      }
      pagebreak(weak:true)
      {
        set par(first-line-indent:0pt,justify:false)
        v(1fr)
        block(meta.title)
        if authors.len()>0 {block(authors.join(", "))}
        block(tr([Proefschrift, Universiteit van Amsterdam],[PhD thesis, University of Amsterdam]))
        if val("faculty")!="" {block(val("faculty"))}
        if named and val("cover_credit")!="" {block([#tr([Omslag:],[Cover:]) #val("cover_credit")])}
        if named and val("layout_credit")!="" {block([#tr([Vormgeving:],[Layout:]) #val("layout_credit")])}
        if val("publisher")!="" {block([#tr([Druk:],[Printed by:]) #val("publisher")])}
        if val("isbn")!="" {block([ISBN: #val("isbn")])}
        if named and val("year")!="" and authors.len()>0 {v(base);block([Copyright © #val("year") #authors.join(", ")])}
      }
      pagebreak(weak:true)
      titlepage()
      pagebreak(weak:true)
    }
    set page(numbering:"i",footer:context align(if calc.odd(counter(page).get().first()) {right} else {left},text(font:latin-sans,size:10pt,counter(page).display())))
    if full and named and (("supervisors","cosupervisors","committee","faculty").any(k=>val(k)!="")) {
      {
        set text(font:latin-serif,lang:"nl",size:if a4 {11pt} else {9pt})
        set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:5pt)
        text(weight:"bold",style:"italic",[Promotiecommissie])
        v(base)
        let rows=(group([Promotor(es):],val("supervisors"))+group([Copromotor(en):],val("cosupervisors"))+group([Overige leden:],val("committee"))).flatten()
        if rows.len()>0 {
          grid(columns:(29%,34%,1fr),column-gutter:5pt,row-gutter:5pt,align:left+top,..rows)
        }
        if val("faculty")!="" {v(2*base);block(val("faculty"))}
      }
      pagebreak(weak:true)
    }
    if named and val("funding")!="" {
      set par(first-line-indent:0pt)
      block([#tr([Het onderzoek voor/de publicatie van dit proefschrift is financieel ondersteund door],[The research for/publication of this doctoral thesis received financial assistance from]) #val("funding").])
      pagebreak(weak:true)
    }
    set heading(numbering:"1.1")
    show heading:set text(font:latin-sans,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading.where(level:1):set text(size:if a4 {22pt} else {18pt})
    show heading.where(level:1):set block(above:base,below:base)
    show heading.where(level:2):set text(size:if a4 {15pt} else {13pt})
    show heading.where(level:2):set block(above:base,below:base - size)
    show heading.where(level:3):set text(size:if a4 {13pt} else {11pt})
    show heading.where(level:3):set block(above:base,below:base - size)
    let front(k,title)=if has(k) {heading(level:1,numbering:none,title);get(k);pagebreak(weak:true)}
    if has("body") {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of contents]))
      {set par(first-line-indent:0pt,leading:leading,spacing:leading);outline(title:none,depth:4,indent:12pt)}
      pagebreak(weak:true)
      context if query(figure.where(kind:table)).len()>0 {
        heading(level:1,numbering:none,tr([Tabellenlijst],[List of tables]))
        {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:table))}
        pagebreak(weak:true)
      }
      context if query(figure.where(kind:image)).len()>0 {
        heading(level:1,numbering:none,tr([Figurenlijst],[List of figures]))
        {set par(first-line-indent:0pt);outline(title:none,target:figure.where(kind:image))}
        pagebreak(weak:true)
      }
    }
    front("abbreviations",tr([Afkortingen],[List of abbreviations]))
    if named {front("preface",tr([Voorwoord],[Preface]))}
    front("papers",tr([Publicaties],[Publications]))
    front("contributions",tr([Bijdragen van auteurs],[Author contributions]))
    set page(numbering:"1",footer:context align(if calc.odd(counter(page).get().first()) {right} else {left},text(font:latin-sans,size:10pt,counter(page).display())))
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    show figure:set block(above:base,below:base)
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:5pt)
    show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:if a4 {10pt} else {9pt})
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show figure.caption:set block(sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:if a4 {10pt} else {9pt})
    show footnote.entry:set text(size:if a4 {10pt} else {8pt})
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body"){get("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Referenties],[References]))
      render-bib(get("bibliography"),size:if a4 {11pt} else {9pt},leading:4pt,entry-spacing:3pt,hanging-indent:18pt)
    }
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      get("appendix")
    }
    let summary(k,label,title,lang)=if has(k) {
      heading(level:1,numbering:none,label)
      {
        set text(lang:lang)
        if title not in (none,"",[]) {block(text(weight:"bold",title));v(base)}
        get(k)
      }
    }
    if nl {
      if has("summary-nl") {summary("summary-nl",[Samenvatting],meta.title,"nl")} else {summary("abstract",[Samenvatting],meta.title,"nl")}
      if full {summary("summary-en",[Summary],val("title_en"),"en")}
    } else {
      if has("summary-en") {summary("summary-en",[Summary],meta.title,"en")} else {summary("abstract",[Summary],meta.title,"en")}
      if full {summary("summary-nl",[Samenvatting],val("title_nl"),"nl")}
    }
    if named and has("vita") {heading(level:1,numbering:none,[Curriculum vitae]);get("vita")}
    if named and has("acknowledgements") {heading(level:1,numbering:none,tr([Dankwoord],[Acknowledgements]));get("acknowledgements")}
    if named and has("publications") {heading(level:1,numbering:none,tr([Overige publicaties],[Other publications]));get("publications")}
  }
}
