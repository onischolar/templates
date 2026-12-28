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
  show: oni-figures
  let get(k, default: none) = meta.at(k, default: default)
  let slot(k) = (if meta.is_blind { (("data-availability", meta.at("anonymous_data_availability", default: "")),).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }).at(k, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let s(k)=slot(k)
  let has-value(v)=v not in (none,"",[],[ ],())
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
  let abstract-parts = (("abstract-background-aims", "Background & Aims"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  set document(title: meta.title, author: author-list.map(a => a.name))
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
  show figure.where(kind: table): set figure.caption(position: bottom)
  show figure.where(kind: image): set figure.caption(position: bottom)
  show figure.caption: it => block(width: 100%, sticky: it.position == top, align(left, it))
  show figure: set block(above: 18pt, below: 18pt)
  set table(align: left + top, inset: (x: 4pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt, justify: false)
  set math.equation(numbering: "(1)")
  show math.equation.where(block: true): set block(above: 16pt, below: 16pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  set footnote.entry(clearance: 18pt, gap: 5pt)
  set par.line(numbering: n => text(size: 8pt, str(n)), numbering-scope: "document", number-margin: left, number-align: right, number-clearance: 10pt) if get("line_numbers", default: true) and mode in ("review-copy","manuscript")
  show raw: set par.line(numbering: none)
  show figure: set par.line(numbering: none)
  show footnote.entry: set par.line(numbering: none)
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
      if has("abstract-conclusion") {[*Conclusions:* #slot("abstract-conclusion")];parbreak()}
      field("trial_registration", [Trial registration:])
    }
  }
  let print-references(fresh: false) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
    }
  }
  let print-supplement() = {
    part("appendix", "Supplementary material")
    part("supplementary", "Supporting information")
    part("supplementary-references", "Supplementary references")
  }
  let complete=mode=="review-copy"
  let art-data(f)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<art-item>])
  }
  let raw-data(t)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<art-item>])
  let draw(item,legend:false,proof:false)={
    let title=if item.n!=none and item.numbering!=none {block(width:100%,above:6pt,below:5pt,sticky:false,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
    if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
    if not proof {title}
    if item.kind==image and proof and item.n!=none {block(width:100%,below:5pt,[#item.supplement #numbering(item.numbering,item.n)])}
    if item.translated!=none and not proof {block(item.translated)}
    if item.note!=none and not proof {block(item.note)}
    if not proof and not legend {item.footnotes}
  }
  let separate-art(kind)={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak):_=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<art-source-note>])}
      show figure.where(kind:image).or(figure.where(kind:table)):art-data
      show table:raw-data
      for v in ("introduction","methods","body","results","discussion","limitations","conclusions").map(s).filter(has-value) {v}
      for v in ("tables","figures").map(s).filter(has-value) {v}
    }
    context for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if i>0 {pagebreak(weak:true)}
      draw(item)
    }
    if kind==image and has("figure-legends") {block(above:8pt,s("figure-legends"))}
  }
  show footnote.entry:e=>context if mode not in ("figures-file","tables-file") or not query(<art-source-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "figures-file" {
    separate-art(image)
  } else if mode == "tables-file" {
    separate-art(table)
  } else if mode in ("graphical-abstract","cover-letter","response-to-reviewers","highlights") {
    if mode=="graphical-abstract" {part("graphical-abstract","Graphical abstract")}
    else if mode=="cover-letter" {print-title();part("cover-letter","Cover letter")}
    else if mode=="highlights" {part("highlights","Highlights")}
    else {part("response-to-reviewers","Response to reviewers")}
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if ("appendix","supplementary","supplementary-references").any(has) { print-supplement() }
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
    print-references()
  } else if mode == "title-page" {
    print-title()
  } else {
    {
      show figure.where(kind:image):f=>{art-data(f);f}
      print-title()
    print-abstract()
    print-keywords()
    part("abbreviations", "Abbreviations")
    let body=slot("body")
    let parts=if has("body") {body.at("children",default:(body,))} else {()}
    let defs=(("introduction",[Introduction],([Introduction],[INTRODUCTION])),("methods",[Material & Methods],([Methods],[Material & Methods],[Materials and Methods])),("results",[Results],([Results],[RESULTS])),("discussion",[Discussion],([Discussion],[DISCUSSION])),("conclusions",[Conclusion],([Conclusion],[Conclusions])))
    let indices=defs.map(d=>parts.position(e=>e.func()==heading and e.depth==1 and e.body in d.at(2)))
    for i in range(2) {
      if indices.at(i)==none {part(defs.at(i).first(),defs.at(i).at(1))}
    }
    for (i,el) in parts.enumerate() {
      el
      if i in indices {
        let key=defs.at(indices.position(v=>v==i)).first()
        if has(key) {slot(key);parbreak()}
      }
    }
    for i in range(2,defs.len()) {
      if indices.at(i)==none {part(defs.at(i).first(),defs.at(i).at(1))}
    }
    part("ethics","Ethics approval",allow:named)
    part("consent","Informed consent",allow:named)
    part("limitations","Limitations")
    part("collaborators","Collaborators",allow:named)
    part("competing-interests", "Conflict of interest", allow: named)
    part("conflict-of-interest","Conflict of interest",allow:named)
    part("data-availability", "Data availability")
    part("acknowledgements", "Acknowledgement", allow: named)
    part("funding", "Funding Statement", allow: named)
    part("author-contributions", "Author Contribution", allow: named)
    part("credit","CRediT author contribution",allow:named)
    part("ai-disclosure", "AI disclosure")
    print-references(fresh: false)
    part("tables", "Tables", fresh: false)
    part("figures", "Figures", fresh: false)
    }
    context {
      let items=query(<art-item>).map(m=>m.value).filter(v=>v.kind==image)
      if items.len()>0 or has("figure-legends") {
        heading(numbering:none)[Figure legends]
        for item in items {draw(item,legend:true)}
        if has("figure-legends") {slot("figure-legends")}
      }
    }
    for (key,label) in (("graphical-abstract","Graphical abstract"),("cover-letter","Cover letter"),("response-to-reviewers","Response to reviewers"),("highlights","Highlights")) {
      if has(key) {
        if complete {part(key,label)}
        else if named {block(above:8pt)[#label is included automatically in Export file → #label.]}
      }
    }
    if not is-main { print-supplement() } else if ("appendix","supplementary","supplementary-references").any(has) {
      oni-export-notice("Appendix material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")
    }
  }
}
