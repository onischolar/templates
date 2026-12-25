#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let cv(k) = {
    let a = meta.at(k, default:"")
    if a==none {""} else {a}
  }
  let s(k) = slots.at(k,default:none)
  let has(k) = s(k) not in (none,[],[ ])
  let nl = meta.at("lang_code", default:"nl") == "nl"
  let tr(n,e) = if nl {n} else {e}
  let named = not meta.is_blind
  let names = if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let work = ("copyright","dedication","preface","abstract","body","bibliography","appendix","summary-en","summary-nl","index","acknowledgements","publications","vita").any(has)
  let private-fields = ("promotor","copromotor","committee","funding","publication").any(k=>cv(k)!="")
  let entries(k) = cv(k).split(regex(";[ ]*")).filter(x=>x!="")
  let lines(k) = {for x in entries(k) {block(x)}}
  show: oni-academic-defaults
  show: oni-figures
  set document(title:if meta.title in (none,"",[]) {[Leiden University doctoral dissertation]} else {meta.title},author:names)
  set text(font:latin-sans,size:11pt,lang:tr("nl","en"),top-edge:1em,bottom-edge:0pt)
  set page(width:176mm,height:246mm,margin:(top:25mm,bottom:24mm,left:25mm,right:25mm),numbering:none)
  show link:set text(fill:black)
  {
    set text(font:("Aptos",)+latin-sans,size:12pt,lang:"nl")
    set par(justify:false,leading:3pt,spacing:13pt)
    v(10mm)
    align(center,{
      block(text(size:14pt,meta.title))
      if meta.at("subtitle",default:"") not in (none,"",[]) {block(meta.subtitle)}
      v(15pt)
      block([Proefschrift])
      v(15pt)
      block([ter verkrijging van])
      block([de graad van doctor aan de Universiteit Leiden,])
      if cv("rector")!="" {block([op gezag van rector magnificus #cv("rector"),])}
      else {block([op gezag van rector magnificus,])}
      block([volgens besluit van het college voor promoties])
      if cv("defence_date")!="" {block([te verdedigen op #cv("defence_date")])}
      if cv("defence_time")!="" {block([klokke #cv("defence_time") uur])}
      if names.len()>0 {
        v(25pt)
        block([door])
        v(15pt)
        block(names.join(", "))
        if cv("birthplace")!="" {block([geboren te #cv("birthplace")])}
        if cv("birth_year")!="" {block([in #cv("birth_year")])}
      }
    })
  }
  if named and private-fields or has("copyright") {
    pagebreak(weak:true)
    {
      set text(font:("Aptos",)+latin-sans,size:11pt)
      set par(justify:false,leading:4pt,spacing:4pt)
      v(8mm)
      if named {
        for k in ("promotor","copromotor") {
          if cv(k)!="" {
            grid(columns:(72pt,1fr),align:left+top,column-gutter:4pt,
              if k=="promotor" {[Promotor:]} else {[Copromotor:]},lines(k))
            v(8pt)
          }
        }
        if cv("committee")!="" {
          v(12pt)
          grid(columns:(140pt,1fr),align:left+top,column-gutter:4pt,[Promotiecommissie:],{
            for e in entries("committee") {block(e);v(8pt)}
          })
        }
      }
      v(1fr)
      if named and cv("publication")!="" {lines("publication");v(12pt)}
      if has("copyright") {s("copyright")}
      if named and cv("funding")!="" {v(12pt);block(cv("funding"))}
      v(8mm)
    }
  }
  if work {
    pagebreak(weak:true)
    counter(page).update(1)
    set page(margin:(inside:25mm,outside:25mm,top:25mm,bottom:24mm),numbering:"i",number-align:center)
    set par(justify:true,leading:4.5pt,spacing:4.5pt)
    set heading(numbering:"1.1")
    show heading:set text(weight:"bold")
    show heading.where(level:1):set text(size:18pt)
    show heading.where(level:1):set block(above:18pt,below:15.5pt)
    show heading.where(level:2):set text(size:14pt)
    show heading.where(level:2):set block(above:15.5pt,below:15.5pt)
    show heading.where(level:3):set text(size:12pt)
    show heading.where(level:3):set block(above:15.5pt,below:15.5pt)
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    let sec(k,title)=if has(k) {heading(level:1,numbering:none,title);s(k)}
    if named and has("dedication") {v(2fr);align(center,s("dedication"));v(3fr);pagebreak(weak:true)}
    context if query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Inhoudsopgave],[Table of Contents]))
      outline(title:none,depth:3)
    }
    if named {sec("preface",tr([Voorwoord],[Preface]))}
    sec("abstract",tr([Samenvatting],[Abstract]))
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",number-align:center)
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:6pt)
    show figure.where(kind:image):set figure(supplement:tr([Figuur],[Figure]))
    show figure.where(kind:table):set figure(supplement:tr([Tabel],[Table]))
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(justify:false,leading:3pt)
    set table(inset:4pt,align:left+top)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body"){
      set par(spacing:12pt)
      show table.cell: set par(spacing:4.5pt)
      show figure.caption: set par(spacing:4.5pt)
      show footnote.entry: set par(spacing:4.5pt)
      s("body")
    }
    if has("bibliography"){
      heading(level:1,numbering:none,tr([Referenties],[References]))
      render-bib(s("bibliography"),size:10.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:5mm)
    }
    if has("appendix"){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Bijlage],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      {
        set par(spacing:12pt)
        show table.cell: set par(spacing:4.5pt)
        show figure.caption: set par(spacing:4.5pt)
        show footnote.entry: set par(spacing:4.5pt)
        s("appendix")
      }
    }
    if has("summary-en"){
      heading(level:1,numbering:none,[Summary])
      if nl and cv("translated_title")!="" {block(text(weight:"bold",cv("translated_title")))}
      s("summary-en")
    }
    if has("summary-nl"){
      heading(level:1,numbering:none,[Samenvatting])
      if not nl and cv("translated_title")!="" {block(text(weight:"bold",cv("translated_title")))}
      s("summary-nl")
    }
    sec("index",tr([Register],[Index]))
    if named {
      sec("acknowledgements",tr([Dankwoord],[Acknowledgements]))
      sec("publications",tr([Publicaties],[Publications]))
      sec("vita",[Curriculum vitae])
    }
  }
}
