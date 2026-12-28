#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in ("",none,[])
 let mode = g("output")
 let cover=mode=="title-page" or mode=="preview" and not meta.is_blind
 let article=mode!="title-page"
 let authors=if not meta.is_blind{meta.authors}else{()}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let ids(a)=a.affiliation_list.map(unit).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1)).join(",")
 let row(c,bold:false,above:0pt,below:0pt,j:false,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:j)
  align(left,if bold{strong(c)}else{c})
 })
 let header(t)=row(t,bold:true,above:15.6pt,below:15.6pt,sticky:true)
 let fn(k)=if k==image{[Figure]}else{[Table]}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:("Arial",) + latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:1in,footer-descent:20pt,footer:context{
  align(center,text(size:10pt,counter(page).display("1")))
 })
 set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
 set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-clearance:10pt)
 set heading(numbering:none)
 show heading.where(level:1):it=>row(upper(it.body),bold:true,above:38.4pt,below:15.6pt,sticky:true)
 show heading.where(level:2):it=>row(strong(emph(it.body)),above:13.2pt,below:15.6pt,sticky:true)
 show heading.where(level:3):it=>row(emph(it.body),above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:6):it=>row(emph(it.body),above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:5):it=>row(emph(it.body),above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:4):it=>row(emph(it.body),above:15.6pt,below:15.6pt,sticky:true)
 if cover {
  if meta.is_blind {row(meta.title,bold:true);return}
  if ok(g("article_type")){row(upper(g("article_type")),bold:true,below:16pt)}
  row(meta.title,bold:true,below:16pt)
  if authors.len()>0{
   row(authors.map(a=>[#a.name#if ok(ids(a)){super(ids(a))}]).join([, ]),below:12pt)
   for (i,u) in units.enumerate(){row([#super(str(i+1)) #u])}
  }
  let email=g("correspondence_email")
  if ok(email){row([#strong[Corresponding author’s email address:] #link("mailto:"+email,email)],above:12pt)}
  for a in authors{
   let orcid=a.at("orcid",default:"")
   if ok(orcid){
    let url=if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid}
    row([#a.name ORCID: #link(url,orcid)])
   }
  }
 }
 let capture(body)={
  show figure:f=>{
   if f.kind in (image,table){
    context pdf.artifact([#metadata((kind:f.kind,body:f.body,caption:if f.caption==none{none}else{f.caption.body},source:f.location()))<atr-visual>])
   }else{f}
  }
  body
 }
 show ref:r=>context {
  let f=r.element
  if f!=none and f.func()==figure and f.kind in (image,table){
   let group=query(<atr-visual>).map(q=>q.value).filter(x=>x.kind==f.kind)
   let i=group.position(x=>x.source==f.location())
   if i==none{r}else{link(label("atr-dest-"+str(if f.kind==image{0}else{1})+"-"+str(i+1)),[#fn(f.kind) #str(i+1)])}
  }else{r}
 }
 if article{
  if cover{pagebreak(weak:true)}
  row(meta.title,bold:true,below:12pt,sticky:true)
  if not meta.is_blind and mode=="manuscript" and authors.len()>0 {row(authors.map(a=>a.name).join(", "),below:8pt);for u in units{row(u)}}
  if ok(s("abstract")){header([ABSTRACT]);row(s("abstract"))}
  let kw=meta.at("keywords_list",default:()).sorted()
  if kw.len()>0{row([#strong[Keywords:] #kw.join(", ")],below:12pt)}
  if ok(s("body")){capture(s("body"))}
  let statements=(
   ([Acknowledgment],{if ok(g("acknowledgement")){g("acknowledgement")};if ok(g("acknowledgement")) and ok(s("acknowledgements")){parbreak()};if ok(s("acknowledgements")){s("acknowledgements")}}),
   ([Authors Contributions],g("contributions")),
   ([Funding Source],g("funding")),
   ([Availability of Data and Materials],g("data_availability")),
   ([Ethical Consideration],g("ethics")),
   ([Competing Interest],g("conflicts")),
   ([AI Declaration Statement],g("ai_disclosure")),
  )
  for (i,pair) in statements.enumerate(){
   let (l,v)=pair
   let value=if not meta.is_blind{v}else if i==3{g("blind_data")}else if i==4{g("blind_ethics")}else if i==6{g("blind_ai")}else{none}
   if ok(value){row(l,bold:true,above:12pt,sticky:true);row(value)}
  }

  if ok(s("bibliography")){
   row([References],bold:true,above:12pt,sticky:true)
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,hanging-indent:.5in)
  }
  if ok(s("appendix")){capture(s("appendix"))}
  context{
   let items=query(<atr-visual>).map(q=>q.value)
   for (k,label-id) in ((image,"0"),(table,"1")){
    let list=items.filter(x=>x.kind==k)
    for (i,x) in list.enumerate(){
     pagebreak(weak:true)
     if i==0{header(if k==image{[FIGURES]}else{[TABLES]})}
     [#metadata(i)#label("atr-dest-"+label-id+"-"+str(i+1))]
     let name=fn(k)
     show figure.where(kind:image):set block(above:24pt,below:24pt)
     show figure.where(kind:table):set block(breakable:true,above:12pt,below:12pt)
     show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
     show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
     show figure.caption:it=>row(it,sticky:it.kind==table)
     show block.where(above:.35em):b=>{
      set text(size:if k==table{9.42pt}else{12pt})
      block(width:100%,above:3pt,b.body)
     }
     show table.cell:set text(size:10pt)
     show table.cell:set align(left+top)
     show table.cell:set par(justify:false,leading:2pt,first-line-indent:0pt)
     let children=x.body.fields().at("children",default:())
     let context-node=context []
     if k==image and children.len()==2 and children.last().func()==context-node.func(){
      let (visual,note)=children
      block(width:100%,breakable:false,{
       figure(visual,kind:k,supplement:name,numbering:n=>str(i+1),caption:x.caption)
       set figure.caption(position:top)
       note
      })
     }else{figure(x.body,kind:k,supplement:name,numbering:n=>str(i+1),caption:x.caption)}
    }
   }
  }
 }
}
