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
  let abstract-parts = (("abstract-background", "Background"), ("abstract-objectives", "Objectives"), ("abstract-patients-and-methods", "Patients and methods"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: none)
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
  show table.cell: set par(first-line-indent: 0pt, leading: 5pt, spacing: 7pt, justify: false)
  show table: set par.line(numbering: none)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  set par.line(numbering: n => text(size: 9pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true)
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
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
      field("correspondence_phone", [Telephone:])
      field("correspondence_fax", [Fax:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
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
      heading(numbering: none)[Synopsis]
      if has("abstract") { slot("abstract"); parbreak() }
      for (k,title) in abstract-parts {
        if has(k) { [#strong(title + ":") #slot(k)]; parbreak() }
      }
    }
  }
  let print-references(fresh: false, header: true) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(has)
  let print-supplement() = {
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    part("appendix", "Supplementary material")
    part("supplementary", "Supporting information")
    part("supplementary-references", "Supplementary references")
  }
  let defer-table(f) = context {
    let p = oni-parts(f)
    if p == none { return f }
    let n = f.counter.at(f.location()).first()
    [#metadata((body: p.body, title: p.title, translated: p.translated, note: p.note, number: numbering(f.numbering, n)))<jac-deferred-table>]
    align(left, [Table #numbering(f.numbering, n) follows the main text.])
  }
  let deferred-tables() = context {
    for item in query(<jac-deferred-table>).map(x => x.value) {
      pagebreak(weak: true)
      if item.number != none { block(width: 100%, above: 12pt, below: 5pt, sticky: true, [Table #item.number. #if item.title != none {item.title}]) }
      if item.at("translated", default: none) != none { block(width: 100%, sticky: true, below: 4pt, item.translated) }
      item.body
      if item.note != none { block(width: 100%, above: 5pt, item.note) }
    }
  }

  let artwork-file(kind)={
    set par.line(numbering:none)
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,quote,ref,list,enum,parbreak): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure:f=>context {
        if f.kind!=kind{return pdf.artifact([#metadata(none)])}
        let p=oni-parts(f)
        if p!=none {pdf.artifact([#metadata((body:p.body,title:p.title,number:p.number,translated:p.translated,note:p.note,footnotes:p.footnotes))<alt-art>])}
      }
      show table:t=>context if kind==table{pdf.artifact([#metadata((body:t,title:none,number:none,translated:none,note:none,footnotes:[]))<alt-art>])}
      for k in ("abstract","abstract-background","abstract-objectives","abstract-patients-and-methods","abstract-methods","abstract-results","abstract-conclusions","introduction","methods","results","body","discussion","tables","figures","figure-legends",) {if (kind==table or k not in ("tables","figure-legends")) {slots.at(k,default:[])}}
    }
    context for (i,p) in query(<alt-art>).map(x=>x.value).enumerate() {
      if i>0 {pagebreak(weak:true)}
      if kind==table and p.title!=none {block(width:100%,sticky:true,below:5pt)[#p.number. #p.title]}
      if kind==table{p.body}else{align(center,p.body);block(width:100%,[#p.number. #p.title]);alt-line(meaningful-alt(p.body,p.title))}
      if p.translated!=none {p.translated}
      if p.note!=none {p.note}
      p.footnotes
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file")
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "figures-file" {
    artwork-file(image)
  } else if mode == "tables-file" {
    artwork-file(table)
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 12pt, weight: "bold", meta.title)) }
    if supplied { print-supplement() }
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
    print-references(header: not has("supplementary-references"))
  } else if mode == "title-page" {
    print-title()
  } else {
    print-title()
    if has-abstract { pagebreak(weak: true) }
    print-abstract()
    print-keywords()
    {
      show figure.where(kind: table): set figure(alt: "Table follows the main text.")
      show figure.where(kind: table): f => defer-table(f)
      show table: t => [#metadata((body: t, title: none, note: none, number: none))<jac-deferred-table>]
      part("introduction", "Introduction")
      part("methods", "Materials and methods")
      part("results", "Results")
      if has("body") { slot("body"); parbreak() }
      part("discussion", "Discussion")
      part("acknowledgements", "Acknowledgements", allow: named)
      part("funding", "Funding", allow: named)
      part("transparency-declarations", "Transparency declarations")
      part("ai-disclosure", "Declaration of AI use")
      part("data-availability", "Data availability")
      if has("tables") { slot("tables") }
    }
    print-references(fresh: false)
    deferred-tables()
    part("figure-legends", "Figure legends", fresh: true)
    part("figures", "Figures", fresh: true)
    if not is-main { print-supplement() } else {
      if supplied {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", oni-export-notice("Supporting material: Submit this separately. Select “Separate supplementary material” under Export file to create it. For an independent reference list, create a separate supplement manuscript containing only that material and its references.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。 如需独立文献表，请新建补充材料稿件，仅放该部分及其参考文献。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。 如需獨立文獻表，請新增補充材料稿件，只放該部分及其參考文獻。")))
      }
    }
  }
}
