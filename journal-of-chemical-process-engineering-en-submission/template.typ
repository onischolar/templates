#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let name="Journal of Chemical Process Engineering"
 let url="https://jurnal.fti.umi.ac.id/index.php/JCPE"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let marks(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>numbering("a",units.position(x=>x==u)+1)).join([,])
 let row(v,n:11pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:1.65pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,top-edge:1em,bottom-edge:0pt,v))
 })
 let title=if ok(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
 set document(title:title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(left:56.9pt,right:56.9pt,top:67.5pt,bottom:84.95pt),header-ascent:6pt,footer-descent:25pt,
  header:context{
   if here().page()==1{
    place(top+left,dx:-3pt,dy:33pt,image("jcpe-masthead.jpg",width:185.25pt,height:60pt,fit:"stretch",alt:"Journal of Chemical Process Engineering"))
    place(top+right,dx:-23pt,dy:36pt,block(width:109pt,{
     row(strong[JCPE],n:10pt,a:right,below:2pt)
     row([ISSN 2655-2957],n:8pt,a:right)
    }))
    place(top+left,dx:-4.9pt,dy:98pt,line(length:486pt,stroke:1.5pt+rgb("#4472c4")))
    place(top+right,dx:56.9pt,dy:44.6pt,rect(width:72.75pt,height:14.25pt,fill:rgb("#4472c4"),stroke:none))
   }else{
    place(top+left,dy:26pt,block(width:465pt,row(text(fill:rgb("#4472c4"),name),n:9pt)))
    place(top+left,dy:41pt,line(length:475pt,stroke:1.5pt+rgb("#4472c4")))
    place(top+right,dx:56.9pt,dy:26.6pt,rect(width:72.75pt,height:14.25pt,fill:rgb("#4472c4"),stroke:none))
   }
  },
  footer:context{
    if here().page()==1{
     line(length:100%,stroke:.45pt)
     grid(columns:(1.4fr,1fr),gutter:12pt,
       {row(strong[Published by],n:9pt,below:3pt)
        row([Department of Chemical Engineering #linebreak() Faculty of Industrial Technology #linebreak() Universitas Muslim Indonesia, Makassar],n:9pt)},
       {if authors.len()>0 and ok(g("email")){row(strong[Corresponding Author],n:9pt,a:right,below:3pt);row(link("mailto:"+g("email"),g("email")),n:9pt,a:right)}})
    }else{
     line(length:100%,stroke:.45pt)
     row([#link(url)[JCPE] #h(1fr) #counter(page).display()],n:9pt)
    }
  })
 set par(justify:true,first-line-indent:(amount:25.2pt,all:true),leading:1.65pt,spacing:1.65pt)
 v(34pt)
 row(strong(if g("article_type")=="review"{[Review Paper]}else{[Research Paper]}),n:11pt,below:6pt,sticky:true)
 row(strong(title),n:12pt,below:8pt,sticky:true)
 if authors.len()>0{
   row(strong(authors.map(a=>{
    let c=(ok(g("corresponding")) and g("corresponding")==a.name) or a.at("corresponding",default:false)
    let m=marks(a)
    [#a.name#if ok(m) or c{super([#if c{"*"}#m])}]
   }).join([, ])),n:11pt,below:7pt,sticky:true)
   for (i,u) in units.enumerate(){row(emph([#super(numbering("a",i+1)) #u]),n:10pt,below:3pt)}
 }
 let a=if ok(s("abstract-en")){s("abstract-en")}else{s("abstract")}
 let kw=meta.at("keywords_en_list",default:())
 if kw.len()==0{kw=meta.at("keywords_list",default:())}
 if ok(a) or kw.len()>0{
   block(width:100%,above:8pt,below:9pt,stroke:.5pt,inset:4pt,{
     if ok(a){row([*ABSTRACT:* #a],n:9pt,j:true,below:6pt)}
     if kw.len()>0{row([*Keywords:* #kw.join("; ")],n:9pt)}
   })
 }
 set heading(numbering:"1.1.")
 show heading:h=>context{
   let n=if h.numbering==none{[]}else{counter(heading).display(h.numbering)}
   let label=if h.level==1{upper(h.body)}else{h.body}
   row(strong(if n==[]{label}else{[#n #label]}),above:8pt,below:4pt,sticky:true)
 }
 set math.equation(numbering:"(1)",number-align:right)
 set figure(numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>context {
   let gap=text.size+par.leading
   if it.placement==none{block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 show figure.caption:c=>context row([*#c.supplement #c.counter.display(c.numbering).* #c.body],
    a:center,below:4pt,sticky:c.kind==table)
 show table.cell:set align(left+top)
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
 show table.cell.where(y:0):set align(center+top)
 show table:set table(inset:4pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
 if ok(s("body")){s("body")}
 if not blind and ok(s("acknowledgements")){heading(level:1,numbering:none)[Acknowledgments];s("acknowledgements")}
 if ok(s("bibliography")){heading(level:1,numbering:none)[References];render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:1.65pt)}
 if ok(s("appendix")){s("appendix")}
}
