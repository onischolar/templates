#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let slot(k) = slots.at(k, default: none)
  let get(k, default: "") = meta.at(k, default: default)
  let filled(v) = v not in (none, [], [ ], "")
  let has(k) = filled(slot(k))
  let mode = get("document_mode", default: "review-copy")
  let named = not meta.is_blind and mode in ("review-copy","manuscript","title-page","supplement")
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
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt, hyphenate: false)
  set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 18.6pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 24.6pt, below: 15.6pt, sticky: true)
  show heading: set par(first-line-indent: 0pt)
  show heading.where(level: 2): set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(size: 12pt, style: "italic")
  show heading.where(level: 4): set text(size: 11pt, weight: "regular", style: "italic")
  show heading.where(level: 5): set text(size: 11pt, weight: "regular")
  show heading.where(level: 6): set text(size: 11pt, weight: "regular", style: "italic")
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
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
        [#super(str(i+1)) #u]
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
  let display-destination(kind)=if mode=="manuscript" {[is supplied separately. Choose Export file → #if kind==table {[Separate tables]} else {[Separate figures]}.]} else {[is included after the references.]}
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
      for k in ("abstract","introduction","methods","results","body","discussion","conclusion","tables","figures") {slot(k)}
    })
    display-output(kind,legend:legend)
    if legend and has("figure-legends") {part("figure-legends","Additional figure legends")}
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file","legends-file") or not query(<display-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "supplement" {
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    part("supporting-information", "Supporting Information")
    part("appendix", "Appendix")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
    } else if (has("supporting-information") or has("appendix")) and has("bib_manual") {
      heading(numbering:none)[References]
      slot("bib_manual")
    }
  } else if mode == "figures-file" {
    source-displays(image)
  } else if mode == "tables-file" {
    source-displays(table)
  } else if mode == "legends-file" {
    source-displays(image,legend:true)
  } else {
    title-line()
    author-line()
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("short_title", "Running title:")
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    if mode != "title-page" {
      if (filled(meta.title) or authors.len() > 0) and has("abstract") {pagebreak(weak: true)}
      {
      show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display supplied after the main text or separately.")
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-table
      if has("abstract") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
      }
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      }
      if named {part("acknowledgements", "Acknowledgments")}
      if named {part("author-contributions", "Authors’ Contributions")}
      part("supplement-list", "Supplementary Data")
      if named {part("funding", "Funding")}
      if named {part("competing-interests", "Conflict of Interest")}
      part("data-availability", "Data Availability Statement")
      if has("bibliography") {
        pagebreak(weak: true)
        heading(numbering:none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt)
      }
      if has("figure-legends") {pagebreak(weak:true);part("figure-legends", "List of Figures")}
      {
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(alt:"Display collected for designated output.")
        show figure.where(kind:image).or(figure.where(kind:table)):f=>art-data(f,source-only:true)
        show table:t=>raw-table(t,source-only:true)
        slot("tables")
        slot("figures")
      }
      if mode=="manuscript" {display-output(image,legend:true,fresh:true)}
      else {
        display-output(table,fresh:true)
        display-output(image,fresh:true)
      }
      if mode == "review-copy" {part("appendix", "Appendix")} else if mode == "manuscript" {
        if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supporting material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补材”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。")))
    }
      }
      if mode == "review-copy" {part("supporting-information", "Supporting Information")} else if mode == "manuscript" {
        if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting Information: Submit this separately. Select “Separate supporting material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补材”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。")))
    }
      }
    }
  }
}
