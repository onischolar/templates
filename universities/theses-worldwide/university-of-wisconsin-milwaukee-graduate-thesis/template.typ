#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let date=m("degree-date")
 let year=m("degree-year",d:date.split(" ").last())
 let adviser=if blind {""}else{m("advisor")}
 let school="The University of Wisconsin-Milwaukee"
 let phase=state("uwm-number-style","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the electronic submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):set text(weight:"regular",style:"italic")
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 let span(c,double:false)=block(width:100%,above:0pt,below:0pt,{
   set par(leading:if double{15.6pt}else{1.8pt},spacing:1.8pt,first-line-indent:0pt,justify:false)
   align(center,if c=="" {box(height:12pt)}else{c})
 })
 let combine(a)=a.join(linebreak())
 let front-head(c,listed:true)={
   show heading:set align(center)
   show heading:set text(weight:"regular")
   heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 }
 let folio(style)=context align(center,box(counter(page).display(style)))
 context {
   let parts=((0pt,span(upper(title),double:true)),
     (82.8pt,span(combine(([by],author)),double:true)),
     (57pt,span(combine(([A #noun Submitted in],[Partial Fulfillment of the],[Requirements for the Degree of])),double:true)),
     (70.8pt,span(combine((m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"}),[in #m("program")])),double:true)),
     (57pt,span(combine(([at],school,date)),double:true)))
   let ink=parts.map(a=>measure(a.last(),width:468pt).height).sum()
   let air=parts.map(a=>a.first()).sum()
   let scale=calc.min(1,calc.max(0,(638pt - ink)/air))
   for (gap,node) in parts {if gap>0pt {v(gap*scale,weak:false)};node}
 }
 set page(numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(2)
 front-head([ABSTRACT],listed:false)
 span(upper(title))
 v(15.6pt,weak:false)
 span(combine(([by],author)),double:true)
 v(15.6pt,weak:false)
 span(combine((if year=="" {[#school]}else{[#school, #year]},if adviser=="" {[]}else{[Under the Supervision of Professor #adviser]})))
 v(15.6pt,weak:false)
 {set par(first-line-indent:0pt);s("abstract")}
 keyword-notice()
 if not blind and m("copyright-page",d:false){
   flip();v(1fr)
   span(combine(([© Copyright by #author, #year],[All Rights Reserved])))
   v(1fr)
 }
 let ded=not blind and has("dedication")
 let combined=ded and m("dedication-in-acknowledgements",d:false)
 if ded and not combined {flip();span(s("dedication"))}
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
 if m("contents",d:true){
   context {let entries=query(heading.where(outlined:true));if entries.len()>0{
   flip();front-head([TABLE OF CONTENTS],listed:false)
   for e in entries{
     row(e.body,e.location(),indent:if e.level>1 {24pt+(e.level - 2)*12pt}else{0pt})
   }}}
 }
 context {
   for (k,h,num,title-label) in ((image,[LIST OF FIGURES],[Figure \#],[Figure title]),(table,[LIST OF TABLES],[Table \#],[Table title])){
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
 if has("abbreviations"){flip();front-head([LIST OF ABBREVIATIONS]);{set par(first-line-indent:0pt);s("abbreviations")}}
 if (not blind and has("acknowledgements")) or combined or (not blind and has("ai-disclosure")){
   flip();front-head([ACKNOWLEDGMENTS]);set par(first-line-indent:0pt)
   if combined {s("dedication")}
   s("acknowledgements")
   if has("ai-disclosure"){s("ai-disclosure")}
 }
 if has("foreword"){flip();s("foreword")}
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 show figure.where(kind:table):set figure(supplement:[Table],gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure(supplement:[Figure],gap:8pt)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(if c.kind==table {center}else{left},{
     set text(size:9pt)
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
 let parts(content,app:false)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let a=()
   for e in nodes {
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1 {
       let marker=none
       let j=a.len()-1
       while j>=0{
         let x=a.at(j)
         if x.func()==(context []).func(){marker=x;let removed=a.remove(j);break}
         if x.func()!=parbreak and x not in ([],[ ]){break}
         j -= 1
       }
       let lead=if app and h==none and groups.len()==0{a}else{()}
       if h!=none or (not app and a.any(q=>q.func()!=parbreak and q not in ([],[ ]))){groups.push((h,a))}
       h=e
       a=(if marker==none{()}else{(marker,)})+lead
     }else{a.push(e)}
   }
   if h!=none or a.len()>0{groups.push((h,a))}
   groups
 }
 for (i,(h,body)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let body=body
   if body.len()>0 and body.first().func()==(context []).func(){body.remove(0)}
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
   let all=parts(s("appendix"),app:true).filter(g=>g.last().any(useful))
   for (i,(h,body)) in all.enumerate(){
     let body=body
     let marker=if body.len()>0 and body.first().func()==(context []).func(){body.remove(0)}else{none}
     flip()
     let prefix=if all.len()>1 {[Appendix #numbering("A",i+1)]}else{[Appendix]}
     let title=if h==none {prefix}else{
       if lower(h.body.fields().at("text",default:"")).starts-with("appendix"){h.body}else{[#prefix: #h.body]}
     }
     if marker!=none{marker}
     labeled(heading(title,level:1),target:if h==none{none}else{h.at("label",default:none)})
     body.join()
   }
 }
}
