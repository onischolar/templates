#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 let m(k,d:"")={let x=meta.at(k,default:d);if x in (none,""){d}else{x}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in (none,[])
 let blind=m("is_blind",d:false)
 let title=m("title")
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Science"})
 let program=m("program")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=names.join(", ")
 let split(x)=x.split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
 let chair=if blind{()}else{split(m("committee-chair"))}
 let others=if blind{()}else{split(m("committee"))}
 let date=(m("month"),m("year")).filter(x=>x!="").join(" ")
 let step=27.6pt
 let gap=15.6pt
 let W=468pt
 let flip()=pagebreak(weak:true)
 let txt(c,lead:gap)={
   set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
   c
 }
 let center-lines(c,lead:gap)=block(width:100%,above:0pt,below:0pt,breakable:false,align(center,txt(c,lead:lead)))
 let grouped(v)=v.join(linebreak())
 let writing(x)={x.split("\n").map(v=>v.replace(regex("^\\s+|\\s+$"),"")).filter(v=>v!="").map(v=>par(v)).join()}
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:72pt,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,weight:"regular",style:"normal",fill:black,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(weight:"regular",style:"normal",size:12pt)
 show heading:set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(center)
 show heading.where(level:3):set align(left)
 let head(h,listed:true,source:none)=preserve-heading(source,heading(h,level:1,outlined:listed,numbering:none))
 context{
   let cs=chair.map(x=>[#x, #(if chair.len()>1{"Co-chair"}else{"Chair"})])
   let committee=if (cs+others).len()>0{center-lines(grouped(([Approved:],)+cs+others))}else{[]}
   let blocks=(
     (11.2pt,center-lines(upper(title),lead:27.6pt)),
     (90.4pt,if author not in (none, ""){center-lines([By #author])}else{[]}),
     (173.2pt,center-lines(grouped(([A #(if phd{"Dissertation"}else{"Thesis"})],[Submitted in Partial Fulfillment],
          [of the Requirements for the Degree of],degree)+if program!=""{([in #program],)}else{()}))),
     (366.4pt,center-lines(grouped(([Northern Arizona University],date)))),
     (if (cs+others).len()>3{calc.max(424pt,532pt - 27.6pt*((cs+others).len() - 3))}else{532pt},committee)
   )
   let current=0pt
   for (p,c) in blocks{
     if c!=[]{
       let z=calc.max(p,current)
       v(z - current,weak:false)
       c
       current=z+measure(c,width:W).height
     }
   }
 }
 let folio(r)=context{
   let p=here().page()
   let m=query(<nau-body>).first(default:none)
   let main=m!=none and p>=m.location().page()
   if p>1{align(center,text(size:12pt,numbering(if main{"1"}else{"i"},if main{p - m.location().page()+1}else{p})))}
 }
 set page(numbering:"i",footer:folio("i"),footer-descent:19.3pt)
 if has("abstract"){
   flip();head([ABSTRACT])
   center-lines(grouped((upper(title),upper(author))),lead:27.6pt)
   v(gap,weak:true)
   s("abstract")
   keyword-note
 }
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGMENTS]);s("acknowledgements")}
 let float-kind(k)=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
 let flatten(c)=if c.has("children"){c.children.map(x=>if x.func()==linebreak{[ ]}else{x}).join()}else{c}
 let row(c,l,depth:0)=context{
   let ms=query(<nau-body>).first().location().page()
   let n=numbering(if l.page() < ms{"i"}else{"1"},if l.page() < ms{l.page()}else{l.page() - ms+1})
   block(width:100%,above:0pt,below:gap,breakable:false,txt(
     grid(columns:(1fr,26pt),column-gutter:2pt,align:(left+top,right+bottom),
       block(above:0pt,below:0pt,inset:(left:18pt*calc.min(5,depth)),link(l,[#c #box(width:1fr,pdf.artifact(repeat(gap:1.4pt,[.]))) ])),
       link(l,n)),lead:1.8pt))
 }
 flip();head([TABLE OF CONTENTS],listed:false)
 context{
   for h in query(heading.where(outlined:true)){
     let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
     row([#n#if n!=[]{[ ]}#flatten(h.body)],h.location(),depth:h.level - 1)
   }
 }
 context{
   for (k,h) in ((table,[LIST OF TABLES]),(image,[LIST OF FIGURES])){
     let fs=float-kind(k)
     if fs.len()>0{
       flip();head(h)
       for f in fs{
         let n=if f.numbering==none{[]}else{numbering(f.numbering,..f.counter.at(f.location()))}
         row([#f.supplement #n: #flatten(f.caption.body)],f.location())
       }
     }
   }
 }
 if not blind{
   for (k,h) in (("dedication",[DEDICATION]),("preface",[PREFACE])){
     if has(k) or m(k)!=""{flip();head(h);if has(k){s(k)}else{writing(m(k))}}
   }
 }
 set page(numbering:"1")
 [#metadata(none)<nau-body>]
 counter(page).update(1)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:9pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[: ])
 show figure.caption:x=>if x.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:x.kind==table,
     align(if x.kind==table{center}else{left},txt(x,lead:1.8pt)))
 }else{x}
 show figure.where(kind:table):f=>context{
   let h=if f.caption==none{12pt}else{measure(txt(f.caption.body,lead:1.8pt),width:W).height+22pt}
   set block(breakable:measure(f.body,width:W).height+h>628pt,above:step,below:step)
   align(center,f)
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:step,below:step,align(center,f))
 }else{set place(clearance:calc.max(step,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c)={
   let body=()
   let h=none
   let all=()
   let useful(x)=x.func() not in (parbreak,metadata,(context []).func()) and x not in ([],[ ])
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let marker=none
       let j=body.len() - 1
       while j>=0{
         let x=body.at(j)
         if x.func()==(context []).func(){marker=x;let removed=body.remove(j);break}
         if useful(x){break}
         j -= 1
       }
       if h!=none or body.any(useful){all.push((h,body))}
       h=e;body=if marker==none {()}else{(marker,)}
     }else{body.push(e)}
   }
   if h!=none or body.any(useful){all.push((h,body))}
   all
 }
 for (i,(h,a)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let anchor=h!=none and a.len()>0 and a.first().func()==(context []).func()
   if anchor {a.first()}
   if h!=none{head([CHAPTER #str(i+1): #upper(h.body)],source:h)}
   counter(heading).update((i + 1,0))
   let numbering-fn(..v)=str(i+1)+"."+v.pos().slice(1).map(str).join(".")
   set heading(numbering:numbering-fn)
   (if anchor {a.slice(1)}else{a}).join()
 }
 if not has("abstract") {keyword-note}
 if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:gap,entry-spacing:gap,hanging-indent:36pt)
 }
 if has("appendix"){
   let groups=parts(s("appendix"))
   if groups.len()>1 and groups.first().first()==none and groups.at(1).first()!=none {
     let intro=groups.remove(0).last()
     let (h,a)=groups.first()
     let anchored=a.len()>0 and a.first().func()==(context []).func()
     groups.at(0)=(h,if anchored{(a.first(),)+intro+a.slice(1)}else{intro+a})
   }
   for (i,(h,a)) in groups.enumerate(){
     flip()
     let n=numbering("A",i+1)
     let anchor=h!=none and a.len()>0 and a.first().func()==(context []).func()
     if anchor {a.first()}
     head(if h==none{[APPENDIX #n]}else{[APPENDIX #n: #upper(h.body)]},source:h)
     counter(heading).update((i + 1,0))
     let numbering-fn(..v)=n+"."+v.pos().slice(1).map(str).join(".")
     set heading(numbering:numbering-fn)
     (if anchor {a.slice(1)}else{a}).join()
   }
 }
}
