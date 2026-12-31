#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let notice-text(en,cn,tw)=if meta.at("lang",default:"en-US") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.at("lang_code",default:"en")=="zh"{cn}else{en}
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("competing-interests","data-availability") {k+"-blind"} else {k}, default: [])
  let has(x) = x not in (none, "", [], (), [ ])
  let part = meta.at("document_part", default: "preview")
  let authors = if meta.is_blind { () } else { meta.authors }
  let title = meta.at("title", default: "")
  set document(title:title, author:authors.map(a => a.name))

  let affiliation(a) = a.at("affiliation_list", default: ()).filter(u => has(u.name))
  let units = authors.map(affiliation).flatten().dedup(key: u => u.name)
  let marks(a) = affiliation(a).map(u => numbering("a", units.position(v => v.name == u.name) + 1)).join(",")
  let section(k, label) = {
    if has(s(k)) {
      heading(level:1, numbering:none, outlined:false, label)
      s(k)
    }
  }
  let references() = {
    let manual = s("bib_manual")
    let automatic = s("bibliography")
    if has(manual) or has(automatic) {
      heading(level:1, numbering:none, outlined:false)[References]
      if has(automatic) {
        render-bib(automatic, size:10pt, leading:4pt, entry-spacing:4pt, hanging-indent:13pt)
      } else if has(manual) { manual }
    }
  }

  set page(paper:"a4", margin:25mm, numbering:"1", number-align:center)
  set text(font:latin-serif, size:12pt, lang:"en", hyphenate:true)
  set par(justify:false, first-line-indent:0pt, leading:7pt, spacing:8pt)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt, weight:"bold")
  show heading: set block(above:14pt, below:7pt, sticky:true)
  show heading: set par(first-line-indent:0pt, justify:false)
  show heading.where(level:2): set text(size:11pt, style:"italic")
  show heading.where(level:3): set text(size:11pt, weight:"regular", style:"italic")
  show heading.where(level:4): set text(size:10pt, weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:11pt)
  show figure.caption: set par(first-line-indent:0pt, justify:false, leading:4pt, spacing:4pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show figure.caption: c => {
    align(if c.kind == table {center} else {left}, block(width:100%, sticky:c.kind == table, [#if c.numbering != none { strong([#c.supplement #c.counter.display(c.numbering). ]) }#c.body]))
  }
  set table(inset:(x:4pt,y:4pt))
  show table: set text(size:10pt)
  show table.cell: set par(first-line-indent:0pt, leading:3pt, spacing:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt, leading:4pt)

  let graphical() = {
    if has(s("graphical-abstract")) {
      show figure: f => f.body
      s("graphical-abstract")
    }
    if has(s("graphical-abstract-description")) {
      block(width:100%, above:6pt, s("graphical-abstract-description"))
    }
  }
  if part in ("main", "preview") {
    if has(title) { block(width:100%, below:13pt, text(size:16pt, weight:"bold", title)) }
    if authors.len()>0 {
      block(width:100%, below:5pt, authors.map(a => {
        [#a.name#if has(marks(a)) { super(marks(a)) }#if a.at("corresponding",default:false) {super("*")}]
      }).join(", "))
      for (i,u) in units.enumerate() {
        block(width:100%, below:3pt, text(size:11pt, [#super(numbering("a",i+1)) #u.name]))
      }
      let contacts = authors.filter(a => has(a.at("email",default:"")))
      if contacts.len()>0 {
        block(width:100%, text(size:10pt, contacts.map(a => [#a.name: #link("mailto:"+a.email,a.email)]).join("; ")))
      }
      if has(meta.at("correspondence",default:"")) {
        block(width:100%, text(size:10pt, meta.correspondence))
      }
      if has(meta.at("present_address",default:"")) {
        footnote([Present address: #meta.present_address])
      }
    }
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0 {
      block(width:100%, above:6pt, [#strong[Keywords:] #meta.keywords_list.join("; ")])
    }
    if has(s("abbreviations")) { footnote([Abbreviations: #s("abbreviations")]) }
    s("body")
    if not meta.is_blind {
      section("acknowledgements",[Acknowledgements])
      section("funding",[Funding])
      section("author-contributions",[CRediT authorship contribution statement])
    }
    section("competing-interests",[Declaration of competing interest])
    section("data-availability",[Data availability])
    section("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if has(s("appendix")) {
      counter(heading).update(0)
      set heading(numbering:"A.1", supplement:[Appendix])
      s("appendix")
    }
    references()
    if part == "main" {
      if has(s("highlights")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", notice-text("Highlights: Select “Highlights” to export the separate file.","请选择“独立亮点”导出独立文件。","請選擇「獨立亮點」匯出獨立檔案。")))
      }
      if (has(s("graphical-abstract")) or has(s("graphical-abstract-description"))) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", notice-text("Graphical abstract: Select “Graphical abstract” to export the separate file.","请选择“独立图形摘要”导出独立文件。","請選擇「獨立圖形摘要」匯出獨立檔案。")))
      }
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", notice-text("Supplementary material: Select “Supplementary material” to export the separate file.","请选择“独立补充材料”导出独立文件。","請選擇「獨立補充材料」匯出獨立檔案。")))
      }
    }
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview" {pagebreak(weak:true)}
    section("highlights",[Highlights])
  }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    set par(first-line-indent:0pt, justify:false)
    graphical()
  } else if part=="preview" and (has(s("graphical-abstract")) or has(s("graphical-abstract-description"))) {
    pagebreak(weak:true)
    heading(numbering:none)[Graphical abstract]
    graphical()
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview" { pagebreak(weak:true) }
    section("supplementary",[Supplementary material])
    if part=="supplement" { references() }
  }
}
