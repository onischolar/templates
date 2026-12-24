#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let masters=m("kind")=="masters"
 let form=if masters {"Thesis"}else{"Dissertation"}
 let names=if blind {()}else{m("authors",d:()).map(a=>a.name)}
 let author=names.join(", ")
 let title=upper(m("title"))
 let degree=m("degree",d:if masters {"Master of Science"}else{"Doctor of Philosophy"})
 let major=m("major")
 let when=m("completion")
 let bound=m("binding",d:false)
 let trim=if bound {(inside:1.5in,outside:1in,top:1in,bottom:1in)}else{1in}
 let tw=if bound {432pt}else{468pt}
 let leading=15.6pt
 let single(c)={ set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt);c }
 let mid(c)=align(center,c)
 let row(c)=block(width:100%,above:0pt,below:0pt,mid(single(c)))
 let flip()=pagebreak(weak:true)
 let phase=state("tntech-folio","i")
 let app=state("tntech-appendix",0)
 let app-prefix=state("tntech-appendix-prefix",[])
 let folio(kind)=context {
  let dx=if not bound {0pt}else if calc.rem(here().page(),2)==1 {-18pt}else{18pt}
  let last=query(<tntech-prelim-end>).last(default:none)
  if kind!="i" or last==none or here().page()<=last.location().page() {align(center,move(dx:dx,box(counter(page).display(kind))))}
 }
 set document(title:m("title"),author:names)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,fill:black)
 set par(leading:leading,spacing:leading,first-line-indent:(amount:36pt,all:true),justify:false)
 set page(paper:"us-letter",margin:trim,header:none,footer:none)
 set heading(numbering:none)
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none{link(r.target,r.element.body)}else{r}
 show heading.where(level:1):set par(first-line-indent:0pt)
 show heading.where(level:2):set par(first-line-indent:0pt)
 show heading.where(level:3):set par(first-line-indent:0pt)
 show heading.where(level:4):set par(first-line-indent:0pt)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set block(above:leading,below:leading,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(center)
 show heading.where(level:4):set text(style:"italic")
 let head(c,listed:true)=heading(level:1,outlined:listed,c)
 let rule()=row(pdf.artifact(line(length:120pt,stroke:.5pt)))
 let title-lines(lead)=context {
   let words=title.split(" ")
   let width(x)=measure(box(strong(x))).width
   let limit=tw - 38pt
   let walk(rem,last,acc)={
     if rem.len()==0 { (acc,) }else if acc.len()>=5 {()}else{
       let results=()
       for n in range(1,rem.len()+1).rev() {
         let v=rem.slice(0,n).join(" ")
         if width(v)<=last {
           let done=walk(rem.slice(n),width(v),acc+(v,))
           if done.len()>0 {results=done;break}
         }
       }
       results
     }
   }
   let lines=walk(words,limit,()).first(default:(title,))
   block(width:100%,above:0pt,below:0pt,mid({
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    strong(lines.map(x=>[ #x ]).join(linebreak()))
   }))
 }
 let cover-body={
    title-lines(leading)
    for c in (none,[A #form],[Presented to],[the Faculty of the College of Graduate Studies],[Tennessee Technological University],[by],author,none,[In Partial Fulfillment],[of the Requirements of the Degree],degree,major,none,when){
      v(leading)
      if c==none {rule()}else{row(c)}
    }
 }
 cover-body
 set page(numbering:"i",footer:folio("i"),footer-descent:24pt)
 head([AN ABSTRACT OF A #upper(form)],listed:false)
 title-lines(1.8pt)
 v(15.6pt);row(author)
 v(15.6pt);row([#degree#if major!="" {[ in #major]}])
 v(15.6pt)
 {
   set par(leading:1.8pt,spacing:15.6pt)
   s("abstract")
   if m("keywords_list",d:()).len()>0 {parbreak();[#emph[Keywords:] #m("keywords_list").join(", ")]}
 }
 flip()
 v(1fr);row([© #when.split(" ").last(default:"") #author]);v(1fr)
 flip()
 head([TABLE OF CONTENTS],listed:false)
 let page-at(loc)=numbering(phase.at(loc),counter(page).at(loc).first(default:1))
 show outline.entry: it => context {
   let loc=it.element.location()
   let prefix=if it.element.level==1 {app-prefix.at(loc)}else{[]}
   let v=if prefix==[] {it.body()}else{[#prefix: #upper(it.element.body)]}
   block(width:100%,above:0pt,below:leading,breakable:false,{
     set text(weight:"regular")
     set par(first-line-indent:0pt)
     link(loc,it.indented([], [#v #box(width:1fr,pdf.artifact(repeat[.])) #page-at(loc)]))
   })
 }
 outline(title:none,depth:3,indent:18pt)
 flip()
 {show heading:set text(weight:"bold");head([CERTIFICATE OF APPROVAL OF #upper(form)])}
 v(15.6pt);title-lines(leading)
 v(leading);row([by]);v(leading);row(author)
 let cm=if blind {()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let chair=if blind {""}else{m("chair")}
 let dean=if blind {""}else{m("dean")}
 let signed-line(c)=block(width:100%,above:0pt,below:0pt,breakable:false,{
   pdf.artifact(line(length:100%,stroke:.45pt))
   single(grid(columns:(1fr,72pt),[ #c ],[Date]))
 })
 v(29.4pt);single([Graduate Advisory Committee:])
 let gap=if cm.len()>4 {22pt}else{41pt}
 if chair!=""{v(gap);signed-line([#chair, Chair])}
 for person in cm {v(gap);signed-line(person)}
 v(gap);single([Approved for the Faculty:]);v(gap)
 signed-line(if dean=="" {[]}else{[#dean, Dean]})
 single([College of Graduate Studies])
 if not blind and has("dedication"){flip();head([DEDICATION]);mid(s("dedication"))}
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGMENTS]);s("acknowledgements")}
 let f-num(e)=context {
   let loc=e.location()
   let ind=app.at(loc)
   let count=counter(figure.where(kind:e.kind)).at(loc).first(default:1)
   if ind==0 {str(count)}else{numbering("A.1",ind,count)}
 }
 context {
   for (k,t,noun) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let es=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if es.len()>=2 {
       flip();head(t);v(leading)
       for e in es {
         let loc=e.location()
         block(width:100%,above:0pt,below:leading,breakable:false,{
           set par(first-line-indent:0pt)
           grid(columns:(66pt,1fr),link(loc,[Page #page-at(loc)]),link(loc,[#noun #f-num(e): #e.caption.body]))
         })
       }
     }
   }
 }
 if has("abbreviations"){flip();head([LIST OF ABBREVIATIONS]);s("abbreviations")}
 [#metadata(none) <tntech-prelim-end>]
 if bound {pagebreak(weak:true,to:"odd")}else{flip()}
 set page(numbering:"1",footer:folio("1"),footer-descent:24pt)
 counter(page).update(1)
 phase.update("1")
 let object-number(n)={
   let current=app.get()
   if current==0 {str(n)}else{numbering("A.1",current,n)}
 }
 set figure(numbering:object-number,gap:6pt)
 set math.equation(numbering:"(1)")
 set table(align:left+top,stroke:none,inset:(x:5pt,y:4pt))
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 show figure.caption:c=>if c.numbering==none {c}else{context {
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,{
     set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
     strong([#c.supplement #c.counter.display(c.numbering)])
     parbreak()
     v(13.8pt)
     emph(c.body)
   }))
 }}
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:top)
 show figure.where(kind:image):f=>context{
   if f.placement==none {block(above:27.6pt,below:27.6pt,f)}
   else {set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 }
 show figure.where(kind:table):f=>context{
   let t=if f.body.func()==table {f.body}else{f.body.fields().at("children",default:(f.body,)).first(default:f.body)}
   let caps=f.caption!=none and f.numbering!=none
   let header=t.fields().at("children",default:()).find(x=>x.func()==table.header)
   let span=measure(f.body,width:tw).height+(if caps {measure(single(f.caption.body),width:tw).height+54pt}else{0pt})>648pt
   set block(breakable:span,above:27.6pt,below:27.6pt)
   if not caps or header==none or t.func()!=table {f}
   else {
     let count=t.columns.len()
     let flexible=t.columns.all(x=>x==auto)
     let width=if flexible and span {tw}else{measure(t,width:tw).width}
     let cols=if flexible {range(count).map(_=>1fr)}else{t.columns}
     let cells=header.children.filter(x=>x.func() not in (table.hline,table.vline)).map(x=>{
       let a=x.fields()
       grid.cell(colspan:a.at("colspan",default:1),rowspan:a.at("rowspan",default:1),single(if x.func()==table.cell{a.at("body",default:[])}else{x}))
     })
     let ht=measure(grid(columns:cols,inset:(x:5pt,y:4pt),..cells),width:width).height
     show table.cell:cell=>context{
       let h=cell.y==0
       let cont=h and here().page()>f.location().page()
       let loc=f.location()
       let vnum=f-num(f)
       let label=if cont {block(width:width,above:0pt,below:0pt,align(left,single(strong([#f.supplement #vnum (Continued)]))))}else{[]}
       let add=if cont {measure(label,width:width).height+8pt}else{0pt}
       block(width:if flexible and span {width*cell.colspan/count}else{auto},above:0pt,below:0pt,{
         if h and cell.x==0 {
           if cont {place(top+left,pdf.artifact(label))}
           place(top+left,dy:add - 4pt,line(length:width,stroke:.6pt))
           place(top+left,dy:add+ht + 2pt,line(length:width,stroke:.5pt))
         }
         if cont {v(add,weak:false)}
         single(cell)
       })
     }
     f
   }
 }
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let top(e)=e.func()==heading and depth(e)==1
 let ending(c)=if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:5): e=>[#strong(ending(e.body))#h(.4em)]
 show heading.where(level:6): e=>[#strong(emph(ending(e.body)))#h(.4em)]
 let groups(c)={
   let nodes=if c.has("children"){c.children}else{(c,)}
   let ret=()
   let h=none
   let lead=()
   let payload=()
   let blank(n)=n in ([],[ ]) or n.func()==parbreak
   let contextual=(context []).func()
   for n in nodes {
     if top(n) {
       // The manuscript emits the source-position anchor immediately before the heading.
       let k=payload.enumerate().filter(q=>not blank(q.last())).last(default:none)
       let marker=if k!=none and k.last().func()==contextual {payload.slice(k.first())}else{()}
       if marker.len()>0{payload=payload.slice(0,k.first())}
       if h!=none {ret.push((h,lead,payload));payload=()}
       lead=marker
       h=n
     }else{payload.push(n)}
   }
   if h!=none or payload.len()>0 {ret.push((h,lead,payload))}
   ret
 }
 for (i,(h,lead,nodes)) in groups(s("body")).enumerate(){
    if i>0 {flip()}
    lead.join()
    if h!=none {
      let tag=[CHAPTER #str(i+1)]
      app-prefix.update(tag)
      {show heading.where(level:1): e=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,mid(strong([#tag: #upper(e.body)])));h}
      app-prefix.update([])
      v(leading)
    }
    oni-run-in-headings(nodes.join(),levels:(5,6))
 }
 if (slots.at("bibliography", default: none) not in (none, [], [ ])) {
   flip();head([REFERENCES])
   render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let ap=groups(s("appendix"))
   for (i,(h,lead,nodes)) in ap.enumerate(){
     flip()
     app.update(i+1)
     counter(figure.where(kind:table)).update(0)
     counter(figure.where(kind:image)).update(0)
     let tag=if ap.len()>1 {[APPENDIX #numbering("A",i+1)]}else{[APPENDIX]}
     app-prefix.update(tag)
     lead.join()
     if h==none {head(tag)}else{
       show heading.where(level:1): e=>block(width:100%,above:15.6pt,below:15.6pt,sticky:true,mid(strong([#tag: #upper(e.body)])))
       h
     }
     oni-run-in-headings(nodes.join(),levels:(5,6))
     app-prefix.update([])
   }
 }
 if not blind and has("biography"){flip();head([VITA]);s("biography")}
}
