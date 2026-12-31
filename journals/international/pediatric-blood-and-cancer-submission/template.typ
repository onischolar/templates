#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("consent", "consent-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let complete = mode == "complete"
  let revised = mode == "revision"
  let main = mode in ("manuscript", "revision")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1")
  set text(font: ("Times New Roman",) + latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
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
  set par.line(numbering: n => text(size: 8pt, str(n)), numbering-scope: "document") if main and meta.at("line_numbers", default: true)
  set math.equation(numbering: "(1)")
  let field(label, value, level: 1) = if has(value) {
    heading(level: level, numbering: none, outlined: false, label)
    value
    parbreak()
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, outlined: false)[References]
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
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
    let running = meta.at("running_title", default: "")
    if named and has(running) { [*Running title:* #running]; parbreak() }
    for (k, label) in (("abstract_word_count", [Abstract word count]), ("figure_count", [Figures]), ("table_count", [Tables]), ("supplement_count", [Supporting files])) {
      let val = meta.at(k, default: "")
      if named and has(val) { [*#label:* #val]; parbreak() }
    }
    let words = meta.at("word_count", default: "")
    if named and has(words) { [*Word count:* #words]; parbreak() }
    let address = meta.at("correspondence_address", default: "")
    if named and has(address) { [#address]; parbreak() }
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective"), [Background]),
      (("abstract-methods",), [Procedure]),
      (("abstract-results",), [Results]),
      (("abstract-conclusion", "abstract-conclusions"), [Conclusions]),
    )
    if has(s("abstract")) or labs.any(((keys, label)) => keys.any(k => has(s(k)))) {
      heading(numbering: none, outlined: false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        for k in keys {
          if has(s(k)) { [*#label:* #s(k)]; parbreak() }
        }
      }
    }
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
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
    field([Results], s("results"))
    field([Discussion], s("discussion"))
    field([Conclusion], s("conclusions"))
  }
  let declarations() = {
    field([Conflict of Interest], s("conflict-of-interest"))
    field([Acknowledgements], s("acknowledgements"))
    field([Author contributions], s("author-contributions"))
    field([CRediT author statement], s("credit"))
    let pairs = (([Consent for publication], "consent-for-publication"), ([Funding], "funding"), ([Competing interests], "competing-interests"), ([Data availability], "data-availability"))
    if pairs.any(((label, k)) => has(s(k))) { heading(numbering: none, outlined: false)[Statements and declarations] }
    for (label, k) in pairs { field(label, s(k), level: 2) }
  }
  let art-item(f)=context {
    let p=oni-parts(f)
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let item=(kind:f.kind,num:n,supplement:f.supplement,body:if p==none {f.body}else{p.body},title:if p!=none {p.title}else if f.caption!=none {f.caption.body},translated:if p!=none {p.translated},note:if p!=none {p.note},footnotes:if p!=none {p.footnotes})
    pdf.artifact([#metadata(item)<artwork-proof>])
  }
  let art-label(f)=context {
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    block(width:100%,above:6pt,below:6pt,[#f.supplement #n is supplied separately.])
  }
  let collect-art(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>{
      art-item(f)
      if not source-only {art-label(f)}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<artwork-proof>#if not source-only{block(width:100%,[The following table is supplied separately.])}])
    if source-only{
      show figure.where(kind:"algorithm").or(figure.where(kind:"theorem"),figure.where(kind:"lemma"),figure.where(kind:"proposition"),figure.where(kind:"corollary"),figure.where(kind:"definition"),figure.where(kind:"example"),figure.where(kind:"remark"),figure.where(kind:"proof")):none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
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
  let combined-art(doc)={
    show figure.where(kind:image):f=>{
      art-item(f)
      {show figure.caption:c=>context [#c.supplement #c.counter.display(c.numbering)];f}
    }
    doc
  }
  let art-source()={
    abstract-block()
    field([Abbreviations], s("abbreviations"))
    print-body()
    s("tables")
    s("figures")
  }
  let extra = ("appendix", "supplementary").any(k => has(s(k)))
  let supporting() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    for k in ("appendix", "supplementary") {
      if has(s(k)) { s(k); parbreak() }
    }
    field([Supplementary references], s("supplementary-references"))
  }
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { text(weight: "bold", meta.title); parbreak() }
    supporting()
    refs()
  } else if mode in ("artwork", "tables", "figures") {
    if has(meta.title) {strong(meta.title);parbreak()}
    set footnote.entry(separator:none)
    show footnote.entry:e=>context if not query(<proof-hidden-note>).any(m=>m.value==e.note.location()) {e}
    replay-art(kind:if mode=="tables"{table}else if mode=="figures"{image}else{auto},separate:true)
    collect-art(art-source(),source-only:true)
    if mode!="tables" and has(s("figure-legends")) {field([Figure legends],s("figure-legends"))}
  } else if mode == "title-page" {
    title-page()
    if named { declarations() }
  } else {
    title-page()
    if has(meta.title) { pagebreak(weak: true) }
    if revised {collect-art(abstract-block())} else if complete {abstract-block()} else {combined-art(abstract-block())}
    if has(s("highlights")) {
      if complete { field([Highlights], s("highlights")) }
      else { block(above: 8pt)[Highlights are a separate, invitation-only article type, not a research-article section. The complete review copy retains the supplied highlights.] }
    }
    field([Abbreviations], s("abbreviations"))
    if revised {collect-art({print-body();s("tables");s("figures")})}
    else if complete {print-body()}
    else {combined-art(print-body())}
    field([AI disclosure], s("ai-disclosure"))
    if named { declarations() }
    refs()
    if complete {
      for k in ("tables", "figures", "figure-legends") {
        if has(s(k)) { s(k); parbreak() }
      }
      if extra or has(s("supplementary-references")) {
        heading(numbering: none, outlined: false)[Supplementary material]
        supporting()
      }
    } else {
      if not revised {combined-art({s("tables");s("figures")})}
      context if query(<artwork-proof>).any(v=>v.value.kind==image) or has(s("figure-legends")) {
        heading(numbering:none,outlined:false)[Figure legends]
        replay-art(kind:image,legends:true)
        if has(s("figure-legends")){s("figure-legends");parbreak()}
      }
      if extra or has(s("supplementary-references")) { block(above: 8pt)[Additional material is submitted separately.] }
    }
  }
}
