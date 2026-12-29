#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:11pt,lang:"en",region:"GB",top-edge:0.85em,bottom-edge:0.15em,hyphenate:false)
  set par(leading:3pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:9pt,below:4pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",t))
  let target(kind, n) = label("escmid-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
  let hidden = false
  let collect(f) = context {
    let parts = oni-parts(f)
    let item = (
      origin: f.location(),
      kind: f.kind,
      n: counter(figure.where(kind: f.kind)).at(f.location()).first(),
      body: if parts == none { f.body } else { parts.body },
      title: if parts == none { if f.caption == none { none } else { f.caption.body } } else { parts.title },
      translated: if parts == none { none } else { parts.translated },
      note: if parts == none { none } else { parts.note },
      footnotes: if parts == none { none } else { parts.footnotes },
    )
    pdf.artifact([#metadata(item)<escmid-deferred>])
    if not hidden { block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n here — #if f.kind == table { [see Images and tables below (checking copy).] } else { [see Images and tables below (checking copy).] }]) }
  }
  let bare(t) = if not hidden {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: t, title: none, translated: none, note: none, footnotes: none))<escmid-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, [Uncaptioned table — see Images and tables below (checking copy).]))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<escmid-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay()=context {
    let items=query(<escmid-deferred>).map(x=>x.value)
    if items.len()>0 {
      heading(numbering:none)[Images and tables (checking copy)]
      notice([The online form accepts up to three figures or tables as JPEG or PNG, each up to 1,000 × 1,000 pixels and 3 MB. Each upload requires a title. All items remain here in the checking copy; prepare the eligible original files.])
    }
    for item in items{
      if item.n!=none{anchor(item)}
      if item.kind==table and item.title!=none{block(width:100%,sticky:true,below:5pt,[Table #item.n. #item.title])}
      if item.kind==image{align(center,item.body)}else{item.body}
      if item.kind==image and item.title!=none{block(width:100%,above:5pt,[Figure #item.n. #item.title])}
      if item.translated!=none{block(width:100%,item.translated)}
      if item.note!=none{block(width:100%,item.note)}
      item.footnotes
      parbreak()
    }
  }
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let orgs = authors.map(a => a.affiliation_list).flatten().filter(u => has(u.name)).dedup(key: u => u.name)
  if has(meta.title) {
    block(width: 100%, below: 6pt, text(size: 14pt, weight: "bold", meta.title))
  }
  if authors.len() > 0 {
    block(width: 100%, below: 3pt, {
      authors.map(a => {
        let marks = a.affiliation_list.filter(u => has(u.name)).map(u => str(orgs.position(z => z.name == u.name) + 1)).join(",")
        [#a.name#if has(marks) { super(marks) }]
      }).join([, ])
    })
  }
  if orgs.len() > 0 {
    block(width: 100%, below: 8pt, text(size: 10pt, {
      orgs.enumerate().map(((i, u)) => [#super(str(i + 1))#u.name]).join([; ])
    }))
  }
  if named {
    for a in authors.filter(a=>has(a.at("email",default:""))){block(width:100%,text(size:10pt,[#a.name: #link("mailto:"+a.email,a.email)]))}
  }
  
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  let case-mode=g("article_type",default:"research")=="case"
  if case-mode{notice([Case series usually contain up to ten cases.])}
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    if has(s("abstract")){s("abstract");parbreak()}
    section("abstract-background",[Background])
    
    if case-mode{
      section("case-report",[Case(s) description])
      section("abstract-conclusions",[Discussion])
      if has(s("abstract-methods")) or has(s("abstract-results")){heading[Additional checking material];notice([Methods and Results are not separate fields in the case report form.]);section("abstract-methods",[Methods]);section("abstract-results",[Results])}
    } else{
      section("abstract-methods",[Methods])
      section("abstract-results",[Results])
      section("abstract-conclusions",[Conclusion])
      if has(s("case-report")){heading[Additional checking material];notice([Case description is a case-report field, not a research abstract field.]);s("case-report")}
    }
    if has(s("body")){heading[Additional abstract drafting material];notice([Keep only eligible text in the online abstract.]);s("body")}
    s("figures")
    s("tables")
  }
  replay()

  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){heading[Conflict of interest];disclosure}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    notice([References and figure descriptions are excluded from the 350-word limit.])
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:3pt,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading[Support and disclosure details]
    notice([Funding information belongs in the submission form. Acknowledgements remain outside the abstract body.])
    section("acknowledgements",[Acknowledgements])
    section("funding",[Funding])
  }
  if has(g("session")) or has(g("secondary_topic")) or has(g("presentation")) or (named and has(g("presenter"))){
    heading[Form and checking details]
    field([Category:],g("session"))
    field([Subcategory:],g("secondary_topic"))
    field([Presentation type:],g("presentation"))
    if named{field([Presenting author:],g("presenter"))}
  }
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  if has(s("appendix")) or has(s("supplementary")){heading[Additional checking material];notice([There is no separate appendix field in the initial abstract. This material remains in the checking copy.])}
  if has(s("appendix")){
    let material=s("appendix")
    let nodes=material.at("children",default:(material,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    counter(heading).update(0)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([Appendix #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading[Additional material]}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  section("supplementary",[Supplementary material])
}
