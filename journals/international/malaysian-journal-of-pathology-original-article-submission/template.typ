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
  let fams=g("author_surnames").split(";").map(str.trim)
  let family(i,a)=if i < fams.len() and has(fams.at(i)){fams.at(i)}else{upper(a.name.split(" ").last())}
  let fullname(i,a)={
    let f=family(i,a)
    let norm(v)=lower(v.replace("İ","i")).replace("ı","i")
    let chars=a.name.clusters()
    let count=f.clusters().len()
    if has(f) and count <= chars.len() and norm(chars.slice(chars.len() - count).join(""))==norm(f){
      chars.slice(0,chars.len() - count).join("")+f
    }else{a.name}
  }
  let private(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let field(c,v)=if has(v){block(sticky:true,above:9pt,below:3pt,strong(c));v;parbreak()}
  let inline-field(c,v)=if has(v){[#strong(c) #v];parbreak()}
  let names(caps:false)=if named{
    let degrees=g("author_degrees").split(";").map(str.trim)
    let ns=authors.enumerate().map(((i,a))=>[#if caps{fullname(i,a)}else{a.name}#if i < degrees.len() and has(degrees.at(i)){[, #degrees.at(i)]}#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}])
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
  set page(paper:"a4",margin:1in)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20pt,below:8pt)
  show heading.where(level:1):h=>block(width:100%,sticky:true,upper(h.body))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:[FIG])
  show figure.where(kind:table):set figure(supplement:[TABLE])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(justify:false,leading:1.8pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,below:if c.kind==table{5pt}else{0pt},[#strong[#if c.kind==image{[FIG.]}else{[TABLE]} #c.counter.display(c.numbering).] #c.body])
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(justify:false,leading:1.8pt,spacing:1.8pt)
  let cover()={
    heading[Covering letter]
    block(strong(meta.title))
    if named{names(caps:true)}
    if named{s("cover-letter")}else{[Turn off anonymous mode to view the covering letter.]}
  }
  if mode in ("first","complete"){cover()}
  if mode=="complete"{pagebreak(weak:true)}
  if mode!="first"{
    emph[Malays J Pathol]
    parbreak()
    block(text(size:14pt,weight:"bold",g("article_type",d:"ORIGINAL ARTICLE")))
    block(width:100%,sticky:true,text(size:14pt,weight:"bold",meta.title))
    names(caps:true)
    if named and has(g("running_title")){inline-field([Running title:],emph(upper(g("running_title"))))}
    abst()
    if named and mode=="main" and has(s("cover-letter")){[The covering letter is included in the Cover letter export.];parbreak()}
    if has(s("body")){
      let children=s("body").at("children",default:(s("body"),))
      let pos=children.position(el=>el.func()==heading and lower(repr(el.body)).contains("method"))
      if pos==none{
        s("body")
        field([Ethics],private("ethics"))
      }else{
        for (i,el) in children.enumerate(){
          el
          if i==pos{field([Ethics],private("ethics"))}
        }
      }
    }else{field([Ethics],private("ethics"))}
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Funding],s("funding"))
      field([Authors' contributions],s("author-contributions"))
      field([AI disclosure],s("ai-disclosure"))
    }
    field([Informed consent statement],private("consent"))
    field([Conflicts of interest],private("competing-interests"))
    field([Data availability],private("data-availability"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:7mm)}else{s("bib_manual")}
    }
    s("tables")
    s("figures")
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

  }
}
