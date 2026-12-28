#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind and mode in ("review-copy","title-page","manuscript")
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let aff-mark(n) = str(n)
  let part(k, title, level: 1, fresh: false, allow: true) = {
    if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let title-parts = (("prior-presentations", "Prior presentations"), ("funding", "Funding"), ("competing-interests", "Conflict of interest"), ("acknowledgements", "Acknowledgments"), ("device-status", "Device status"), ("clinical-trial-registration", "Clinical trial registration"),)
  let abstract-parts = (("abstract-objective", "Objective"), ("abstract-design", "Design"), ("abstract-setting", "Setting"), ("abstract-participants", "Participants"), ("abstract-interventions", "Interventions"), ("abstract-main-outcome-measures", "Main outcome measures"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 27.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 40pt, below: 27.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 7.8pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  // The main file retains actual figure legends and all semantic labels; the original source image is submitted separately.
  show figure.where(kind: image): set figure(alt: "Legend for a separately supplied figure; the source image is omitted.") if is-main
  show figure.where(kind: image): it => context {
    let parts = if is-main { oni-parts(it) } else { none }
    if parts == none { if is-main and it.caption != none { it.caption } else { it } } else {
      block(width: 100%, above: 8pt, below: 8pt, sticky: parts.body.func() == grid or parts.translated != none or parts.note != none, align(left, {
        if parts.number != none { parts.number }
        if parts.title != none {
          if parts.number != none { [. ] }
          parts.title
        } else { [ (image supplied separately)] }
      }))
      if parts.body.func() == grid {
        show image: none
        show figure.where(kind: "oni-subfigure"): set figure(alt: "Legend for a separately supplied panel; the source image is omitted.")
        parts.body
      }
      if parts.translated != none { block(width: 100%, above: 0.35em, sticky: parts.note != none, align(left, parts.translated)) }
      if parts.note != none { block(width: 100%, above: 0.35em, align(left, text(size: 0.85em, parts.note))) }
      parts.footnotes
    }
  }
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-keywords() = {
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    if has("appendix") {
      part("appendix", "Supplementary material")
    }
  }
  let art-kind = if mode == "tables-file" { table } else { image }
  set footnote.entry(separator: none) if mode in ("figures-file", "tables-file")
  show footnote.entry: e => context if mode not in ("figures-file", "tables-file") or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let art-proof() = {
    {
      show figure.where(kind: image).or(figure.where(kind: table)): f => context {
        let p = oni-parts(f)
        if f.kind == art-kind {
          pdf.artifact([#metadata((n: if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }, supplement: f.supplement, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }))<proof-art>])
        }
      }
      show image: it => if art-kind == image { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show table: it => if art-kind == table { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact(for k in ("prior-presentations", "funding", "competing-interests", "acknowledgements", "device-status", "clinical-trial-registration", "abstract", "abstract-objective", "abstract-design", "abstract-setting", "abstract-participants", "abstract-interventions", "abstract-main-outcome-measures", "abstract-results", "abstract-conclusions", "abbreviations", "introduction", "methods", "results", "body", "discussion", "study-limitations", "conclusions", "suppliers", "data-availability", "tables", "figure-legends", "figures") { if has(k) and (not meta.is_blind or k not in ("acknowledgements", "author-contributions", "competing-interests", "funding", "prior-presentations")) { slot(k) } })
    }
    context {
      let items = query(<proof-art>).map(m => m.value)
      if items.len() > 0 { heading(numbering: none, if art-kind == image { [Figures] } else { [Tables] }) }
      for item in items {
        let cap = if item.n != none or item.title != none { block(width: 100%, sticky: art-kind == table, above: 5pt, below: 5pt, [#if item.n != none { [#item.supplement #item.n. ] }#item.title]) }
        if art-kind == table { cap }
        if art-kind == image { align(center,item.body) } else { item.body }
        if art-kind == image { cap }
        for c in (item.translated,item.note) { if c != none { block(width: 100%, c) } }
        item.footnotes
        parbreak()
      }
      if items.len() == 0 and (art-kind == table or not has("figure-legends")) { [No #if art-kind == table { [tables] } else { [figures] } are present in the main manuscript.] }
    }
    if art-kind == image { {show figure.where(kind: image).or(figure.where(kind: table), table, image): none; part("figure-legends", "Figure legends")} }
    if has("appendix") { [Appendix material remains in the complete checking copy or supplementary material export, as applicable.] }
  }
  if mode == "figures-file" {
    art-proof()
  } else if mode == "tables-file" {
    art-proof()
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { print-supplement() }
    else {
      part("introduction", "Introduction")
      part("methods", "Methods")
      part("results", "Results")
      if has("body") { slot("body"); parbreak() }
      part("discussion", "Discussion")
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    print-references()
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title(details:named)
    if (meta.title != "" or author-list.len() > 0) and (has-abstract or has-main) { pagebreak(weak: true) }
    set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
    print-abstract()
    print-keywords()
    part("abbreviations", "Abbreviations")
    if has-abstract and has-main { pagebreak(weak: true) }
    if has("introduction") { slot("introduction"); parbreak() }
    part("methods", "Methods")
    part("results", "Results")
    if has("body") { slot("body"); parbreak() }
    part("discussion", "Discussion")
    part("study-limitations", "Study limitations")
    part("conclusions", "Conclusions")
    part("suppliers", "Suppliers")
    part("data-availability", "Data availability")
    print-references(fresh: true)
    if is-main {
      show figure.where(kind: table): set figure(alt: "Caption for a separately supplied table; the grid is omitted.")
      show figure.where(kind: table): it => context {
        let p = oni-parts(it)
        if p == none { it } else {
          block(width: 100%, above: 8pt, below: 8pt, sticky: p.note != none, align(left, {
            if p.number != none { p.number }
            if p.title != none { if p.number != none { [. ] }; p.title }
          }))
          if p.note != none { block(width: 100%, align(left, p.note)) }
          p.footnotes
        }
      }
      part("tables", "Captions for separate tables")
    } else { part("tables", "Tables", fresh: true) }
    part("figure-legends", "Figure legends", fresh: true)
    part("figures", if is-main and true { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: true)
    if not is-main { print-supplement() } else {
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
    }
  }
}
