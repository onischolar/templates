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
 let noun=if phd{"dissertation"}else{"thesis"}
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=names.join(", ")
 let cited-name=if blind{""}else{m("author-last-first",d:author)}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let abbrev=m("degree-short",d:if phd {"Ph.D."}else{"M.S."})
 let grad=m("graduation-year")
 let department=m("department")
 let bind=m("bound-copy",d:false)
 let copy=m("copyright-page",d:false) and not blind
 let l=if bind{108pt}else{72pt}
 let bm=(left:l,right:72pt,top:72pt,bottom:72pt)
 let phase=state("wright-folio","i")
 let flip()=pagebreak(weak:true)
 let folio(style)=context align(center,move(dx:(72pt-l)/2,dy:-12pt,box(counter(page).display(style))))
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let span(c,step:13.8pt)=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:step - 12pt,spacing:step - 12pt,justify:false)
   align(center,c)
 })
 let lines(xs)=xs.filter(x=>x not in ("",[],none)).join(linebreak())

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the OhioLINK ETD submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:bm,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true,top:72pt,gap:15.6pt,original:none)={v(top,weak:false);show heading:set block(below:gap,sticky:true);let h=heading(c,level:1,numbering:none,outlined:listed,bookmarked:true);if original==none{h}else{labelled-heading(original,h)}}
 v(72pt,weak:false);span(upper(title))
 v(105pt,weak:false);span(lines(([A #noun submitted in partial fulfillment of the],[requirements for the degree of],degree)))
 v(35pt,weak:false);span([By])
 v(44pt,weak:false);span(lines((upper(author),if blind {""}else{m("prior-degrees")})))
 v(1fr);span(lines((grad,[Wright State University])));v(58pt,weak:false)
 if copy {
   flip();v(322pt,weak:false)
   span(lines(([COPYRIGHT BY],upper(author),grad)),step:27.6pt)
 }
 flip()
 v(72pt,weak:false)
 span([WRIGHT STATE UNIVERSITY#linebreak()COLLEGE OF GRADUATE PROGRAMS AND HONORS STUDIES],step:24pt)
 let advisor=if blind{""}else{m("advisor")}
 let chair=if blind{""}else{m("program-chair")}
 let chair-role=m("chair-role",d:if phd{"Program Director"}else{"Department Chair"})
 let dean=if blind{""}else{m("dean")}
 let member-names=if blind{()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 v(9pt,weak:false)
 let date-row=block(width:100%,above:0pt,below:0pt,align(right,single(if blind {[]}else{m("defense-date")})))
 date-row
 v(4pt,weak:false)
 let statement=block(width:100%,above:0pt,below:0pt,single([I HEREBY RECOMMEND THAT THE #upper(noun) PREPARED UNDER MY SUPERVISION#if author not in (none, "") [ BY #author], ENTITLED #title, BE ACCEPTED IN PARTIAL FULFILLMENT OF THE REQUIREMENTS FOR THE DEGREE OF #degree.]))
 statement
 let short-rule=if l==108pt {180pt}else{199pt}
 let signup(person,role:[],step:18pt,factor:1)=block(width:100%,above:0pt,below:0pt,breakable:false,{
   line(length:short-rule,stroke:.48pt)
   v(3pt + 3pt*factor,weak:false)
   single(person)
   if role!=[]{single(role)}
   v(step*factor,weak:false)
 })
 let approvals(factor)={
   v((if member-names.len()>4 {27pt}else if not phd {39pt}else{45pt})*factor,weak:false)
   block(width:100%,above:0pt,below:0pt,{
     grid(columns:(1fr,short-rule),align:(left+top,left+top),
       [],
       {
         if advisor!=""{signup(advisor,role:[#if phd {"Dissertation"}else{"Thesis"} Director],factor:factor)}
         if chair!=""{signup(chair,role:chair-role,factor:factor)}
         if phd and dean!=""{signup(dean,role:[Dean, College of Graduate Programs & Honors Studies],step:0pt,factor:factor)}
       })
   })
   if member-names.len()>0{
     block(width:100%,above:0pt,below:0pt,single([Committee on#linebreak()Final Examination]))
     v(13pt*factor,weak:false)
     for member in member-names{signup(member,step:if member-names.len()>5{7pt}else if member-names.len()>4{8pt}else{12pt},factor:factor)}
   }
   if not phd and dean!=""{signup(dean,role:[Dean, College of Graduate Programs & Honors Studies],step:0pt,factor:factor)}
 }
 if advisor!="" or chair!="" or dean!="" or member-names.len()>0{
   context {
     let w=540pt-l
     let space=648pt - 72pt - 36pt - 9pt - 4pt - measure(date-row,width:w).height - measure(statement,width:w).height
     let normal=measure(block(above:0pt,below:0pt,approvals(1)),width:w).height
     let tight=measure(block(above:0pt,below:0pt,approvals(0)),width:w).height
     let ratio=if normal<=space or normal<=tight {1}else{calc.min(1,calc.max(0,(space - tight)/(normal - tight)))}
     approvals(ratio)
   }
 }
 set page(margin:bm,numbering:"i",footer:folio("i"),footer-descent:18pt)
 counter(page).update(if copy {4}else{3})
 head([ABSTRACT],listed:false,gap:24pt)
 block(width:100%,above:0pt,below:0pt,single([
   #if cited-name!="" [#cited-name. ]#abbrev#if department!="" [ #department,] Wright State University#if grad!="" [, #grad]. #title.
 ]))
 v(45pt,weak:false)
 s("abstract")
 keyword-notice()
 let row(t,loc,indent:0pt,prefix:[],gap:15.6pt)=context{
   let p=numbering(phase.at(loc),counter(page).at(loc).first())
   block(width:100%,above:0pt,below:gap,breakable:false,{
     set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
     grid(columns:(if prefix==[]{0pt}else{27pt},1fr,28pt),column-gutter:3pt,align:(left+top,left+top,right+bottom),
       prefix,
       block(inset:(left:indent),above:0pt,below:0pt,link(loc,[#t#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(loc,p))
   })
 }
 flip()
 {
   set page(margin:(left:l,right:72pt,top:100pt,bottom:72pt),header:context{
     if here().page()>locate(<wright-contents-start>).page(){
       align(left,move(dy:-16pt,box([TABLE OF CONTENTS (Continued)])))
     }
   },header-ascent:0pt)
   [#metadata(none) <wright-contents-start>]
   head([TABLE OF CONTENTS],listed:false,top:44pt,gap:9pt)
   block(width:100%,above:0pt,below:15.6pt,align(right,[Page]))
   context {for e in query(heading.where(outlined:true)){
     row(e.body,e.location(),indent:if e.level==1 {0pt}else{24pt+(e.level - 2)*12pt})
   }}
 }
 context {
   for (k,h,n) in ((image,[LIST OF FIGURES],[Figure]),(table,[LIST OF TABLES],[Table])){
     let el=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if el.len()>0{
       flip();head(h,listed:false)
       block(width:100%,above:0pt,below:15.6pt,grid(columns:(1fr,28pt),align:(left,right),n,[Page]))
       for e in el{
         let num=if e.numbering==none {[]}else{[#numbering(e.numbering,..e.counter.at(e.location())).]}
         row(e.caption.body,e.location(),prefix:num,gap:15.6pt)
       }
     }
   }
 }
 for (k,h) in (("preface",[PREFACE]),("acknowledgements",[ACKNOWLEDGMENT]),("dedication",[DEDICATION])){
   if k=="acknowledgements" and has(k) and not blind{flip();head(h,listed:false);s(k)}
   if k!="acknowledgements" and m(k)!="" and not blind{flip();head(h,listed:false);m(k)}
 }
 set page(margin:bm,numbering:"1",header:none,footer:folio("1"),footer-descent:18pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:.45pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(context{
     if c.numbering==none {c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())). #c.body]}
   })))
 }else{c}
 show figure.where(kind:table):f=>context{
   let w=540pt-l
   let ht=measure(f.body,width:w).height+38pt
   set block(breakable:ht>648pt)
   f
 }
 show figure.where(kind:image):f=>context{
   if f.placement==none{set block(above:27.6pt, below:27.6pt);f}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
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
   if h!=none{head([#numbering("I",i+1). #upper(h.body)],original:h)}
   c.join()
 }
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   if all-parts.len()>1 and all-parts.first().first()==none{
     let prefix=all-parts.remove(0)
     let (h,c,a)=all-parts.first()
     all-parts.at(0)=(h,prefix.at(1)+c,a)
   }
   for (i,(h,c,a)) in all-parts.enumerate(){
     flip()
     a
     let tag=[APPENDIX #numbering("A",i+1)]
     head(if h==none{tag}else{[#tag #linebreak()#upper(h.body)]},original:h)
     c.join()
   }
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head([BIBLIOGRAPHY])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if not blind and m("vita")!=""{flip();head([VITA]);m("vita")}
 if m("index")!=""{flip();head([INDEX]);m("index")}
}
