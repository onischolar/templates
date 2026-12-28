#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots={
    let out=slots
    for (k,safe) in (("data-availability","data-availability-blind"), ("ethics","ethics-blind"),) {
      let v=slots.at(safe,default:none)
      if meta.is_blind {out.insert(k,v)}
      else if slots.at(k,default:none) in (none,[],[ ]) and v not in (none,[],[ ]) {out.insert(k,v)}
    }
    out
  }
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
    if has("ethics") { slot("ethics"); parbreak() }
    if has("trial-registration") { [*Trial registration:* #slot("trial-registration")]; parbreak() }
  }
  let method-titles = ([Methods], [METHODS], [Material and Methods], [Material and methods], [Materials and Methods], [Materials and methods], [Patients and Methods], [Patients and methods])
  let is-method(el) = el.func() == heading and el.at("body", default: none) in method-titles
  let body = slot("body")
  let body-has-method = has("body") and body.at("children", default: (body,)).any(is-method)
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = (("trial-registration", "Trial registration"), ("prior-presentations", "Prior presentations"), ("acknowledgements", "Acknowledgments"), ("funding", "Funding"), ("competing-interests", "Competing interests"), ("abbreviations", "Abbreviations"),)
  let abs-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","ethics","bibliography","tables","figures","appendix").any(has)
  set document(title:if meta.title=="" { "Untitled manuscript" } else { meta.title },author:authors.map(a=>a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: top+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "US",top-edge:1em,bottom-edge:0pt)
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
  show figure.where(kind:image).or(figure.where(kind:table)): set figure(alt: "Legend for a separately supplied figure; the original image is intentionally omitted.") if is-main
  show figure.where(kind:image).or(figure.where(kind:table)): it => context {
    let parts = if is-main { oni-parts(it) } else { none }
    if parts == none { it } else {
      block(width: 100%, above: 8pt, below: 8pt, {
        set align(left)
        if parts.number != none { parts.number }
        if parts.title != none {
          if parts.number != none { [. ] }
          parts.title
        } else { [ (image supplied separately)] }
      })
      if parts.translated != none { parts.translated }
      if parts.note != none { parts.note }
      if it.kind==table { oni-export-notice("The editable table is supplied separately. Select Separate tables to review it.", "可编辑表格需另交，请从独立表格导出核对。", "可編輯表格須另行提交，請從獨立表格匯出核對。") } else { oni-export-notice("Source artwork is not included in the main manuscript. Select “Complete review copy (includes figures)” under Export file to view it. Upload the original image separately.", "正文不包含原始图片。请在“导出文件”中选择“完整核对稿（含图）”查看，并另行上传原图。", "正文不包含原始圖片。請在「匯出檔案」中選擇「完整核對稿（含圖）」檢視，並另行上傳原圖。") }
      parts.footnotes
    }
  }
  show table: t => if is-main { pdf.artifact([Unnumbered table — see Separate tables for the complete table.]) } else { t }
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18pt,below:18pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:16pt,below:16pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:18pt,gap:5pt)
  let print-references(fresh: false, header: true) = {
    if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has("bibliography") { render-bib(slot("bibliography"), size:12pt,leading:15.6pt,entry-spacing:16pt) }
      else { slot("bib_manual") }
    }
  }
  let art-kind = if mode == "tables-file" { table } else { image }
  set footnote.entry(separator: none) if mode in ("figures-file", "tables-file")
  show footnote.entry: e => context if mode not in ("figures-file", "tables-file") or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let art-proof() = {
    {
      show figure.where(kind: image).or(figure.where(kind: table)): f => context {
        let p = oni-parts(f)
        if f.kind == art-kind {
          pdf.artifact([#metadata((n: if f.numbering == none { none } else { numbering(f.numbering, ..f.counter.at(f.location())) }, supplement: f.supplement, body: if p == none { f.body } else { p.body }, title: if p == none { if f.caption == none { none } else { f.caption.body } } else { p.title }, translated: if p == none { none } else { p.translated }, note: if p == none { none } else { p.note }, footnotes: if p == none { none } else { p.footnotes }))<proof-art>])
        }
      }
      show image: it => if art-kind == image { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show table: it => if art-kind == table { pdf.artifact([#metadata((n: none, supplement: none, body: it, title: none, translated: none, note: none, footnotes: none))<proof-art>]) }
      show selector(text).or(heading, math.equation, raw, ref, list, enum, parbreak, quote, line, rect): none
      show footnote: f => context { pdf.artifact([#metadata(f.location())<proof-source-note>]) }
      pdf.artifact(for k in ("trial-registration", "prior-presentations", "acknowledgements", "funding", "competing-interests", "abbreviations", "abstract", "abstract-background", "abstract-methods", "abstract-results", "abstract-conclusions", "introduction", "methods", "results", "body", "discussion", "ethics", "data-availability", "author-contributions", "figure-legends", "tables", "figures") { if has(k) and (not meta.is_blind or k not in ("acknowledgements", "author-contributions", "competing-interests", "data-availability", "ethics", "funding", "prior-presentations")) { slot(k) } })
    }
    context {
      let items = query(<proof-art>).map(m => m.value)
      if items.len() > 0 { heading(numbering: none, if art-kind == image { [Figures] } else { [Tables] }) }
      for item in items {
        let cap = if item.n != none or item.title != none { block(width: 100%, sticky: art-kind == table, above: 5pt, below: 5pt, [#if item.n != none { [#item.supplement #item.n. ] }#item.title]) }
        if art-kind == table { cap }
        if art-kind == image { align(center,item.body) } else { item.body }
        if art-kind == image { cap }
        for c in (item.translated,item.note) { if c != none { block(width: 100%, c) } }
        item.footnotes
        parbreak()
      }
      if items.len() == 0 and (art-kind == table or not has("figure-legends")) { [No #if art-kind == table { [tables] } else { [figures] } are present in the main manuscript.] }
    }
    if art-kind == image { {show figure.where(kind: image).or(figure.where(kind: table), table, image): none; part("figure-legends", "Figure legends")} }
    if has("appendix") { [Appendix material remains in the complete checking copy or supplementary material export, as applicable.] }
  }
  if mode == "figures-file" {
    art-proof()
  } else if mode == "tables-file" {
    art-proof()
  } else if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    if has("appendix") { part("appendix","Supplementary material") }
    else {
      if has("body") { slot("body"); parbreak() }
      part("tables", "Tables")
      part("figures", "Figures")
    }
    print-references()
  } else {
  if not is-main or not false {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
            if a.at("corresponding",default:false) { super("*") }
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
        field("introduction_words",[Introduction words:])
        field("discussion_words",[Discussion words:])
        field("figure_count",[Figures:])
        field("table_count",[Tables:])
        field("appendix_count",[Appendices:])
        field("supplement_count",[Supplementary files:])
        field("correspondence_phone",[Telephone:])
      }
      if named { for (k,title) in sections { part(k,title) } }
    }
  } else {
    if meta.title!="" { block(below:12pt, text(size:14pt,weight:"bold",meta.title)) }
  }
  {
  if (meta.title!="" or authors.len()>0) and (has-abstract or has-body) and not (is-main and false) { pagebreak(weak:true) }
  if has-abstract {
    {
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      heading(numbering:none)[Abstract]
      if has("abstract") { slot("abstract"); parbreak() }
      for (key,title) in abs-parts {
        if has(key) { [#strong(title) #slot(key)]; parbreak() }
      }
    }
  }
  if meta.keywords_list.len()>0 { [*Keywords:* #meta.keywords_list.join(", ")]; parbreak() }
  if has-abstract and has-body { pagebreak(weak:true) }
  {
    show heading.where(level:1): it => { pagebreak(weak:true); it }
  part("introduction","Introduction")
  if has("methods") {
    let methods = slot("methods")
    let children = methods.at("children", default: (methods,))
    if children.any(is-method) {
      let inserted = false
      for el in children {
        el
        if is-method(el) and not inserted { method-notes(); inserted = true }
      }
    } else {
      heading(numbering: none)[Materials and Methods]
      method-notes()
      methods
    }
    parbreak()
  }
  part("results","Results")
  if has("body") {
    if body-has-method and not has("methods") {
      let inserted = false
      for el in body.at("children", default: (body,)) {
        el
        if is-method(el) and not inserted { method-notes(); inserted = true }
      }
    } else { body }
    parbreak()
  }
  if not has("methods") and not body-has-method { method-notes(level: 1) }
  part("discussion","Discussion")
  }
  part("data-availability","Availability of data and materials")
  part("author-contributions","Author contributions",allow:named)
  print-references(fresh: true)
  if has("figure-legends") { pagebreak(weak:true); part("figure-legends","Figure legends") }
  part("tables",if is-main { "Captions for separate tables" } else { "Tables" })
  part("figures",if is-main { "Figure legends for separate images" } else { "Figures" })
  if not is-main { part("appendix","Supplementary material") } else if has("appendix") {
      oni-export-notice("Appendix material: Submit this separately. Select “Supplementary materials (separate file)” under Export file to create it.", "附录需另交。请在“导出文件”中选择“补充材料（单独文件）”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「補充材料（單獨檔案）」產生檔案。")
    }
  }
  }
}
