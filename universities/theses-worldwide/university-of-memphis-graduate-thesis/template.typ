#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a in ("",none){d}else{a}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let major=m("major")
 let date=m("graduation-date")
 let l=if m("bound-copy",d:false) {108pt}else{72pt}
 let bm=(left:l,right:72pt,top:72pt,bottom:72pt)
 let cover-m=(left:108pt,right:72pt,top:144pt,bottom:72pt)
 let phase=state("memphis-folio","i")
 let landscape=state("memphis-landscape",false)
 let ch=counter("memphis-chapter")
 let flip()=pagebreak(weak:true)
 let folio(style,shift)=context align(center,move(dx:shift,box(counter(page).display(style))))
 let single(c)={
   set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
   c
 }
 let centered(c,lead:15.6pt)=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:lead,spacing:lead)
   align(center,c)
 })

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ETD submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:cover-m,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt)
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 context{
   let items=((26.4pt,centered(upper(title),lead:1.8pt)),(15.6pt,centered([by#linebreak()#author])),
   (98.4pt,centered([A #noun#linebreak()Submitted in Partial Fulfillment of the#linebreak()Requirements for the Degree of#linebreak()#degree])),
   ..if major!="" {((43.2pt,centered([Major: #major],lead:1.8pt)),)}else{()})
   let foot=centered([The University of Memphis#linebreak()#date])
   let ink=items.map(p=>measure(p.last(),width:432pt).height).sum()+measure(foot,width:432pt).height
   let air=items.map(p=>p.first()).sum()+54.5pt
   let factor=calc.min(1,calc.max(0,(572pt-ink)/air))
   for (g,node) in items{v(g*factor,weak:false);node}
   v(1fr);foot;v(54.5pt*factor,weak:false)
 }
 set page(margin:bm,numbering:"i",footer:folio("i",(72pt-l)/2),footer-descent:21.5pt)
 counter(page).update(2)
 if not blind and m("copyright-page",d:false){
   v(316.3pt,weak:false)
   centered([Copyright© #author#linebreak()All rights reserved],lead:3.9pt)
   flip()
 }
 for (k,h) in (("dedication",[Dedication]),("acknowledgements",[Acknowledgments]),("preface",[Preface])){
   if k=="acknowledgements" and has(k) and not blind{head(h,listed:false);s(k);flip()}
   if k!="acknowledgements" and m(k)!="" and not blind{head(h,listed:false);m(k);flip()}
 }
 head([Abstract],listed:false);s("abstract")
 keyword-notice()
 flip()
 let row(t,loc,indent:0pt,prefix:[],before:15.6pt)=context{
   let mode=phase.at(loc)
   let p=numbering(if mode=="chapter" {"1"}else{mode},counter(page).at(loc).first())
   block(width:100%,above:before,below:0pt,breakable:false,{
     set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
     let show-prefix=prefix!=[]
     grid(columns:(if show-prefix{27pt}else{0pt},1fr,36pt),align:(left+top,left+top,right+bottom),
       prefix,
       block(inset:(left:indent,right:8pt),above:0pt,below:0pt,link(loc,t)),
       link(loc,p))
   })
 }
 let list-head(a)=block(width:100%,above:15.6pt,below:0pt,grid(columns:(1fr,36pt),align:(left,right),a,[Page]))
 head([Table of Contents],listed:false);list-head([Chapter])
 context {for e in query(heading.where(outlined:true)){
   let loc=e.location()
   let num=if e.level==1 and phase.at(loc)=="chapter" {ch.at(loc).first()}else{0}
   row(e.body,loc,indent:if e.level==1 {0pt}else{54pt+(e.level - 2)*12pt},prefix:if num>0 {[#num.]}else{[]},before:if e.level==1 {15.6pt}else{1.8pt})
 }}
 context {
   for (k,h,n) in ((table,[List of Tables],[Table]),(image,[List of Figures],[Figure])){
     let el=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if el.len()>=5 {
       flip();head(h);list-head(n)
       for e in el{
         let num=if e.numbering==none {[]}else{[#numbering(e.numbering,..e.counter.at(e.location())).]}
         row(e.caption.body,e.location(),prefix:num,indent:9pt)
       }
     }
   }
 }
 if m("abbreviations")!=""{flip();head([Key to Symbols or Abbreviations]);m("abbreviations")}
 if m("copyright-permission")!="" and not blind{flip();head([Copyright Permission],listed:false);m("copyright-permission")}
 if m("ai-disclosure")!="" and not blind{flip();head([GENERATIVE ARTIFICIAL INTELLIGENCE DISCLOSURE],listed:false);m("ai-disclosure")}
 set page(margin:bm,numbering:"1",footer:folio("1",(72pt-l)/2),footer-descent:21.5pt)
 counter(page).update(1)
 phase.update("chapter")
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:8pt,numbering:"1")
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(context {
     if c.numbering==none {c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())). #c.body]}
   })))
 }else{c}
 show figure.where(kind:table): f=>context {
   let t=if f.body.func()==table {f.body}else{f.body.fields().at("children",default:(f.body,)).first()}
   let hdr=t.fields().at("children",default:()).first(default:none)
   let aw=if landscape.get(){648pt}else{540pt-l}
   let is-long=measure(f.body,width:aw).height+32pt>648pt
   set block(above:27.6pt,below:27.6pt,breakable:is-long)
   if f.caption==none or hdr==none or hdr.func()!=table.header or t.func()!=table {f}
   else{
     let n=t.columns.len()
     let equal=t.columns.all(a=>a==auto)
     let tw=if equal {aw}else{measure(t,width:aw).width}
     set table(stroke:(_,y)=>(bottom:if y==0 {.5pt}else{none}))
     show table: it=>block(width:100%,above:0pt,below:0pt,breakable:true,align(left,it))
     show table.cell: cell=>context {
       let head=cell.y==0
       let cont=head and here().page()>f.location().page()
       let cap=if cont {
         let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
         block(width:aw,above:0pt,below:0pt,single([Table #num (Continued). #f.caption.body]))
       }else{[]}
       let gap=if cont{measure(cap,width:aw).height+8pt}else{0pt}
       block(width:if equal {tw * cell.colspan / n}else{auto},above:0pt,below:0pt,{
         if head and cell.x==0{
           if cont{place(top+left,pdf.artifact(cap))}
           place(top+left,dy:gap,pdf.artifact(line(length:tw,stroke:.8pt)))
         }
         if cont{v(gap,weak:false)}
         single(cell)
       })
     }
     f
   }
 }
 show figure.where(kind:image):f=>context {
   if f.placement==none {set block(above:27.6pt, below:27.6pt);f}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:e=>single(text(size:10pt,e))
 set footnote.entry(gap:12pt)
 show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 show math.equation.where(block:true):set block(above:15.6pt,below:15.6pt)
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
 for (i,(h,anchor,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchor.join()
   counter(footnote).update(0)
   if h!=none{ch.step();labelled-heading(h,head(h.body))}
   c.join()
 }
 phase.update("1")
 if m("glossary")!=""{flip();head([Glossary]);m("glossary")}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip();head([References])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   flip()
   let broadside=m("appendix-orientation",d:"portrait")=="landscape"
   set page(flipped:broadside,margin:if broadside {1in}else{bm},footer:folio("1",if broadside{0pt}else{(72pt-l)/2}))
   landscape.update(broadside)
   let all=parts(s("appendix"))
   for (i,(h,anchor,c)) in all.enumerate(){
     if i>0{flip()}
     anchor.join()
     let label=if all.len()>1 {[Appendix #numbering("A",i+1)]}else{[Appendix]}
     if h==none{head(label)}else{labelled-heading(h,head([#label: #h.body]))}
     c.join()
   }
 }
}
