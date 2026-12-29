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
      "limit":"ASHA research presentation draft: title in title case, at most 15 words; separate program description at most 120 words; research abstract at most 1,000 words. Supply three observable learning outcomes and at least one keyword in the portal.",
      "images-note":"The submission uses separate text fields; figures and tables are retained in this checking copy for preparing the presentation.",
      "images-head":"Images and tables (checking copy)",
      "see-images":"see Images and tables below (checking copy).",
      "bare-table":"Uncaptioned table — see Images and tables below (checking copy).",
      "figure":"Figure",
      "table":"Table",
      "disclosure":"Disclosures",
      "translation":"Optional English translation",
      "translation-note":"Send the English translation to SAA separately if desired.",
      "refs":"References (checking copy)",
      "refs-note":"References are reviewed separately and are not published in the program.",
      "support":"Additional checking material",
      "support-note":"These details are retained outside the submitted abstract text.",
      "ack":"Acknowledgements",
      "fund":"Funding",
      "form":"Form and checking details",
      "topic":"Topic:",
      "presentation":"Presentation type:",
      "presenter":"Presenting author:",
      "keywords":"Keywords:",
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
  let target(kind, n) = label("asha-research-display-" + (if kind == table { "table" } else { "image" }) + "-" + str(n))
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
    pdf.artifact([#metadata(item)<asha-research-deferred>])
    block(width: 100%, above: 5pt, below: 5pt, [#f.supplement #item.n — #t("see-images")])
  }
  let bare(tbl) = {
    pdf.artifact([#metadata((origin: none, kind: table, n: none, body: tbl, title: none, translated: none, note: none, footnotes: none))<asha-research-deferred>])
    pdf.artifact(block(width: 100%, above: 5pt, below: 5pt, t("bare-table")))
  }
  show ref: r => context {
    let f = r.element
    if f != none and f.func() == figure and f.kind in (image, table) and query(<asha-research-deferred>).any(x => x.value.origin == f.location()) {
      let n = counter(figure.where(kind: f.kind)).at(f.location()).first()
      let prefix = if r.supplement == auto { f.supplement } else { r.supplement }
      link(target(f.kind, n), [#if prefix != none {[#prefix ]}#numbering(f.numbering, n)])
    } else { r }
  }
  let anchor(item) = [#metadata(none)#target(item.kind, item.n)]
  let replay()=context {
    let items=query(<asha-research-deferred>).map(x=>x.value)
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
  notice(t("limit"))
  section("program-description",[Session description (120 words maximum)])
  if has(s("abstract")) or has(s("body")){heading[Research abstract / summary (1,000 words maximum)]}
  
  show figure.where(kind:image):set figure(supplement:t("figure"))
  show figure.where(kind:table):set figure(supplement:t("table"))
  {
    show figure.where(kind:image).or(figure.where(kind:table)):collect
    show table:bare
    if has(s("abstract")){s("abstract");parbreak()}
    if has(s("body")){s("body");parbreak()}
    s("figures")
    s("tables")
  }
  replay()
  section("learning-outcome-1",[Learning outcome 1])
  section("learning-outcome-2",[Learning outcome 2])
  section("learning-outcome-3",[Learning outcome 3])
  section("agenda",[Time-ordered agenda (not applicable to posters)])
  section("content-disclosure",[Content disclosure])
  if named{section("scheduling-accommodations",[Scheduling accommodations (optional)])}

  let disclosure=if named{s("competing-interests")}else{s("competing-interests-blind")}
  if has(disclosure){heading(t("disclosure"));disclosure}
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(t("refs"))
    notice(t("refs-note"))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.6pt,entry-spacing:4pt,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    heading(t("support"))
    notice(t("support-note"))
    section("acknowledgements",t("ack"))
    section("funding",t("fund"))
  }
  if has(g("topic")) or has(g("presentation")) or has(g("instructional_level")) or meta.keywords_list.len()>0{
    heading(t("form"))
    field([Topic area:],g("topic"))
    field([Instructional level:],g("instructional_level"))
    field(t("presentation"),g("presentation"))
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
