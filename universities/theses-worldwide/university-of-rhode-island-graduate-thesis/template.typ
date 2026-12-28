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
 let track=m("degree-level",d:"doctoral")
 let phd=track!="masters"
 let joint=track=="joint-uri-ric"
 let noun=if phd {"DISSERTATION"}else{"THESIS"}
 let degree=if joint {"Doctor of Philosophy"}else{m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})}
 let program=if joint {"Education"}else{m("program")}
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let year=m("degree-year")
 let dean=if blind {""}else{m("graduate-dean")}
 let advisor=if blind {""}else{m("major-professor")}
 let committee=if blind {()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let margins=(left:1.7in,right:1in,top:1in,bottom:1in)
 let chapter-id=state("uri-chapter-id",0)
 let root-style=state("uri-phase","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in the electronic submission form when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:if joint{(left:108pt,right:108pt,top:72pt,bottom:72pt)}else{(left:1.5in,right:1in,top:1in,bottom:1in)},numbering:none,header:none,footer:none)
 set text(font:if joint{latin-serif}else{latin-sans},hyphenate:false,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:22.5pt,all:true))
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
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let head(c,listed:true,source:none)=preserve-heading(source,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let major(c,listed:true,source:none)=head(c,listed:listed,source:source)
 let folio(style)=context align(center,move(dx:-25.2pt,box(counter(page).display(style))))
 let cover-line(c)=block(width:100%,above:0pt,below:0pt,align(center,if c=="" {box(height:12pt)}else{c}))
 let lines(arr,gap:15.6pt)={
   for (i,c) in arr.enumerate(){if i>0{v(gap,weak:false)};cover-line(c)}
 }
 let cover=if joint {
   ((54.4pt,cover-line(title)),(126pt,lines(("By",author))),
    (84.6pt,lines(("A DISSERTATION SUBMITTED IN PARTIAL FULFILLMENT OF THE","REQUIREMENTS FOR THE DEGREE OF DOCTOR OF PHILOSOPHY","IN","EDUCATION"))),
    (57pt,lines(("UNIVERSITY OF RHODE ISLAND","AND","RHODE ISLAND COLLEGE"))),(57pt,cover-line(year)))
 }else{
   ((0pt,lines((upper(title),"BY",upper(author)))),
    (124.8pt,lines(([A #noun SUBMITTED IN PARTIAL FULFILLMENT OF THE],"REQUIREMENTS FOR THE DEGREE OF",upper(degree),"IN",upper(program)))),
    (153.6pt,lines(("UNIVERSITY OF RHODE ISLAND",year))))
 }
 let spread(parts,w:432pt)=context{
   let size=parts.map(x=>measure(x.last(),width:w).height).sum()
   let scale=calc.min(1,calc.max(0,(645pt-size)/parts.map(x=>x.first()).sum()))
   for (gap,content) in parts{if gap>0pt{v(gap*scale,weak:false)};content}
 }
 spread(cover,w:if joint {396pt}else{432pt})
 if joint {set page(margin:(left:1.5in,right:1in,top:1in,bottom:1in))} else {flip()}
 let sign-block=block(width:100%,above:0pt,below:0pt,{
   block(width:100%,inset:(left:72pt),above:0pt,below:0pt,single([APPROVED:]))
   v(15.6pt,weak:false)
   block(width:100%,inset:(left:108pt),above:0pt,below:0pt,{
     single([#(if phd {"Dissertation"}else{"Thesis"}) Committee:])
     if advisor!="" or committee.len()>0 {
       v(15.6pt,weak:false)
       grid(columns:(108pt,1fr),gutter:0pt,row-gutter:15.6pt,align:left+top,
          ..(if advisor!="" {(single([Major Professor]),single(advisor))}else{()}),
          ..committee.map(x=>([],single(x))).flatten())
     }
   })
   if dean!="" {v(15.6pt,weak:false);ctl(dean);v(1.8pt,weak:false)}
   ctl([DEAN OF THE GRADUATE SCHOOL])
 })
 spread(((0pt,{cover-line([#upper(degree) #noun]);v(28.8pt,weak:false);lines(("OF",upper(author)))}),
         (153.6pt,sign-block),
         (94.8pt,lines((if joint {"UNIVERSITY OF RHODE ISLAND AND RHODE ISLAND COLLEGE"}else{"UNIVERSITY OF RHODE ISLAND"},year),gap:1.8pt))))
 set page(margin:margins,numbering:none)
 counter(page).update(2)
 major([ABSTRACT]);s("abstract")
 keyword-notice()
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 if not blind {
   for (k,label) in (("acknowledgements",[ACKNOWLEDGMENTS]),("dedication",[DEDICATION]),("preface",[PREFACE])){
     if k=="acknowledgements" or has(k) or m(k)!=""{major(label);if has(k){s(k)}else{m(k)};flip()}
   }
 }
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
 {show heading:set block(below:29.4pt,sticky:true);major([TABLE OF CONTENTS],listed:false)}
 context {
   for e in query(heading.where(outlined:true)){
     let loc=e.location()
     let n=chapter-id.at(loc)
     if n>0 and e.level==1 {row([CHAPTER #str(n)],loc);row(e.body,loc,indent:10.8pt)}
     else {row(e.body,loc,indent:if e.level>1 {10.8pt+(e.level - 2)*18pt}else{0pt})}
   }
 }
 context {
   for (k,h,c) in ((image,[LIST OF FIGURES],[FIGURE]),(table,[LIST OF TABLES],[TABLE])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip()
       {show heading:set block(below:29.4pt,sticky:true);major(h)}
       block(width:100%,above:0pt,below:13.8pt,single(c));block(width:100%,above:0pt,below:13.8pt,single([PAGE]))
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e). ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top,inset:5pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context{
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:417.6pt).height+15pt}
   set block(breakable:measure(f.body,width:417.6pt).height+cap>648pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[. ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,above:if c.kind==image {15.6pt}else{0pt},below:if c.kind==table {15.6pt}else{0pt},align(left,single(c)))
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
 for (i,(h,payload)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   chapter-id.update(i+1)
   if h!=none{
     ctl([CHAPTER #str(i+1)])
     v(29.4pt,weak:false)
     {show heading:set align(left);show heading:set block(above:0pt,below:29.4pt,sticky:true);head(upper(h.body),source:h)}
   }
   payload.join()
 }
 chapter-id.update(0)
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   if all-parts.len()>1 and all-parts.first().at(0)==none{
     let intro=all-parts.first().at(1)
     let (h,body)=all-parts.at(1)
     all-parts=((h,intro+body),)+all-parts.slice(2)
   }
   for (i,(h,body)) in all-parts.enumerate(){
     flip()
     let prefix=if all-parts.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     major(if h==none {prefix}else{[#prefix: #upper(h.body)]},source:h)
     body.join()
   }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip();{show heading:set block(below:43.2pt,sticky:true);major([BIBLIOGRAPHY])}
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
}
