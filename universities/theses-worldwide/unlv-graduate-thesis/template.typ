#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let kind=m("work-type",d:"dissertation")
 let noun=if kind=="thesis" {"thesis"}else if kind=="project" {"doctoral project"}else{"dissertation"}
 let degree=m("degree",d:if kind=="thesis" {"Master of Arts"}else{"Doctor of Philosophy"})
 let title=m("title")
 let dept=m("department")
 let college=m("college")
 let date=m("degree-date")
 let year=m("copyright-year",d:date.split(" ").last(default:""))
 let public-email=m("vita-email")
 let names=if blind {()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let credentials=if blind {()}else{m("credentials").split(regex("[;\\n]+\\s*")).map(x=>x.split(regex("\\s*\\|\\s*")).filter(y=>y!="")).filter(x=>x.len()>0)}
 let root-style=state("unlv-folio-style","i")
 let flip()=pagebreak(weak:true)

 let keyword-notice() = if m("keywords_list",d:()).len()>0 {
   block(width:100%,above:6pt,below:0pt,inset:5pt,stroke:.5pt,{
     set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
     text(size:10pt, [#if meta.lang_code == "zh" { [关键词已保存在 PDF 文档属性中，不在论文正文排印。若提交系统要求，请在相应栏目填写。] } else { [Keywords are saved in PDF document properties, not printed in the thesis. Enter them in ProQuest and OAsis when requested.] }])
   })
 }
 set document(title:title,author:names,keywords:m("keywords_list",d:()))
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:36pt,all:true))
 set heading(numbering:none,offset:1,bookmarked:true)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
 show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
 show heading.where(level:2):set align(center)
 show heading.where(level:4):set text(style:"italic")
 let single(c)={set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt,justify:false);c}
 let span(c)=block(width:100%,above:0pt,below:0pt,align(center,single(if c=="" {box(height:12pt)}else{c})))
 let head(c,listed:true)=heading(c,level:2,numbering:none,outlined:listed,bookmarked:true)
 let pre(c,listed:true)=head(c,listed:listed)
 let lines(items)=items.map(x=>[ #x ]).join(linebreak())
 let cover=block(width:100%,above:0pt,below:0pt,context{
   show heading:set text(weight:"regular")
   show heading:set block(above:0pt,below:0pt)
   show heading:set align(center)
   let words=upper(title).split(regex("\\s+")).filter(x=>x!="")
   let width(st)=measure(box(text(weight:"regular",st))).width
   let pack(limit)={
     let prior=limit
     let res=()
     let curr=""
     for word in words{
       let probe=if curr=="" {word}else{curr+" "+word}
       if curr!="" and width(probe)>prior{
         res.push(curr)
         prior=calc.min(limit,width(curr)-1pt)
         curr=word
       }else{curr=probe}
     }
     if curr!=""{res.push(curr)}
     res
   }
   let options=(468pt,460pt,445pt,432pt,418pt,404pt).map(pack)
   let good=options.filter(r=>r.enumerate().all(((i,v))=> if i==0 {width(v)<=468pt}else{width(v) < width(r.at(i - 1))}))
   let arranged=if good.len()==0 {upper(title)}else{lines(good.sorted(key:a=>a.len()).first())}
   heading(arranged,level:1,outlined:false,bookmarked:true)
 })
 let cover-components=((cover,),([By],),..if names.len()>0 {names.map(n=>(n,))}else{(("",),)},..credentials,
  ([A #noun submitted in partial fulfillment],[of the requirements for the]),(degree,),((dept,college,[The Graduate College]).filter(x=>x!="")),
  ([University of Nevada, Las Vegas],date))
 context{
   let nodes=cover-components.map(a=>if a.first()==cover{cover}else{span(lines(a))})
   let ink=nodes.map(n=>measure(n,width:468pt).height).sum()
   let gap=calc.max(12pt,calc.min(16pt,(642pt - ink)/calc.max(1,nodes.len() - 1)))
   for (i,node) in nodes.enumerate(){if i>0{v(gap,weak:false)};node}
 }
 if not blind and m("copyright-page",d:false){
   flip();v(1fr)
   block(width:100%,above:0pt,below:0pt,align(center,{set par(first-line-indent:0pt);[Copyright by #names.join(", "), #year#linebreak()All Rights Reserved]}))
   v(1fr)
 }
 let folio(style)=context align(center,box(counter(page).display(style)))
 set page(numbering:"i",footer:folio("i"),footer-descent:21pt)
 counter(page).update(3)
 head([Abstract])
 s("abstract")
 keyword-notice()
 if not blind {
  for (k,h) in (("acknowledgements",[Acknowledgments]),("dedication",[Dedication])){
    if has(k){flip();head(h);s(k)}
  }
 }
 if has("foreword"){flip();head([Preface]);s("foreword")}
 let f-count(e)=numbering(e.numbering,..e.counter.at(e.location()))
 let row(t,location,indent:0pt)=context{
   let p=counter(page).at(location).first()
   let k=root-style.at(location)
   block(width:100%,above:0pt,below:15.6pt,{
     set par(justify:false,leading:1.8pt,first-line-indent:0pt,spacing:1.8pt)
     grid(columns:(1fr,29pt),gutter:6pt,align:(left+top,right+top),
       block(inset:(left:indent),above:0pt,below:0pt,link(location,[#t#h(.35em)#box(width:1fr,pdf.artifact(repeat(gap:1.6pt,[.]))) ])),
       link(location,numbering(k,p)))
   })
 }
 flip()
 pre([Table of Contents],listed:false)
 context {
   for e in query(heading.where(outlined:true)).filter(e=>e.level>=2 and e.level<=4){
     let loc=e.location()
     row(e.body,loc,indent:if e.level>2 {36pt+(e.level - 3)*9pt}else{0pt})
   }
 }
 context {
   for (k,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let kind=figure.where(kind:k)
     let elems=query(kind).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>=5 or (elems.len()>0 and m(if k==table {"table-list"}else{"figure-list"},d:false)){
       flip()
       pre(h)
       for e in elems {
         let n=if e.numbering==none {[]}else{[#e.supplement #f-count(e): ]}
         row([#n#e.caption.body],e.location())
       }
     }
   }
 }
 for (k,t) in (("abbreviations",[List of Abbreviations]),("symbols",[List of Symbols])){
   if has(k){flip();pre(t);s(k)}
 }
 set page(numbering:"1",footer:folio("1"),footer-descent:21pt)
 counter(page).update(1)
 root-style.update("1")
 set table(align:left+top,stroke:.5pt)
 show table.cell:set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):f=>context{
   let w=468pt
   let ht=measure(f.body,width:w).height
   let cap=if f.caption==none {0pt}else{measure(single(f.caption.body),width:w).height+26pt}
   set block(breakable:ht+cap>648pt,above:48pt,below:48pt)
   f
 }
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,align(left,single(context {
     if c.numbering==none {c.body}
     else {[#c.supplement #numbering(c.numbering,..c.counter.at(c.location())): #c.body]}
   })))
 }else{c}
 show figure.where(kind:image):f=>context{
   if f.placement==none{set block(above:48pt, below:48pt);f}
   else{set place(clearance:calc.max(48pt,place.clearance.to-absolute()));f}
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let top(e)=e.func()==heading and depth(e)==1
 let parts(content)={
   let nodes=if content.has("children"){content.children}else{(content,)}
   let groups=()
   let h=none
   let lead=()
   let payload=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let positional=(context []).func()
   for e in nodes {
     if top(e){
       let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
       let marker=if k!=none and k.last().func()==positional {payload.slice(k.first())}else{()}
       if marker.len()>0{payload=payload.slice(0,k.first())}
       if h!=none {groups.push((h,lead,payload));payload=()}
       h=e
       lead=marker
     }else{payload.push(e)}
   }
   if h!=none or payload.len()>0{groups.push((h,lead,payload))}
   groups
 }
 for (i,(entry,anchor,payload)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchor.join()
   if entry!=none {
     let h=entry.body
     let label="Chapter "+str(i+1)
     let actual=h.fields().at("text",default:"")
     keep-label(entry,head(if actual.starts-with(label) {h}else{[#label: #h]}))
   }
   payload.join()
 }
 if has("appendix"){
   let groups=parts(s("appendix"))
   for (i,(entry,anchor,payload)) in groups.enumerate(){
     flip()
     anchor.join()
     if groups.len()==1{
       let titled=entry!=none and not lower(entry.body.fields().at("text",default:"")).starts-with("appendix")
       if titled{
         head([Appendix])
         keep-label(entry,heading(entry.body,level:3,numbering:none,outlined:false))
       }else{keep-label(entry,head([Appendix]))}
     }else{
       let prefix=[Appendix #numbering("A",i+1)]
       keep-label(entry,head(if entry==none {prefix}else{[#prefix: #entry.body]}))
     }
     payload.join()
   }
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])){
   flip()
   {show heading:set block(below:15.6pt,sticky:true);head(m("references-title",d:"References"))}
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if not blind and (names.len()>0 or has("biography")){
   flip();head([Curriculum Vitae])
   single({
     if names.len()>0 {lines(names);parbreak()}
     if public-email!="" {[Email: #link("mailto:"+public-email,public-email)];parbreak()}
     heading([Education],level:3,outlined:false,bookmarked:true)
     lines((degree,[University of Nevada, Las Vegas],date));parbreak()
     for q in credentials{lines(q);parbreak()}
     s("biography")
   })
 }
}
