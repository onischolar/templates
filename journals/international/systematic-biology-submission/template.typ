#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  show: oni-figures.with(layout:alt-layout)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" {
    u.name_en
  } else {
    u.at("name", default: "")
  }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  if contacts.len() == 0 {
    let eligible = authors.filter(a => filled(a.at("email", default: "")))
    if eligible.len() > 0 { contacts = (eligible.first(),) }
  }
  let part(k, title, titled: true) = {
    if has(k) {
      let content = slot(k)
      let nodes = content.fields().at("children", default: (content,))
      if titled and not nodes.any(h => h.func() == heading and (h.fields().at("level", default: auto) == 1 or (h.fields().at("level", default: auto) == auto and h.fields().at("depth", default: 1) == 1))) {
        heading(numbering: none, title)
      }
      if k == "appendix" {oni-run-in-headings(content,levels:(3,))} else {content}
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
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: (amount: 0.5in, all: true), leading: 15.6pt, spacing: 18.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading.where(level:1).or(heading.where(level:2).or(heading.where(level:4).or(heading.where(level:5).or(heading.where(level:6).or(heading.where(level:7).or(heading.where(level:8).or(heading.where(level:9)))))))): set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 1): h => smallcaps(h.body)
  show heading.where(level: 2): set text(weight: "regular", style: "italic")
  show heading.where(level: 3): h => emph([#h.body. — ])
  set page(header: context {
    if here().page() > 1 {
      let h = if calc.even(here().page()) { if named {get("running_author")} else {""} } else { upper(get("short_title")) }
      if filled(h) {text(size: 10pt, h)}
    }
  })
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  show footnote: note => [ (#note.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  set figure(numbering: "1", gap: 7pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent:0pt, leading: 15.6pt, spacing: 15.6pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18.6pt, below: 18.6pt)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 12pt, below: 12pt)
  let title-line() = {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
  }
  let author-line() = {
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
          if a in contacts {super("*")}
        }
      })
      for (i, u) in all-units.enumerate() {
        [#super(str(i+1)) #emph(u)]
        parbreak()
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let e = a.at("email", default: "")
        if filled(e) {[, #link("mailto:" + e, e)]}
        parbreak()
      }
    }
  }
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
    source-art(("introduction","methods","results","body","discussion","conclusion","tables","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context {for (i,x) in query(<visible-art>).filter(m=>m.value.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,x.value.body)}}
  }
  if mode == "supplement" {
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    slot("supporting-information")
    if has("supporting-information") and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
    } else if has("supporting-information") and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
    
  } else if mode == "figures-file" {
    images-file()
  } else if mode == "tables-file" {
    set footnote.entry(separator:none)
    source-art(("introduction","methods","results","body","discussion","conclusion","tables","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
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
    source-art(("introduction","methods","results","body","discussion","conclusion","tables","figures").map(k=>slots.at(k,default:[])).filter(x=>x!=none).join())
    context {
      for x in query(<visible-art>).map(m=>m.value).filter(m=>m.kind==image) {
        x.captions
        alt-line(meaningful-alt(x.body,x.title))
        if x.note!=none {block(x.note)}
      }
    }
    part("figure-legends", "Figure legends")
  } else {
    if filled(get("short_title")) {text(weight:"bold",upper(get("short_title")));parbreak()}
    title-line()
    author-line()
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("running_author", "Running author:")
      if filled(get("correspondence_address")) {[*Correspondence address:* #emph(get("correspondence_address"))];parbreak()}
      field("correspondence_phone", "Correspondence phone:")
      field("correspondence_fax", "Fax:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if mode != "title-page" {
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction", titled:false)
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {oni-run-in-headings(slot("body"), levels: (3,));parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if named {part("funding", "Funding")}
      if named {part("acknowledgements", "Acknowledgments")}
      part("data-availability", "Data Availability Statement")
      if named {part("competing-interests", "Conflict of Interest")}
      if has("bibliography") {
        heading(numbering:none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
      }
      part("appendix", "Appendix")
      part("figure-legends", "Figure Legends")
      part("tables", "Tables")
      part("figures", "Figures")
      if mode == "review-copy" {part("supporting-information", "Supporting Information")} else if mode == "manuscript" {
        if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting Information: Submit this separately.", "支持材料需另交。", "支援材料須另行提交。")))
    }
      }
    }
  }
}
