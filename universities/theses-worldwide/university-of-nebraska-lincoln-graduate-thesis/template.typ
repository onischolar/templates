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
 let value(k)=if has(k){s(k)}else{m(k)}
 let filled(k)=has(k) or m(k)!=""
 let blind=m("is_blind",d:false)
 let track=m("degree-level",d:"doctoral")
 let phd=track!="masters"
 let noun=if not phd {"A THESIS"}else if track=="doctoral-document" {"A DOCTORAL DOCUMENT"}else{"A DISSERTATION"}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Arts"})
 let program=m("major")
 let spec=m("specialization")
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let date=m("degree-date").replace(regex("^([A-Za-z]+) +([0-9]{4})$"), hit=>hit.captures.at(0)+", "+hit.captures.at(1))
 let year=m("degree-year",d:date.split(regex("[, ]+")).last())
 let advisers=if blind {()}else{m("advisors").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let margins=(left:108pt,right:72pt,top:72pt,bottom:72pt)
 let root-style=state("unl-phase","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis.] }])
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
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set align(left)
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):set align(left)
 show heading.where(level:4):set text(weight:"bold",style:"italic")
 show heading.where(level:5):set align(left)
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let head(c,listed:true,source:none)=preserve-heading(source,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let major(c,listed:true,source:none)=head(c,listed:listed,source:source)
 let pre(c,indent:29.4pt,listed:true)={show heading:set block(below:indent,sticky:true);head(c,listed:listed)}
 let folio(style)=context {
   let p=here().page()
   let n=if style=="1" {p - locate(<unl-body-start>).page()+1}else{p}
   place(top+right,dx:-72pt,dy:72pt,box(numbering(style,n)))
 }
 let cover-line(c)=align(left,block(width:396pt,above:0pt,below:0pt,align(center,if c=="" {box(height:12pt)}else{c})))
 let series(arr,gap:15.6pt)={
   for (i,c) in arr.enumerate(){if i>0{v(gap,weak:false)};cover-line(c)}
 }
 let degrees=([Presented to the Faculty of],[The Graduate College at the University of Nebraska],[In Partial Fulfillment of Requirements],[For the Degree of #degree])
 let superline=if advisers.len()==0 {[]}else{[Under the Supervision of #(if advisers.len()==1 {"Professor"}else{"Professors"}) #advisers.join(" & ")]}
 let cover=(
   (if phd {20pt}else{12.6pt},cover-line(upper(title))),(29.4pt,cover-line([by])),
   (if phd {43.8pt}else{29.4pt},cover-line(author)),
   (if phd {57pt}else{70.8pt},cover-line(noun)),
   (if phd {56.7pt}else{70.8pt},series(degrees)),
   (if phd {41.8pt}else{54.7pt},series(([Major: #program],..if phd and spec!="" {([(#spec)],)}else{()}))),
   (if phd {29.4pt}else{54.7pt},cover-line(superline)),
   (43.2pt,cover-line([Lincoln, Nebraska])),
   (if phd {29.4pt}else{43.2pt},cover-line(date)),
 )
 context{
   let sum=cover.map(x=>measure(x.last(),width:432pt).height).sum()
   let scale=calc.min(1,calc.max(0,(645pt-sum)/cover.map(x=>x.first()).sum()))
   for (gap,c) in cover {if gap>0pt{v(gap*scale,weak:false)};c}
 }
 flip()
 {show heading:set text(weight:"regular");show heading:set par(leading:15.6pt);head(upper(title),listed:false)}
 ctl([#author#if author!="" and m("degree-abbreviation")!="" {[, #m("degree-abbreviation")]}])
 v(15.6pt,weak:false)
 ctl([University of Nebraska#if year!="" {[, #year]}])
 v(15.6pt,weak:false)
 if advisers.len()>0{
   block(width:100%,above:0pt,below:0pt,align(left,single([#(if advisers.len()==1 {"Advisor"}else{"Advisors"}): #advisers.join(" & ")])))
   v(15.6pt,weak:false)
 }
 s("abstract")
 keyword-notice()
 set page(margin:(left:108pt,right:72pt,top:90pt,bottom:72pt),background:folio("i"))
 if not blind and m("copyright-notice",d:false){v(290pt,weak:false);ctl([Copyright #year, #author]);flip()}
 if not blind and filled("dedication"){major([DEDICATION]);value("dedication");flip()}
 if not blind and has("acknowledgements"){major([ACKNOWLEDGMENTS]);s("acknowledgements");flip()}
 if filled("grants"){major([GRANT INFORMATION]);value("grants");flip()}
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=root-style.at(location)
   block(width:100%,above:0pt,below:13.8pt,breakable:false,{
     set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 pre([TABLE OF CONTENTS],indent:29.4pt,listed:false)
 context {
   for e in query(heading.where(outlined:true)){
     let loc=e.location()
     let capt=if e.level<=1 or root-style.at(loc)!="1" {e.body}else{let path=counter(heading).at(loc); [#path.slice(0,calc.min(e.level,path.len())).map(str).join(".") #e.body]}
     row(capt,loc,indent:if e.level>1 {18pt*(e.level - 1)}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip()
       pre(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 if filled("other-media"){flip();major([LIST OF MULTIMEDIA OBJECTS]);value("other-media")}
 set page(background:folio("1"))
 counter(page).update(1)
 [#metadata(none) <unl-body-start>]
 root-style.update("1")
 set table(align:left+top,inset:5pt,stroke:(_,y)=>(top:if y==0 {.9pt},bottom:if y==0 {.5pt}))
 show table: it=>block(breakable:true,stroke:(bottom:.9pt),it)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context{
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:432pt).height+15pt}
   set block(breakable:measure(f.body,width:432pt).height+cap>630pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[. ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,above:if c.kind==image {15.6pt}else{0pt},below:if c.kind==table {15.6pt}else{0pt},align(center,single(c)))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{block(above:27.6pt,below:27.6pt,f)}
   else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt,first-line-indent:0pt)
 show quote.where(block:true): q=>block(inset:(x:36pt),above:15.6pt,below:15.6pt,q)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let is-top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
 let parts(content,keep-prefix:false)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let payload=()
   for e in nodes{
     if is-top(e){
       if h!=none{groups.push((h,payload));payload=()}
       h=e
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,payload))}
   groups
 }
 let numbered(prefix,body)={
   counter(figure.where(kind:table)).update(0)
   counter(figure.where(kind:image)).update(0)
   counter(math.equation).update(0)
   let fig-num(..n)=prefix+"."+str(n.pos().last())
   let eq-num(..n)="("+prefix+"."+str(n.pos().last())+")"
   show figure.where(kind:table):set figure(numbering:fig-num)
   show figure.where(kind:image):set figure(numbering:fig-num)
   set math.equation(numbering:eq-num)
   body
 }
 for (i,(h,payload)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   if h!=none{head([CHAPTER #str(i+1): #upper(h.body)],source:h)}
   {counter(heading).update((i+1,));show heading.where(level:2):set heading(numbering:"1.1");show heading.where(level:3):set heading(numbering:"1.1.1");show heading.where(level:4):set heading(numbering:"1.1.1.1");numbered(str(i+1),payload.join())}
 }
 if filled("notes"){flip();major([ENDNOTES]);single(value("notes"))}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();major([REFERENCES])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,body)) in parts(s("appendix"),keep-prefix:true).enumerate(){
     flip()
     let x=numbering("A",i+1)
     let prefix=[APPENDIX #x]
     major(if h==none {[#prefix: SUPPLEMENTAL MATERIAL]}else{[#prefix: #upper(h.body)]},source:h)
     numbered(x,body.join())
   }
 }
}
