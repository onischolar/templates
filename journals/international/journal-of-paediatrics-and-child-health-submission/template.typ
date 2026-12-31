#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("consent", "consent-blind"), ("ethics", "ethics-blind")) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(if meta.is_blind and k=="ai-disclosure" {"ai-disclosure-blind"} else {k}, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let complete = mode == "complete"
  let revised = mode == "revision"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1")
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 8.7pt, spacing: 8.7pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold", style: "italic")
  show heading.where(level: 3).or(heading.where(level: 4), heading.where(level: 5)): set text(size: 12pt, weight: "regular", style: "italic")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 11pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 15.6pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, spacing: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  show footnote.entry:e=>context if not query(<converted-note>).any(m=>m.value==e.note.location()){e}
  let field(label, value, level: 1) = if has(value) {
    heading(level: level, numbering: none, outlined: false, label)
    value
    parbreak()
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, outlined: false)[References]
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 8.7pt, entry-spacing: 8.7pt) }
    else { s("bib_manual") }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    if authors.len() > 0 {
      authors.map(a => {
        let marks = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
      parbreak()
    }
    if orgs.len() > 0 {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1)) #u]).join(linebreak())
      parbreak()
    }
    for a in authors.filter(a => a.at("corresponding", default: false)) {
      [*Correspondence:* #a.name#if has(a.at("email", default: "")) { [, #a.email] }]
      parbreak()
    }
    for (key, label) in (("running_title", [Running title]), ("word_count", [Word count])) {
      let value = meta.at(key, default: "")
      if named and has(value) { [*#label:* #value]; parbreak() }
    }
    let address = meta.at("correspondence_address", default: "")
    if named and has(address) { [#address]; parbreak() }
  }
  let keywords() = if meta.keywords_list.len() > 0 {
    [*Keywords:* #meta.keywords_list.join("; ")]
    parbreak()
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective"), [Aim]),
      (("abstract-methods",), [Methods]),
      (("abstract-results",), [Results]),
      (("abstract-conclusion", "abstract-conclusions"), [Conclusions]),
    )
    if has(s("abstract")) or labs.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        for k in keys.filter(k => has(s(k))) [*#label:* #s(k)#parbreak()]
      }
    }
    keywords()
  }
  let method-notes(level: 2) = for (label, key) in (([Ethical approval], "ethics"), ([Consent], "consent")) {
    field(label, s(key), level: level)
  }
  let print-body() = {
    let body = s("body")
    let titles = ([Methods], [METHODS], [Materials and Methods], [Materials and methods], [Material and Methods], [Patients and Methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(body) and body.at("children", default: (body,)).any(is-method)
    field([Introduction], s("introduction"))
    field([Methods], s("methods"))
    if has(s("methods")) { method-notes() }
    if has(body) {
      if in-body and not has(s("methods")) {
        let children = body.at("children", default: (body,))
        let start = children.position(is-method)
        let level = children.at(start).depth
        let end = children.enumerate().position(((i,el)) => i > start and el.func() == heading and el.depth <= level)
        let end = if end == none { children.len() } else { end }
        for el in children.slice(0,end) { el }
        method-notes(level: level + 1)
        for el in children.slice(end) { el }
      } else { body }
      parbreak()
    }
    if not has(s("methods")) and not in-body { method-notes(level: 1) }
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Conclusion], s("conclusions"))
  }
  let acknowledgements() = if has(s("acknowledgements")) or has(s("funding")) {
    heading(numbering: none, outlined: false)[Acknowledgements]
    if has(s("acknowledgements")) { s("acknowledgements"); parbreak() }
    if has(s("funding")) { [*Funding:* #s("funding")]; parbreak() }
  }
  let declarations() = {
    field([Author contributions], s("author-contributions"))
    field([CRediT author statement], s("credit"))
    let pairs = (([Consent for publication], "consent-for-publication"), ([Declaration of conflicting interest], "conflict-of-interest"), ([Competing interests], "competing-interests"), ([Data availability], "data-availability"))
    if pairs.any(((label, k)) => has(s(k))) { heading(numbering: none, outlined: false)[Statements and declarations] }
    for (label, k) in pairs { field(label, s(k), level: 2) }
  }
  let art-item(f,notice:false)=context {
    let p=oni-parts(f)
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note},footnotes:if p!=none {p.footnotes})
    pdf.artifact([#metadata(item)<artwork-proof>])
    if notice {
      block(width:100%,above:6pt,below:6pt,[#f.supplement #n #if f.kind==table{[is placed after the references.]}else{[is supplied separately.]}])
    }
  }
  let collect-art(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>art-item(f,notice:not source-only)
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<artwork-proof>#if not source-only{block(width:100%,[The following table is placed after the references.])}])
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      pdf.artifact(doc)
    }else{
      show footnote:f=>context {
        pdf.artifact([#metadata(f.location())<converted-note>])
        [(#f.body)]
      }
      doc
    }
  }
  let replay-art(kind:auto,legends:false,separate:false)=context{
    let items=query(<artwork-proof>).map(m=>m.value).filter(x=>kind==auto or x.kind==kind)
    for (i,x) in items.enumerate(){
      if separate and i>0 {pagebreak(weak:true)}
      let cap=if has(x.num) or has(x.title) {block(width:100%,sticky:x.kind==table,above:6pt,below:5pt)[#if has(x.supplement){x.supplement;[ ]}#if has(x.num){x.num;[. ]}#x.title]}
      if legends {cap}
      else if x.kind==table {cap;x.body}
      else {align(center,x.body);cap}
      if has(x.translated){x.translated}
      if has(x.note){x.note}
      if has(x.footnotes){x.footnotes}
    }
  }
  let print-slots(keys) = for k in keys {
    if has(s(k)) { s(k); parbreak() }
  }
  let extra = ("appendix", "supplementary").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { text(weight: "bold", meta.title); parbreak() }
    print-slots(("appendix", "supplementary"))
    field([Supplementary references], s("supplementary-references"))
    refs()
  } else if mode in ("artwork", "tables", "figures") {
    if has(meta.title) {strong(meta.title);parbreak()}
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    replay-art(kind:if mode=="tables"{table}else if mode=="figures"{image}else{auto},separate:true)
    collect-art({
      abstract-block()
      s("what-is-already-known");s("what-this-paper-adds");s("highlights")
      print-body()
      s("tables")
      s("figures")
    },source-only:true)
    if mode!="tables" and has(s("figure-legends")) {field([Figure legends],s("figure-legends"))}
  } else if mode == "title-page" {
    title-page()
    [Original Article]
    parbreak()
    keywords()
    if named {
      field([Ethical approval], s("ethics"))
      field([Consent], s("consent"))
      acknowledgements()
      declarations()
    }
  } else {
    title-page()
    if named {
      acknowledgements()
      declarations()
      if ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusion", "abstract-conclusions", "body", "introduction", "methods", "results", "discussion").any(k => has(s(k))) { pagebreak(weak: true) }
    }
    if revised {collect-art(abstract-block())} else {abstract-block()}
    if ("what-is-already-known", "what-this-paper-adds", "highlights").any(k => has(s(k))) {
      heading(numbering: none, outlined: false)[Brief Points]
      field([What is already known on this topic], s("what-is-already-known"), level: 2)
      field([What this paper adds], s("what-this-paper-adds"), level: 2)
      if has(s("highlights")) { s("highlights"); parbreak() }
    }
    if revised {
      collect-art({
        print-body()
        s("tables")
        s("figures")
      })
    }else{print-body()}
    field([AI disclosure], s("ai-disclosure"))
    field([Data availability], if not named { s("data-availability") })
    refs()
    if complete {
      print-slots(("tables", "figures", "figure-legends"))
      if extra or has(s("supplementary-references")) {
        heading(numbering: none, outlined: false)[Supplementary material]
        print-slots(("appendix", "supplementary", "supplementary-references"))
      }
    } else {
      if revised {
        context if query(<artwork-proof>).any(v=>v.value.kind==table){
          pagebreak(weak:true)
          replay-art(kind:table,separate:true)
        }
        context if query(<artwork-proof>).any(v=>v.value.kind==image) or has(s("figure-legends")) {
          heading(numbering:none,outlined:false)[Figure legends]
          replay-art(kind:image,legends:true)
          if has(s("figure-legends")){s("figure-legends");parbreak()}
        }
      }else{
        print-slots(("tables", "figures"))
        if has(s("figure-legends")){field([Figure legends],s("figure-legends"))}
      }
      if extra or has(s("supplementary-references")) { block(above: 8pt)[Additional material is submitted separately.] }
    }
  }
}
