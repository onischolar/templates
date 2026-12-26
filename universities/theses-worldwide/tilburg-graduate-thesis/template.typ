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
  let lead=3pt
  let gap=8pt
  let jump()=pagebreak(weak:true)
  set document(title:if has(m("title")){m("title")}else{"Tilburg University Thesis"},author:names)
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-sans,size:sz,lang:if nl{"nl"}else{"en"},region:if nl{"NL"}else{"GB"},fill:black,top-edge:1em,bottom-edge:0pt)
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
    set text(font:latin-sans,size:12pt,lang:"nl")
    set par(leading:3pt,spacing:6pt)
    v(34mm)
    if has(m("title")){m("title")}
    if has(m("subtitle")){parbreak();m("subtitle")}
    v(24mm)
    [Proefschrift ter verkrijging van de graad van doctor aan Tilburg University    op gezag van de rector magnificus, #m("rector",d:"prof. dr. W.B.H.J. van de Donk"), in het    openbaar te verdedigen ten overstaan van een door het college voor promoties    aangewezen commissie in de #m("defense_location",d:"Aula")    van de Universiteit op #m("defense_date") om #m("defense_time") uur]
    v(8pt)
    [door]
    if names.len()>0{parbreak();names.join(", ")}
    if has(m("birthplace")){parbreak();[geboren te #m("birthplace")]}
  })
  if has(m("supervisors")) or has(m("co_supervisors")) or has(m("committee")) or has(m("funding")) or has(m("isbn")) or has(m("printer")) or has(s("copyright-statement")){
    jump()
    set text(font:latin-sans,lang:"nl")
    for (name,key) in (([Promotor(es):],"supervisors"),([Copromotor(es):],"co_supervisors"),([Promotiecommissie:],"committee")){
      if has(m(key)){name;parbreak();m(key);v(12pt)}
    }
    v(1fr)
    if has(m("funding")){m("funding");v(10mm)}
    if has(m("isbn")){[ISBN #m("isbn")];parbreak()}
    if has(m("printer")){[Naam drukkerij #m("printer")];parbreak()}
    if has(s("copyright-statement")){s("copyright-statement")}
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
    if has(s("summary-en")){
      jump()
      front-title([Scientific summary])
      if has(m("title_en")){strong(m("title_en"));parbreak()}
      s("summary-en")
    }
    part([Wetenschappelijke samenvatting],s("summary-nl"))
    part([Citizens’ summary],s("citizens-summary-en"))
    part([Publiekssamenvatting],s("citizens-summary-nl"))
  }
}
