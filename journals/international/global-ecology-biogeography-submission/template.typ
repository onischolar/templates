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
  let selected-file=get("document_mode", default: "anonymous-main")
  let mode=selected-file
  let named = not meta.is_blind and mode in ("review-copy","title-page","anonymous-main")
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
  set par(first-line-indent: 0pt, leading: 5.0pt, spacing: 8.0pt, justify: false)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 15pt, below: 5pt, sticky: true)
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
  show figure.caption: set par(first-line-indent:0pt, leading: 5.0pt, spacing: 5.0pt)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 10pt, below: 10pt)
  set table(align: left + top, inset: (x: 4pt, y: 6pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 4pt, spacing: 4pt, justify: false)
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
        for k in ("abstract", "abstract-aim", "abstract-location", "abstract-time-period", "abstract-major-taxa-studied", "abstract-methods", "abstract-results", "abstract-main-conclusions", "introduction", "methods", "results", "body", "discussion", "conclusion", "tables", "figures") {if has(k){slot(k)}}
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
    title-line()
    if named and authors.len() > 0 {authors.map(a => a.name).join(", "); parbreak()}
    heading(numbering: none)[Supporting Information]
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    slot("supporting-information")
    if has("supporting-information") and (has("bibliography") or has("bib_manual")){
      heading(numbering:none)[References]
      if has("bibliography"){render-bib(slots.bibliography,size:12pt,leading:5.0pt,entry-spacing:6.0pt)}else{slot("bib_manual")}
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
    title-line()
    author-line()
    if named {
      set par(first-line-indent: 0pt, justify: false)
      field("short_title", "Running title:")
      field("present_address", "Present address:")
      field("correspondence_address", "Correspondence address:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
    if not named {field("short_title","Running title:")}
    if named {part("acknowledgements","Acknowledgments")}
    if named {part("funding","Funding")}
    if named {part("author-contributions","Author Contributions")}
    if named {part("competing-interests","Conflict of Interest")}
    if named {part("ethics","Ethics approval")}
    if named {part("consent","Consent statement")}
    if mode != "title-page" {
      if has("abstract") or has("abstract-aim") or has("abstract-location") or has("abstract-time-period") or has("abstract-major-taxa-studied") or has("abstract-methods") or has("abstract-results") or has("abstract-main-conclusions") {
        heading(numbering: none)[Abstract]
        if has("abstract") {slot("abstract"); parbreak()}
        if has("abstract-aim") {[#strong("Aim:") #slot("abstract-aim")]; parbreak()}
        if has("abstract-location") {[#strong("Location:") #slot("abstract-location")]; parbreak()}
        if has("abstract-time-period") {[#strong("Time period:") #slot("abstract-time-period")]; parbreak()}
        if has("abstract-major-taxa-studied") {[#strong("Major taxa studied:") #slot("abstract-major-taxa-studied")]; parbreak()}
        if has("abstract-methods") {[#strong("Methods:") #slot("abstract-methods")]; parbreak()}
        if has("abstract-results") {[#strong("Results:") #slot("abstract-results")]; parbreak()}
        if has("abstract-main-conclusions") {[#strong("Main conclusions:") #slot("abstract-main-conclusions")]; parbreak()}
      }
      if meta.keywords_list.len() > 0 {[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      part("introduction", "Introduction")
      part("methods", "Materials and Methods")
      part("results", "Results")
      if has("body") {slot("body");parbreak()}
      part("discussion", "Discussion")
      part("conclusion", "Conclusion")
      if has("bibliography") {
        heading(numbering:none)[References]
        render-bib(slots.bibliography, size: 12pt, leading: 5.0pt, entry-spacing: 6.0pt)
      }
      part("data-availability", "Data Availability Statement")
      part("tables", "Tables")
      part("figure-legends", "Figure Legends")
      part("figures", "Figures")
      part("appendix", "Appendix")
      if mode == "review-copy" {part("supporting-information", "Supporting Information")} else if mode == "anonymous-main" {
        if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting Information: Submit this separately. Select “Separate supporting material” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补材”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。")))
    }
      }
    }
  }
}
