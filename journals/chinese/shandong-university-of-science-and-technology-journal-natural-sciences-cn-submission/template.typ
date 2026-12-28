
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let a=if meta.is_blind {()}else{meta.authors}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let fs(body,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,body)
 let pane(c,centered:false,above:0pt,below:0pt,sticky:false)=block(width:100%,breakable:true,sticky:sticky,above:above,below:below,if centered{align(center,c)}else{c})
 let units=a.map(u=>u.at("affiliation_list",default:())).flatten()
 let keys=units.map(u=>get(u,"name")).filter(has).dedup()
 let idx(u,english:false)=u.at("affiliation_list",default:()).map(q=>get(q,"name")).filter(k=>k in keys and (not english or units.any(q=>q.name==k and has(get(q,"name_en"))))).dedup().map(k=>keys.position(x=>x==k)+1)
 let nmark(u,english:false)={
  let seq=idx(u,english:english)
  if keys.len()>1 and seq.len()>0 {super(seq.map(str).join(","))}
 }
 let cn=a.map(u=>[#u.name#nmark(u)]).join("，")
 let en=a.filter(u=>has(get(u,"name_en"))).map(u=>[#u.name_en#nmark(u,english:true)]).join(", ")
 let affiliations(eng:false)=keys.enumerate().map(((i,k))=>{
   let txt=if eng {units.filter(u=>u.name==k).map(u=>get(u,"name_en")).filter(has).at(0,default:none)}else{k}
   if has(txt) {if keys.len()>1 {[#(i+1). #txt]}else{txt}}
 }).filter(has).join(if eng {"; "}else{"；"})
 let some(k,label)=if has(val(k)){[#label#val(k)]}
 let private=if meta.is_blind {()}else{
   (some("funding",fs([基金项目：],s:9pt,f:zh-sans,w:"bold")),some("first_author_biography",fs([作者简介：],s:9pt,f:zh-sans,w:"bold")),some("correspondence",fs([通信地址、电话及电子信箱：],s:9pt,f:zh-sans,w:"bold"))).filter(has)
 }
 let unmarked(n)=n.at("numbering",default:none)!=none and numbering(n.numbering,1)==[]
 show:oni-academic-defaults
 set document(title:meta.title,author:a.map(u=>u.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:2.1pt,spacing:2.1pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:6.75pt,spacing:6.75pt)
 show footnote.entry:n=>if unmarked(n.note) {n.note.body}else{n}
 set heading(numbering:"1.1.1")
 show heading:h0=>context {
  let d=h0.at("depth",default:1)
  if d==1 and h0.body==[引言] and counter(heading).get()==(1,) {counter(heading).update(0)} else {pane(fs([#if d <= 3 and h0.numbering != none {counter(heading).display(h0.numbering);h(1em)}#h0.body],s:if d==1{12pt}else{10.5pt},f:if d<=2{zh-sans}else{zh-serif},w:if d<=2{"bold"}else{"regular"}),above:5.25pt,below:5.25pt,sticky:true)}
 }
 set table(stroke:none,inset:(x:3.5pt,y:2.5pt))
 show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
 show table:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(k=>k.func()==table.hline or k.func()==table.vline) {
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
 set figure.caption(separator:h(1em))
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.where(kind:table):set text(font:latin-serif,size:9pt,top-edge:9pt)
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
 show figure.caption:set text(font:zh-sans,weight:"bold",size:9pt,top-edge:9pt)
  set math.equation(numbering:"(1)")
 let row(label,b)=if has(b) {pane([#strong(label)#b],below:2pt)}
 let abs(eng:false)=slots.at(if eng {"abstract-en"}else{"abstract"},default:none)
 {
  set par(first-line-indent:0pt,justify:false,leading:2.1pt,spacing:2.1pt)
  pane(fs([#meta.title#if private.len()>0{footnote(numbering:_=>[],private.join(linebreak()));counter(footnote).update(n=>calc.max(0,n - 1))}],s:18pt,w:"bold"),centered:true,below:5pt,sticky:true)
  if has(cn) {pane(fs(cn,s:10.5pt,f:zh-sans,w:"bold"),centered:true,below:3pt)}
  if has(affiliations()) {pane(fs([（#affiliations()）],s:9pt),centered:true,below:5pt)}
  {
   set text(font:zh-serif,size:9pt,top-edge:9pt)
   if has(abs()) {row(fs([摘要：],s:9pt,f:zh-sans,w:"bold"),abs())}
   if meta.keywords_list.len()>0 {row(fs([关键词：],s:9pt,f:zh-sans,w:"bold"),meta.keywords_list.join("；"))}
   let class-code=some("clc_code",fs([中图分类号：],s:9pt,f:zh-sans,w:"bold"))
   let doc-code=some("document_code",fs([文献标志码：],s:9pt,f:zh-sans,w:"bold"))
   if has(class-code) or has(doc-code) {pane((class-code,doc-code).filter(has).join(h(2em)),below:4pt)}
  }
  {
   set text(font:latin-serif,lang:"en",size:9pt,top-edge:9pt)
   if has(val("title_en")) {pane(fs(val("title_en"),s:16pt,f:latin-serif,w:"bold"),centered:true,above:5pt,below:3pt,sticky:true)}
   if has(en) {pane(fs(en,s:10.5pt,f:latin-serif,w:"bold"),centered:true,below:3pt)}
   if has(affiliations(eng:true)) {pane([(#affiliations(eng:true))],centered:true,below:5pt)}
   if has(abs(eng:true)) {row([Abstract: ],abs(eng:true))}
   if meta.keywords_en_list.len()>0 {row([Keywords: ],meta.keywords_en_list.join("; "))}
  }
 }
 v(4pt)
 slots.body
 if "acknowledgements" in slots and not meta.is_blind {pane(strong[致谢],above:8pt,below:3pt,sticky:true);slots.acknowledgements}
 if slots.at("bibliography",default:none) not in (none,[]) {
  set text(font:zh-serif,size:9pt,top-edge:9pt)
  set par(first-line-indent:0pt,leading:2.1pt,spacing:2.1pt)
  pane(fs([参考文献],s:10.5pt,f:zh-sans,w:"bold"),above:8pt,below:4pt,sticky:true)
  { {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
 }
 if "appendix" in slots {
   let app-label = [附录]
   let app = slots.appendix
   let app-number(..args) = {
     let ns = args.pos()
     if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
   }
   let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
   set heading(numbering: app-number, supplement: app-label)
   counter(heading).update(0)
   counter(figure.where(kind: image)).update(0)
   counter(figure.where(kind: table)).update(0)
   counter(math.equation).update(0)
   show heading.where(level: 1): h => {
     counter(figure.where(kind: image)).update(0)
     counter(figure.where(kind: table)).update(0)
     counter(math.equation).update(0)
     h
   }
   show figure.where(kind: image): set figure(numbering: app-item-number)
   show figure.where(kind: table): set figure(numbering: app-item-number)
   show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
   let children = app.at("children", default: (app,))
   if not children.any(h => h.func() == heading and h.depth == 1) {
     heading(numbering: none, [#app-label A])
     counter(heading).update(1)
   }
   app
 }
}
