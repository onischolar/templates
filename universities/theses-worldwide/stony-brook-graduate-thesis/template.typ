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
 let kind=m("degree",d:"phd")
 let phd=kind=="phd"
 let degree=(phd:"Doctor of Philosophy",ma:"Master of Arts",ms:"Master of Science",mfa:"Master of Fine Arts").at(kind,default:"Doctor of Philosophy")
 let noun=if phd{"dissertation"}else{"thesis"}
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=names.join(", ")
 let program=m("program")
 let conc=m("concentration")
 let month=m("month")
 let year=m("year")
 let date=(month,year).filter(x=>x!="").join(" ")
 let copyright=m("copyright",d:false) and not blind
 let leading=if m("body-spacing",d:"single")=="double"{15.6pt}else{3.85pt}
 let line-step=12pt+leading
 let phase=state("sbu-roman",true)
 let margins=72pt
 let flip()=pagebreak(weak:true)
 let folio(form)=context align(center,move(dy:2.8pt,box(text(size:11pt,numbering(form,counter(page).get().first())))))
 let para(c,leading:3.85pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let centered(ls,step:31.7pt)=block(width:100%,above:0pt,below:0pt,breakable:false,
   align(center,para(ls.join(linebreak()),leading:step - 12pt)))
 let b(x)=strong(x)
 let cons=if conc!=""{b([( #conc )])}else{[]}
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,leading:leading)
 show heading:set block(above:leading,below:leading,sticky:true)
 show heading.where(level:1):set align(center)
 let head(c,listed:true,source:none)=preserve-heading(source,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 v(if phd{30.9pt}else{62.6pt},weak:false)
 centered((b(title),if phd{[A Dissertation Presented]}else{[A Thesis Presented]},[by],b(author),[to],[The Graduate School],[in Partial Fulfillment of the],[Requirements],[for the Degree of],b(degree),[in],b(program),cons))
 v(35.5pt,weak:false)
 centered(([Stony Brook University],))
 v(51.4pt,weak:false)
 centered((b(date),))
 flip()
 if copyright{
   v(if phd{506.4pt}else{522.2pt},weak:false)
   centered(([Copyright by],author),step:15.85pt)
   v(19.85pt,weak:false)
   centered((year,))
   flip()
 }
 set page(numbering:"i",footer:folio("i"),footer-descent:18pt)
 counter(page).update(2)
 centered((b([Stony Brook University]),[The Graduate School]),step:31.7pt)
 v(19.7pt,weak:false)
 centered((b(author),))
 v(35.55pt,weak:false)
 centered(([We, the #noun committee for the above candidate for the],[#degree degree, hereby recommend],[Acceptance of this #noun.]))
 let raw(k)=if blind{""}else{m(k)}
 let members=(
   (raw("advisor"),raw("advisor-department"),if phd{"Dissertation Advisor"}else{"Thesis Advisor"}),
   (raw("chair"),raw("chair-department"),if phd{"Chairperson of Defense"}else{"Second Committee Member"}),
 )
 for l in raw("committee").split("\n"){
   let f=l.split(regex("\\s*\\|\\s*"))
   if f.first(default:"")!=""{members.push((f.first(),f.at(1,default:""),f.at(2,default:"")))}
 }
 let member(c)={
   let (name,unit,role)=c
   centered((b(if role==""{name}else{[#name – #role]}),b(unit)),step:15.85pt)
 }
 if members.any(t=>t.first()!=""){
   v(if members.len()>4{19.7pt}else{35.55pt},weak:false)
   if members.len()>4{
     grid(columns:(1fr,1fr),column-gutter:12pt,row-gutter:14pt,align:center+top,..members.filter(t=>t.first()!="").map(member))
   }else{
     for (i,entry) in members.enumerate(){
       if entry.first()!=""{if i>0{v(35.55pt,weak:false)};member(entry)}
     }
   }
 }
 v(if phd{35.55pt}else{60pt},weak:false)
 centered(([This #noun is accepted by the Graduate School],))
 v(35.55pt,weak:false)
 centered((raw("dean"),[Dean of the Graduate School]),step:15.85pt)
 flip()
 centered(([Abstract of the #if phd{"Dissertation"}else{"Thesis"}],b(title),[by],b(author),b(degree),[in],b(program),cons,[Stony Brook University],b(year)))
 v(19.7pt,weak:false)
 para(if has("abstract-en"){s("abstract-en")}else{s("abstract")},leading:leading)
 if has("abstract-en") and has("abstract"){v(leading,weak:true);s("abstract")}
 keyword-note
 if not blind and m("dedication")!=""{flip();head([Dedication],listed:false);para(m("dedication"),leading:leading)}
 if has("frontispiece"){flip();head([Frontispiece],listed:false);s("frontispiece")}
 let row(c,loc,inset:0pt)=context{
   let form=if phase.at(loc){"i"}else{"1"}
   let num=numbering(form,counter(page).at(loc).first())
   block(width:100%,above:0pt,below:3.85pt,breakable:false,{
     set par(first-line-indent:0pt,leading:3.85pt,spacing:3.85pt)
     grid(columns:(1fr,24pt),column-gutter:3pt,align:(left+top,right+bottom),
      block(inset:(left:inset),above:0pt,below:0pt,link(loc,[#c#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) ])),
      link(loc,num))
   })
 }
 flip()
 head([Table of Contents],listed:false)
 context{for h in query(heading.where(outlined:true)){row(h.body,h.location(),inset:18pt*(h.level - 1))}}
 context{
   for (k,h) in ((image,[List of Figures]),(table,[List of Tables])){
     let entries=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if entries.len()>0{
       flip();head(h)
       for e in entries{
         let tag=if e.numbering==none{[]}else{[#e.supplement #numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#tag#e.caption.body],e.location())
       }
     }
   }
 }
 for (k,h) in (("illustrations",[List of Illustrations]),("abbreviations",[List of Abbreviations]),("preface",[Preface]),("acknowledgements",[Acknowledgements]),("vita",[Vita, Publications, and/or Fields of Study])){
   if not blind and (k!="vita" or phd) and (if k=="acknowledgements"{has(k)}else{m(k)!=""}){
     flip();head(h)
     if k=="acknowledgements"{s(k)}else{m(k)}
   }
 }
 set page(numbering:"1",footer:folio("1"))
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top,stroke:.45pt)
 show table.cell:set par(first-line-indent:0pt,leading:3.85pt,spacing:3.85pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set align(left)
 show figure.caption:c=>if c.kind in (image,table){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,inset:if c.kind==table{(left:36pt,right:36pt)}else{0pt},align(left,para(context{
     if c.numbering==none{c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())). #c.body]}
   })))
 }else{c}
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:line-step,below:line-step,inset:(left:36pt,right:36pt),f)
 }else{set place(clearance:calc.max(line-step,place.clearance.to-absolute()));f}
 show figure.where(kind:table):f=>context{
   let w=measure(f.body,width:396pt).height
   set block(above:line-step,below:line-step,breakable:w+30pt>648pt)
   show table: it=>block(width:100%,above:0pt,below:0pt,breakable:true,inset:(left:36pt,right:36pt),align(left,it))
   f
 }
 set footnote.entry(separator:line(length:83pt,stroke:.55pt),clearance:line-step,gap:line-step)
 show footnote.entry:set par(first-line-indent:0pt,leading:3.85pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let chunks(c)={
   let h=none
   let a=()
   let anchor=none
   let out=()
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let last=a.enumerate().filter(((i,p))=>p not in ([],[ ]) and p.func()!=parbreak).map(p=>p.first()).last(default:none)
       let carry=if last!=none and a.at(last).func()==(context []).func(){a.at(last)}else{none}
       if carry!=none{let removed=a.remove(last)}
       if h!=none or a.any(q=>q.func()!=parbreak and q not in ([],[ ])){out.push((h,a,anchor))}
       h=e;a=();anchor=carry
     }else{a.push(e)}
   }
   if h!=none or a.any(q=>q.func()!=parbreak and q not in ([],[ ])){out.push((h,a,anchor))}
   out
 }
 for (i,(h,a,binding)) in chunks(s("body")).enumerate(){
   if i>0{flip()}
   binding
   if h!=none{head(h.body,source:h);v(60pt,weak:false)}
   a.join()
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head([Bibliography])
   render-bib(s("bibliography"),size:12pt,leading:3.85pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if m("index")!=""{flip();head([Index]);m("index")}
 if has("appendix"){
   let groups=chunks(s("appendix"))
   if groups.len()>1 and groups.first().first()==none and groups.at(1).first()!=none{
     let intro=groups.remove(0).at(1)
     let (h,a,binding)=groups.first()
     groups.at(0)=(h,intro+a,binding)
   }
   for (i,(h,a,binding)) in groups.enumerate(){
     flip()
     binding
     let tag=[Appendix #numbering("A",i+1)]
     head(if h==none{tag}else{[#tag: #h.body]},source:h)
     a.join()
   }
 }
}
