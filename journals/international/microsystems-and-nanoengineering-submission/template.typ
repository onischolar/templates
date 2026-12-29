#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("code-availability", "code-availability-blind"), ("competing-interests", "competing-interests-blind")) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(v) = v not in (none, "", [], (), [ ])
  let part = g("document_part", d: "main")
  let named = not meta.is_blind
  let authors = if named {meta.authors} else {()}
  let aff(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) {u.name_en} else {u.name}).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: .85em, bottom-edge: -.15em)
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(font: latin-sans, size: 12pt, weight: "bold")
  show heading: set block(above: 18pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(size: 11pt)
  show heading.where(level: 3): set text(size: 11pt, style: "italic")
  show heading.where(level: 4): set text(size: 10.5pt, style: "italic")
  show heading.where(level: 5): set text(size: 10.5pt, weight: "regular", style: "italic")
  set math.equation(numbering: "(1)")
  set figure(gap: 6pt)
  show figure.where(kind: image): set figure(supplement: [Fig.])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.caption: set text(size: 12pt)
  show figure.caption: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true)
  set table(stroke: (x: none, y: 1pt), inset: (x: 4pt, y: 7.8pt), align: left + top)
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  let prose(x) = {
    if part != "main" or not has(x) { x }
    else if x.func() == footnote {
      [ (#prose(x.body))]
    } else if x.func() in (figure, table) {x}
    else if x.func() in (emph, strong, underline, strike) {x.func()(prose(x.body))}
    else if x.func() == quote {
      let fields = x.fields()
      let body = fields.remove("body")
      quote(..fields, prose(body))
    }
    else if x.func() == list.item {list.item(prose(x.body))}
    else if x.func() == enum.item {
      let n = x.at("number", default: none)
      if n != none {enum.item(n, prose(x.body))} else {enum.item(prose(x.body))}
    }
    else if x.func() in (list, enum) {
      let fields = x.fields()
      let children = fields.remove("children")
      x.func()(..fields, ..children.map(prose))
    }
    else if x.has("children") {x.children.map(prose).join()}
    else {x}
  }
  let section(k, title, level: 1) = if has(s(k)) {
    let c = s(k)
    let children = c.fields().at("children", default: (c,))
    if not children.any(x => x.func() == heading and x.at("depth", default: 1) == 1) {
      heading(level: level, numbering: none, title)
    }
    prose(c)
  }
  let notice(title) = block(width: 100%, above: 6pt, below: 6pt,
    text(style: "italic", [#title is supplied separately.]))
  let front() = {
    if has(meta.title) {block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(font: latin-sans, size: 18pt, weight: "bold", meta.title))}
    if authors.len() > 0 {
      block(width: 100%, below: 5pt, authors.map(a => {
        let ids = aff(a).map(u => str(units.position(x => x == u) + 1)).join(",")
        [#a.name#if ids != "" {super(ids)}#if a in contacts {super("*")}]
      }).join(", "))
      for (i,u) in units.enumerate() {block(width: 100%, below: 3pt, text(size: 11pt, [#super(str(i + 1)) #u]))}
      for a in contacts {
        if has(a.at("email", default: "")) {block(below: 3pt, [*Correspondence:* #a.name; #a.email])}
      }
      if has(s("present-addresses")) {s("present-addresses");parbreak()}
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)}
      else {set par(leading:15.6pt,spacing:15.6pt);s("bib_manual")}
    }
  }
  let supplementary() = {
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    heading(numbering: none)[Supplementary Information]
    if has(meta.title) {block(width: 100%, below: 10pt, sticky: true, text(size: 14pt, weight: "bold", meta.title))}
    if authors.len() > 0 {block(width: 100%, below: 8pt, authors.map(a => a.name).join(", "))}
    set heading(numbering: none)
    show figure.where(kind: image): set figure(numbering: "S1", supplement: [Supplementary Fig.])
    show figure.where(kind: table): set figure(numbering: "S1", supplement: [Supplementary Table])
    set math.equation(numbering: "(S1)")
    s("appendix")
    if has(s("appendix")) and has(s("supplementary-information")) {parbreak()}
    s("supplementary-information")
  }
  let cover-fields = (("cover-highlight",[Research highlights]),("cover-author-approval",[Author approval]),("cover-originality",[Originality]),("cover-permissions",[Permissions]),("cover-conflicts",[Conflict of interests]))
  let has-cover=has(s("cover-letter")) or cover-fields.any(item=>has(s(item.first())))
  if part in ("preview", "main") {
    set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true)
    show selector(raw).or(figure).or(footnote.entry):set par.line(numbering:none)
    front()
    // Ordinary text footnotes become parenthetical text in the submission; the checking copy retains notes.
    {
      if has(s("abstract")) {
        heading(numbering: none)[Abstract]
        prose(s("abstract"))
      }
      if meta.keywords_list.len() > 0 {block(width: 100%, [*Keywords:* #meta.keywords_list.join("; ")])}
      prose(s("body"))
      section("methods", [Materials and methods])
      section("code-availability", [Code availability], level: 2)
      if has(s("data-availability")) {section("data-availability", [Data availability])}
      else {heading(numbering:none)[Data availability]}
      if part=="main" and (has(s("appendix")) or has(s("supplementary-information"))){block([Supplementary information accompanies the manuscript on the Microsystems & Nanoengineering website.])}
      refs()
      if named and (has(s("acknowledgements")) or has(s("funding"))) {
        heading(numbering: none)[Acknowledgments]
        prose(s("acknowledgements"))
        if has(s("acknowledgements")) and has(s("funding")) {parbreak()}
        prose(s("funding"))
      }
      if named {
        if has(s("author-contributions")) {section("author-contributions", [Author contributions])}
        else {heading(numbering:none)[Author contributions]}
      }
      if has(s("competing-interests")) {section("competing-interests", [Conflict of interests])}
      else {heading(numbering:none)[Conflict of interests]}
      section("figure-legends", [Figure legends])
      if has(s("tables")){s("tables")}
      if has(s("figures")){s("figures")}
    }
    if part == "main" {
      if named and has-cover {notice("Cover letter")}
    }
  }
  if part == "supplement" or (part == "preview" and (has(s("appendix")) or has(s("supplementary-information")))) {
    if part == "preview" {pagebreak(weak: true)}
    supplementary()
    if part == "supplement" {refs()}
  }
  if named and (part == "cover" or (part == "preview" and has-cover)) {
    if part == "preview" {pagebreak(weak: true)}
    heading(numbering: none)[Cover letter]
    if has(meta.title){block(width:100%,below:9pt,strong(meta.title))}
    s("cover-letter")
    for (key,label) in cover-fields{section(key,label)}
  }
}
