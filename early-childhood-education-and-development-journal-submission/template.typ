#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(x)=x not in (none,"",[])
 let authors=if meta.is_blind{()}else{meta.authors}
 let id=g("article_language")=="id"
 let unit(y)=if not id and ok(y.at("name_en",default:"")){y.name_en}else{y.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let tag(a)=a.affiliation_list.map(unit).filter(x=>x in units).dedup().map(x=>str(units.position(u=>u==x)+1)).join(",")
 let em=g("correspondence_email")
 let cor=g("corresponding_author")
 let author(a)=[#a.name#if units.len()>1 and ok(tag(a)){super(tag(a))}#if a.name==cor or (ok(em) and a.at("email",default:"")==em){text("*")}]
 let title="Early Childhood Education and Development Journal"
 let journal="https://jurnal.uns.ac.id/ecedj"
 let row(c,n:12pt,a:left,above:0pt,below:0pt,j:false,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:j)
  align(a,text(size:n,c))
 })
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:if id{"id"}else{"en"},top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(top:72pt,bottom:62pt,left:77.95pt,right:56.65pt),
  footer-descent:4pt,footer:context{
   line(length:100%,stroke:.75pt+black)
   row([#counter(page).display() | Page],n:10pt,above:3pt)
  })
 set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:12pt)
 set heading(numbering:none)
 show heading.where(level:1):it=>row(strong(upper(it.body)),above:10pt,below:5pt,sticky:true)
 show heading.where(level:2):it=>row(strong(it.body),above:7pt,below:4pt,sticky:true)
 show heading.where(level:3):it=>row(emph(strong(it.body)),above:6pt,below:3pt,sticky:true)
 show figure.where(kind:image):set figure(supplement:if id {[Gambar]} else {[Figure]})
 show figure.where(kind:table):set figure(supplement:if id {[Tabel]} else {[Table]})
 show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
 show figure.where(kind:image):f=>context {
   let gap=text.size+par.leading
   if f.placement==none {block(above:gap,below:gap,f)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
 }
 show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
 show figure.caption:it=>row(it,sticky:it.kind==table)
 show figure:f=>{
  show block.where(above:.35em):set block(width:100%)
  f
 }
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
 show table.cell:set align(left+top)
 let z=.55pt+black
 block(width:100%,above:8pt,below:18pt,
  stroke:(top:z,bottom:z),inset:(x:7pt,y:6pt),
  grid(columns:(51pt,1fr,55.95pt),gutter:6pt,align:center+horizon,
   image("journal-left.png",width:51pt,alt:"Universitas Sebelas Maret"),
   row([#strong(title)\ #link(journal,journal)\ #text(fill:rgb("#0070c0"),weight:"bold")[ISSN: 2684-7442 (Print) 2716-0637 (Online)]],n:12pt,a:center),
   image("journal-right.png",width:55.95pt,alt:"Early Childhood Education and Development Journal")
  ))
 row(strong(upper(meta.title)),n:14pt,a:center,below:10pt,sticky:true)
 if authors.len()>0{
  row(strong(authors.map(author).join([, ])),a:center,below:4pt)
  for (i,u) in units.enumerate(){row([#if units.len()>1{super(str(i+1))}#u],a:center,below:2pt)}
  if ok(em){row([#strong[Corresponding author:] #link("mailto:"+em,em)],a:center,below:6pt)}
 }
 let front(l,k,b,v)={
  if ok(b){row(strong(l),n:9pt,above:8pt,below:2pt,sticky:true);row(b,n:9pt,j:true)}
  if ok(v){row([#strong(emph(k)) #v],n:9pt,above:3pt,below:2pt,j:true)}
 }
 let kw=meta.at("keywords_list",default:()).join("; ")
 front([ABSTRAK],[Kata Kunci:],if id{s("abstract")}else{g("abstract_id")},if id{kw}else{g("keywords_id")})
 front([ABSTRACT],[Keywords:],if id{g("abstract_en")}else{s("abstract")},if id{g("keywords_en")}else{kw})
 if ok(s("body")){s("body")}
 if not meta.is_blind and ok(s("acknowledgements")){
  heading(level:1,if id {[Ucapan Terima Kasih]} else {[Acknowledgments]});s("acknowledgements")
 }
 if ok(s("bibliography")){
  heading(level:1,if id {[Daftar Pustaka]} else {[References]})
  render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:.5in,entry-spacing:12pt)
 }
 if ok(s("appendix")){s("appendix")}
}
