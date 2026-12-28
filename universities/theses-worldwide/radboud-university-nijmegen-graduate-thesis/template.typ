#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={let x=meta.at(k,default:"");if x==none {""} else {x}}
  let nl=meta.at("lang_code",default:"nl")=="nl"
  let tr(a,b)=if nl {a} else {b}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let draft=val("paper")=="a4"
  let sz=if draft {12pt} else {11pt}
  let base=1.5*sz
  let lead=base - sz
  let work=("abstract","summary-other","acknowledgements","abbreviations","body","bibliography","appendix","data-management","contributions","vita").any(has) or (nl and val("title_en")!="")
  let lines(t)={for v in t.split("\n") {if v!="" {block(v)}}}
  show:oni-academic-defaults
  show:oni-figures
  set document(title:if meta.title in (none,[],"") {tr([Proefschrift],[Dissertation])} else {meta.title},author:authors)
  set text(font:latin-serif,size:sz,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  set page(width:if draft {210mm} else {170mm},height:if draft {297mm} else {240mm},margin:(top:if draft {25mm} else {20mm},bottom:if draft {25mm} else {20mm},inside:if draft {30mm} else {20mm},outside:if draft {25mm} else {20mm}),binding:left,numbering:none)
  show link:set text(fill:black)
  if named and val("output")!="propositions" and has("propositions") {block(width:100%,above:6pt,below:6pt,tr([De stellingen worden afzonderlijk ingediend. Kies Stellingen bij de uitvoeropties.],[Propositions are submitted separately. Select Propositions in the export options.]))}
  if val("output")=="propositions" {
    if named {
      set par(justify:false,first-line-indent:0pt)
      block(text(size:sz+4pt,weight:"bold",tr([Stellingen],[Propositions])))
      if has("propositions") {s("propositions")}
      v(1fr)
      block(meta.title)
      if authors.len()>0 {block(authors.join(", "))}
      if val("defense_date")!="" {block(val("defense_date"))}
    } else {block(meta.title)}
  } else {
    {
      set text(font:latin-sans,size:sz,lang:"nl")
      set par(justify:false,leading:lead,spacing:lead)
      align(center,{
        v(15mm)
        block(text(size:sz+3pt,weight:"bold",meta.title))
        if val("subtitle")!="" {block(val("subtitle"))}
        v(base)
        block([Proefschrift ter verkrijging van de graad van doctor\
          aan de Radboud Universiteit Nijmegen\
          op gezag van de rector magnificus #if val("rector")=="" {[prof. dr. J.M. Sanders]} else {val("rector")},\
          volgens besluit van het college voor promoties\
          in het openbaar te verdedigen #if named and val("defense_date")!="" {[op]}])
        if named and val("defense_date")!="" {v(base);block(val("defense_date"))}
        if named and val("defense_time")!="" {block([om #val("defense_time") uur precies])}
        if authors.len()>0 {
          v(base)
          block([door])
          v(base)
          block(text(weight:"bold",authors.join(", ")))
          if val("birth_date")!="" {block(emph([geboren op #val("birth_date")]))}
          if val("birth_place")!="" {block(emph([te #val("birth_place")]))}
        }
      })
    }
    if work {
      pagebreak(weak:true)
      if named and ("promotor","copromotor","committee","funding","publisher").any(k=>val(k)!="") {
        set text(font:latin-sans,size:sz,lang:"nl")
        set par(justify:false,leading:lead,spacing:lead)
        v(15mm)
        {
          if val("promotor")!="" {block(text(weight:"bold",[Promotor(en):]));lines(val("promotor"));v(base)}
          if val("copromotor")!="" {block(text(weight:"bold",[Copromotor(en):]));lines(val("copromotor"));v(base)}
          if val("committee")!="" {block(text(weight:"bold",[Manuscriptcommissie:]));lines(val("committee"))}
          v(1fr)
          if val("funding")!="" {block([Financiering: #val("funding")])}
          if val("publisher")!="" {block(val("publisher"))}
        }
        pagebreak(weak:true)
      }
      set page(numbering:"1",footer:context align(if calc.odd(here().page()) {right} else {left},text(size:9pt,counter(page).display())))
      set heading(numbering:"1.1",supplement:tr([Hoofdstuk],[Chapter]))
      show heading:set text(font:latin-sans,weight:"bold")
      show heading:set block(above:lead,below:lead)
      show heading:set par(justify:false,first-line-indent:0pt)
      show heading.where(level:1):set text(size:sz+6pt)
      show heading.where(level:2):set text(size:sz+2pt)
      show heading.where(level:2):set block(above:lead - 2pt,below:lead)
      show heading.where(level:3):set text(size:sz)
      let front(k,title,language:tr("nl","en"))=if has(k) {heading(level:1,numbering:none,title);{set text(lang:language);s(k)};pagebreak(weak:true)}
      context if has("body") and query(heading.where(outlined:true)).len()>0 {
        heading(level:1,numbering:none,outlined:false,tr([Inhoud],[Table of Contents]))
        outline(title:none,depth:3,indent:12pt)
        pagebreak(weak:true)
      }
      if named {front("acknowledgements",tr([Dankwoord],[Acknowledgements]))}
      front("abstract",tr([Samenvatting],[Summary]))
      if has("summary-other") or (nl and val("title_en")!="") {
        heading(level:1,numbering:none,tr([Summary],[Nederlandse samenvatting]))
        {set text(lang:tr("en","nl"));if nl and val("title_en")!="" {block(text(weight:"bold",val("title_en")))};if has("summary-other") {s("summary-other")}}
        pagebreak(weak:true)
      }
      front("abbreviations",tr([Afkortingen],[Abbreviations]))
      context if has("body") and query(figure.where(kind:image)).len()>0 {heading(level:1,numbering:none,outlined:false,tr([Lijst van figuren],[List of Figures]));outline(target:figure.where(kind:image),title:none);pagebreak(weak:true)}
      context if has("body") and query(figure.where(kind:table)).len()>0 {heading(level:1,numbering:none,outlined:false,tr([Lijst van tabellen],[List of Tables]));outline(target:figure.where(kind:table),title:none);pagebreak(weak:true)}
      show heading.where(level:1):h=>{pagebreak(weak:true);if h.numbering!=none {counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)};h}
      set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
      show figure:set block(above:lead,below:lead)
      show figure.where(kind:table):set figure.caption(position:top)
      show figure.where(kind:image):set figure.caption(position:bottom)
      show figure.caption:set text(size:sz - 1pt)
      show figure.caption:set par(justify:false,first-line-indent:0pt,leading:4pt)
      show figure.caption:set block(width:100%,sticky:true)
      set table(inset:3pt,align:left+top)
      show table.cell:set text(size:sz - 1pt)
      show footnote.entry:set text(size:sz - 2pt)
      show footnote.entry:set par(leading:3pt,first-line-indent:0pt)
      set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
      if has("body") {
        set par(spacing:lead + sz/2)
        show table.cell: set par(spacing:lead)
        show figure.caption: set par(spacing:lead)
        show footnote.entry: set par(spacing:lead)
        show heading: set block(above:lead + sz/2)
        show heading.where(level:2): set block(above:lead + sz/2)
        s("body")
      }
      if has("bibliography") {
        heading(level:1,numbering:none,tr([Literatuur],[References]))
        render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:18pt)
      }
      if has("appendix") {
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
        set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
        set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
        {
          set par(spacing:lead + sz/2)
          show table.cell: set par(spacing:lead)
          show figure.caption: set par(spacing:lead)
          show footnote.entry: set par(spacing:lead)
          show heading: set block(above:lead + sz/2)
          show heading.where(level:2): set block(above:lead + sz/2)
          s("appendix")
        }
      }
      if has("data-management") {heading(level:1,numbering:none,tr([Onderzoeksdatamanagement],[Research Data Management]));s("data-management")}
      if named and has("contributions") {heading(level:1,numbering:none,tr([Auteursbijdragen],[Author Contributions]));s("contributions")}
      if named and has("vita") {heading(level:1,numbering:none,[Curriculum vitae]);s("vita")}
    }
  }
}
