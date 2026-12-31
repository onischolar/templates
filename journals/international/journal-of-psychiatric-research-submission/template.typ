#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let complete = mode == "complete"
  let title-file = mode == "title-page"
  let main = mode == "manuscript"
  let named = not meta.is_blind and (complete or title-file or (main and true))
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1")
  set text(font: latin-serif, lang: "en", size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set heading(numbering: "1.1.")
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold", style: "italic")
  show heading.where(level: 3): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular", style: "italic")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 11pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 5pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let field(label, value, level: 1, numbered: false) = {
    if has(value) {
      heading(level: level, numbering: if numbered {"1.1."} else {none}, outlined: false, label)
      value
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 5pt, entry-spacing: 5pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    if authors.len() > 0 {
      authors.map(a => {
        let marks = units(a).map(u => numbering("a", orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
      parbreak()
    }
    if orgs.len() > 0 {
      orgs.enumerate().map(((i, u)) => [#super(numbering("a", i + 1)) #u]).join(linebreak())
      parbreak()
    }
    for a in authors.filter(a => a.at("corresponding", default: false)) {
      [*Correspondence:* #a.name#if has(a.at("email", default: "")) { [, #a.email] }]
      parbreak()
    }
    let running = meta.at("running_title", default: "")
    if named and has(running) { [*Running title:* #running]; parbreak() }
    let words = meta.at("word_count", default: "")
    if named and has(words) { [*Word count:* #words]; parbreak() }
    let address = meta.at("correspondence_address", default: "")
    if named and has(address) { [#address]; parbreak() }
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective"), [Background]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusion", "abstract-conclusions"), [Conclusions]),
    )
    if has(s("abstract")) or labs.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        for k in keys {
          if has(s(k)) { s(k); parbreak() }
        }
      }
    }
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let method-notes(level: 2) = {
    field([Ethical approval], s("ethics"), level: level, numbered:level>1)
    field([Consent], s("consent"), level: level, numbered:level>1)
  }
  let print-body() = {
    let body = s("body")
    let titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    counter(heading).update(0)
    field([Introduction], s("introduction"), numbered:true)
    field([Methods], s("methods"), numbered:true)
    if has(s("methods")) { method-notes() }
    if has(body) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in body.at("children", default: (body,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    field([Results], s("results"), numbered:true)
    field([Discussion], s("discussion"), numbered:true)
    field([Conclusion], s("conclusions"), numbered:true)
  }
  let declarations() = {
    field([Author contributions], s("author-contributions"))
    field([CRediT author statement], s("credit"))
    let pairs = (([Consent for publication], "consent-for-publication"), ([Funding], "funding"), ([Declaration of conflicting interest], "conflict-of-interest"), ([Competing interests], "competing-interests"), ([Data availability], "data-availability"))
    if pairs.any(((label, k)) => has(s(k))) { heading(numbering: none, outlined: false)[Statements and declarations] }
    for (label, k) in pairs { field(label, s(k), level: 2) }
  }
  let extra = has(s("supplementary"))
  let print-appendix() = context {
    let saved-images = counter(figure.where(kind: image)).get().first()
    let saved-tables = counter(figure.where(kind: table)).get().first()
    let saved-equations = counter(math.equation).get().first()
    let doc = s("appendix")
    if not has(doc) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [Appendix])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + "." + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")")
      run.join()
    } }
    let items = doc.at("children", default: (doc,))
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[Additional details]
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
    counter(figure.where(kind: image)).update(saved-images)
    counter(figure.where(kind: table)).update(saved-tables)
    counter(math.equation).update(saved-equations)
  }
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { text(weight: "bold", meta.title); parbreak() }
    for k in ("supplementary",) {
      if has(s(k)) { s(k); parbreak() }
    }
    field([Supplementary references], s("supplementary-references"))
    refs()
  } else if mode == "highlights" {
    field([Highlights], s("highlights"))
  } else if mode == "artwork" {
    if has(meta.title) {strong(meta.title);parbreak()}
    set footnote.entry(separator:none)
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak): none
      show footnote: f=>context {pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
        let p=oni-parts(f)
        let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note})
        pdf.artifact([#metadata(item)<artwork-proof>])
      }
      show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none))<artwork-proof>])
      pdf.artifact({
        print-body()
      print-appendix()
        s("tables")
        s("figures")
      })
    }
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    context for (i,x) in query(<artwork-proof>).map(m=>m.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      let caption=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,below:5pt)[#if has(x.supplement) {x.supplement;[ ]}#if has(x.num) {x.num;[. ]}#x.title]}
      if x.kind==table {caption;x.body}else{align(center,x.body);caption}
      if has(x.translated) {x.translated}
      if has(x.note) {x.note}
    }
    if has(s("figure-legends")) {parbreak();s("figure-legends")}
  } else if title-file {
    title-page()
    if named { declarations() }
  } else {
    title-page()
    abstract-block()
    if complete { field([Highlights], s("highlights")) }
    else if has(s("highlights")) { block(above: 8pt)[Highlights are supplied separately.] }
    print-body()
    field([AI disclosure], s("ai-disclosure"))
    if named { declarations() }
    print-appendix()
    if named { field([Acknowledgements], s("acknowledgements")) }
    refs()
    if complete {
      for k in ("tables", "figures", "figure-legends") {
        if has(s(k)) { s(k); parbreak() }
      }
      if extra or has(s("supplementary-references")) {
        heading(numbering: none, outlined: false)[Supplementary material]
        for k in ("supplementary", "supplementary-references") {
          if has(s(k)) { s(k); parbreak() }
        }
      }
    } else {
      if has(s("tables")) { s("tables"); parbreak() }
      if has(s("figure-legends")) { field([Figure legends], s("figure-legends")) }
      if has(s("figures")) { block(above: 8pt)[Figures are submitted separately.] }
      if extra or has(s("supplementary-references")) { block(above: 8pt)[Additional material is submitted separately.] }
    }
  }
}
