#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { (("ethics", meta.at("anonymous_ethics", default: "")), ("data-availability", meta.at("anonymous_data_availability", default: ""))).filter(x => x.last() != "").fold(slots, (acc, pair) => acc + ((pair.first()): text(pair.last()))) } else { slots }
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
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind

  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k, title, allow:true, level:1) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,level:level,title) }
      content
      parbreak()
    }
  }
  let method-notes(level: 2) = {
    part("ethics", "Ethics approval and consent to participate", level: level)
  }
  let method-titles = ([Methods], [METHODS], [Material and Methods], [Material and methods], [Materials and Methods], [Materials and methods], [Patients and Methods], [Patients and methods])
  let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
  let body = slot("body")
  let body-has-method = has("body") and body.at("children", default: (body,)).any(is-method)
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = (("funding", "Funding"), ("competing-interests", "Competing interests"), ("abbreviations", "Abbreviations"), ("trial-registration", "Trial registration"),)
  let abs-parts = (("abstract-background", "Background"), ("abstract-objective", "Objective"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","ethics","bibliography","tables","figures","appendix").any(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: ("Times New Roman",)+latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(style:"italic")
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular")
  show heading.where(level:5): set text(weight:"regular",style:"italic")
  show heading.where(level:6): set text(weight:"regular")
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  // In the text-only manuscript export, the numbered legend remains a meaningful
  // tagged placeholder for the source image submitted separately. Keep the original image
  // and its author's alternative text unchanged in complete review copies.
  show figure.where(kind:image): set figure(alt: "Legend for a separately supplied figure; the original image is intentionally omitted.") if is-main
  show figure.where(kind:image): it => context {
    let parts = if is-main { oni-parts(it) } else { none }
    if parts == none {
      if is-main and it.caption != none { it.caption; oni-export-notice("Source artwork is not included in the main manuscript. Select “Complete review copy (includes figures)” under Export file to view it. Upload the original image separately.", "正文不包含原始图片。请在“导出文件”中选择“完整核对稿（含图）”查看，并另行上传原图。", "正文不包含原始圖片。請在「匯出檔案」中選擇「完整核對稿（含圖）」檢視，並另行上傳原圖。") } else { it }
    } else {
      block(width: 100%, above: 8pt, below: 8pt, sticky: parts.body.func() == grid or parts.translated != none or parts.note != none, align(left, {
        if parts.number != none { parts.number }
        if parts.title != none {
          if parts.number != none { [. ] }
          parts.title
        } else { [ (image supplied separately)] }
      }))
      // Retain real panel text and labels for cross-references, omitting only images.
      if parts.body.func() == grid {
        show image: none
        show figure.where(kind: "oni-subfigure"): set figure(alt: "Legend for a separately supplied panel; the original panel image is omitted.")
        parts.body
      }
      if parts.translated != none { block(width: 100%, above: 0.35em, sticky: parts.note != none, align(left, parts.translated)) }
      if parts.note != none { block(width: 100%, above: 0.35em, align(left, text(size: 0.85em, parts.note))) }
      oni-export-notice("Source artwork is not included in the main manuscript. Select “Complete review copy (includes figures)” under Export file to view it. Upload the original image separately.", "正文不包含原始图片。请在“导出文件”中选择“完整核对稿（含图）”查看，并另行上传原图。", "正文不包含原始圖片。請在「匯出檔案」中選擇「完整核對稿（含圖）」檢視，並另行上傳原圖。")
      parts.footnotes
    }
  }
  if not is-main or named {
    {
      set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      if meta.title != "" { block(below:12pt,sticky:authors.len()>0,text(size:14pt,weight:"bold",meta.title)) }
      if authors.len()>0 {
        block(width:100%,below:12pt,{
          for (i,a) in authors.enumerate() {
            if i>0 { [, ] }
            a.name
            let deg=degrees.at(i,default:"")
            if deg!="" { [, #deg] }
            let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
            if marks.len()>0 { super(marks.join(",")) }
          }
        })
        for (i,u) in all-units.enumerate() { [#super(str(i+1)) #u]; parbreak() }
        let contacts=authors.filter(a=>a.at("corresponding",default:false))
        if contacts.len()==0 { let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none)); contacts=if eligible.len()>0 {(eligible.first(),)}else{()} }
        for a in contacts {
          [*Corresponding author:* #a.name]
          let email=a.at("email",default:"")
          if email not in ("",none) { [, #link("mailto:"+email,email)] }
          parbreak()
        }
      }
      if named {
        field("correspondence_address",[Correspondence address:])
        if has("correspondence") { slot("correspondence"); parbreak() }
        field("short_title",[Short title:])
        field("word_count",[Text word count:])
        field("abstract_word_count",[Abstract word count:])
      }
      if named { for (k,title) in sections { part(k,title) } }
    }
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  if named and has("author-contributions") {
    pagebreak(weak:true)
    set par(leading:2.4pt,spacing:2.4pt)
    part("author-contributions","Contributors’ Statement")
  }
  if is-title and named {
    set par(leading:2.4pt,spacing:2.4pt)
    part("acknowledgements", "Acknowledgments")
  }
  if not is-title {
  if (meta.title!="" or authors.len()>0) and (has-abstract or has-body) and not (is-main and true) { pagebreak(weak:true) }
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
    }
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  part("what-known","What's Known on This Subject")
  part("what-adds","What This Study Adds")
  if has-abstract and has-body { pagebreak(weak:true) }
  part("introduction","Introduction")
  part("methods","Methods")
  if has("methods") { method-notes() }
  part("results","Results")
  if has("body") {
    if body-has-method and not has("methods") {
      let method-level = none
      let inserted = false
      for el in body.at("children", default: (body,)) {
        if method-level != none and el.func() == heading and el.depth <= method-level and not inserted {
          method-notes(level: method-level + 1)
          inserted = true
        }
        el
        if is-method(el) and method-level == none { method-level = el.depth }
      }
      if method-level != none and not inserted { method-notes(level: method-level + 1) }
    } else { body }
    parbreak()
  }
  if not has("methods") and not body-has-method { method-notes(level: 1) }
  part("discussion","Discussion")
  part("data-availability","Availability of data and materials")
  {
    set par(leading:2.4pt,spacing:2.4pt)
    part("acknowledgements","Acknowledgments",allow:named)
  }
  if has("bibliography") {
    pagebreak(weak:true)
    set par(leading:2.4pt,spacing:2.4pt)
    set par.line(numbering:none)
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:2.4pt,entry-spacing:5pt)
  }
  if has("tables") { pagebreak(weak:true); part("tables","Tables") }
  if has("figure-legends") { pagebreak(weak:true); part("figure-legends","Figure legends") }
  if has("figures") { pagebreak(weak:true); part("figures","Figures") }
  if has("appendix") { pagebreak(weak:true); part("appendix","Supplementary material") }
  }
}
