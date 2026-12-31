#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "preview")
  let preview = mode == "preview"
  let named = preview and not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let degrees = meta.at("author_degrees",default:"").split(";")
  let units(a) = a.affiliation_list.map(u => u.name).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 25mm)
  set text(font: latin-sans, lang: "en", size: 11pt, top-edge: 1em, bottom-edge: 0pt)
  set par(leading: 3pt, spacing: 6pt, justify: false, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 8pt, below: 4pt, sticky: true)
  show figure: set block(above: 8pt, below: 8pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 3pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if mode=="artwork"
  show footnote.entry: it=>if mode=="artwork"{[] }else{it}
  set math.equation(numbering: "(1)")
  let field(title, value) = {
    if has(value) {
      heading(numbering: none, outlined: false, title)
      value
      parbreak()
    }
  }
  if preview and has(meta.title) {
    block(width: 100%, below: 8pt, sticky: true, text(size: 14pt, weight: "bold", meta.title))
  }
  if named and authors.len() > 0 {
    for (i,a) in authors.enumerate() {
      let degree = degrees.at(i,default:"")
      let marks = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
      [#a.name#if has(degree) { [, #degree] }#if has(marks) { super(marks) }#if has(a.at("email",default:"")) { [, #a.email] }]
      parbreak()
    }
    if orgs.len()>0 {
      orgs.enumerate().map(((i,u)) => [#super(str(i + 1)) #u]).join([; ])
      parbreak()
    }
  }
  if preview { block(above:10pt,inset:5pt,stroke:0.5pt)[*Submission limits:* Title and abstract body: at most 2,300 characters excluding spaces. One table or image, separately uploaded. Enter 2–3 learning objectives in their own portal field.] }
  let sections = (
    (("abstract-background", "abstract-objective",), [Introduction]), 
    (("abstract-methods",), [Methods]), 
    (("abstract-results",), [Results]), 
    (("abstract-conclusions", "abstract-conclusion",), [Conclusions]), 
  )
  let labels(k, n: none) = {
    let zh = meta.at("lang_code",default:"en") == "zh"
    let tw = meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant")
    let name = if k == table {if zh{[表]}else{[Table]}} else {if tw{[圖]}else if zh{[图]}else{[Figure]}}
    [#name#if n != none{[ #n]}]
  }
  let route(k,n:none,title:none) = {
    let zh = meta.at("lang_code",default:"en") == "zh"
    let tw = meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant")
    block(width:100%,above:5pt,below:5pt,[
      #labels(k,n:n): #if tw{[另行上傳，請選擇「獨立圖表 PDF」匯出。]}else if zh{[另行上传，请选择「独立图表 PDF」导出。]}else{[Upload separately. Select “Figures and tables PDF” to export it.]}
      #if has(title){parbreak();title}
    ])
  }
  let body()={
  if has(s("abstract")) { s("abstract"); parbreak() }
  for (keys,title) in sections {
    if keys.any(k => has(s(k))) {
      field(title, keys.filter(k => has(s(k))).map(s).join(parbreak()))
    }
  }
  if has(s("body")) { s("body"); parbreak() }
  if has(s("ai-disclosure")) { field([AI disclosure],s("ai-disclosure")) }
  }
  let label-of(f)=if f.numbering==none{none}else{numbering(f.numbering,f.counter.at(f.location()).first())}
  let mark(f)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=label-of(f)
    pdf.artifact(route(f.kind,n:n,title:p.title))
  }
  let record(f)=context {
    let p=oni-parts(f)
    if p!=none{
      pdf.artifact([#metadata((kind:f.kind,n:label-of(f),supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<abstract-graphic>])
    }
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<abstract-graphic>])
  if mode=="artwork"{
    if has(meta.title){heading(numbering:none,outlined:false,meta.title)}
    {
      show text:_=>[]
      show raw:_=>[]
      show line:_=>[]
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show ref:_=>[]
      show figure.where(kind:image).or(figure.where(kind:table)):record
      show table:raw-record
      body()
      for k in ("figures","tables"){if has(s(k)){s(k)}}
    }
    context{
      let note-count=counter("display-note")
      for (i,item) in query(<abstract-graphic>).map(x=>x.value).enumerate(){
        {
          show footnote: f=>{
            note-count.step()
            context{let n=note-count.get().first();super(str(n));[#metadata((item:i,n:n,body:f.body))<display-note>]}
          }
        let cap()=if has(item.title){block(width:100%,sticky:item.kind==table,below:5pt,[#strong(labels(item.kind,n:item.n)). #item.title])}
        if item.kind==table{cap()}
        item.body
        if item.kind==image{v(5pt);cap()}
        if has(item.translated){item.translated}
        if has(item.note){item.note}
        if has(item.footnotes){item.footnotes}
        }
        context{for note in query(<display-note>).map(e=>e.value).filter(e=>e.item==i){block(width:100%,above:3pt,[#super(str(note.n)) #note.body])}}
        parbreak()
      }
    }
    context if query(<abstract-graphic>).len()>1{block(above:7pt)[Submission limit: 1 figure or table element(s). All supplied content is retained here for review.]}
    return
  }
  if preview{
    body()
    for k in ("figures","tables"){if has(s(k)){s(k);parbreak()}}
  }else{
    {
      show figure.where(kind:image).or(figure.where(kind:table)):mark
      show table:t=>pdf.artifact(route(table))
      body()
    }
    if has(s("figures")){route(image)}
    if has(s("tables")){route(table)}
  }
  if preview {
    if meta.keywords_list.len()>0 { field([Keywords],meta.keywords_list.join("; ")) }
    field([Learning objectives],meta.at("learning_objectives",default:""))
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading[References (outside submission text)]
      if has(s("bibliography")) { render-bib(s("bibliography"),size:10pt,leading:3pt,entry-spacing:3pt) }
      else { s("bib_manual") }
    }
    if named {
      field([Funding],s("funding"))
      field([Acknowledgements],s("acknowledgements"))
    }
    for k in ("appendix","supplementary") {
      if has(s(k)) { field([Additional material (outside the abstract)],s(k)) }
    }
  } else {
    if has(s("bibliography")) or has(s("bib_manual")) { block(above:7pt)[This regular research abstract has no separate reference-list field; Team Science and trials have different requirements. Choose Full preview to review the references.] }
    if ("appendix","supplementary").any(k=>has(s(k))) { block(above:7pt)[Additional material is outside the submission abstract. Choose Full preview to review it.] }
    if meta.keywords_list.len()>0 { block(above:7pt)[Enter keywords in the appropriate portal field if requested; the full list is in Full preview.] }
    if has(meta.at("learning_objectives",default:"")) { block(above:7pt)[Enter learning objectives in their separate portal field. Choose Full preview to see them.] }
    if not meta.is_blind and (has(s("funding")) or has(s("acknowledgements"))) { block(above:7pt)[Funding and acknowledgements are outside the submitted abstract text. Choose Full preview to review them.] }
  }
}
