#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in ("",none,[])
 let mode = g("output")
 let cover = mode!="manuscript"
 let main=mode!="title-page"
 let people=if meta.is_blind{()}else{meta.authors}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let article=if g("article_type")=="practice"{[Practice Paper]}else{[Academic Research Paper]}
 let row(c,n:12pt,a:left,above:0pt,below:0pt,sticky:false,just:false)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(leading:1pt,spacing:1pt,first-line-indent:0pt,justify:just)
   align(a,text(size:n,c))
 })
 let masthead(title-page:false)=block(width:100%,height:if title-page{174pt}else{158.25pt},below:0pt,
  grid(columns:(240pt,1fr),align:(left+top,right+top),
   pad(left:45.65pt,top:17.45pt,image("turistica-logo.jpeg",width:152.05pt,height:117.1pt,alt:"Turistica - Italian Journal of Tourism")),
   pad(top:17.5pt,row([ISSN (print): 1974-2207#linebreak()ISSN (online): 3034-9842#linebreak()License: #link("https://creativecommons.org/licenses/by/4.0/")[CC BY 4.0]],n:11pt,a:right)),
  ))
 let front(title-page:false)={
  {set par.line(numbering:none);masthead(title-page:title-page);line(length:100%,stroke:3pt)}
  row(strong(emph(article)),above:12pt,below:7pt,sticky:true)
  row(strong(meta.title),n:16pt,below:if title-page{35.5pt}else{19pt},sticky:true)
 }
 let abstract()={
  let fields=(("purpose",[Purpose]),("methods",[Design/methodology/approach]),("originality",[Originality/value]),("implications",[Practical implications]))
  if fields.any(q=>ok(g(q.first()))) or ok(s("abstract")){
   row(strong[Abstract],below:3pt,sticky:true)
   if fields.any(q=>ok(g(q.first()))){
    for (k,l) in fields {if ok(g(k)){row([#strong(l) – #g(k)],below:3pt,just:true)}}
   }else{row(s("abstract"),just:true)}
  }
  if meta.keywords_list.len()>0{row([#strong[Keywords:] #meta.keywords_list.join("; ")],above:6pt,sticky:true)}
  if ok(g("jel_codes")){row([#strong[JEL Codes:] #g("jel_codes")],above:3pt,sticky:true)}
 }
 let info(a)={
  let entries=g("author_ids").split("\n").map(l=>l.split(" | "))
  let e=entries.find(x=>x.len()==4 and x.first()==a.name)
  let mail=if e!=none and ok(e.at(1)){e.at(1)}else{a.at("email",default:"")}
  let orcid=if e!=none and ok(e.at(2)){e.at(2)}else{a.at("orcid",default:"")}
  let scopus=if e!=none{e.at(3)}else{""}
  for unit-name in a.affiliation_list.map(unit).filter(ok).dedup(){row(unit-name,below:12pt,sticky:true)}
  if ok(mail){row(link("mailto:"+mail,mail),below:12pt,sticky:ok(orcid) or ok(scopus))}
  if ok(orcid){let url=if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid};row(link(url,url),below:12pt,sticky:ok(scopus))}
  if ok(scopus){row([Scopus ID: #scopus],below:12pt)}
 }
 set document(title:meta.title,author:people.map(p=>p.name))
 set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(x:53.85pt,y:72pt),header:context {set par.line(numbering:none);block(width:100%,above:11pt,line(length:100%,stroke:.75pt))},footer:context {set par.line(numbering:none);row(counter(page).display("1"),a:right,n:10pt)})
 set par(leading:1pt,spacing:1pt,first-line-indent:0pt,justify:true)
 if cover{
  front(title-page:true)
  for a in people{
   row(strong(a.name)+if a.name==g("corresponding_author"){[ (Corresponding author)]}else{[]},sticky:true,above:9pt,below:12pt)
   info(a)
  }
  abstract()
  if ok(s("acknowledgements")){row(strong[Acknowledgements],above:10pt,sticky:true);s("acknowledgements")}
  if ok(g("funding")){row(strong[Funding],above:10pt,sticky:true);g("funding")}
  if ok(g("conflicts")){row(strong[Conflict of interest],above:10pt,sticky:true);g("conflicts")}
 }
 if cover and main{pagebreak(weak:true)}
 if main{
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-clearance:7pt)
  front()
  if not meta.is_blind and mode=="manuscript"{for a in people{row(strong(a.name),sticky:true,above:9pt,below:12pt);info(a)}}
  abstract()
  set heading(numbering:(..ns)=>numbering("1.",..ns))
  show heading:hd=>context{
   let label=if hd.level<=3 and hd.numbering!=none{[#counter(heading).display(hd.numbering) ]}else{[]}
   row(label+hd.body,above:15.6pt,below:15.6pt,sticky:true)
  }
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show figure:f=>{show block.where(above:.35em):set block(width:100%);f}
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>context{
   let cap=[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]
   let w=if c.supplement==[Figure]{21pt}else{0pt}
   row(pad(left:w,cap),above:6pt,below:4pt,sticky:true)
  }
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:1.1pt,justify:false)
  show table.cell:set align(left+top)
  let prose(c) = {
   set par(leading:3pt,spacing:3pt,first-line-indent:(amount:17pt,all:true))
   show footnote.entry:set par(first-line-indent:0pt)
   show figure:set par(first-line-indent:0pt)
   show table.cell:set par(first-line-indent:0pt)
   c
  }
  if ok(s("body")){prose(s("body"))}
  if ok(s("appendix")){heading(level:1,numbering:none,outlined:false,[Appendix]);prose(s("appendix"))}
  if ok(s("bibliography")){
   heading(level:1,numbering:none,outlined:false,[References])
   render-bib(s("bibliography"),size:12pt,leading:1pt,hanging-indent:.5in,entry-spacing:1pt)
  }
 }
}
