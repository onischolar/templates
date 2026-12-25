#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let author=if named{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=g("degree",d:"magistrale")
  let phd=degree=="dottorato"
  let lm64=degree=="magistrale" and g("body_format",d:"humanities")=="lm64"
  let pitch=20.7pt
  let lead=pitch - 12pt
  set document(title:meta.title,author:if named{meta.authors.map(a=>a.name)}else{()})
  set text(font:latin-serif,lang:"it",size:12pt,top-edge:1em,bottom-edge:0pt,fill:black)
  set page(paper:"a4",margin:if phd{20mm}else{10mm},numbering:none)
  set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  let centerline(c,sz:12pt)=block(width:100%,align(center,text(size:sz,c)))
  let label-line(label,value)=if has(value){grid(columns:(auto,1fr),column-gutter:4pt,align:left+top,[#label],[#value])}
  let logo=s("cover-logo")
  let mark()=if has(logo){
    show figure:set figure(outlined:false,numbering:none)
    show figure: it=>it.body
    logo
  }else{text(size:14pt,font:latin-serif,[Università degli Studi di Firenze])}
  if phd{
    align(left,mark())
    v(.55fr)
    if has(g("department")){centerline(g("department"),sz:14pt)}
    centerline([Corso di Dottorato di Ricerca in],sz:14pt)
    centerline(emph(g("programme")),sz:16pt)
    v(8pt)
    if has(g("curriculum")){centerline([Curriculum: #g("curriculum")],sz:11pt)}
    if has(g("cycle")){centerline([CICLO #g("cycle")],sz:11pt)}
    v(.25fr)
    centerline([TITOLO TESI],sz:11pt)
    v(.35fr)
    centerline(meta.title,sz:14pt)
    v(.7fr)
    if has(g("sector")){
      centerline([Settore Scientifico Disciplinare],sz:11pt)
      centerline(g("sector"),sz:11pt)
    }
    v(.45fr)
    if named{
      label-line("Dottorando/a:",author)
      v(24pt)
      label-line("Coordinatore:",g("coordinator"))
      v(12pt)
      label-line("Supervisore:",g("supervisor"))
      v(12pt)
      label-line("Co-Supervisore:",g("co_supervisor"))
    }
    v(.4fr)
    if has(g("academic_year")){
      centerline([Anno Accademico])
      v(10pt)
      centerline(g("academic_year"))
    }
    v(20pt)
    pagebreak()
    // The official doctoral facsimile reserves a blank verso.
    pagebreak()
    // The ordinary doctoral cover includes the rights notice on its third page.
    v(1fr)
    centerline(emph([Salvo eventuali più ampie autorizzazioni dell’autore, la tesi può essere liberamente consultata e può essere effettuato il salvataggio e la stampa di una copia per fini strettamente personali di studio, di ricerca e di insegnamento, con espresso divieto di qualunque utilizzo direttamente o indirettamente commerciale. Ogni altro diritto sul materiale è riservato.]),sz:11pt)
  }else{
    grid(columns:(1fr,1fr),gutter:18pt,align:left+top,
      mark(),
      align(right,{
        text(font:latin-sans,weight:"bold",size:14pt,fill:rgb("#808080"))[Scuola di #linebreak() Studi Umanistici #linebreak() e della Formazione]
        v(12pt)
        if degree=="magistrale"{[Corso di Laurea Magistrale in]}else{[Corso di Laurea in]}
        if has(g("programme")){linebreak();g("programme")}
      }))
    v(.75fr)
    pad(left:32mm,right:10mm,block(width:100%,text(font:latin-sans,weight:"bold",size:36pt,meta.title)))
    v(1.25fr)
    pad(left:32mm,right:10mm,{
      if named{
        if has(g("supervisor")){
          text(font:latin-sans,size:14pt,weight:"bold")[Relatore]
          linebreak()
          text(size:16pt,g("supervisor"))
          v(14pt)
        }
        if has(author){
          text(font:latin-sans,size:14pt,weight:"bold")[Candidato]
          linebreak()
          text(size:16pt,author)
        }
      }
    })
    v(.4fr)
    if has(g("academic_year")){pad(left:32mm,text(size:14pt,[Anno Accademico #g("academic_year")]))}
  }
  pagebreak(weak:true)
  set page(margin:25mm,numbering:if lm64{"i"}else{"1"},number-align:if lm64{right+bottom}else{center+bottom},footer-descent:1em)
  counter(page).update(1)
  set par(justify:true,first-line-indent:5mm,leading:lead,spacing:lead)
  set heading(numbering:"1.1.")
  show heading:set text(size:if lm64{11pt}else{14pt},weight:if lm64{"regular"}else{"bold"},style:if lm64{"italic"}else{"normal"})
  show heading.where(level:1):set text(size:if lm64{14pt}else{16pt})
  show heading.where(level:2):set text(size:if lm64{12pt}else{14pt})
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:if lm64{lead}else{lead - 2pt},below:lead)
  show heading.where(level:1): h=>{
    if h.numbering!=none{pagebreak(weak:true)}
    h
  }
  show figure:set block(above:if lm64{lead}else{lead - 2pt},below:lead)
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tabella],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set align(center)
  set math.equation(numbering:"(1)",supplement:[Equazione],number-align:right)
  set table(align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show quote.where(block:true):set block(inset:(left:12.5mm))
  let section(t,c,listed:false,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if c.has("children"){c.children}else{(c,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      c
    }
  }
  context if query(heading.where(outlined:true)).len()>0{section([Indice],outline(title:none,depth:4))}
  if named and has(s("dedication")){pagebreak(weak:true);s("dedication")}
  if has(s("abstract")){section([Riassunto],s("abstract"))}
  if has(s("abstract-en")){section([Abstract],s("abstract-en"))}
  if g("figure_list",d:"no")=="yes"{
    context if query(figure.where(kind:image,outlined:true)).len()>0{section([Indice delle figure],outline(title:none,target:figure.where(kind:image)),listed:true)}
    context if query(figure.where(kind:table,outlined:true)).len()>0{section([Indice delle tabelle],outline(title:none,target:figure.where(kind:table)),listed:true)}
  }
  if named and has(s("acknowledgements")){section([Ringraziamenti],s("acknowledgements"),listed:true)}
  if has(s("introduction")){section([Introduzione],s("introduction"),listed:true,owned-heading:true)}
  if lm64{
    pagebreak(weak:true)
  }
  set page(numbering:"1")
  if lm64{
    counter(page).update(1)
  }
  s("body")
  if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1)[Appendice]}
    a
  }
  if has(s("bibliography")){section([Bibliografia],render-bib(s("bibliography"),size:12pt,leading:4pt),listed:true)}
}
