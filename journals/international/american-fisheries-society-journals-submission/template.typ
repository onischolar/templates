#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ethics", "ethics-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if meta.at("document_mode",default:"review-copy")=="anonymous-main" and p.kind==image {
      p.captions
      alt-line(meaningful-alt(p.body,p.title))
      if p.note!=none {block(p.note)}
      p.footnotes
    } else {alt-layout(p)}
  })
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode in ("review-copy", "title-page", "anonymous-main",)
  let authors = if named {meta.authors} else {()}
  let affname(u) = if u.at("name_en", default: "") != "" {u.name_en} else {u.at("name", default: "")}
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k, title) = {
    if has(k) {
      let content = slot(k)
      let children = content.fields().at("children", default: (content,))
      if not children.any(x => x.func() == heading and x.fields().at("depth", default: 0) == 1) {
        heading(numbering: none, title)
      }
      content
      parbreak()
    }
  }
  let field(k, label) = {
    let value = get(k)
    if filled(value) {
      [#strong(label) #value]
      parbreak()
    }
  }
  set document(title: if filled(meta.title) {meta.title} else {"Untitled manuscript"}, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 18.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 6pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18.6pt, below: 18.6pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  show footnote.entry:f=>context {if not query(<visible-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let source-art(content)={

    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context {
      let p=oni-parts(f)
      if p!=none {pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,captions:p.captions,note:p.note,translated:p.translated,footnotes:p.footnotes))<visible-art>])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,captions:[],note:none,translated:none,footnotes:[]))<visible-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<visible-hidden-note>])}
    pdf.artifact(content)
  }
  let images-file()={
    set footnote.entry(separator:none)
    source-art(("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","native-language-abstract","introduction","methods","results","body","discussion","conclusion","tables","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context {for (i,x) in query(<visible-art>).filter(m=>m.value.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,x.value.body)}}
  }
  if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering: none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    images-file()
  } else if mode == "tables-file" {
    set footnote.entry(separator:none)
    source-art(("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","native-language-abstract","introduction","methods","results","body","discussion","conclusion","tables","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context {
      for (i,x) in query(<visible-art>).map(m=>m.value).filter(x=>x.kind==table).enumerate(){
        if i>0{pagebreak(weak:true)}
        if x.captions!=[] {block(width:100%,sticky:true,x.captions)}
        x.body
        if x.note!=none{block(x.note)}
        x.footnotes
      }
    }
  } else if mode == "legends-file" {
    set footnote.entry(separator:none)
    source-art(("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusion","native-language-abstract","introduction","methods","results","body","discussion","conclusion","tables","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context {
      for x in query(<visible-art>).map(m=>m.value).filter(m=>m.kind==image) {
        x.captions
        alt-line(meaningful-alt(x.body,x.title))
        if x.note!=none {block(x.note)}
      }
    }
    part("figure-legends", "Figure legends")
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 12pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #u]
        parbreak()
      }
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = authors.filter(a => filled(a.at("email", default: "")))
        contacts = if eligible.len() > 0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
    }
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("journal_name", "Journal:")
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      if named {part("author-contributions", "Author contributions")}
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") or has("abstract-objective") or has("abstract-methods") or has("abstract-results") or has("abstract-conclusion") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
        if has("abstract-objective") {[#strong("Objective:") #slot("abstract-objective")];parbreak()}
        if has("abstract-methods") {[#strong("Methods:") #slot("abstract-methods")];parbreak()}
        if has("abstract-results") {[#strong("Results:") #slot("abstract-results")];parbreak()}
        if has("abstract-conclusion") {[#strong("Conclusion:") #slot("abstract-conclusion")];parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("native-language-abstract", "Native-language abstract")
      part("lay-summary", "Lay summary")
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      if named {part("author-contributions", "Author contributions")}
      if named {part("competing-interests", "Conflict of interest")}
      part("ethics", "Ethical statement")
      part("data-availability", "Data availability")
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
      }
      part("tables", "Tables")
      part("figures", "Figures")
      part("figure-legends", "Figure legends")
      part("appendix", "Appendix")
      part("supporting-information", "Supporting information")
    }
  }
}
