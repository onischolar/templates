#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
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
  let target(kind, n) = label("arvo-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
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
    pdf.artifact([#metadata(item)<arvo-deferred>])
    if not hidden { block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n here — #if f.kind == table { [see Images and tables below (checking copy).] } else { [see Images and tables below (checking copy).] }]) }
  }
  let bare(t) = if not hidden {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: t, title: none, translated: none, note: none, footnotes: none))<arvo-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, [Uncaptioned table — see Images and tables below (checking copy).]))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<arvo-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay()=context {
    let items=query(<arvo-deferred>).map(x=>x.value)
    if items.len()>0 {
      heading(numbering:none)[Images and tables (checking copy)]
      notice([ARVO accepts up to two separate JPEG or GIF images, including tables. Tables must be JPEG. Prepare the original images at 600 dpi or higher, at most 1 MB and 3.25 × 6 inches each; this checking PDF retains every item.])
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
  notice([ARVO online research abstract — sentence-case title without a final period; title, four body fields and image captions total at most 2,500 characters including spaces. Do not paste the headings or author names into the body fields. The first author presents.])
  
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    heading[Purpose]
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("introduction")){s("introduction");parbreak()}
    if has(s("methods")) or has(s("ai-declaration")){
      heading[Methods]
      if has(s("methods")){s("methods");parbreak()}
      if has(s("ai-declaration")){[*Generative AI disclosure:* #s("ai-declaration")];parbreak()}
    }
    section("results",[Results])
    section("conclusion",[Conclusions])
    if has(s("body")){heading[Additional abstract drafting material];notice([Keep only eligible text in the online abstract.]);s("body")}
    s("figures")
    s("tables")
  }
  replay()
  section("plain-language-summary",[Layman abstract (optional, 50–200 words)])
  if named{section("ethics",[Research ethics]);section("trial-registration",[Clinical trial registration])}
  heading[Conflict of interest]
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
  if has(g("session")) or has(g("presentation")) or meta.keywords_list.len()>0 or has(g("review_code")) or has(g("research_type")){
    heading[Form and checking details]
    field([Topic category:],g("session"))
    field([Presentation preference:],g("presentation"))
    field([Reviewing code:],g("review_code"))
    field([Research type:],g("research_type"))
    if meta.keywords_list.len()>0{field([Keywords (checking copy):],meta.keywords_list.join("; "))}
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
