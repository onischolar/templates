#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    oni-figure-layout((..p,note:none,footnotes:none))
    alt-line(meaningful-alt(p.body,p.title))
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let filled(v) = v not in ("", none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode in ("review-copy", "title-page", "manuscript", "anonymous-main")
  let is-main = mode in ("manuscript", "anonymous-main")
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
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 1em, leading: 8.7pt, spacing: 11.7pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17.7pt, below: 8.7pt, sticky: true)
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
  show figure: set block(above: 11.7pt, below: 11.7pt)
  set table(align: left+top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
  set math.equation(numbering: "(1)", number-align: right)
  show math.equation.where(block: true): set block(above: 10pt, below: 10pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt)
  set footnote.entry(clearance: 12pt, gap: 5pt)
  let display-destination(kind)=[is supplied separately. Choose Export file → #if kind==table {[Separate tables]} else {[Separate figures]}.]
  let art-data(f,source-only:false)=context {
    let p=oni-parts(f)
    if p==none {if not source-only {f};return}
    let n=if f.numbering==none {none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<display-item>])
    if not source-only {block(width:100%,above:6pt,below:6pt)[#f.supplement #n #display-destination(f.kind)]}
  }
  let raw-table(t,source-only:false)=pdf.artifact([
    #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<display-item>
    #if not source-only {block(above:6pt)[Unnumbered table #display-destination(table)]}
  ])
  let display-output(kind,legend:false,fresh:false)=context {
    let items=query(<display-item>).map(m=>m.value).filter(x=>x.kind==kind)
    if items.len()==0 {return}
    set par(first-line-indent:0pt)
    set par.line(numbering:none)
    if fresh {pagebreak(weak:true)}
    if legend {heading(numbering:none)[Figure legends]}
    for (i,p) in items.enumerate() {
      if not legend and i>0 {pagebreak(weak:true)}
      let cap=if p.n!=none {block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#p.supplement #p.n. #p.title])} else {p.title}
      if kind==table {cap;p.body}
      else {
        if not legend {align(center,p.body)}
        cap
        alt-line(meaningful-alt(p.body,p.title))
      }
      if p.translated!=none {block(p.translated)}
      if p.note!=none {block(p.note)}
      p.footnotes
    }
  }
  let source-displays(kind,legend:false)={
    set footnote.entry(separator:none)
    pdf.artifact({
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<display-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):f=>if f.kind==kind {art-data(f,source-only:true)}
      show table:t=>if kind==table {raw-table(t,source-only:true)}
      for k in ("abstract","introduction","methods","results","body","discussion","tables","figures","appendix") {slot(k)}
    })
    display-output(kind,legend:legend)
    if legend and has("figure-legends") {part("figure-legends","Additional figure legends")}
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file","legends-file") or not query(<display-note>).any(m=>m.value==e.note.location()) {e}
  show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display supplied separately.") if is-main
  show figure.where(kind:image).or(figure.where(kind:table)):f=>if is-main {art-data(f)} else {f}
  show table:t=>if is-main {raw-table(t)} else {t}
  if mode == "supplement" {
    if filled(meta.title) {block(below: 12pt, text(size: 14pt, weight: "bold", meta.title))}
    part("supporting-information", "Supporting information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering: none)[References]
      slots.at("bib_manual", default: none)
    }
  } else if mode == "figures-file" {
    source-displays(image)
  } else if mode == "tables-file" {
    source-displays(table)
  } else if mode == "legends-file" {
    source-displays(image,legend:true)
  } else {
    if filled(meta.title) {
      block(width: 100%, below: 12pt, sticky: authors.len() > 0, text(size: 14pt, weight: "bold", meta.title))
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
    }
    if named {
      set par(first-line-indent: 0pt, justify: false)
      let contacts = authors.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        contacts = authors.filter(a => filled(a.at("email", default: "")))
      }
      let address = get("correspondence_address")
      let telephone = get("correspondence_phone")
      let fax = get("correspondence_fax")
      if contacts.len() > 0 or filled(address) or filled(telephone) or filled(fax) or has("correspondence") {
        [Correspondence#footnote({
          if contacts.len() > 0 {
            let a = contacts.first()
            a.name
            let e = a.at("email", default: "")
            if filled(e) {[, #link("mailto:" + e, e)]}
            parbreak()
          }
          field("correspondence_address", "Address:")
          field("correspondence_phone", "Telephone:")
          field("correspondence_fax", "Fax:")
          if has("correspondence") {slot("correspondence")}
        })]
        parbreak()
      }
    }
    if named {part("acknowledgements", "Acknowledgments")}
    if named {part("funding", "Funding")}
    if named {part("competing-interests", "Conflict of interest")}
    if named {part("author-contributions", "Author contributions")}
    if mode == "title-page" {
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")]; parbreak()}
    } else {
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("one-sentence-summary", "One-sentence summary")
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("data-availability", "Data availability")
      if has("bibliography") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 8.7pt, entry-spacing: 9.7pt)
      }
      if has("tables") {
        if not is-main {
          pagebreak(weak:true)
          show figure.where(kind:table): it => {pagebreak(weak:true); it}
          slot("tables")
        } else {slot("tables")}
      }
      part("figure-legends","Additional figure legends")
      part("figures", "Figures")
      part("appendix", "Appendix")
      if not is-main {part("supporting-information", "Supporting information")} else if has("supporting-information") {
        oni-export-notice("Supporting information: Submit this separately. Select “Separate supporting material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「補充材料」產生檔案。")
      }
    }
  }
  if is-main {display-output(image,legend:true,fresh:true)}
}
