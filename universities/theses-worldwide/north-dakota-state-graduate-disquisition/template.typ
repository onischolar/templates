#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the manuscript's original semantic heading label when replacing its printed title.
  let tagged-h(old, hd) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { hd } else { [#hd#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let track=m("degree-level",d:"doctoral")
 let phd=track=="doctoral"
 let noun=if phd {"Dissertation"}else if track=="paper" {"Paper"}else{"Thesis"}
 let degree=m("degree",d:if phd {"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=names.join(", ")
 let program=m("major")
 let major-kind=if m("major-type",d:"department")=="department" {"Major Department"}else{"Major Program"}
 let opt=m("option")
 let defense=m("defense-date")
 let chairs=if blind {()}else{m("committee-chairs").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let committee=if blind {()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let approve-date=if blind {""}else{m("approval-date")}
 let dept-chair=if blind {""}else{m("department-chair")}
 let chapter-id=state("ndsu-chapter",0)
 let appendix-id=state("ndsu-appendix","")
 let root-style=state("ndsu-style","i")
 let flip()=pagebreak(weak:true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,hyphenate:false,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(center)
 show heading.where(level:3):set align(left)
 show heading.where(level:3):set text(style:"italic")
 show heading.where(level:4):set align(left)
 show heading.where(level:4):set text(weight:"regular",style:"italic")
 show heading.where(level:5):set align(left)
 let single(c)={set par(justify:false,leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c}
 let ctl(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let head(c,listed:true,old:none)=tagged-h(old,heading(c,level:1,numbering:none,outlined:listed,bookmarked:true))
 let decimal=m("heading-style",d:"decimal")=="decimal"
 let major(c,listed:true,old:none)=head(c,listed:listed,old:old)
 let folio(style)=context align(center,box(counter(page).display(style)))
 let center-lines(lines)=ctl(lines.join(linebreak()))
 let spread(parts)=context{
   let h=parts.map(it=>measure(it.last(),width:468pt).height).sum()
   let air=parts.map(it=>it.first()).sum()
   let scale=calc.min(1,calc.max(0,(645pt-h)/air))
   for (gap,vv) in parts {if gap>0pt {v(gap*scale,weak:false)};vv}
 }
 let cover-heading={
   show heading:set text(weight:"regular")
   show heading:set par(leading:15.6pt)
   show heading:set block(above:0pt,below:0pt)
   head(upper(title),listed:false)
 }
 spread(((0pt,cover-heading),
   (48pt,center-lines(([A #noun],[Submitted to the Graduate Faculty],[of the],[North Dakota State University],[of Agriculture and Applied Science]))),
   (48pt,{ctl([By]);v(15.6pt,weak:false);ctl(author)}),
   (48pt,center-lines(([In Partial Fulfillment of the Requirements],[for the Degree of],upper(degree)))),
   (48pt,center-lines(([#major-kind:],program,..if opt!="" {([Option: #opt],)}else{()}))),
   (48pt,ctl(defense)),(48pt,ctl([Fargo, North Dakota]))))
 flip()
 let rule(c)=block(width:100%,above:0pt,below:0pt,{place(bottom+left,dy:2.8pt,line(length:100%,stroke:.5pt));c})
 let who=block(width:100%,inset:(x:44.8pt),above:0pt,below:0pt,{
   block(inset:(left:5.8pt),above:0pt,below:0pt,single(text(size:10pt,[SUPERVISORY COMMITTEE:])))
   v(24pt,weak:false)
   for name in chairs {
     rule(block(width:100%,above:0pt,below:0pt,inset:(left:5.8pt),single(name)))
     v(1.8pt,weak:false)
     single(text(size:8pt,if chairs.len()>1 {[Co-Chair]}else{[Chair]}))
     v(12pt,weak:false)
   }
   for (i,name) in committee.enumerate() {
     if i>0 {v(10.1pt,weak:false)}
     single(name)
   }
 })
 let when=block(width:100%,inset:(x:44.8pt),above:0pt,below:0pt,{
   single(text(size:10pt,[Approved:]))
   v(14pt,weak:false)
   grid(columns:(110.4pt,1fr),align:center+top,gutter:21.8pt,
      {rule(ctl(approve-date));v(1.8pt,weak:false);ctl(text(size:7pt,[Date]))},
      {rule(ctl(dept-chair));v(1.8pt,weak:false);ctl(text(size:7pt,[Department Chair]))})
 })
 let cert=block(width:100%,inset:(x:50pt),above:0pt,below:0pt,align(center,text(size:10pt,[
   The Supervisory Committee certifies that this disquisition complies with North Dakota State University’s regulations and meets the accepted standards for the degree of
 ])))
 spread(((0pt,rule(center-lines((text(size:18pt,[North Dakota State University]),text(size:14pt,[Graduate School]))))),
   (12pt,ctl(text(size:10pt,[Title]))),(15pt,block(width:100%,above:0pt,below:0pt,inset:(x:44.8pt),rule(ctl(title)))),
   (22pt,ctl(text(size:10pt,[By]))),(15pt,block(width:100%,above:0pt,below:0pt,inset:(x:44.8pt),rule(ctl(author)))),
   (24pt,cert),(4pt,ctl(text(size:10pt,upper(degree)))),
   (38pt,who),(26pt,when)))
 set page(numbering:"i",footer:folio("i"),footer-descent:4pt)
 counter(page).update(3)
 major([ABSTRACT]);s("abstract")
 keyword-note
 if not blind {
   for (k,label) in (("acknowledgements",[ACKNOWLEDGMENTS]),("dedication",[DEDICATION]),("preface",[PREFACE])){
     if has(k) or m(k)!=""{flip();major(label);if has(k){s(k)}else{m(k)}}
   }
 }
 let plain(c)={
   if c.has("text") {c.text}
   else if c.has("children") {c.children.map(plain).join()}
   else if c.has("body") {plain(c.body)}
   else if c in ([ ],linebreak()) {" "}
   else {""}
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
 major([TABLE OF CONTENTS],listed:false)
 context {
   for e in query(heading.where(outlined:true)).filter(e=>e.level<=3){
     let loc=e.location()
     let capt=if e.numbering!=none {[#numbering(e.numbering,..counter(heading).at(loc)) #e.body]}else{e.body}
     row(capt,loc,indent:if e.level>1 {36pt+(e.level - 2)*9pt}else{0pt})
   }
 }
 let items(k,h,in-appendix:false)=context {
   let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined and (appendix-id.at(e.location())!="")==in-appendix)
   if elems.len()>0{
     flip();major(h)
     grid(columns:(1fr,auto),single(if k==table {[Table]}else{[Figure]}),single([Page]))
     v(13.8pt)
     for e in elems {
       let n=if e.numbering==none {[]}else{[#f-count(e).]}
       grid(columns:(36pt,1fr),gutter:0pt,align:left+top,block(above:0pt,below:0pt,single(link(e.location(),n))),row(e.caption.body,e.location()))
     }
   }
 }
 items(table,[LIST OF TABLES])
 items(image,[LIST OF FIGURES])
 for (k,h) in (("other-items",[LIST OF OTHER ITEMS]),("abbreviations",[LIST OF ABBREVIATIONS]),("symbols",[LIST OF SYMBOLS])){
   if has(k) or m(k)!=""{flip();major(h);if has(k){s(k)}else{m(k)}}
 }
 items(table,[LIST OF APPENDIX TABLES],in-appendix:true)
 items(image,[LIST OF APPENDIX FIGURES],in-appendix:true)
 if has("appendix-other") or m("appendix-other")!=""{flip();major([LIST OF OTHER APPENDIX ITEMS]);if has("appendix-other"){s("appendix-other")}else{m("appendix-other")}}
 set page(numbering:"1",footer:folio("1"),footer-descent:4pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top,inset:5pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context{
   let tw=468pt
   let t=if f.body.func()==table {f.body}else{f.body.fields().at("children",default:(f.body,)).first()}
   let hdr=t.fields().at("children",default:()).find(x=>x.func()==table.header)
   let capped=f.caption!=none and f.numbering!=none
   let h=if capped {measure(single(f.caption.body),width:tw).height+31.2pt}else{0pt}
   set block(breakable:measure(f.body,width:tw).height+h>648pt)
   set figure(gap:1.8pt)
   if not capped or hdr==none or hdr.func()!=table.header or measure(f.body,width:tw).height+h<=648pt{f}
   else{
     let equal=t.columns.all(x=>x==auto)
     let full=if equal {tw} else {measure(t,width:tw).width}
     set table(stroke:(_,y)=>if y==0 {(bottom:.5pt)}else{0.5pt})
     show table.cell: cell=>context{
       let continuation=cell.y==0 and here().page()>f.location().page()
       let first=plain(f.caption.body)
       let sent=if first=="" {f.caption.body}else{first.split(". ").first().trim(".")}
       let prefix=if continuation {numbering(f.numbering,..f.caption.counter.at(f.location()))}else{""}
       let c=if continuation {block(width:tw,above:0pt,below:0pt,align(left,single([#f.supplement #prefix. #sent. (continued).])))}else{[]}
       let off=if continuation {measure(c,width:tw).height+14pt}else{0pt}
       align(left,block(width:if equal {full*cell.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
         if cell.y==0 and cell.x==0 {
           if continuation {place(top+left,pdf.artifact(c))}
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
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let payload=()
   let anchor=none
   for e in nodes {
     if is-top(e){
       let last=payload.enumerate().filter(((j,q))=>q not in ([],[ ]) and q.func()!=parbreak).map(x=>x.first()).last(default:none)
       let carry=if last!=none and payload.at(last).func()==(context []).func(){payload.at(last)}else{none}
       if carry!=none {let removed=payload.remove(last)}
       if h!=none or payload.any(q=>q.func()!=parbreak and q not in ([],[ ])){groups.push((h,payload,anchor))}
       h=e
       payload=()
       anchor=carry
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,payload,anchor))}
   groups
 }
 for (i,(h,payload,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   chapter-id.update(i+1)
   a
   if h!=none{head(if decimal {[#str(i+1). #upper(h.body)]}else{upper(h.body)},old:h)}
   {
     if decimal {counter(heading).update((i+1,));set heading(numbering:"1.1");payload.join()}else{payload.join()}
   }
 }
 chapter-id.update(0)
 if has("notes") or m("notes")!=""{flip();major([NOTES]);single(if has("notes"){s("notes")}else{m("notes")})}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip()
   major(if m("references-title",d:"references")=="bibliography" {[BIBLIOGRAPHY]}else{[REFERENCES]})
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:0pt)
 }
 if has("appendix"){
   let all-parts=parts(s("appendix"))
   if all-parts.len()>1 and all-parts.first().at(0)==none {
     let intro=all-parts.first().at(1)
     let (h,body,anchor)=all-parts.at(1)
     all-parts=((h,intro+body,anchor),)+all-parts.slice(2)
   }
   for (i,(h,body,anchor)) in all-parts.enumerate(){
     flip()
     let a=numbering("A",i+1)
     let prefix=if all-parts.len()==1 {[APPENDIX]}else{[APPENDIX #a]}
     appendix-id.update(a)
     anchor
     major(if h==none {prefix}else{[#prefix. #upper(h.body)]},old:h)
     counter(figure.where(kind:table)).update(0)
     counter(figure.where(kind:image)).update(0)
     counter(math.equation).update(0)
     let af(..n)=a+str(n.pos().last())
     let ae(..n)="("+a+str(n.pos().last())+")"
     show figure.where(kind:table):set figure(numbering:af)
     show figure.where(kind:image):set figure(numbering:af)
     set math.equation(numbering:ae)
     body.join()
   }
 }
}
