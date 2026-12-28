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
 let noun=if phd{"Dissertation"}else{"Thesis"}
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=names.join(", ")
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let program=m("department")
 let date=m("commencement")
 let year=m("copyright-year",d:date.split(" ").last())
 let phase=state("ole-miss-folio","i")
 let flip()=pagebreak(weak:true)
 let folio(style)=context align(center,box(counter(page).display(style)))
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let span(c,step:13.8pt)=block(width:100%,above:0pt,below:0pt,{
   set par(first-line-indent:0pt,leading:step - 12pt,spacing:step - 12pt,justify:false)
   align(center,c)
 })
 let lines(a)=a.filter(x=>x not in ("",[],none)).join(linebreak())

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the ProQuest submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true,target:none)=labeled(heading(c,level:1,numbering:none,outlined:listed,bookmarked:true),target:target)
 let open(c,listed:true,target:none)={v(72pt,weak:false);head(c,listed:listed,target:target)}
 let divider(c)={v(1fr);head(c);v(1fr)}
 context {
   let tt=span(upper(title),step:27.6pt)
   let mm=span(lines(([A #noun],[presented in partial fulfillment of requirements],[for the degree of #degree],if program!="" {[in the #program]}else{[]},[The University of Mississippi])))
   let aa=span(lines(([by],upper(author),date)),step:27.6pt)
   let ink=measure(tt,width:468pt).height+measure(mm,width:468pt).height+measure(aa,width:468pt).height
   let factor=calc.min(1,calc.max(0,(576pt - ink)/264.8pt))
   v(72pt,weak:false);tt
   v(125pt*factor,weak:false);mm
   v(139.8pt*factor,weak:false);aa
 }

 if not blind {
   flip();v(1fr)
   span(lines(([Copyright #author #year],[ALL RIGHTS RESERVED])))
   v(45.2pt,weak:false)
 }
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 counter(page).update(2)
 open([ABSTRACT]);s("abstract")
 keyword-notice()
 if not blind and m("dedication")!=""{
   flip()
   v(1fr)
   head([DEDICATION])
   span(m("dedication"),step:27.6pt)
   v(1fr)
 }
 if m("abbreviations")!=""{flip();open([LIST OF ABBREVIATIONS AND SYMBOLS]);m("abbreviations")}
 if not blind and has("acknowledgements"){flip();open([ACKNOWLEDGMENTS]);s("acknowledgements")}
 let row(t,loc,indent:0pt,seq:[])=context {
   let p=numbering(phase.at(loc),counter(page).at(loc).first())
   block(width:100%,above:0pt,below:15.6pt,breakable:false,{
     set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
     grid(columns:(if seq==[]{0pt}else{18pt},1fr,28pt),column-gutter:3pt,align:(left+top,left+top,right+bottom),
       seq,
       block(inset:(left:indent),above:0pt,below:0pt,link(loc,[#t#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.4pt,[.]))) ])),
       link(loc,p))
   })
 }
 flip();open([TABLE OF CONTENTS],listed:false)
 context {for e in query(heading.where(level:1,outlined:true)){row(e.body,e.location())}}
 context {
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let el=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if el.len()>=5 {
       flip();open(h)
       for e in el{
         let seq=if e.numbering==none {[]}else{[#numbering(e.numbering,..e.counter.at(e.location())).]}
         row(e.caption.body,e.location(),seq:seq)
       }
     }
   }
 }
 let landscape=state("ole-miss-landscape",false)
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 phase.update("1")
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,single(context {
     if c.numbering==none {c.body}else{[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())). #c.body]}
   })))
 }else{c}
 show figure.where(kind:table):f=>context {
   let wide=landscape.get()
   let tall=measure(f.body,width:if wide{648pt}else{468pt}).height+34pt
   let spans=tall>(if wide{468pt}else{648pt})
   set block(above:27.6pt,below:27.6pt,breakable:true)
   f
 }
 show figure.where(kind:image):f=>context {
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:e=>single(text(size:10pt,e))
 set footnote.entry(gap:12pt)
 show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
  let parts(content,keep-prefix:false)={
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
        if h!=none or (not keep-prefix and a.any(q=>q.func()!=parbreak and q not in ([],[ ]))){groups.push((h,a,anchor));a=()}
        h=e
        anchor=carry
      }else{a.push(e)}
    }
    if h!=none or a.len()>0{groups.push((h,a,anchor))}
    groups
  }
 for (i,(h,c,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   a
   if h!=none{
     v(72pt,weak:false)
     span([CHAPTER #numbering("I",i+1)],step:27.6pt)
     v(15.6pt,weak:false)
     head(upper(h.body),target:h.at("label",default:none))
   }
   c.join()
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();divider([REFERENCES])
   flip();v(72pt,weak:false)
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let all=parts(s("appendix"),keep-prefix:true)
   flip();divider(if all.len()>1 {[LIST OF APPENDICES]}else{[APPENDIX]})
   flip()
   let wide=m("appendix-orientation",d:"portrait")=="landscape"
   set page(flipped:wide)
   landscape.update(wide)
   for (i,(h,c,a)) in all.enumerate(){
     if i>0{flip()}
     a
     let tag=[APPENDIX #numbering("A",i+1)]
     open(if h==none{tag}else{[#tag: #upper(h.body)]},listed:false,target:if h==none{none}else{h.at("label",default:none)})
     c.join()
   }
 }
 if not blind{
   flip();open([VITA])
   if m("vita")!=""{m("vita")}else if author!="" {author}
 }
}
