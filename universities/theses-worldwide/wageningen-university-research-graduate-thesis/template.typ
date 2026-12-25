#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let get(k)=slots.at(k,default:none)
  let has(k)=get(k) not in (none,[],[ ])
  let val(k)={let a=meta.at(k,default:"");if a==none {""} else {a}}
  let nl=meta.at("lang_code",default:"en")=="nl"
  let tr(a,b)=if nl {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let full=val("output")!="manuscript"
  let a4=val("paper")=="a4"
  let sz=if a4 {12pt} else {11pt}
  let base=if a4 {20pt} else {18.6pt}
  let lead=base - sz
  let work=("propositions","body","abstract","summary-en","summary-other","bibliography","appendix","contributions","ai-disclosure","acknowledgements","training","publications","vita").any(has)
  let lines(s)={for x in s.split("\n") {if x=="" {v(6pt)} else {block(x)}}}
  let group(k,l)=if named and val(k)!="" {block(text(weight:"bold",l));lines(val(k));v(8pt)}
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[], "") {[Doctoral thesis]} else {meta.title},author:authors)
  set text(font:latin-serif,size:sz,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(paper:if a4 {"a4"} else {"a5"},margin:(top:if a4 {25mm} else {20mm},bottom:if a4 {25mm} else {20mm},inside:if a4 {25mm} else {20mm},outside:if a4 {25mm} else {15mm}),binding:left,numbering:none)
  show link:set text(fill:black)
  let cover()= {
    set par(justify:false,leading:5pt,spacing:5pt)
    align(center,{
      v(1fr)
      block(text(font:latin-sans,weight:"bold",size:if a4 {22pt} else {18pt},meta.title))
      v(base)
      if authors.len()>0 {block(text(size:sz+2pt,authors.join(", ")))}
      if val("year")!="" {block(val("year"))}
      if not full and named and val("promotors")!="" {
        v(2*base)
        block(tr([Promotoren],[Promotors]))
        lines(val("promotors"))
      }
      v(1fr)
    })
  }
  cover()
  if work {
    pagebreak(weak:true)
    if full {
      if named and has("propositions") {
        {
          set par(justify:false,first-line-indent:0pt,leading:4pt,spacing:4pt)
          block(text(weight:"bold",size:sz+1pt,tr([Stellingen],[Propositions])))
          v(base)
          get("propositions")
          v(1fr)
          block(tr([Stellingen behorende bij het proefschrift, getiteld],[Propositions belonging to the thesis, entitled]))
          block(meta.title)
          if authors.len()>0 {block(authors.join(", "))}
          if val("defense_date")!="" {block([Wageningen, #val("defense_date")])}
        }
        pagebreak(weak:true)
      }
      counter(page).update(1)
      {
        set text(font:latin-sans,size:sz)
        set par(justify:false,leading:4pt,spacing:4pt)
        align(center,{
          v(6mm)
          block(text(size:if a4 {20pt} else {16pt},weight:"bold",meta.title))
          v(1fr)
          if authors.len()>0 {block(text(weight:"bold",authors.join(", ")))}
          v(7mm)
        })
      }
      pagebreak(weak:true)
      {
        set text(font:latin-sans,size:if a4 {11pt} else {10pt})
        set par(justify:false,leading:3pt,spacing:3pt)
        v(1fr)
        block(text(weight:"bold",tr([Promotiecommissie],[Thesis committee])))
        v(8pt)
        group("promotors",tr([Promotoren],[Promotors]))
        group("copromotors",tr([Copromotoren],[Co-promotors]))
        group("committee",tr([Overige leden],[Other members]))
        if named and val("graduate_school")!="" {
          v(8pt)
          block(tr([Dit onderzoek is uitgevoerd binnen de graduate school #val("graduate_school").],[This research was conducted under the auspices of the #val("graduate_school").]))
        }
      }
      pagebreak(weak:true)
      {
        set text(font:latin-sans,size:if a4 {11pt} else {10pt})
        set par(justify:false,leading:4pt,spacing:4pt)
        align(center,{
          v(8mm)
          block(text(size:if a4 {20pt} else {16pt},weight:"bold",meta.title))
          v(2*base)
          if authors.len()>0 {block(text(weight:"bold",authors.join(", ")))}
          v(1fr)
          block(text(weight:"bold",tr([Proefschrift],[Thesis])))
          block(tr([ter verkrijging van de graad van doctor],[submitted in fulfilment of the requirements for the degree of doctor]))
          block(tr([aan Wageningen University],[at Wageningen University]))
          block(tr([op gezag van de rector magnificus,],[by the authority of the Rector Magnificus,]))
          if val("rector")!="" {block(val("rector"))}
          block(tr([ten overstaan van een door het\ College voor Promoties ingestelde commissie],[in the presence of the\ Thesis Committee appointed by the Academic Board]))
          block(tr([in het openbaar te verdedigen],[to be defended in public]))
          if val("defense_date")!="" {block(val("defense_date"))}
          if val("defense_time_venue")!="" {block(val("defense_time_venue"))}
          v(6mm)
        })
      }
      pagebreak(weak:true)
      {
        set text(font:latin-sans,size:if a4 {11pt} else {10pt})
        set par(justify:false,leading:3pt,spacing:3pt)
        v(1fr)
        if authors.len()>0 {block(authors.join(", "))}
        block(meta.title)
        if val("pages")!="" {block([#val("pages") pages.])}
        v(base)
        block([PhD thesis, Wageningen University, Wageningen, #tr([Nederland],[the Netherlands]) #if val("year")!="" {[(#val("year"))]}])
        let stated=()
        if has("bibliography") {stated.push([With references])}
        if nl and has("abstract") and has("summary-en") {stated.push([with summaries in Dutch and English])}
        if not nl and (has("abstract") or has("summary-en")) {stated.push([with summary in English])}
        if stated.len()>0 {block(stated.join([, ]))}
        if val("isbn")!="" {block([ISBN: #val("isbn")])}
        if val("doi")!="" {block([DOI: #val("doi")])}
      }
      pagebreak(weak:true)
    }
    set heading(numbering:(..n)=>if n.pos().len()==1 {[#tr([Hoofdstuk],[Chapter]) #n.pos().first():]} else {[#numbering("1.1",..n.pos())]},supplement:[])
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:if a4 {20pt} else {17pt})
    show heading.where(level:2):set text(size:sz+1pt)
    show heading.where(level:2):set block(above:lead - 1pt,below:lead)
    if has("body") {
      heading(level:1,numbering:none,outlined:false,tr([Inhoud],[Contents]))
      {set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead);outline(title:none,depth:3,indent:12pt)}
      pagebreak(weak:true)
    }
    counter(page).update(1)
    set page(numbering:"1",footer:context align(if calc.odd(counter(page).get().first()) {right} else {left},text(size:9pt,counter(page).display())))
    show heading.where(level:2):set block(above:lead + base - 1pt,below:lead)
    set par(spacing:lead + base/2)
    show heading:set block(above:lead + base,below:lead)
    show heading.where(level:1):h=>{pagebreak(weak:true);h}
    show figure:set block(above:base,below:base)
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:5pt)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:9pt)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    show heading.where(level:1):h=>{
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    if has("body") {get("body")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Literatuur],[References]))
      render-bib(get("bibliography"),size:sz,leading:3pt,entry-spacing:3pt,hanging-indent:18pt)
    }
    let section(k,title,language:tr("nl","en"))=if has(k) {heading(level:1,numbering:none,title);{set text(lang:language);get(k)}}
    section("abstract",tr([Nederlandse samenvatting],[English summary]))
    if has("summary-en") {
      heading(level:1,numbering:none,[English summary])
      {set text(lang:"en");if val("title_en")!="" {block(text(weight:"bold",val("title_en")))};get("summary-en")}
    }
    section("summary-other",tr([Samenvatting],[Summary]))
    if has("appendix") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      get("appendix")
    }
    if named {
      section("acknowledgements",tr([Dankwoord],[Acknowledgements]))
      section("training",tr([Opleidings- en begeleidingsplan],[Completed Training and Supervision Plan]))
      section("publications",tr([Publicaties],[List of publications]))
      section("vita",[Curriculum vitae])
      if has("contributions") or has("ai-disclosure") {
        heading(level:1,numbering:none,tr([Auteursverklaring],[Authorship statement]))
        if has("contributions") {get("contributions")}
        if has("ai-disclosure") {get("ai-disclosure")}
      }
      if full and ("funder","printing_funder","cover_credit","printer").any(k=>val(k)!="") {
        pagebreak(weak:true)
        set page(numbering:none,footer:none,header:none)
        set par(justify:false,first-line-indent:0pt)
        if val("funder")!="" {block(tr([Het onderzoek in dit proefschrift werd financieel ondersteund door #val("funder").],[The research described in this thesis was financially supported by #val("funder").]))}
        if val("printing_funder")!="" {block(tr([Voor de financiële ondersteuning van de vermenigvuldiging van dit proefschrift gaat erkentelijkheid uit naar #val("printing_funder").],[Financial support from #val("printing_funder") for printing this thesis is gratefully acknowledged.]))}
        v(1fr)
        if val("cover_credit")!="" {block(tr([Ontwerp omslag door #val("cover_credit")],[Cover design by #val("cover_credit")]))}
        if val("printer")!="" {block(tr([Gedrukt door #val("printer")],[Printed by #val("printer")]))}
      }
    }
  }
}
