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
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:3.6pt,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set text(size:11pt)
  show figure.caption.where(position:top):set block(below:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:3pt,spacing:4pt,first-line-indent:0pt)
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:11pt,style:"italic",t))
  let target(kind, n) = label("escrs-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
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
    pdf.artifact([#metadata(item)<escrs-deferred>])
    if not hidden { block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n here — #if f.kind == table { [see Images and tables below (checking copy).] } else { [see Images and tables below (checking copy).] }]) }
  }
  let bare(t) = if not hidden {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: t, title: none, translated: none, note: none, footnotes: none))<escrs-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, [Uncaptioned table — see Images and tables below (checking copy).]))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<escrs-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay()=context {
    let items=query(<escrs-deferred>).map(x=>x.value)
    if items.len()>0 {
      heading(numbering:none)[Images and tables (checking copy)]
      notice([The published abstract rules specify structured text fields. Images and tables remain in this checking copy; use only the materials accepted by the submission portal.])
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
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let units=authors.map(unit).flatten().dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let marks=unit(a).map(u=>str(units.position(v=>v==u)+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}]
    }).join(", "))
    for (i,u) in units.enumerate(){block(width:100%,text(size:11pt,[#super(str(i+1)) #u]))}
    for a in authors.filter(a=>has(a.at("email",default:""))){block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))}
  }
  notice([ESCRS online abstract — title up to 250 characters; at least two keywords. Body fields total at most 3,500 characters, excluding title and authors.])
  
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  let case-mode=g("article_type",default:"research")=="case"
  notice(if case-mode{[Purpose ≤750, Setting ≤500, Report of Case ≤1,500, Conclusion/Take Home Message ≤750 characters.]}else{[Purpose ≤750, Setting ≤500, Methods ≤750, Results ≤750, Conclusions ≤750 characters.]})
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    heading[Purpose]
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("introduction")){s("introduction");parbreak()}
    section("setting",[Setting])
    if case-mode{
      section("case-report",[Report of Case])
      section("conclusion",[Conclusion / Take Home Message])
      if has(s("methods")) or has(s("results")){heading[Additional checking material];notice([Methods and Results are not separate fields in the case report form.]);section("methods",[Methods]);section("results",[Results])}
    } else{
      section("methods",[Methods])
      section("results",[Results])
      section("conclusion",[Conclusions])
      if has(s("case-report")){heading[Additional checking material];notice([Report of Case is a case-report field, not a research abstract field.]);s("case-report")}
    }
    if has(s("body")){heading[Additional abstract drafting material];notice([Keep only eligible text in the online abstract.]);s("body")}
    s("figures")
    s("tables")
  }
  replay()

  heading[Financial disclosure of all authors]
  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){disclosure}else{notice([Not provided.])}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading[References (checking copy)]
    notice([The public abstract instructions do not specify a separate reference-list field. This list is retained for checking; include necessary citations within the abstract’s length limit.])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named{
    heading[Support and disclosure details]
    notice([Funding information belongs in the submission form. Acknowledgements remain outside the abstract body.])
    section("acknowledgements",[Acknowledgements])
    if has(s("funding")){section("funding",[Funding])}else{heading[Funding];notice([Not provided.])}
  }
  if has(g("session")) or has(g("presentation")) or (named and has(g("presenter"))) or meta.keywords_list.len()>0{
    heading[Form and checking details]
    field([Topic:],g("session"))
    field([Presentation type:],g("presentation"))
    if named{field([Presenting author:],g("presenter"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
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
