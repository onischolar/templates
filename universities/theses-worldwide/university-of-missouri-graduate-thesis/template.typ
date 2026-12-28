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
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let date=m("degree-date")
 let year=m("copyright-year",d:date.split(" ").last(default:""))
 let supervisor=if blind {""}else{m("advisor")}
 let committee=if blind {()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let phase=state("mizzou-folio-style","i")
 let flip()=pagebreak(weak:true)
 let bm=(left:1.5in,right:1in,top:1in,bottom:1in)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the electronic submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(weight:"bold",style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 let span(c,step:25.8pt)=block(width:100%,above:0pt,below:0pt,{
   set par(leading:step - 12pt,spacing:1.8pt,first-line-indent:0pt)
   align(center,c)
 })
 let lines(a)=a.map(x=>[ #x ]).join(linebreak())
 let rule(w)=block(width:100%,above:0pt,below:0pt,align(center,pdf.artifact(line(length:w,stroke:.45pt))))
 let supervisors=if supervisor!="" {[#supervisor, #noun Supervisor]}else{[]}
 let front-title=block(above:0pt,below:0pt,breakable:false,{
   span(upper(title))
   v(25.8pt,weak:false);rule(234pt);v(13.8pt,weak:false)
   span(lines(([A #noun],[presented to],[the Faculty of the Graduate School],[at the University of Missouri-Columbia])))
   v(25.8pt,weak:false);rule(330pt);v(13.8pt,weak:false)
   span(lines(([In Partial Fulfillment],[of the Requirements for the Degree],degree)))
   v(25.8pt,weak:false);rule(318pt);v(13.8pt,weak:false)
   span(lines(([by],upper(author),supervisors,upper(date))))
 })
 context{
   let ink=measure(front-title,width:468pt).height
   v(calc.min(62.5pt,calc.max(0pt,642pt-ink)),weak:false)
   front-title
 }
 if not blind and m("copyright-page",d:false){
   flip()
   let rights=span(lines(([© Copyright by #author #year],[All Rights Reserved])))
   context {
     v(calc.min(563.1pt,calc.max(0pt,636pt-measure(rights,width:468pt).height)),weak:false)
     block(width:100%,above:0pt,below:0pt,breakable:false,rights)
   }
 }
 flip()
 let appro=if author not in (none, "") {[presented by #author,]}else{[]}
 let declaration(c)=block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt,leading:1.8pt);c})
 {set page(margin:bm)
  declaration([The undersigned, appointed by the dean of the Graduate School, have examined the #lower(noun) entitled])
  v(13.8pt,weak:false);span(upper(title),step:13.8pt);v(13.8pt,weak:false)
  declaration(appro);v(13.8pt,weak:false)
  declaration([a candidate for the degree of #lower(degree),]);v(25.8pt,weak:false)
  declaration([and hereby certify that, in their opinion, it is worthy of acceptance.])
  let members=if not blind and committee.len()==0 and supervisor!="" {(supervisor,)}else{committee}
  if members.len()>0{
    v(65pt,weak:false)
    for (i,n) in members.enumerate(){
      if i>0 {v(if members.len()>6 {28pt}else{48.2pt},weak:false)}
      block(width:100%,above:0pt,below:0pt,breakable:false,{
        rule(205pt);v(4pt,weak:false);span(n,step:13.8pt)
      })
    }
  }
  if not blind and has("dedication"){flip();head([DEDICATION],listed:false);s("dedication")}
 }
 let folio(style)=context align(center,box(counter(page).display(style)))
 set page(margin:bm,numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(2)
 v(7.2pt,weak:false)
 {show heading:set block(below:36pt,sticky:true);head([ACKNOWLEDGEMENTS])}
 if not blind {s("acknowledgements")}
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=phase.at(location)
   block(width:100%,above:0pt,below:15.6pt,breakable:false,{
     set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
     grid(columns:(1fr,25pt),column-gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 {show heading:set block(below:25.8pt,sticky:true);head([TABLE OF CONTENTS],listed:false)}
 context {for e in query(heading.where(outlined:true)){
   row(e.body,e.location(),indent:if e.level>1 {24pt+(e.level - 2)*12pt}else{0pt})
 }}
 context {
   for (k,h,num) in ((image,[LIST OF ILLUSTRATIONS],[Figure]),(table,[LIST OF TABLES],[Table])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();v(71.1pt,weak:false);{show heading:set block(below:25.8pt,sticky:true);head(h)}
       block(width:100%,above:0pt,below:15.6pt,grid(columns:(1fr,29pt),align:(left,right),num,[Page]))
       for e in elems{
         let label=if e.numbering==none {[]}else{[#f-count(e). ]}
         row([#label#e.caption.body],e.location(),indent:12pt)
       }
     }
   }
 }
 {
   set page(margin:1in,numbering:"i",footer:context align(center,move(dx:18pt,box(counter(page).display("i")))),footer-descent:21pt)
   span(upper(title),step:13.8pt)
   if author not in (none, ""){v(15.6pt,weak:false);span(author,step:13.8pt)}
   if supervisors!=[]{v(15.6pt,weak:false);span(supervisors,step:13.8pt)}
   {show heading:set block(below:36.6pt,sticky:true);head([ABSTRACT])}
   {set par(first-line-indent:(amount:28.8pt,all:true));s("abstract")}
   keyword-notice()
 }
 set page(margin:bm,numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:.5pt)
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure(supplement:[Table],gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Figure],gap:8pt)
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,{
     set text(size:12pt)
     single(context {if c.numbering==none {c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())): #c.body]}})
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
 let top(e)=e.func()==heading and depth(e)==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let lead=()
   let payload=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let positional=(context []).func()
   for e in nodes {
     if top(e){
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
 for (i,(h,anchor,body)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchor.join()
   if h!=none{keep-label(h,head(h.body))}
   body.join()
 }
 if has("appendix"){
   let all=parts(s("appendix"))
   for (i,(h,anchor,body)) in all.enumerate(){
     flip()
     anchor.join()
     let prefix=if all.len()>1 {[Appendix #numbering("A",i+1)]}else{[Appendix]}
     let title=if h==none {prefix}else{
       if lower(h.body.fields().at("text",default:"")).starts-with("appendix"){h.body}else{[#prefix: #h.body]}
     }
     keep-label(h,head(title))
     body.join()
   }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   head([BIBLIOGRAPHY])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if not blind and (phd or has("biography")){
   flip();v(23.8pt,weak:false);{show heading:set block(below:51.2pt,sticky:true);head([VITA])}
   if has("biography"){s("biography")}else if author not in (none, ""){author}
 }
}
