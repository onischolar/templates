#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let g(k) = meta.at(k, default: "")
  let s(k) = slots.at(k, default: none)
  let has(v) = v not in (none, "", [], [ ])
  let supplement = g("document_type") == "supplement"
  let authors = if meta.at("is_blind", default: false) { () } else { meta.at("authors", default: ()) }
  let aff(a) = a.at("affiliation_list", default: ()).map(u => u.name).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and has(a.at("email", default: "")))
  let names = authors.map(a => {
    let nums = aff(a).map(u => str(units.position(v => v == u) + 1))
    let mark = if a.at("corresponding", default: false) { "*" } else { "" }
    let ids = (nums + (mark,)).filter(has).join(",")
    [#a.name#if ids != "" { super(ids) }]
  }).join([, ])
  let section(name, value) = if has(value) {
    heading(numbering: none, level: 1, name)
    value
  }
  set document(title: g("title"), author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25mm, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, lang: "en", size: 12pt, fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 6pt, spacing: 9pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular", style: "italic")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, spacing: 5pt)
  set math.equation(numbering: if supplement { "(S1)" } else { "(1)" }, supplement: [equation])
  show figure.where(kind: image): set figure(numbering: if supplement { "S1" } else { "1" }, supplement: if supplement { [Supplementary Fig.] } else { [Figure] })
  show figure.where(kind: table): set figure(numbering: if supplement { "S1" } else { "1" }, supplement: if supplement { [Supplementary Table] } else { [Table] })
  set table(align: left + top, inset: 4pt)
  show table.cell: set par(leading: 3pt, spacing: 4pt, first-line-indent: 0pt)
  set figure(gap: 6pt)
  show figure: set block(above: 9pt, below: 9pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 11pt)
  show figure.caption: set par(leading: 4pt, spacing: 4pt)
  if g("target_journal")=="proceedings-b" or g("document_type") in ("title-page","complete"){
    let part=g("document_type")
    let blind=meta.is_blind
    let safe(k)=g(if blind{k+"_blind"}else{k})
    let bfront()={
      if has(g("title")){block(width:100%,sticky:true,below:14pt,text(size:20pt,weight:"bold",g("title")))}
      if authors.len()>0{
        block(width:100%,below:5pt,names)
        for (i,u) in units.enumerate(){block(width:100%,above:0pt,below:4pt,[#super(str(i+1)) #u])}
        if contacts.len()>0{block(width:100%,below:4pt,[*Correspondence:* #contacts.map(a=>[#a.name (#a.email)]).join("; ")])}
        for a in authors{
          if has(a.at("address",default:"")) and a.address not in aff(a){block([#a.name: #a.address])}
          if has(a.at("orcid",default:"")){block([#a.name: #a.orcid])}
          if has(a.at("note",default:"")) or has(a.at("present_address",default:"")){block([#a.name: #a.at("note",default:"")#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}])}
        }
        if has(g("independent_author_note")){block(g("independent_author_note"))}
      }
    }
    let bdecls()={
      for (label,key) in (([Ethics],"ethics_statement"),([Data accessibility],"data_availability"),([Code availability],"code_availability"),([Authors’ contributions],"author_contributions"),([Competing interests],"competing_interests"),([Funding],"funding"),([Use of Artificial Intelligence],"ai_statement")){
        section(label,safe(key))
      }
      if not blind{section([Acknowledgements],s("acknowledgements"))}
    }
    let bbib()={
      if has(s("bibliography")) or has(s("bib_manual")) or slots.at("bib_entries",default:()).len()>0{
        heading(numbering:none,[References])
        if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:5pt)}
        else{s("bib_manual")}
      }
    }
    let bsupp()={
      if has(s("appendix")) or has(s("supplementary")){
        s("appendix");s("supplementary")
      }else{s("body")}
    }
    if part=="title-page"{bfront();bdecls();return}
    if part=="supplement"{
      block(sticky:true)[#strong[Supplementary Information]]
      bfront();bsupp();bbib();return
    }
    let with-title=part=="complete" and (not blind or ("ethics_statement","data_availability","code_availability","author_contributions","competing_interests","funding","ai_statement").any(k=>has(safe(k))))
    if with-title{bfront();bdecls();pagebreak(weak:true)}
    bfront()
    section([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{block(width:100%,below:6pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    s("body");s("tables");s("figures")
    if not with-title{bdecls()}
    bbib()
    if has(s("appendix")) or has(s("supplementary")){
      if part=="complete"{
        pagebreak(weak:true)
        counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
        set math.equation(numbering:"(S1)")
        show figure.where(kind:image):set figure(numbering:"S1",supplement:[Supplementary Fig.])
        show figure.where(kind:table):set figure(numbering:"S1",supplement:[Supplementary Table])
        heading(numbering:none,[Supplementary Information]);bsupp()
      }else{block(width:100%,[Supplementary information is supplied separately.])}
    }
    return
  }
  if supplement { block(sticky: true)[#strong[Supplementary Information]] }
  block(width: 100%, sticky: true, below: 14pt)[#text(size: 20pt, weight: "bold", g("title"))]
  if authors.len() > 0 {
    block(width: 100%, below: 5pt, names)
    for (i, u) in units.enumerate() {
      block(width: 100%, above: 0pt, below: 4pt)[#super(str(i + 1)) #u]
    }
    if contacts.len() > 0 {
      block(width: 100%, below: 4pt)[\* Correspondence: #contacts.map(a => [#a.name (#a.email)]).join("; ")]
    }
    if has(g("independent_author_note")) { block(width: 100%, g("independent_author_note")) }
  }
  if supplement {
    set heading(numbering: none)
    if has(s("appendix")) or has(s("supplementary")) { s("appendix"); s("supplementary") } else { s("body") }
    if has(s("bibliography")) {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 11pt, leading: 4pt, entry-spacing: 5pt)
    }
  } else {
    if has(s("abstract")) or has(s("body")) { pagebreak(weak: true) }
    if has(s("abstract")) { section([Abstract], s("abstract")) }
    if meta.at("keywords_list", default: ()).len() > 0 {
      block(width: 100%, below: 6pt)[#strong[Keywords:] #meta.keywords_list.join(", ")]
    }
    s("body")
    if has(s("appendix")) or has(s("supplementary")) {
      block(width:100%,above:6pt,below:6pt,if has(s("appendix")) and has(s("supplementary")){[The appendix and supplementary material are supplied separately as supplementary information.]}else if has(s("appendix")){[The appendix is supplied separately as supplementary information.]}else{[Supplementary information is supplied separately.]})
    }
    section([Ethics], g(if meta.at("is_blind",default:false) {"ethics_statement_blind"} else {"ethics_statement"}))
    section([Data accessibility], g(if meta.at("is_blind",default:false) {"data_availability_blind"} else {"data_availability"}))
    section([Code availability], g(if meta.at("is_blind",default:false) {"code_availability_blind"} else {"code_availability"}))
    let blind=meta.at("is_blind",default:false)
    let safe(k)=g(if blind{k+"_blind"}else{k})
    section([Authors’ contributions],safe("author_contributions"))
    section([Competing interests],safe("competing_interests"))
    section([Funding],safe("funding"))
    section([Use of Artificial Intelligence],safe("ai_statement"))
    if not blind{section([Acknowledgements],s("acknowledgements"))}
    if has(s("bibliography")) or has(s("bib_manual")) or slots.at("bib_entries", default: ()).len() > 0 {
      heading(numbering: none)[References]
      render-bib(s("bibliography"), size: 11pt, leading: 4pt, entry-spacing: 5pt)
    }

  }
}
