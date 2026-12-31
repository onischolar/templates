#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
 show:oni-academic-defaults
 let s(k)=slots.at(k,default:none)
 let g(k)={let x=meta.at(k,default:"");if x==none{""}else{x}}
 let ok(v)=v not in (none,"",[])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let units=authors.map(a=>a.affiliation_list.map(unit)).flatten().filter(ok).dedup()
 let marks(a)=a.affiliation_list.map(unit).filter(x=>x in units).dedup().map(x=>numbering("a",units.position(y=>y==x)+1)).join(",")
 let cn=g("corresponding_author")
 let email(a)={
  let e=a.at("email",default:"")
  let p=g("author_emails").split("\n").map(l=>l.split(" | ")).find(x=>x.len()==2 and x.at(0)==a.name)
  let addr=if ok(e){e}else if p!=none{p.at(1)}else{""}
  if addr.contains("@"){[#super(marks(a)) #link("mailto:"+addr,addr)]}
 }
 let row(c,n:12pt,a:left,above:0pt,below:0pt,just:false,sticky:false,lead:1.8pt)=block(width:100%,above:above,below:below,sticky:sticky,{
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:just)
  align(a,text(size:n,top-edge:n,c))
 })
 let cols=451.28pt
 let short=meta.title.split(" ").slice(0,calc.min(3,meta.title.split(" ").len())).join(" ")
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
 set page(paper:"a4",margin:1in,header-ascent:26pt,footer-descent:31pt,
  header:context if here().page()>1{row([#short#if authors.len()>0{[ | #authors.first().name]}],n:8pt,a:right)},
  footer:context if here().page()==1{row([FOR PEER REVIEW],n:9pt)}
  else{line(length:100%,stroke:.45pt);row([#counter(page).display("1") | Page],a:right,n:8pt)})
 set par(first-line-indent:0pt,leading:3.87pt,spacing:3.87pt,justify:true)
 set footnote(numbering:"a")
 show footnote.entry:set text(size:8pt)
 set heading(numbering:"1.1.")
 show heading:hd=>context{
  let num=if hd.numbering==none{[]}else{[#counter(heading).display(hd.numbering) ]}
  row(strong(num+hd.body),above:14pt,below:if hd.level<=2{12pt}else{6pt},sticky:true)
 }
 show figure:f=>{show block.where(above:.35em):set block(width:100%);f}
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
 show figure.where(kind:image):set figure.caption(position:bottom)

 show figure.caption:c=>context row(pad(x:12pt,[#c.supplement #c.counter.display(c.numbering). #c.body]),a:center,above:12pt,below:12pt,sticky:c.kind==table)
 show table:set text(size:9pt)
 show table:set par(first-line-indent:0pt,leading:3.1pt,justify:false)
 show table.cell:set align(left+top)
 set table(stroke:none)
 show figure.where(kind:table): f => context {
  set block(breakable:true)
  let t=f.body.fields().at("children",default:(f.body,)).first()
  let hd=t.fields().at("children",default:()).first(default:none)
  if f.caption==none or hd==none or hd.func()!=table.header{f}
  else{
   let n=t.columns.len()
   let eq=t.columns.all(x=>x==auto)
   let w=if eq{cols}else{measure(t,width:cols).width}
   set table(stroke: (_,y) => if y==0 {(bottom:.45pt)}else{none})
   show table.cell: cell=>context {
    let head=cell.y==0
    let cont=head and here().page()>f.location().page()
    let label=if cont{row([Table #f.caption.counter.display(f.numbering) (continued)],a:center)}else{[]}
    let gap=if cont{21pt}else{0pt}
    block(width:if eq{w*cell.colspan/n}else{auto},above:0pt,below:0pt,{
     if head and cell.x==0{
      if cont{place(top+left,pdf.artifact(block(width:w,label)))}
      place(top+left,dy:gap,line(length:w,stroke:.65pt))
     }
     if cont{v(gap,weak:false)}
     cell
    })
   }
   f
  }
 }
 show quote.where(block:true):q=>pad(left:.5in,{set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);q})
 row([Daluang: Journal of Library and Information Science],a:center,n:12pt,below:4pt)
 row([Available online at: #link("https://journal.walisongo.ac.id/index.php/daluang")],n:10pt,a:center,below:10pt)
 line(length:100%,stroke:.45pt)
 let kind=g("article_type")
 row(if ok(kind){kind}else{[Research Article]},n:11pt,a:center,above:8pt,below:8pt,sticky:true)
 row(strong(meta.title),n:16pt,a:center,above:4pt,below:12pt,sticky:true,lead:5.2pt)
 if named and authors.len()>0{
  row(authors.map(a=>[#a.name#if marks(a)!="" or a.name==cn{super(marks(a)+if a.name==cn{"*"}else{""})}]).join([, ]),n:14pt,a:center,below:6pt,sticky:true)
  for (i,u) in units.enumerate(){row(emph([#super(numbering("a",i+1)) #u]),n:10pt,a:center)}
  let addresses=authors.map(email).filter(ok)
  if addresses.len()>0{row(addresses.join([, ]),n:10pt,a:center,above:3pt,below:6pt)}
 }
 let parts=(("abstract_purpose",[Purpose.]),("abstract_methods",[Methods.]),("abstract_findings",[Findings.]),("abstract_implications",[Implications.]))
 let any=parts.any(x=>ok(g(x.first())))
 if any or ok(s("abstract")){
  row(strong[Abstract],a:center,above:9pt,below:3pt,sticky:true)
  if any{
   for (k,label) in parts{let z=g(k);if ok(z){row([#strong(label) #z],n:11pt,just:true,lead:1.65pt)}}
  }else{row(s("abstract"),n:11pt,just:true,lead:1.65pt)}
 }
 if meta.keywords_list.len()>0{row([#strong[Keywords:] #meta.keywords_list.sorted(key: lower).join("; ")],n:11pt,above:5pt,sticky:true)}
 if ok(s("body")){
  set par(first-line-indent:(amount:14.2pt,all:false))
  s("body")
 }
 let ack=s("acknowledgements")
 let ai=g("ai_disclosure")
 let contrib=g("contributions")
 if (named and (ok(ack) or ok(contrib))) or ok(ai){
  heading(level:1,[Acknowledgement])
  if named and ok(ack){ack}
  if ok(ai){heading(level:2,[Declaration of AI Use]);ai}
  if named and ok(contrib){heading(level:2,[Author(s) Contribution]);contrib}
 }
 if ok(s("bibliography")){
  heading(numbering:none,[References])
  render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:.5in,entry-spacing:1.8pt)
 }
 if ok(s("appendix")){
  set par(first-line-indent:(amount:14.2pt,all:false))
  s("appendix")
 }
}
