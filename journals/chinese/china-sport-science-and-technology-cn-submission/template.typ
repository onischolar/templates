#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], [ ])
  let get(k) = meta.at(k, default: "")
  let slot(k) = slots.at(k, default: none)
  // The editorial submission itself must contain neither authors nor funding.
  let named = not meta.is_blind
  let people = if named {meta.authors} else {()}
  set document(title: meta.title, author: people.map(a=>a.name))
  let lead = 5.25pt
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: center + bottom)
  set text(font: zh-serif, size: 10.5pt, lang: "zh", fill: black, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 21pt, all: true), leading: lead, spacing: lead, justify: true)
  if get("doctoral_forum") == true {
    block(width: 100%, below: 6pt, align(left, text(font: zh-strong, weight: "bold")[博士生论坛]))
  }
  let title(body, font: zh-serif, lang: "zh") = if has(body) {
    block(width: 100%, below: 8pt, {
      set text(font: font, size: 16pt, lang: lang, weight: "bold")
      set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
      align(left, body)
    })
  }
  title(meta.title)
  title(meta.at("title_en", default: ""), font: latin-serif, lang: "en")
  if people.len()>0 {
    block(width:100%,above:4pt,below:6pt,people.map(a=>a.name).join("、"))
    for a in people {
      let units=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
      if units.len()>0 {block(width:100%,[#a.name：#units.join("；")])}
      if has(a.at("email",default:"")) {block(width:100%,a.email)}
    }
  }
  let field(label, body, size: 10.5pt, font: zh-kai, lang: "zh") = if has(body) {
    block(width: 100%, {
      set text(font: font, size: size, lang: lang)
      set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: true)
      [#text(font: if lang == "zh" { zh-strong } else { latin-serif }, weight: "bold", label)#body]
    })
  }
  field([摘　要：], slot("abstract"))
  if meta.keywords_list.len() > 0 { field([关键词：], meta.keywords_list.join("；")) }
  field([Abstract: ], slot("abstract-en"), font: latin-serif, lang: "en")
  if meta.keywords_en_list.len() > 0 {
    field([Keywords: ], meta.keywords_en_list.join("; "), font: latin-serif, lang: "en")
  }
  let data = (
    if has(get("classification")) { [#text(font: zh-strong, weight: "bold")[中图分类号：]#get("classification")] },
    if has(get("document_code")) { [#text(font: zh-strong, weight: "bold")[文献标识码：]#get("document_code")] },
  ).filter(has)
  if data.len() > 0 {
    block(width: 100%, {
      set text(size: 9pt)
      set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
      data.join([　　])
    })
  }
  v(8pt)
  set heading(numbering: "1.1", supplement: [节])
  show heading: set text(font: zh-kai, size: 10.5pt, weight: "regular")
  show heading: set par(first-line-indent: 0pt, leading: lead, spacing: lead, justify: false)
  show heading: set block(above: lead, below: lead, sticky: true)
  show heading.where(level: 1): set text(font: zh-strong, weight: "bold")
  set footnote(numbering: "1")
  set footnote.entry(separator: line(length: 33%, stroke: 0.4pt), clearance: 6pt, gap: 3pt)
  show footnote.entry: set text(font: zh-serif, size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: true)
  show: oni-figures.with(translated: (image: [Figure], table: [Table]))
  set figure(numbering: "1", gap: 3pt)
  show figure: set block(above: lead, below: lead)
  show figure.where(kind: image): set figure(supplement: [图])
  show figure.where(kind: table): set figure(supplement: [表])
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [　])
  show figure.caption: set text(font: zh-strong, size: 9pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt, justify: false)
  show figure.caption: set align(center)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(align: center + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set text(font: zh-serif, size: 9pt)
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", supplement: [式], number-align: right)
  slot("body")
  if has(slot("appendix")) {
    render-appendix(slot("appendix"))
  }
  if named {
    field([基金项目：],slot("funding"),font:zh-serif)
    field([致谢：],if has(slot("acknowledgements")){slot("acknowledgements")}else{get("anonymous_ack_text")},font:zh-serif)
  }else{
    field([致谢：],get("anonymous_ack_text"),font:zh-serif)

  }
  let refs = slots.at("bib_entries", default: ())
  let manual = slot("bib_manual")
  if refs.len() > 0 or has(manual) {
    block(width: 100%, above: 10pt, below: lead, sticky: true, text(font: zh-strong, weight: "bold")[参考文献：])
    set text(font: zh-serif, size: 9pt)
    set par(first-line-indent: 0pt, leading: 5.25pt, spacing: 5.25pt)
    if has(manual) { manual }
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode: "hanging",entries:slots.bib_entries, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 18pt)
    }else{
      let seq = ("zh", "ja", "en", "ru")
      let ordered = seq.map(l => refs.filter(e => e.lang == l).sorted(key: e => e.order)).flatten()
      ordered += refs.filter(e => e.lang not in seq).sorted(key: e => e.order)
      if ordered.len() > 0 {
        oni-bib-default(mode: "hanging", entries: ordered, leading: 5.25pt, entry-spacing: 5.25pt, hanging-indent: 18pt)
      }
    }
  }
}
