#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let aa=if blind{()}else{meta.authors}
 let journal="The Asian Journal of Professional and Business Studies"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let uu=aa.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let nums(a)=a.affiliation_list.map(unit).filter(u=>u in uu).dedup().map(u=>str(uu.position(x=>x==u)+1)).join(",")
 let cor(a)=a.at("corresponding",default:false) or (ok(g("corresponding_author")) and a.name==g("corresponding_author"))
 let title=if ok(g("title_en")){g("title_en")}else{meta.title}
 set document(title:title,author:aa.map(a=>a.name))
 set text(font:latin-serif,lang:"en",size:10pt,top-edge:1em,bottom-edge:0pt)
 set par(justify:true,leading:2pt,spacing:6pt,first-line-indent:0pt)
 let row(v,n:10pt,a:left,j:false,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(justify:j,leading:2pt,spacing:2pt,first-line-indent:0pt)
   align(a,text(size:n,v))
 })
 let rule()=line(length:100%,stroke:.55pt)
 set page(paper:"us-letter",margin:(left:72pt,right:54pt,top:72pt,bottom:72pt),header-ascent:20pt,footer-descent:18pt,
   header:context if counter(page).get().first()>1{
     row(journal,a:center,below:3pt)
     rule()
   },
   footer:context {
     rule()
     row(counter(page).display(),a:right,above:4pt)
   })
 block(width:100%,below:15pt,sticky:true,{
   grid(columns:(1fr,86pt),column-gutter:16pt,align:(left+top,right+top),[
      #row(strong(journal))
      #row(link("https://journal.uptm.edu.my/index.php/ajpbs"),n:9pt,above:2pt)
      #row([e-ISSN: 2716-666X, ISSN 2462-1072],n:9pt,above:2pt)
   ],image("ajpbs-masthead.png",width:86pt,height:54pt,alt:journal))
   v(2pt)
   rule()
 })
 row(strong(title),n:18pt,a:center,below:9pt,sticky:true)
 if aa.len()>0{
   row(emph(strong(aa.map(a=>{
     let mark=nums(a)+if cor(a){"*"}else{""}
     [#a.name#if ok(mark){super(mark)}]
   }).join([, ]))),n:12pt,below:5pt,sticky:true)
   for (i,u) in uu.enumerate(){row([#super(str(i+1)) #u],below:2pt)}
   let ac=aa.find(cor)
   let cn=if ok(g("corresponding_author")){g("corresponding_author")}else if ac!=none{ac.name}else{""}
   let ce=if ok(g("correspondence_email")){g("correspondence_email")}else if ac!=none{ac.at("email",default:"")}else{""}
   if ok(cn){row([*Corresponding author:* #cn])}
   if ok(ce){row([*Email:* #link("mailto:"+ce,ce)],above:2pt)}
 }
 let kw=meta.at("keywords_list",default:())
 if ok(s("abstract")) or kw.len()>0{
   v(12pt)
   table(columns:(1fr,1fr),inset:(x:5pt,y:8pt),stroke:.55pt,align:left+top,
     [
       #if kw.len()>0{row([#strong[Keywords:] #emph(kw.join(", "))])}
     ],
     [
       #if ok(s("abstract")){
         row(strong[ABSTRACT],below:4pt,sticky:true)
         row(s("abstract"),j:true)
       }
     ])
 }
 if ok(s("body")){pagebreak()}
 set heading(numbering:none)
 show heading:h=>row(if h.level==1{strong(upper(h.body))}else if h.level==2{strong(h.body)}else if h.level==3{emph(h.body)}else{h.body},
   n:if h.level==1{14pt}else if h.level<=3{12pt}else{11pt},a:if h.level==1{center}else{left},above:11pt,below:5pt,sticky:true)
 set figure(numbering:"1")
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):f=>context{
   let gap=text.size+par.leading
   if f.placement==none{block(above:gap,below:gap,f)}
   else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
 }
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:image):set align(left)
 show figure.caption:c=>context row([#strong([#c.supplement #c.counter.display(c.numbering)]) #linebreak() #c.body],below:4pt,sticky:true)
 show table:set text(size:10pt)
 show table:set table(inset:(x:6pt,y:4pt),stroke:none)
 show table.cell:set align(left+top)
 show table.cell:set par(justify:false,leading:2pt,first-line-indent:0pt)
 show table.cell.where(y:0):set align(center+top)
 show table.cell.where(y:0):set text(weight:"bold")
 show table.cell.where(y:0):set table.cell(stroke:(top:.55pt,bottom:.55pt))
 show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
 show footnote.entry:set text(size:8pt)
 if ok(s("body")){s("body")}
 let declared=(
   ("Acknowledgements",if blind{none}else{s("acknowledgements")}),
   ("Author Contributions",if blind{""}else{g("contributions")}),
   ("Conflict of Interest",if blind{g("blind_conflict")}else{g("conflict")}),
   ("Ethics Statement",if blind{g("blind_ethics")}else{g("ethics")}),
   ("Data Availability Statement",if blind{g("blind_data")}else{g("data_availability")}),
   ("Generative AI Use Declaration",if blind{g("blind_ai")}else{g("ai")}),
 )
 for (label,v) in declared{if ok(v){heading(level:1,outlined:false,numbering:none)[#label];v}}
 if slots.at("bib_entries",default:()).len()>0 or ok(s("bibliography")){
   heading(level:1,outlined:false,numbering:none)[References]
   render-bib(s("bibliography"),size:10pt,leading:2pt,hanging-indent:.5in,entry-spacing:4pt)
 }
 if ok(s("appendix")){s("appendix")}
}
