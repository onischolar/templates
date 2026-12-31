#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind { ("ai-disclosure","ethics","data-availability").fold(slots, (out, key) => out + ((key): slots.at(key + "-blind", default: none))) } else { slots }
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let g(k, d: "") = meta.at(k, default: d)
  let has(c) = c not in (none, "", [], [ ], ())
  let mode = g("document_mode", d: "manuscript")
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let units(a) = a.at("affiliation_list", default: ()).map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  let mark(n) = numbering("a", n + 1)
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: bottom + right)
  set text(font: latin-serif, size: 12pt, lang: "en", region: "US", top-edge: 0.85em, bottom-edge: -0.15em)
  set par(first-line-indent: 0pt, justify: false, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 21pt, below: 15.6pt, sticky: true)
  show heading.where(level: 2): set text(style: "italic")
  show heading.where(level: 3): set text(style: "italic", weight: "regular")
  show heading.where(level: 4).or(heading.where(level: 5)).or(heading.where(level: 6)): set text(weight: "regular")
  set figure(numbering: "1", gap: 5pt)
  show figure.where(kind: image): set figure(supplement: [Figure])
  show figure.where(kind: table): set figure(supplement: [Table])
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: image): set figure.caption(position: bottom)
  set figure.caption(separator: [. ])
  show figure.caption: set block(width: 100%)
  show figure.caption: set align(left)
  show figure.caption: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  show figure.caption.where(position: top): set block(sticky: true, below: 4pt)
  show figure: set block(above: 12pt, below: 12pt)
  set table(align: left + top, inset: (x: 5pt, y: 5pt))
  show table.cell: set par(first-line-indent: 0pt, leading: 6pt, spacing: 6pt)
  set math.equation(numbering: "(1)")
  show footnote.entry: set text(size: 10pt)
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file","legend-file")
  show footnote.entry: set par(first-line-indent: 0pt, leading: 5pt, spacing: 5pt)
  let section(k, title, fresh: false) = {
    if has(s(k)) {
      if fresh { pagebreak(weak: true) }
      let item = s(k)
      let pieces = item.at("children", default: (item,))
      if not pieces.any(el => el.func() == heading and el.at("depth", default: 1) == 1) { heading(numbering: none, title) }
      item
      parbreak()
    }
  }
  let title-line() = {
    if has(meta.title) { block(width: 100%, below: 16pt, sticky: true, text(size: 14pt, weight: "bold", meta.title)) }
  }
  let title-page() = {
    title-line()
    if authors.len() > 0 {
      block(width: 100%, below: 10pt, {
        for (i, a) in authors.enumerate() {
          if i > 0 { [, ] }
          a.name
          let marks = units(a).map(u => mark(orgs.position(x => x == u)))
          if marks.len() > 0 { super(marks.join(",")) }
        }
      })
      for (i, u) in orgs.enumerate() { block(width: 100%, [#super(mark(i)) #u]) }
      for a in authors.filter(a => a.at("corresponding", default: false)) {
        [*Corresponding author:* #a.name]
        if has(a.at("email", default: "")) { [, #link("mailto:" + a.email, a.email)] }
        parbreak()
      }
    }
    if named {
      if has(g("correspondence_address")) { [*Address:* #g("correspondence_address")]; parbreak() }
      if has(s("correspondence")) { s("correspondence"); parbreak() }
    }
  }
  let print-abstract() = {
    let pairs = (("abstract-objective", "Objectives"), ("abstract-methods", "Methods"), ("abstract-results", "Results"), ("abstract-conclusions", "Conclusions"))
    if has(s("abstract")) or pairs.any(p => has(s(p.first()))) {
      heading(numbering: none)[Abstract]
      if has(s("abstract")) { s("abstract"); parbreak() }
      for (k, title) in pairs {
        if has(s(k)) { [*#title:* #s(k)]; parbreak() }
      }
    }
    
    if meta.keywords_list.len() > 0 { block(width: 100%, above: 12pt, [*Keywords:* #meta.keywords_list.join("; ")]) }
  }
  let print-body() = {
    section("introduction", [Introduction])
    section("methods", [Materials and Methods])
    section("results", [Results])
    if has(s("body")) { s("body"); parbreak() }
    section("discussion", [Discussion])
    section("conclusions", [Conclusions])
    if named { section("acknowledgements", [Acknowledgements]); section("author-contributions", [Author contributions]) }
    section("data-availability", [Data availability])
    section("ai-disclosure", [Declaration of generative AI use])
    section(if named{"competing-interests"}else{"anonymous-competing-interests"}, [Conflict of Interest])
    if named { section("funding", [Funding Source]) }
    section("ethics", [Ethical Approval])
  }
  let refs(fresh: false, header: true) = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      if fresh { pagebreak(weak: true) }
      if header { heading(numbering: none)[References] }
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let supplied = ("appendix", "supplementary", "supplementary-references").any(k => has(s(k)))
  let supplement-content() = {
    set heading(numbering: "A.1")
    counter(heading).update(0)
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    show figure.where(kind: image): set figure(numbering: "S1")
    show figure.where(kind: table): set figure(numbering: "S1")
    section("appendix", [Supplementary material])
    section("supplementary", [Supporting information])
    section("supplementary-references", [Supplementary references])
  }

  let combined()={print-body();s("tables");s("figures")}
  let mark-art(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,number:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<journal-artwork>])
    if mode in ("manuscript","complete"){
      block(width:100%,above:8pt,below:8pt,align(left,if f.kind==image{[Figure #n is supplied separately. Choose Figure proof and Figure captions file.]}else{[Table #n is supplied separately. Choose Tables file.]}))
    }
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)): f=>mark-art(f)
    show table:t=>pdf.artifact([
      #metadata((kind:table,number:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<journal-artwork>
      #if not source-only{block(width:100%,above:8pt,align(left,[Unnumbered table is supplied separately. Choose Tables file.]))}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<journal-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<journal-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<journal-inline-note>).any(m=>m.value==e.note.location()) and not query(<journal-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legend:false,proof:false)=context{
    let items=query(<journal-artwork>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,item) in items.enumerate(){
      if not legend and (kind==table or proof) and (i>0 or mode in ("manuscript","complete")){pagebreak(weak:true)}
      let label=if item.number==none{none}else{[#item.supplement #item.number. ]}
      let cap=block(width:100%,sticky:kind==table,above:8pt,below:5pt,align(left,[#label#if item.title!=none{item.title}]))
      if kind==table{
        cap
        if item.translated!=none{block(width:100%,sticky:true,below:4pt,item.translated)}
        counter("journal-table-note").update(0)
        context{
          {show footnote:f=>{
            counter("journal-table-note").step()
            context{let mark=numbering("a",counter("journal-table-note").get().first())
              [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<journal-table-note>]}
          };item.body}
          if item.note!=none{block(width:100%,above:5pt,item.note)}
          context for entry in query(<journal-table-note>).filter(m=>m.value.table==i){
            block(width:100%,above:4pt,[#super(entry.value.mark) #entry.value.body])
          }
        }
        item.footnotes
      }else if legend{
        cap
        if item.translated!=none{parbreak();item.translated}
        if item.note!=none{parbreak();item.note}
        
        item.footnotes;parbreak()
      }else{
        if proof and label!=none{block(width:100%,sticky:true,below:5pt,label)}
        align(center,item.body)
      }
    }
  }
  let legends()=context{
    if query(<journal-artwork>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      if mode!="legend-file"{pagebreak(weak:true)}
      heading(numbering:none,[Figure legends])
      replay(image,legend:true)
      parbreak();s("figure-legends");parbreak()
    }
  }

  if mode=="supplement"{
    title-line()
    if supplied{supplement-content()}
    else{if has(s("body")){s("body");parbreak()};section("tables",[Tables]);section("figures",[Figures])}
    refs(header:not has(s("supplementary-references")))
  }
  else if mode in ("figures-file","tables-file","legend-file"){
    capture(combined(),source-only:true)
    if mode=="figures-file"{replay(image,proof:true)}
    else if mode=="tables-file"{replay(table,proof:true)}
    else{legends()}
  }
  else if mode=="highlights-file"{section("highlights",[Highlights])}
  else if mode=="graphical-abstract-file"{show figure.where(kind:image):set figure(numbering:none);section("graphical-abstract",[Graphical abstract])}
  else{
    title-page()
    if ("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))) or meta.keywords_list.len()>0{parbreak();print-abstract()}
    capture(combined())
    refs(fresh:true)
    if mode=="manuscript"{
      context if query(<journal-artwork>).any(m=>m.value.kind==table){block(width:100%,above:8pt,[Tables are supplied separately. Choose Tables file.])}
      context if query(<journal-artwork>).any(m=>m.value.kind==image) or has(s("figure-legends")){block(width:100%,above:8pt,[Figure captions and original figures are supplied separately. Choose Figure captions file and Figure proof.])}
      if has(s("highlights")){block(width:100%,above:8pt,[Highlights are submitted separately. Choose Highlights file.])}
      if has(s("graphical-abstract")){block(width:100%,above:8pt,[Graphical abstract is submitted separately. Choose Graphical abstract.])}
      if supplied{block(width:100%,above:10pt,[Supporting information is submitted separately. Choose Supplementary material. For an independently numbered reference list, create a separate supplement manuscript.])}
    }
    else{
      replay(table)
      legends()
      replay(image,proof:true)
      if supplied{pagebreak(weak:true);supplement-content()}
      section("highlights",[Highlights],fresh:true)
      {show figure.where(kind:image):set figure(numbering:none);section("graphical-abstract",[Graphical abstract],fresh:true)}
    }
  }
}
