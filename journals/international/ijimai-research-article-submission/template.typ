#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  show: oni-academic-defaults
  let accent = rgb("#0098cd")
  let serif = latin-serif.slice(3)
  let journal = [International Journal of Interactive Multimedia and Artificial Intelligence]
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let membership(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(membership).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false) and a.at("email", default: "") != "")
  let initials = if named { meta.at("short_author_list", default: "") } else { "" }
  let article-doi = meta.at("article_doi", default: "")
  let vol = meta.at("journal_volume", default: ""); let issue = meta.at("journal_issue", default: "")
  let year = meta.at("publication_year", default: "")
  let start = calc.max(1, int(meta.at("starting_page", default: 1)))
  let dates = (("received_date", [Received]), ("accepted_date", [Accepted]), ("published_date", [Published"]))
  let has-dates = dates.filter(((k, what)) => meta.at(k, default: "") != "")
  let rule() = line(length: 100%, stroke: .5pt + accent)
  let major(title) = heading(level: 1, outlined: false, numbering: none, title)
  set document(title: meta.title, author: authors.map(a => a.name), keywords: meta.keywords_list)
  set columns(gutter: 4mm)
  set page(paper: "ansi-a", margin: 15mm, columns: 2,
    header-ascent: 8pt,
    header: context {
      let n = counter(page).get().first()
      set align(center)
      set text(font: latin-sans, size: 10pt, style: "italic", fill: accent)
      if calc.odd(n) { [Regular Issue] }
      else {
        journal
        if vol != "" { [, Vol. #vol] }
        if issue != "" { [, № #issue] }
      }
    },
    footer: context align(center, text(font: latin-sans, fill: accent, size: 8pt, "- " + str(counter(page).get().first()) + " -")),
  )
  counter(page).update(start)
  set text(font: serif, size: 9pt, lang: "en")
  set par(first-line-indent: (amount: 1em, all: true), justify: true, leading: 5pt, spacing: 2.5mm)
  set math.equation(numbering: "(1)", supplement: none)
  show ref: it => {
    let e = it.element
    if e != none and e.func() == math.equation { link(e.location(), numbering("(1)", ..counter(math.equation).at(e.location()))) }
    else { it }
  }
  let num(..s) = {
    let n = s.pos()
    numbering(("I.", "A.", "1.", "a").at(calc.min(4, n.len()) - 1), n.last())
  }
  set heading(numbering: num)
  show heading: set text(size: 10pt, fill: accent, weight: "regular")
  show heading: set block(sticky: true, above: 12pt, below: 8pt)
  show heading.where(level: 1): it => block(width: 100%, sticky: true, {
    align(center, smallcaps(it))
    v(1mm)
    rule()
  })
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic")
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure(supplement: [Table], numbering: "I")
  set figure.caption(separator: [. ])
  show figure.caption: set text(size: 8pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: false)
  show figure.caption.where(kind: table): it => block(sticky: true, smallcaps(it))
  set table(inset: 2pt); set footnote.entry(indent: 0pt)
  show regex("[!-~]{64,}"): s => s.text.clusters().chunks(13).map(x => x.join("")).join(sym.zws)
  let title-label(t) = {
    text(font: latin-sans, size: 14pt, fill: accent, smallcaps(t))
    v(1mm)
    rule()
  }
  let front = {
    set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
    v(5mm)
    block(below: 6mm, {
      set par(leading: 11pt)
      text(size: 24pt, top-edge: 1em, bottom-edge: 0pt, meta.title)
    })
    if authors.len() > 0 {
      block(below: 6mm, text(size: 12pt, fill: accent, authors.map(a => {
        let unit = membership(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
        a.name
        if unit != "" { super(unit) }
        let orcid = a.at("orcid", default: "")
        if orcid != "" { h(2pt); link("https://orcid.org/" + orcid, box(image("ORCID_iD.svg", height: 8pt, alt: "ORCID iD"))) }
        if a.at("corresponding", default: false) { super(sym.star) }
      }).join[, ]))
    }
    let details = {
      for (i, u) in units.enumerate() { block(below: 4pt, text(size: 10pt)[#super(str(i + 1)) #u]) }
      if contacts.len() > 0 {
        let suffix = if contacts.len() == 1 { [Corresponding author:] } else { [Corresponding authors:] }
        block(above: 3mm, text(size: 8pt)[#text(accent)[#super(sym.star) #suffix] #contacts.map(a => link("mailto:" + a.email, a.email)).join[, ]])
      }
      if named and "author-notes" in slots { slots.at("author-notes") }
      if has-dates.len() > 0 {
        block(width: 100%, stroke: (y: .5pt + accent), inset: (y: 4pt), text(font: latin-sans, size: 8pt,
          has-dates.map(((k, what)) => [#what #meta.at(k)]).join(text(accent)[ | ])))
      }
    }
    if authors.len() > 0 or has-dates.len() > 0 or "abstract" in slots {
      grid(columns: (1fr, 51mm), gutter: 3mm, align: bottom,
        details, align(right, image("UNIR_logo.svg", width: 51mm, alt: "Universidad Internacional de La Rioja")))
    }
    if "abstract" in slots or meta.keywords_list.len() > 0 or article-doi != "" {
      v(12mm)
      grid(columns: (1fr, 48mm), gutter: 8mm, align: top,
        {
          if "abstract" in slots {
            title-label([Abstract])
            set par(justify: true)
            slots.abstract
          }
        },
        {
          if meta.keywords_list.len() > 0 {
            title-label([Keywords])
            [#meta.keywords_list.sorted(key: lower).join(", ").]
          }
          if article-doi != "" {
            let u = "https://doi.org/" + article-doi
            block(width: 100%, above: 4mm, stroke: (y: .5pt + accent), inset: (y: 4pt),
              text(font: latin-sans, size: 7pt)[#text(accent)[DOI:] #link(u, article-doi)])
          }
        })
    }
  }
  context {
    let width = 186mm
    if measure(front, width: width).height < 176mm {
      place(top + left, float: true, scope: "parent", clearance: 12mm, block(width: 100%, front))
    } else {
      {
        set page(columns: 1)
        front
      }
    }
  }
  if named and initials != "" and article-doi != "" and year != "" {
    place(bottom, float: true, scope: "parent", clearance: 3mm, block(width: 100%, inset: 6pt,
      stroke: .5pt + accent, fill: rgb("#eaf6fd"), text(size: 8pt, context {
        let ending = counter(page).final().first()
        let u = "https://doi.org/" + article-doi
        [Please, cite this article as: #initials. #meta.title, #journal#if vol != "" {[, vol. #vol]}#if issue != "" {[, no. #issue]}, pp. #start–#ending, #year, #link(u)]
      })))
  }
  let wrap-text(doc, left: none) = layout(sz => {
    set par(first-line-indent: 0pt, justify: true)
    let parts = if doc.func() == [].func() { doc.children } else { (doc,) }
    let i = parts.position(it => it.func() == text and it.text.len() > 0)
    if i == none {
      if left != none { grid(columns: (2cm, 1fr), gutter: 4pt, left, doc) } else { doc }
      return
    }
    let glyphs = parts.at(i).text.clusters()
    let asset = if left == none { text(size: 25pt, fill: accent, glyphs.first()) } else { left }
    let w = if left == none { measure(asset).width } else { 2cm }
    let narrow = sz.width - w - 4pt
    if narrow < 30pt { doc; return }
    let words = glyphs.slice(if left == none { 1 } else { 0 }).join("").split(" ")
    let prefix = parts.slice(0, i).join()
    let height = if left == none { measure(block(width: narrow, [X\ X])).height } else { measure(block(width: w, asset)).height }
    let take = 1
    for j in range(2, words.len() + 1) {
      if measure(block(width: narrow, prefix + words.slice(0, j).join(" "))).height <= height { take = j } else { break }
    }
    let start-text = if left == none { [#text(accent, smallcaps(words.first())) #words.slice(1, take).join(" ")] } else { words.slice(0, take).join(" ") }
    grid(columns: (w, 1fr), gutter: 4pt, align: top, asset, prefix + start-text)
    words.slice(take).join(" ")
    parts.slice(i + 1).join()
  })
  if "introduction" in slots { let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let first-heading=intro-nodes.position(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if first-heading==none {
      heading(level: 1)[Introduction]
      wrap-text(intro-content)
    } else {
      intro-nodes.slice(0,first-heading+1).join()
      wrap-text(intro-nodes.slice(first-heading+1).join())
    }
  }
  slots.body
  if "appendix" in slots {
    major([Appendix]); counter(heading).update(0)
    set heading(numbering: (..n) => { let v = n.pos(); numbering("A.1", calc.max(1, v.first()), ..v.slice(1)) })
    slots.appendix
  }
  if named and "credit" in slots { major([CRediT Authorship Contribution Statement]); slots.credit }
  if "data-availability" in slots { major([Data Statement]); slots.at("data-availability") }
  if named and "conflict-of-interest" in slots { major([Declaration of Conflicts of Interest]); slots.at("conflict-of-interest") }
  if named and ("acknowledgements" in slots or "funding" in slots) {
    major([Acknowledgment])
    slots.at("acknowledgements", default: [])
    slots.at("funding", default: [])
  }
  if slots.at("bibliography",default:none) not in (none,[]) {
    major([References])
    render-bib(slots.bibliography, size: 8pt, leading: 4pt, entry-spacing: 5pt)
  }
  for (i, a) in authors.enumerate() {
    let bio = "author-bio-" + str(i + 1)
    let photo = "author-photo-" + str(i + 1)
    if bio in slots or photo in slots {
      let label = [#text(font: latin-sans, fill: accent, a.name)#parbreak()#slots.at(bio, default: [])]
      block(above: 13pt, breakable: true, {
        set text(size: 8pt)
        set par(first-line-indent: 0pt, leading: 4pt)
        if photo in slots {
          show figure.where(kind: image): it => it.body
          show image: set image(width: 2cm)
          wrap-text(label, left: slots.at(photo))
        } else { label }
      })
    }
  }
}
