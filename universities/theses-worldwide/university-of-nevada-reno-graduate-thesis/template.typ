#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 show:oni-academic-defaults
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let doc=m("degree_level",d:"doctoral")=="doctoral"
 let noun=if doc{"dissertation"}else{"thesis"}
 let role=if doc{"Dissertation Advisor"}else{"Thesis Advisor"}
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let author=names.join(", ")
 let degree=m("degree",d:if doc{"Doctor of Philosophy"}else{"Master of Science"})
 let program=m("program")
 let graduation=m("graduation")
 let chair=if blind{""}else{m("advisor")}
 let co=if blind{""}else{m("coadvisor")}
 let members=if blind{()}else{m("committee").split(regex("[;\\n]+\\s*")).filter(x=>x!="")}
 let rep=if blind{""}else{m("representative")}
 let dean=if blind{""}else{m("dean")}
 let phase=state("unr-folio-mode","i")
 let flip()=pagebreak(weak:true)
 let single(c)={set par(first-line-indent:0pt,leading:3.8pt,spacing:3.8pt,justify:false);c}
 let line-center(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let heading-major(t,listed:true)=heading(level:1,numbering:none,outlined:listed,t)
 let folio(fmt)=context align(center,box(counter(page).display(fmt)))
 let dated=if graduation.contains(","){graduation}else{let bits=graduation.split(" ");if bits.len()>=2{bits.first()+", "+bits.last()}else{graduation}}
 let lineup(items,limit:645pt,w:468pt)=context {
   let h=items.map(a=>measure(a.last(),width:w).height).sum()
   let air=items.map(a=>a.first()).sum()
   let f=if air==0pt{1}else{calc.min(1,calc.max(0,(limit - h)/air))}
   for (g,c) in items{if g>0pt{v(f*g,weak:false)};c}
 }

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ProQuest submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,header:none,footer:none,numbering:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 let cover=(
   (if doc{91.3pt}else{125.6pt},line-center([University of Nevada, Reno])),
   (99.2pt,line-center(strong(title))),
   (if doc{99.5pt}else{67.2pt},line-center([A #noun submitted in partial fulfillment of the#linebreak()requirements for the degree of #degree#if program!=""{[ in#linebreak()#program]}])),
   (if doc{115.1pt}else{83.4pt},line-center([by])),
   (19.7pt,line-center(author)),
   (if doc{19.8pt}else{35.6pt},line-center(if chair!=""{[#chair/#role]}else{box(height:12pt)})),
   (if doc{19.7pt}else{51.5pt},line-center(dated)),
 )
 lineup(cover)
 flip()
 if not blind and m("copyright_page",d:false) {
   v(214.4pt,weak:false)
   let year=m("copyright_year",d:graduation.split(" ").last(default:""))
   line-center([Copyright by #author #year#linebreak()All Rights Reserved])
   flip()
 }
 if m("approval_page",d:true){
   let approvers=((chair,[Advisor]),..if co!=""{((co,[Co-advisor]),)}else{()},
     ..members.map(x=>(x,[Committee Member])),
     (rep,[Graduate School Representative]))
   let profile=approvers.filter(a=>a.first()!="")
   let roster=block(width:100%,above:0pt,below:0pt,{
     for (i,(name,label)) in profile.enumerate(){
       if i>0{v(if profile.len()>5{3pt}else if doc{10.8pt}else{12.7pt},weak:false)}
       line-center([#name#linebreak()#emph(label)])
     }
   })
   // The framed region comes from the genuine unsigned school sample, not a form image.
   block(width:442pt,height:601.5pt,above:0pt,below:0pt,{
     place(top+right,dx:32pt,dy:11.5pt,pdf.artifact(rect(width:441.7pt,height:601.5pt,stroke:2.25pt+rgb("#003366"))))
     pad(left:78pt,right:12pt,{
       lineup((
        (37.7pt,line-center(pdf.artifact(image("unr-graduate-mark.png",width:49.7pt,alt:"University of Nevada, Reno Graduate School")))),
        (10pt,line-center([THE GRADUATE SCHOOL])),
        (16.6pt,line-center([We recommend that the #noun#linebreak()prepared under our supervision by])),
        (15.4pt,line-center(strong(upper(author)))),
        (15.4pt,line-center([entitled])),
        (9.8pt,line-center(strong(title))),
        (33.9pt,line-center([be accepted in partial fulfillment of the#linebreak()requirements for the degree of])),
        (12.6pt,line-center(strong(degree))),
        (if doc{16pt}else{24.5pt},roster),
        (if doc{11pt}else{16pt},line-center([#if dean!=""{[#dean, Dean#linebreak()]}#emph[Graduate School]])),
        (11pt,line-center(dated)),
       ),limit:580pt,w:352pt)
     })
   })
 }
 set page(numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(1)
 heading-major([Abstract],listed:false)
 s("abstract")
 keyword-notice()
 for (k,t) in (("dedication",[Dedication]),("acknowledgements",[Acknowledgments])){
   if not blind and has(k){flip();heading-major(t,listed:k!="dedication");s(k)}
 }
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let style=phase.at(location)
   block(width:100%,above:0pt,below:15.6pt,breakable:false,{
     set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false)
     grid(columns:(1fr,25pt),column-gutter:6pt,align:(left+top,right+top),
       pad(left:indent,link(location,[#t#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(style,p)))
   })
 }
 flip()
 heading-major([Table of Contents],listed:false)
 context{
   for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
     row(e.body,e.location(),indent:(e.level - 1)*18pt)
   }
 }
 context {
   for (k,t) in ((table,[List of Tables]),(image,[List of Figures])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();heading-major(t)
       for e in elems {
         let tag=if e.numbering==none{[]}else{[#e.supplement #numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#tag#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set block(breakable:true)
 show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(left,single(c)))
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show quote.where(block:true):q=>block(inset:(left:36pt),single(q.body))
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
   if h!=none{labelled-heading(h,heading-major(h.body))}
   body.join()
 }
 if has("appendix"){
   let groups=parts(s("appendix"))
   for (i,(h,anchor,body)) in groups.enumerate(){
     flip()
     anchor.join()
     let prefix=if groups.len()>1{[Appendix #numbering("A",i+1)]}else{[Appendix]}
     if h==none{heading-major(prefix)}else{labelled-heading(h,heading-major([#prefix: #h.body]))}
     body.join()
   }
 }
 if has("notes"){flip();heading-major([Notes]);single(s("notes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip();heading-major([References])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
}
