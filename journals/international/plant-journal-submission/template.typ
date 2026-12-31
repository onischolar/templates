#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode != "anonymous-main"
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" {
    u.name_en
  } else {
    u.at("name", default: "")
  }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  if contacts.len() == 0 {
    let eligible = authors.filter(a => filled(a.at("email", default: "")))
    if eligible.len() > 0 { contacts = (eligible.first(),) }
  }
  let part(k, title, titled: true) = {
    if has(k) {
      let content = slot(k)
      let nodes = content.fields().at("children", default: (content,))
      if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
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
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: 5.0pt, spacing: 8.0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 15pt, below: 5pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent:0pt, leading: 5.0pt, spacing: 5.0pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line() = {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
  }
  let author-line() = {
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
          if a in contacts {super("*")}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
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
    show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
    show footnote: f => context { pdf.artifact([#metadata(f.location())<source-art-note>]) }
    pdf.artifact({
      for k in ("abstract","introduction", "results", "body", "discussion", "methods", "tables", "figures", "appendix") { slot(k) }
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
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    slot("supporting-information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 5.0pt, entry-spacing: 6.0pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    artwork-proof(image)
  } else if mode == "tables-file" {
    artwork-proof(table)
  } else if mode == "legends-file" {
    artwork-proof(image, legends: true)
  } else {
    title-line()
    author-line()
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    if mode != "title-page" {
      if has("abstract") {
        heading(numbering: none)[Summary]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      part("significance","Significance Statement")
      part("introduction", "Introduction")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("methods", "Materials and Methods")
      part("ai-disclosure", "Disclosure of AI Use")
      part("data-availability", "Data Statement")
      if named {part("author-contributions", "Author Contributions")}
      if named {part("competing-interests", "Conflict of Interest")}
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      part("supplement-list", "Supporting Information")
      if has("bibliography") {
        heading(numbering:none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 5.0pt, entry-spacing: 6.0pt)
      }
      part("tables", "Tables")
      part("figure-legends", "Figure Legends")
      part("figures", "Figures")
      if mode == "review-copy" {part("appendix", "Appendix")} else if mode == "manuscript" {
        if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supporting material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补材”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。")))
    }
      }
      if mode == "review-copy" {part("supporting-information", "Supporting Information")} else if mode == "manuscript" {
        if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting Information: Submit this separately. Select “Separate supporting material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补材”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。")))
    }
      }
    }
  }
}
