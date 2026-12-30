#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve the original manuscript heading label on the real semantic heading.
  let labeled(h, target:none) = if target==none {h} else {[#h#target]}

 show:oni-academic-defaults
 let m(k,d:"")={let a=meta.at(k,default:d);if a==none{d}else{a}}
 let s(k)={let a=slots.at(k,default:[]);if a==none{[]}else{a}}
 let blind=m("is_blind",d:false)
 let authors=if blind{()}else{m("authors",d:()).map(a=>a.name)}
 let author=if authors.len()>0{authors.join(", ")}else{""}
 let form=if m("kind",d:"dissertation")=="thesis"{"Thesis"}else{"Dissertation"}
 let chapter-mode=m("contents_style",d:"chapter")=="chapter"
 let title=m("title")
 let degree=m("degree")
 let defense=m("defense_date")
 let graduation=m("graduation_date")
 let copyright=m("copyright_year")
 let gap=15.6pt
 let flip()=pagebreak(weak:true)
 let one(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let two(c)={set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false);c}
 let row(c,dbl:false)=block(width:100%,above:0pt,below:0pt,align(center,if dbl{two(c)}else{one(c)}))
 let phead(c,listed:true,target:none)=align(center,labeled(heading(level:1,numbering:none,outlined:listed,c),target:target))
 let part(t,c,listed:true)={phead(t,listed:listed);c;flip()}
 let folio(n)=context align(center,move(dy:0pt,box(counter(page).display(n))))
 let lines(x)=x.split("\n").map(str.trim).filter(z=>z!="")
 let chair=m("chair")
 let cochair=m("cochair")
 let roster=if blind{()}else{
  ((if chair!=""{(chair+", Chair",)}else{()})+
  (if cochair!=""{(cochair+", Co-Chair",)}else{()})+
  lines(m("committee")).filter(x=>x not in (chair,cochair)).dedup())
 }
 set document(title:title,author:authors)
 set page(paper:"us-letter",margin:(x:1.25in,y:1in),header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",fill:black,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 show link:set text(fill:black)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt)
 show heading:set block(above:gap,below:gap,sticky:true)
 context{
  let title-box=row(title,dbl:true)
  let roster-box=row([Approved#if defense!=""{[ #defense]} by the\ Graduate Supervisory Committee:#if roster.len()>0 {linebreak();roster.join(linebreak())}])
  let title-extra=calc.max(0pt,measure(title-box).height - 39.6pt)
  let roster-extra=calc.max(0pt,measure(roster-box).height - 67.2pt)
  title-box;v(gap);row([by])
  if author!=""{v(gap);row(author)}
  v(calc.max(34pt,70.8pt - title-extra*.25))
  row([A #form Presented in Partial Fulfillment\ of the Requirements for the Degree\ #degree])
  if not blind and roster.len()>0 {
   v(calc.max(50pt,139.8pt - title-extra - roster-extra));roster-box
  }
  v(1fr);row([ARIZONA STATE UNIVERSITY])
  if graduation!=""{v(gap);row(graduation)}
  v(10pt)
 }
 flip()
 if not blind and author!="" and copyright!=""{v(1.4fr);row([©#copyright #author\ All Rights Reserved]);v(1fr);flip()}
 set page(margin:(left:1.25in,right:1.25in,top:1in,bottom:84pt),numbering:"i",footer:folio("i"),footer-descent:0pt)
 counter(page).update(1)
 part([ABSTRACT],s("abstract"),listed:false)
 if not blind and s("dedication")!=[]{v(1fr);row(emph(s("dedication")),dbl:true);v(1fr);flip()}
 if not blind and s("acknowledgements")!=[]{part([ACKNOWLEDGMENTS],s("acknowledgements"),listed:false)}
 let group-label=<asu-index-group>
 let app-label=<asu-appendix-group>
 let toc-start=<asu-toc-start>
 let entry(label,r,ind:0pt)=block(width:100%,above:0pt,below:0pt,breakable:false,two(pad(left:ind,[#label #box(width:1fr,repeat[.]) #r])))
 let columns-label(l)=block(width:100%,above:0pt,below:0pt,two([#l#box(width:1fr)Page]))
 let listing(kind:none,header-l:[])=context{
  let body-start=locate(<asu-body-start>).page()
  let entries=()
  if kind==none{
   let first-chapter=true
   let first-appendix=true
   let app-items=query(app-label)
   let apps=app-items.map(x=>x.location().page())
   let chapters=query(group-label).map(x=>x.location().page())
   for el in query(heading.where(outlined:true)) {
    let loc=el.location()
    let ph=loc.page()
    let appendix=el.level==1 and apps.contains(ph)
    let inside-app=apps.any(x=>x<=ph) and el.level>1
    let is-chapter=el.level==1 and chapters.contains(ph)
    if (chapter-mode and is-chapter and first-chapter) {
     entries.push(block(width:100%,breakable:false,two([CHAPTER])))
     first-chapter=false
    }
    if appendix and first-appendix {
     entries.push(block(width:100%,breakable:false,two([APPENDIX])))
     first-appendix=false
    }
    if not inside-app and el.level<=3 {
     let fmt=if ph < body-start{"i"}else{"1"}
     let num=counter(page).at(loc).first()
     let text=if appendix{app-items.find(x=>x.location().page()==ph).value}else{el.body}
     entries.push(entry(link(loc,text),numbering(fmt,num),ind:if el.level>1{18pt*(el.level - 1)}else{0pt}))
    }
   }
  }else{
   for el in query(figure.where(kind:kind)).filter(f=>f.outlined and f.caption!=none){
    let loc=el.location()
    let n=numbering(el.numbering,..el.caption.counter.at(loc))
    entries.push(entry(link(loc,[#n. #el.caption.body]),str(counter(page).at(loc).first())))
   }
  }
  if entries.len()>0{
    grid(columns:(1fr,),row-gutter:gap,grid.header(columns-label(context if kind==none and chapter-mode and here().page()>locate(toc-start).page(){[CHAPTER]}else{header-l}),repeat:true),..entries)
  }
 }
 part([TABLE OF CONTENTS],{[#metadata(none)#toc-start];listing()},listed:false)
 let list(kind,t,short)=context {
  if query(figure.where(kind:kind)).any(f=>f.outlined and f.caption!=none){
   part(t,listing(kind:kind,header-l:short))
  }
 }
 list(table,[LIST OF TABLES],[Table]);list(image,[LIST OF FIGURES],[Figure])
 if s("symbols")!=[]{part([LIST OF SYMBOLS],s("symbols"))}
 if s("preface")!=[]{part([PREFACE],s("preface"))}
 set page(margin:(left:1.25in,right:1.25in,top:1in,bottom:84pt),numbering:"1",footer:folio("1"),footer-descent:0pt)
 counter(page).update(1)
 [#metadata(none) <asu-body-start>]
 set table(align:left+top,stroke:(_,y)=>(top:if y==0{.9pt},bottom:if y==0{.5pt}))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(above:gap,below:gap,breakable:true)
 show figure.where(kind:image):it=>if it.placement==none{block(above:gap,below:gap,it)}else{it}
 show figure.caption:c=>block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,one(c)))
 show footnote.entry:set par(leading:1.8pt,spacing:gap,first-line-indent:0pt)
 show quote.where(block:true):q=>one(q)
 set math.equation(numbering:"(1)")
 let seq(c)=if c.has("children"){c.children.map(seq).flatten()}else{(c,)}
 let top(x)=x.func()==heading and (x.fields().at("level",default:auto)==1 or (x.fields().at("level",default:auto)==auto and x.fields().at("depth",default:1)==1))
 let c=0
 for x in seq(s("body")){
  if top(x){
   c+=1;flip();[#metadata(none)#group-label]
   phead(if chapter-mode{[#c. #upper(x.body)]}else{upper(x.body)},target:x.at("label",default:none))
  }else{x}
 }
 if s("endnotes")!=[]{flip();phead([NOTES]);one(s("endnotes"))}
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
  flip();phead([REFERENCES]);render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if s("appendix")!=[]{
  let a=seq(s("appendix"));let n=0
  if not a.any(top){
   flip();[#metadata([A. SUPPLEMENTAL MATERIAL])#app-label];phead([APPENDIX A #linebreak()SUPPLEMENTAL MATERIAL]);flip();s("appendix")
  }else{
   let first=a.position(top)
   let prefix=a.slice(0,first)
   let anchor=if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}else{[]}
   for x in a.slice(first) {
    if top(x){
     n+=1;flip();if n==1{anchor};[#metadata([#numbering("A",n). #upper(x.body)])#app-label];phead([APPENDIX #numbering("A",n) #linebreak()#upper(x.body)],target:x.at("label",default:none))
     v(0pt);flip();if n==1{prefix.join()}
    }else{x}
   }
  }
 }
 if not blind and s("biography")!=[]{flip();phead([BIOGRAPHICAL SKETCH]);one(s("biography"))}
}
