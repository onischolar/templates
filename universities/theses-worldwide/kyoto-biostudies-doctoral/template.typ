#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let names = if named and meta.authors.len()>0 { meta.authors.map(a => a.name).join(", ") } else { "" }
  let ja = "japanese-edition" in slots or meta.lang_code == "ja"
  let t(a, b) = if ja { b } else { a }
  let s(k) = slots.at(k, default: [])
  let next() = pagebreak(weak: true)
  let major(t, c, listed: true) = {
    next()
    v(16pt)
    heading(numbering: none, outlined: listed)[#t]
    c
  }
  let chapter(n) = if ja { [第#numbering("一", n)章] } else { [Chapter #n] }
  set document(title: meta.title, author: if named { meta.authors.map(a => a.name) } else { () })
  set page(paper: "a4", margin: 30mm, numbering: none, number-align: center + bottom, footer-descent: 20.1pt)
  set text(font: latin-serif + zh-serif, lang: t("en", "ja"), size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 8pt, spacing: 8pt)
  show heading: set text(size: 12pt, weight: "bold")
  show figure.caption: set text(size: 10pt)
  show figure.where(kind: table): set figure.caption(position: top)
  show footnote.entry: set text(size: 9pt)
  set footnote.entry(gap: 9pt)
  if "spine-only" in slots {
    let sideways(x, w) = rotate(90deg, reflow: true, block(width: w, align(center, x)))
    let upright(x) = stack(dir: ttb, spacing: 2pt, ..x.clusters().map(c => text(c)))
    let title = if ja { upright(meta.title) } else { sideways(meta.title, 120mm) }
    let name = if names=="" { none } else if ja { upright(names) } else { sideways(names, 45mm) }
    align(center + horizon, block(breakable: false,
      stack(dir: ttb, spacing: 15mm, title, ..if named and names != "" { (name,) } else { () })))
  } else {
    v(151pt)
    align(center, {
      block(text(font: latin-sans + zh-sans, size: 24pt, meta.title))
      v(1fr)
      if named and names != "" { block(text(size: 14pt, names)) }
      v(if ja { 159pt } else { 115pt })
    })
    if "cover-only" not in slots {
      next()
      set page(numbering: "1")
      counter(page).update(1)
      major(t("Table of Contents", "目次"), {
        set text(size: 11pt)
        set par(leading: 11pt, spacing: 4pt)
        align(right, text(t("page", "頁")))
        outline(title: none, indent: 14pt, depth: 2)
      }, listed: false)
      major(t("Abstract", "要旨"), s("abstract"))
      if "abbreviations" in slots { major(t("Abbreviations", "略語表"), s("abbreviations")) }
      next()
      {
        set par(first-line-indent:if ja{12pt}else{18pt})
        show figure.caption:set par(first-line-indent:0pt)
        show table.cell:set par(first-line-indent:0pt)
        show footnote.entry:set par(first-line-indent:0pt)
        show heading:set par(first-line-indent:0pt)
        set heading(numbering: (..ns) => {
          let n = ns.pos()
          if n.len() == 1 { chapter(n.first()) } else { numbering("1-1", ..n) }
        })
        show heading.where(level: 1): h => context {
          next()
          let n = counter(heading).at(h.location()).first()
          v(129pt)
          align(center, text(size: 24pt, weight: "bold", chapter(n)))
          v(102pt)
          align(center, text(size: 24pt, weight: "bold", h.body))
          next()
        }
        slots.body
      }
      if "appendix" in slots { major(t("Appendix", "付録"), slots.appendix) }
      if slots.bibliography != none {
        major(t("Bibliography", "文献"), render-bib(slots.bibliography, leading: 2pt, entry-spacing: 6pt))
      }
      if named and ("acknowledgements" in slots or "foundational-publications" in slots) {
        major(t("Acknowledgment", "謝辞"), {
          if "acknowledgements" in slots { slots.acknowledgements }
          if "foundational-publications" in slots {
            block(t("This thesis is based on material contained in the following scholarly paper(s).",
              "本学位論文は以下の学術論文の内容に基づいて書かれたものである。"))
            slots.at("foundational-publications")
          }
        })
      }
    }
  }
}
