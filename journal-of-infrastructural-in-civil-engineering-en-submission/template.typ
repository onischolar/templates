#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let name="Journal of Infrastructural in Civil Engineering (JICE)"
 let url="https://publikasi.teknokrat.ac.id/index.php/jice"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let codes(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1)).join(",")
 let row(v,n:12pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:1.7pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,v))
 })
 let title=if ok(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
 set document(title:title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(left:70.55pt,right:73.35pt,top:70.55pt,bottom:70.55pt),
   header-ascent:12.5pt,footer-descent:16pt,
   header:context{
    if here().page()==1{
     place(top+left,dx:12.75pt,dy:15pt,image("jice-emblem.png",width:43.5pt,alt:"JICE journal emblem"))
     place(top+right,dx:-6pt,dy:22pt,block(width:365pt,{
      row(strong(name),n:11pt,a:right,below:3pt)
      row([available online at: #link(url,url)],n:9pt,a:right)
     }))
     place(top+left,dy:63pt,line(length:100%,stroke:1pt))
    }else{
     row(emph(name),n:10pt,a:if calc.odd(here().page()){left}else{right},below:3pt)
     line(length:100%,stroke:.45pt)
    }
   },
   footer:context row(counter(page).display(),n:10pt,a:center))
 set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:1.7pt,spacing:1.7pt)
 v(20pt)
 row(strong(upper(title)),n:16pt,a:center,below:12pt,sticky:true)
 if authors.len()>0{
   row(authors.map(a=>{
     let is-contact=(ok(g("corresponding")) and a.name==g("corresponding")) or a.at("corresponding",default:false)
     let mark=codes(a)+if is-contact{"*"}else{""}
     [#a.name#if ok(mark){super(mark)}]
   }).join([, ],last:[ and ]),n:12pt,a:center,below:12pt,sticky:true)
   for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],n:11pt,a:center,below:3pt,sticky:true)}
   if ok(g("email")){row([*E-mail:* #link("mailto:"+g("email"),g("email"))],n:11pt,a:center,above:4pt,below:6pt)}
 }
 let a=if ok(s("abstract-en")){s("abstract-en")}else{s("abstract")}
 let kw=meta.at("keywords_en_list",default:())
 if kw.len()==0{kw=meta.at("keywords_list",default:())}
 if ok(a) or kw.len()>0{
   block(width:100%,above:4pt,below:5pt,sticky:true,line(length:100%,stroke:1pt))
   pad(x:27pt,{
     if ok(a){row(strong[Abstract],n:11pt,above:6pt,below:6pt,sticky:true);row(a,n:11pt,j:true)}
     if kw.len()>0{row([*Keywords:* #kw.join(", ")],n:11pt,above:6pt,below:6pt)}
   })
   block(width:100%,above:0pt,below:6pt,line(length:100%,stroke:.5pt))
 }
 set heading(numbering:none)
 show heading:h=>row(if h.level==1{strong(upper(h.body))}else if h.level==2{strong(h.body)}else{strong(emph(h.body))},
   above:12pt,below:12pt,sticky:true)
 set math.equation(numbering:"(1)",number-align:right)
 set figure(numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):set block(above:12pt,below:12pt)
 show figure.caption:c=>context row([#c.supplement #c.counter.display(c.numbering). #c.body],n:11pt,a:center,above:6pt,below:6pt,sticky:c.kind==table)
 show table.cell:set text(size:11pt)
 show table.cell:set align(left+top)
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
 show table.cell.where(y:0):set align(center+top)
 show table:set table(inset:5pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
 if ok(s("body")){s("body")}
 let statement(h,x)=if ok(x){heading(level:1)[#h];x}
 if not blind{
   statement("Acknowledgment",s("acknowledgements"))
   statement("Author Contributions",g("contributions"))
   statement("Funding",g("funding"))
 }
 statement("Competing Interests",if blind{g("blind_conflict")}else{g("conflict")})
 statement("Use of AI-assisted Tools",if blind{g("blind_ai")}else{g("ai")})
 if slots.at("bib_entries",default:()).len()>0 or ok(s("bibliography")){heading(level:1)[References];render-bib(s("bibliography"),size:11pt,leading:1.7pt,entry-spacing:1.7pt)}
 if ok(s("appendix")){s("appendix")}
}
