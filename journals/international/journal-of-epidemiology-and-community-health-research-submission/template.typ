#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  set footnote.entry(separator:none) if mode in ("artwork",)
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, lang: "en", size: 12pt)
  set par(justify: false, first-line-indent: 0pt, leading: 15.6pt, spacing: 15.6pt)
  set heading(numbering: none)
  show heading: set text(size: 12pt, weight: "bold")
  show heading: set block(above: 17pt, below: 10pt, sticky: true)
  show heading.where(level:1): it => upper(it)
  show heading.where(level: 3): set text(style: "normal", weight: "regular")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  set figure(gap: 6pt)
  show figure: set block(above: 10pt, below: 10pt)
  show figure.caption: set align(left)
  show figure.caption: set block(width: 100%)
  show figure.caption.where(position: top): set block(sticky: true, below: 5pt)
  set table(align: left + top, inset: (x: 5pt, y: 4pt))
  show table.cell: set par(justify: false, leading: 5pt, first-line-indent: 0pt)
  show footnote.entry: set text(size: 10pt)
  show footnote.entry: set par(leading: 4pt, first-line-indent: 0pt)
  set math.equation(numbering: "(1)")
  let capture-art(body) = {
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=counter(figure.where(kind:image)).at(f.location()).first()
      pdf.artifact([#metadata((title:p.title,translated:p.translated,note:p.note,n:n,numbering:f.numbering,supplement:f.supplement,footnotes:p.footnotes))<submission-art>])
      [Figure #numbering(f.numbering,n) is submitted separately. Select Export mode → Separate artwork.]
    }
    body
  }
  let replay-art()=context{
    for item in query(<submission-art>).map(x=>x.value){
      block(width:100%,below:5pt,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}])
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
      item.footnotes
    }
  }
  let field(label, value, level: 1) = {
    if has(value) {
      heading(level: level, numbering: none, outlined: false, label)
      value
      parbreak()
    }
  }
  let pair(label, value) = {
    if has(value) { [*#label:* #value]; parbreak() }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering: none, outlined: false)[References]
      if has(s("bibliography")) { render-bib(s("bibliography"), size: 12pt, leading: 15.6pt, entry-spacing: 15.6pt) }
      else { s("bib_manual") }
    }
  }
  let title-page() = {
    if has(meta.title) { block(width: 100%, sticky: true, below: 12pt, text(size: 16pt, weight: "bold", meta.title)) }
    let degrees = meta.at("author_degrees", default: "").split(";")
    let jobtitles = meta.at("author_titles", default: "").split(";")
      for (i, a) in authors.enumerate() {
        let tags = units(a).map(u => str(orgs.position(v => v == u) + 1)).join(",")
        [#a.name#if has(degrees.at(i,default:"")) { [, #degrees.at(i,default:"")] }#if has(tags) { super(tags) }]
        if has(jobtitles.at(i,default:"")) { [, #jobtitles.at(i,default:"")] }
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i + 1)) #u]; parbreak() }
      for a in authors.filter(a => a.at("corresponding", default:false)) {
        pair([Correspondence], [#a.name#if has(a.at("email", default:"")) { [, #a.email] }])
      }
      pair([ORCID], authors.filter(a => has(a.at("orcid", default:""))).map(a => [#a.name: #a.orcid]).join([; ]))
    if named {
      for (k,l) in (("correspondence_address",[Address]),("correspondence_phone",[Telephone]),("running_title",[Running title]),("word_count",[Word count]),("abstract_word_count",[Abstract word count]),("figure_table_count",[Figures and tables])) {
        pair(l, meta.at(k, default:""))
      }
    }
  }
  let abstract-block() = {
    let parts = ((("abstract-background","abstract-objective"),[Background]), (("abstract-methods",),[Methods]), (("abstract-results",),[Results]), (("abstract-conclusions","abstract-conclusion"),[Conclusion]))
    if has(s("abstract")) or parts.any(((ks,l))=>ks.any(k=>has(s(k)))) {
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")) {s("abstract");parbreak()}
      for (ks,l) in parts {pair(l,ks.filter(k=>has(s(k))).map(s).join([ ]))}
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let impact-box() = {
    let items=(("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-implications",[How this study might affect research, practice or policy]))
    if items.any(((k,l))=>has(s(k))) {
      block(width:100%,stroke:.6pt,inset:9pt,above:12pt,below:14pt,{
        for (k,l) in items {pair(l,s(k))}
      })
    }
  }
  let method-notes(level: 2) = {
    field([Ethical approval], s("ethics"), level: level)
    field([Consent], s("consent"), level: level)
    field([Patient and public involvement], s("patient-public-involvement"),level:level)
  }
  let table-groups(c,artwork:false)=if c in (none,[],[ ]) {()} else {
    let out=c.at("children",default:(c,)).fold(([],),(arr,el)=>if el.func()==parbreak{arr+([],)}else if artwork and (el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())){arr+(el,[])}else{arr.slice(0,-1)+(arr.last()+el,)})
    out.filter(c=>c!=[])
  }
  let table-refs(c)=if c.func()==ref {(c.target,)}
    else if c.has("children") {c.children.map(table-refs).flatten()}
    else if c.has("body") {table-refs(c.body)}
    else if c.has("child") {table-refs(c.child)}
    else {()}
  let place-tables(body)=context {
    let chunks=table-groups(s("tables"),artwork:true)
    let paras=table-groups(body)
    let located=query(<inline-table-position>).map(m=>m.value)
    let first=chunks.enumerate().map(((i,c))=>paras.position(p=>located.any(m=>m.index==i and m.target in table-refs(p) and located.filter(v=>v.target==m.target).len()==1)))
    let put(i)={
      show figure.where(kind:table):f=>context{
        if f.has("label") {pdf.artifact([#metadata((index:i,target:f.label))<inline-table-position>])}
        f
      }
      chunks.at(i)
      parbreak()
    }
    for (i,paragraph) in paras.enumerate() {
      paragraph
      parbreak()
      for j in range(chunks.len()).filter(j=>first.at(j)==i) {put(j)}
    }
    for j in range(chunks.len()).filter(j=>first.at(j)==none) {put(j)}
  }
  let print-body() = {
    let contents=s("body")
    let titles=([Methods],[METHODS],[Method],[Materials and Methods],[Materials and methods],[Design and methods],[Methods/Methodology],[Methodology])
    let pieces=if has(contents){contents.at("children",default:(contents,))}else{()}
    let i=pieces.position(el=>el.func()==heading and el.at("body",default:none) in titles)
    field([Introduction],s("introduction"))
    field([Methods],s("methods"))
    if has(s("methods")){method-notes()}
    if i!=none and not has(s("methods")) {
      let depth=pieces.at(i).depth
      let tail=pieces.slice(i+1).position(el=>el.func()==heading and el.depth<=depth)
      let stop=if tail==none {pieces.len()}else{i+1+tail}
      pieces.slice(0,stop).join()
      method-notes(level:depth+1)
      pieces.slice(stop).join()
    }else{contents}
    parbreak()
    if i==none and not has(s("methods")){method-notes(level:1)}
    for (k,l) in (("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusion])) {field(l,s(k))}
  }
  let print-appendices() = context {
    let material = s("appendix")
    if not has(material) { return }
    let saved = counter(heading).get()
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns=args.pos()
      if ns.len()==1 { "Appendix " + numbering("A",ns.first()) }
      else { numbering("A"+".1",..ns) }
    },supplement:[Appendix])
    let parts = material.at("children",default:(material,))
    if not parts.any(it=>it.func()==heading and it.depth==1) { heading[Additional details] }
    material
    counter(heading).update(saved)
  }
  let supplement-content() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    show figure.where(kind:image): set figure(numbering:"S1")
    show figure.where(kind:table): set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("supplementary")) { s("supplementary"); parbreak() }
    field([Supplementary references], s("supplementary-references"))
  }
  show footnote.entry: e => context if mode != "artwork" or not query(<proof-source-note>).any(m => m.value == e.note.location()) { e }
  let proof-art() = {
    {
      show figure.where(kind:image).or(figure.where(kind:table)): f => context {
        let p=oni-parts(f)
        pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<proof-art>])
      }
      show table: t => pdf.artifact([#metadata((kind:table,n:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<proof-art>])
      show image: t => pdf.artifact([#metadata((kind:image,n:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<proof-art>])
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-source-note>])}
      pdf.artifact({abstract-block();impact-box();print-body();s("tables");s("figures")})
    }
    context for (i,item) in query(<proof-art>).map(m=>m.value).enumerate() {
      if i>0 { pagebreak(weak:true) }
      let cap=if item.n!=none or item.title!=none{block(width:100%,above:5pt,below:5pt,sticky:item.kind==table,[#if item.n!=none{[#item.supplement #item.n. ]}#item.title])}
      if item.kind==table{cap}
      if item.kind==image{align(center,item.body)}else{item.body}
      if item.kind==image{cap}
      for c in (item.translated,item.note){if c!=none{block(c)}}
      item.footnotes
      parbreak()
    }
  }
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    if has(meta.title){strong(meta.title);parbreak()}
    proof-art()
    context if query(<proof-art>).len()==0 and not has(s("figure-legends")) { [No figures or tables are present in the main manuscript.] } else { show figure.where(kind:image).or(figure.where(kind:table),table,image): none; field([Figure legends],s("figure-legends")) }
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
  } else {
    title-page()
    abstract-block()
    impact-box()
    if mode in ("manuscript","revision") {capture-art(place-tables(print-body()))} else {place-tables(print-body())}
    if named {
      for (k,l) in (("acknowledgements",[Acknowledgments]),("author-contributions",[Author contributions]),("credit",[CRediT])) { field(l,s(k)) }
    }
    if ("consent-publication","data-availability").any(k => has(s(k))) or (named and ("funding","conflict-of-interest").any(k => has(s(k)))) {
      heading(numbering:none, outlined:false)[Statements and Declarations]
      for (k,l) in (("consent-publication",[Consent for publication]),("data-availability",[Data availability])) { field(l,s(k),level:2) }
      if named {
        field([Declaration of conflicting interest],s("conflict-of-interest"),level:2)
        field([Funding],s("funding"),level:2)
      }
    }
    field([AI disclosure],s("ai-disclosure"))
    field([Provenance and peer review],s("provenance"))
    field([Transparency statement],s("transparency"))
    refs()
    if mode in ("manuscript","revision") {replay-art()}
    if has(s("figures")) {
      if mode in ("manuscript","revision") { block(above:8pt)[Figures are submitted separately. Select Export mode → Separate artwork.] }
      else { s("figures"); parbreak() }
    }
    field([Figure legends],s("figure-legends"))
    print-appendices()
    if ("supplementary","supplementary-references").any(k=>has(s(k))) {
      if mode=="complete" {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately. Select Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[Select Export mode → Cover letter to export the separate submission letter.] }
  }
}
