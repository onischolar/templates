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
  set document(title:if has(m("title")){m("title")}else{"Maastricht University Thesis"},author:names)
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
  
  set text(font:latin-sans,size:12pt)
  align(left,{
    v(15mm)
    if has(m("title")){upper(m("title"));parbreak()}
    if has(m("subtitle")){m("subtitle");parbreak()}
    v(15pt)
    if nl{[PROEFSCHRIFT]}else{[DISSERTATION]}
    v(16pt)
    if nl{
      [ter verkrijging van de graad van doctor aan de Universiteit Maastricht,      op gezag van de rector magnificus, #m("rector",d:"Prof. dr. Pamela Habibović"),      volgens het besluit van het College van Decanen,      in het openbaar te verdedigen op #m("defense_date"),      om #m("defense_time")]
    }else{
      [to obtain the degree of Doctor at Maastricht University,      on the authority of the Rector Magnificus, #m("rector",d:"Prof. dr. Pamela Habibović"),      in accordance with the decision of the Board of Deans,      to be defended in public on #m("defense_date"),      at #m("defense_time")]
    }
    if names.len()>0{v(15pt);label([by],[door]);parbreak();names.join(", ")}
  })
  if has(m("supervisors")) or has(m("co_supervisors")) or has(m("committee_chair")) or has(m("committee")) or has(m("funding")){
    jump()
    set par(leading:4pt,spacing:5pt)
    for (name,key) in ((label([Supervisor(s):],[Promotor(en):]),"supervisors"),(label([Co-supervisor(s):],[Copromotor(en):]),"co_supervisors")){
      if has(m(key)){strong(name);parbreak();m(key);v(12pt)}
    }
    if has(m("committee_chair")) or has(m("committee")){
      strong(label([Assessment Committee],[Beoordelingscommissie]))
      if has(m("committee_chair")){parbreak();[Chair: #m("committee_chair")]}
      if has(m("committee")){parbreak();m("committee")}
    }
    if has(m("funding")){v(12pt);strong(label([Organizations that contributed to the doctoral research],[Ondersteunende organisaties]));parbreak();m("funding")}
  }
  set text(font:latin-serif,size:sz)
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
  part(label([Abstract],[Samenvatting]),s("abstract"))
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
    part([Summary],s("summary-en"))
    part([Samenvatting],s("summary-nl"))
    part(label([Impact paragraph],[Impactparagraaf]),s("impact"))
    part([Curriculum vitae],s("vita"))
  }
}
