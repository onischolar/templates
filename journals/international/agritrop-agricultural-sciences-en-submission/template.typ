#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic",if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if code=="zh"{zh}else{en})
  }
 show: oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let j="AGRITROP: Jurnal Ilmu-ilmu Pertanian"
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let units-for(a)=a.affiliation_list.map(unit).filter(u=>u in units).dedup().map(u=>numbering("a",units.position(x=>x==u)+1))
 let row(v,n:11pt,a:left,above:0pt,below:0pt,sticky:false,j:false,lead:2pt)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,justify:j,leading:lead,spacing:lead)
   align(a,text(size:n,top-edge:1em,bottom-edge:0pt,v))
 })
 let title=if ok(meta.at("title_en",default:"")){meta.title_en}else{meta.title}
 set document(title:title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:11pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(left:70.9pt,right:70.9pt,top:70.9pt,bottom:62pt),
   footer-descent:0pt,footer:context move(dy:6pt,block(width:100%,fill:luma(231),height:30pt,inset:8pt,align(center,text(size:11pt,counter(page).display())))))
 set par(first-line-indent:(amount:1cm,all:true),justify:true,leading:1.65pt,spacing:1.65pt)
 block(width:100%,height:88pt,breakable:false,above:0pt,below:12pt,sticky:true,{
   place(top+left,dx:4.5pt,dy:-12.7pt,image("agritrop-university.jpg",width:57pt,height:77.25pt,alt:"AGRITROP journal cover"))
   place(top+right,dx:-3pt,dy:-13.75pt,image("agritrop-cover.png",width:54pt,height:80.25pt,alt:"AGRITROP journal emblem"))
   move(dy:-15pt,pad(left:71.25pt,right:57pt,{
     row(strong(j),n:12pt,below:3pt)
     row(emph[(Journal of Agricultural Sciences)],n:12pt,below:8pt)
     row([P-ISSN: 1693-2897, E-ISSN: 2502-0455],n:9pt,below:4pt)
     row([Journal homepage: #link("https://ejurnal.unmuhjember.ac.id/index.php/AGRITROP")[AGRITROP]],n:9pt)
   }))
   place(bottom+left,dy:-14pt,line(length:100%,stroke:1pt))
 })
 row(strong(title),n:14pt,below:6pt,sticky:true)
 if authors.len()>0{
   row(strong(authors.map(a=>{
     let c=(ok(g("corresponding")) and g("corresponding")==a.name) or a.at("corresponding",default:false)
     let mark=units-for(a).join([,])
     [#a.name#if ok(mark) or c{super([#mark#if c {"*"}])}]
   }).join([, ])),n:12pt,below:6pt,sticky:true)
   for (i,u) in units.enumerate(){row([#super(numbering("a",i+1)) #u],n:10pt,below:2pt)}
 }
 let a=if ok(s("abstract-en")){s("abstract-en")}else{s("abstract")}
 let kw=meta.at("keywords_en_list",default:())
 if kw.len()==0{kw=meta.at("keywords_list",default:())}
 if ok(a) or kw.len()>0{
   let details={
     row(strong[Article History:],n:10pt,below:3pt)
     row([Accepted:],n:10pt,below:3pt)
     row([Published:],n:10pt,below:9pt)
     if kw.len()>0{row([*Keywords:* #kw.join("; ")],n:10pt,below:8pt)}
     if authors.len()>0 and (ok(g("corresponding")) or ok(g("email"))){
       row(strong[Corresponding Author:],n:10pt,below:3pt)
       if ok(g("corresponding")){row(g("corresponding"),n:10pt,below:2pt)}
       if ok(g("email")){row(link("mailto:"+g("email"),g("email")),n:10pt,below:2pt)}
     }
   }
   block(width:100%,above:7pt,below:10pt,{
     table(columns:(3261fr,5811fr),align:left+top,inset:5pt,stroke:none,
       table.hline(stroke:.6pt), table.header(row(strong[ARTICLE INFO],n:10pt),row(strong[A B S T R A C T],n:10pt)),
       table.hline(stroke:.5pt),details,row(a,n:10pt,j:true,lead:1.6pt),
       table.hline(stroke:.6pt))
   })
 }
 set heading(numbering:none)
 show heading:h=>row(if h.level==1{strong(upper(h.body))}else{strong(h.body)},above:10pt,below:4pt,sticky:true)
 set figure(numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:image):it=>context {
   let gap=text.size+par.leading
   if it.placement==none {block(above:gap,below:gap,it)}
   else {set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));it}
 }
 show figure.caption:c=>context row([*#c.supplement #c.counter.display(c.numbering).* #c.body],
    a:if c.kind==table{left}else{center},below:4pt,sticky:c.kind==table)
 show table.cell:set align(left+top)
 show table.cell:set par(justify:false,first-line-indent:0pt,leading:2pt)
 show table.cell.where(y:0):set align(center+top)
 show table:set table(inset:4pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
 show figure:f=>{
   show block.where(above:.35em):b=>{set text(size:11.8pt);block(width:100%,above:3pt,below:8pt,b.body)}
   f
 }
 if ok(s("body")){s("body")}
 if not blind and ok(s("acknowledgements")){heading(level:1)[Acknowledgments];s("acknowledgements")}
 let ai=if blind{g("blind_ai")}else{g("ai")}
 let conflict=if blind{g("blind_conflict")}else{g("conflict")}
 let contributions=if blind{""}else{g("contributions")}
 let funding=if blind{""}else{g("funding")}
 let declarations=(("AI Statement",ai),("Author Contributions",contributions),("Funding Statement",funding),("Conflict of Interest Statement",conflict))
 if declarations.any(x=>ok(x.last())){
   row(strong[PUBLICATION ETHICS AND TRANSPARENCY STATEMENTS],n:10pt,above:10pt,below:4pt,sticky:true)
   for (label,value) in declarations{
     if ok(value){row(strong(label),n:10pt,above:4pt,below:2pt,sticky:true);row(value,n:10pt,j:true)}
   }
 }
 if ok(s("bibliography")){heading(level:1)[References];render-bib(s("bibliography"),size:11pt,leading:1.65pt,hanging-indent:1cm)}
 if ok(s("appendix")){s("appendix")}
  if s("abstract") not in (none,[],[ ],"") and s("abstract-en") not in (none,[],[ ],"") and s("abstract")!=s("abstract-en") {block(width:100%,oni-export-notice("The English abstract field is used. The other abstract remains in the manuscript.","当前使用英文摘要栏；另一摘要仍保留在原稿。","目前使用英文摘要欄；另一摘要仍保留在原稿。"))}
}
