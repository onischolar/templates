#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 let m(k,d:"")={let p=meta.at(k,default:d);if p in ("",none){d}else{p}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let noun=if phd{"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=names.join(", ")
 let department=m("department")
 let program=m("program")
 let prior=if blind{""}else{m("prior-credentials")}
 let month=m("degree-month")
 let year=m("degree-year")
 let grad=(month,year).filter(a=>a!="").join(" ")
 let chair=if blind{""}else{m("chair")}
 let members=if blind{()}else{m("committee").split(regex("\\s*;\\s*")).filter(a=>a!="")}
 let dean=if blind{""}else{m("dean")}
 let flip()=pagebreak(weak:true)
 let roman=state("utep-prelims",true)
 let caps=m("major-heading-case",d:"title-case")=="upper-case"
 let cas(c)=if caps{upper(c)}else{c}

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ProQuest submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 let head(c,listed:true,target:none)=labeled(heading(cas(c),level:1,outlined:listed,numbering:none),target:target)
 let no-indent(c,lead:1.8pt)={set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false);c}
 let lines(arr,lead:15.6pt,side:center)=block(width:100%,above:0pt,below:0pt,breakable:false,align(side,no-indent(arr.join(linebreak()),lead:lead)))
 let title-triangle=context{
   let words=upper(title).split(regex("\\s+")).filter(x=>x!="")
   let groups=()
   let current=""
   for w in words{
     let candidate=if current==""{w}else{current+" "+w}
     let maxwidth=calc.max(320pt,468pt - groups.len()*34pt)
     if measure(candidate).width>maxwidth and current!=""{groups.push(current);current=w}else{current=candidate}
   }
   if current!=""{groups.push(current)}
   if groups.len()==0{groups.push("")}
   lines(groups)
 }
 let cover-spread(pairs,limit:641pt)=context{
   let ink=pairs.map(x=>measure(x.last(),width:468pt).height).sum()
   let gaps=pairs.map(x=>x.first()).sum()
   let fit=calc.min(1,calc.max(0,(limit - ink)/gaps))
   for (g,c) in pairs{if g>0pt{v(g*fit,weak:false)};c}
 }
 let sign(c)=block(width:100%,above:0pt,below:0pt,breakable:false,{
   line(length:100%,stroke:.5pt)
   v(2pt,weak:false)
   lines((c,),lead:1.8pt,side:left)
 })
 let comm=block(width:100%,above:0pt,below:0pt,inset:(left:211.5pt,right:6pt),{
   lines(([APPROVED:],),lead:1.8pt,side:left)
   v(34pt,weak:false)
   let people=(if chair==""{()}else{([#chair, Chair],)})+members
   for (i,x) in people.enumerate(){
     if i>0{v(if people.len()>4{14.4pt}else{25pt},weak:false)}
     sign(x)
   }
 })
 cover-spread(((0pt,title-triangle),(75pt,lines((upper(author),if program==""{[]}else if phd{[Doctoral Program in #program]}else{[Master’s Program in #program]}))),
 (85pt,comm)),limit:560pt)
 v(1fr)
 block(width:100%,above:0pt,below:0pt,inset:(left:4pt,right:218pt),sign([#dean#linebreak()Dean of the Graduate School]))
 v(19.5pt,weak:false)
 flip()
 if m("copyright",d:false) and not blind and author!=""{lines(([Copyright #year #author],));flip()}
 if not blind and m("dedication")!=""{
   head([Dedication],listed:false)
   lines((m("dedication"),))
   flip()
 }
 let byline=if prior==""{[ #upper(author) ]}else{[#upper(author), #prior]}
 cover-spread(((0pt,title-triangle),
   (49.2pt,lines(([by],))),
   (43.2pt,lines((byline,))),
   (68pt,lines((upper(noun),))),
   (43.2pt,lines(([Presented to the Faculty of the Graduate School of],[The University of Texas at El Paso],[in Partial Fulfillment],[of the Requirements],[for the Degree of]))),
   (53.2pt,lines((upper(degree),))),
   (63.2pt,lines((department,[THE UNIVERSITY OF TEXAS AT EL PASO],grad)))))
 let folio(form)=context{
   let page-no=here().page()
   let n=if form=="1"{page-no - locate(<utep-body-start>).page() + 1}else{page-no}
   place(top+center,dy:708pt,box(numbering(form,n)))
 }
 set page(margin:(left:72pt,right:72pt,top:72pt,bottom:87.6pt),numbering:"i",background:folio("i"),footer:none)
 if not blind and has("acknowledgements"){head([Acknowledgements]);s("acknowledgements");flip()}
 if not blind and m("preface")!=""{head([Preface]);m("preface");flip()}
 if has("abstract") or has("abstract-en"){
   head([Abstract]);if has("abstract-en"){s("abstract-en")}else{s("abstract")}
    keyword-notice()
    flip()
  }else if m("keywords_list",d:()).len()>0{
    keyword-notice()
    flip()
  }
 let row(c,l,depth:0)=context{
    let f=if roman.at(l){"i"}else{"1"}
    let p=numbering(f,counter(page).at(l).first())
    block(width:100%,above:0pt,below:15.6pt,breakable:false,no-indent(
      grid(columns:(1fr,25pt),column-gutter:3pt,align:(left+top,right+bottom),
       block(above:0pt,below:0pt,inset:(left:18pt*depth),link(l,[#c#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.4pt,[.]))) ])),link(l,p))))
 }
 head([Table of Contents])
 context{
   for h in query(heading.where(outlined:true)){
     let l=h.location()
     let c=if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(l)) #h.body]}
     row(c,l,depth:h.level - 1)
   }
 }
 context{
   for (k,n) in ((table,[List of Tables]),(image,[List of Figures]),("illustration",[List of Illustrations])){
     let all=query(figure.where(kind:k)).filter(y=>y.caption!=none and y.outlined)
     if all.len()>=3 or (all.len()>0 and m("short-lists",d:false)){
       flip();head(n)
       for o in all{
         let tag=if o.numbering==none{[]}else{[#o.supplement #numbering(o.numbering,..o.counter.at(o.location())): ]}
         row([#tag#o.caption.body],o.location())
       }
     }
   }
 }
 set page(numbering:"1",background:folio("1"))
 counter(page).update(1)
 roman.update(false)
 [#metadata(none) <utep-body-start>]
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:8pt,numbering:"1")
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:"illustration"):set figure(supplement:[Illustration])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:"illustration"):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image,"illustration"){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,no-indent(c)))
 }else{c}
 show figure.where(kind:table):f=>context{
   set block(breakable:measure(f.body,width:468pt).height+46pt>648pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt)
 let sections(c,appendix:false)={
   let z=()
   let out=()
   let h=none
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       if h!=none{out.push((h,z));z=()}
       h=e
     }else{z.push(e)}
   }
   if h!=none or z.len()>0{out.push((h,z))}
   out
 }
 let number-at(chapter,c)={
   counter(figure.where(kind:table)).update(0)
   counter(figure.where(kind:image)).update(0)
   counter(figure.where(kind:"illustration")).update(0)
   counter(math.equation).update(0)
   let fmt(..n)=chapter+"."+str(n.pos().last())
   let eq(..n)="("+chapter+"."+str(n.pos().last())+")"
   set figure(numbering:fmt)
   set math.equation(numbering:eq,supplement:[Equation])
   c
 }
 for (i,(h,c)) in sections(s("body")).enumerate(){
   if i>0{flip()}
   if h!=none{head([#if caps{[CHAPTER]}else{[Chapter]} #str(i+1): #h.body],target:h.at("label",default:none))}
   let fmt(..n)=(str(i+1),..n.pos().slice(1).map(str)).join(".")
   {
     show heading.where(level:2):set heading(numbering:fmt)
     show heading.where(level:3):set heading(numbering:fmt)
     show heading.where(level:4):set heading(numbering:fmt)
     counter(heading).update((i+1,))
     number-at(str(i+1),c.join())
   }
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(m("references-title",d:"References"))
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if m("glossary")!=""{flip();head([Glossary]);m("glossary")}
 if has("appendix"){
   for (i,(h,c)) in sections(s("appendix"),appendix:true).enumerate(){
     flip()
     let a=numbering("A",i+1)
     let p=if sections(s("appendix"),appendix:true).len()==1{[Appendix]}else{[Appendix #a]}
     head(if h==none{p}else{[#p: #h.body]},target:if h==none{none}else{h.at("label",default:none)})
     number-at(a,c.join())
   }
 }
 flip();head([Vita])
 if not blind and author!=""{
   author
   if m("vita")!=""{parbreak();m("vita")}
   if m("vita-email")!=""{parbreak();[Contact: #m("vita-email")]}
 }
}