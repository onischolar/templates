#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots=if meta.is_blind {
    let out=slots
    for k in ("patient-public-involvement","dissemination","ethics","consent-publication","data-availability","competing-interests","transparency",) {out.insert(k,slots.at(k+"-blind",default:none))}
    out
  } else {slots}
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
  let is-title = false
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let degrees = str(get("author_degrees",default:"")).split(";")
  let part(k, title, allow:true) = {
    if allow and has(k) {
      let content = slot(k)
      let cs = content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k, title) = {
    let val=get(k,default:"")
    if val not in ("",none,[]) { [#strong(title) #val]; parbreak() }
  }
  let sections = ()
  let abs-parts = (("abstract-introduction", "Introduction"), ("abstract-background", "Background"), ("abstract-objective", "Objective"), ("abstract-methods", "Methods"), ("abstract-methods-and-analysis", "Methods and analysis"), ("abstract-measurements", "Measurements and Main Results"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"), ("abstract-conclusion", "Conclusion"),)
  let has-abstract = has("abstract") or abs-parts.any(x=>has(x.first()))
  let has-body = has("body") or ("introduction","methods","results","discussion","bibliography","tables","figures","appendix").any(has)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif,size:12pt,lang:"en",region: "GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent: 0pt, justify:false,leading:15.6pt,spacing:18pt)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:22pt,below:15.6pt,sticky:true)
  show heading.where(level:1): it => { upper(it) }
  show heading.where(level:2): set text(weight:"bold",style:"normal")
  show heading.where(level:3): set text(weight:"regular",style:"normal")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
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
  if mode == "supplement" {
    if meta.title != "" { block(below:12pt,text(size:14pt,weight:"bold",meta.title)) }
    part("appendix","Supplementary material")
    if has("appendix") and has("bibliography") {
      heading(numbering: none)[References]
      render-bib(slots.bibliography, size: 12pt, leading: 15.6pt, entry-spacing: 16pt)
    }
  } else {
  let paragraphs(c,art:false)=c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)) {out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])
  let references(c)={
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let table-chunk(i,c)={
    show figure.where(kind:table):f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<table-position>])}#f]
    c
    parbreak()
  }
  let place-tables(c)=context {
    let chunks=if has("tables") {paragraphs(slot("tables"),art:true).enumerate().map(((i,c))=>table-chunk(i,c))} else {()}
    let labels=query(<table-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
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
  if not is-title {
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
  part("key-known","What is already known on this topic")
  part("key-adds","What this study adds")
  part("key-implications","How this study might affect research, practice or policy")
  place-tables({
  part("introduction","Introduction")
  part("methods","Methods")
  part("patient-public-involvement","Patient and public involvement")
  part("dissemination","Dissemination to participants and related patient and public communities")
  part("results","Results")
  if has("body") { slot("body"); parbreak() }
  part("discussion","Discussion")
  })
  part("author-contributions","Author contributions",allow:named)
  part("funding","Funding",allow:named)
  part("competing-interests","Competing interests")
  part("ethics","Ethics approval and consent to participate")
  part("consent-publication","Consent for publication")
  part("data-availability","Availability of data and materials")
  part("transparency","Transparency statement")
  part("provenance","Provenance and peer review")
  part("acknowledgements","Acknowledgments",allow:named)
  if has("bibliography") {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16pt)
  }
  part("figure-legends","Figure legends")
  part("figures","Figures")
  if not is-main { part("appendix","Supplementary material") } else if has("appendix") {
      oni-export-notice("Appendix material: Submit this separately. Select “Separate supplementary material” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")
    }
  }
  }
}
