#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
 let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let kind=if phd{"Dissertation"}else{"Thesis"}
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=names.join(", ")
 let program=m("program")
 let advisor=m("advisor")
 let advisor-display=if blind{""}else{advisor}
 let chair=m("committee-chair")
 let exec=m("executive-officer")
 let first=m("first-reader")
 let members=m("committee").split(";").filter(v=>v!="")
 let ay=m("approval-date")
 let year=m("degree-year")
 let cy=m("copyright-year",d:year)
 let gap=15.6pt
 let step=27.6pt
 let W=468pt
 let flip()=pagebreak(weak:true)
 let writing(x)=x.split("\n").filter(v=>v!="").map(v=>par(v)).join()
 let group(a)=a.join(linebreak())
 let txt(x,lead:gap)={set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false);x}
 let cl(x,lead:gap)=block(width:100%,above:0pt,below:0pt,breakable:false,align(center,txt(x,lead:lead)))
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties. Enter them in CUNY Academic Works when depositing the thesis.] }) }
 set page(paper:"us-letter",margin:72pt,numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular",style:"normal")
 show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,outlined:listed)
 let deep(c,listed:true)={
   v(72pt,weak:false)
   head(c,listed:listed)
 }
 let folio()=context{
   let p=here().page()
   let b=query(<cuny-body>).first(default:none)
   let main=b!=none and p>=b.location().page()
   if p>1{align(center,move(dy:-12.5pt,box(numbering(if main{"1"}else{"i"},if main{p - b.location().page()+1}else{p}))))}
 }
 context{
   let title-lines=cl(upper(title))
   let person=cl(upper(author))
   let terms=[A #lower(kind) submitted to the Graduate Faculty in #program in partial
   fulfillment of the requirements for the degree of #degree,
   #linebreak()The City University of New York]
   let requirement=cl(terms,lead:1.8pt)
   let license=cl(year,lead:1.8pt)
   let height=measure(title-lines+person+requirement+license,width:W).height
   let g=calc.min(1,calc.max(0.1,(635pt-height)/495pt))
   v(164.8pt*g,weak:false);title-lines
   if not blind and author not in (none, ""){
     v(43.2pt*g,weak:false);cl([by])
     v(43.2pt*g,weak:false);person
   }
   v(145.8pt*g,weak:false);requirement
   v(29.4pt*g,weak:false);license
 }
 set page(numbering:"i",footer:folio(),footer-descent:16pt)
 v(1fr)
 let notice=if blind{([© #cy],[All Rights Reserved])}else{([© #cy],upper(author),[All Rights Reserved])}
 cl(group(notice))
 v(43.4pt,weak:false)
 let identity()={
   v(13.8pt,weak:false)
   cl(title,lead:1.8pt)
   if not blind and author not in (none, ""){
     v(gap,weak:false);cl(group(([by],author)))
   }
 }
 flip();head([APPROVAL],listed:false);identity()
 let statement=[
   This manuscript has been read and accepted for the Graduate Faculty in#linebreak()
   #program in satisfaction of the #lower(kind) requirement#linebreak()
   for the degree of #degree.
 ]
 v(if phd{43.2pt}else{57pt},weak:false);cl(statement,lead:1.8pt)
 v(if phd{43.2pt}else{57pt},weak:false);cl([Approved: #ay])
 if not blind{
   let chief=if phd and chair!=""{[#chair, Chair of Examining Committee]}else if advisor!=""{[#advisor, Advisor]}else{[]}
   let principal=(chief,if exec!=""{[#exec, Executive Officer]}else{[]}).filter(v=>v!=[])
   if principal.len()>0{v(if phd{43.2pt}else{57pt},weak:false);cl(group(principal))}
   if phd and (advisor!="" or first!="" or members.len()>0){
     let who=(([Supervisory committee:],)+
       (if advisor!=""{[#advisor, Advisor]}else{[]},if first!=""{[#first, First Reader]}else{[]})+members).filter(v=>v!=[])
     v(29.4pt,weak:false);cl(group(who))
   }else if not phd and members.len()>0{
     v(29.4pt,weak:false);cl(group(([Supervisory committee:],)+members))
   }
 }
 v(1fr)
 cl([THE CITY UNIVERSITY OF NEW YORK],lead:1.8pt)
 v(if phd{29.6pt}else{98.6pt},weak:false)
 if has("abstract"){
   flip();head([ABSTRACT],listed:false);identity()
   if advisor-display!=""{
     v(43.2pt,weak:false)
     block(width:100%,above:0pt,below:0pt,txt([Advisor: #advisor-display]))
     v(29.4pt,weak:false)
   }else{v(29.4pt,weak:false)}
   block(width:100%,above:0pt,below:0pt,{set par(first-line-indent:0pt);s("abstract")})
   keyword-note
 }
 for (k,h) in (("preface",[PREFACE]),("foreword",[FOREWORD]),("acknowledgements",[ACKNOWLEDGMENTS])){
   if not blind and (has(k) or m(k)!=""){
     flip();head(h,listed:false);v(13.8pt,weak:false)
     if has(k){s(k)}else{writing(m(k))}
   }
 }
 let flat(c)=if c.has("children"){c.children.map(e=>if e.func()==linebreak{[ ]}else{e}).join()}else{c}
 let row(c,l,depth:0)=context{
   let b=query(<cuny-body>).first().location().page()
   let n=numbering(if l.page() < b{"i"}else{"1"},if l.page() < b{l.page()}else{l.page() - b+1})
   block(width:100%,above:0pt,below:gap,breakable:false,txt(
     grid(columns:(1fr,26pt),column-gutter:2pt,align:(left+top,right+bottom),
       block(above:0pt,below:0pt,inset:(left:24pt*calc.min(4,depth)),
         link(l,[#c #box(width:1fr,pdf.artifact(repeat(gap:1.4pt,[.]))) ])),
       link(l,n)),lead:1.8pt))
 }
 context{
   let entries=query(heading.where(outlined:true))
   if entries.len()>0{
   flip();head([CONTENTS],listed:false)
   v(13.8pt,weak:false)
   for h in entries{
     let c=if h.level==1{query(<cuny-chapter>).find(m=>m.location().page()==h.location().page())}else{none}
     let a=if c==none{flat(h.body)}else{[Chapter #c.value: #flat(h.body)]}
     row(a,h.location(),depth:h.level - 1)
   }
   }
 }
 context{
   for (k,h) in ((table,[TABLES]),(image,[FIGURES]),("image-list",[ILLUSTRATIONS]),("charts",[CHARTS]),("diagrams",[DIAGRAMS])){
     let fs=query(figure.where(kind:k)).filter(x=>x.caption!=none and x.outlined)
     if fs.len()>0{
       flip();head(h);v(13.8pt,weak:false)
       for f in fs{
         let n=if f.numbering==none{[]}else{numbering(f.numbering,..f.counter.at(f.location()))}
         row([#box(width:36pt,n)#flat(f.caption.body)],f.location())
       }
     }
   }
 }
 if has("symbols"){flip();head([LIST OF SYMBOLS]);v(13.8pt,weak:false);s("symbols")}
 if not blind and (has("dedication") or m("dedication")!=""){
   flip();align(horizon,align(right,txt(if has("dedication"){s("dedication")}else{m("dedication")})))
 }
 set page(numbering:"1")
 [#metadata(none)<cuny-body>]
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:9pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:"image-list"):set figure.caption(position:bottom)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:"image-list"):set figure(supplement:[Illustration])
 set figure.caption(separator:[. ])
 show figure.caption:x=>if x.kind in (table,image,"image-list","charts","diagrams"){
   block(width:100%,above:0pt,below:0pt,sticky:x.kind==table,align(left,txt(x,lead:1.8pt)))
 }else{x}
 show figure.where(kind:table):f=>context{
   let t=if f.body.func()==table{f.body}else{f.body.fields().at("children",default:(f.body,)).first()}
   let hd=t.fields().at("children",default:()).first(default:none)
   let h=if f.caption==none{14pt}else{measure(txt(f.caption.body,lead:1.8pt),width:W).height+24pt}
   set block(breakable:measure(f.body,width:W).height+h>625pt,above:step,below:step)
   if f.caption==none or hd==none or hd.func()!=table.header{align(left,f)}
   else{
     let cols=t.columns.len()
     let equal=t.columns.all(x=>x==auto)
     let width=if equal{W}else{measure(t,width:W).width}
     set table(stroke:(_,y)=>(bottom:if y==0{0.5pt}else{none}))
     show table.cell: cell=>context{
       let head=cell.y==0
       let continued=head and here().page()>f.location().page()
       let num=numbering(f.numbering,..f.caption.counter.at(f.location()))
       let caption=block(width:width,above:0pt,below:0pt,txt([Table #num, continued],lead:1.8pt))
       let g=if continued{measure(caption,width:width).height+8pt}else{0pt}
       block(width:if equal{width*cell.colspan/cols}else{auto},above:0pt,below:0pt,{
         if head and cell.x==0{
           if continued{place(top+left,pdf.artifact(caption))}
           place(top+left,dy:g,line(length:width,stroke:0.75pt))
         }
         if continued{v(g,weak:false)}
         txt(cell,lead:1.8pt)
       })
     }
     align(left,f)
   }
 }
 let img(f)=if f.placement==none{
   block(width:100%,above:step,below:step,align(left,f))
 }else{set place(clearance:calc.max(step,place.clearance.to-absolute()));f}
 show figure.where(kind:image):img
 show figure.where(kind:"image-list"):img
 show figure.where(kind:"charts"):set figure(supplement:[Chart])
 show figure.where(kind:"diagrams"):set figure(supplement:[Diagram])
 show figure.where(kind:"charts"):img
 show figure.where(kind:"diagrams"):img
 show footnote.entry: n=>text(size:10pt,txt(n,lead:1.8pt))
 show quote.where(block:true):q=>block(inset:(left:36pt),above:gap,below:gap,txt(q.body,lead:1.8pt))
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c,app:false)={
   let ns=if c.has("children"){c.children}else{(c,)}
   let out=()
   let chunks=()
   let h=none
   let anchors=()
   let valid(v)=not (v.func() in (parbreak,metadata,(context []).func())) and v not in ([],[ ])
   for x in ns{
     if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
       let a=if chunks.len()>0 and chunks.last().func()==(context []).func(){(chunks.pop(),)}else{()}
       let lead=if app and h==none and out.len()==0{chunks}else{()}
       if h!=none or (not app and chunks.any(valid)){out.push((h,anchors,chunks))}
       h=x
       anchors=a
       chunks=lead
     }else{chunks.push(x)}
   }
   if h!=none or chunks.any(valid){out.push((h,anchors,chunks))}
   out
 }
 let quantities(prefix)={
   for k in (image,table,"image-list","charts","diagrams"){counter(figure.where(kind:k)).update(0)}
   counter(math.equation).update(0)
 }
 for (i,(h,anchors,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   anchors.join()
   let prefix=str(i+1)
   counter(footnote).update(0)
   quantities(prefix)
   if h!=none{
     [#metadata(prefix)<cuny-chapter>]
     cl([CHAPTER #prefix])
     keep-label(h,head(h.body))
   }
   set figure(numbering:k=>[#prefix.#str(k)])
   set math.equation(numbering:k=>[(#prefix.#str(k))])
   a.join()
 }
 if not has("abstract") {keyword-note}
 for (i,(h,anchors,a)) in parts(s("appendix"),app:true).enumerate(){
   flip()
   anchors.join()
   let n=numbering("A",i+1)
   counter(footnote).update(0)
   quantities(n)
   keep-label(h,head(if h==none{[APPENDIX #n]}else{[APPENDIX #n: #h.body]}))
   set figure(numbering:k=>[#n.#str(k)])
   set math.equation(numbering:k=>[(#n.#str(k))])
   a.join()
 }
 if has("endnotes"){
   flip();head([NOTES])
   txt(s("endnotes"),lead:1.8pt)
 }
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
   flip();head(m("references-title",d:"Bibliography"))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:gap,hanging-indent:36pt)
 }
 if not blind and (has("author-bio") or m("autobiography")!=""){
   flip();head([AUTOBIOGRAPHICAL STATEMENT])
   if has("author-bio"){s("author-bio")}else{writing(m("autobiography"))}
 }
}
