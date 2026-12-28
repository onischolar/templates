#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let authors = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  set par(justify: false, first-line-indent: .5in, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: "1.1")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set par(first-line-indent: 0pt)
  show heading: set block(above: 12pt, below: 6pt, sticky: true)
  set math.equation(numbering: "(1)", number-align: right)
  show raw.where(block: true): oni-raw-block
  show figure.where(kind:"algorithm"):f=>{
    set block(above:5pt,below:5pt)
    show line:h=>block(above:3pt,below:3pt,h)
    f
  }
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, justify: false)
  show table: set text(size: 10pt)
  show table: set par(first-line-indent: 0pt, leading: 4pt)
  show figure.where(kind: table): set block(breakable: true)
  show figure.caption: set par(first-line-indent: 0pt, leading: 6pt)
  show figure.caption: set text(size: 12pt)
  show link:l=>{show regex("\\S{36,}"):p=>p.text.clusters().chunks(9).map(c=>c.join()).join(sym.zws);l}
  let kind-token(f) = if f.kind == table { "t" } else { "f" }
  let dest(f, n) = label("jmis-float-" + kind-token(f) + "-" + str(n))
  let at-num(f) = counter(figure.where(kind: f.kind)).at(f.location()).at(0,default:1)
  let short(f,n)=if f.numbering == none { str(n) } else { numbering(f.numbering,n) }
  show ref: it => context {
    let f = it.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<jmis-deferred-float>).any(m => m.value.source == f.location()) {
      let n = at-num(f)
      let name = if it.supplement == auto { f.supplement } else { it.supplement }
      link(dest(f, n), [#if name != none { [#name ] }#short(f,n)])
    } else { it }
  }
  {
    set par(first-line-indent: 0pt, leading: 15.6pt)
    block(above: 0pt, below: 12pt, sticky: true, strong(meta.title))
    if authors.len() > 0 {
      block(below: 12pt, authors.map(a => a.name).join(", ", last: " and "))
      for a in authors {
        let aff = a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup().join("; ")
        let mail = a.at("email", default: "")
        if (aff != none and aff != "") or mail != "" {
          block(below:6pt, [#a.name#if (aff != none and aff != "") { [: #aff] }#if mail != "" { [ (#link("mailto:" + mail, mail))] }])
        }
      }
      if "author-note" in slots { slots.at("author-note") }
    }
    if "abstract" in slots { block(below: 12pt, [#strong[Abstract:] #slots.abstract]) }
    if meta.keywords_list.len() > 0 { block(below: 12pt, [#strong[Keywords:] #meta.keywords_list.join(", ")]) }
  }
  {
    let mark(f) = context {
      let n = at-num(f)
      block(above: 12pt, below: 12pt, align(center, link(dest(f, n), [#f.supplement #short(f,n) about here])))
      [#metadata((source: f.location(), kind: f.kind, body: f.body, caption: f.caption, number: short(f,n),
        supplement: f.supplement, target: dest(f, n)))<jmis-deferred-float>]
    }
    show figure.where(kind: image): mark
    show figure.where(kind: table): mark
    slots.body
    if "appendix" in slots {
      heading(numbering: none)[Appendix]
      counter(heading).update(0)
      { set heading(numbering: "A.1", supplement: [Appendix]); slots.appendix }
    }
  }
  if not meta.is_blind and "acknowledgements" in slots {
    heading(numbering: none)[Acknowledgements]
    slots.acknowledgements
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) or (slots.at("bib_manual",default:none) not in (none,[],[ ])) {
    heading(numbering: none)[References]
    if slots.at("bibliography",default:none) not in (none,[],[ ]) {
      render-bib(slots.bibliography, leading: 15.6pt, entry-spacing: 15.6pt)
    } else { slots.at("bib_manual",default:none) }
  }
  context {
    let rows = query(<jmis-deferred-float>).map(m => m.value)
    if rows.len() > 0 {
      pagebreak(weak: true)
      set figure.caption(position: top)
      for r in rows {
        let material = figure(r.body, kind: r.kind, supplement: r.supplement,
          caption: if r.caption == none { none } else { r.caption.body }, numbering: _ => r.number)
        let tagged = [#material#r.target]
        if r.kind == table and measure(material,width:6.5in).height < 4in {
          block(breakable:false,above:9pt,tagged)
        } else { tagged }
      }
    }
  }
}
