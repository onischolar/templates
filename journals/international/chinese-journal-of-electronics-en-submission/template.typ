#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let titlefile=not meta.is_blind and g("output")=="title-page"
 let named=not meta.is_blind and (titlefile or g("output")=="preview")
 let authors=if named{meta.authors}else{()}
 let unit-name(x)=if ok(x.at("name_en",default:"")){x.name_en}else{x.name}
 let units(a)=a.affiliation_list.map(unit-name).filter(ok).dedup()
 let all=authors.map(units).flatten().dedup()
 let nums(a)=units(a).map(x=>str(all.position(y=>y==x)+1)).join(",")
 let row(v,n:10pt,font:latin-serif,top:0pt,bot:0pt,sticky:false)=block(width:100%,above:top,below:bot,sticky:sticky,{
  set par(first-line-indent:0pt,leading:n*.2,spacing:n*.2,justify:false)
  text(font:font,size:n,v)
 })
 let ab=s("abstract")
 let kw=meta.keywords_list.join(", ")
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:15pt,leading:2pt,spacing:2pt,justify:true)
 if titlefile{
  set page(paper:"a4",margin:(x:90pt,y:72pt),header:row([Title Page – Chinese Journal of Electronics],n:9pt),header-ascent:20.7pt)
  v(2pt)
  row([#strong[Title:] #meta.title],n:22pt,bot:15.6pt)
  row([#strong[Authors:] #authors.map(a=>[#a.name#if units(a).len()>0{super(nums(a))}]).join([, ],last:[, and ])],n:12pt,bot:15.6pt)
  row(strong([Institutions:]),n:10.5pt,sticky:true)
  for (i,x) in all.enumerate(){row([#str(i+1). #x],n:9pt,bot:6.6pt)}
  if ok(s("acknowledgements")) or ok(g("funding")){
   row(strong([Acknowledgements:]),n:10.5pt,top:15.6pt,sticky:true)
   if ok(s("acknowledgements")){row(s("acknowledgements"),n:9pt)}
   if ok(g("funding")){row(g("funding"),n:9pt)}
  }
  if ok(ab){row(strong([Abstract:]),n:10.5pt,top:15.6pt,sticky:true);row(ab,n:10.5pt)}
  if meta.keywords_list.len()>0{row(strong([Keywords:]),n:10.5pt,top:15.6pt,sticky:true);row(kw,n:10.5pt)}
  if ok(g("contact")) or ok(g("telephone")) or ok(g("email")){
   row(strong([Correspondence information:]),n:10.5pt,top:15.6pt,sticky:true)
   let contact=(g("contact"),if ok(g("telephone")){[Telephone number: #g("telephone")]},if ok(g("email")){[Email: #g("email")]}).filter(ok)
   row(contact.join([, ]),n:9pt)
  }
 }else{
  set page(width:210mm,height:280mm,columns:2,margin:(x:48.9pt,top:77pt,bottom:62pt),
    header:context{
     if counter(page).get().first()==1{row([Chinese Journal of Electronics],n:9pt)}
     else{
      grid(columns:(1fr,23pt),column-gutter:8pt,row(meta.title,n:9pt),align(right,counter(page).display("1")))
      line(length:100%,stroke:.3pt)
     }
    })
  set columns(gutter:12pt)
  place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,{
  if named{row(emph([Named preview. Upload the anonymous manuscript and the separate title page.]),n:9pt,bot:9pt)}
  row([Research Article],n:14.3pt,top:47pt,bot:13pt,sticky:true)
  row(strong(meta.title),n:21pt,bot:if named{20pt}else{16pt},sticky:true)
  if named and authors.len()>0{
   row(authors.map(a=>[#a.name#if units(a).len()>0{super(nums(a))}]).join([, ],last:[, and ]),n:12pt,bot:13pt)
   for (i,u) in all.enumerate(){row([#str(i+1). #emph(u)],n:9pt)}
  }
  if ok(ab){row([#strong[Abstract] — #ab],n:7.6pt,font:latin-sans,top:8pt,bot:4pt)}
  if meta.keywords_list.len()>0{row([#strong[Keywords] — #kw],n:7.6pt,font:latin-sans,bot:10pt)}
  }))
  set heading(numbering:(..n)=>{
    let a=n.pos()
    if a.len()==1{numbering("I.",a.last())}
    else if a.len()==2{numbering("1.",a.last())}
    else if a.len()==3{numbering("1)",a.last())}
    else{numbering("(a)",a.last())}
  })
  show heading:h=>context {
   let size=if h.level==1{11pt}else{10pt}
   let value=[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]
   row(if h.level<=2{strong(value)}else{value},n:size,top:8pt,bot:if h.level==1{5pt}else{2pt},sticky:true)
  }
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.caption:c=>context{
   row(align(left,[#strong[#c.supplement #c.counter.display(c.numbering)] #c.body]),n:8pt,sticky:c.position==top)
  }

  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,justify:false)
  set table(stroke:none,align:left+top)
  set math.equation(numbering:"(1)")
  {
   if ok(s("body")){s("body")}
   if named and (ok(s("acknowledgements")) or ok(g("funding"))){
    row(strong([Acknowledgements]),n:11pt,top:8pt,bot:4pt,sticky:true)
    if ok(s("acknowledgements")){s("acknowledgements")}
    if ok(g("funding")){g("funding")}
   }
   if (slots.at("bibliography", default: none) not in (none, [], [ ])){
    row(strong([References]),n:11pt,top:8pt,bot:4pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:2pt,hanging-indent:14pt,entry-spacing:2pt)
   }
   if ok(s("appendix")){s("appendix")}
  }
 }
}
