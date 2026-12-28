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
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = slots.at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default: "review-copy")
  let is-main = mode == "manuscript"
  let named = not meta.is_blind and not is-main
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
  let title-parts = (("article-type", "Article type"), ("competing-interests", "Conflicts of interest"), ("acknowledgements", "Acknowledgements"), ("funding", "Funding"), ("data-availability", "Data availability"), ("author-contributions", "Author contributions"), ("ethical-approval", "Ethical approval"), ("patient-consent", "Patient consent"), ("clinical-trial-registration", "Clinical trial registration"), ("prior-presentations", "Prior presentations"),)
  let abstract-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusion", "Conclusion"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: if meta.title == "" { "Untitled manuscript" } else { meta.title }, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "GB", top-edge: 1em, bottom-edge: 0pt)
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
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  let print-title(details: true) = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: details and author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if details and author-list.len() > 0 {
      block(width: 100%, below: 12pt, {
        for (i,a) in author-list.enumerate() {
          if i > 0 { [, ] }
          a.name
          let degree = degrees.at(i, default: "")
          if degree != "" { [, #degree] }
          let marks = units(a).map(u => aff-mark(all-units.position(x => x == u) + 1))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i,u) in all-units.enumerate() { [#super(aff-mark(i + 1)) #u]; parbreak() }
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
      for (k,title) in title-parts { part(k, title) }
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
      if has("bibliography") { render-bib(slot("bibliography"), size: if supplement {11pt}else{12pt}, leading: if supplement {7pt}else{15.6pt}, entry-spacing: if supplement {9pt}else{16.6pt}) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    part("supplementary-methods", "Supplementary Methods", fresh: true)
    part("supplementary-results", "Supplementary Results", fresh: true)
    if has("appendix") {
      pagebreak(weak: true)
      heading(numbering:none)[Supplementary Appendixes]
      slot("appendix")
      parbreak()
    }
    part("supplementary-figures-tables", "Supplementary Figures and Tables", fresh: true)
    part("supplementary-references", "References", fresh: true)
  }
  if mode == "figures-file" {
    part("figures", "Figures")
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    set page(paper: "a4", margin: (left: 17.9mm, right: 25.4mm, top: 25.4mm, bottom: 25.4mm), numbering: "1", number-align: bottom+right)
    set text(font: ("Calibri",)+latin-sans, size: 11pt)
    set par(leading: 7pt, spacing: 9pt, justify: true)
    if meta.title != "" { block(below: 9pt, text(weight: "bold", meta.title)) }
    if author-list.len() > 0 {
      for (i,a) in author-list.enumerate() {
        if i>0 { [, ] }
        a.name
        let marks=units(a).map(u=>aff-mark(all-units.position(x=>x==u)+1))
        if marks.len()>0 { super(marks.join(",")) }
      }
      parbreak()
      for (i,u) in all-units.enumerate() { text(size:10pt,[#super(str(i+1)) #u]); parbreak() }
      for a in author-list.filter(a=>a.at("email",default:"") not in ("",none)) {
        text(size:10.5pt,[*Corresponding author:* #a.name, #a.email])
        parbreak()
      }
      field("correspondence_address", [Address:])
    }
    if ("supplementary-methods","supplementary-results","appendix","supplementary-figures-tables","supplementary-references","body","bibliography","bib_manual").any(has) {
      outline(title: [Supplementary Materials - Index], depth: 1)
      if ("supplementary-methods","supplementary-results","appendix","supplementary-figures-tables").any(has) {
        print-supplement()
      } else {
        if has("body") { slot("body"); parbreak() }
        part("tables", "Tables")
        part("figures", "Figures")
        part("supplementary-references", "References", fresh: true)
      }
      print-references(fresh: not has("supplementary-references"), header: not has("supplementary-references"), supplement: true)
    }
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title(details: not is-main)
    print-abstract()
    print-keywords()
    part("introduction", "Introduction")
    part("methods", "Methods")
    part("results", "Results")
    if has("body") { slot("body"); parbreak() }
    part("discussion", "Discussion")
    print-references(fresh: false)
    part("tables", "Tables", fresh: false)
    part("figure-legends", "Figure legends", fresh: false)
    part("figures", if is-main and false { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: false)
    if not is-main { print-supplement() } else {
      if slots.at("supplementary-methods", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary Methods: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充方法需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充方法須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
      if slots.at("supplementary-results", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary Results: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充结果需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充結果須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
      if slots.at("supplementary-figures-tables", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary Figures and Tables: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充图表需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充圖表須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
      if slots.at("supplementary-references", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary references: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "补充参考文献需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "補充參考文獻須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
      if slots.at("appendix", default: none) not in (none, [], [ ], "") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
      }
    }
  }
}
