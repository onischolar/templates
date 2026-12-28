#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"dissertation"}else{"thesis"}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let title=m("title")
 let dept=m("department")
 let college=m("college")
 let date=m("degree-date")
 let year=m("copyright-year",d:date.split(" ").last())
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let credentials=if blind {()}else{m("credentials").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let chair=if blind {""}else{m("committee-chair")}
 let root-style=state("cincy-folio-style","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the University ETD submission form.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,offset:1,bookmarked:true)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:2):set align(center)
 show heading.where(level:4):set text(style:"italic")
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 let span(c)=block(width:100%,above:0pt,below:0pt,{
   set par(leading:13.9pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
   align(center,if c=="" {box(height:12pt)}else{c})
 })
 let head(c,listed:true)=heading(c,level:2,numbering:none,outlined:listed,bookmarked:true)
 let pre(c,listed:true)=head(c,listed:listed)
 let lines(items)=items.join(linebreak())
 let cover=block(width:100%,above:0pt,below:0pt,{
   show heading:set text(weight:"regular",size:18pt,top-edge:17pt,bottom-edge:0pt)
   show heading:set block(above:0pt,below:0pt)
   show heading:set par(leading:6.8pt)
   show heading:set align(center)
   align(center,block(width:if phd {420pt}else{468pt},above:0pt,below:0pt,heading(title,level:1,outlined:false,bookmarked:true)))
 })
 let items=((0pt,cover),
    (83.8pt,span(lines(([A #noun submitted to the],[Graduate College],[of the University of Cincinnati],[in partial fulfillment of the],[requirements for the degree of])))),
    (39.8pt,span(degree)),
    (39.8pt,span(lines((..if dept!="" {([in the #dept],)}else{()},..if college!="" {([of the #college],)}else{()},[by])))),
    (39.8pt,span(author)),
    (39.8pt,span(lines((..credentials,date)))),
    (39.8pt,span(if chair!="" {[Committee Chair: #chair]}else{[]})))
 context{
   let ink=items.map(x=>measure(x.last(),width:468pt).height).sum()
   let air=items.map(x=>x.first()).sum()
   let factor=calc.min(1,calc.max(0,(645pt - ink)/air))
   for (gap,node) in items{if gap>0pt{v(factor*gap,weak:false)};node}
 }
 let folio(style)=context align(center,box(counter(page).display(style)))
 set page(numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(2)
 head([Abstract])
 s("abstract")
 keyword-notice()
 flip()
 if not blind and m("copyright-page",d:false){
   v(1fr)
   span(lines(([© #year #author],[All Rights Reserved.])))
   v(1fr)
 }else{pdf.artifact(box(height:1pt,width:1pt))}
 for (k,h) in (("foreword",[Preface]),("acknowledgements",[Acknowledgments])){
   if (has(k) or m(k)!="") and (k!="acknowledgements" or not blind){flip();head(h);if has(k){s(k)}else{m(k)}}
 }
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=root-style.at(location)
   block(width:100%,above:0pt,below:15.6pt,{
     set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 pre([Table of Contents],listed:false)
 context {
   for e in query(heading.where(outlined:true)).filter(e=>e.level>=2 and e.level<=4){
     let loc=e.location()
     let capt=e.body
     row(capt,loc,indent:if e.level>2 {36pt+(e.level - 3)*9pt}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip()
       pre(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 for (k,h) in (("illustrations-list",[List of Illustrations]),("symbols",[List of Symbols]),("abbreviations",[List of Abbreviations])){
   if has(k) or m(k)!=""{flip();head(h);if has(k){s(k)}else{m(k)}}
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):f=>context{
   let w=468pt
   let ht=measure(f.body,width:w).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:w).height+26pt}
   set block(breakable:ht+cap>627.6pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,single(context {
     if c.numbering==none {c.body}
     else {[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())). #c.body]}
   })))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let is-top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let payload=()
   let anchor=none
   for e in nodes {
     if is-top(e){
       let last=payload.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(x=>x.first()).last(default:none)
       let carry=if last!=none and payload.at(last).func()==(context []).func(){payload.at(last)}else{none}
       if carry!=none {let removed=payload.remove(last)}
       if h!=none or payload.any(q=>q.func()!=parbreak and q not in ([],[ ])){groups.push((h,payload,anchor))}
       h=e
       payload=()
       anchor=carry
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,payload,anchor))}
   groups
 }
 for (i,(h,payload,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   a
   if h!=none{
     let label="Chapter "+str(i+1)
     let actual=h.body.fields().at("text",default:"")
     labelled-heading(h,head(if actual.starts-with(label) {h.body}else{[#label: #h.body]}))
   }
   payload.join()
 }
 if has("glossary") or m("glossary")!=""{flip();head([Glossary]);if has("glossary"){s("glossary")}else{m("glossary")}}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   {show heading:set block(below:15.6pt,sticky:true);head([References])}
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   if all-parts.len()>1 and all-parts.first().at(0)==none{
     let intro=all-parts.first().at(1)
     let (h,body,a)=all-parts.at(1)
     all-parts=((h,intro+body,a),)+all-parts.slice(2)
   }
   for (i,(h,body,a)) in all-parts.enumerate(){
     flip()
     a
     let prefix=[Appendix #numbering("A",i+1)]
     {show heading:set block(below:15.6pt,sticky:true);if h==none{head(prefix)}else{labelled-heading(h,head([#prefix: #h.body]))}}
     body.join()
   }
 }
 if has("index") or m("index")!=""{flip();head([Index]);if has("index"){s("index")}else{m("index")}}
}
