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
 let noun=if phd {"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Education"}else{"Master of Science"})
 let major=m("major",d:if phd {"Educational Leadership"}else{""})
 let when=m("graduation-date")
 let year=m("copyright-year",d:when.split(" ").last())
 let chair=if blind {""}else{m("committee-chair")}
 let members=if blind {()}else{m("committee").split(regex("\s*;\s*")).filter(n=>n!="")}
 let phase=state("sfsu-folio","i")
 let flip()=pagebreak(weak:true)
 let folio(style)=context align(center,move(dy:-28.4pt,box(counter(page).display(style))))
 let arabic=context align(right,move(dy:12pt,box(str(here().page() - locate(<sfsu-body-start>).page() + 1))))
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let span(c,step:13.8pt)=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:step - 12pt,spacing:step - 12pt,justify:false)
   align(center,c)
 })
 let lines(cs)=cs.join(linebreak())
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show ref: it=>{
   if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
 }
 show heading:set text(size:12pt,weight:"bold")
 show heading.where(level:1):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading.where(level:2):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading.where(level:3):set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading.where(level:1):set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:2):set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:3):set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true)
 let front(c,gap:29.4pt,listed:true,top:26.8pt)={v(top,weak:false);show heading:set block(below:gap,sticky:true);head(c,listed:listed)}
 v(51.2pt,weak:false)
 span(strong(title))
 v(94.8pt,weak:false)
 span(lines(([A #noun submitted to the faculty of],[San Francisco State University],[In partial fulfillment of],[the requirements for],[the Degree])))
 v(29.4pt,weak:false);span(lines((degree,[In],major)),step:24.15pt)
 v(90.5pt,weak:false);span(lines(([by],author,[San Francisco, California],when)),step:27.6pt)
 flip()
 v(261.4pt,weak:false)
 span(lines(([Copyright by],author,year)))
 flip()
 front([Certification of Approval],gap:if phd {44.7pt}else{51.6pt},listed:false)
 {
   set par(first-line-indent:0pt,justify:false)
   [I certify that I have read #title#if author not in (none, "") [ by #author], and that in my opinion this work meets the criteria for approving a #lower(noun) submitted in partial fulfillment of the requirements for the degree of #degree#if major!="" [ in #major] at San Francisco State University.]
 }
 let people=((chair,m("chair-rank")),)+members.map(value=>{
   let a=value.split("|")
   (a.first(),a.at(1,default:""))
 })
 if not blind and (chair!="" or members.len()>0){
   v(57pt,weak:false)
   for (i,(name,rank)) in people.enumerate(){
     if i>0 {v(if people.len()>4 {17pt}else{29.05pt},weak:false)}
     block(width:100%,inset:(left:216pt),above:0pt,below:0pt,breakable:false,{
       set par(first-line-indent:0pt,leading:6.8pt,spacing:6.8pt)
       line(length:216pt,stroke:.45pt);v(10pt,weak:false)
       if name!=""{name}
       if rank!=""{linebreak();rank}
       if i==0{linebreak();[#noun Committee Chair]}
     })
   }
 }
 flip()
 front([Abstract],gap:if phd {59.7pt}else{66.6pt},listed:false)
 {set par(first-line-indent:0pt);s("abstract")}
 keyword-note
 set page(numbering:"i",footer:folio("i"),footer-descent:0pt)
 counter(page).update(5)
 if not blind and m("preface")!=""{front([Preface],top:40.8pt,gap:if phd{22.7pt}else{29.6pt},listed:false);{set par(first-line-indent:0pt,justify:true);m("preface")};flip()}
 if not blind and has("acknowledgements"){front([Acknowledgements],listed:false,gap:if phd{22.7pt}else{29.6pt});{set par(first-line-indent:0pt,justify:true);s("acknowledgements")};flip()}
 let row(t,loc,indent:0pt,main:true,toc:false)=context{
   let p=numbering(if phase.at(loc)=="i" {"i"}else{"1"},counter(page).at(loc).first())
   block(width:100%,above:if toc and main{12pt}else{0pt},below:if toc{1.8pt}else if main{12pt}else{1.8pt},breakable:false,{
     set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
     set text(weight:if main{"bold"}else{"regular"})
     grid(columns:(1fr,25pt),column-gutter:2pt,align:(left+top,right+bottom),
       block(inset:(left:indent),above:0pt,below:0pt,link(loc,[#t#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) ])),
       link(loc,p))
   })
 }
 front([Table of Contents],listed:false,gap:if phd{22.7pt}else{29.6pt})
 context {for e in query(heading.where(outlined:true)){
   let loc=e.location()
   if phase.at(loc)!="appendix-detail" {
     row(e.body,loc,indent:if e.level==1 {0pt}else{12pt+(e.level - 2)*12pt},main:e.level==1,toc:true)
   }
 }}
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let el=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if el.len()>0 {
       flip();front(h,gap:if phd{22.7pt}else{29.6pt})
       for e in el{
         let num=if e.numbering==none {[]}else{[#e.supplement #numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#num#e.caption.body],e.location())
       }
     }
   }
 }
 if has("appendix"){
   flip();front([List of Appendices],gap:if phd{22.7pt}else{29.6pt})
   context {for e in query(heading).filter(q=>phase.at(q.location())=="appendix-detail" and q.level==1){row(e.body,e.location())}}
 }
 set page(margin:(left:72pt,right:72pt,top:85pt,bottom:72pt),numbering:"1",header:arabic,header-ascent:13.8pt,footer:none)
 counter(page).update(1)
 phase.update("1")
 [#metadata(none) <sfsu-body-start>]
 set table(align:left+top,stroke:.45pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:12pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,
     align(if phd {left}else{center},{
       set par(first-line-indent:0pt,leading:if phd {15.6pt}else{1.8pt},spacing:1.8pt)
       context {
         if c.numbering==none {c.body}else{
           let n=numbering(c.numbering,..c.counter.at(c.location()))
           if phd {[#strong([#c.supplement #n])#linebreak()#emph(c.body)]}
           else {strong([#c.supplement #n. #c.body])}
         }
       }
     }))
 }else{c}
 show figure.where(kind:table):f=>context {
   let fit=measure(f.body,width:468pt).height+54pt
   set block(above:27.6pt,below:27.6pt,breakable:fit>635pt)
   if phd {set align(left);f}else{f}
 }
 show figure.where(kind:image):f=>context {
   if f.placement==none {set block(above:27.6pt, below:27.6pt);f}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
  let parts(content)={
    let nodes=if content.has("children"){content.children}else{(content,)}
    let groups=()
    let h=none
    let a=()
    let anchor=none
    for e in nodes {
      if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1 {
        let last=a.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(x=>x.first()).last(default:none)
        let carry=if last!=none and a.at(last).func()==(context []).func(){a.at(last)}else{none}
        if carry!=none {let removed=a.remove(last)}
        if h!=none or a.any(q=>q.func()!=parbreak and q not in ([],[ ])){groups.push((h,a,anchor))}
        h=e
        a=()
        anchor=carry
      }else{a.push(e)}
    }
    if h!=none or a.len()>0{groups.push((h,a,anchor))}
    groups
  }
 for (i,(h,c,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   a
   if h!=none {
     show heading:set block(below:if phd {22.7pt}else{29.6pt},sticky:true)
     labelled-heading(h,head(h.body))
   }
   if phd{
     show heading.where(level:4):it=>strong([#it.body. ])
     show heading.where(level:5):it=>strong(emph([#it.body. ]))
     oni-run-in-headings(c.join())
   }else{
     show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
     show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
     c.join()
   }
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head([References])
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all=parts(s("appendix"))
   if all.len()>1 and all.first().first()==none{
     let intro=all.remove(0).at(1)
     all.at(0)=(all.first().at(0),intro+all.first().at(1),all.first().at(2))
   }
   for (i,(h,c,a)) in all.enumerate(){
     flip()
     if i==0 {phase.update("1");head(if all.len()==1 {[Appendix]}else{[Appendices]})}
     phase.update("appendix-detail")
     a
     let label=[Appendix #numbering("A",i+1)]
     if h==none{head(label,listed:false)}else{labelled-heading(h,head([#label: #h.body],listed:false))}
     {set par(leading:1.8pt,spacing:1.8pt);c.join()}
   }
 }
}
