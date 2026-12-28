#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], [ ])
  let mode = get("output_part", default: "proof")
  let kind = get("session_type", default: "poster")
  let named = mode == "proof" and not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let title = meta.title
  let lead = 2.4pt
  set document(title: title, author: authors.map(a => a.name))
  set text(font: latin-serif, size: 12pt, top-edge: 12pt, bottom-edge: 0pt, lang: "en")
  set page(paper: "us-letter", margin: 1in, numbering: none)
  set par(first-line-indent: 0pt, leading: lead, spacing: 6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(width: 100%, sticky: true, above: 12pt, below: 6pt)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show heading.where(level: 5): set text(style: "italic", weight: "regular")
  show heading.where(level: 6): set text(style: "italic", weight: "regular")
  set figure(gap: 5pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: lead, spacing: lead)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set table(align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: lead, spacing: 3pt)
  set math.equation(numbering: "(1)")
  let notice(en, zh, tw) = {
    let lan = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    block(width: 100%, above: 8pt, below: 8pt, text(style: "italic", if lan in ("zh-TW","zh-HK","zh-Hant") { tw } else if code == "zh" { zh } else { en }))
  }
  let graphic-notice(k)=if k==table {
    notice("Table supplied separately: Select “Graphics PDF” to export it.","表格另交：请选择“独立图表PDF”导出。","表格另交：請選擇「獨立圖表PDF」匯出。")
  }else{
    notice("Figure supplied separately: Select “Graphics PDF” to export it.","图片另交：请选择“独立图表PDF”导出。","圖片另交：請選擇「獨立圖表PDF」匯出。")
  }
  let sec(k, label) = if has(slot(k)) {
    heading(numbering: none, label)
    slot(k)
    parbreak()
  }
  let appendices() = if has(slot("appendix")) {
    counter(heading).update(0)
    set heading(supplement: [Appendix], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) } else { numbering("A.1", ..ns) }
    })
    let doc = slot("appendix")
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(body, letter) = {
      for k in (image, table) { counter(figure.where(kind: k)).update(0) }
      counter(math.equation).update(0)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: n => letter + str(n))
      set math.equation(numbering: n => "(" + letter + str(n) + ")")
      body
    }
    if cuts.len() == 0 {
      heading(numbering: none)[Appendix A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  set footnote.entry(separator: none, clearance: 0pt, gap: 0pt) if mode == "graphics"
  show footnote.entry: it => if mode == "graphics" { [] } else { it }
  if has(title) and mode != "abstract" { align(center, strong(title)) }
  if mode == "graphics" {
    let presentation = state("srcd-presentation", title)
    let record(f) = context {
      let p = oni-parts(f)
      if p != none {
        let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
        let num = if f.numbering == none { "" } else { numbering(f.numbering, n) }
        [#metadata((section: presentation.get(), kind: f.kind, body: p.body, caption: p.title, number: num, supplement: f.supplement, translated: p.translated, note: p.note)) <srcd-graphic>]
      }
    }
    {
      set par(first-line-indent: 0pt, leading: 0pt, spacing: 0pt)
      show text: _ => []
      show raw: _ => []
      show line: _ => []
      show heading: h => if kind == "symposium" and h.level == 1 { presentation.update(h.body) }
      show math.equation: _ => []
      show footnote: _ => []
      show ref: _ => []
      show figure.where(kind: image): set figure(alt: "Graphic supplied in the graphics file.")
      show figure.where(kind: table): set figure(alt: "Table supplied in the graphics file.")
      show figure.where(kind: image).or(figure.where(kind: table)): record
      show table: t => context {
        [#metadata((section: presentation.get(), kind: table, body: t, caption: none, number: "", supplement: [Table], translated: none, note: none)) <srcd-graphic>]
      }
      slot("integrative-statement")
      slot("abstract")
      slot("body")
      slot("session-description")
      slot("figures")
      slot("tables")
      appendices()
    }
    context {
      let items = query(<srcd-graphic>).map(x => x.value)
      let previous = title
      let note-count = counter("srcd-graphics-note")
      for (i, p) in items.enumerate() {
        if p.section != previous and has(p.section) {
          heading(numbering: none, p.section)
          previous = p.section
        }
        {
          show footnote: f => {
            note-count.step()
            context {
              let n = note-count.get().first()
              super(str(n))
              [#metadata((item: i, n: n, body: f.body)) <srcd-display-note>]
            }
          }
          if p.caption != none {
            block(width: 100%, sticky: true, below: 6pt, align(left, {
              if has(p.number) { strong([#p.supplement #p.number]); parbreak() }
              emph(p.caption)
            }))
          }
          align(center, p.body)
          if p.translated != none { p.translated }
          if p.note != none { p.note }
        }
        context {
          for note in query(<srcd-display-note>).map(e => e.value).filter(e => e.item == i) {
            block(width: 100%, above: 3pt, [#super(str(note.n)) #note.body])
          }
        }
        parbreak()
      }
    }
  } else if mode == "description" {
    if has(slot("session-description")) { slot("session-description") }
  } else if mode == "proof" {
    show: oni-figures
    if authors.len() > 0 { align(center, authors.map(a => a.name).join(", ")) }
    sec("integrative-statement", [Integrative statement])
    sec("abstract", [Abstract])
    if meta.keywords_list.len() > 0 { [#emph[Keywords:] #meta.keywords_list.join("; ")] }
    slot("body")
    sec("session-description", [Session description])
    slot("figures")
    slot("tables")
    appendices()
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      heading(numbering: none)[References (complete checking copy)]
      if has(slot("bibliography")) { render-bib(slot("bibliography"), size: 12pt, leading: lead, entry-spacing: lead, hanging-indent: .5in) }
      else { slot("bib_manual") }
    }
    if named { sec("acknowledgements", [Acknowledgments]) }
  } else {
    show figure.where(kind: image): set figure(alt: "Graphic supplied separately.")
    show figure.where(kind: table): set figure(alt: "Table supplied separately.")
    show figure.where(kind: image).or(figure.where(kind: table)): f => graphic-notice(f.kind)
    show table: _ => pdf.artifact(graphic-notice(table))
    sec("integrative-statement", [Integrative statement])
    if has(slot("abstract")) { slot("abstract"); parbreak() }
    slot("body")
    if has(slot("figures")){graphic-notice(image)}
    if has(slot("tables")){graphic-notice(table)}
    if has(slot("session-description")) {
      notice("Session description: Select “Session description” to export it separately.", "会议描述：请选择“会议描述”单独导出。", "會議描述：請選擇「會議描述」另行匯出。")
    }
    if has(slot("appendix")) {
      notice("The abstract has no appendix. Select Complete checking copy for the appendix text and Graphics PDF for its figures and tables.", "摘要不设附录；请选择完整核对稿核对附录文字，或独立图表PDF导出附录图表。", "摘要不設附錄；請選擇完整核對稿核對附錄文字，或獨立圖表PDF匯出附錄圖表。")
    }
    if meta.keywords_list.len() > 0 {
      notice("The SRCD submission uses review panels rather than a keyword list. Your keywords remain in the manuscript.","SRCD投稿按评审专题分类，关键词仍保存在原稿件。","SRCD投稿按評審專題分類，關鍵詞仍保存在原稿件。")
    }
    if has(slot("bibliography")) or has(slot("bib_manual")) {
      notice("The SRCD abstract uses in-text citations without a reference list. Your bibliography remains in the manuscript; select “Complete checking copy” to export it.", "SRCD摘要只用文内引文，不列文献表；文献仍保存在原稿件；请选择“完整核对稿”导出。", "SRCD摘要只用文內引文，不列文獻表；文獻仍保存在原稿件；請選擇「完整核對稿」匯出。")
    }
  }
}
