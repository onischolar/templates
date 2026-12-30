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
 let phd=m("degree-level",d:"doctoral")=="doctoral"
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=if names.len()==0 {""}else{names.join(", ")}
 let copy=m("copyright",d:false) and not blind and author!=""
 let split(x)=x.split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
 let advisors=if blind{()}else{split(m("advisor"))}
 let members=if blind{()}else{split(m("committee"))}
 let prog=m("program")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(", ")
 let prelim=true
 let phase=state("akron-roman",true)
 let flip()=pagebreak(weak:true)
 let gap=15.6pt
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:(left:108pt,right:72pt,top:72pt,bottom:93pt),numbering:none,header:none,footer:none)
 set text(font:latin-sans,size:12pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:(amount:36pt,all:true),leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):set align(center)
 show heading.where(level:3):h=>underline(h)
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
 let flush(c,leading:1.8pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[The University of Akron]
 let major(c,listed:true,source:none)={v(72pt,weak:false);keep-label(source,head(c,listed:listed))}
 let kind=if phd{"Dissertation"}else{"Thesis"}
 if copy{block(width:100%,height:626pt,above:0pt,below:0pt,align(bottom,lines(([© #year],upper(author),[ALL RIGHTS RESERVED]),leading:15.6pt)));flip()}
 context{
   let w=432pt
   let parts=(
     (72pt,lines((upper(title),))),
     (84pt,lines(([A #kind],))),
     (85.7pt,lines(([Presented to],[The Graduate Faculty of #inst]),leading:15.6pt)),
     (85.7pt,lines(([In Partial Fulfillment],[of the Requirements for the Degree],degree),leading:15.6pt)),
     (85.7pt,lines((author,date),leading:15.6pt)),
   )
   let ink=parts.map(z=>measure(z.last(),width:w).height).sum()
   let gaps=parts.map(z=>z.first()).sum()
   let fit=calc.min(1,calc.max(0,(620pt-ink)/gaps))
   for (g,c) in parts{v(g*fit,weak:false);c}
 }
 flip()
 let period()=context{
   let n=here().page()-if copy{1}else{0}
   align(center,move(dy:-11.4pt,box(numbering("i",n))))
 }
 let main-folio()=context{
   let start=query(<akron-main>).first().location().page()
   align(center,move(dy:-11.4pt,box(numbering("1",here().page()-start+1))))
 }
 set page(numbering:"i",footer:period(),footer-descent:18pt)
 if not blind and title!=""{
   major(upper(title),listed:false)
   v(15.6pt,weak:false)
   lines((author,kind,),leading:15.6pt)
   v(62pt,weak:false)
   let right-names=(m("department-chair"),m("dean"),m("acceptance-date"))
   let right-roles=([Department Chair],[Dean of the College#if m("college")!=""{[ of #m("college")]}],[Date])
   let signers=advisors.map(n=>("Advisor",n))+members.map(n=>("Committee Member",n))
   let signers=if signers.len()==0{(("Advisor",""),)}else{signers}
   let entry(role,name)=block(width:100%,above:0pt,below:0pt,breakable:false,{
     pdf.artifact(line(length:100%,stroke:.45pt))
     v(1pt,weak:false)
     lines((role,name),align-to:left)
   })
   context{
     let rows=range(calc.max(signers.len(),3)).map(i=>{
       let p=signers.at(i,default:none)
       grid(columns:(1fr,1fr),column-gutter:63.6pt,align:left+top,
         if p==none{[]}else{entry(p.first(),p.last())},
         if i>=3{[]}else{entry(right-roles.at(i),right-names.at(i))})
     })
     let title-extra=calc.max(0pt,measure(upper(title),width:432pt).height - 12pt)
     let ink=rows.map(r=>measure(r,width:432pt).height).sum()
     let between=calc.min(29pt,calc.max(3pt,(348pt - title-extra - ink)/calc.max(1,rows.len()-1)))
     grid(columns:(1fr,1fr),column-gutter:63.6pt,align:left+top,
       lines(([Approved:],),align-to:left),lines(([Accepted:],),align-to:left))
     v(20pt,weak:false)
     for (i,r) in rows.enumerate(){
       r
       if i+1 < rows.len(){v(between,weak:false)}
     }
   }
   flip()
 }
 if has("abstract-en") or has("abstract"){
   major([ABSTRACT],listed:false)
   if has("abstract-en"){s("abstract-en")}else{s("abstract")}
   keyword-note
 }
 if not blind and m("dedication")!=""{flip();major([DEDICATION],listed:false);m("dedication")}
 if not blind and has("acknowledgements"){flip();major([ACKNOWLEDGEMENTS],listed:false);s("acknowledgements")}
 let row(c,l,depth:0)=context{
   let fr=phase.at(l)
   let n=if fr{l.page()-if copy{1}else{0}}else{l.page()-query(<akron-main>).first().location().page()+1}
   let p=numbering(if fr{"i"}else{"1"},n)
   block(width:100%,above:0pt,below:gap,breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:18pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 flip();major([TABLE OF CONTENTS],listed:false)
 block(width:100%,above:0pt,below:15.6pt,align(right,flush([Page])))
 context{
   let chapter-index=0
   for h in query(heading.where(outlined:true)){
     let raw=h.body
     let kids=raw.fields().at("children",default:(raw,))
     let cut=kids.position(x=>x.func()==linebreak)
     let ln=if cut==none{()}else{kids.slice(0,cut)}
     let chapter=cut!=none and ln.any(x=>x.fields().at("text",default:"").starts-with("CHAPTER "))
     if chapter{
       if chapter-index==0{block(width:100%,above:0pt,below:15.6pt,flush([CHAPTER]))}
       chapter-index+=1
       row([#numbering("I",chapter-index). #kids.slice(cut+1).join()],h.location())
     }else{
       let b=if cut==none{raw}else{[#kids.slice(0,if kids.at(cut - 1,default:none)==[ ]{cut - 1}else{cut}).join(). #kids.slice(cut+1).join()]}
       row(b,h.location(),depth:h.level - 1)
     }
   }
 }
 context{
   for (k,h,tag) in ((table,[LIST OF TABLES],[Table]),(image,[LIST OF FIGURES],[Figure])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined)
     if elems.len()>0{
       flip();major(h)
       block(width:100%,above:0pt,below:gap,grid(columns:(1fr,30pt),align:(left,right),flush(tag),flush([Page])))
       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())). ]}
         row([#box(width:36pt,n)#e.caption.body],e.location())
       }
     }
   }
 }
 set page(numbering:"1",footer:main-folio(),footer-descent:18pt)
 [#metadata(none)<akron-main>]
 counter(page).update(1)
 phase.update(false)
 set table(align:left+top)
 show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
 set figure(numbering:"1",gap:8pt)
 show figure.where(kind:table):set align(left)
 show figure.where(kind:table):set figure(supplement:[Table])
 show figure.where(kind:image):set figure(supplement:[Figure])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:image):set figure.caption(position:bottom)
 show figure.caption:c=>if c.kind in (table,image){
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(left,flush(c)))
 }else{c}
 show figure.where(kind:table):f=>context{
   let w=432pt
   let h=if f.caption==none{18pt}else{measure(flush(f.caption.body),width:w).height+18pt}
   set block(breakable:measure(f.body,width:w).height+h>627pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
 set math.equation(numbering:"(1)",supplement:[Equation])
 let parts(c,appendix:false)={
   let body=()
   let h=none
   let all=()
   for e in if c.has("children"){c.children}else{(c,)}{
     if e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1{
       if h!=none{all.push((h,body));body=()}
       h=e
     }else{body.push(e)}
   }
   if h!=none or body.len()>0{all.push((h,body))}
   all
 }
 for (i,(h,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}

   if h!=none{

     major([CHAPTER #numbering("I",i+1) #linebreak()#upper(h.body)],source:h)
   }
   c.join()
 }
 if not has("abstract") and not has("abstract-en") {keyword-note}
 if m("end-notes")!=""{flip();major([END NOTES]);m("end-notes")}
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();major(upper(m("references-title",d:"Bibliography")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let aps=parts(s("appendix"),appendix:true)
   if aps.len()>1{flip();v(264pt,weak:false);head([APPENDICES])}
   for (i,(h,c)) in aps.enumerate(){
     flip()
     let tag=if aps.len()==1{[APPENDIX]}else{[APPENDIX #numbering("A",i+1)]}

     major(if h==none{tag}else{[#tag #linebreak()#upper(h.body)]},source:h)
     c.join()
   }
 }
 if m("index")!=""{flip();major([INDEX]);m("index")}
}
