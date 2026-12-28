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
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let mode = meta.at("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let authors = if meta.is_blind { () } else { meta.authors }
  let units-raw = meta.at("affiliations", default: ()).map(x =>
    if repr(x).starts-with("\"") { x } else { x.name })
  let expand(u) = {
    if u == "" { () }
    else if u in units-raw { (u,) }
    else {
      let k = units-raw.sorted(key: x => 0 - x.len()).find(x => u.starts-with(x + ", "))
      if k == none { u.split(regex(";\\s*")).filter(x => x != "") }
      else { (k,) + expand(u.slice(k.len() + 2)) }
    }
  }
  let affiliations(a) = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let m(k) = meta.at(k, default: "")
  let degrees = m("author_degrees").split(";")
  let addresses = m("author_addresses").split(";")
  let lines = (("summary-background", "Background"), ("summary-methods", "Methods"),
    ("summary-findings", "Findings"), ("summary-interpretation", "Interpretation"), ("summary-funding", "Funding"))
  let evidence = (("context-before", "Evidence before this study"), ("context-added", "Added value of this study"),
    ("context-implications", "Implications of all the available evidence"))
  let section(k, title) = {
    if k in slots { let intro-content=slots.at(k)
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if intro-titled{for it in intro-nodes{
      if it.func()==heading and it.depth==1{{set heading(outlined:false);it}}else{it}
    }}else{heading(outlined: false, title);intro-content} }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 25.4mm, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", hyphenate: false, top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 5.5pt, spacing: 8pt)
  set heading(numbering: none)
  show heading: set block(sticky: true, above: 10pt, below: 4pt)
  show heading: set text(size: 12pt, weight: "bold")
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  show figure.where(kind: table): set figure.caption(position: top)
  set figure.caption(separator: [: ])
  show figure.caption: set align(left)
  show figure.caption: set text(size: 10.5pt)
  set table(inset: (x: 3pt, y: 3pt))
  show table: set text(size: 10pt)
  show figure.where(kind: image): f => block(f)
  set math.equation(numbering: "(1)")
  show regex("[!-~]{61,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  if mode == "supplement" {
    set text(font: ("Times New Roman",) + latin-serif, size: 10pt)
    set par(leading: 3.5pt, spacing: 4pt)
    show heading: set text(size: 10pt, weight: "bold")
    if meta.title != "" { block(below: 10pt, text(size: 12pt, weight: "bold", meta.title)) }
    if slots.at("appendix", default: none) not in (none, [], [ ]) {
      outline(title: [Contents])
      slots.appendix
      if slots.at("bibliography", default: none) not in (none, [], [ ], "") {
        heading(numbering: none)[References]
        render-bib(slots.bibliography, size: 10pt, leading: 3.5pt, entry-spacing: 4pt)
      }
    }
  } else {
  if meta.title != "" { block(below: 14pt, text(size: 16pt, weight: "bold", meta.title)) }
  if authors.len() > 0 {
    block(below: 10pt, authors.enumerate().map(((i, a)) => {
      let degree = degrees.at(i, default: "")
      let mark = affiliations(a).map(n)
      [#a.name#if degree != "" [ #degree]#if mark.len() > 0 { super(mark.join(",")) }]
    }).join(", ", last: ", and "))
    for u in units {
      let addr = addresses.at(units.position(x => x == u), default: "")
      block(below: 5pt)[#super(n(u))#u#if addr != "" [; #addr]]
    }
    for a in contacts {
      let email = a.at("email", default: "")
      let addr = a.at("address", default: "")
      let tel = m("correspondence_phone")
      block(above: 10pt)[
        #strong[Correspondence to:] #a.name#if addr != "" [; #addr]#if email != "" [; #link("mailto:" + email, email)]#if tel != "" [; #tel]
      ]
    }
    slots.at("correspondence", default: [])
  }
  else if not meta.is_blind {
    let tel = m("correspondence_phone")
    if tel not in (none, "") { block(above:10pt)[#strong[Correspondence to:] #tel] }
    slots.at("correspondence", default: [])
  }
  if (meta.title != "" or authors.len() > 0 or (not meta.is_blind and (m("correspondence_phone") not in (none, "") or slots.at("correspondence", default: []) != []))) and ("abstract" in slots or lines.any(((k, title)) => k in slots) or slots.body != []) { pagebreak(weak: true) }
  if "abstract" in slots or lines.any(((k, title)) => k in slots) {
    heading(outlined: false)[Summary]
    if lines.any(((k, title)) => k in slots) {
      for (k, title) in lines {
        if k in slots { block(above: 5pt)[#strong(title) #slots.at(k)] }
      }
    } else { slots.abstract }
  }
  if evidence.any(((k, title)) => k in slots) or "research-in-context" in slots {
    block(stroke: 0.55pt, inset: 9pt, above: 8pt, below: 8pt, {
      block(sticky: true, strong[Research in context])
      slots.at("research-in-context", default: [])
      for (k, title) in evidence {
        if k in slots { block(above: 6pt)[#strong(title) #slots.at(k)] }
      }
    })
  }
  section("introduction", [Introduction])
  section("methods", [Methods])
  section("role-of-funding", [Role of the funding source])
  section("results", [Results])
  slots.body
  section("discussion", [Discussion])
  if not meta.is_blind {
    section("author-contributions", [Contributors])
    section("competing-interests", [Declaration of interests])
  }
  section("data-availability", [Data sharing])
  if not meta.is_blind {
    section("acknowledgements", [Acknowledgments])
    section("funding", [Funding])
  }
  if slots.bibliography not in (none,[],[ ]) {
    heading(outlined: false)[References]
    render-bib(slots.bibliography, size: 11pt, leading: 4pt, entry-spacing: 5pt)
  }
  section("figure-legends", [Figure legends])
  section("tables", [Tables])
  if is-main {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supplementary PDF” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料PDF”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料PDF」產生檔案。")))
    }
  }
  if not is-main { section("appendix", [Appendix]) }
  }
}
