#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let selected-file=get("document_mode", d: "manuscript")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("complete","author-details","cover-letter","manuscript")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) {u.name_en} else {u.name}).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 19pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 15.6pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table: set footnote(numbering: "a")
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  let field(label, value) = {
    if has(value) { block(width: 100%, [*#label:* #value]) }
  }
  let section(k, title) = {
    if has(s(k)) {
      let item = s(k)
      let nodes = item.at("children", default: (item,))
      if not nodes.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
        heading(numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 15.6pt, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let author-details() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(str(i + 1)) #u]) }
      for a in authors {
        if has(a.at("email", default: "")) { field(a.name, link("mailto:" + a.email, a.email)) }
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      for a in contacts { field("Corresponding author", a.name) }
    }
    if named {
      field("Address", get("correspondence_address"))
      field("Registration ID", get("registration_id"))
      section("correspondence", [Correspondence])
      section("funding", [Funding])
      section("author-contributions", [Author contributions])
      section("credit", [CRediT authorship contribution statement])
      section("conflict-of-interest", [Conflict of interest])
      section("competing-interests", [Competing interests])
      section("ethics", [Ethical approval])
      section("consent-participate", [Informed consent])
      section("consent-publication", [Consent for publication])
      section("acknowledgements", [Acknowledgements])
    }
  }
  let print-abstract() = {
    let fields = (("abstract-background", "Introduction"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"))
    if has(s("abstract")) or has(s("abstract-objective")) or has(s("abstract-conclusions")) or fields.any(x => has(s(x.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, label) in fields {
        let other = if k == "abstract-background" {"abstract-objective"} else if k == "abstract-conclusion" {"abstract-conclusions"} else {none}
        if has(s(k)) or (other != none and has(s(other))) {
          [*#label:* #if has(s(k)) {s(k)} #if other != none and has(s(other)) {s(other)}]
          parbreak()
        }
      }
    }
    section("key-points", [Key Points])
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 9pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let print-body() = {
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusion])
    section("data-availability", [Data availability])
    section("ai-disclosure", [AI disclosure])
    field("Funding", get("blinded_funding"))
    field("Conflict of Interest", get("blinded_coi"))
    field("Ethical Approval", get("blinded_ethics"))
    field("Informed Consent", get("blinded_consent"))
    section("abbreviations", [Abbreviations])
  }
  let refs(header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let record(f) = context {
    let p = oni-parts(f)
    let title = if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }
    let n = f.counter.at(f.location()).first()
    let item = (n:n, body:if p == none {f.body}else{p.body}, title:title, note:if p==none{none}else{p.note}, translated:if p==none{none}else{p.translated}, footnotes:if p==none{[] }else{p.footnotes})
    pdf.artifact([#metadata((kind:f.kind, item:item))<obsu-art>])
    if mode=="complete" { f }
    else if mode=="manuscript" { block(width:100%,above:6pt,below:6pt)[Fig. #n — see Figure Legends; the original image is available in Figures file.] }
  }
  let legends() = context {
    let items = query(<obsu-art>).map(m=>m.value).filter(x=>x.kind==image).map(x=>x.item)
    if items.len()>0 or has(s("figure-legends")) {
      heading(numbering:none)[Figure Legends]
      for i in items {
        block(width:100%,sticky:true)[Fig. #i.n. #i.title]
        if mode != "complete" {
          if i.translated != none { i.translated }
          if i.note != none { i.note }
          i.footnotes
        }
      }
      if has(s("figure-legends")) { s("figure-legends") }
    }
  }
  let files(kind) = {
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<obsu-hidden-note>])}
      show figure:f=>record(f)
      show table:t=>context {pdf.artifact([#metadata((kind:table,item:(n:none,body:t,title:none,note:none,translated:none,footnotes:[])))<obsu-art>])}
      for k in ("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","abstract-conclusions","introduction","methods","results","body","discussion","conclusions","figures","tables","figure-legends") {
        if has(s(k)) {s(k)}
      }
    }
    context for (index,i) in query(<obsu-art>).map(m=>m.value).filter(x=>x.kind==kind).map(x=>x.item).enumerate(){
      if index>0 {pagebreak(weak:true)}
      if kind==image {align(center,i.body)}
      else {
        if i.title!=none {block(width:100%,sticky:true)[Table #i.n. #i.title]}
        i.body
        if i.note!=none {i.note}
        if i.translated!=none {i.translated}
        i.footnotes
      }
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context {
    if not query(<obsu-hidden-note>).any(m=>m.value==e.note.location()) {e}
  }
  let supplement-present = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(supplement: [Supplementary Fig.], numbering: "S1")
    show figure.where(kind: table): set figure(supplement: [Supplementary Table], numbering: "S1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }
  if mode == "author-details" { author-details() }
  else if mode == "cover-letter" {
    title-line()
    if named { section("cover-letter", [Cover letter]) }
  } else if mode == "graphical-abstract" {
    title-line()
    section("graphical-abstract", [Graphical Abstract])
  } else if mode == "figures-file" {
    files(image)
  } else if mode == "tables-file" {
    files(table)
  } else if mode == "supplement" {
    title-line()
    if supplement-present { supplement() }
    else {
      if has(s("body")) { s("body") }
      section("figures", [Figures])
      section("tables", [Tables])
      refs()
    }
    if supplement-present { refs(header: not has(s("supplementary-references"))) }
  } else {
    let main-present = ("body", "abstract", "abstract-objective", "abstract-methods", "results", "bibliography", "figures", "tables", "appendix", "key-points").any(k => has(s(k)))
    let details-present = authors.len() > 0 or has(get("correspondence_address")) or has(get("registration_id")) or ("correspondence", "funding", "author-contributions", "credit", "conflict-of-interest", "competing-interests", "ethics", "consent-participate", "consent-publication", "acknowledgements").any(k => has(s(k)))
    if mode == "complete" and named and details-present {
      author-details()
      if main-present { pagebreak(weak: true) }
    }
    if named and mode!="complete" {author-details()} else if mode != "complete" or not named or not details-present or main-present { title-line() }
    {
      show figure.where(kind: image): record
      show figure.caption.where(kind: image): it => context {
        [#it.supplement #it.counter.display(it.numbering)]
      }
      print-abstract()
      print-body()
      refs()
      section("figures", [Figures])
    }
    legends()
    section("tables", [Tables])
    if mode == "complete" {
      section("graphical-abstract", [Graphical Abstract])
      if supplement-present { pagebreak(weak: true); supplement() }
      if named and has(s("cover-letter")) { pagebreak(weak: true); section("cover-letter", [Cover letter]) }
    } else {
      if has(s("graphical-abstract")) { block(width: 100%, above: 6pt, [The graphical abstract is not included in this manuscript. Choose Export mode → Graphical abstract to export it separately for revision.]) }
      if supplement-present { block(width: 100%, above: 6pt, [Supporting information, including appendix content, is not included here. Choose Export mode → Supplementary material to export it separately. For independent automatic references, create a new supplement manuscript.]) }
    }
  }
}
