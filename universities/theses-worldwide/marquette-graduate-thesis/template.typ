#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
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
 let suffix=if blind {""}else{m("credentials")}
 let display-author=if suffix=="" or author=="" {author}else{author+", "+suffix}
 let degree=if phd {"Doctor of Philosophy"}else{m("master-degree",d:"Master of Science")}
 let date=m("graduation-date")
 let year=date.split(" ").last(default:"")
 let bm=(left:1.5in,right:1in,top:1in,bottom:1in)
 let folio(style)=context align(right,box(counter(page).display(style)))
 let phase=state("marquette-folio","i")
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:bm,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading:set text(size:12pt)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 let sample(c)=block(width:100%,above:0pt,below:0pt,{
   set text(font:latin-sans,weight:"regular")
   set par(leading:2.64pt,spacing:2.64pt,first-line-indent:0pt)
   align(center,c)
 })
 let row-lines(arr)=arr.map(x=>[ #x ]).join(linebreak())
 let inverted(c)=context {
   set text(font:latin-sans,weight:"regular")
   let words=upper(c).split(" ").filter(x=>x!="")
   let w(s)=measure(box(s)).width
   let pack(limit)={
     let old=limit
     let curr=""
     let out=()
     for word in words{
       let t=if curr==""{word}else{curr+" "+word}
       if curr!="" and w(t)>old{
         out.push(curr)
         old=calc.min(limit,w(curr)-1pt)
         curr=word
       }else{curr=t}
     }
     if curr!=""{out.push(curr)}
     out
   }
   let good=(432pt,410pt,390pt,370pt,360pt).map(pack).filter(r=>r.enumerate().all(((i,x))=>if i==0 {w(x) <= 432pt}else{w(x) < w(r.at(i - 1))}))
   if good.len()>0{row-lines(good.sorted(key:a=>a.len()).first())}else{upper(c)}
 }
 let cover-title=inverted(title)
 let spread(pairs)=context{
   let h=pairs.map(a=>measure(a.last(),width:432pt).height).sum()
   let air=pairs.map(a=>a.first()).sum()
   let g=calc.min(1,calc.max(0,(646pt-h)/air))
   for (space,c) in pairs {if space>0pt{v(space*g,weak:false)};c}
 }
 spread(((0pt,sample(cover-title)),(134.4pt,sample([by])),(17.28pt,sample(display-author)),
  (134.4pt,sample(row-lines(([A #noun submitted to the Faculty of the Graduate School,],[Marquette University,],[in Partial Fulfillment of the Requirements for],[the Degree of #degree])))),
  (134.4pt,sample([Milwaukee, Wisconsin])),(17.28pt,sample(date))))
 flip()
 let synopsis(listed:true)={
   {show heading:set text(font:latin-sans,weight:"regular")
    show heading:set block(below:2.64pt,sticky:true)
    head([ABSTRACT],listed:listed)}
   sample(cover-title)
   v(31.92pt,weak:false);sample(display-author)
   v(17.28pt,weak:false);sample(if year=="" {[Marquette University]}else{[Marquette University, #year]})
   v(31.92pt,weak:false)
   {set text(font:latin-sans);set par(leading:2.64pt,spacing:14.64pt);s("abstract")}
   keyword-note
 }
 if phd{synopsis(listed:false)}
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 counter(page).update(2)
 if not phd {synopsis()}
 if not blind and has("dedication"){flip();head([DEDICATION],listed:false);s("dedication")}
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGMENTS]);s("acknowledgements")}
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
 flip();head([TABLE OF CONTENTS],listed:false)
 list-head([])
 context {for e in query(heading.where(outlined:true)){
   row(e.body,e.location(),indent:if e.level==1 {0pt}else{24pt+(e.level - 2)*12pt})
 }}
 context {
   for (k,h,n) in ((table,[LIST OF TABLES],[TABLE]),(image,[LIST OF FIGURES],[FIGURE])){
     let el=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if el.len()>0 {
       flip();head(h);list-head(n)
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
     single(context {if c.numbering==none {c.body}else{
      let num=numbering(c.numbering,..c.counter.at(c.location()))
      [#c.supplement #num. #c.body]
    }})
  }))
 }else{c}
 show figure.where(kind:table):f=>context{
   let height=measure(f.body,width:432pt).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:432pt).height+24pt}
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
   if h!=none{keep-label(h,head(h.body))}
   content.join()
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip();head([REFERENCES])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all=parts(s("appendix"))
   for (i,(h,anchor,content)) in all.enumerate(){
     flip()
     anchor.join()
     let prefix=if all.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     let at=if h==none{prefix}else{if lower(h.body.fields().at("text",default:"")).starts-with("appendix"){upper(h.body)}else{[#prefix: #upper(h.body)]}}
     keep-label(h,head(at))
     content.join()
   }
 }
 if not blind and has("biography"){
   flip();head([VITA])
   s("biography")
 }
}
