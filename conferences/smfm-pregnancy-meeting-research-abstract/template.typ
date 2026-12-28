#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "preview")
  let preview = mode == "preview"
  let named = preview and not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: 1in)
  set text(font: latin-sans, lang: "en", region: "US", size: 11pt)
  set par(justify: false, leading: 3.5pt, spacing: 5pt, first-line-indent: 0pt)
  set heading(numbering: none)
  show heading: set text(size: 11pt, weight: "bold")
  show heading: set block(above: 8pt, below: 4pt, sticky: true)
  show figure: set block(above: 8pt, below: 8pt)
  set figure(gap: 5pt)
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set text(size: 10pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  set table(align: left + top, inset: (x: 4pt, y: 3pt))
  show table.cell: set par(justify: false, leading: 3pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 9pt)
  show footnote.entry: set par(leading: 2pt, first-line-indent: 0pt)
  show footnote: it => if mode == "abstract-body" {h(0.25em); [(#it.body)]} else {it}
  show footnote.entry: it => if mode == "abstract-body" {none} else {it}
  set footnote.entry(separator: none) if mode == "abstract-body"
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if mode=="artwork"
  show footnote.entry: it=>if mode=="artwork"{[] }else{it}
  set math.equation(numbering: "(1)")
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
  if preview and has(meta.title) {
    block(width: 100%, below: 7pt, sticky: true, text(size: 13pt, weight: "bold", meta.title))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 4pt, {
      authors.map(a => {
        let marks = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, text(size: 10pt, orgs.enumerate().map(((i, u)) => [#super(str(i + 1)) #u]).join([; ])))
  }
  let sections = (
    (("abstract-background", "abstract-objective",), [Objective]),
    (("abstract-methods",), [Study Design]),
    (("abstract-results",), [Results]),
    (("abstract-conclusion", "abstract-conclusions",), [Conclusion]),
  )
  let refs() = {
    if has(s("bib_manual")) or has(s("bibliography")) {
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 10pt, leading: 3pt, entry-spacing: 3pt) }
      else { s("bib_manual") }
    }
  }
  let body() = {
    if has(s("abstract")) { s("abstract"); parbreak() }
    for (keys, title) in sections {
      if keys.any(k => has(s(k))) {
        if title != none { heading(numbering: none, outlined: false, title) }
        for k in keys {
          if has(s(k)) { s(k); parbreak() }
        }
      }
    }
    if has(s("body")) { s("body"); parbreak() }
    if has(s("ai-disclosure")) { s("ai-disclosure"); parbreak() }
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
  }else{
    if preview{body()}
    else{
      show figure.where(kind:image).or(figure.where(kind:table)):mark
      show table:t=>pdf.artifact(route(table))
      body()
    }
    if preview { refs() }
    else if has(s("bib_manual")) or has(s("bibliography")) {
      block(above:7pt)[The portal has no separate reference-list field. Choose Full preview to review the references.]
    }
    if preview{
      if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
      for k in ("figures","tables"){if has(s(k)){s(k);parbreak()}}
    }else{
      if has(s("figures")){route(image)}
      if has(s("tables")){route(table)}
    }
  }
  if mode == "abstract-body" and meta.keywords_list.len() > 0 {
    block(above: 7pt)[Enter the keywords in their separate submission field. Choose Full preview to see the keyword list.]
  }
  let extra = ("appendix", "supplementary").any(k => has(s(k)))
  if preview {
    if extra {
      heading(numbering: none, outlined: false)[Additional material (outside the abstract)]
      for k in ("appendix", "supplementary") {
        if has(s(k)) { s(k); parbreak() }
      }
    }
    if named and has(s("acknowledgements")) {
      heading(numbering: none, outlined: false)[Acknowledgements]
      s("acknowledgements")
    }
  } else if mode == "abstract-body" and extra {
    block(above: 7pt)[Additional material is outside the submission abstract. Choose Export mode → Full preview to review it.]
  }
}
