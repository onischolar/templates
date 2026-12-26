#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k,d:"") = {
    let x=meta.at(k,default:d)
    if x==none or x=="" {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not m("is_blind",d:false)
  let names=if named {m("authors",d:()).map(a=>a.at("name",default:"")).filter(has)} else {()}
  let nl=m("manuscript_language",d:"en")=="nl"
  let label(en,nl-text)=if nl{nl-text}else{en}
  let award=if m("degree",d:"phd")=="other" {m("degree_title")} else {(phd:"Doctor of Philosophy",mphil:"Master of Philosophy",other:"Other research degree",).at(m("degree",d:"phd"),default:"Doctor of Philosophy")}
  let sz=12pt
  let lead=6pt
  let gap=11pt
  let jump()=pagebreak(weak:true)
  set document(title:if has(m("title")){m("title")}else{"University of Twente Thesis"},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:sz,lang:if nl{"nl"}else{"en"},region:if nl{"NL"}else{"GB"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:gap,justify:false,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(leading:3pt,spacing:4pt)
  show quote.where(block:true):set block(inset:(left:1.5em,right:1.5em))
  show quote.where(block:true):set par(leading:3pt,spacing:6pt)
  set figure(gap:6pt)
  show figure.caption: set text(size:sz)
  show figure.caption: set par(leading:3pt,spacing:3pt,justify:false)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set par(leading:2.5pt,spacing:3pt,justify:false)
  
  align(center,{
    v(32mm)
    if has(m("title")){text(size:17pt,weight:"bold",upper(m("title")));parbreak()}
    if names.len()>0{v(12pt);text(size:12pt,names.join(", "))}
    if not has(m("title")) and names.len()==0{[University of Twente]}
  })
  if has(s("body")){
    pagebreak()
    pagebreak()
    align(center,{
      v(28mm)
      if has(m("title")){text(size:17pt,weight:"bold",upper(m("title")));parbreak()}
      v(12pt)
      text(size:14pt,weight:"bold",if nl{[PROEFSCHRIFT]}else{[DOCTORAL THESIS]})
      v(28mm)
      if nl{
        [ter verkrijging van de graad van doctor aan de Universiteit Twente, \
        op gezag van de rector magnificus, \
        #m("rector",d:"prof.dr.ir. A. Veldkamp"), \
        volgens besluit van het College voor Promoties, \
        in het openbaar te verdedigen \
        #m("defense_date") #m("defense_time")]
      }else{
        [to obtain \
        the degree of doctor at the University of Twente, \
        on the authority of the rector magnificus, \
        #m("rector",d:"prof.dr.ir. A. Veldkamp"), \
        on account of the decision of the Doctorate Board, \
        to be publicly defended \
        #m("defense_date") #m("defense_time")]
      }
      v(27mm)
      label([by],[door])
      v(20mm)
      if names.len()>0{strong(names.join(", "))}
    })
    jump()
    set par(leading:3pt,spacing:4pt)
    if has(m("supervisors")) or has(m("co_supervisors")){
      label([This doctoral thesis has been approved by:],[Dit proefschrift is goedgekeurd door:])
      parbreak()
      if has(m("supervisors")){[Promotor(s): #m("supervisors")];parbreak()}
      if has(m("co_supervisors")){[Co-promotor(s): #m("co_supervisors")]}
    }
    v(1fr)
    for (name,key) in (([Cover design:],"cover_design"),([Printed by:],"printer"),([Layout:],"layout"),([ISBN (print):],"isbn_print"),([ISBN (digital):],"isbn"),([URL:],"doi")){if has(m(key)){[#name #m(key)];parbreak()}}
    if has(s("copyright-statement")){v(10pt);s("copyright-statement")}
    jump()
    text(size:14pt,weight:"bold",label([MANUSCRIPT COMMITTEE:],[PROMOTIECOMMISSIE:]))
    v(12pt)
    for (name,key) in ((label([Chair/secretary],[Voorzitter/secretaris]),"committee_chair"),([Promotor],"supervisors"),([Co-promotor],"co_supervisors"),(label([Members],[Leden]),"committee")){
      if has(m(key)){grid(columns:(.3fr,.7fr),align:left+top,gutter:4mm,name,m(key));v(7pt)}
    }
  }
  let front-title(t,listed:true)={
    set heading(numbering:none,outlined:listed)
    show heading:h=>block(width:100%,above:0pt,below:gap,sticky:true,text(size:sz+3pt,weight:"bold",h.body))
    heading(t)
  }
  let part(t,c,listed:true)=if has(c){
    jump()
    front-title(t,listed:listed)
    c
  }
  jump()
  set page(numbering:"1",number-align:center+bottom)
  if has(s("abstract")){
    jump()
    front-title([Abstract])
    if has(m("title_en")){strong(m("title_en"));parbreak()}
    s("abstract")
  }
  if has(s("abstract-nl")){
    jump()
    front-title([Samenvatting])
    if has(m("title_nl")){strong(m("title_nl"));parbreak()}
    s("abstract-nl")
  }
  if named{part(label(label([Acknowledgements],[Dankwoord]),[Dankwoord]),s("acknowledgements"))}
  context if query(heading.where(outlined:true)).len()>0{
    jump()
    front-title(label([Table of Contents],[Inhoudsopgave]),listed:false)
    set par(leading:3pt,spacing:5pt)
    show outline.entry:e=>block(width:100%,above:if e.level==1 {5pt}else{0pt},below:2pt,e)
    outline(title:none,target:heading.where(outlined:true),indent:1.5em)
  }
  context for (kind,t) in ((image,label([List of Figures],[Lijst van figuren])),(table,label([List of Tables],[Lijst van tabellen]))){
    if query(figure.where(kind:kind,outlined:true)).any(f=>f.caption!=none){
      jump()
      front-title(t)
      set par(leading:3pt,spacing:4pt)
      outline(title:none,target:figure.where(kind:kind,outlined:true),indent:0pt)
    }
  }
  part(label(label([List of Abbreviations],[Lijst van afkortingen]),[Lijst van afkortingen]),s("abbreviations"))
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){
    jump()
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading:set block(sticky:true,above:gap+6pt,below:gap)
    show heading.where(level:1):h=>{jump()
      block(width:100%,above:0pt,below:gap,sticky:true,text(size:sz+4pt,weight:"bold",h))
    }
    show heading.where(level:2):set text(size:sz+2pt,weight:"bold")
    show heading.where(level:3):set text(size:sz,weight:"bold")
    show heading.where(level:4):set text(size:sz,weight:"bold",style:"italic")
    show heading.where(level:5):set text(size:sz,weight:"regular",style:"italic")
    show heading.where(level:6):set text(size:sz,weight:"regular",style:"italic")
    if has(s("body")){s("body")}
    if has(s("bibliography")){
      jump()
      heading(numbering:none,label([References],[Literatuur]))
      render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:gap,hanging-indent:.5in)
    }
    if has(s("appendix")){
      jump()
      counter(heading).update(0)
      set heading(numbering:(..ns)=>if ns.pos().len()==1 {(if nl{"Bijlage "}else{"Appendix "})+numbering("A",ns.pos().first())} else {numbering("A.1",..ns.pos())})
      show heading.where(level:1):set heading(supplement:label([Appendix],[Bijlage]))
      s("appendix")
    }
    part(label([Research data management statement],[Verklaring onderzoeksdatabeheer]),s("data-statement"))
    part([Curriculum vitae],s("vita"))
  }
}
