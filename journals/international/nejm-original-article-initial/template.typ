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
  let m(k) = meta.at(k, default: "")
  let degrees = m("author_degrees").split(";")
  let selected = if contacts.len() > 0 { contacts.first() } else { none }
  let show-part(k, title) = {
    if k in slots { let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(outlined: false, title);intro-content} }
  }
  let parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"),
    ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 12pt, all: false), justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 12pt, below: 6pt)
  show heading: set text(size: 12pt, weight: "bold")
  show heading.where(level: 3): set text(style: "italic")
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [. ])
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt)
  set table(inset: (x: 2pt, y: 3pt))
  show table: set text(size: 10.5pt)
  show table: set par(leading: 15.6pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  show figure.where(kind: image): f => block(f)
  show regex("[!-~]{56,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  if not supplement-only {
  if meta.title != "" { block(sticky: true, below: 12pt, text(size: 15pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    block(below: 9pt, authors.enumerate().map(((i, a)) => {
      let degree = degrees.at(i, default: "")
      let aff = affiliations(a).map(n)
      [#a.name#if degree != "" { [, #degree] }#if aff.len() > 0 { super(aff.join(",")) }]
    }).join("; "))
    for u in units { block(below: 7pt)[#super(n(u))#u] }
    if selected != none {
      let mail = selected.at("email", default: "")
      let addr = selected.at("address", default: "")
      block(above: 13pt)[#strong[Correspondence:] #selected.name#if addr != "" [; #addr]#if mail != "" [; #link("mailto:" + mail, mail)]]
    }
    slots.at("correspondence", default: [])
    if "equal-contributions" in slots { footnote(slots.at("equal-contributions")) }
  }
  if not meta.is_blind and authors.len()==0 { slots.at("correspondence", default: []) }
  if (meta.title != "" or authors.len() > 0 or (not meta.is_blind and slots.at("correspondence", default: none) not in (none, [], [ ]))) and ("abstract" in slots or parts.any(((k, name)) => k in slots) or slots.body != []) { pagebreak(weak: true) }
  if "abstract" in slots or parts.any(((k, name)) => k in slots) {
    heading(outlined: false)[Abstract]
    if parts.any(((k, name)) => k in slots) {
      for (k, name) in parts {
        if k in slots { block(above: 9pt)[#strong(name) #slots.at(k)] }
      }
    } else { slots.abstract }
    if m("trial_registration") != "" { block[Trial registration: #m("trial_registration")] }
  }
  show-part("introduction", [Introduction])
  show-part("methods", [Methods])
  show-part("results", [Results])
  slots.body
  show-part("discussion", [Discussion])
  if not meta.is_blind {
    show-part("author-contributions", [Author Contributions])
    show-part("funding", [Funding])
    show-part("acknowledgements", [Acknowledgments])
    show-part("competing-interests", [Disclosure])
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    heading(outlined: false)[References]
    render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
  }
  show-part("figure-legends", [Figure Legends])
  show-part("tables", [Tables])
  }
  if document-type == "article" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supplement” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
  }
  if document-type == "full" { show-part("appendix", [Supplementary Appendix]) }
  if supplement-only {
    block(width: 100%, sticky: true, below: 12pt, text(size: 15pt, weight: "bold")[Supplementary Appendix])
    if meta.title != "" { block(width: 100%, below: 12pt, text(weight: "bold", meta.title)) }
    set heading(numbering: none)
    show figure.where(kind: table): set figure(numbering: "S1")
    show figure.where(kind: image): set figure(numbering: "S1")
    set math.equation(numbering: "(S1)")
    context if query(heading).len() > 0 { outline(title: [Table of Contents], target: heading.where(outlined: true)) }
    if "appendix" in slots { slots.appendix } else { slots.body }
    if slots.at("bibliography", default: none) not in (none, [], [ ]) {
      heading(outlined: false)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt)
    }
  }
}
