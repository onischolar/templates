#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let get(k, d: "") = meta.at(k, default: d)
  let mode = get("document_mode", d: "complete")
  let named = not meta.is_blind 
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name)).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 32mm, numbering: "1", number-align: right + top)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(weight: "regular")
  set figure(gap: 5pt, numbering: "1")
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table])
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 4pt, justify: false)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 4pt, y: 4pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 3.5pt, spacing: 4pt)
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", d: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  let field(k, label) = {
    if has(get(k)) {
      [*#label:* #get(k)]
      parbreak()
    }
  }
  let section(k, title) = {
    if has(s(k)) {
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) {
        heading(numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) {
      block(width: 100%, sticky: true, below: 12pt, text(size: 14pt, weight: "bold", meta.title))
    }
  }
  let print-authors() = {
    if authors.len() > 0 {
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => str(orgs.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() {
        [#super(str(i + 1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        contacts = authors.filter(a => has(a.at("email", default: "")))
      }
      if contacts.len() > 0 {
        let a = contacts.first()
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if has(e) { [, #link("mailto:" + e, e)] }
        parbreak()
      }
    }
    field("correspondence_address", "Corresponding author address")
    if has(s("correspondence")) { s("correspondence"); parbreak() }
  }
  let print-abstract() = {
    if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusions", "abstract-conclusion").any(k => has(s(k))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      if has(s("abstract-background")) or has(s("abstract-objective")) {
        [*Objectives:* #if has(s("abstract-background")) {s("abstract-background")} #if has(s("abstract-objective")) {s("abstract-objective")}]
        parbreak()
      }
      for (k, title) in (("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"), ("abstract-conclusion", "Conclusions")) {
        if has(s(k)) {
          [*#title:* #s(k)]
          parbreak()
        }
      }
    }
    if meta.keywords_list.len() > 0 {
      block(width: 100%, above: 9pt, [*Keywords:* #meta.keywords_list.join("; ")])
    }
  }
  let appendices(visible:true)=if has(s("appendix")) { context {
    let saved-headings = counter(heading).get()
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let ap = s("appendix")
    let pieces = ap.at("children", default: (ap,))
    let starts = range(pieces.len()).filter(i => pieces.at(i).func() == heading and pieces.at(i).at("depth", default: 1) == 1)
    for i in range(calc.max(1, starts.len())) {
      let letter = numbering("A", i + 1)
      let first = if i == 0 { 0 } else { starts.at(i) }
      let last = starts.at(i + 1, default: pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(figure.where(kind: image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement: [Appendix], numbering: (..n) => if n.pos().len() == 1 { letter } else { letter + "." + n.pos().slice(1).map(str).join(".") })
        show heading.where(level: 1): h => if visible{block(width: 100%, sticky: true, strong([Appendix #letter. #if h.body != [Appendix] {h.body}]))}
        show figure.where(kind: table): set figure(numbering: n => numbering("A.1", i + 1, n))
        show figure.where(kind: image): set figure(numbering: n => numbering("A.1", i + 1, n))
        set math.equation(numbering: n => [(#numbering("A.1", i + 1, n))])
        if starts.len() == 0 { heading(level: 1, [Appendix]) }
        pieces.slice(first, last).join()
      }
    }
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
    counter(heading).update(saved-headings)
  } }
  let art-data(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((number:if f.numbering!=none{numbering(f.numbering,f.counter.at(f.location()).first())}else{none},body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<figure-proof>])
  }
  let figure-proof()={
    set footnote.entry(separator:none)
    {
      show figure:f=>if f.kind==image{art-data(f)}
      show table:none
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact({
        for k in ("introduction","methods","results","body","discussion","conclusions","ethics","data-availability","ai-disclosure"){s(k)}
        if named{
          for k in ("acknowledgements","funding","competing-interests","conflict-of-interest","author-contributions","credit"){s(k)}
        }
        appendices(visible:false)
        s("tables")
        s("figures")
      })
    }
    context for (i,item) in query(<figure-proof>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,item.body)
      if item.number!=none{block(width:100%,above:5pt,align(left,[Fig. #item.number. #if item.title!=none{item.title}]))}
      else if item.title!=none{item.title}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      if item.footnotes!=none{item.footnotes}
    }
    section("figure-legends",[Figure legends])
  }
  show footnote.entry:e=>context if mode!="figures-file" or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  if mode == "figures-file" {
    set par.line(numbering:none)
    figure-proof()
  } else {
    if mode == "complete" {
      [*Original Article*]
      parbreak()
      title-line()
      if named {
        print-authors()
        field("correspondence_phone", "Telephone")
        field("correspondence_fax", "Fax")
      }
      if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "body", "bibliography").any(k => has(s(k))) {
        pagebreak(weak: true)
      }
    } else {
      title-line()
      if named { print-authors() }
    }
    print-abstract()
  section("introduction", [Introduction])
  section("methods", [Methods])
  section("results", [Results])
  if has(s("body")) { s("body"); parbreak() }
  section("discussion", [Discussion])
  section("conclusions", [Conclusions])
  section("ethics", [Ethics approval])
  section("data-availability", [Data availability])
  section("ai-disclosure", [Declaration of generative AI and AI-assisted technologies])
  if named {
    section("acknowledgements", [Acknowledgements])
    section("funding", [Funding])
    section("competing-interests", [Transparency declaration])
    section("conflict-of-interest", [Conflict of interest])
    section("author-contributions", [Author contributions])
    section("credit", [CRediT authorship contribution statement])
  }
  appendices()
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none)[References]
    if has(s("bibliography")) {
      render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
    } else { s("bib_manual") }
  }
  section("tables", [Tables])
  section("figure-legends", [Figure legends])
  section("figures", [Figures])
  }
}
