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
 let track=m("degree-level",d:"doctoral")
 let phd=track!="masters"
 let noun=(doctoral:"Dissertation",masters:"Thesis",project:"Doctoral Research Project").at(track,default:"Dissertation")
 let degree=m("degree",d:if phd{"Doctor of Philosophy"}else{"Master of Arts"})
 let credential=m("prior-degree")
 let title=m("title")
 let names=if blind{()}else{m("authors",d:()).map(a=>a.at("name",default:"")).filter(a=>a!="")}
 let author=if names.len()==0 {""}else{names.join(", ")}
 let split(x)=x.split(";").map(x=>x.replace(regex("^\\s+|\\s+$"),"")).filter(x=>x!="")
 let advisors=if blind{()}else{split(m("chair"))}
 let members=if blind{()}else{split(m("committee"))}
 let prog=m("field")
 let year=m("year")
 let month=m("month")
 let date=(month,year).filter(x=>x!="").join(" ")
 let prelim=true
 let copy=m("copyright",d:false) and not blind and author!=""
 let phase=state("siue-roman",true)
 let in-appendix=state("siue-appendix",false)
 let flip()=pagebreak(weak:true)
 let gap=15.6pt
 let keys = (meta.keywords_list + meta.keywords_en_list).dedup()
 set document(title:title,author:names,keywords:keys)
 let keyword-note = if keys.len() > 0 { block(width: 100%, above: 6pt, below: 6pt, { set par(first-line-indent: 0pt); text(size: 10pt)[Keywords are saved in the PDF document properties; this template does not print a separate keyword list.] }) }
 set page(paper:"us-letter",margin:1in,numbering:none,header:none,footer:none)
 set text(font:latin-serif,size:12pt,lang:"en",region:"US",hyphenate:false,top-edge:1em,bottom-edge:0pt,fill:black)
 set par(first-line-indent:0pt,leading:gap,spacing:gap,justify:false)
 set heading(numbering:none,bookmarked:true)
 show heading:set text(size:12pt,weight:"regular")
 show heading:set par(first-line-indent:0pt,leading:gap,justify:false)
 show heading:set block(above:gap,below:gap,sticky:true)
 show heading.where(level:1):set align(center)
 show heading.where(level:2):h=>underline(h)
 show heading.where(level:3):set text(style:"italic")
 let head(c,listed:true)=heading(c,level:1,numbering:none,outlined:listed)
 let flush(c,leading:1.8pt)={
   set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
   c
 }
 let lines(a,align-to:center,leading:1.8pt)=block(width:100%,above:0pt,below:0pt,breakable:false,align(align-to,flush(a.join(linebreak()),leading:leading)))
 let inst=[Southern Illinois University Edwardsville]
 context{
   let names=advisors.map(n=>[#n, Chair])+members
   let cover=(
     (0pt,lines((title,[By #author#if credential!="" and not blind{[, #credential]}]),leading:15.6pt)),
     (126pt,lines(([A #noun Submitted in Partial],[Fulfillment of the Requirements],[for the Degree of],degree)+if prog!=""{([in the field of #prog],)}else{()})),
     (139.8pt,if names.len()>0{lines(([Advisory Committee:],)+names,leading:15.6pt)}else{[]}),
     (126pt,lines(([Graduate School],inst,date))),
   ).filter(x=>x.last()!=[])
   let ink=cover.map(x=>measure(x.last(),width:468pt).height).sum()
   let whitespace=cover.map(x=>x.first()).sum()
   let ratio=calc.max(0,calc.min(1,(646.3pt-ink)/whitespace))
   for (g,c) in cover{if g>0pt{v(g*ratio,weak:false)};c}
 }
 if copy{
   flip()
   v(275.2pt,weak:false)
   lines(([Copyright by #author #date],[All rights reserved.]),leading:15.6pt)
 }
 flip()
 let front()=context align(center,move(dy:-4pt,box(numbering("i",here().page()-if copy{1}else{0}))))
 let main-folio()=context{
   let start=query(<siue-main>).first().location().page()
   let n=here().page()-start+1
   if n>1{align(right,move(dy:10.2pt,box(numbering("1",n))))}
 }
 set page(numbering:"i",footer:front(),footer-descent:18pt)
 if has("abstract-en") or has("abstract"){
   head([ABSTRACT])
   lines((upper(title),),leading:gap)
   v(15.6pt,weak:false)
   lines(([by],upper(author)),leading:gap)
   if advisors.len()>0{v(15.6pt,weak:false);lines(([Chairperson: #if m("chair-title")!=""{[#m("chair-title") ]}#advisors.join(", ")],))}
   v(43.2pt,weak:false)
   if has("abstract-en"){s("abstract-en")}else{s("abstract")}
   keyword-note
 }
 if not blind and has("acknowledgements"){flip();head([ACKNOWLEDGEMENTS]);v(27.6pt,weak:false);s("acknowledgements")}
 let row(c,l,depth:0)=context{
   let fr=phase.at(l)
   let n=if fr{l.page()-if copy{1}else{0}}else{l.page()-query(<siue-main>).first().location().page()+1}
   let p=numbering(if fr{"i"}else{"1"},n)
   block(width:100%,above:0pt,below:gap,breakable:false,flush(
      grid(columns:(1fr,28pt),column-gutter:2pt,align:(left+top,right+bottom),
        block(inset:(left:18pt*depth),above:0pt,below:0pt,link(l,[#c#if p!=[]{h(.3em);box(width:1fr,pdf.artifact(repeat(gap:1.5pt,[.]))) }])),
        link(l,p))))
 }
 flip();head([TABLE OF CONTENTS],listed:false)
 v(27.6pt,weak:false)
 context{
   for h in query(heading.where(outlined:true)){
     let raw=h.body
     let kids=raw.fields().at("children",default:(raw,))
     let b=kids.position(q=>q.func()==linebreak)
     if b!=none and h.level==1{
       row(kids.slice(0,if kids.at(b - 1,default:none)==[ ]{b - 1}else{b}).join(),h.location())
       row(kids.slice(b+1).join(),h.location())
     }else{
       row(raw,h.location(),depth:h.level - 1)
     }
   }
 }
 context{
   for (k,h,tag) in ((image,[LIST OF FIGURES],[Figure]),(table,[LIST OF TABLES],[Table])){
     let elems=query(figure.where(kind:k)).filter(e=>e.caption!=none and e.outlined and not in-appendix.at(e.location()))
     if elems.len()>0{
       flip();head(h)
       v(27.6pt,weak:false)
       for e in elems{
         let n=if e.numbering==none{[]}else{[#numbering(e.numbering,..e.counter.at(e.location())): ]}
         row([#tag #n#e.caption.body],e.location())
       }
     }
   }
 }
 if not blind and m("preface")!=""{flip();head([PREFACE]);m("preface")}
 set page(numbering:"1",footer:none,header:main-folio(),header-ascent:36pt)
 [#metadata(none)<siue-main>]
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
   block(width:100%,above:0pt,below:0pt,sticky:c.kind==table,align(center,flush(emph(c))))
 }else{c}
 show figure.where(kind:table):f=>context{
   let available=468pt
   let caption-height=if f.caption==none{18pt}else{measure(flush(f.caption.body),width:available).height+15pt}
   set block(breakable:measure(f.body,width:available).height+caption-height>630pt,above:27.6pt,below:27.6pt)
   f
 }
 show figure.where(kind:image):f=>if f.placement==none{
   block(width:100%,above:27.6pt,below:27.6pt,f)
 }else{set place(clearance:calc.max(27.6pt,place.clearance.to-absolute()));f}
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
 {
   set par(spacing:gap+13.8pt)
   show heading.where(level:2).or(heading.where(level:3)).or(heading.where(level:4)).or(heading.where(level:5)):set block(above:gap+13.8pt,below:gap,sticky:true)
   for (i,(h,c)) in parts(s("body")).enumerate(){
   if i>0{flip()}
   let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
   if h!=none{
     if anchor {c.first()}
     keep-label(h,head([CHAPTER #numbering("I",i+1) #linebreak()#upper(h.body)]))
   }
   (if anchor {c.slice(1)}else{c}).join()
   }
   if not has("abstract") and not has("abstract-en") {keyword-note}
 }
 if slots.at("bib_entries",default:()).len()>0 or has("bibliography"){
   flip();head(upper(m("references-title",d:"References")))
   render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:15.6pt,hanging-indent:36pt)
 }
 if has("appendix"){
   let groups=parts(s("appendix"))
   if groups.len()>1 and groups.first().first()==none and groups.at(1).first()!=none{
     let intro=groups.remove(0).last()
     let (h,c)=groups.first()
     let marker=c.len()>0 and c.first().func()==(context []).func()
     groups.at(0)=(h,if marker{c.slice(0,1)+intro+c.slice(1)}else{intro+c})
   }
   for (i,(h,c)) in groups.enumerate(){
     flip()
     in-appendix.update(true)
     let tag=if groups.len()==1{[APPENDIX]}else{[APPENDIX #numbering("A",i+1)]}
     let anchor=h!=none and c.len()>0 and c.first().func()==(context []).func()
     if anchor {c.first()}
     keep-label(h,head(if h==none{tag}else{[#tag #linebreak()#upper(h.body)]}))
     (if anchor {c.slice(1)}else{c}).join()
   }
 }
}
