#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

 let m(k,d:"")={let a=meta.at(k,default:d);if a in ("",none){d}else{a}}
 let s(k)=slots.at(k,default:[])
 let has(k)=s(k) not in ([],none)
 let blind=m("is_blind",d:false)
 let variant=m("degree-type",d:"phd")
 let master=variant=="masters"
 let co=variant=="edd-coauthored"
 let degree=m("degree",d:(masters:"Master of Science",phd:"Doctor of Philosophy",dba:"Doctor of Business Administration",dnp:"Doctor of Nursing Practice",edd:"Doctor of Education",edd-coauthored:"Doctor of Education").at(variant,default:"Doctor of Philosophy"))
 let em=m("emphasis")
 let title=m("title")
 let authors=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(x=>x!="")}
 let author=authors.join(if co{" and "}else{", "})
 let year=m("year")
 let month=m("month")
 let chair=if blind{""}else{m("chair")}
 let committee=if blind{()}else{m("committee").split(regex("\\s*;\\s*")).filter(x=>x!="")}
 let prior=if blind{""}else{m("prior-degrees")}
 let prior-group=prior.split("||")
 let compact=not master and not co
 let gap=(
   masters:(73.9pt,56.9pt,48.1pt,61.5pt,43pt,56.3pt,12.6pt,15.6pt,45.3pt),
   phd:(74pt,54.4pt,42pt,65.2pt,39.5pt,90.8pt,.9pt,.9pt,43.7pt),
   dba:(90pt,54.4pt,14.1pt,26.6pt,39.4pt,90.8pt,.8pt,.9pt,90.8pt),
   dnp:(90.5pt,54.5pt,14.1pt,26.5pt,39.5pt,93.3pt,.8pt,.9pt,86pt),
   edd:(102.8pt,54.4pt,14.2pt,52.3pt,39.4pt,90.7pt,.9pt,.9pt,52.2pt),
   edd-coauthored:(91pt,58.2pt,0pt,29.4pt,29.4pt,52.5pt,18.2pt,15.6pt,45pt)
  ).at(variant,default:(74pt,54.4pt,42pt,65.2pt,39.5pt,90.8pt,.9pt,.9pt,43.7pt))
 let copyright=m("copyright",d:false) and not blind and authors.len()>0
 let pg=(left:108pt,right:72pt,top:72pt,bottom:72pt)
 let spacing=if m("spacing",d:"double")=="one-half"{8.7pt}else{15.6pt}
 let line-gap=spacing+12pt
 let flip()=pagebreak(weak:true)
 let roman=state("umsl-prelim",true)
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:authors,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:pg,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false,fill:black)
 set par(justify:false,leading:spacing,spacing:spacing,first-line-indent:(amount:36pt,all:true))
 let minor(c)={
   set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:1.8pt)
   c
 }
 let boxline(c,at:center)=block(width:100%,above:0pt,below:0pt,breakable:false,align(at,{
   set par(first-line-indent:0pt,leading:if compact{.85pt}else{1.8pt},spacing:1.8pt,justify:false)
   c
 }))
 let listed(c,entry:true,source:none)=preserve-heading(source,heading(c,level:1,outlined:entry,numbering:none,bookmarked:true))
 set heading(numbering:none)
 show heading:set text(size:12pt,weight:"bold")
 show heading:set par(first-line-indent:0pt,justify:false,leading:spacing)
 show heading:set block(above:spacing,below:spacing,sticky:true)
 show heading.where(level:1):set align(center)
 let prior-lines(x)=x.split(regex("\\s*\\n\\s*")).filter(y=>y!="").join(linebreak())
 let credit=if co{
   (if authors.len()==0{((0pt,boxline([])),)}else{
     authors.enumerate().map(((i,a))=>(if i==0{0pt}else{43.2pt},boxline(([#a],prior-lines(prior-group.at(i,default:""))).filter(q=>q!=[] and q!="").join(linebreak()))))
   })
 }else{
   ((0pt,boxline(author)),..if prior!=""{((gap.at(2),boxline(prior-lines(prior))),)}else{()})
 }
 let advisory=if co{[Dissertation Committee]}else{[Advisory Committee]}
 let committee-block=(
   (0pt,boxline(underline(advisory),at:right)),
   ..if chair!=""{
     ((gap.at(6),boxline(if master or co{[#chair#linebreak()Chairperson]}else{[#chair - Chairperson]},at:right)),)
   }else{()},
   ..committee.map(c=>(gap.at(7),boxline(c,at:right))),
 )
 let words=if co{
   ([A Co-Authored Dissertation submitted to],[The Graduate School at the University of Missouri-St. Louis])
 }else if master{
   ([A Thesis Submitted to The Graduate School at the University of Missouri-St. Louis],)
 }else if variant=="dba"{
   ([A Dissertation Submitted to The Graduate School at the University of Missouri-St. Louis],)
 }else{
   ([A Dissertation submitted to the Graduate School at the University of Missouri-St. Louis],)
 }
 let formation=words+([in partial fulfillment of the requirements for the degree],
   if em!=""{[#degree with an emphasis in #em]}else{[#degree]})
 context{
   let cover=(
     (gap.at(0),boxline(strong(title))),
     (gap.at(1),credit.first().last()),
     ..credit.slice(1),
     (gap.at(3),boxline(formation.join(linebreak()))),
     (gap.at(4),boxline((month,year).filter(x=>x!="").join(linebreak()))),
     (gap.at(5),committee-block.first().last()),
     ..committee-block.slice(1),
     ..if copyright{((gap.at(8),boxline([Copyright, #author, #year])),)}else{()},
   )
   let content-height=cover.map(p=>measure(p.last(),width:432pt).height).sum()
   let slack=cover.map(p=>p.first()).sum()
   let scale=calc.min(1,calc.max(0,(642pt-content-height)/slack))
   for (gap,c) in cover{if gap>0pt{v(gap*scale,weak:false)};c}
 }
 flip()
 set page(numbering:"i",footer:auto,footer-descent:17pt)
 if has("abstract"){listed([Abstract],entry:false);s("abstract");keyword-note}
 if not blind and has("acknowledgements"){flip();listed([Acknowledgments]);s("acknowledgements")}
 flip();listed([Table of Contents],entry:false)
 let row(c,l,indent:0pt)=context{
   let n=numbering(if roman.at(l){"i"}else{"1"},counter(page).at(l).first())
   block(width:100%,above:0pt,below:3.85pt,breakable:false,minor(
     grid(columns:(1fr,28pt),column-gutter:4pt,align:(left+top,right+bottom),
       block(inset:(left:indent),above:0pt,below:0pt,link(l,[#c#h(.3em)#box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) ])),link(l,n))))
 }
 context{for h in query(heading.where(outlined:true)){row(h.body,h.location(),indent:16pt*(h.level - 1))}}
 context{
   for (kind,title) in ((table,[List of Tables]),(image,[List of Figures])){
     let ff=query(figure.where(kind:kind)).filter(y=>y.outlined and y.caption!=none)
     if ff.len()>0{
       flip();listed(title)
       for f in ff{
         let num=if f.numbering==none{[]}else{[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())). ]}
         row([#num#f.caption.body],f.location())
       }
     }
   }
 }
 set page(numbering:"1")
 counter(page).update(1)
 roman.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(gap:8pt)
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):f=>context{
   set block(breakable:measure(f.body,width:432pt).height+40pt>648pt)
   f
 }
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,sticky:c.kind==table,above:0pt,below:0pt,align(left,minor(c)))
 }else{c}
 show figure.where(kind:image):f=>if f.placement==none{
   block(above:line-gap,below:line-gap,f)
 }else{set place(clearance:calc.max(line-gap,place.clearance.to-absolute()));f}
 set math.equation(supplement:[Equation],numbering:"(1)")
 let chapters(c,appendix:false)={
   let nodes=if c.has("children"){c.children}else{(c,)}
   let h=none
   let sub=()
   let anchor=none
   let all=()
   for e in nodes{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       let last=sub.enumerate().filter(((i,p))=>p not in ([],[ ]) and p.func()!=parbreak).map(p=>p.first()).last(default:none)
       let carry=if last!=none and sub.at(last).func()==(context []).func(){sub.at(last)}else{none}
       if carry!=none{let removed=sub.remove(last)}
       let pre=if appendix and h==none and all.len()==0{sub}else{()}
       if h!=none or (not appendix and sub.any(q=>q.func()!=parbreak and q not in ([],[ ]))){all.push((h,sub,anchor))}
       h=e;sub=pre;anchor=carry
     }else{sub.push(e)}
   }
   if h!=none or sub.any(x=>x.func()!=parbreak and x not in ([],[ ])){all.push((h,sub,anchor))}
   all
 }
 for (i,(h,c,binding)) in chapters(s("body")).enumerate(){
   if i>0{flip()}
   binding
   if h!=none{listed(h.body,source:h)}
   c.join()
 }
 if not has("abstract") {keyword-note}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();listed([References])
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   for (i,(h,c,binding)) in chapters(s("appendix"),appendix:true).enumerate(){
     flip()
     binding
     let a=[Appendix #numbering("A",i+1)]
     listed(if h==none{a}else{[#a: #h.body]},source:h)
     c.join()
   }
 }
}
