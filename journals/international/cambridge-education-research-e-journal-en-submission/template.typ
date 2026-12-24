#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
show:oni-academic-defaults
let g(k)=meta.at(k,default:"")
let s(k)=slots.at(k,default:none)
let ok(v)=v not in (none,"",[])
let named=not meta.is_blind
let au=if named{meta.authors}else{()}
let u(x)=if ok(x.at("name_en",default:"")){x.name_en}else{x.name}
let us=au.map(x=>x.affiliation_list).flatten().map(u).filter(ok).dedup()
let ids(a)=a.affiliation_list.map(u).filter(x=>x in us).dedup().map(x=>str(us.position(y=>y==x)+1))
let blue=rgb("#0F4761")
let ln(c,n:12pt,a:0pt,b:0pt,sticky:false)=block(width:100%,above:a,below:b,sticky:sticky,{set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false);text(size:n,c)})
set document(title:meta.title,author:au.map(a=>a.name))
set page(paper:"a4",margin:1in)
set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
set par(first-line-indent:(amount:28.35pt,all:false),leading:2pt,spacing:8pt,justify:true)
set heading(numbering:none)
show heading:h=>{let k=calc.min(h.level,3);let space=((12pt,10pt),(10pt,10pt),(8pt,8pt)).at(k - 1);ln(text(fill:blue,weight:if k<=2{"bold"}else{"regular"},style:if k>1{"italic"}else{"normal"},h.body),n:14pt,a:space.first(),b:space.last(),sticky:true)}
show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
show figure.where(kind:table):set figure.caption(position:top)
set figure.caption(separator:[. ])
show figure.caption:set text(size:10pt)
show figure.caption:set par(first-line-indent:0pt,leading:2pt,justify:false)
show figure.caption.where(position:top):c=>block(width:100%,above:12pt,below:3pt,sticky:true,align(left,c))
show figure.caption.where(position:bottom):c=>block(width:100%,above:3pt,below:12pt,align(left,c))

show table.cell:set align(left+top)
show table:set par(first-line-indent:0pt,justify:false,leading:2pt)
set table(stroke:.5pt)
show quote.where(block:true):q=>block(width:100%,inset:(x:42.55pt),above:8pt,below:8pt,{set text(size:11pt);set par(first-line-indent:0pt,leading:2pt,justify:true);q.body})
ln(text(fill:blue,weight:"bold",meta.title),n:16pt,a:6pt,b:14pt,sticky:true)
if ok(s("abstract")){ln([#strong[Abstract:] #s("abstract")],b:7pt)}
if au.len()>0{ln(au.map(a=>{let ii=ids(a);[#a.name#if us.len()>1 and ii.len()>0{super(ii.join(","))}]}).join([, ]),n:11pt,b:6pt,sticky:true);for(i,v) in us.enumerate(){ln(emph([#if us.len()>1{super(str(i+1))} #v]),n:11pt,b:6pt,sticky:true)}}
if meta.keywords_list.len()>0{block(width:100%,inset:(left:28.35pt),above:6pt,below:6pt,sticky:true,{set par(first-line-indent:0pt,justify:false);strong([Keywords: #meta.keywords_list.join("; ")])})}
if ok(g("word_count")){ln([Word count: #g("word_count")],n:11pt,b:6pt,sticky:true)}
if ok(s("body")){s("body")}
if named and ok(s("acknowledgements")){heading(level:1,[Acknowledgements]);s("acknowledgements")}
for (lab,k) in (([Competing interests],"conflict"),([Funding],"funding"),([Ethical approval],"ethics"),([Informed consent],"consent"),([Data availability],"availability")){let value=if named{g(k)}else{g(k+"_blind")};if ok(value){ln([#strong(lab): #value],a:6pt)}}
if ok(s("bibliography")){heading(level:1,[References]);render-bib(s("bibliography"),size:12pt,leading:2pt,hanging-indent:36pt,entry-spacing:8pt)}
if ok(s("appendix")){s("appendix")}
}
