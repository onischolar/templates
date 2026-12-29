#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let journal = [Journal of Statistical Software]
  let journal-url = "https://www.jstatsoft.org/"
  let short = meta.at("short_title", default: "")
  let base = 11pt
  let roman = latin-serif.slice(4)
  let rule(w: .4pt) = line(length: 100%, stroke: w + black)
  let running-title = if not named or short == "" { meta.title } else { short }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: (left: 81pt, right: 73pt, top: 99pt, bottom: 105pt), header-ascent: 22pt, header: context {
    let n = counter(page).get().first()
    if n > 1 {
      set text(font: roman, size: base)
      set par(first-line-indent: 0pt)
      if calc.odd(n) {
        grid(columns: (1fr, auto, 1fr), align: (left, center, right), [], emph(journal), str(n))
      } else {
        grid(columns: (auto, 1fr, auto), align: (left, center, right), str(n), pad(x: 13pt, running-title), [])
      }
    }
  })
  set text(font: roman, size: base, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, first-line-indent: 0pt, leading: 2.6pt, spacing: 4.5pt)
  let nums(pat, ..seq) = {
    let ns = seq.pos().filter(n => n > 0)
    if ns.len() > 0 { numbering(pat, ..ns) }
  }
  set heading(numbering: nums.with("1.1."))
  show heading: set block(sticky: true, above: 16pt, below: 5pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 1): set align(center)
  show heading.where(level: 1): set text(size: 14pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level: 3): set text(size: 11pt, style: "italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 11pt, weight: "regular", style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  set figure.caption(position: bottom, separator: [: ])
  show figure.where(kind: table): f => {
    let counter-of-table = counter(figure.where(kind: table))
    block(breakable: true, width: 100%, {
      f.body
      if f.caption != none {
        block(above: 5pt, width: 100%, context {
          set align(center)
          let i = counter-of-table.at(f.location())
          [#f.supplement #numbering(f.numbering, ..i): #f.caption.body]
        })
      }
    })
  }
  show figure.caption: set par(justify: false)
  show figure.caption: set block(above: 5pt)
  show figure.where(kind: image): f => block(f)
  set table(inset: (x: 3pt, y: 3pt))
  show raw.where(block: true): set text(size: 10pt)
  set footnote(numbering: "1")
  show regex("[!-~]{64,}"): s => s.text.clusters().chunks(12).map(x => x.join("")).join(sym.zws)
  grid(columns: (76pt, 1fr), gutter: 22pt, align: (center + horizon, center + horizon),
    image("jsslogo.jpg", height: 23mm, alt: "JSS"),
    block({
      rule(w: 3pt)
      v(10pt)
      align(center, text(size: 23pt, style: "italic", journal))
      v(10pt)
      rule(w: 3pt)
    }))
  block(width: 100%, above: 29pt, below: 20pt, sticky: true, align(center, par(justify: false, first-line-indent: 0pt, text(size: 17pt, weight: "bold", meta.title))))
  if authors.len() > 0 {
    for group in authors.chunks(2) {
      grid(columns: (1fr,) * group.len(), gutter: 11pt, align: center + top, ..group.map(a => block({
        strong(text(size: 12pt, a.name))
        if (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).len()>0 { parbreak();
 text(size: base, (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).join("; ")) }
      })))
      v(7pt)
    }
  }
  if named and "author-notes" in slots { slots.at("author-notes") }
  if "abstract" in slots or meta.keywords_list.len() > 0 {
    v(10pt)
    rule()
    if "abstract" in slots {
      pad(x: 28pt, block(above: 8pt, below: 10pt, {
        align(center, text(weight: "bold", size: 10pt)[Abstract])
        v(5pt)
        set text(size: 10pt)
        slots.abstract
      }))
    }
    if meta.keywords_list.len() > 0 { [#emph[Keywords]: #meta.keywords_list.join(", ").] }
    v(7pt)
    rule()
  }
  slots.body
  if named and ("acknowledgements" in slots or "funding" in slots) {
    heading(numbering: none, outlined: false)[Acknowledgments]
    slots.at("acknowledgements", default: [])
    slots.at("funding", default: [])
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading(numbering: none, outlined: false)[References]
    render-bib(slots.bibliography, size: base, leading: 2.6pt, entry-spacing: 5pt)
  }
  if "appendix" in slots {
    pagebreak(weak: true)
    counter(heading).update(0)
    set heading(numbering: nums.with("A.1."))
    slots.appendix
  }
  let contacts = authors.filter(a => a.at("corresponding", default: false) or a.at("email", default: "") != "")
  if named and ("author-address" in slots or contacts.len() > 0) {
    block(above: 28pt, sticky: true, text(size: 12pt, weight: "bold")[Affiliation:])
    if "author-address" in slots { slots.at("author-address") }
    else {
      for a in contacts {
        block(below: 5pt, {
          a.name
          if (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).len()>0 { linebreak();
 (a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")).join("; ") }
          let email = a.at("email", default: "")
          if email != "" { linebreak(); [E-mail: #link("mailto:" + email, email)] }
        })
      }
    }
  }
  place(bottom, float: true, clearance: 15pt, block(width: 100%, {
    rule()
    grid(columns: (1fr, auto), gutter: 10pt,
      text(size: 13pt, style: "italic", journal), link(journal-url),
      [published by the Foundation for Open Access Statistics], link("https://www.foastat.org/"))
    v(3pt)
    rule()
  }))
}
