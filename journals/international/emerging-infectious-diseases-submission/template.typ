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
  let aff-mark(n) = str(n)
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
  let title-parts = (("equal-contributions", "Equal contributions"),)
  let abstract-parts = ()
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: ("Times New Roman",) + latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 0.5in, all: true), justify: false, leading: 15.6pt, spacing: 15.6pt)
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
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 8pt, spacing: 8pt, justify: false)
  show table.cell: set text(font: ("Arial",) + latin-sans, size: 8pt)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
  // The main file retains actual figure legends and all semantic labels; the original source image is submitted separately.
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
    set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 25.6pt)
    field("manuscript_number", [Manuscript Number:])
    field("article_summary_line", [Article Summary Line:])
    if meta.title != "" { [*Table of Contents Title:* #meta.title]; parbreak() }
    field("short_title", [Running Title:])
    if meta.keywords_list.len() > 0 { [*Keywords:* #meta.keywords_list.join("; ")]; parbreak() }
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 12pt, weight: "bold", [Article Title: #meta.title]))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        [*Authors:* ]
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      if all-units.len() > 0 { [*Author affiliations:*]; parbreak() }
      for u in all-units {
        let people = author-list.filter(a => u in units(a)).map(a => a.name)
        [#u (#people.join("; "))]
        parbreak()
      }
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
      field("correspondence_phone", [Telephone:])
      field("correspondence_fax", [Fax:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      for (k,title) in title-parts { part(k, title) }
    }
  }
  let print-keywords() = {
    if meta.keywords_list.len() > 0 {
      [Keywords: #meta.keywords_list.join("; ")]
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
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    if has("appendix") {
      part("appendix", "Supplementary material")
    }
  }
  let figures-file()={
    set par.line(numbering:none)
    show:oni-figures
    {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<fig-export-hidden-note>])}
      show table:_=>pdf.artifact([#metadata(none)])
      show figure:f=>context {
        if f.kind!=image{return pdf.artifact([#metadata(none)])}
        let p=oni-parts(f)
        let item=if p==none{(body:f.body,n:f.counter.at(f.location()).first(),title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{(body:p.body,n:f.counter.at(f.location()).first(),title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
        pdf.artifact([#metadata(item)<fig-export-item>])
      }
      for k in ("abstract","introduction","methods","results","body","discussion","figures","figure-legends","tables",) {if has(k){slot(k)}}
    }
    context {
      let items=query(<fig-export-item>).map(m=>m.value)
      if items.len()>0{heading(numbering:none)[Figures]}
      for (i,p) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,p.body)
        if p.title!=none{block(width:100%,above:5pt,below:5pt)[Figure #p.n. #p.title]}
        if p.translated!=none{p.translated}
        if p.note!=none{p.note}
        p.footnotes
      }
    }
  }
  set footnote.entry(separator:none) if mode=="figures-file"
  show footnote.entry:e=>context {
    if not query(<fig-export-hidden-note>).any(m=>m.value==e.note.location()){e}
  }
  if mode == "figures-file" {
    figures-file()
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 12pt, weight: "bold", meta.title)) }
    if has("appendix") { print-supplement() }
    else {
      part("introduction", "Introduction")
      part("methods", "Methods")
      part("results", "Results")
      if has("body") { slot("body"); parbreak() }
      part("discussion", "Discussion")
      part("tables", "Tables")
      part("figure-legends", "Figure legends")
      part("figures", "Figures")
    }
    if has("appendix") and ("body", "introduction", "methods", "results", "discussion").any(has) and has("bibliography") {
      block(width: 100%, above: 8pt, [This combined preview uses the manuscript-wide citation order. For an independent Technical Appendix reference list, create a separate manuscript with only appendix content and its sources.])
    }
    print-references()
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    if (meta.title != "" or author-list.len() > 0) and (has-abstract or has-main) { pagebreak(weak: true) }
    print-abstract()
    part("introduction", "Introduction")
    part("methods", "Materials and Methods")
    part("results", "Results")
    if has("body") { slot("body"); parbreak() }
    part("discussion", "Discussion")
    part("acknowledgements", "Acknowledgments", allow: named)
    part("funding", "Funding", allow: named)
    part("biographical-sketch", "About the Author", allow: named)
    print-references(fresh: false)
    part("tables", "Tables", fresh: false)
    part("figure-legends", "Figure legends", fresh: false)
    part("figures", if is-main and true { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: false)
    if not is-main { print-supplement() } else if has("appendix") {
      oni-export-notice("Appendix material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")
    }
  }
}
