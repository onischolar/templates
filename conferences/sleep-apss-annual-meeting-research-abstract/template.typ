#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let words=(
    en:(
      "limit":"SLEEP research abstract: up to 15 authors and 350 words for the Introduction, Methods, Results, Conclusion and Support. Keep these exact headings; no references, tables or figures in the abstract. Do not use brand names in the title.",
      "images-note":"SLEEP does not permit figures or tables in the abstract. They are retained below in this checking copy.",
      "images-head":"Images and tables (checking copy)",
      "see-images":"see Images and tables below (checking copy).",
      "bare-table":"Uncaptioned table — see Images and tables below (checking copy).",
      "figure":"Figure",
      "table":"Table",
      "disclosure":"Disclosures",
      "translation":"Optional English translation",
      "translation-note":"Send the English translation to SAA separately if desired.",
      "refs":"References (checking copy)",
      "refs-note":"SLEEP does not permit reference lists in the abstract. Sources are retained here only for checking.",
      "support":"Additional checking material",
      "support-note":"These details are retained outside the submitted abstract text.",
      "ack":"Acknowledgements",
      "fund":"Funding",
      "form":"Form and checking details",
      "topic":"Topic:",
      "presentation":"Presentation type:",
      "presenter":"Presenting author:",
      "keywords":"Keywords (checking copy):",
      "extra":"Additional checking material",
      "appendix-note":"No separate appendix field is specified. This material remains in the checking copy.",
      "appendix":"Appendix",
      "supplement":"Supplementary material",
      "human-yes":"This presentation will include images of human remains.",
      "human-no":"This presentation will not include images of human remains."
    )
  )
  let w=words.at(meta.lang_code,default:words.en)
  let t(k)=w.at(k)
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
  let target(kind, n) = label("sleep-apss-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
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
    pdf.artifact([#metadata(item)<sleep-apss-deferred>])
    block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n — #t("see-images")])
  }
  let bare(tbl) = {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: tbl, title: none, translated: none, note: none, footnotes: none))<sleep-apss-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, t("bare-table")))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<sleep-apss-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay()=context {
    let items=query(<sleep-apss-deferred>).map(x=>x.value)
    if items.len()>0 {
      heading(numbering:none,t("images-head"))
      notice(t("images-note"))
    }
    for item in items{
      if item.n!=none{anchor(item)}
      if item.kind==table and item.title!=none{block(width:100%,sticky:true,below:5pt,[#t("table") #item.n. #item.title])}
      if item.kind==image{align(center,item.body)}else{item.body}
      if item.kind==image and item.title!=none{block(width:100%,above:5pt,[#t("figure") #item.n. #item.title])}
      if item.translated!=none{block(width:100%,item.translated)}
      if item.note!=none{block(width:100%,item.note)}
      item.footnotes
      parbreak()
    }
  }
  let section(k,l)=if has(s(k)){heading(l);s(k);parbreak()}
  let field(l,v)=if has(v){block(width:100%)[#strong(l) #v]}
  let unit(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
  if authors.len()>0{
    block(width:100%,below:7pt,authors.map(a=>{
      let u=unit(a)
      [#a.name#if u.len()>0{[ (#u.join(", "))]}]
    }).join(", "))
    for a in authors.filter(a=>has(a.at("email",default:""))){
      block(width:100%,text(size:11pt,[#a.name: #link("mailto:"+a.email,a.email)]))
    }
  }
  notice(t("limit"))
  if has(s("introduction")) or has(s("methods")) or has(s("results")) or has(s("conclusion")) or has(s("abstract")) or has(s("body")){heading[Abstract body (350 words maximum)]}
  
  show figure.where(kind:image):set figure(supplement:t("figure"))
  show figure.where(kind:table):set figure(supplement:t("table"))
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    section("introduction",[Introduction])
    section("methods",[Methods])
    section("results",[Results])
    section("conclusion",[Conclusion])
    if has(s("abstract")) or has(s("body")){
      heading[Additional abstract text]
      s("abstract")
      parbreak()
      s("body")
      parbreak()
    }
    let support=if named{s("funding")}else{s("funding-blind")}
    if has(support){heading[Support];support;parbreak()}
    s("figures")
    s("tables")
  }
  replay()
  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){heading(t("disclosure"));disclosure}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(t("refs"))
    notice(t("refs-note"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named and has(s("acknowledgements")){
    heading(t("support"))
    notice(t("support-note"))
    section("acknowledgements",t("ack"))
  }
  if has(g("track")) or has(g("category")) or has(g("presentation")) or (named and has(g("presenter"))) or meta.keywords_list.len()>0{
    heading(t("form"))
    field([Research track:],(basic:"Basic and Translational Sleep and Circadian Science",clinical:"Clinical Sleep Science and Practice").at(g("track"),default:g("track")))
    field([Abstract category:],g("category"))
    field([Presentation preference:],(oral:"Oral",poster:"Poster",both:"Oral and poster").at(g("presentation"),default:g("presentation")))
    if named{field([Presenting author:],g("presenter"))}
    if meta.keywords_list.len()>0{field(t("keywords"),meta.keywords_list.join("; "))}
  }
  if has(s("appendix")) or has(s("supplementary")){heading(t("extra"));notice(t("appendix-note"))}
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
        set heading(numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")},supplement:t("appendix"))
        show heading.where(level:1):h=>block(width:100%,sticky:true,above:12pt,below:6pt,strong([#t("appendix") #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(t("extra"))}
        nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
      }
    }
  }
  section("supplementary",t("supplement"))
}
