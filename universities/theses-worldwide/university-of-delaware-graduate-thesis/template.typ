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
 let noun=if phd {"dissertation"}else{"thesis"}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let program=m("program")
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let period=m("graduation-term")
 let year=m("copyright-year",d:period.split(" ").last(default:""))
 let dean=if blind {""}else{m("graduate-dean")}
 let committee=if blind {()}else{m("committee").split("; ").filter(x=>x!="")}
 let margins=(left:1.5in,right:1in,top:1in,bottom:1.5in)
 let chapter-id=state("udel-chapter-id",0)
 let appendix-id=state("udel-appendix-id",0)
 let root-style=state("udel-phase","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the UDSpace submission metadata when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:margins,numbering:none,header:none,footer:none)
 set text(font:latin-serif,hyphenate:false,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(left)
 show heading.where(level:3):set align(left)
 show heading.where(level:4):set align(left)
 show heading.where(level:5):set align(left)
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(c)))
 let head(c,listed:true,target:none)=labeled(heading(c,level:1,numbering:none,outlined:listed,bookmarked:true),target:target)
 let decimal=m("heading-style",d:"decimal")=="decimal"
 let major(c,listed:true)={v(72pt,weak:false);head(c,listed:listed)}
 let folio(style)=context align(center,move(dx:-18pt,box(counter(page).display(style))))
 let cover-center(c)=align(left,block(width:396pt,above:0pt,below:0pt,align(center,single(c))))
 let approval=if not blind and (dean!="" or committee.len()>0){grid(columns:(1fr,1fr),gutter:17pt,align:left+top,
     single([Electronic Version Approved:#linebreak()#dean#linebreak() Dean of the Graduate College#linebreak() The University of Delaware#linebreak()#m("dean-date")]),
     single([Committee:#for name in committee {[#linebreak()#name]}]))}else{[]}
 let award=cover-center([A #noun submitted to the Faculty of the University of Delaware in partial fulfillment of the requirements for the degree of #degree#if program!="" {[ in #program]}. #period])
 let rights=if not blind and author not in (none, ""){cover-center([Copyright #year #author#linebreak() All Rights Reserved])}else{[]}
 let centered-title=align(left,block(above:0pt,below:0pt,width:396pt,align(center,{set par(first-line-indent:0pt);upper(title)})))
 let cover={
   centered-title
   v(63.6pt,weak:false);cover-center([by]);v(12pt,weak:false);cover-center(author)
   v(83.6pt,weak:false);award;v(96pt,weak:false);approval;v(56pt,weak:false);rights
 }
 v(72pt,weak:false)
 context {
   let fixed=measure(cover,width:6in).height
   if fixed<=540pt {cover}
   else{
     centered-title
     v(22pt);cover-center([by]);v(12pt);cover-center(author);v(28pt);award;v(36pt);approval;v(22pt);rights
   }
 }
 set page(numbering:"i",footer:folio("i"),footer-descent:38pt)
 if not blind and has("epigraph"){v(72pt,weak:false);s("epigraph");flip()}
 if not blind and has("preface"){major([PREFACE],listed:false);s("preface");if has("acknowledgements"){s("acknowledgements")};flip()}
 else if not blind and has("acknowledgements"){major([ACKNOWLEDGMENTS],listed:false);s("acknowledgements");flip()}
 if not blind and has("dedication"){major([DEDICATION],listed:false);s("dedication");flip()}
 let safe-numbering(style,values)=if values.len()>0{numbering(style,..values)}else{[]}
 let f-count(e)=safe-numbering(e.numbering,e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first(default:1)
   let k=root-style.at(location)
   block(width:100%,above:0pt,below:13.8pt,{
     set par(justify:false,leading:1.8pt,first-line-indent:0pt,spacing:1.8pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 major([TABLE OF CONTENTS],listed:false)
 context {
   let on=false
   let app=false
   for e in query(heading.where(outlined:true)){
     let loc=e.location()
     let n=chapter-id.at(loc)
     let a=appendix-id.at(loc)
     if not app and a>0 {block(width:100%,above:8pt,below:13.8pt,single([APPENDIX]));app=true}
     if not on and n>0 {block(width:100%,above:8pt,below:13.8pt,single([CHAPTER]));on=true}
     let capt=if a>0 and e.level==1 {[#numbering("A",a) #e.body]}else if n>0 and e.level==1 {[#str(n) #e.body]}else if e.numbering!=none {[#safe-numbering(e.numbering,counter(heading).at(loc)) #e.body]}else{e.body}
     row(capt,loc,indent:if e.level>1 {36pt+(e.level - 2)*9pt}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();major(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e): ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 if has("abbreviations"){flip();major([LIST OF ABBREVIATIONS]);s("abbreviations")}
 flip();major([ABSTRACT]);s("abstract")
 keyword-notice()
 set page(numbering:"1",footer:folio("1"),footer-descent:38pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top,inset:5pt,stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none})
 show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context{
   let tw=432pt
   let t=if f.body.func()==table {f.body}else{f.body.fields().at("children",default:(f.body,)).first(default:f.body)}
   let hdr=t.fields().at("children",default:()).find(x=>x.func()==table.header)
   let capped=f.caption!=none and f.numbering!=none
   set block(breakable:true)
   set figure(gap:1.8pt)
   if not capped or hdr==none or hdr.func()!=table.header{f}
   else{
     let equal=t.columns.all(x=>x==auto)
     let full=if equal {tw} else {measure(t,width:tw).width}
     set table(stroke:(_,y)=>if y==0 {(bottom:.5pt)}else{none})
     show table.cell: cell=>context{
       let continuation=cell.y==0 and here().page()>f.location().page()
       let off=if continuation {28pt}else{0pt}
       align(left,block(width:if equal {full*cell.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
         if cell.y==0 and cell.x==0 {
           if continuation {
             let n=safe-numbering(f.numbering,f.caption.counter.at(f.location()))
             place(top+left,pdf.artifact(block(width:tw,above:0pt,below:0pt,align(left,single([#f.supplement #n continued.])))))
           }
           place(top+left,dy:off - 5pt,line(length:full,stroke:.5pt))
         }
         if continuation {v(off,weak:false)}
         single(cell)
       }))
     }
     f
   }
 }
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[: ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,inset:(bottom:if c.kind==table{4pt}else{0pt}),sticky:c.kind==table,above:if c.kind==image {15.6pt}else{0pt},below:if c.kind==table {15.6pt}else{0pt},align(left,single(c)))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{set block(above:27.6pt, below:27.6pt);f}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt,first-line-indent:0pt)
 show quote.where(block:true): q=>block(inset:(x:36pt),above:15.6pt,below:15.6pt,q)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let reset()={counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)}
 let ch=0
 for x in seq(s("body")){
   if top(x){
     ch+=1;flip();chapter-id.update(ch);reset()
     v(72pt,weak:false);ctl([Chapter #ch]);v(15.6pt,weak:false)
     {show heading:set block(above:0pt,below:15.6pt,sticky:true);head(upper(x.body),target:x.at("label",default:none))}
     if decimal {counter(heading).update((ch,))}
   }else{
     let n=calc.max(1,ch)
     set figure(numbering:k=>numbering("1.1",n,k))
     set math.equation(numbering:k=>[(#numbering("1.1",n,k))],supplement:[Equation])
     if decimal {set heading(numbering:"1.1");x}else{x}
   }
 }
 chapter-id.update(0)
 if has("notes"){flip();major([NOTES]);single(s("notes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   major(if m("references-title",d:"references")=="bibliography" {[BIBLIOGRAPHY]}else{[REFERENCES]})
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let items=seq(s("appendix"))
   let count=items.filter(top).len()
   let k=items.position(top)
   let prefix=if k==none{()}else{items.slice(0,k)}
   if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
   let n=0
   if count==0 {flip();n=1;appendix-id.update(n);reset();major([APPENDIX])}
   for x in items.slice(if k==none{0}else{k}){
     if top(x){
       n+=1;flip();appendix-id.update(n);reset()
       v(72pt,weak:false);ctl(if count>1{[Appendix #numbering("A",n)]}else{[Appendix]});v(15.6pt,weak:false)
       {show heading:set block(above:0pt,below:15.6pt,sticky:true);head(upper(x.body),target:x.at("label",default:none))}
       if n==1{
         let a=n
         set figure(numbering:k=>numbering("A.1",a,k))
         set math.equation(numbering:k=>[(#numbering("A.1",a,k))],supplement:[Equation])
         prefix.join()
       }
     }else{
       let a=calc.max(n,1)
       set figure(numbering:k=>numbering("A.1",a,k))
       set math.equation(numbering:k=>[(#numbering("A.1",a,k))],supplement:[Equation])
       x
     }
   }
 }
}
