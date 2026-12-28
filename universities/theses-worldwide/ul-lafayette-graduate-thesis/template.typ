#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

 let m(k,d:"")={let v=meta.at(k,default:d);if v in ("",none){d}else{v}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let track=m("document-type",d:"dissertation")
 let noun=(dissertation:"Dissertation",thesis:"Thesis",synthesis:"Synthesis Project").at(track,default:"Dissertation")
 let degree=m("degree",d:if track=="dissertation"{"Doctor of Philosophy"}else{"Master of Science"})
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(n=>n!="")}
 let author=if names.len()==0 {""}else{names.join(", ")}
 let semester=m("semester")
 let year=m("year")
 let date=(semester,year).filter(x=>x!="").join(" ")
 let chair=if blind{""}else{m("chair")}
 let chair-unit=if blind{""}else{m("chair-unit")}
 let dean=if blind{""}else{m("dean")}
 let dean-role=m("dean-role",d:"Dean of the Graduate School")
 let bio=if blind{""}else{m("biographical-sketch")}
 let flip()=pagebreak(weak:true)
 let roman=state("ull-roman",true)
 let g=15.6pt
 let w=450pt
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:(left:90pt,right:72pt,top:72pt,bottom:72pt),numbering:none,header:none,footer:none)
 set text(font:latin-serif,lang:"en",region:"US",size:12pt,fill:black,hyphenate:false,top-edge:1em,bottom-edge:0pt)
 set par(first-line-indent:(amount:36pt,all:true),leading:g,spacing:g,justify:false)
 set heading(numbering:none,bookmarked:true)
  show ref:it=>{
    let el=it.element
    if it.form=="normal" and el!=none and el.func()==heading and (el.numbering==none){link(it.target,el.body)}else{it}
  }
 show heading:set text(size:12pt)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(left)
 show heading.where(level:3):set align(left)
 show heading.where(level:1):set text(weight:"bold")
 show heading.where(level:2):set text(weight:"bold")
 show heading.where(level:3):set text(weight:"bold",style:"italic")
 show heading.where(level:1):set par(first-line-indent:0pt,leading:g,justify:false)
 show heading.where(level:2):set par(first-line-indent:0pt,leading:g,justify:false)
 show heading.where(level:3):set par(first-line-indent:0pt,leading:g,justify:false)
 show heading.where(level:1):set block(above:g,below:g,sticky:true)
 show heading.where(level:2):set block(above:g,below:g,sticky:true)
 show heading.where(level:3):set block(above:g,below:g,sticky:true)
 let full-stop(c)=if c.fields().at("text",default:"").ends-with("."){c}else{[#c.]}
 show heading.where(level:4):h=>strong(full-stop(h.body)) + [ ]
 show heading.where(level:5):h=>strong(emph(full-stop(h.body))) + [ ]
 let head(c,listed:true)=heading(c,level:1,outlined:listed,numbering:none)
 let single(c)={set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false);c}
 let lines(arr,a:center)=block(width:100%,above:0pt,below:0pt,breakable:false,align(a,single(arr.join(linebreak()))))
 let inst=[University of Louisiana at Lafayette]
 let approvers=()
 if chair!=""{approvers.push((chair+", Chair",chair-unit))}
 for l in if blind{()}else{m("committee").split("\n")}{
   let a=l.split("|").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
   if a.len()>0{approvers.push(a)}
 }
 let faculty={lines(([APPROVED:],),a:right)
   for r in approvers{v(15.6pt,weak:false);lines(r,a:right)}
   v(15.6pt,weak:false);lines((dean,dean-role),a:right)
 }
 let identifying={
   v(54.4pt,weak:false);lines((title,))
   v(29.4pt,weak:false);lines((author,))
   v(29.4pt,weak:false)
   lines(([A #noun Presented to the Graduate Faculty],[in Partial Fulfillment of the Requirements for the Degree],degree))
   v(29.4pt,weak:false);lines((inst,date))
 }
 context{
   let ink=measure(identifying,width:w).height+measure(faculty,width:w).height
   identifying
   v(calc.min(112.2pt,calc.max(8pt,643pt - ink)),weak:false)
   faculty
 }
 flip()
 if not blind and author!=""{
   v(1fr)
   let id=m("orcid")
   lines(([© #author],..if id!="" {([ORCID: #id],)}else{()},year,[All Rights Reserved]))
   flip()
 }
 let folio(f)=context align(center,move(dy:3.5pt,box(counter(page).display(f))))
 set page(numbering:"i",footer:folio("i"),footer-descent:18pt)
 counter(page).update(3)
 head([Abstract]);if has("abstract-en"){s("abstract-en")}else{s("abstract")}
 keyword-note
 for (k,h) in (("dedication",[Dedication]),("epigraph",[Epigraph])){
   if not blind and m(k)!=""{
     flip()
     v(230pt,weak:false)
     [#metadata(h) <ull-quiet>]
     lines((m(k),),a:if k=="dedication"{center}else{left})
   }
 }
 if not blind and has("acknowledgements"){flip();head([Acknowledgments]);s("acknowledgements")}
 if m("gai-disclosure")!=""{flip();head([Generative AI Disclosure]);m("gai-disclosure")}
 let row(c,loc,depth:0)=context{
   let p=numbering(if roman.at(loc){"i"}else{"1"},counter(page).at(loc).first())
   block(width:100%,above:0pt,below:g,breakable:false,single(
    grid(columns:(1fr,28pt),column-gutter:3pt,align:(left+top,right+bottom),
      block(above:0pt,below:0pt,inset:(left:18pt*depth),link(loc,[#c#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) ])),link(loc,p))))
 }
 flip();head([Table of Contents],listed:false)
 context{
   let hh=query(heading.where(outlined:true)).map(h=>(h.location(),h.body,h.level - 1))
   let q=query(<ull-quiet>).map(x=>(x.location(),x.value,0))
   for (l,h,d) in (hh+q).sorted(key:x=>(x.first().page(),x.first().position().y)){row(h,l,depth:d)}
 }
 context{
   for (kind,h) in ((table,[List of Tables]),(image,[List of Figures])){
     let ff=query(figure.where(kind:kind)).filter(f=>f.caption!=none and f.outlined)
     if ff.len()>0{
       flip();head(h)
       for f in ff{
         let label=if f.numbering==none{[]}else{[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). ]}
         row([#label#f.caption.body],f.location())
       }
     }
   }
 }
 if m("abbreviations")!=""{flip();head([List of Abbreviations]);m("abbreviations")}
 for (k,h) in (("foreword",[Foreword]),("preface",[Preface])){
   if not blind and m(k)!=""{flip();head(h);m(k)}
 }
 set page(numbering:"1",footer:folio("1"))
 counter(page).update(1)
 roman.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 set figure.caption(separator:[. ])
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,single(c)))
 }else{c}
 show figure.where(kind:table):f=>context{
   set block(breakable:measure(f.body,width:w).height+46pt>648pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt)
 set footnote.entry(gap:15.6pt)
 show quote.where(block:true):set par(leading:1.8pt,first-line-indent:0pt)
 set math.equation(numbering:"(1)",supplement:[Equation])
 let depth(e)=e.fields().at("depth",default:e.fields().at("level",default:1))
 let split(c)={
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
 for (i,(h,c)) in split(s("body")).enumerate(){
   if i>0{flip()}
   let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
   if anchor {c.first()}
   if h!=none{labelled-heading(h,head(h.body))}
   oni-run-in-headings((if anchor {c.slice(1)}else{c}).join())
 }
 if m("endnotes")!=""{flip();head([Endnotes]);single(m("endnotes"))}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(m("bibliography-title",d:"Bibliography"))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let app-parts=split(s("appendix"))
   if app-parts.len()>1 and app-parts.first().first()==none {
     let prefix=app-parts.first().last()
     let (h,c)=app-parts.at(1)
     let anchored=c.len()>0 and c.first().func()==(context []).func()
     let combined=if anchored{(c.first(),)+prefix+c.slice(1)}else{prefix+c}
     app-parts=((h,combined),)+app-parts.slice(2)
   }
   for (i,(h,c)) in app-parts.enumerate(){
     flip()
     let tag=[Appendix #numbering("A",i+1)]
     let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
     if anchor {c.first()}
     if h==none{head(tag)}else{labelled-heading(h,head([#tag: #h.body]))}
     oni-run-in-headings((if anchor {c.slice(1)}else{c}).join())
   }
 }
 if has("copyright-permissions"){flip();head([Copyright Permissions]);s("copyright-permissions")}
 flip();head([Biographical Sketch])
 if bio!=""{bio}else if author!=""{author}
}
