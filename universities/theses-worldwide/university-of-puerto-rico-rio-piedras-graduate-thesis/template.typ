#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let person=if named{meta.authors.map(a=>a.name).first(default:"")}else{""}
  let es=meta.lang.starts-with("es")
  let t(en,sp)=if es{sp}else{en}
  let doctorate=m("document_kind")=="dissertation"
  let work=if doctorate{t([Dissertation],[Disertación])}else{t([Thesis],[Tesis])}
  let size=if m("font_size")=="10"{10pt}else if m("font_size")=="11"{11pt}else{12pt}
  let margin=(left:1.5in,right:1in,top:1in,bottom:1in)
  let next()=pagebreak(weak:true)
  let nodes(x)=if x==none{()}else if x.has("children"){x.children}else{(x,)}
  let contents=("abstract","dedication","acknowledgements","nomenclature","glossary","author-bio","body","bibliography","bib_manual","appendix").any(k=>has(s(k)))
  set document(title:meta.title,author:if has(person){(person,)}else{()},keywords:meta.keywords_list)
  set text(font:latin-serif,size:size,lang:if es{"es"}else{"en"},fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:size,spacing:size,first-line-indent:(amount:.5in,all:true))
  set page(paper:"us-letter",margin:margin,numbering:none,header:none,footer:none)
  show heading:set text(weight:"bold",size:size)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(width:100%,sticky:true,above:size*1.5,below:size)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show quote.where(block:true):set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  show footnote.entry:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  set figure(numbering:"1",gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show table.cell:set text(size:size)
  show table.cell:set par(leading:0pt,spacing:0pt,first-line-indent:0pt)
  let sub(title,body,listed:true)={
    next()
    heading(level:1,numbering:none,outlined:listed,title)
    body
  }
  let cover(x)=block(width:100%,{
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    align(center,x)
  })
  if contents{page(numbering:none,header:none,footer:none,[#v(1pt)])}
  page(numbering:none,header:none,footer:none,{
    cover({
      upper(meta.title)
      v(1.0in)
      if es{[#work presentada al]}else{[#work submitted to]}
      if has(m("program")){parbreak();m("program")}
      if has(m("faculty")){parbreak();m("faculty")}
      parbreak()
      t([University of Puerto Rico],[Universidad de Puerto Rico])
      parbreak()
      t([Río Piedras Campus],[Recinto de Río Piedras])
      if has(m("degree")){
        parbreak()
        t([in partial fulfillment of the requirements for the degree of],[como requisito parcial para obtener el grado de])
        parbreak()
        m("degree")
      }
      if has(person){
        v(.6in)
        t([By],[Por])
        parbreak()
        person
      }
      if named and has(m("year")){v(8pt);[© #t([All rights reserved],[Derechos reservados]), #m("year")]}
      if has(m("date")){v(.6in);m("date")}
    })
  })
  if contents{
    set page(numbering:"i",number-align:center+bottom,footer-descent:24pt,footer:context if counter(page).get().first()>1{align(center,numbering("i",counter(page).get().first()))})
    counter(page).update(1)
    if nodes(s("body")).any(x=>x.func()==heading) or has(s("appendix")){
      sub(t([Table of Contents],[Tabla de contenido]),{
        set par(leading:2pt,spacing:5pt,first-line-indent:0pt)
        outline(title:none,depth:4)
      },listed:false)
    }
    for (title,k) in ((t([List of Tables],[Lista de tablas]),table),(t([List of Figures],[Lista de figuras]),image)){
      context if query(figure.where(kind:k)).len()>0{
        sub(title,{set par(leading:2pt,spacing:5pt,first-line-indent:0pt);outline(title:none,target:figure.where(kind:k))})
      }
    }
    if has(s("nomenclature")){sub(t([List of Abbreviations],[Lista de abreviaturas]),s("nomenclature"))}
    if has(s("glossary")){sub(t([Glossary],[Glosario]),s("glossary"))}
    if named and (has(person) or has(m("advisor")) or has(m("committee"))){
      next()
      cover({
        upper(meta.title)
        v(.6in)
        upper(person)
        if has(m("prior_degrees")){for row in m("prior_degrees").split("\n"){parbreak();row}}
      })
      v(.6in)
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt)
      align(center,t([Approved #m("date") by the #work Committee:],[Aprobada el #m("date") por el Comité de #work:]))
      let sign(who,role)=if has(who){v(.4in);align(center,block(width:3.8in,{line(length:100%,stroke:.5pt);align(center,[#who \ #role])}))}
      sign(m("advisor"),t([Committee Director],[Director del Comité]))
      for member in m("committee").split("\n"){sign(member,t([Committee Member],[Miembro del Comité]))}
    }
    if has(s("abstract")){sub(t([Abstract],[Resumen]),s("abstract"))}
    if named and has(s("author-bio")){sub(t([Biographical Summary],[Resumen biográfico]),s("author-bio"))}
    if has(s("body")) or has(s("bibliography")) or has(s("bib_manual")) or has(s("appendix")) or has(s("dedication")) or has(s("acknowledgements")){
      next()
      page(numbering:none,header:none,footer:none,[#v(1pt)])
      page(numbering:none,header:none,footer:none,align(center+horizon,cover(upper(meta.title))))
      set page(numbering:"1",number-align:if m("pagination")=="top"{right+top}else{center+bottom},header:auto,footer:auto,header-ascent:24pt,footer-descent:24pt)
      counter(page).update(2)
      if named and has(s("dedication")){sub(t([Dedication],[Dedicatoria]),s("dedication"))}
      if named and has(s("acknowledgements")){sub(t([Acknowledgments],[Reconocimientos]),s("acknowledgements"))}
      set heading(numbering:"1.1",supplement:t([Chapter],[Capítulo]))
      show heading.where(level:1):h=>{next();block(width:100%,above:0pt,below:size,sticky:true,align(center,h))}
      {
        show heading.where(level:2):set heading(supplement:t([Section],[Sección]))
        s("body")
      }
      if has(s("bibliography")) or has(s("bib_manual")){
        sub(t([References],[Referencias]),{
          set par(first-line-indent:0pt,leading:0pt,spacing:size)
          if has(s("bibliography")){render-bib(s("bibliography"),size:size,hanging-indent:.5in,leading:0pt,entry-spacing:size)}else{s("bib_manual")}
        })
      }
      if has(s("appendix")){
        next()
        counter(heading).update(0)
        set heading(numbering:"A.1",supplement:t([Appendix],[Apéndice]))
        show heading.where(level:1):h=>context{
          next()
          block(width:100%,above:0pt,below:size,sticky:true,align(center,strong([#t([Appendix],[Apéndice]) #numbering("A",counter(heading).at(h.location()).first()): #h.body])))
        }
        if not nodes(s("appendix")).any(x=>x.func()==heading and x.depth==1){heading(level:1,t([Supplementary material],[Material complementario]))}
        s("appendix")
      }
    }
  }
}
