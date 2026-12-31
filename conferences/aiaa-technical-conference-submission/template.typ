#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let journal = false
  let authors = if meta.is_blind { () } else { meta.authors }
  let aff(a) = a.at("affiliation", default: "")
  let groups = ()
  for (i, a) in authors.enumerate() {
    if groups.len() > 0 and groups.last().unit == aff(a) {
      let g = groups.pop()
      g.members.push((i, a))
      groups.push(g)
    } else { groups.push((unit: aff(a), members: ((i, a),))) }
  }
  let roles = meta.at("author_role", default: "").split(";")
  let grades = meta.at("author_grade", default: "").split(";")
  let labels = ("*", "†", "‡", "§", "¶", "‖", "#", "**", "††", "‡‡")
  let leading = if journal { 10pt } else { 2pt }
  let part(k, title, numbered: false) = {
    if k in slots {
      if k=="conclusion"{let section-content=slots.at(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 { {set heading(outlined:false);it} } else {it}
      }
    } else { heading(level:1,outlined:false,title);section-content }}else{if numbered {
        heading(level: 1, outlined: false, title)
      } else {
        heading(level: 1, numbering: none, outlined: false, title)
      }
      slots.at(k)}
    }
  }
  let num(..ns) = {
    let a = ns.pos()
    numbering(("I.", "A.", "1.", "a.").at(calc.min(a.len(), 4) - 1), a.last())
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 9pt, all: false), leading: leading, spacing: leading, justify: true)
  set heading(numbering: num)
  show heading: set block(sticky: true, above: 12pt, below: 5pt)
  show heading: set text(size: 11pt, weight: "bold")
  show heading.where(level: 1): set text(size: 12pt)
  show heading.where(level: 1): set align(center)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): f => {
    show figure.caption: it => block(sticky: true, it)
    f
  }
  show figure.where(kind: image): set figure(supplement: [Fig.])
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 10pt, weight: "bold")
  show figure.caption: set par(first-line-indent: 0pt, leading: 2pt, justify: false)
  show figure.caption: set align(center)
  set table(inset: (x: 3pt, y: 3pt))
  show table: set text(size: 9.5pt)
  show figure.where(kind:image):set block(above: 10pt + leading, below: 10pt + leading)
  show regex("[!-~]{58,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  align(center, {
    set par(first-line-indent: 0pt, leading: 3pt)
    block(sticky: true, below: 19pt, text(size: 17pt, weight: "bold", meta.title))
    for g in groups {
      block(below: 3pt, g.members.map(((i, a)) => {
        let info = (roles.at(i, default: ""), grades.at(i, default: "")).filter(x => x != "")
        if info.len() > 0 {
          let m = fn => labels.at(fn - 1, default: str(fn))
          [#a.name#footnote(info.join(", ") + ".", numbering: m)]
        } else { a.name }
      }).join(", ", last: " and "))
      if g.unit != "" { block(below: 13pt, emph(g.unit)) }
    }
  })
  if not meta.is_blind and "author-notes" in slots { slots.at("author-notes") }
  if "abstract" in slots {
    block(above: if journal { 16pt } else { 11pt }, below: 14pt, pad(x: .5in, strong(slots.abstract)))
  }
  part("nomenclature", [Nomenclature], numbered: not journal)
  slots.body
  part("conclusion", [Conclusion], numbered: true)
  if "appendix" in slots {
    heading(numbering: none, outlined: false)[Appendix]
    set heading(numbering: none)
    slots.appendix
  }
  let ai = slots.at("ai-use", default: none)
  if (not meta.is_blind and ("acknowledgements" in slots or "funding" in slots)) or ai not in (none, [], [ ]) {
    heading(numbering: none, outlined: false)[Acknowledgments]
    if not meta.is_blind {
      slots.at("acknowledgements", default: [])
      slots.at("funding", default: [])
    }
    if ai not in (none, [], [ ]) { parbreak(); ai }
  }
  part("data-availability", [Data Availability])
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(numbering: none, outlined: false)[References]
    render-bib(slots.bibliography, size: if journal { 10pt } else { 9pt }, leading: 3pt, entry-spacing: 3pt)
  } else if slots.at("bib_manual", default: none) not in (none, [], [ ]) {
    heading(numbering: none, outlined: false)[References]
    slots.bib_manual
  }
}
