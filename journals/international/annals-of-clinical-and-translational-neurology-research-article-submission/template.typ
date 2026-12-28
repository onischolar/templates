#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork", "graphic-image", "graphic", "category")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, lang: "en", size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 14.4pt, spacing: 14.4pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show figure: set block(above: 10pt, below: 10pt)
  set figure(gap: 6pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 12pt, top-edge: 1em, bottom-edge: 0pt)
  show figure.caption: set par(leading: 15.6pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set text(top-edge: 1em, bottom-edge: 0pt)
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 15.6pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let field(label, value, level: 1) = {
    if has(value) {
      heading(level: level, numbering: none, outlined: false, label)
      value
      parbreak()
    }
  }
  let pair(label, value) = {
    if has(value) { [*#label:* #value]; parbreak() }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none, outlined: false)[References]
      set text(top-edge: 1em, bottom-edge: 0pt)
      set par(leading: 15.6pt, spacing: 15.6pt)
      if has(s("bibliography")) {
        render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
      } else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, below: 10pt, sticky: true, text(size: 16pt, weight: "bold", meta.title)) }
    let degree-list = meta.at("author_degrees", default: "").split(";")
    if authors.len() > 0 {
      authors.enumerate().map(((i, a)) => {
        let degree = degree-list.at(i, default: "")
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1) ).join(",")
        [#a.name#if has(degree) { [, #degree] }#if has(tags) { super(tags) }]
      }).join([, ])
      parbreak()
    }
    if orgs.len() > 0 {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1) ) #u]).join(linebreak())
      parbreak()
    }
    if named {
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Correspondence:* #a.name#if has(a.at("email", default: "")) { [, #a.email] }]
        parbreak()
      }
      pair([Address], meta.at("correspondence_address", default: ""))
      pair([Telephone], meta.at("correspondence_phone", default: ""))
      pair([Running title], meta.at("running_title", default: ""))
      pair([Word count], meta.at("word_count", default: ""))
      pair([Abstract word count], meta.at("abstract_word_count", default: ""))
      pair([Figures and tables], meta.at("figure_table_count", default: ""))
      pair([Reference count], meta.at("reference_count", default: ""))
      pair([Previous presentation], s("previous-presentation"))
      pair([Disclaimers], s("disclaimers"))
      pair([Title characters], meta.at("title_character_count", default: ""))
      pair([Running title characters], meta.at("running_character_count", default: ""))
      pair([Color figures], meta.at("color_figure_count", default: ""))
      if authors.any(a => has(a.at("orcid", default: ""))) {
        pair([ORCID], authors.filter(a => has(a.at("orcid", default: ""))).map(a => [#a.name: #a.orcid]).join([; ]))
      }
    }
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective",), [Objective]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusion", "abstract-conclusions",), [Interpretation]),
    )
    if has(s("abstract")) or labs.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        let values = keys.filter(k => has(s(k))).map(s)
        if values.len() > 0 { [*#label:* #values.join([ ])]; parbreak() }
      }
    }
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    for (k,label) in (("ethics",[Ethical approval]),("consent",[Consent])) {field(label,s(k),level:level)}
  }
  let print-body() = {
    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Patients and Methods], [Subjects and Methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    for (k,label) in (("introduction",[Introduction]),("methods",[Methods])) {field(label,s(k))}
    if has(s("methods")) { method-notes() }
    if has(contents) {
      if in-body and not has(s("methods")) {
        let level = none
        let inserted = false
        for el in contents.at("children", default: (contents,)) {
          if level != none and el.func() == heading and el.depth <= level and not inserted {
            method-notes(level: level + 1)
            inserted = true
          }
          el
          if is-method(el) and level == none { level = el.depth }
        }
        if level != none and not inserted { method-notes(level: level + 1) }
      } else { contents }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    for (k,label) in (("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion])) {field(label,s(k))}
  }
  let appendix() = context {
    let material = s("appendix")
    if not has(material) { return }
    let saved = (counter(heading), counter(figure.where(kind: image)), counter(figure.where(kind: table)), counter(math.equation)).map(c => (c, c.get()))
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "Appendix " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [Appendix])
    let items = material.at("children", default: (material,))
    let run = ()
    let reset() = {
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    let section(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + "." + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")")
      run.join()
    } }
    if not items.any(it => it.func() == heading and it.depth == 1) { heading[Additional details]; reset() }
    for it in items {
      if it.func() == heading and it.depth == 1 { section(run); run = (); reset(); it }
      else { run.push(it) }
    }
    section(run)
    for (ctr, number) in saved { ctr.update(number) }
  }
  let supplement-content() = {
    for target in (figure.where(kind:image),figure.where(kind:table),math.equation) {counter(target).update(0)}
    show figure.where(kind: image): set figure(numbering: "1", supplement: [Supplementary Figure])
    show figure.where(kind: table): set figure(numbering: "1", supplement: [Supplementary Table])
    set math.equation(numbering: "(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("supplementary", "supplementary-references" ).any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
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
      appendix()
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
    if has(s("figure-legends")) {set text(top-edge:1em,bottom-edge:0pt);set par(leading:15.6pt,spacing:15.6pt);parbreak();s("figure-legends")}
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    title-page()
    if has(meta.title) and (has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-objective")) or has(s("abstract-methods"))) { pagebreak(weak: true) }
    abstract-block()
    print-body()
    appendix()
    if named {
      for (k,label) in (("acknowledgements",[Acknowledgements]),("funding",[Funding]),("conflict-of-interest",[Conflict of interest]),("competing-interests",[Competing interests])) {field(label,s(k))}
    }
    field([Data availability], s("data-availability"))
    if named {
      for (k,label) in (("author-contributions",[Author contributions]),("credit",[CRediT])) {field(label,s(k))}
    }
    field([AI disclosure], s("ai-disclosure"))
    refs()
    if has(s("figure-legends")) {
      set text(top-edge: 1em, bottom-edge: 0pt)
      set par(leading: 15.6pt, spacing: 15.6pt)
      field([Figure legends], s("figure-legends"))
    }
    if has(s("tables")) {
      pagebreak(weak: true)
      s("tables")
      parbreak()
    }
    if has(s("figures")) {
      if complete { s("figures"); parbreak() }
      else { block(above: 8pt)[Figure files are supplied separately. Select Export mode → Separate artwork.] }
    }
    if named and has(s("cover-letter")) {
      block(above: 8pt)[Select Export mode → Cover letter to export the separate submission letter.]
    }
    if supplement-present {
      if complete { heading(numbering: none, outlined: false)[Supplementary material]; supplement-content() }
      else { block(above: 8pt)[Additional material is supplied separately. Select Export mode → Supplementary material.] }
    }
  }
}
