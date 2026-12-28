#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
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
  set page(paper: "us-letter", margin: (left: 47.8pt, right: 66.8pt, top: 72pt, bottom: 60pt), numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 10pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 15pt, leading: 2pt, spacing: 2.5pt, justify: true)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold", font: latin-sans)
  show heading: set block(above: 14pt, below: 4pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 10pt, weight: "bold")
  show heading.where(level: 3): set text(size: 10pt, style: "italic")
  show heading.where(level: 4): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 10pt, weight: "regular")
  show heading.where(level: 6): set text(size: 10pt, weight: "regular", style: "italic")
  show heading.where(level: 1): it => block(width:100%,sticky:true,upper(it.body))
  set page(numbering: none, header: context {
    if here().page() > 1 {
      let short = get("short_title")
      let author = if named {get("running_author")} else {""}
      if calc.odd(here().page()) {
        if filled(short) {align(right,text(font:latin-sans,size:8pt,short))}
      } else if filled(author) {align(left,text(font:latin-sans,size:8pt,author))}
    }
  }, footer: context {
    align(if calc.odd(here().page()) {right} else {left},
      text(font:latin-sans,size:7.2pt)[Manuscript submitted to Biophysical Journal #h(4pt) #strong(counter(page).display("1"))])
  })
  set figure(numbering: "1", gap: 6pt)
  set figure.caption(separator: ": ")
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 8pt, below: 8pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 9pt)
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
        for k in ("abstract", "significance", "introduction", "methods", "results", "body", "discussion", "conclusion", "tables", "figures") {if has(k){slot(k)}}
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
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 10pt, leading: 2pt, entry-spacing: 3pt)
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
    block(width:100%,below:8pt,text(font:latin-sans,size:9pt)[Manuscript submitted to *Biophysical* #emph[Journal]])
    if filled(get("article_type",default:"Article")) {block(below:14pt,text(font:latin-sans,size:15.5pt,weight:"bold",get("article_type",default:"Article")))}
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 18.6pt, weight: "bold", font: latin-sans, meta.title))
    }
    if authors.len() > 0 {
      set par(first-line-indent: 0pt, justify: false)
      set text(font: latin-sans, size: 9pt)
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
      if has("correspondence") {slot("correspondence"); parbreak()}
    }
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") {
        block(width:100%, above:10pt, below:10pt, inset: 0pt, {
          set text(size:9pt,font:latin-sans)
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
          [*ABSTRACT* #slot("abstract")]
        })
      }
      if has("significance") {
        block(width:100%,stroke:0.6pt,inset:10pt,above:10pt,below:16pt,{
          set text(font:latin-sans,size:9pt)
          set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
          [*SIGNIFICANCE* #slot("significance")]
        })
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if named {part("author-contributions", "Author contributions")}
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("funding", "Funding")}
      part("supplement-list", "Supporting information")
      part("appendix", "Appendix")
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 10pt, leading: 2pt, entry-spacing: 3pt)
      }
      part("tables", "Tables")
      part("figures", "Figures")
      part("figure-legends", "Figure legends")
      part("supporting-information", "Supporting information")
    }
  }
}
