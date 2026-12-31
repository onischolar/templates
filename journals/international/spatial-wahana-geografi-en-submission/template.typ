#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let spatial-body(body,purple,ink,row,ind:false)={
 set heading(numbering:"1.1.")
 show heading:hd=>context{
  let num=if hd.numbering==none{[]}else{[#counter(heading).display(hd.numbering) ]}
  row(text(font:("Arial",)+latin-sans,size:if hd.level==1{12pt}else{10.5pt},fill:if hd.level==1{purple}else{ink},if hd.level==3{emph(num+hd.body)}else{strong(num+hd.body)}),above:if hd.level==1{16pt}else if hd.level==2{11pt}else{8pt},below:if hd.level==1{6pt}else if hd.level==2{5pt}else{4pt},sticky:true)
 }
 show figure:set par.line(numbering:none)
 show table:set par.line(numbering:none)
 show figure:f=>{show block.where(above:.35em):set block(width:100%);f}
 show figure.where(kind:image):set figure(supplement:if ind{[Gambar]}else{[Figure]},numbering:"1")
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:if ind{[Tabel]}else{[Table]},numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.caption:c=>context row(text(font:("Arial",)+latin-sans,size:9pt,[#strong[#c.supplement #c.counter.display(c.numbering).] #c.body]),above:5pt,below:10pt,sticky:c.kind==table)
 set table(stroke:(_,y)=>if y==0{(top:.7pt,bottom:.5pt)}else{none})
 show table:set text(font:("Arial",)+latin-sans,size:9pt)
 show table:set par(first-line-indent:0pt,leading:1pt,justify:false)
 show table.cell:set align(left+top)
 set math.equation(numbering:"(1)")
 body
}
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
 show:oni-academic-defaults
 let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let blind=meta.is_blind
 let authors=if blind{()}else{meta.authors}
 let purple=rgb("#251F5F")
 let ink=rgb("#1A1A2E")
 let muted=rgb("#5B6078")
 let pale=rgb("#EEF0F7")
 let ind=g("paper_language")=="id"
 let u(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
 let units=authors.map(a=>a.affiliation_list.map(u)).flatten().filter(ok).dedup()
 let nums(a)=a.affiliation_list.map(u).filter(x=>x in units).dedup().map(x=>str(units.position(y=>x==y)+1)).join(",")
 let sans(c,n:8.5pt,fill:ink)=text(font:("Arial",)+latin-sans,size:n,fill:fill,c)
 let small(c,s:8.5pt,f:muted)=sans(c,n:s,fill:f)
 let lbl(c)=sans(strong(c),n:8.5pt,fill:purple)
 let row(c,a:left,above:0pt,below:0pt,sticky:false,lead:1.65pt,j:false)=block(width:100%,sticky:sticky,above:above,below:below,{
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:j)
  align(a,c)
 })
 let back(label,c)=if ok(c){row(sans(strong(label),n:9.5pt,fill:purple),above:10pt,below:2.5pt,sticky:true);row(text(size:10pt,c),j:true)}
 let corresponding=g("corresponding_author")
 let article=if ind{[ARTIKEL PENELITIAN]}else{[RESEARCH ARTICLE]}
 set document(title:meta.title,author:authors.map(x=>x.name))
 set text(font:latin-serif,size:11pt,fill:ink,lang:if ind{"id"}else{"en"},top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:(top:76.55pt,bottom:70.85pt,x:70.9pt),
  header:context if here().page()>1{set par.line(numbering:none);row(small([#strong[SPATIAL] #h(8pt)#if blind{[Manuscript for peer review · Confidential]}else{[Wahana Komunikasi dan Informasi Geografi]} #h(1fr) #counter(page).display("1")]));line(length:100%,stroke:.5pt+purple)},
  footer:context {set par.line(numbering:none);if blind{row(small([Confidential manuscript under review.]),a:left)}else if here().page()==1{row(small([Published by LPPM Universitas Negeri Jakarta · CC BY 4.0]),a:left)}})
 set par(leading:1.65pt,spacing:7.65pt,first-line-indent:0pt,justify:true)
 block(width:100%,stroke:(bottom:1.3pt+purple),inset:(bottom:6pt),sticky:true,
  grid(columns:(4700fr,4370fr),align:(left+top,right+top),
   [#text(size:30pt,fill:purple,weight:"bold",tracking:.07em)[SPATIAL]#linebreak()#small[Wahana Komunikasi dan Informasi Geografi]],
   if blind{[#lbl[MANUSCRIPT FOR PEER REVIEW]#linebreak()#small[Anonymised version · Confidential]#linebreak()#small[journal.unj.ac.id/unj/index.php/spatial]]}
   else{[#lbl[E-ISSN 2580-9830 · P-ISSN 1693-1408]#linebreak()#small[journal.unj.ac.id/unj/index.php/spatial]]}))
 set par.line(numbering:if blind{n=>text(size:8pt,str(n))}else{none},numbering-scope:"document",number-clearance:10pt)
 row(sans(strong(article),n:8pt,fill:purple),above:16pt,below:6pt,sticky:true)
 row(text(size:20pt,weight:"bold",meta.title),below:12pt,sticky:true,lead:2pt)
 if ind and ok(g("english_title")){row(emph(text(size:12pt,fill:muted,lang:"en",g("english_title"))),below:12pt,sticky:true)}
 if blind{
  block(width:100%,fill:rgb("#FFF7DA"),inset:(x:8pt,y:6pt),above:4pt,below:9pt,[#lbl[Author information removed for peer review]#linebreak()#small[Identifying author details are omitted from this version.]])
 }else{
   if authors.len()>0{
  row(sans(strong(authors.map(a=>[#a.name#if nums(a)!="" or a.name==corresponding{super(nums(a)+if a.name==corresponding{"*"}else{""})}]).join([, ])),n:10.5pt),below:4pt,sticky:true)
  for (i,v) in units.enumerate(){row(small([#str(i+1) #v]),below:1pt)}
  }
  if ok(g("correspondence_email")){let m=g("correspondence_email");row(small([#text("*") #if ind{[Penulis korespondensi:]}else{[Corresponding author:]} #link("mailto:"+m,m)]),above:3pt,below:1pt)}
  if ok(g("author_orcids")){row(small([ORCID: #g("author_orcids")]),above:2pt)}
 }
 let en-keys={row(lbl[KEYWORDS],below:2pt);row(small(meta.keywords_list.join("; "),s:8pt,f:ink),below:5pt)}
 let id-keys=if ok(g("indonesian_keywords")){row(lbl[KATA KUNCI],above:3pt,below:2pt);row(small(g("indonesian_keywords"),s:8pt,f:ink),below:5pt)}
 let en-ab=if ok(s("abstract")){row(lbl[ABSTRACT],below:3pt,sticky:true);row(text(size:10.5pt,lang:"en",s("abstract")),j:true,below:5pt)}
 let id-ab=if ok(g("indonesian_abstract")){row(lbl[ABSTRAK],below:3pt,sticky:true);row(text(size:10.5pt,lang:"id",g("indonesian_abstract")),j:true,below:5pt)}
 let left-panel={
  if blind{row(lbl[ARTICLE TYPE],below:2pt);row(small(article,s:8pt,f:ink),below:6pt)}
  if ind and not blind{id-keys;en-keys}else{en-keys;id-keys}
 }
 let right-panel=if ind and not blind{id-ab+en-ab}else{en-ab+id-ab}
 block(width:100%,above:9pt,below:8pt,grid(columns:(2700fr,6370fr),align:left+top,grid.cell(fill:pale,inset:8pt,left-panel),grid.cell(inset:(x:9pt,y:8pt),right-panel)))
 if ok(s("body")){spatial-body(s("body"),purple,ink,row,ind:ind)}
 if not blind{
  back(if ind{[Kontribusi Penulis]}else{[Author Contributions]},g("contributions"))
  back(if ind{[Pendanaan]}else{[Funding]},g("funding"))
  back(if ind{[Konflik Kepentingan]}else{[Conflict of Interest]},g("conflicts"))
 }
 if blind{for t in ([Author Contributions],[Funding],[Conflict of Interest]){back(t,[Removed for peer review.])}}
 back(if ind and not blind{[Ketersediaan Data]}else{[Data Availability]},if blind{g("anonymous_data")}else{g("data_availability")})
 back(if ind and not blind{[Pernyataan Penggunaan AI Generatif]}else{[Declaration of Generative AI Use]},g("ai_disclosure"))
 if not blind{back(if ind{[Ucapan Terima Kasih]}else{[Acknowledgements]},s("acknowledgements"))}
 if blind{back([Acknowledgements],[Removed for peer review.])}
 if ok(s("bibliography")){
  row(sans(strong(if ind and not blind{[Daftar Pustaka]}else{[References]}),n:12pt,fill:purple),above:16pt,below:6pt,sticky:true)
  render-bib(s("bibliography"),size:10pt,leading:.85pt,hanging-indent:28.35pt,entry-spacing:4.5pt)
 }
 if ok(s("appendix")){spatial-body(s("appendix"),purple,ink,row,ind:ind)}
}
