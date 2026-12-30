#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=m("document_part",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set align(left)
  show figure.caption:set par(first-line-indent:0pt)
  set table(align:left+top)
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let alt-layout(p)=if p.kind!=image{oni-figure-layout(p)}else{
    oni-figure-layout((..p,note:none,footnotes:none))
    let values=alt-values(p.body).filter(a=>a not in (none,"") and a!=number-text(p.title)).dedup()
    block(width:100%,above:4pt,[*Alt text:* #if values.len()>0{values.join("; ")}else{[Please add a description for readers who cannot see this figure.]}])
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  show:oni-figures.with(layout:alt-layout)
  let title()=if has(meta.title){block(width:100%,below:10pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let sec(label,k,required:false)=if required or has(s(k)){
    heading(numbering:none,label)
    if has(s(k)){s(k);parbreak()}
  }
  let identity()=if named and people.len()>0{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let affs=people.map(units).flatten().dedup()
    block(width:100%,sticky:true,people.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      if a.at("corresponding",default:false){block([*Corresponding author:* #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}])}
      if has(a.at("email",default:"")) and not a.at("corresponding",default:false){block([#a.name: #link("mailto:"+a.email,a.email)])}
      if has(a.at("orcid",default:"")){block([#a.name, ORCID: #a.orcid])}
      if has(a.at("present_address",default:"")){block([#a.name, present address: #a.present_address])}
    }
    if has(m("correspondence_address")){block([Correspondence address: #m("correspondence_address")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[Literature Cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let safe(k)=if named{k}else{k+"-blind"}
  if mode=="cover-letter"{
    title();identity();sec([Cover letter],"cover-letter")
    sec([Use of AI],"ai-declaration")
    return
  }
  if mode=="featured-image"{
    title();sec([Featured image],"featured-image");return
  }
  if mode=="supplement"{
    title();sec([Supplementary material],"supplement");if has(s("supplement")){refs()};return
  }
  if has(m("article_type")){block(m("article_type"))}
  title();identity()
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  s("body")
  s("figures")
  s("tables")
  appendix()
  if named{sec([Author contributions],"author-contributions")}
  sec([Conflict of interest],safe("competing-interests"),required:true)
  if not has(s(safe("competing-interests"))) and m("no_conflict",d:false){[The authors declare no conflicts of interest.];parbreak()}
  if named{sec([Acknowledgements],"acknowledgements")}
  if named{sec([AI disclosure],"ai-declaration")}else{sec([AI disclosure],"ai-declaration-blind")}
  sec([Supplementary data],"supplement-information")
  if mode!="complete" and has(s("supplement")){[Supplementary material is supplied separately.];parbreak()}
  if mode!="complete" and has(s("featured-image")){[Featured image is supplied separately.];parbreak()}
  if named{sec([Funding],"funding")}
  sec([Data availability statement],safe("data-availability"),required:true)
  refs()
  if mode=="complete"{
    sec([Supplementary material],"supplement")
    sec([Featured image],"featured-image")
    if named{sec([Cover letter],"cover-letter")}
  }
}
