#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let mode = g("output")
 let signed = not meta.is_blind
 let main=mode!="title-page"
 let people=if signed{meta.authors}else{()}
 let unit(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
 let units=people.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let marks(a)=a.affiliation_list.map(unit).filter(x=>x in units).dedup().map(x=>numbering("i",units.position(y=>x==y)+1)).join(",")
 let ca=g("corresponding_author")
 let auth(a)={
  let mark=marks(a)+if a.name==ca{if ok(marks(a)){",*"}else{"*"}}else{""}
  if ok(mark){super(mark)+a.name}else{a.name}
 }
 let ids(a)={
  let records=g("author_orcids").split("\n").map(l=>l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"), "")))
  let fill=records.find(x=>x.len()==2 and x.first()==a.name)
  let v=if fill!=none{fill.last()}else{a.at("orcid",default:"")}
  if ok(v){let url=if v.starts-with("https://"){v}else{"https://orcid.org/"+v};[ #link(url,url)]}else{[]}
 }
 let row(c,n:11pt,a:left,above:0pt,below:0pt,j:false,sticky:false,lead:1pt)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:j)
  align(a,text(size:n,c))
 })
 let title()={
  block(width:100%,below:9pt,sticky:true,stroke:(bottom:.6pt),inset:(bottom:6pt),
   grid(columns:(235.3pt,1fr),align:(left+top,right+top),
    image("mjsl-masthead.png",width:235.3pt,height:56.9pt,fit:"stretch",alt:"Malaysian Journal of Syariah and Law"),
    row([ISSN 2590-4396 (Online)\ ISSN 1985-7454 (Print)],n:8pt,a:right)))
  row(strong(upper(meta.title)),a:center,below:10pt,sticky:true)
 }
 let entries=(("funding",[Funding:]),("conflicts",[Competing interest:]),("ethics",[Ethics approval:]))
 let signed-page=mode!="manuscript" and (not main or people.len()>0 or ok(g("correspondence_email")) or ok(ca) or entries.any(it=>ok(g(it.first()))) or ok(s("acknowledgements")))
 let side(caps,details)={
  row(strong(caps),n:7pt,above:4pt,below:1pt,sticky:true)
  row(details,n:7pt,below:2pt)
 }
 let afil(n,x)=row([#super(numbering("i",n+1))#x],n:9pt,a:center,below:2pt)
 set document(title:meta.title,author:people.map(a=>a.name))
 set text(font:latin-serif,lang:"en",size:11pt,top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(top:60.3pt,right:62.6pt,bottom:72pt,left:72pt),footer:context row(counter(page).display("1"),n:9pt,a:right))
 set par(leading:1pt,spacing:10pt,first-line-indent:0pt,justify:true)
 set footnote(numbering:"1")
 if signed-page{
  title()
  if people.len()>0{
   row(people.map(a=>auth(a)).join([, ],last:[ & ]),n:9pt,a:center,below:6pt,sticky:true)
   for (n,x) in units.enumerate(){afil(n,x)}
   for a in people{let x=ids(a);if ok(x){row([#a.name #x],n:9pt,a:center,below:2pt)}}
   if ok(g("correspondence_email")){let em=g("correspondence_email");row([#text("*") (Corresponding author) e-mail: #link("mailto:"+em,em)],n:9pt,a:center,above:3pt)}
  }
   else {
    if ok(ca){row([*Corresponding author:* #ca],n:9pt,a:center,above:3pt)}
    if ok(g("correspondence_email")){let em=g("correspondence_email");row([#text("*") (Corresponding author) e-mail: #link("mailto:"+em,em)],n:9pt,a:center,above:3pt)}
  }
  for (k,l) in entries{if ok(g(k)){row(strong(l),above:8pt,below:3pt,sticky:true);row(g(k),j:true)}}
  if ok(s("acknowledgements")){row(strong[Acknowledgement],above:8pt,below:3pt,sticky:true);s("acknowledgements")}
 }
 if signed-page and main{pagebreak(weak:true)}
 if main{
  title()
  if signed and mode=="manuscript" and people.len()>0{row(people.map(a=>auth(a)).join([, ],last:[ & ]),n:9pt,a:center,below:6pt,sticky:true);for (n,x) in units.enumerate(){afil(n,x)}}
  let left-col={
   if meta.keywords_list.len()>0{side([Keywords:],meta.keywords_list.join(", "))}
   if ok(g("anonymous_ethics")){side([Ethics approval:],g("anonymous_ethics"))}
  }
  let right-col={
   if ok(s("abstract")){row(strong[ABSTRACT],above:1pt,below:6pt,sticky:true);row(s("abstract"),j:true)}
  }
  if meta.keywords_list.len()>0 or ok(s("abstract")) or ok(g("anonymous_ethics")){
   block(width:100%,above:5pt,below:12pt,stroke:(top:.6pt,bottom:.6pt),
    grid(columns:(2835fr,6374fr),align:left+top,
     grid.cell(inset:(left:0pt,right:12pt,y:7pt),left-col),
     grid.cell(inset:(left:8pt,right:0pt,y:7pt),right-col)))
  }
  show heading:hd=>{
   row(if hd.level==1{strong(hd.body)}else{emph(strong(hd.body))},above:10pt,below:5pt,sticky:true)
  }
  show figure:f=>{show block.where(above:.35em):set block(width:100%);f}
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context row([#strong[#c.supplement #c.counter.display(c.numbering):] #c.body],a:center,above:5pt,below:5pt,sticky:c.supplement==[Table])
  show table:set par(first-line-indent:0pt,leading:1pt,justify:false)
  show table.cell:set align(left+top)
  if ok(s("body")){s("body")}
  if ok(s("bibliography")){
   heading(level:1,numbering:none,outlined:false,[References])
   render-bib(s("bibliography"),size:11pt,leading:1pt,hanging-indent:24pt,entry-spacing:1pt)
  }
  if ok(s("appendix")){s("appendix")}
 }
}