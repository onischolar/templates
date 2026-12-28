#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in ("",none,[])
 let mode=g("output")
 let cover=mode=="title-page" or (not meta.is_blind and mode=="preview" and (meta.authors.len()>0 or ok(g("correspondence_email"))))
 let article=mode!="title-page"
 let authors=if not meta.is_blind{meta.authors}else{()}
 let unit(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let nums(a)=a.affiliation_list.map(unit).filter(x=>x in units).dedup().map(x=>str(units.position(u=>u==x)+1)).join(",")
 let j="Southeast Asian Journal of Agriculture and Allied Sciences"
 let row(v,n:11pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:3.4pt)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
  align(a,text(size:n,v))
 })
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:("Arial",) + latin-sans,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set heading(numbering:none)
 show ref:it=>{let el=it.element;if it.form=="normal" and el!=none and el.func()==heading{link(it.target,el.body)}else{it}}
 set page(paper:"us-letter",margin:1in,background:context{
  if here().page()==1 {image("cover-art.jpeg",width:8.5in,height:11in,alt:j)}
 })
 if cover{
  v(347pt)
  pad(left:74.75pt,right:57.65pt,{
   row(strong(meta.title),n:14pt,below:9pt,sticky:true)
   for a in authors {row([#strong(a.name)#if ok(nums(a)){super(nums(a))}],n:9pt,below:2pt)}
   let email=g("correspondence_email")
   if ok(email){row(emph([#strong[Corresponding Author:] #link("mailto:"+email,email)]),n:9pt,above:6pt,below:7pt)}
   for (i,u) in units.enumerate(){row(emph([#super(str(i+1)) #u]),n:9pt,below:2pt)}
  })
 }
 if article {
  set page(paper:"us-letter",margin:1in,background:none,header-ascent:6pt,footer-descent:18pt,
   header:context{
    if here().page()==locate(<sajaas-start>).page(){
     row(image("blind-masthead.png",width:100%,alt:j),a:center)
    }else{
     let p=counter(page).get().first()
     if calc.odd(p){row(j,n:8pt,a:left)}else{row(meta.title,n:8pt,a:right)}
    }
   },
   footer:context{
    let p=counter(page).get().first()
    if calc.odd(p){row([#j #h(1fr) #str(p)],n:8pt)}
    else{row([#str(p) #h(1fr) #j],n:8pt)}
   })
  if cover{counter(page).update(1)}
  [#metadata(none)<sajaas-start>]
  v(3pt)
  row(strong(meta.title),n:14pt,below:12pt,sticky:true)
  if mode=="manuscript" and authors.len()>0 {
    for a in authors {row([#strong(a.name)#if ok(nums(a)){super(nums(a))}],n:9pt,below:2pt)}
    for (i,u) in units.enumerate(){row(emph([#super(str(i+1)) #u]),n:9pt,below:2pt)}
  }
  let kw=meta.at("keywords_list",default:()).sorted()
  if ok(s("abstract")) or kw.len()>0{
   block(width:100%,inset:8pt,stroke:.8pt+black,radius:24pt,breakable:true,{
    if ok(s("abstract")){row(strong[Abstract],a:center,below:6pt,sticky:true);row(s("abstract"),j:true)}
    if kw.len()>0{row([#strong[Keywords:] #kw.join(", ")],above:5pt)}
   })
  }
  if ok(s("body")) or ok(s("bibliography")) or ok(s("appendix")){v(8pt,weak:true)}
  set par(first-line-indent:.5in,leading:3.4pt,spacing:6pt,justify:true)
  show heading.where(level:1):it=>row(strong(it.body),a:center,above:8pt,below:6pt,sticky:true)
  show heading.where(level:2):it=>row(strong(it.body),above:7pt,below:5pt,sticky:true)
  show heading.where(level:3):it=>row(strong(emph(it.body)),above:7pt,below:5pt,sticky:true)
  show heading.where(level:4):it=>emph(it.body) + [. ]
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):f=>context{
    let gap=text.size+par.leading
    if f.placement==none{set block(above:gap, below:gap);f}
    else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
  }
  show figure.caption:it=>context{
   let a=if it.kind==image{center}else{left}
   row(strong([#it.supplement #it.counter.display(it.numbering)]),a:a,sticky:true)
   row(emph(it.body),a:a,lead:2pt,below:3pt,sticky:true)
  }
  show figure:f=>{
   show block.where(above:.35em):b=>{
    set text(size:10.59pt)
    block(width:100%,above:3pt,b.body)
   }
   f
  }
  show table.cell:set text(size:11pt)
  show table.cell:set align(left+top)
  show table.cell.where(y:0):set align(center+top)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,justify:false)
  if ok(s("body")){oni-run-in-headings(s("body"),levels:(4,))}
  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])


  if not meta.is_blind and mode in ("preview","manuscript") {
    if omitted-slot("acknowledgements") {heading(numbering:none)[Acknowledgments];block(width:100%,slots.at("acknowledgements",default:none));parbreak()}
  }

  if ok(s("bibliography")){
   heading(level:1)[References]
   render-bib(s("bibliography"),size:11pt,leading:3.4pt,hanging-indent:.5in)
  }
  if ok(s("appendix")){oni-run-in-headings(s("appendix"),levels:(4,))}
 }

}
