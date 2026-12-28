#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  let field(c,v)=if has(v){block(sticky:true,above:9pt,below:3pt,strong(c));v;parbreak()}
  let inline-field(c,v)=if has(v){[#strong(c) #v];parbreak()}
  let names()=if named{
    let ns=authors.enumerate().map(((i,a))=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
    if ns.len()>0{ns.join(", ",last:" and ");parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #emph(u)];parbreak()}
    for (i,a) in authors.enumerate(){
      let info=(a.at("email",default:""),a.at("orcid",default:"")).filter(has)
      if info.len()>0{[#a.name: #info.join(" • ")];parbreak()}
    }
    inline-field([Corresponding author address:],g("correspondence_address"))
    inline-field([Telephone:],g("correspondence_phone"))
  }
  let abst()={
    if has(s("abstract")){block(sticky:true,strong[Abstract]);s("abstract");parbreak()}
    let words=meta.at("keywords_list",default:())
    if words.len()>0{[#strong[Keywords:] #words.join(", ")];parbreak()}
  }
  let mode=g("export_part",d:"main")
  let type=g("article_type",d:"Original Article")
  set page(paper:"a4",margin:25mm)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:15.6pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let title()={
    block(width:100%,sticky:true,strong(meta.title))
    parbreak()
  }
  let mandatory(c,v)={block(sticky:true,above:9pt,below:3pt,strong(c));if has(v){v;parbreak()}}
  let first()={
    field([Cover letter],s("cover-letter"))
    heading[Title page]
    title()
    inline-field([Running title:],g("running_title"))
    inline-field([Article type:],type)
    names()
    inline-field([X handle:],g("correspondence_social"))
    heading[Disclosures]
    field([Presentations or awards],s("presentation"))
    field([Acknowledgements],s("acknowledgements"))
    mandatory([Source of support and funding],s("funding"))
    field([AI-assisted technologies],s("ai-disclosure"))
    field([Data availability],s("data-availability"))
    mandatory([Conflict of interest],s("competing-interests"))
    mandatory([Author contributions — CRediT],s("author-contributions"))
    mandatory([Consent to participate],s("consent"))
    mandatory([Ethical approval],s("ethics"))
  }
  if mode in ("first","complete") and named{first()}
  if mode=="complete" and named{pagebreak(weak:true)}
  if mode!="first"{
    title()
    if named{names()}
    abst()
    field([Box-ED],s("box-ed"))
    if named and mode=="main"{
      if ("cover-letter","presentation","acknowledgements","funding","competing-interests","author-contributions","ethics","consent","ai-disclosure","data-availability").any(k=>has(s(k))){
        [Disclosures and cover letter are included in the First pages file.]
        parbreak()
      }
    }
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,label:f.at("label",default:none),body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(tbl,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:[Table],label:none,body:tbl,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  show ref:r=>context {
    let data=query(<art-item>).map(m=>m.value).find(v=>v.label==r.target)
    if data!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==data.kind and v.n!=none).len()==1{link(r.target,data.supplement)}else{r}
  }
  let capture(c,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none and query(<art-item>).map(m=>m.value).filter(v=>v.kind==f.kind and v.n!=none).len()!=1 {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      block(above:6pt,below:6pt,[Insert #f.supplement #num here])
    }
    show table:tbl=>{raw-data(tbl,group);pdf.artifact(block(above:6pt,below:6pt,[Insert table here]))}
    c
  }
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {
        block(width:100%,above:if item.kind==image{5pt}else{0pt},below:6pt,sticky:item.kind==table,align(center,text(size:12pt,top-edge:12pt,[
          #strong[#caption-label#if query(<art-item>).map(m=>m.value).filter(v=>v.kind==item.kind and v.n!=none).len()!=1{[ #numbering(item.numbering,item.n)]}.] #if item.title!=none{item.title}
        ])))
      }else{item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
    let public-methods()={
      field([Consent to participate],s("consent-blind"))
      field([Ethical approval],s("ethics-blind"))
    }
    if has(s("body")){
      let children=s("body").at("children",default:(s("body"),))
      let is-method(el)=el.func()==heading and lower(repr(el.body)).contains("method")
      let pos=children.position(is-method)
      if pos==none{
        capture(s("body"))
        public-methods()
      } else {
        // The blinded ethics and consent statements belong in Methods.
        capture({
          for (i,el) in children.enumerate(){
            el
            if i==pos{public-methods()}
          }
        })
      }
    }else{public-methods()}
    if has(s("bibliography")) or has(s("bib_manual")){
      heading[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:7mm)}else{s("bib_manual")}
    }
    if has(s("figures")){capture(s("figures"),group:1)}
    if has(s("tables")){capture(s("tables"),group:1)}
    replay(kind:table)
    replay(kind:image)
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>block(width:100%,sticky:true,context [Appendix #counter(heading).display(h.numbering) #h.body])
    set figure(numbering:n=>numbering("A.1",calc.max(counter(heading).get().first(),1),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(counter(heading).get().first(),1),n))])
    let reset()={counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
    for el in s("appendix").at("children",default:(s("appendix"),)){
      if el.func()==heading and el.at("depth",default:el.at("level",default:1))==1{reset()}
      el
    }
  }

  }else if not named{
    title()
    [The First pages file contains author information. Turn off anonymous mode to view it.]
  }
}
