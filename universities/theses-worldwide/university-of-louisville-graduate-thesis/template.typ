#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let program=m("program")
 let faculty=m("faculty")
 let dept=m("department")
 let date=m("degree-date")
 let def=m("defense-date",d:date)
 let prior=if blind {()}else{m("prior-degrees").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let committee=if blind {()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let bm=(left:1.5in,right:1in,top:1in,bottom:1in)
 let folio(style)=context align(center,move(dx:-18pt,box(counter(page).display(style))))
 let phase=state("louisville-folio","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ThinkIR submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:bm,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(center)
 show heading.where(level:3):set align(center)
 show heading.where(level:4):set text(weight:"bold")
 let head(c,listed:true,source:none)=preserve-heading(source,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let start(c,listed:true,gap:15.6pt,source:none)={v(72pt,weak:false);show heading:set block(below:gap,sticky:true);head(c,listed:listed,source:source)}
 let span(c,step:13.8pt)=block(width:100%,above:0pt,below:0pt,{
   set par(leading:step - 12pt,spacing:1.8pt,first-line-indent:0pt)
   align(center,c)
 })
 let lines(a)=a.filter(x=>x not in ("",[],none)).map(x=>[ #x ]).join(linebreak())
 let spread(items,limit:642pt)=context {
   let solid=items.map(a=>measure(a.last(),width:432pt).height).sum()
   let air=items.map(a=>a.first()).sum()
   let ratio=if air>0pt {calc.min(1,calc.max(0,(limit - solid)/air))}else{1}
   for (g,c) in items{if g>0pt{v(g*ratio,weak:false)};c}
 }
 spread(((72pt,span(upper(title),step:27.6pt)),(72pt,span(lines(([By],author)+prior))),
   (60pt,span(lines(([A #noun],[Submitted to the Faculty of the],if faculty=="" {[University of Louisville]}else{[#faculty of the University of Louisville]},[in Partial Fulfillment of the Requirements],[for the Degree of])))),
   (50pt,span(lines((degree,if program!="" {[in #program]}else{[]})))),
   (42pt,span(lines((dept,[University of Louisville],[Louisville, Kentucky])))),(28pt,span(date))))
 if not blind and m("copyright-page",d:false){
   flip();v(144pt,weak:false)
   span([Copyright #m("copyright-year",d:date.split(" ").last(default:"")) by #author])
   v(30pt,weak:false);span([All rights reserved])
 }
 flip()
 pdf.artifact(box(width:1pt,height:1pt))
 flip()
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 counter(page).update(2)
 let signatures=block(width:100%,above:0pt,below:0pt,breakable:false,{
   for (i,n) in committee.enumerate(){
     if i>0{v(if committee.len()>5 {10pt}else{22pt},weak:false)}
     block(width:100%,above:0pt,below:0pt,breakable:false,{
       align(center,pdf.artifact(line(length:205pt,stroke:.5pt)));v(3pt,weak:false)
       span(if i==0 {lines(([#noun Director],n))}else{n})
     })
   }
 })
 spread(((72pt,span(upper(title),step:27.6pt)),(20pt,span(lines(([By],author)+prior))),
  (15pt,span([A #noun Approved on])),(51pt,span(def)),(50pt,span([by the following #noun Committee:])),
  (if committee.len()>0 {35pt}else{0pt},signatures)))
 if not blind and has("dedication"){flip();start([DEDICATION],listed:false);{set align(center);s("dedication")}}
 if not blind and has("acknowledgements"){flip();start([ACKNOWLEDGMENTS]);s("acknowledgements")}
 flip();start([ABSTRACT])
 span(lines((upper(title),author,def)),step:27.6pt)
 v(15.6pt,weak:false);s("abstract")
 keyword-notice()
 let row(t,loc,indent:0pt)=context{
   let p=numbering(phase.at(loc),counter(page).at(loc).first())
   block(width:100%,above:0pt,below:15.6pt,breakable:false,{
     set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
     grid(columns:(1fr,28pt),column-gutter:4pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(loc,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(loc,p))
   })
 }
 let list-head(a)=block(width:100%,above:0pt,below:15.6pt,grid(columns:(1fr,28pt),align:(left,right),a,[PAGE]))
 flip();start([TABLE OF CONTENTS],listed:false)
 list-head([])
 context {for e in query(heading.where(outlined:true)){
   row(e.body,e.location(),indent:if e.level==1 {0pt}else{24pt+(e.level - 2)*12pt})
 }}
 context {
   for (k,h,n) in ((table,[LIST OF TABLES],[TABLE]),(image,[LIST OF FIGURES],[FIGURE])){
     let el=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if el.len()>=5 {
       flip();start(h);list-head(n)
       for e in el{
         let num=if e.numbering==none {[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#num#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:(_,y)=>(top:if y==0 {.6pt}else{none},bottom:if y==0 {.6pt}else{none}))
 show table: t=>block(width:100%,above:0pt,below:0pt,breakable:true,layout(size=>{
   set align(left)
   let tw=measure(t,width:size.width).width
   block(width:auto,breakable:true,below:0pt,t)
   if not t.children.any(c=>c.func() in (table.footer,table.hline)){
     pdf.artifact(block(width:tw,height:.6pt,above:0pt,below:0pt,fill:black))
   }
 }))
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure(supplement:[Table],gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Figure],gap:8pt)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,{
     set text(size:12pt)
     set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
     context {if c.numbering==none {c.body}else{
      let num=numbering(c.numbering,..c.counter.at(c.location()))
      if c.kind==table {[#c.supplement #num#linebreak()#c.body]}else{[#c.supplement #num. #c.body]}
    }}
  }))
 }else{c}
 show figure.where(kind:table):f=>context{
   let height=measure(f.body,width:432pt).height
   let cap=if f.caption==none {0pt}else{measure({set par(first-line-indent:0pt,leading:15.6pt);f.caption.body},width:432pt).height+34pt}
   set block(breakable:height+cap>648pt)
   f
 }
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt)
 show quote.where(block:true):set par(leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let is-top(e)=e.func()==heading and depth(e)==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let lead=()
   let payload=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let positional=(context []).func()
   for e in nodes {
     if is-top(e){
       let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
       let marker=if k!=none and k.last().func()==positional {payload.slice(k.first())}else{()}
       if marker.len()>0{payload=payload.slice(0,k.first())}
       if h!=none {groups.push((h,lead,payload));payload=()}
       h=e
       lead=marker
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,lead,payload))}
   groups
 }
 for (i,(h,anchor,content)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchor.join()
   if h!=none{start(upper(h.body),gap:43.2pt,source:h)}
   content.join()
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip();start([REFERENCES])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all=parts(s("appendix"))
   for (i,(h,anchor,content)) in all.enumerate(){
     flip()
     anchor.join()
     let prefix=if all.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     let at=if h==none{prefix}else{if lower(h.body.fields().at("text",default:"")).starts-with("appendix"){upper(h.body)}else{[#prefix: #upper(h.body)]}}
     start(at,source:h)
     content.join()
   }
 }
 if not blind and (has("biography") or author not in (none, "")){
   flip();start([CURRICULUM VITA])
   if author not in (none, "") {
     block(width:100%,grid(columns:(80pt,1fr),align:left+top,[NAME:],author))
   }
   s("biography")
 }
}
