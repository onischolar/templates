#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("consent", meta.at("anonymous_consent", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
  show: oni-academic-defaults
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
  set page(paper: "a4", margin: 2.5cm, numbering: "1", number-align: bottom + center)
  set page(width: 18cm, height: 11cm, margin: 0pt, numbering: none) if mode == "graphic"
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge: 0.85em, bottom-edge: -0.15em)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 16pt, below: 8pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3).or(heading.where(level: 4)): set text(style: "italic", weight: "regular")
  show figure: set block(above: 10pt, below: 10pt)
  set figure(gap: 6pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, first-line-indent: 0pt, leading: 5pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  show: oni-figures.with(layout:p=>{
    if p.above {p.captions;v(4pt);p.body} else {p.body;v(4pt);p.captions}
    if p.kind==image {alt-line(meaningful-alt(p.body,p.title))}
    if p.note!=none {block(above:4pt,p.note)}
    p.footnotes
  })
  let record-legend(f, graphical:false)=context {
    let p=oni-parts(f)
    if p==none { return f }
    pdf.artifact([#metadata((captions:if graphical {[Graphical abstract: #p.title]}else{p.captions},alt:meaningful-alt(p.body,p.title),note:p.note,footnotes:p.footnotes))<deferred-legend>])
    block(width:100%,above:6pt,if graphical {[The graphical abstract image is available in the Graphical abstract export; its legend and Alt text are in Legends.]}else{[Original image is supplied separately. Find its caption in Legends; choose Separate artwork for figures or Complete review copy to view all images.]})
  }
  let legends()=context {
    let items=query(<deferred-legend>).map(m=>m.value)
    if items.len()>0 or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading(numbering:none,outlined:false)[Legends]
      for item in items {
        block(width:100%,above:8pt,item.captions)
        alt-line(item.alt)
        if item.note!=none {item.note;parbreak()}
        item.footnotes
      }
      if has(s("figure-legends")) {s("figure-legends");parbreak()}
    }
  }
  let field(label, value, level: 1) = if has(value) {
    heading(level: level, numbering: none, outlined: false, label)
    value
    parbreak()
  }
  let pair(label, value) = if has(value) { [*#label:* #value]; parbreak() }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering: none, outlined: false)[References]
    if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
    else { s("bib_manual") }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, below: 10pt, sticky: true, text(size: 16pt, weight: "bold", meta.title)) }
    if authors.len() > 0 {
      authors.enumerate().map(((i, a)) => {
        let degree = meta.at("author_degrees",default:"").split(";").at(i,default:"")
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
      for (label,k) in (([Address],"correspondence_address"),([Telephone],"correspondence_phone"),([Running title],"running_title"),([Word count],"word_count"),([Abstract word count],"abstract_word_count"),([Figures and tables],"figure_table_count"),([Reference count],"reference_count")) {
        pair(label,meta.at(k,default:""))
      }
      for args in (([Previous presentation], s("previous-presentation")), ([Disclaimers], s("disclaimers")), ([ORCID],authors.filter(a=>has(a.at("orcid",default:""))).map(a=>[#a.name: #a.orcid]).join([; ]))) { pair(..args) }
    }
  }
  let abstract-block() = {
    let labs = (
      (("abstract-background", "abstract-objective",), [Aims]),
      (("abstract-methods", "abstract-results",), [Methods and results]),
      (("abstract-conclusion", "abstract-conclusions",), [Conclusion]),
    )
    if has(s("abstract")) or labs.any(((keys,label))=>keys.any(k=>has(s(k)))) {
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (keys, label) in labs {
        let values = keys.filter(k => has(s(k))).map(s)
        if values.len() > 0 { [*#label:* #values.join([ ])]; parbreak() }
      }
    }
    if meta.keywords_list.len() > 0 { pair([Keywords], meta.keywords_list.join("; ")) }
  }
  let method-notes(level: 2) = {
    field([Ethical approval], s("ethics"), level: level)
    field([Consent], s("consent"), level: level)
  }
  let print-body() = {
    show figure.where(kind:image):f=>if main {record-legend(f)} else {f}
    let contents = s("body")
    let titles = ([Methods], [METHODS], [Method], [Materials and Methods], [Materials and methods], [Patients and Methods], [Subjects and Methods])
    let is-method(el) = el.func() == heading and el.at("body", default: none) in titles
    let in-body = has(contents) and contents.at("children", default: (contents,)).any(is-method)
    field([Introduction], s("introduction"))
    field([Methods], s("methods"))
    if has(s("methods")) { method-notes() }
    if has(contents) {
      let items=contents.at("children",default:(contents,))
      if in-body and not has(s("methods")) {
        let first=items.position(is-method)
        let level=items.at(first).depth
        let next=range(first+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth<=level)
        let end=if next==none {items.len()} else {next}
        items.slice(0,end).join()
        method-notes(level:level+1)
        items.slice(end).join()
      } else {contents}
      parbreak()
    }
    if not has(s("methods")) and not in-body {method-notes(level:1)}
    for args in (([Results], s("results")), ([Discussion], s("discussion")), ([Conclusion], s("conclusions"))) { field(..args) }
  }
  let appendix() = context {
    show figure.where(kind:image):f=>if main {record-legend(f)} else {f}
    let material=s("appendix")
    if not has(material) { return }
    let saved=(counter(heading),counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)).map(c=>(c,c.get()))
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    let items=material.at("children",default:(material,))
    let index=0
    if not items.any(it=>it.func()==heading and it.depth==1) { heading[Additional details] }
    for item in items {
      if item.func()==heading and item.depth==1 {
        index+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
        item
      } else {
        let arm=calc.max(index,1)
        set figure(numbering:n=>numbering("A.1",arm,n))
        set math.equation(numbering:n=>[(#numbering("A.1",arm,n))])
        item
      }
    }
    for (ctr,number) in saved {ctr.update(number)}
  }
  let supplement-content() = {
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)) {c.update(0)}
    show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  let supplement-present = ("supplementary", "supplementary-references" ).any(k => has(s(k)))
  let separate-art(kind:none) = {
    let capture(f)=context {
      let p=oni-parts(f)
      let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
      pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<separate-artwork-item>])
    }
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<separate-artwork-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):capture
      show table:t=>pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<separate-artwork-item>])
      for value in ("introduction","methods","body","results","discussion","limitations","conclusions","tables","figures").map(s).filter(has) {value}
    }
    context for (index,item) in query(<separate-artwork-item>).map(m=>m.value).filter(v=>kind==none or v.kind==kind).enumerate() {
        if index>0 {pagebreak(weak:true)}
        let caption=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
        if item.kind==table {caption}
        if item.kind==table {item.body} else {align(center,item.body)}
        if item.kind!=table {caption;alt-line(meaningful-alt(item.body,item.title))}
        if item.translated!=none {block(item.translated)}
        if item.note!=none {block(item.note)}
        item.footnotes
    }
    if kind!=table and s("figure-legends") not in (none,"",[],[ ],()) {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if mode not in ("artwork","figures-file","tables-file","legend-file","figures","tables") or not query(<separate-artwork-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "supplement" {
    heading(numbering: none, outlined: false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    title-page()
    separate-art()
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else if mode == "graphic" {
    show figure.where(kind:image):f=>f.body
    if has(s("graphical-abstract")){s("graphical-abstract")}else{s("graphical-abstract-text")}
  } else {
    title-page()
    let has-abstract = ("abstract", "abstract-background", "abstract-objective", "abstract-methods", "abstract-results", "abstract-conclusion", "abstract-conclusions").any(k => has(s(k))) or meta.keywords_list.len() > 0
    if has(meta.title) and has-abstract { pagebreak(weak: true) }
    abstract-block()
    if has-abstract and ("body", "introduction", "methods", "results", "discussion", "conclusions", "bibliography", "bib_manual", "acknowledgements", "appendix", "tables", "figures", "figure-legends", "data-availability").any(k => has(s(k))) { pagebreak(weak: true) }
    print-body()
    if supplement-present and main { field([Supplementary Data], [Additional files are exported through Export mode → Supplementary material.]) }
    for (label,k) in (([Funding],"funding"),([Conflict of interest],"conflict-of-interest"),([Competing interests],"competing-interests"),([Data availability],"data-availability"),([Author contributions],"author-contributions"),([CRediT],"credit")) {
      if named or k=="data-availability" {field(label,s(k))}
    }
    field([AI disclosure], s("ai-disclosure"))
    if named { field([Acknowledgements], s("acknowledgements")) }
    refs()
    if has(s("figures")) {
      show figure.where(kind:image):f=>if main {record-legend(f)} else {f}
      s("figures")
      parbreak()
    }
    appendix()
    if has(s("tables")) {
      pagebreak(weak: true)
      s("tables")
      parbreak()
    }
    if not complete and has(s("graphical-abstract")) {
      show figure.where(kind:image):f=>record-legend(f,graphical:true)
      s("graphical-abstract")
    }
    legends()
    if complete {
      field([Graphical abstract], s("graphical-abstract"))
      field([Graphical abstract text], s("graphical-abstract-text"))
    } else {field([Graphical abstract text],s("graphical-abstract-text"))}
    if named and has(s("cover-letter")) {block(above:8pt)[Select Export mode → Cover letter to export the separate submission letter.]}
    if supplement-present {
      if complete { heading(numbering: none, outlined: false)[Supplementary material]; supplement-content() }
      else { block(above: 8pt)[Additional material is supplied separately. Select Export mode → Supplementary material.] }
    }
  }
}
