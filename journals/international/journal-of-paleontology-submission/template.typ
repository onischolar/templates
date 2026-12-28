#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"),) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode != "anonymous-main"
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
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set text(hyphenate:false)
  set par(first-line-indent: 0.5in, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level:1): set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading.where(level:4): set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading.where(level:5): set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading.where(level:6): set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading.where(level:1): set par(first-line-indent:0pt)
  show heading.where(level:4): set par(first-line-indent:0pt)
  show heading.where(level:5): set par(first-line-indent:0pt)
  show heading.where(level:6): set par(first-line-indent:0pt)
  show heading.where(level: 1): set text(size:14pt,weight:"bold")
  show heading.where(level:2): it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show heading.where(level:3): it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level: 4): set text(size: 12pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 12pt, weight: "regular")
  show heading.where(level: 6): set text(size: 12pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  set figure(numbering: "1", gap: 8pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18.6pt, below: 18.6pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 12pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  let separate(kind, legends:false, each-page:false) = {
    {
      show figure: f => context {
        if f.kind in (image,table) {
          let p=oni-parts(f)
          if p!=none {
            pdf.artifact([#metadata((kind:f.kind,number:p.number,body:p.body,title:p.title,translated:p.translated,note:p.note,
              separator:if f.caption==none{[. ]}else{f.caption.at("separator",default:[. ])}))<independent-object>])
          }
        }
      }
      show table:t=>pdf.artifact([#metadata((kind:table,number:none,body:t,title:none,translated:none,note:none,separator:[]))<independent-object>])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<independent-note>])}
      show selector(list).or(enum).or(parbreak):none
      pdf.artifact({
        for k in ("abstract", "nontechnical-summary", "introduction", "methods", "systematic-paleontology", "results", "body", "discussion", "conclusion", "tables", "figures") {if has(k){slot(k)}}
      })
    }
    context {
      let shown=false
      for p in query(<independent-object>).map(x=>x.value).filter(p=>p.kind==kind) {
        let cap=if p.number!=none or p.title!=none {[#p.number#if p.number!=none and p.title!=none{p.separator}#p.title]}else{none}
        if each-page and shown {pagebreak(weak:true)}
        shown=true
        if legends {
          if cap!=none{block(width:100%,above:8pt,below:8pt,cap)}
        }else if p.kind==table {
          if cap!=none{block(width:100%,sticky:true,above:8pt,below:5pt,cap)}
          p.body
        }else{figure(p.body,kind:p.kind,numbering:none,supplement:[],caption:cap,outlined:false)}
        if p.translated!=none{parbreak();p.translated}
        if p.note!=none{parbreak();p.note}
      }
    }
  }
  if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 16pt, weight: "bold", meta.title))}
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
    heading(numbering:none)[Figures]
    separate(image)
  } else if mode == "tables-file" {
    heading(numbering:none)[Tables]
    separate(table)
  } else if mode == "legends-file" {
    heading(numbering:none)[Figure legends]
    separate(image,legends:true)
    if has("figure-legends"){parbreak();slot("figure-legends")}
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 16pt, weight: "bold", meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      block(width: 100%, below: 8pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { if i == authors.len()-1 { [ and ] } else { [, ] } }
          a.name
          let markers = units(a).map(u => str(all-units.position(x => x == u)+1))
          if markers.len() > 0 {super(markers.join(","))}
          if a.at("corresponding",default:false) {super("*")}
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
      field("short_title", "Running title:")
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      field("zoobank_uuid","UUID:")
      part("nontechnical-summary","Non-technical Summary")
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("systematic-paleontology", "Systematic paleontology")
      part("results", "Results")
      if has("body") {oni-run-in-headings(slot("body"),levels:(2,3));parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("author-contributions", "Author contributions")}
      let disclosure=if meta.is_blind {"anonymous-competing-interests"} else {"competing-interests"}
      if has(disclosure) {part(disclosure, "Declaration of competing interests")}
      else if meta.at("conflict_status",default:"unspecified")=="none" {
        heading(numbering:none)[Declaration of competing interests]
        [The author(s) declare none.]
      }
      part("data-availability", "Data availability")
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
      }
      part("appendix", "Appendix")
      part("figure-legends", "Figure legends")
      part("tables", "Tables")
      part("figures", "Figures")
      part("supporting-information", "Supporting information")
    }
  }
}
