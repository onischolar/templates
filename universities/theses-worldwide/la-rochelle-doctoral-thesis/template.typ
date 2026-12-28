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
    set page(margin: (left:25mm,right:25mm,top:22mm,bottom:24mm))
    set text(font: latin-serif, size: 12pt, lang: "fr")
    set par(justify: false, leading: 2pt, spacing: 5pt)
    align(center, {
      block(width: 100%, text(size: 16pt)[LA ROCHELLE UNIVERSITÉ])
      v(20mm)
      if val("doctoral_school") != "" { [ÉCOLE DOCTORALE]; parbreak(); val("doctoral_school") }
      v(10mm)
      if val("research_unit") != "" { val("research_unit") }
      v(1fr)
      text(size: 13pt)[THÈSE]
      if names.len() > 0 {
        v(3pt)
        [présentée par :]
        v(4pt)
        text(size: 13pt,names.join(linebreak()))
      }
      v(1fr)
      if val("date") != "" { [soutenue le #val("date")]; parbreak() }
      [pour l’obtention du grade de Docteur de La Rochelle Université]
      if val("discipline") != "" { parbreak(); [Discipline : #val("discipline")] }
      v(8mm)
      if has(title) {
        block(width: 100%,stroke: .5pt, inset: 5pt, text(size:14pt,weight:"bold",title))
      }
      if val("subtitle") != "" { text(weight: "bold", val("subtitle")) }
    })
    if named and val("jury") != "" {
      v(8mm)
      line(length:100%,stroke:1pt)
      v(7pt)
      [JURY :]
      v(5pt)
      set text(size:11pt)
      grid(columns:(28%,1fr), gutter:7pt, row-gutter:3pt, align:left+top, ..fields(val("jury")))
    }
    if named and val("supervisor") != "" {
      v(5pt)
      [Direction de thèse :]
      grid(columns:(28%,1fr), gutter:7pt, row-gutter:3pt, align:left+top, ..fields(val("supervisor")))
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
      set heading(numbering:"A.1", supplement: [Annexe])
      s("appendix")
    }
    front("index",[Index])
  }

  if has(fr) or has(en) {
    set page(paper:"a4",margin:(left:25mm,right:25mm,top:22mm,bottom:30mm),numbering:none)
    pagebreak(weak:true)
    set text(font:latin-serif,size:10pt)
    set par(leading:1.55pt,spacing:6pt,justify:true)
    let summary(t,a,k,l,keylabel,lg) = if has(a) {
      set text(lang:lg)
      if has(t) { align(center,text(size:12pt,t));v(6pt) }
      block(width:100%,stroke:.5pt,inset:5pt,{
        strong(l)
        parbreak()
        a
        if has(k){parbreak();[#strong(keylabel) #k]}
      })
    }
    summary(title-fr,fr,kw("keywords_fr",not english),[Résumé :],[Mots clés :],"fr")
    if has(fr) and has(en) { v(12pt) }
    summary(title-en,en,kw("keywords_en",english),[Summary :],[Keywords :],"en")
    if val("research_unit") != "" or val("laboratory_address") != "" {
      v(8pt)
      block(width:100%,inset:6pt,stroke:.5pt,align(center,{
        if val("research_unit") != "" { val("research_unit") }
        if val("laboratory_address") != "" { parbreak();val("laboratory_address") }
      }))
    }
  }
}
