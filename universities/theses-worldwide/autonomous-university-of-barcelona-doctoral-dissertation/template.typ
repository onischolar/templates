#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let val(k)={
    let x=meta.at(k,default:"")
    if x==none {""} else {x}
  }
  let lang=meta.at("lang_code",default:"es")
  let tr(ca,es,en)=if lang=="ca" {ca} else if lang=="en" {en} else {es}
  let named=not meta.is_blind
  let authors=if named {meta.authors.map(a=>a.name).filter(a=>a!="")} else {()}
  let work=("abstract","summary-ca","summary-es","summary-en","dedication","acknowledgements","abbreviations","body","bibliography","appendix","publications","manuscripts").any(has)
  let compendium=val("form")=="compendium"
  let lead=6pt
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above {p.words;p.captions;v(4pt);p.body} else {p.body;p.captions}
    if p.note!=none {block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })
  set document(title:if meta.title in (none,[], "") {tr([Tesi doctoral],[Tesis doctoral],[Doctoral thesis])} else {meta.title},author:authors)
  set page(paper:"a4",margin:(top:30mm,left:30mm,right:25mm,bottom:25mm),numbering:none)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:18pt,first-line-indent:0pt)
  {
    align(center,{
      set par(justify:false,leading:6pt,spacing:6pt)
      v(12pt)
      text(size:20pt,weight:"bold")[Universitat Autònoma de Barcelona]
      v(25pt)
      if val("program")!="" {
        [#tr([Programa de Doctorat en],[Programa de Doctorado en],[Doctoral Programme in]) #val("program")]
        parbreak()
      }
      if val("department")!="" {val("department");parbreak()}
      if val("faculty")!="" {val("faculty")}
      v(78pt)
      text(size:24pt,weight:"bold",meta.title)
      if val("subtitle")!="" {parbreak();text(size:16pt,val("subtitle"))}
      v(30pt)
      text(size:14pt,weight:"bold",tr([Tesi doctoral],[Tesis doctoral],[Doctoral thesis]))
      if val("volume")!="" {parbreak();[#tr([Volum],[Volumen],[Volume]) #val("volume")]}
      if authors.len()>0 {
        v(22pt)
        text(size:14pt,weight:"bold",authors.join(", "))
      }
      if named and val("supervisor")!="" {
        v(34pt)
        strong(tr([Direcció de la tesi],[Dirección de la tesis],[Thesis Supervisors]))
        for person in val("supervisor").split("\n").filter(x=>x!="") {parbreak();person}
      }
      if named and val("tutor")!="" {
        v(14pt)
        strong(tr([Tutoria acadèmica],[Tutoría académica],[Academic Tutor]))
        parbreak()
        val("tutor")
      }
      if val("year")!="" {
        v(35pt)
        [Barcelona, #val("year")]
      }
    })
  }
  if work {
    pagebreak(weak:true)
    if named and has("dedication") {s("dedication");pagebreak(weak:true)}
    set page(numbering:"1",footer:context align(center,counter(page).display()),footer-descent:12.5mm)
    set heading(numbering:"1.1.",supplement:tr([Capítol],[Capítulo],[Chapter]))
    show heading:set text(weight:"bold")
    show heading:set par(justify:false,first-line-indent:0pt)
    show heading:set block(above:lead,below:lead)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:2):set text(size:12pt)
    show heading.where(level:3):set text(size:12pt,style:"italic")
    let front(k,label)=if has(k) {heading(level:1,numbering:none,label);s(k);pagebreak(weak:true)}
    if named {front("acknowledgements",tr([Agraïments],[Agradecimientos],[Acknowledgements]))}
    front("abstract",tr([Resum],[Resumen],[Abstract]))
    front("summary-ca",[Resum])
    front("summary-es",[Resumen])
    front("summary-en",[Abstract])
    context if has("body") and query(heading.where(outlined:true)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Sumari],[Índice],[Table of Contents]))
      outline(title:none,depth:3,indent:12pt)
      pagebreak(weak:true)
    }
    front("abbreviations",tr([Llista d'abreviatures],[Lista de abreviaturas],[List of Abbreviations]))
    context if has("body") and query(figure.where(kind:image)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Índex de figures],[Índice de figuras],[List of Figures]))
      outline(target:figure.where(kind:image),title:none)
      pagebreak(weak:true)
    }
    context if has("body") and query(figure.where(kind:table)).len()>0 {
      heading(level:1,numbering:none,outlined:false,tr([Índex de taules],[Índice de tablas],[List of Tables]))
      outline(target:figure.where(kind:table),title:none)
      pagebreak(weak:true)
    }
    if compendium {front("publications",tr([Llista de publicacions],[Lista de publicaciones],[List of Publications]))}
    show heading.where(level:1):h=>{
      pagebreak(weak:true)
      if h.numbering!=none {
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      h
    }
    set figure(numbering:n=>[#counter(heading).get().first().#n],gap:5pt)
    show figure:set block(above:lead,below:lead)
    show figure.where(kind:table):set figure(supplement:tr([Taula],[Tabla],[Table]))
    show figure.where(kind:image):set figure(supplement:tr([Figura],[Figura],[Figure]))
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.caption:set text(size:9pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:0pt)
    show figure.caption:set block(width:100%,sticky:true)
    set table(inset:3pt,align:left+top)
    show table.cell:set text(size:10pt)
    show footnote.entry:set text(size:9pt)
    show footnote.entry:set par(leading:0pt,first-line-indent:0pt)
    set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],number-align:right)
    if has("body") {s("body")}
    if not compendium and has("publications") {heading(level:1,numbering:none,tr([Llista de publicacions],[Lista de publicaciones],[List of Publications]));s("publications")}
    if has("bibliography") {
      heading(level:1,numbering:none,tr([Bibliografia],[Bibliografía],[Bibliography]))
      render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:18pt)
    }
    if has("appendix") or has("manuscripts") {
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:tr([Annex],[Anexo],[Appendix]))
      set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      if has("appendix") {s("appendix")}
      if has("manuscripts") {heading(level:1,tr([Publicacions],[Publicaciones],[Publications]));s("manuscripts")}
    }
  }
}
