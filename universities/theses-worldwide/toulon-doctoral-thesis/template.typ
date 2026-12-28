#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:)) = {
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let val(k) = {
    let x = meta.at(k, default: "")
    if x == none { "" } else { str(x) }
  }
  let english = val("language") == "en"
  let tr(fr, en) = if english { en } else { fr }
  let title = meta.at("title", default: "")
  let named = not meta.at("is_blind", default: false)
  let names = if named { meta.at("authors", default: ()).map(a => a.name).filter(has) } else { () }
  let lead = if val("spacing") == "onehalf" { 6pt } else { 2pt }
  let font = if val("font_mode") == "sans" { latin-sans } else { latin-serif }
  let slots-used = ("body", "abstract", "abstract-fr", "abstract-en", "dedication", "acknowledgements", "extended-abstract", "abbreviations", "bibliography", "bib_manual", "appendix", "index").any(k => has(s(k)))
  let merge-a(k, primary) = {
    let a = s(k)
    let b = if primary { s("abstract") } else { none }
    if has(a) and has(b) {
      if a == b { a } else { b; parbreak(); a }
    } else if has(a) { a } else { b }
  }
  let fr = merge-a("abstract-fr", not english)
  let en = merge-a("abstract-en", english)
  let title-fr = if english { val("title_fr") } else { title }
  let title-en = if english { title } else { val("title_en") }
  let kw(k, primary) = {
    let explicit = val(k).split(regex("\s*[,;]\s*")).filter(has)
    let implicit = if primary { meta.at("keywords_list", default: ()) } else { () }
    let items = implicit
    let both = items
    for x in explicit { if x not in both { both.push(x) } }
    both.join(", ")
  }
  let fields(x) = x.split(regex("\s*;\s*")).filter(has).map(row => {
    let items = row.split(regex("\s*\|\s*"))
    (items.first(), items.slice(1).join(", "))
  }).flatten()
  show: oni-academic-defaults
  set document(title: if has(title) { title } else { [Thèse] }, author: names)
  set page(paper: "a4", margin: (left: 25mm, right: 25mm, top: 15mm, bottom: 20mm), numbering: none)
  set text(font: font, size: 12pt, lang: tr("fr", "en"), top-edge: 1em, bottom-edge: 0pt)
  set par(leading: lead, spacing: 7pt + lead, first-line-indent: 0pt, justify: true)

  {
    set page(margin: (left:30mm,right:30mm,top:25mm,bottom:30mm))
    set text(font: ("Arial",) + latin-sans, size: 12pt, lang:"fr")
    set par(justify:false, leading:2pt, spacing:6pt)
    align(left,text(size:16pt,weight:"bold",fill:rgb("#18365f"))[UNIVERSITÉ DE TOULON])
    v(14mm)
    align(center,{
      if val("doctoral_school") != "" { text(size:14pt,weight:"bold",style:"italic")[ÉCOLE DOCTORALE #val("doctoral_school")] }
      if val("research_unit") != "" { parbreak(); text(size:14pt,weight:"bold",val("research_unit")) }
      v(8mm)
      text(size:26pt,weight:"bold")[THÈSE]
      if names.len() > 0 {
        h(5pt); [présentée par :]
        parbreak()
        text(size:18pt,weight:"bold",names.join(linebreak()))
      }
      if val("date") != "" { parbreak(); [soutenue le : #strong(val("date"))] }
      v(8mm)
      if val("discipline") != "" { [pour obtenir le grade de Docteur en #val("discipline")] } else { [pour obtenir le grade de Docteur] }
      if val("specialty") != "" { parbreak();[Spécialité : #val("specialty")] }
      v(13mm)
      if has(title) { block(width:100%,text(font:("Times New Roman",)+latin-serif,size:22pt,weight:"bold",title)) }
      if val("subtitle") != "" { text(font: ("Times New Roman",)+latin-serif,size:18pt,weight:"bold",val("subtitle")) }
    })
    if named and (val("supervisor") != "" or val("jury") != "") {
      v(1fr)
      if val("supervisor") != "" {
        strong[THÈSE dirigée par :]
        set text(size:11pt)
        grid(columns:(44%,1fr),gutter:8pt,row-gutter:3pt,align:left+top,..fields(val("supervisor")))
      }
      if val("jury") != "" {
        v(16mm)
        strong[JURY :]
        set text(size:11pt)
        grid(columns:(44%,1fr),gutter:8pt,row-gutter:3pt,align:left+top,..fields(val("jury")))
      }
    }
  }

  if slots-used {
    set page(paper:"a4",margin:(left:25mm,right:25mm,top:15mm,bottom:20mm),numbering:"1",number-align:right+bottom)
    pagebreak(weak:true)
    set heading(numbering: "1.1")
    show heading: set text(size:12pt,weight:"bold")
    show heading.where(level:1): set text(size:18pt)
    show heading.where(level:2): set text(size:14pt)
    show heading: set par(justify:false,leading:lead)
    show heading: set block(width:100%,above:15pt,below:7pt,sticky:true)
    set figure(gap:6pt)
    set table(align:left+top)
    show figure.caption: set block(width:100%)
    show figure.caption: set align(left)
    show figure.caption: set par(justify:false)
    show figure.where(kind:table):set figure.caption(position:top)
    let front(k,h)=if has(s(k)){
      heading(numbering:none,outlined:false,h)
      s(k)
      pagebreak(weak:true)
    }
    if named { front("dedication",tr([Dédicace],[Dedication])); front("acknowledgements",tr([Remerciements],[Acknowledgements])) }
    front("extended-abstract",[Résumé substantiel en français])
    context if query(heading.where(outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Table des matières],[Table of contents]))
      show outline.entry:set block(above:0pt,below:3pt)
      show outline.entry.where(level:1):set block(above:8pt,below:3pt)
      outline(title:none,depth:6)
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:image,outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Liste des figures],[List of figures]))
      outline(title:none,target:figure.where(kind:image,outlined:true))
      pagebreak(weak:true)
    }
    context if query(figure.where(kind:table,outlined:true)).len()>0 {
      heading(numbering:none,outlined:false,tr([Liste des tableaux],[List of tables]))
      outline(title:none,target:figure.where(kind:table,outlined:true))
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Abréviations],[Abbreviations]))
    if has(s("body")) { s("body") }
    if has(s("bibliography")) or has(s("bib_manual")) {
      pagebreak(weak:true)
      heading(numbering:none,tr([Bibliographie],[References]))
      if has(s("bibliography")) { s("bibliography") } else { s("bib_manual") }
    }
    if has(s("appendix")) {
      pagebreak(weak:true)
      heading(numbering:none,tr([Annexes],[Appendices]))
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement: tr([Annexe],[Appendix]))
      s("appendix")
    }
    front("index",[Index])
  }

  if has(fr) or has(en) {
    set page(paper:"a4",margin:(left:10mm,right:10mm,top:10mm,bottom:20mm),numbering:none)
    pagebreak(weak:true)
    set text(font:("Times New Roman",)+latin-serif,size:12pt)
    set par(leading:2pt,spacing:6pt,justify:false)
    if names.len()>0 { align(center,strong(names.join(linebreak()))) }
    if val("research_unit")!="" { align(center,[#val("research_unit"), Université de Toulon]) }
    let summary(t,a,k,l,keylabel,lg) = if has(a) {
      set text(lang:lg)
      if has(t) { align(center,text(font:("Arial",)+latin-sans,weight:"bold",t)) }
      context {
        let contents = [#text(size:18pt,l)#parbreak()#a]
        let natural = measure(contents,width:190mm-8pt).height
        block(width:100%,stroke:1pt,inset:4pt,{
          contents
          v(calc.max(0pt, 98mm-8pt-natural))
        })
      }
      if has(k) { parbreak();[#strong(keylabel) #k] }
    }
    summary(title-fr,fr,kw("keywords_fr",not english),[Résumé en français],[Mots clés :],"fr")
    if has(fr) and has(en) { v(18mm) }
    summary(title-en,en,kw("keywords_en",english),[Résumé en anglais],[Keywords :],"en")
  }
}
