#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  set footnote.entry(separator:none) if mode in ("artwork",)
  let main = mode in ("manuscript", "revision")
  let complete = mode == "complete"
  let named = not meta.is_blind and mode not in ("supplement", "artwork")
  let authors = if named { meta.authors } else { () }
  let units(a) = a.affiliation_list.map(u => if has(u.at("name_en", default: "")) { u.name_en } else { u.name }).filter(has).dedup()
  let orgs = authors.map(units).flatten().dedup()
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "a4", margin: 1in, numbering: "1", number-align: top + right)
  set text(font: latin-serif, lang: "en", size: 12pt, top-edge:1em,bottom-edge:0pt)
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
      pdf.artifact([#metadata((title:p.title,translated:p.translated,note:p.note,n:n,numbering:f.numbering,supplement:f.supplement))<submission-art>])
      [Figure #numbering(f.numbering,n) is submitted separately. Select Export mode → Separate artwork.]
    }
    body
  }
  let replay-art()=context{
    for item in query(<submission-art>).map(x=>x.value){
      block(width:100%,below:5pt,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none{item.title}])
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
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
  let review-value(k,safe)=if named{s(k)}else{s(safe)}
  let method-notes(level: 2) = {
    field([Ethical approval], review-value("ethics","anonymous-ethics"), level: level)
    field([Consent], review-value("consent","anonymous-consent"), level: level)
    field([Patient and public involvement], s("patient-public-involvement"),level:level)
  }
  let artwork-node(el)=el.func() in (figure,table) or (el.has("child") and el.child.func()==(context none).func())
  let proof-node(el,token)=context{
    if artwork-node(el){el;parbreak()}
    else if el.func()==(context none).func(){
      let value={show table:t=>context{pdf.artifact([#metadata(token)<proof-bare-table>]);t};el}
      if query(<proof-bare-table>).any(m=>m.value==token){value;parbreak()}
      else{pdf.artifact({show selector(text).or(raw).or(quote):none;show footnote:none;show figure:none;value})}
    }
  }
  let table-groups(c,artwork:false)=if c in (none,[],[ ]) {()} else {
    let out=c.at("children",default:(c,)).fold(([],),(arr,el)=>if el.func()==parbreak{arr+([],)}else if artwork and artwork-node(el){arr+(el,[])}else{arr.slice(0,-1)+(arr.last()+el,)})
    out.filter(c=>c!=[])
  }
  let table-refs(c)=if c.func()==ref {(c.target,)}
    else if c.has("children") {c.children.map(table-refs).flatten()}
    else if c.has("body") {table-refs(c.body)}
    else if c.has("child") {table-refs(c.child)}
    else {()}
  let place-tables(body,proof:false)=context {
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
      if proof {
        for (j,el) in paragraph.at("children",default:(paragraph,)).enumerate(){proof-node(el,("main",i,j))}
      }else{paragraph;parbreak()}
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
  let supplement-present = ("supplementary","supplementary-references").any(k => has(s(k)))
  if mode == "supplement" {
    heading(numbering: none, outlined:false)[Supplementary material]
    if has(meta.title) { strong(meta.title); parbreak() }
    supplement-content()
    refs()
  } else if mode == "artwork" {
    if has(meta.title){strong(meta.title);parbreak()}
    place-tables(print-body(),proof:true)
    field([Figures],s("figures"))
    for (i,paragraph) in table-groups(s("appendix")).enumerate() {for (j,el) in paragraph.at("children",default:(paragraph,)).enumerate(){proof-node(el,("appendix",i,j))}}
    field([Figure legends],s("figure-legends"))
  } else if mode == "cover" {
    field([Cover letter], s("cover-letter"))
  } else if mode == "title-page" {
    title-page()
    if named {for (k,l) in (("acknowledgements",[Acknowledgments]),("funding",[Funding]),("conflict-of-interest",[Competing interests]),("ethics",[Ethical approval]),("consent",[Consent]),("consent-publication",[Consent for publication]),("author-contributions",[Author contributions]),("credit",[CRediT]),("data-availability",[Data availability]),("ai-disclosure",[AI disclosure])){field(l,s(k))}}
  } else {
    title-page()
    abstract-block()
    impact-box()
    if main {capture-art({place-tables(print-body()); if has(s("figures")){s("figures");parbreak()}})} else {place-tables(print-body())}
    if named {
      for (k,l) in (("acknowledgements",[Acknowledgments]),("author-contributions",[Author contributions]),("credit",[CRediT])) { field(l,s(k)) }
    }
    if has(review-value("consent-publication","anonymous-consent-publication")) or has(review-value("data-availability","anonymous-data-availability")) or (named and ("funding","conflict-of-interest").any(k => has(s(k)))) {
      heading(numbering:none, outlined:false)[Statements and Declarations]
      for (k,safe,l) in (("consent-publication","anonymous-consent-publication",[Consent for publication]),("data-availability","anonymous-data-availability",[Data availability])) { field(l,review-value(k,safe),level:2) }
      if named {
        field([Declaration of conflicting interest],s("conflict-of-interest"),level:2)
        field([Funding],s("funding"),level:2)
      }
    }
    field([AI disclosure],review-value("ai-disclosure","anonymous-ai-declaration"))
    refs()
    if complete and has(s("figures")) {s("figures");parbreak()}
    field([Figure legends],s("figure-legends"))
    if main {capture-art(print-appendices());replay-art()}else{print-appendices()}
    if supplement-present {
      if complete {
        heading(numbering:none, outlined:false)[Supplementary material]
        supplement-content()
      } else { block(above:8pt)[Supplementary material is supplied separately. Select Export mode → Supplementary material.] }
    }
    if named and has(s("cover-letter")) { block(above:8pt)[Select Export mode → Cover letter to export the separate submission letter.] }
  }
}
