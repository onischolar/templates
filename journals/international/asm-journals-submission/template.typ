#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics-approval","ethics-approval-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let units = authors.map(a => a.affiliation_list.map(i => i.name)).flatten().filter(s => s != "").dedup()
  let font = latin-serif
  let accent = rgb("#b7132a")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: none, footer-descent: 23.1pt,
    footer: context align(center, text(font: font, size: 8pt, weight:"bold", counter(page).display("1"))))
  set text(font: font, size: 12pt, top-edge: 0.8em, bottom-edge: 0pt, lang: "en")
  set par(first-line-indent: (amount:18pt, all:true), justify: false, leading: 11.32pt, spacing: 21.78pt)
  set par.line(numbering: n => text(size: 12pt, str(n)), number-clearance: 10pt)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold", fill: accent)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 1): it => block(width:100%, sticky:true, upper(it.body))
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  show heading: set block(above: 38pt, below: 23.7pt, sticky: true)
  show ref: it => if it.element != none and it.element.func() == heading and it.element.numbering == none {
    link(it.target, it.element.body)
  } else { it }
  set figure(numbering: "1", gap: 13pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure: set block(above: 20.92pt, below: 20.92pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, {
    set par(first-line-indent: 0pt, justify: false, leading: 8.4pt, spacing: 8.4pt)
    let cap = if it.kind == image { [FIG] } else if it.kind == table { [TABLE] } else { it.supplement }
    let content = [#strong[#cap #it.counter.display(it.numbering)] #h(4pt) #it.body]
    if it.kind == image { pad(left:24pt, right:24pt, align(left, content)) } else { align(left, content) }
  })
  set table(align: left + top, fill: (_, y) => if y == 0 { luma(80%) } else { none },
    inset: (x: 4pt, y: 5.66pt), stroke: (_, y) => (
    top: if y == 0 { 0.4pt } else { none }, bottom: if y == 0 { 0.4pt } else { none }))
  show table.cell: set par(first-line-indent: 0pt, justify: false, leading: 11.32pt, spacing: 11.32pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 20.92pt, below: 20.92pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 11.32pt, spacing: 11.32pt)
  set footnote.entry(clearance: 20.92pt, gap: 11.32pt)
  let major(body) = {
    show heading: set text(size: 12pt)
    heading(body)
  }
  v(if meta.is_blind { 66pt } else { 61pt })
  {
    set par(first-line-indent: 0pt, leading: 18.3pt, spacing: 18.3pt)
    block(width: 100%, below: 32pt, text(font: font, size: 22pt, weight: "bold", fill: accent, meta.title))
  }
  if authors.len() > 0 {
    let choices = (meta.at("corresponding_index", default: none), meta.at("co_corresponding_index", default: none)).filter(x => x != none and x >= 1 and x <= authors.len()).map(x=>int(x)-1).dedup()
    let emails = authors.enumerate().filter(((i,a)) => a.at("email", default:none) not in (none,"")).map(((i,a)) => i)
    if choices.len() == 0 and emails.len() == 1 { choices = emails }
    {
      set par(first-line-indent: 0pt, leading: 11.32pt, spacing: 11.32pt)
      block(width: 100%, below: 7.2pt, text(weight:"bold", {
        for (i,a) in authors.enumerate() {
          if i > 0 [, ]
          a.name
          let ns = a.affiliation_list.map(x => units.position(u => u == x.name)).filter(x => x != none).map(n => str(n + 1)).dedup()
          let mark = if i in choices { "*" } else { "" }
          if ns.len() > 0 or mark != "" { super(ns.join(",") + mark) }
        }
      }))
      for (i,u) in units.enumerate() {
        block(width: 100%, above:0pt, below:11.32pt, [#super(str(i + 1)) #u])
      }
      if choices.len() > 0 {
        v(18pt)
        for i in choices {
          let a = authors.at(i)
          let mail = a.at("email", default:none)
          [*\** Address correspondence to #a.name#if mail not in (none,"") { [, #mail] }.]
          parbreak()
        }
      }
      let address = meta.at("present_address", default:"")
      let notes = meta.at("author_notes", default:"")
      if address != "" or notes != "" {
        v(12pt)
        if address != "" { [Present address: #address]; parbreak() }
        if notes != "" { notes; parbreak() }
      }
    }
  }
  if "abstract" in slots {
    major(meta.at("abstract_heading", default:"ABSTRACT"))
    {
      set par(first-line-indent: 18pt)
      slots.abstract
    }
  }
  if "importance" in slots { major[IMPORTANCE]; { set par(first-line-indent: 18pt); slots.importance } }
  if meta.at("keywords", default:"") != "" { major[KEYWORDS]; { set par(first-line-indent: 0pt); meta.keywords } }
  slots.at("body", default: [])
  if ("acknowledgements" in slots or "author-contributions" in slots) and not meta.is_blind {
    heading[ACKNOWLEDGMENTS]
    if "acknowledgements" in slots { slots.acknowledgements; parbreak() }
    if "author-contributions" in slots { slots.at("author-contributions") }
  }
  if "data-availability" in slots { heading[DATA AVAILABILITY STATEMENT]; slots.at("data-availability") }
  if "clinical-trials" in slots { heading[CLINICAL TRIALS]; slots.at("clinical-trials") }
  if "ethics-approval" in slots { heading[ETHICS APPROVAL]; slots.at("ethics-approval") }
  if "funding" in slots and not meta.is_blind { heading[FUNDING]; slots.funding }
  if "conflicts-of-interest" in slots and not meta.is_blind { heading[CONFLICTS OF INTEREST]; slots.at("conflicts-of-interest") }
  if slots.at("bibliography", default: []) not in ([], none, "") or slots.at("bib_entries", default: ()).len() > 0 {
    pagebreak(weak: true)
    heading[REFERENCES]
    render-bib(slots.at("bibliography", default: []), size: 12pt, hanging-indent: 1.5em, leading: 11.32pt, entry-spacing: 11.32pt)
  }
  if "figure-legends" in slots { pagebreak(weak: true); heading[FIGURE LEGENDS]; slots.at("figure-legends") }
  if "tables" in slots { pagebreak(weak: true); slots.tables }
  if "appendix" in slots { heading[APPENDIX]; slots.appendix }
  if "author-biographies" in slots and not meta.is_blind { pagebreak(weak: true); heading[AUTHOR BIOGRAPHIES]; slots.at("author-biographies") }
}
