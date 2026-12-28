#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let document-type = meta.at("document_type", default: "full")
  let supplement-only = document-type == "supplement"
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let units=authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let calls = if meta.is_blind { [] } else {
    for a in contacts {
      let mail = a.at("email", default: "")
      if mail != "" { block(below: 9pt)[#super("*") Corresponding author. Email: #link("mailto:" + mail, mail)] }
    }
    if "equal-contribution" in slots { block(below: 9pt)[#super[†] #slots.at("equal-contribution")] }
  }
  let author-list(with-units: true) = authors.map(a => {
    let mark = if with-units { affiliations(a).map(n).join(",") } else { "" }
    if a.at("corresponding", default: false) { mark += "*" }
    if "equal-contribution" in slots and a.name in meta.at("equal_contributors", default: "").split(";") { mark += "†" }
    [#a.name#if mark != "" { super(mark) }]
  }).join(", ")
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 17pt, all: false), justify: true, leading: 9.7pt, spacing: 9pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 16pt, below: 6pt)
  show heading: set text(weight: "bold", size: 14.3pt)
  show heading.where(level: 2): set text(size: 12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size: 12pt, style: "italic")
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set par(first-line-indent: 0pt, justify: true, leading: 7pt)
  show figure.caption: set align(left)
  show figure.caption: cap => {
    if cap.body.has("text") and "." in cap.body.text {
      let parts = cap.body.text.split(".")
      [#if cap.numbering != none { [#cap.supplement #cap.counter.display(cap.numbering)#cap.separator] }#strong(parts.first() + ".")#parts.slice(1).join(".")]
    } else { cap }
  }
  show table: set text(size: 11pt)
  show figure.where(kind: image): f => {
    show regex("\\([a-z]\\)"): token => upper(token.text)
    f
  }
  set table(inset: (x: 3pt, y: 3pt))
  show regex("[!-~]{53,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  if not supplement-only {
  v(53pt)
  align(center)[
    #block(below: 22pt, text(size: 20.7pt, weight: "bold", meta.title))
    #if authors.len() > 0 {
      block(below: 13pt, text(size: 14.3pt, author-list()))
      for u in units { block(below: 14pt, text(size: 11pt)[#super(n(u))#u]) }
      text(size: 11pt, calls)
    }
  ]
  if "abstract" in slots {
    v(16pt)
    pad(x: 20pt, slots.abstract)
    v(13pt)
  }
  slots.body
  if "main-figures" in slots or "main-tables" in slots {
    pagebreak(weak: true)
    slots.at("main-figures", default: [])
    slots.at("main-tables", default: [])
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    pagebreak(weak: true)
    block(sticky: true, below: 10pt, text(size: 17.2pt, weight: "bold")[References and Notes])
    render-bib(slots.bibliography, size: 12pt, leading: 9.7pt, entry-spacing: 10pt)
  }
  let statement(k, title) = {
    if k in slots { block(above: 12pt)[#strong(title + ":") #slots.at(k)] }
  }
  if not meta.is_blind and ("acknowledgements" in slots or "funding" in slots or "author-contributions" in slots or "competing-interests" in slots) {
    heading(level: 1, outlined: false)[Acknowledgments]
    slots.at("acknowledgements", default: [])
    statement("funding", "Funding")
    statement("author-contributions", "Author contributions")
    statement("competing-interests", "Competing interests")
  }
  statement(if meta.is_blind{"data-availability-blind"}else{"data-availability"}, "Data and materials availability")
  if "supplement-list" in slots {
    heading(level: 1, outlined: false)[Supplementary materials]
    slots.at("supplement-list")
  }
  }
  if document-type == "article" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supplement” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
    if slots.at("materials-and-methods", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Materials and Methods: Submit this separately. Select “Separate supplement” under Export file to create it.", "材料与方法需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "材料與方法須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
    if slots.at("separate-supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately. Select “Separate supplement” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
  }
  if document-type != "article" and (supplement-only or "supplement-list" in slots or "materials-and-methods" in slots or "appendix" in slots or "separate-supplement" in slots) {
    if not supplement-only { pagebreak(weak: true) }
    set page(numbering: "S1")
    counter(page).update(1)
    align(center)[
      #block(below: 13pt, text(size: 17.2pt, weight: "bold")[Supplementary Materials for])
      #block(below: 12pt, text(size: 17.2pt, weight: "bold", meta.title))
      #if authors.len() > 0 { block(below: 6pt, author-list(with-units: false)); text(size: 11pt, calls) }
    ]
    if "supplement-list" in slots {
      block(above: 18pt, below: 6pt, strong[This PDF file includes:])
      slots.at("supplement-list")
    }
    if "separate-supplement" in slots {
      block(above: 18pt, below: 6pt, strong[Other Supplementary Materials for this manuscript:])
      slots.at("separate-supplement")
    }
    pagebreak(weak: true)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: "oni-subfigure")).update(0)
    counter(figure.where(kind: table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    if "materials-and-methods" in slots {
      heading(level: 1, outlined: false)[Materials and Methods]
      slots.at("materials-and-methods")
    }
    if "appendix" in slots { slots.appendix }
    else if supplement-only and "materials-and-methods" not in slots { slots.body }
    if supplement-only and slots.at("bibliography", default: none) not in (none, [], [ ]) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [References and Notes are in the main manuscript.]))
    }
  }
}
