#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:none)
 let g(k)=meta.at(k,default:"")
 let ok(v)=v not in (none,"",[])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let refs(a)=a.affiliation_list.map(unit).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
 let row(c,n:8pt,a:left,above:0pt,below:0pt,just:false,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(first-line-indent:0pt,leading:1.3pt,spacing:1.3pt,justify:just)
  align(a,text(size:n,c))
 })
 let email=g("correspondence_email")
 let cor=g("corresponding_author")
 let auth(a)={
  let i=refs(a)
  let star=a.name==cor and ok(cor)
  [#a.name#if i.len()>0 or star{super(i.join(",")+if star{"*"}else{""})}]
 }
 let line(k,v)=if ok(v){row([#strong(k) #v],above:6pt,just:true)}
 let num(..n)={let x=n.pos();if x.len()==1{str(x.first())+".0"}else{x.map(str).join(".")}}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:("Arial",)+latin-sans,size:8pt,lang:"en",top-edge:1em,bottom-edge:0pt)
 set page(paper:"us-letter",margin:(top:63.05pt,right:37.9pt,bottom:72pt,left:72pt),header-ascent:25pt,
  header:context {
   row(strong(counter(page).display("1")),a:right,below:1.25pt)
   row(grid(columns:(72pt,1fr),strong([Article]),[Journal of Asian Geography]))
  })
 set par(first-line-indent:(amount:36pt,all:true),leading:1.3pt,spacing:1.3pt,justify:true)
 set heading(numbering:num)
 show heading:hd=>context{
  let v=if hd.numbering==none{hd.body}else{
   let prefix=counter(heading).display(hd.numbering)
   let w=calc.max(18pt,measure(box(prefix)).width + 4pt)
   grid(columns:(w,1fr),prefix,hd.body)
  }
  row(if hd.level==1{strong(v)}else{text(weight:"regular",style:"italic",v)},above:5pt,below:2pt,sticky:true)
 }
 show figure:f=>{show block.where(above:.35em):set block(width:100%);f}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:table):g=>{
    let t=if g.body.func()==table{g.body}else if g.body.func()==[].func(){g.body.children.find(x=>x.func()==table)}else{none}
    if t!=none and t.children.len()<=1+t.columns.len()*3{g}else{
      block(width:100%,breakable:true,{
        if g.caption!=none{block(sticky:true,above:0pt,below:g.gap,g.caption)}
        show block:set block(breakable:true)
        g.body
      })
    }
 }
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
 show figure.where(kind:image):set figure.caption(position:bottom)

 show figure.caption:c=>context {
  let label=[#c.supplement #c.counter.display(c.numbering): #c.body]
  if c.supplement==[Table]{row(pad(left:36pt,label),above:3pt,below:2pt,sticky:true)}
  else{row(label,a:center,above:2pt,below:3pt)}
 }
 show table:set par(first-line-indent:0pt,leading:1.3pt,justify:false)
 show table.cell:set align(left+top)
 row(strong(meta.title),n:10pt,a:center,below:7pt,sticky:true)
 if named and authors.len()>0{
  row(authors.map(auth).join([, ]),a:center,below:5pt,sticky:true)
  for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],a:center,below:1.3pt)}
  if ok(email){row([#text("*")Correspondence: #link("mailto:"+email,email)],a:center,above:4pt,below:6pt)}
 }
 if ok(s("abstract")){row([#strong[Abstract:] #s("abstract")],above:8pt,below:6pt,just:true)}
 if meta.keywords_list.len()>0{row([Keywords: #meta.keywords_list.join("; ")],below:7pt,just:true,sticky:true)}
 if ok(s("body")){s("body")}
 if named{
  line([Acknowledgement:],s("acknowledgements"))
  line([Data Availability:],g("data_availability"))
  line([Author Contributions:],g("contributions"))
  line([Conflicts of Interest:],g("conflicts"))
  line([Ethics Statement:],g("ethics"))
 }
 if ok(s("bibliography")){
  heading(level:1,numbering:none,outlined:false,[References])
  render-bib(s("bibliography"),size:8pt,leading:1.3pt,entry-spacing:1.3pt,hanging-indent:.5in)
 }
 if ok(s("appendix")){s("appendix")}
}
