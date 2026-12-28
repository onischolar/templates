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
 let noun=if phd {"DISSERTATION"}else{"THESIS"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let unit=m("academic-unit")
 let chair=if blind {""}else{m("committee-chair")}
 let committee=if blind {()}else{m("committee").split(";").map(n=>n.replace(regex("^\\s+|\\s+$"),"")).filter(n=>n!="")}
 let year=m("degree-year")
 let phase=state("ou-folio-style","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter at least three subject keywords in ProQuest.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 let span(c,step:13.8pt,a:center)=block(width:100%,above:0pt,below:0pt,{
   set par(leading:step - 12pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
   align(a,c)
 })
 let lines(items)=items.join(linebreak())
 let spread(items)=context{
   let ink=items.map(a=>measure(a.last(),width:468pt).height).sum()
   let air=items.map(a=>a.first()).sum()
   let scale=if air>0pt {calc.min(1,calc.max(0,(648pt - ink)/air))}else{1}
   for (gap,node) in items {
     if gap>0pt{v(gap*scale,weak:false)}
     node
   }
 }
 spread(((34pt,span(lines(([UNIVERSITY OF OKLAHOMA],[GRADUATE COLLEGE])),step:36pt)),
  (111.4pt,span(upper(title),step:27.6pt)),
  (if phd {146.5pt}else{160.7pt},span(lines(([A #noun],[SUBMITTED TO THE GRADUATE FACULTY])),step:28.5pt)),
  (24.25pt,span(lines(([in partial fulfillment of the requirements for the],[Degree of])),step:31.8pt)),
  (13pt,span(upper(degree))),
  (if phd {108pt}else{82pt},span(lines((if author not in (none, "") {[By #author]}else{[]},[Norman, Oklahoma],year)),step:24pt))))
 flip()
 let names-line=if chair!="" {([#chair, Chair],..committee)}else{committee}
 let people=if names-line.len()==0 {[]}else{align(right,block(width:55%,above:0pt,below:0pt,span(lines(names-line),step:29pt,a:right)))}
 spread(((if phd {50pt}else{71.5pt},span(upper(title),step:27.6pt)),
  (40.4pt,span(lines(([A #noun APPROVED FOR THE],upper(unit))),step:14.4pt)),
  (if phd {196.7pt}else{196.6pt},span([BY THE COMMITTEE CONSISTING OF])),
  (if names-line.len()>0 {97.4pt}else{0pt},block(width:100%,above:0pt,below:0pt,people))))
 flip()
 v(1fr)
 span(lines((if author not in (none, "") {[©Copyright by #author #year]}else{[©Copyright #year]},[All Rights Reserved.])),step:14pt)
 let front-head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 let folio(style)=context align(center,box(counter(page).display(style)))
 set page(numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(4)
 if not blind and has("acknowledgements"){front-head([Acknowledgments]);s("acknowledgements");flip()}
 if not blind and has("dedication"){front-head([Dedication]);s("dedication");flip()}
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
 {
   front-head([Table of Contents],listed:false)
   context {for e in query(heading.where(outlined:true)){
     row(e.body,e.location(),indent:if e.level>1 {24pt+(e.level - 2)*12pt}else{0pt})
   }}
 }
 context {
   for (k,h,num,title-label) in ((image,[List of Figures],[Figure \#],[Figure title]),(table,[List of Tables],[Table \#],[Table title])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();front-head(h)
       let dat=elems.map(e=> (
         [#e.supplement #if e.numbering!=none {f-count(e)}],
         link(e.location(),e.caption.body),
         link(e.location(),str(counter(page).at(e.location()).first())),
       )).flatten()
       set table(stroke:none,align:(left+top,left+top,right+top),inset:(x:0pt,y:5pt))
       show table.cell:set par(leading:1.8pt,first-line-indent:0pt)
       table(columns:(73pt,1fr,44pt),column-gutter:8pt,table.header(num,title-label,[Page \#]),..dat)
     }
   }
 }
 flip();front-head([Abstract]);s("abstract")
 keyword-notice()
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure(supplement:[Table],gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Figure],gap:8pt)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,{
     set text(size:12pt)
     single(context {if c.numbering==none {c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())): #c.body]}})
   }))
 }else{c}
 show figure.where(kind:table):f=>context{
   let height=measure(f.body,width:468pt).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:468pt).height+24pt}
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
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let a=()
   for e in nodes {
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1 {
       if h!=none or a.any(q=>q.func()!=parbreak and q not in ([],[ ])){groups.push((h,a))}
       h=e
       a=()
     }else{a.push(e)}
   }
   if h!=none or a.len()>0{groups.push((h,a))}
   groups
 }
 for (i,(h,body)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   if h!=none{h}
   body.join()
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip()
   heading([References],level:1)
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let useful(d)=if d.has("children"){d.children.any(useful)}else if d.func() in (parbreak,metadata,heading,(context []).func()) or d in ([],[ ]){false}else if d.has("text"){d.text.match(regex("\\S"))!=none}else{true}
   let all=parts(s("appendix"))
   let intro=()
   let anchor=none
   if all.len()>1 and all.first().first()==none and all.at(1).first()!=none {
     intro=all.remove(0).last()
     if intro.len()>0 and repr(intro.last().func())=="context" {anchor=intro.pop()}
     all.at(0)= (all.first().first(),intro+all.first().last())
   }
   all=all.filter(g=>g.last().any(useful))
   for (i,(h,body)) in all.enumerate(){
     flip()
     if i==0 and anchor!=none{anchor}
     let prefix=if all.len()>1 {[Appendix #numbering("A",i+1)]}else{[Appendix]}
     let title=if h==none {prefix}else{
       if lower(h.body.fields().at("text",default:"")).starts-with("appendix"){h.body}else{[#prefix: #h.body]}
     }
     keep-label(h,heading(title,level:1))
     body.join()
   }
 }
}
