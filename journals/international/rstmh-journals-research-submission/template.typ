#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  let alt-layout(p)=if p.kind!=image {oni-figure-layout(p)} else {
    p.body
    p.captions
    alt-line(p.body,p.title)
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  }
  show: oni-figures.with(layout:alt-layout)
  let s(k) = slots.at(k, default: none)
  let has(x) = x not in (none, "", [], (), [ ])
  let mode = meta.at("document_mode", default: "manuscript")
  let named = not meta.is_blind and mode in ("complete","manuscript","cover")
  let authors = if named {meta.authors} else {()}
  let units(a) = a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) {u.name_en} else {u.name}).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  let lead = 8.7pt
  set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:12pt+lead,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure:set block(above:lead,below:lead)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set footnote(numbering:"a")
  set table(align:left+top,inset:(x:5pt,y:lead/2))
  show table.cell:set par(leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:5pt,first-line-indent:0pt)
  let field(label,value,level:1) = {
    if has(value) {
      heading(level:level,numbering:none,label)
      value
      parbreak()
    }
  }
  let pair(label,value) = {
    if has(value) {
      [*#label:* #value]
      parbreak()
    }
  }
  let refs() = {
    if has(s("bibliography")) or has(s("bib_manual")) {
      heading(numbering:none)[References]
      if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
      else {s("bib_manual")}
    }
  }
  let heading-title() = if has(meta.title) {
    block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))
  }
  let title-authors() = {
    heading-title()
    for (i,a) in authors.enumerate() {
      a.name
      parbreak()
      for u in units(a) {u;parbreak()}
      if has(a.at("email",default:"")) {pair(if a.at("corresponding",default:false) {[Correspondence]}else{[Email]},a.email)}
      if has(a.at("orcid",default:"")) {pair([ORCID],a.orcid)}
    }
    if named {
      pair([Address],meta.at("correspondence_address",default:""))
      pair([Telephone],meta.at("correspondence_phone",default:""))
    }
  }
  let append() = context {
    if has(s("appendix")) {
      let hs=counter(heading).get()
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      let items=s("appendix").at("children",default:(s("appendix"),))
      if not items.any(it=>it.func()==heading and it.depth==1) {heading[Additional details]}
      s("appendix")
      counter(heading).update(hs)
    }
  }
  let supplementary() = {
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  let art-number(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let art-anchor(kind,n)=label("submission-art-" + (if kind==table {"table"} else {"figure"}) + "-" + str(n))
  let record-art(f,silent:false)=context {
    let p=oni-parts(f)
    if p==none { if not silent {return f};return }
    pdf.artifact([#metadata((kind:f.kind,n:art-number(f),numbering:f.numbering,supplement:f.supplement,origin:f.location(),body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    if not silent and mode!="complete" {
      let kind=if f.kind==table {[Table]}else{[Figure]}
      let destination=if f.kind==table {[Separate tables]}else{[Separate figures]}
      block(width:100%,above:8pt,below:8pt,[
        #kind #if f.numbering!=none {numbering(f.numbering,art-number(f))} is submitted separately.
        Select Export mode → #destination to export it.
      ])
    }
  }
  let record-bare(t,silent:false) = pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],origin:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<submission-art>#if not silent {block(above:6pt,below:6pt,[Unnumbered table is submitted separately. Select Export mode → Separate tables.])}])
  let capture-for-export(source) = {
    show figure: f=>if f.kind in (image,table) {record-art(f,silent:true)}
    show table: t=>record-bare(t,silent:true)
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
    source
  }
  let collect-body() = capture-for-export({
    for k in ("introduction","methods","body","results","discussion","conclusions") {s(k)}
  })
  show ref:r=>context {
    let f=r.element
    if f!=none and f.func()==figure and query(<submission-art>).any(m=>m.value.origin==f.location()) {
      let tag=if r.supplement==auto {f.supplement} else {r.supplement}
      let value=[#if tag!=none { [#tag ] }#numbering(f.numbering,art-number(f))]
      if mode=="complete" or f.kind==table and false {link(art-anchor(f.kind,art-number(f)),value)}else{value}
    } else {r}
  }
  let deferred-art(kind)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate() {
      if item.n!=none {pdf.artifact([#metadata(none)#art-anchor(kind,item.n)])}
      let title=if item.n!=none {block(width:100%,above:8pt,below:5pt,sticky:kind==table,[
        #strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}
      ])}
      if mode=="complete" or i>0 {pagebreak(weak:true)}
      if kind==table {title;item.body} else {align(center,item.body);title}
      if kind==image and mode=="figures"{alt-line(item.body,item.title)}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let deferred-legends()=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==image).enumerate() {
      block(width:100%,[#strong[#item.supplement #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])
      alt-line(item.body,item.title)
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let title-page() = {
    title-authors()
  }
  let abstract-part() = {
    heading(numbering:none)[Abstract]
    if has(s("abstract")) {s("abstract");parbreak()}
    for (label,keys) in (([Background],("abstract-background","abstract-objective")),([Methods],("abstract-methods",)),([Results],("abstract-results",)),([Conclusions],("abstract-conclusions",))) {
      let a=keys.filter(k=>has(s(k))).map(s)
      if a.len()>0 {pair(label,a.join([ ]))}
    }
    if meta.keywords_list.len()>0 {pair([Keywords],meta.keywords_list.sorted(key:x=>lower(x)).map(x=>{let cs=x.clusters();if cs.len()==0{x}else{upper(cs.first())+cs.slice(1).join("")}}).join(", "))}
    pair([Accession numbers],s("accession-numbers"))
  }
  let declarations() = {
    if named {
      field([Authors’ disclaimers],s("author-disclaimer"))
      field([Authors’ contributions],s("author-contributions"))
      field([CRediT],s("credit"))
      field([Acknowledgements],s("acknowledgements"))
      if has(s("funding")) {field([Funding],s("funding"))}
      else if meta.at("funding_status",default:"provided")=="none" {field([Funding],[None.])}
      if has(s("conflict-of-interest")) {field([Competing interests],s("conflict-of-interest"))}
      else if meta.at("conflict_status",default:"provided")=="none" {field([Competing interests],[None declared.])}
      if has(s("ethics")) {field([Ethical approval],s("ethics"))}
      else if meta.at("ethical_status",default:"provided")=="none" {field([Ethical approval],[Not required.])}
    }
    field([Consent to participate],s("consent"))
    field([Consent for publication],s("consent-publication"))
    field([Data availability],s("data-availability"))
    field([AI disclosure],s("ai-disclosure"))
  }
  let art-body() = {
    show figure.where(kind:image):record-art
    show figure.where(kind:table):record-art
    show table:t=>record-bare(t)
    field([Introduction],s("introduction"))
    field([Materials and methods],s("methods"))
    s("body")
    parbreak()
    field([Results],s("results"))
    field([Discussion],s("discussion"))
    if has(s("conclusions")) {s("conclusions");parbreak()}
  }
  if mode=="cover" {field([Cover letter],s("cover-letter"))}
  else if mode=="supplement" {heading-title();append();supplementary()}
  else if mode=="tables" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(table)
    s("tables")
  }
  else if mode=="figures" {
    show footnote.entry: entry=>context {if not query(<submission-source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
    collect-body()
    deferred-art(image)
    s("figures")
  }
  else if mode=="text-boxes" {s("text-boxes")}
  else if mode=="graphical" {
    show figure.where(kind:image):f=>context{let p=oni-parts(f);if p==none{f.body}else{p.body}}
    {show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}
  }
  else {
    title-page()
    let has-ab=("abstract","abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k)))
    if has-ab {pagebreak(weak:true);abstract-part()}
    if has(s("body")) or has(s("introduction")) or has(s("methods")) {pagebreak(weak:true);art-body()}
    if mode!="complete"{capture-for-export(s("figures"))}
    declarations()
    refs()
    if mode=="complete" {
      deferred-art(table)
      field([Tables],s("tables"))
      field([Text boxes],s("text-boxes"))
      context {if has(s("figure-legends")) or query(<submission-art>).any(m=>m.value.kind==image) {pagebreak(weak:true)}}
      deferred-legends()
      field([Figure legends],s("figure-legends"))
      deferred-art(image)
      field([Figures],s("figures"))
    }else{
      if has(s("tables")) {[Submit each table separately. Select Export mode → Separate tables.];parbreak()}
      if has(s("text-boxes")) {[Submit text boxes separately. Select Export mode → Separate text boxes.];parbreak()}
      if has(s("figures")) {[Submit each figure separately. Select Export mode → Separate figures.];parbreak()}
      context {if has(s("figure-legends")) or query(<submission-art>).any(m=>m.value.kind==image) {pagebreak(weak:true)}}
      deferred-legends()
      field([Figure legends],s("figure-legends"))
    }
    if has(meta.at("figure_alt_text",default:"")){
      if mode=="complete"{field([Previously entered, unassigned figure descriptions],meta.figure_alt_text)}
      else{[The previous figure-description list is not linked to individual figures. See Export mode → Complete review copy.] }
    }
    if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-references")) {
      if mode=="complete" {append();supplementary()}
      else {[Submit Supplementary data separately. Select Export mode → Separate supplement.];parbreak()}
    }
    if has(s("graphical-abstract")) {
      if mode=="complete" {{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}
      else {[Submit the graphical abstract separately. Select Export mode → Graphical abstract.];parbreak()}
    }
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
