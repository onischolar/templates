#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = {
    if has(k) {
      let content = slot(k)
      let children = content.fields().at("children", default: (content,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(numbering: none, title)
      }
      content
      parbreak()
    }
  }
  let field(k, label) = {
    let value = get(k)
    if filled(value) {
      [#strong(label) #value]
      parbreak()
    }
  }
  set document(title: if filled(meta.title) {meta.title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1.25in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 18.6pt, justify: false)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 8pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18.6pt, below: 18.6pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  let appendix() = {
    let material=slot("appendix")
    if not filled(material) {return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,cuts.len())
    for i in range(count) {
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if filled(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }

  // Export the artwork and legends from the original manuscript in their original order.
  let collect-art(kind) = {
    show figure.where(kind: image).or(figure.where(kind: table)): f => context {
      if f.kind == kind {
        let p = oni-parts(f)
        let n = if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }
        let item = (
          number: n,
          supplement: f.supplement,
          body: if p == none { f.body } else { p.body },
          title: if p != none { p.title } else if f.caption != none { f.caption.body } else { none },
          translated: if p != none { p.translated },
          note: if p != none { p.note },
          footnotes: if p != none { p.footnotes },
        )
        pdf.artifact([#metadata(item)<separate-art>])
      }
    }
    show table: t => if kind == table {
      pdf.artifact([#metadata((number: none, supplement: none, body: t, title: none, translated: none, note: none, footnotes: none))<separate-art>])
    }
    show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect, pagebreak): none
    show footnote: f => context { pdf.artifact([#metadata(f.location())<source-art-note>]) }
    pdf.artifact({
      for k in ("abstract","introduction", "methods", "results", "body", "discussion", "conclusion", "tables", "figures") { slot(k) }
      appendix()
    })
  }
  let separate-art = mode in ("figures-file", "tables-file", "legends-file")
  show footnote.entry: e => context if not separate-art or not query(<source-art-note>).any(x => x.value == e.note.location()) { e }
  let artwork-proof(kind, legends: false) = {
    set footnote.entry(separator: none)
    context {
      let items = query(<separate-art>).map(x => x.value)
      if items.len() > 0 { heading(numbering: none, if legends { [Figure legends] } else if kind == table { [Tables] } else { [Figures] }) }
      for (i, x) in items.enumerate() {
        if i > 0 and not legends { pagebreak(weak: true) }
        let caption = if filled(x.title) or filled(x.number) {
          block(width: 100%, sticky: kind == table, above: 6pt, below: 6pt, [#if filled(x.supplement) { x.supplement; [ ] }#if filled(x.number) { x.number; [. ] }#x.title])
        } else { none }
        if legends { caption } else if kind == table { caption; x.body } else { align(center, x.body); caption }
        if filled(x.translated) { block(width: 100%, x.translated) }
        if filled(x.note) { block(width: 100%, x.note) }
        if filled(x.footnotes) { x.footnotes }
      }
    }
    if kind == image and has("figure-legends") { part("figure-legends", "Additional figure legends") }
    collect-art(kind)
  }
  if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering: none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    artwork-proof(image)
  } else if mode == "tables-file" {
    artwork-proof(table)
  } else if mode == "legends-file" {
    artwork-proof(image, legends: true)
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 14pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => numbering("a", all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(numbering("a",i+1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = authors.filter(a => filled(a.at("email", default: "")))
        contacts = if eligible.len() > 0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
    }
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("short_title", "Running title:")
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if named {part("funding", "Funding")}
      part("data-availability", "Data availability")
      if named {part("author-contributions", "Author contributions")}
      if named {part("competing-interests", "Conflict of interest")}

      part("ai-disclosure", "Declaration of generative AI and AI-assisted technologies in the manuscript preparation process")
      if named {part("acknowledgements", "Acknowledgments")}
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
      }
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
      appendix()
      part("highlights", "Highlights")
      part("graphical-abstract", "Graphical abstract")
      part("supporting-information", "Supporting information")
    }
  }
}
