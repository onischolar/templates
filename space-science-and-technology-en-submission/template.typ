#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let g(k)=meta.at(k,default:"")
 let s(k)=slots.at(k,default:none)
 let ok(v)=v not in (none,"",[])
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let unit(u)=if ok(u.at("name_en",default:"")){u.name_en}else{u.name}
 let us(a)=a.affiliation_list.map(unit).filter(ok).dedup()
 let all=authors.map(us).flatten().dedup()
 let nums(a)=us(a).map(x=>str(all.position(y=>y==x)+1)).join(",")
 let cn=g("corresponding_author")
 let ce=g("correspondence_email")
 let row(v,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
   set par(first-line-indent:0pt,leading:2.4pt,spacing:2.4pt,justify:false)
   align(left,v)
 })
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"us-letter",margin:(left:40.3pt,right:99.35pt,top:49.7pt,bottom:40.3pt),
  footer:context{
   set text(size:9pt)
   row([Space: Science & Technology #h(1fr) Manuscript Template #h(1fr) Page #counter(page).display("1 of 1",both:true)])
  })
 set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
 set par(justify:true,leading:2.4pt,spacing:2.4pt,first-line-indent:36pt)
 set par.line(numbering:"1",numbering-scope:"page")
 row([#strong[Title:] #meta.title],below:6pt,sticky:true)
 if ok(g("short_title")){row([#strong[Short Title:] #g("short_title")],below:6pt,sticky:true)}
 if named and authors.len()>0{
  row([#strong[Authors:] #authors.map(a=>[#a.name#if ok(nums(a)) or a.name==cn {super(nums(a)+(if a.name==cn{"*"}else{""}))}]).join([, ],last:[, and ])],below:6pt,sticky:true)
  if all.len()>0{
   row(strong([Affiliations:]),sticky:true)
   for (i,u) in all.enumerate(){row([#super(str(i+1)) #u#if not u.ends-with("."){[.]}])}
  }
  if ok(cn) or ok(ce){
   row([\*Address correspondence to: #cn#if ok(cn) and ok(ce){[, ]}#if ok(ce){link("mailto:"+ce,ce)}],above:6pt)
  }
 }
 if ok(s("abstract")){row(strong([Abstract]),above:9pt,below:3pt,sticky:true);row(s("abstract"),below:5pt)}
 if meta.keywords_list.len()>0{row([#strong[Keywords:] #meta.keywords_list.join(", ")],below:6pt,sticky:true)}
 set heading(numbering:"1.1")
 show heading:h=>context{
  let title=if h.level==1 {[#numbering("1.",counter(heading).at(h.location()).first()) #h.body]}else{h.body}
  row(if h.level==1{strong(title)}else{strong(emph(title))},above:6pt,below:3pt,sticky:true)
 }
 show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1")
 show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 set figure.caption(separator:[. ])
 show figure.caption:c=>context{
  row([#strong[#c.supplement #c.counter.display(c.numbering).] #c.body],
    above:if c.position==bottom{4pt}else{0pt},below:if c.position==top{4pt}else{0pt},sticky:c.position==top)
 }

 show table.cell:set par(justify:false,first-line-indent:0pt,leading:2.4pt)
 set table(stroke:none,align:left+top)
 set math.equation(numbering:"(1)",number-align:right)
 if ok(s("body")){s("body")}
 let sec(k,title)=if ok(g(k)){row([#strong(title) #g(k)],above:4pt)}
 if named and (ok(s("acknowledgements")) or ok(g("contributions")) or ok(g("funding")) or ok(g("conflicts")) or ok(g("data"))){
  row(strong([Acknowledgments]),above:9pt,below:4pt,sticky:true)
  if ok(s("acknowledgements")){row([#strong[General:] #s("acknowledgements")])}
  sec("contributions",[Author contributions:])
  sec("funding",[Funding:])
  sec("conflicts",[Competing interests:])
  sec("data",[Data Availability:])
 }
 if ok(s("appendix")){
  row(strong([Supplementary Materials]),above:9pt,below:4pt,sticky:true)
  {
   counter(figure.where(kind:image)).update(0)
   counter(figure.where(kind:table)).update(0)
   show figure.where(kind:image):set figure(numbering:"S1")
   show figure.where(kind:table):set figure(numbering:"S1")
   s("appendix")
  }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  row(strong([References]),above:9pt,below:4pt,sticky:true)
  render-bib(s("bibliography"),size:12pt,leading:2.4pt,hanging-indent:36pt,entry-spacing:2.4pt)
 }
}
