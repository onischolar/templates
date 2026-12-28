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
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let author-list = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en", default: "") != "" { u.name_en } else { u.at("name", default: "") }
  let units(a) = a.at("affiliation_list", default: ()).map(affname).filter(x => x != "").dedup()
  let all-units = author-list.map(units).flatten().dedup()
  let degrees = str(get("author_degrees", default: "")).split(";")
  let part(k, title, level: 1, fresh: false, allow: true) = {
    if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
    }
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let abstract-parts = (("abstract-background-aims", "Background & Aims"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: (("Times New Roman",)+latin-serif), size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(weight: "regular", style: "italic")
  show heading.where(level: 4): set text(weight: "regular")
  show heading.where(level: 5): set text(weight: "regular", style: "italic")
  show heading.where(level: 6): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  set figure.caption(separator: [. ])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 7.8pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  show figure.where(kind: image): set figure(alt: "Legend for a separately supplied figure; the source image is omitted.") if is-main
  show figure.where(kind: image): it => context {
    let parts = if is-main { oni-parts(it) } else { none }
    if parts == none { if is-main and it.caption != none { it.caption; oni-export-notice("Source artwork is not included in the main manuscript. Select “Complete review copy” under Export file to view it. Upload the original image separately.", "正文不包含原始图片。请在“导出文件”中选择“完整核对稿”查看，并另行上传原图。", "正文不包含原始圖片。請在「匯出檔案」中選擇「完整核對稿」檢視，並另行上傳原圖。") } else { it } } else {
      block(width: 100%, above: 8pt, below: 8pt, sticky: parts.body.func() == grid or parts.translated != none or parts.note != none, align(left, {
        if parts.number != none { parts.number }
        if parts.title != none {
          if parts.number != none { [. ] }
          parts.title
        } else { [ (image supplied separately)] }
      }))
      if parts.body.func() == grid {
        show image: none
        show figure.where(kind: "oni-subfigure"): set figure(alt: "Legend for a separately supplied panel; the source image is omitted.")
        parts.body
      }
      if parts.translated != none { block(width: 100%, above: 0.35em, sticky: parts.note != none, align(left, parts.translated)) }
      if parts.note != none { block(width: 100%, above: 0.35em, align(left, text(size: 0.85em, parts.note))) }
      oni-export-notice("Source artwork is not included in the main manuscript. Select “Complete review copy” under Export file to view it. Upload the original image separately.", "正文不包含原始图片。请在“导出文件”中选择“完整核对稿”查看，并另行上传原图。", "正文不包含原始圖片。請在「匯出檔案」中選擇「完整核對稿」檢視，並另行上傳原圖。")
      parts.footnotes
    }
  }
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 12pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => str(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      let contacts = author-list.filter(a => a.at("corresponding", default: false))
      if contacts.len() == 0 {
        let eligible = author-list.filter(a => a.at("email", default: "") not in ("", none))
        if eligible.len() > 0 { contacts = (eligible.first(),) }
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email = a.at("email", default: "")
        if email not in ("", none) { [, #link("mailto:" + email, email)] }
        parbreak()
      }
    }
    if details and named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      field("capsule_word_count", [Capsule summary word count:])
      field("figure_count", [Figures:])
      field("table_count", [Tables:])
      for (k,title) in (("competing-interests", "Conflict of interest statement"), ("funding", "Financial support"), ("author-contributions", "Author contributions"), ("data-availability", "Data availability"), ("trial-registration", "Trial registration"),) { part(k, title) }
    }
  }
  let print-keywords() = {
    if meta.keywords_list.len() > 0 {
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let print-abstract() = {
    if has-abstract {
      heading(numbering: none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false, header: true, supplement: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if not supplement and get("co_first_references",default:false) {block[Author names in bold designate shared co-first authorship]}
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    part("supplementary-investigators", "Investigators", allow: named)
    part("appendix", "Supplementary material")
    part("supplementary-references", "Supplementary references")
  }
  let print-supplement-file() = {
    set heading(numbering: none)
    set figure(numbering: "S1")
    show figure.where(kind: image): set figure(supplement: [Fig.])
    show figure.where(kind: table): set figure(supplement: [Table])
    show figure.caption: it => context {
      let prefix = if it.numbering == none {[]} else {strong([#it.supplement #it.counter.display(it.numbering). ])}
      block(width: 100%, sticky: it.kind == table, align(left, [#prefix#it.body]))
    }
    set math.equation(numbering: "(S1)")
    if meta.title != "" {block(below: 12pt, text(size: 12pt, weight: "bold", meta.title))}
    if author-list.len() > 0 {block(author-list.map(a => a.name).join(", "))}
    if has("appendix") or has("supplementary-investigators") {
      outline(title: [Table of contents],depth: 2)
      pagebreak(weak: true)
    }
    part("supplementary-investigators", "Investigators", allow: named)
    if has("appendix") { part("appendix", "Supplementary material") }
    else {
      if has("body") { slot("body"); parbreak() }
      part("tables", "Tables")
      part("figures", "Figures")
    }
    if has("supplementary-references") {part("supplementary-references", "References")}
    print-references(header: not has("supplementary-references"), supplement: true)
  }
  set footnote.entry(separator: none) if mode == "figures-file"
  show footnote.entry: e => context if mode != "figures-file" or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let figures-proof() = {
    {
      show figure.where(kind: image): f => context {
        let p = oni-parts(f)
        pdf.artifact([#metadata((n: if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }, supplement: f.supplement, body: if p == none { f.body } else { p.body },
          title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title },
          translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }))<proof-image>])
      }
      show image: it => pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-image>])
      show figure.where(kind: table).or(table): none
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact({
        print-abstract()
        for k in ("impact-and-implications", "introduction", "methods", "results", "body", "discussion", "abbreviations", "acknowledgements", "ai-disclosure", "tables", "figure-legends", "figures") { if has(k) and (named or k not in ("author-contributions", "competing-interests", "data-availability", "funding")) { slot(k) } }
      })
    }
    context {
      let items = query(<proof-image>).map(m => m.value)
      if items.len() > 0 { heading(numbering: none)[Figures] }
      for item in items {
        align(center, item.body)
        if item.n != none or item.title != none { block(width: 100%, above: 5pt, below: 5pt, [#if item.n != none { [#item.supplement #item.n. ] }#item.title]) }
        for c in (item.translated,item.note) { if c != none { block(width: 100%, c) } }
        item.footnotes
        parbreak()
      }
      if items.len() == 0 and not has("figure-legends") { oni-export-notice("No figures are present in the main manuscript. Tables remain in the manuscript.", "主稿中没有图件，表格仍在主稿中。", "主稿中沒有圖件，表格仍在主稿中。") }
    }
    {show figure.where(kind: image).or(figure.where(kind: table), table, image): none; part("figure-legends", "Figure legends")}
    if has("appendix") { oni-export-notice("Supporting information is included in the separate Supplementary material export.", "补充材料请通过独立补充材料导出。", "補充材料請透過獨立補充材料匯出。") }
  }
  if mode == "figures-file" {
    figures-proof()
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    print-supplement-file()
  } else if mode == "graphical-abstract-file" {
    if has("graphical-abstract") {slot("graphical-abstract")}
  } else if mode == "message-file" {
    part("highlights", "Highlights")
  } else if mode == "title-page" {
    print-title()
    print-keywords()
  } else {
    print-title()
    if not is-main or true { print-keywords() }
    if (meta.title != "" or author-list.len() > 0) and (has-abstract or has-main) { pagebreak(weak: true) }
    print-abstract()
    part("impact-and-implications", "Impact and implications")
    if has-abstract and has-main { pagebreak(weak: true) }
    part("introduction", "Introduction")
    part("methods", "Methods")
    part("results", "Results")
    if has("body") { slot("body"); parbreak() }
    part("discussion", "Discussion")
    part("abbreviations", "Abbreviations")
    part("acknowledgements", "Acknowledgements", allow: named)
    part("ai-disclosure", "AI disclosure")
    print-references(fresh: true)
    part("tables", "Tables", fresh: true)
    part("figure-legends", "Figure legends", fresh: true)
    part("figures", if is-main and true { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: true)
    if not is-main { part("highlights", "Highlights") }
    if not is-main { part("graphical-abstract", "Graphical abstract") }
    if not is-main { print-supplement() } else if has("appendix") or (named and has("supplementary-investigators")) or has("supplementary-references") {
      oni-export-notice("Supplementary material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")
    }
  }
}
