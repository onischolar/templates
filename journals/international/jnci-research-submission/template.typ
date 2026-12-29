#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {
    let review-slots = slots
    for (original, anonymous) in (("data-availability", "anonymous-data-availability"), ("ethical-approval", "anonymous-ethical-approval")) {
      let _ = review-slots.remove(original, default: none)
      if anonymous in slots { review-slots.insert(original, slots.at(anonymous)) }
    }
    review-slots
  } else { slots }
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
  let degrees = str(get("author_degrees", default: "")).split(";")
  let part(k, title, level: 1, fresh: false, allow: true) = if allow and has(k) {
      if fresh { pagebreak(weak: true) }
      let item = slot(k)
      let children = item.fields().at("children", default: (item,))
      if not children.any(el => el.func() == heading and el.fields().at("depth", default: 0) == 1) {
        heading(level: level, numbering: none, title)
      }
      item
      parbreak()
  }
  let field(k, title) = {
    let val = get(k, default: "")
    if val not in ("", none, []) {
      [#strong(title) #val]
      parbreak()
    }
  }
  let abstract-parts = (("abstract-background", "Background"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"),)
  let has-abstract = has("abstract") or abstract-parts.any(x => has(x.first()))
  let has-main = ("body","introduction","methods","results","discussion","bibliography","figures","tables","appendix").any(has)
  set document(title: meta.title, author: author-list.map(a => a.name))
  set page(paper: "us-letter", margin: 1in, numbering: "1", number-align: bottom+right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 18.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 22.6pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level:3).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:6)):set text(weight:"regular")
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
  show figure.where(kind: image): set figure(alt: "Legend for a separately supplied figure; the source image is omitted.") if is-main
  show figure.where(kind: image): it => context {
    let parts = if is-main { oni-parts(it) } else { none }
    if parts == none { if is-main and it.caption != none { it.caption } else { it } } else {
      block(width: 100%, above: 8pt, below: 8pt, sticky:true, align(left, {
        if parts.number != none { parts.number }
        if parts.title != none {
          if parts.number != none { [. ] }
          parts.title
        } else { [ (image supplied separately)] }
      }))
      alt-line(meaningful-alt(parts.body,parts.title))
      if parts.body.func() == grid {
        show image: none
        show figure.where(kind: "oni-subfigure"): set figure(alt: "Legend for a separately supplied panel; the source image is omitted.")
        parts.body
      }
      if parts.translated != none { block(width: 100%, above: 0.35em, sticky: parts.note != none, align(left, parts.translated)) }
      if parts.note != none { block(width: 100%, above: 0.35em, align(left, text(size: 0.85em, parts.note))) }
      parts.footnotes
    }
  }
  let print-title() = {
    if meta.title != "" {
      block(width: 100%, below: 12pt, sticky: author-list.len() > 0,
        text(size: 14pt, weight: "bold", meta.title))
    }
    if author-list.len() > 0 {
      block(width:100%,below:12pt,author-list.enumerate().map(((i,a))=>{
        let degree=degrees.at(i,default:"")
        let marks=units(a).map(u=>str(all-units.position(x=>x==u)+1))
        [#a.name#if degree!=""{[, #degree]}#if marks.len()>0{super(marks.join(","))}]
      }).join([, ]))
      for (i,u) in all-units.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      let contact=author-list.find(a=>a.at("corresponding",default:false))
      if contact==none{contact=author-list.find(a=>a.at("email",default:"") not in ("",none))}
      if contact!=none{
        [*Corresponding author:* #contact.name]
        let email=contact.at("email",default:"")
        if email not in ("",none){[, #link("mailto:"+email,email)]}
        parbreak()
      }
    }
    if named {
      field("correspondence_address", [Correspondence address:])
      if has("correspondence") { slot("correspondence"); parbreak() }
      field("short_title", [Short title:])
      field("word_count", [Main text word count:])
      field("abstract_word_count", [Abstract word count:])
      part("equal-contributions","Equal contributions")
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
    if meta.keywords_list.len()>0{
      [*Keywords:* #meta.keywords_list.join("; ")]
      parbreak()
    }
  }
  let print-references(fresh: false) = if has("bibliography") or has("bib_manual") {
      if fresh { pagebreak(weak: true) }
      heading(numbering: none)[References]
      if has("bibliography") { render-bib(slot("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 16.6pt) }
      else { slot("bib_manual") }
  }
  let collect-tables(doc)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      if p==none{f;return}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((number:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jnci-table>])
      block(width:100%,align(center,[#f.supplement #n appears after References.]))
    }
    show table:t=>pdf.artifact([
      #metadata((number:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<jnci-table>
      #block(width:100%,[Unnumbered table appears after References.])
    ])
    doc
  }
  let replay(kind)=context for (i,p) in query(if kind==table{<jnci-table>}else{<alt-art>}).map(m=>m.value).enumerate(){
    if i>0 {pagebreak(weak:true)}
    if kind==table{
      if p.number!=none{block(width:100%,below:7pt,sticky:true,[#strong[#p.supplement #p.number.] #p.title])}
      if p.translated!=none{block(sticky:true,p.translated)}
      p.body
    }else{
      align(center,p.body)
      block(width:100%,[#p.number. #p.title])
      alt-line(meaningful-alt(p.body,p.title))
      if p.translated!=none{p.translated}
    }
    if p.note!=none {block(p.note)}
    p.footnotes
  }
  let main-body()={
    let keys=("introduction","methods","results","discussion")
    let labels=([Introduction],[Methods],[Results],[Discussion])
    let doc=slot("body")
    let nodes=if doc!=none{doc.at("children",default:(doc,))}else{()}
    let idx=labels.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])))))
    let done=()
    let emit(i,existing:false)={
      if existing {if has(keys.at(i)){slot(keys.at(i));parbreak()}}else{part(keys.at(i),labels.at(i))}
      if i==1{
        part("statistical-analysis","Statistical analysis",level:2)
        part("ethical-approval","Ethical approval",level:2)
      }
    }
    for (n,e) in nodes.enumerate(){
      if n in idx{
        let i=idx.position(v=>v==n)
        for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
        e
        emit(i,existing:true)
        if i==2 and e.body in ([Results and Discussion],[Results and discussion]) and idx.at(3)==none{if has("discussion"){slot("discussion");parbreak()};done.push(3)}
        done.push(i)
      }else{e}
    }
    for i in range(keys.len()){if i not in done{emit(i)}}
  }
  let figures-file()={
    {
      show:oni-figures
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,table,figure.where(kind:table)): _=>[]
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<alt-hidden-note>])}
      show figure.where(kind:image):f=>context {
        let p=oni-parts(f)
        if p!=none {pdf.artifact([#metadata((body:p.body,title:p.title,number:p.number,translated:p.translated,note:p.note,footnotes:p.footnotes))<alt-art>])}
      }
      pdf.artifact({for k in ("introduction","methods","results","body","discussion","conclusions","figures") {slots.at(k,default:[])}})
    }
    replay(image)
  }
  show footnote.entry:e=>context if mode!="figures-file" or not query(<alt-hidden-note>).any(m=>m.value==e.note.location()) {e}
  if mode == "figures-file" {
    figures-file()
  } else if mode == "tables-file" {
    part("tables", "Tables")
  } else if mode == "supplement" {
    if meta.title != "" { block(below: 12pt, text(size: 14pt, weight: "bold", meta.title)) }
    if has("appendix") { part("appendix","Supplementary material") }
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
    print-title()
    if (meta.title != "" or author-list.len() > 0) and (has-abstract or has-main) { pagebreak(weak: true) }
    print-abstract()
    if has-abstract and has-main { pagebreak(weak: true) }
    {
      set par(first-line-indent: 1em)
      if is-main{collect-tables(main-body())}else{main-body()}
    }
    part("data-availability", "Data availability")
    part("funding", "Funding", allow: named)
    part("competing-interests", "Conflict of interest", allow: named)
    part("acknowledgements", "Acknowledgments", allow: named)
    print-references(fresh: true)
    context if is-main and query(<jnci-table>).len()>0{pagebreak(weak:true);heading(numbering:none)[Tables];replay(table);if has("tables"){pagebreak(weak:true);slot("tables")}}
    else{part("tables","Tables",fresh:true)}
    part("figure-legends", "Figure legends", fresh: true)
    part("figures", if is-main { "Figure legends for separately uploaded files" } else { "Figures" }, fresh: true)
    if not is-main { part("appendix","Supplementary material") } else if has("appendix") {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", if meta.at("lang",default:"en") in ("zh-TW","zh-HK","zh-Hant"){[附錄須另行提交。]}else if meta.lang_code=="zh"{[附录需另交。]}else{[Appendix: Submit this separately.]}))
    }
  }
}
