#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let part=meta.at("document_part",default:"full")
  let venue=meta.at("venue",default:"vis-short")
  let g(k) = meta.at(k, default: "")
  let marked = authors.enumerate().filter(x => x.last().at("email", default: "") != "")
  let emark(i) = ("*", "†", "‡", "§", "¶").at(i, default: str(i + 1))
  let eid(i) = label("author-email-" + str(i))
  let cap(c) = {
    if c.has("text") {
      for letter in c.text.clusters() {
        text(size: if upper(letter) == letter { 9pt } else { 7pt }, upper(letter))
      }
    } else if c.has("children") { for part in c.children { cap(part) } }
    else { c }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set columns(gutter: .34in)
  set page(paper: "us-letter", columns: 2,
    margin: (left: .75in, right: .75in, top: .75in, bottom: 1in),
    numbering: none, header: context {
      if not named and g("paper_id") != "" and calc.odd(counter(page).get().first()) {
        align(center, text(size: 9pt, style: "italic")[Online Submission ID: #g("paper_id")])
      }
    })
  set text(font: latin-serif + zh-serif, lang: "en", size: 9pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: true, leading: 1pt, spacing: 1pt, first-line-indent: 1em)
  set heading(numbering: "1.1.1")
  show heading: set text(font: latin-sans + zh-sans, size: 9pt, weight: "bold")
  show heading: set par(justify: false, first-line-indent: 0pt)
  show heading: set block(above: 10pt, below: 5pt, sticky: true)
  show heading.where(level: 1): it => context {
    block(above: 10pt, below: 5pt, sticky: true, {
      if it.numbering != none { numbering(it.numbering, ..counter(heading).at(it.location())); h(5pt) }
      cap(it.body)
    })
  }
  show heading.where(level: 3): set text(weight: "regular")
  set math.equation(numbering: "(1)")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(font: ("Helvetica",)+latin-sans, size: 8pt)
  show figure.caption: set par(justify: false, first-line-indent: 0pt, leading: 1.2pt)
  show figure.caption: f => context {
    let content = if f.numbering == none { f.body } else { [#f.supplement #f.counter.display(f.numbering): #f.body] }
    layout(sz => align(if measure(box(content)).width <= sz.width { center } else { left }, content))
  }
  show footnote.entry: set text(size: 8pt)
  show footnote.entry: set par(leading: 1.5pt, first-line-indent: 0pt)
  set footnote.entry(gap: 6pt, separator: line(length: 1.2in, stroke: .4pt))
  // Reserve half an inch below ink, including room for footnote descenders.
  let copyright-reserve = .5in + 4pt
  show footnote.entry: note => context {
    if here().page() == 1 and here().position().x < 4in {
      block({ note; v(copyright-reserve) })
    } else { note }
  }

  let appendices()={
    if "appendix" in slots {
      let a=slots.appendix
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      if not a.fields().at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1) {heading[Appendix]}
      a
    }
  }
  let bibliography-section()={
    if slots.bibliography != none {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:8pt,leading:1.5pt,entry-spacing:0pt)
    }
  }
  if part=="appendix" {
    place(top,scope:"parent",float:true,block(width:100%,align(center,text(size:14.5pt,weight:"bold",[Appendices: #meta.title]))))
    appendices()
    bibliography-section()
    return
  }
  place(top + left, scope: "parent", float: true, clearance: 0pt, block(width: 100%, {
    set par(justify: false, first-line-indent: 0pt, leading: 2pt, spacing: 2pt)
    v(5.5pt)
    align(center, text(font: latin-sans + zh-sans, size: 14.5pt, weight: "bold", meta.title))
    v(20pt)
    if authors.len() > 0 {
      let cols = calc.min(4, authors.len())
      let affiliations = authors.map(a => a.at("affiliation", default: "")).filter(x => x != "")
      let shared = affiliations.dedup().filter(x => affiliations.filter(y => y == x).len() > 1)
      grid(columns: (1fr,) * cols, column-gutter: 8pt, row-gutter: 7pt,
        ..authors.enumerate().map(((i, a)) => align(center, {
          set text(font: latin-sans + zh-sans)
          let aff = a.at("affiliation", default: "")
          let j = shared.position(x => x == aff)
          let email = a.at("email", default: "")
          block(text(size: 10pt)[#a.name#if j != none { super(str(j + 1)) }#if email != "" { link(eid(i), super(emark(i))) }])
          if aff != "" and j == none { block(text(size: 8pt, aff)) }
        })))
      if shared.len() > 0 { v(4pt) }
      for (i, aff) in shared.enumerate() {
        align(center, block(text(font: latin-sans + zh-sans, size: 8pt)[#super(str(i + 1)) #aff]))
      }
      v(20pt)
    } else if g("paper_category") != "" {
      align(center, text(font: latin-sans, size: 10pt)[Category: #g("paper_category")])
      v(20pt)
    }
    let teaser=slots.at(if not named and "teaser-blind" in slots{"teaser-blind"}else{"teaser"},default:none)
    if teaser!=none and teaser!=[] { pad(x: .33in, teaser); v(9pt) }
  }))
  place(left + bottom, float: true, clearance: 0pt, block(width: 100%, {
    if marked.len() > 0 {
      set text(size: 8pt)
      set par(justify: false, first-line-indent: 0pt, leading: 1.5pt, spacing: 1.5pt)
      line(length: 1.2in, stroke: .4pt)
      for (i, a) in marked {
        [#block[#super(emark(i)) e-mail: #a.email]#eid(i)]
      }
    }
    v(copyright-reserve)
  }))

  if "abstract" in slots {
    heading(numbering: none)[Abstract]
    {
      set par(first-line-indent: 0pt)
      slots.abstract
    }
    v(9pt)
  }
  {
    set par(first-line-indent: 0pt)
    if meta.keywords != "" { block[#strong[Keywords:] #meta.keywords] }
    if "index-terms" in slots { block[#strong[Index Terms:] #slots.at("index-terms")] }
  }
  slots.body
  if "supplemental-materials" in slots {heading(numbering:none)[Supplemental Materials];slots.at("supplemental-materials")}
  if "figure-credits" in slots {heading(numbering:none)[Figure Credits];slots.at("figure-credits")}
  if (named and "acknowledgements" in slots) or "ai-use" in slots {
    heading(numbering: none)[Acknowledgments]
    if named and "acknowledgements" in slots {slots.acknowledgements}
    if "ai-use" in slots {slots.at("ai-use")}
  }
  // VR and ISMAR count appendices as main content. Other tracks export
  // the appendix after References in a full supplementary version.
  if venue in ("vr", "ismar") {appendices()}
  bibliography-section()
  if part=="full" and venue not in ("vr", "ismar") {appendices()}
  if part=="main" and venue not in ("vr","ismar") and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic")[Appendix not included in the main paper. Select Separate appendices to export it or Full paper with appendices to inspect it.]) }
}
