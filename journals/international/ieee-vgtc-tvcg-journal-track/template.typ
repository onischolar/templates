#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let part=meta.at("document_part",default:"full")
  let member = meta.at("membership", default: "").split(";")
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (top: .75in, bottom: .625in, inside: .75in, outside: .625in), columns: 2)
  set columns(gutter: .17in)
  set text(font: latin-serif, size: 9pt, lang: "en", top-edge: 9pt, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 1em, all: false), justify: true, leading: 1pt, spacing: 0pt)
  show figure.where(kind: "algorithm"): set par(spacing: 4pt)
  show figure.where(kind: "algorithm"): set block(above: 4pt, below: 4pt)
  set heading(numbering: "1.1.1")
  show heading: set block(sticky: true, above: 8pt, below: 4pt)
  show heading: set text(font: ("Helvetica",) + latin-sans, size: 9pt, weight: "bold")
  show heading.where(level: 1): item => context {
    set par(first-line-indent: 0pt)
    block(sticky: true, above: 9pt, below: 5pt)[
      #if item.numbering != none { numbering(item.numbering, ..counter(heading).get()); h(6pt) }#smallcaps(item.body)
    ]
  }
  show heading.where(level: 3): set text(weight: "regular")
  show heading.where(level: 4): set text(weight: "regular", style: "italic")
  show footnote.entry: item => {
    set text(size: 8pt)
    set par(first-line-indent: 0pt, leading: 1.5pt)
    let n = counter(footnote).at(item.note.location()).first()
    [#n. #item.note.body]
  }
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure(supplement: [Figure])
  set figure.caption(separator: [: ])
  show figure.caption: set text(font: ("Helvetica",) + latin-sans, size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false, leading: 2pt)
  show figure.caption.where(position: bottom): set align(left)
  show figure.caption.where(position: bottom): it => block(width:100%,it)
  show figure.caption.where(position: top): set align(center)
  set table(inset: (x: 2pt, y: 2pt))
  show table: set text(size: 8pt)
  show regex("[!-~]{43,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  let label(k, title) = {
    if k in slots {
      heading(numbering: none, outlined: false, title)
      slots.at(k)
    }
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
    if slots.bibliography not in (none,[],[ ]) {
      heading(numbering:none,outlined:false)[References]
      render-bib(slots.bibliography,size:8pt,leading:1.5pt,entry-spacing:2pt)
    }
  }
  if part=="appendix" {
    place(top,scope:"parent",float:true,block(width:100%,align(center,text(size:18pt,font:("Helvetica",)+latin-sans,[Appendices: #meta.title]))))
    appendices()
    bibliography-section()
    return
  }
  place(top, scope: "parent", float: true, block(width: 100%, {
    align(center, {
      set text(top-edge: 1em, bottom-edge: 0pt)
      set par(first-line-indent: 0pt, leading: 2pt)
      text(font: ("Helvetica",) + latin-sans, size: 18pt, meta.title)
    })
    if authors.len() > 0 {
      v(17pt)
      align(center, text(font: ("Helvetica",) + latin-sans, size: 10pt,
        authors.enumerate().map(((i, a)) => {
          let degree = member.at(i, default: "")
          [#a.name#if degree in ("Member", "Student Member") { [, #emph[#degree, IEEE]] }]
        }).join(", ", last: if authors.len() == 2 { " and " } else { ", and " })))
    }
    let teaser=slots.at(if meta.is_blind and "teaser-blind" in slots{"teaser-blind"}else{"teaser"},default:none)
    if teaser!=none and teaser!=[] {
      v(10pt)
      pad(x: .33in, block(width: 100%, teaser))
    }
    if "abstract" in slots or meta.keywords != "" {
      v(9pt)
      pad(x: .33in, {
        set par(first-line-indent: 0pt, leading: 2pt, justify: true)
        set text(font: ("Helvetica",) + latin-sans, size: 8pt)
        if "abstract" in slots { block(below: 6pt)[#strong[Abstract]—#slots.abstract] }
        if meta.keywords != "" { block[#strong[Index Terms]—#meta.keywords] }
      })
    }
    [#metadata(none)<vgtc-front-end>]
    v(7pt)
    align(center)[#line(length: 72pt, stroke: .45pt)#h(3pt)#text(size: 9pt, sym.diamond.stroked)#h(3pt)#line(length: 72pt, stroke: .45pt)]
  }))
  if authors.len() > 0 {
    place(left + bottom, float: true, block(width: 100%, {
      align(center, line(length: 50%, stroke: .4pt))
      set text(font: latin-serif, size: 7.5pt, style: "italic")
      set par(first-line-indent: 0pt, justify: false, leading: 2pt)
      v(4pt)
      set list(indent: 0pt, body-indent: 3pt, spacing: 3pt)
      for a in authors {
        let affiliation = a.at("affiliation_list", default: ()).map(u => if u.at("name_en", default: "") != "" { u.name_en } else { u.name }).join("; ")
        let mail = a.at("email", default: "")
        list.item([#a.name#if affiliation not in ("",none) [ is with #affiliation.]#if mail != "" [ E-mail: #link("mailto:" + mail, mail).]#if a.at("orcid",default:"")!="" [ ORCID: #link("https://orcid.org/"+a.orcid.replace(regex("^https?://orcid\\.org/"),""),a.orcid.replace(regex("^https?://orcid\\.org/"),"")).]])
      }
      v(4pt)
      [Manuscript received xx xxx. 202x; accepted xx xxx. 202x. Date of Publication xx xxx. 202x; date of current version xx xxx. 202x.]
      linebreak()
      [For information on obtaining reprints of this article, please send e-mail to: reprints`@`ieee.org.]
      linebreak()
      [Digital Object Identifier: xx.xxxx/TVCG.202x.xxxxxxx]
    }))
  }
  // Native marks inside a page-spanning float do not emit their note bodies.
  // Print only the missing entries below the first-page column, without renumbering.
  context {
    let ends = query(<vgtc-front-end>)
    if ends.len() > 0 {
      let printed = query(footnote.entry).map(entry => entry.note.location())
      let notes = query(selector(footnote).before(ends.first().location())).filter(n => n.location() not in printed)
      if notes.len() > 0 {
        place(bottom + left, float:true, block(width:100%, {
          set text(size:8pt)
          set par(first-line-indent:0pt, leading:1.5pt)
          for n in notes {
            let num = counter(footnote).at(n.location()).first()
            block[#num. #n.body]
          }
        }))
      }
    }
  }
  if "opening" in slots {
    slots.opening
    pagebreak(weak: true)
    slots.body
  } else {
    let section-images = counter("vgtc-main-images")
    show figure.where(kind: image): item => {
      section-images.step()
      // Anchor immediately before the first figure so the page decision survives a break.
      [#metadata(none) <vgtc-before-image>]
      context {
        if section-images.get().first() == 1 and query(<vgtc-before-image>).first().location().page() == 1 { pagebreak(weak: true) }
        item
      }
    }
    slots.body
  }
  label("supplemental-materials", [Supplemental Materials Index])
  label("figure-credits", [Figure Credits])
  if not meta.is_blind {
    if "acknowledgements" in slots or "ai-use" in slots {
      heading(numbering:none)[Acknowledgments]
      if "acknowledgements" in slots {slots.acknowledgements}
      if "ai-use" in slots {slots.at("ai-use")}
    }
    label("author-contributions", [Author Contributions])
  } else if "ai-use" in slots {label("ai-use", [Acknowledgments])}
  bibliography-section()
  if part=="full" {appendices()}
  if part=="main" and slots.at("appendix",default:none) not in (none,[],[ ]) { block(width:100%,above:6pt,text(style:"italic")[Appendix not included in the main paper. Select Separate appendices to export it or Full paper with appendices to inspect it.]) }
}
