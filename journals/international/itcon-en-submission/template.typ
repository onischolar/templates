#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let blind=meta.at("is_blind",default:false)
 let authors=if blind{()}else{meta.at("authors",default:())}
 let s(k)=slots.at(k,default:[])
 let value(x)=if x==none{""}else{x}
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:10pt,lang:"en",top-edge:1em,bottom-edge:0pt,fill:black)
 set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:40mm),header:none,footer-descent:10mm,footer:context align(left,text(size:8pt,style:"italic",counter(page).display("1"))))
 set par(leading:2pt,spacing:6pt,first-line-indent:0pt,justify:true)
 set list(indent:1cm,body-indent:10mm)
 set enum(indent:1cm,body-indent:10mm)
 show list:set par(justify:false)
 show enum:set par(justify:false)
 let left-block(c,gap:12pt,sticky:false)=block(width:100%,above:gap,below:0pt,sticky:sticky,align(left,{set par(justify:false);c}))
 left-block(text(size:14pt,weight:"bold",upper(meta.title)),gap:0pt,sticky:true)
 for a in authors {
  let units=a.at("affiliation_list",default:()).map(u=>{let e=value(u.at("name_en",default:""));if e!=""{e}else{value(u.at("name",default:""))}}).filter(x=>x!="").dedup()
  let role=value(a.at("role",default:""));let oid=value(a.at("orcid",default:""));let mail=value(a.at("email",default:""))
  left-block(text(style:"italic",weight:"bold",{a.name;if role!=""{[, ];role};if units.len()>0{linebreak();units.join("; ")};if oid!=""{linebreak();[ORCID: ];oid};if mail!=""{linebreak();mail}}),sticky:true)
 }
 if s("abstract")!=[]{left-block(text(style:"italic",[#strong[SUMMARY:] #s("abstract")]))}
 let kws=meta.at("keywords_list",default:());if kws.len()>0{left-block(text(style:"italic",[#strong[KEYWORDS:] #kws.join(", ")]))}
 set heading(numbering:(..ns)=>{let n=ns.pos();n.map(str).join(".")+(if n.len()==1{"."}else{""})})
 show heading.where(level:4):set heading(numbering:none)
 show heading: it=>left-block(text(size:if it.level<=2{12pt}else{10pt},weight:"bold",context{if it.numbering!=none{counter(heading).display(it.numbering);h(.33em)};if it.level==1{upper(it.body)}else{it.body}}),gap:if it.level<=2{12pt}else{6pt},sticky:true)
 show raw.where(block:true):set text(font:mono-stack,size:8pt)
 show raw.where(block:true):set par(leading:2pt,justify:false)
 show raw.where(block:true):it=>pad(left:1cm,it)
 set figure.caption(separator:[: ])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:it=>block(width:100%,above:0pt,below:0pt,sticky:it.kind==table,align(left,text(size:10pt,style:"italic",{set par(justify:false);if it.numbering!=none{[#it.supplement #context it.counter.display(it.numbering): ]};it.body})))
 show figure.where(kind:image):it=>context{if it.placement==none{block(above:12pt,below:12pt,it)}else{set place(clearance:calc.max(12pt.to-absolute(),place.clearance.to-absolute()));it}}
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set block(above:12pt,below:12pt,breakable:true)
 set table(stroke:(_,y)=>if y==0{(top:.6pt,bottom:.45pt)},inset:(x:4pt,y:2pt),align:left+top)
 show table:set text(size:8pt)
 show table:set par(justify:false,first-line-indent:0pt)
 let ruled-table(t)={
   if t.func()!=table{return t}
   let (children,..fields)=t.fields()
   let hd=children.at(0,default:none)
   if hd!=none and hd.func()==table.header and not children.any(v=>v.func()==table.hline or v.func()==table.footer){
     let (children:cells,..header-fields)=hd.fields()
     table(..fields,stroke:none,table.header(..header-fields,table.hline(stroke:.6pt),..cells,table.hline(stroke:.45pt)),..children.slice(1),table.footer(table.hline(stroke:.6pt)))
   }else{t}
 }
 show figure.where(kind:table):it=>{
   let p=oni-parts(it)
   if p==none{return it}
   block(above:12pt,below:12pt,breakable:true,{
     set par(first-line-indent:0pt)
     p.words
     p.captions
     v(figure.gap,weak:true)
     align(left,ruled-table(p.body))
     if p.note!=none{block(above:.35em,align(left,text(size:.85em,p.note)))}
     p.footnotes
   })
 }
 set math.equation(numbering:"(1)",number-align:right)
 show math.equation.where(block:true):it=>pad(x:1cm,it)
 slots.body
 if not blind and s("acknowledgements")!=[]{left-block(text(size:12pt,weight:"bold",[ACKNOWLEDGEMENTS]),sticky:true);s("acknowledgements")}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){left-block(text(size:12pt,weight:"bold",[REFERENCES]),sticky:true);render-bib(s("bibliography"),size:10pt,leading:2pt,entry-spacing:6pt,hanging-indent:10mm)}
 if s("appendix")!=[]{left-block(text(size:12pt,weight:"bold",[APPENDIX A]),sticky:true);s("appendix")}
}
