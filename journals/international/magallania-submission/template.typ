#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"es",top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:(amount:.5in,all:true),justify:false,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"regular")
  show heading:set block(width:100%,above:18pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):it=>block(width:100%,if it.numbering==none{upper(it.body)}else{context [#counter(heading).display(it.numbering) #upper(it.body)]})
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(font:("Arial",)+latin-sans)
  show heading.where(level:4):it=>block(width:100%,underline(it.body))
  show quote.where(block:true):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(indent:.3in)
  show footnote.entry:e=>context{if not query(<magallania-source-note>).any(m=>m.value==e.note.location()){e}}
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()={
    block(width:100%,above:0pt,below:lead,sticky:true,strong(meta.title))
    if has(g("title_en")){block(width:100%,below:lead,sticky:true,emph(g("title_en")))}
  }
  let authors()=if named and people.len()>0{
    set par(first-line-indent:0pt)
    let items=people.map(a=>{
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
      let id= a.at("orcid",default:"")
      let contacts=("department","address","location","email").map(k=>a.at(k,default:"")).filter(has)
      let details=(if has(id){(id,)}else{()})+units+contacts
      [#a.name#if details.len()>0{footnote(details.join(", "))}]
    })
    block(width:100%,below:lead,items.join(", ",last:" y "))
    section("Fuentes de financiamiento","funding")
    section("Declaración de autoría (CRediT)","author-contributions")
    section("Contacto","contact-details")
    section("Dirección actual","present-address")
  }
  let abstract-section(t,k)=if present(k){block(width:100%,above:12pt,below:lead,sticky:true,strong(t));s(k);parbreak()}
  let opening()={
    abstract-section("Resumen","abstract")
    if meta.keywords_list.len()>0{block(width:100%,below:lead,[#strong[Palabras clave:] #meta.keywords_list.join(", ")])}
    abstract-section("Abstract","abstract-en")
    if has(g("keywords_en")){block(width:100%,below:lead,[#strong[Key words:] #g("keywords_en")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,if g("bibliography_heading")=="fuentes"{[FUENTES DE CONSULTA]}else{[BIBLIOGRAFÍA]})
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(numbering:(..n)=>[#"Anexo" #numbering("A.1",..n.pos())])
    s("appendix")
  }
  let capture(body)={
    show figure:f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},alt:f.at("alt",default:none)))<magallania-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,alt:none))<magallania-art>])
    show text:none
    show raw:none
    show ref:none
    show quote:q=>q.body
    show line:none
    show heading:none
    show math.equation:none
    show list:none
    show enum:none
    show parbreak:none
    show pagebreak:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<magallania-source-note>])}
    pdf.artifact(body)
  }
  let graphics()={s("body");s("figures");s("tables");appendix()}
  let deferred(kind,caption-only:false)=context{
    let rows=query(<magallania-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if i>0 and not caption-only{pagebreak(weak:true)}
      let label=if kind==image{[Fig.]}else{[Tabla]}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#strong[#label #r.n.] #if r.title!=none{r.title}])}
      if caption-only{if has(caption){caption}}
      else if kind==table{if has(caption){caption};r.body}
      else{
        set figure(supplement:label,numbering:_=>r.n,alt:if r.alt!=none{r.alt}else{if has(r.title){number-text(r.title)}})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
    }
  }
  if mode=="supplement"{title();section("Material suplementario","supplement");if present("supplement"){refs()}}
  else if mode in ("figures","tables","captions"){
    title()
    capture(graphics())
    deferred(if mode=="tables"{table}else{image},caption-only:mode=="captions")
    if mode=="tables"{section("Títulos de tablas","table-legends")}else{section("Epígrafes","figure-legends")}
    if mode=="captions"{deferred(table,caption-only:true);section("Títulos de tablas","table-legends")}
  }else{
    title()
    authors()
    opening()
    graphics()
    if named{section("Agradecimientos","acknowledgements");section("Conflictos de interés","conflicts")}
    let safe(k)=if named{k}else{k+"-blind"}
    section("Ética",safe("ethics"))
    section("Declaración de uso de IA",safe("ai-declaration"))
    section("Disponibilidad de datos",safe("data-availability"))
    section("Fuentes documentales","archives")
    refs()
    section("Epígrafes","figure-legends")
    section("Títulos de tablas","table-legends")
    if present("supplement"){if mode=="complete"{section("Material suplementario","supplement")}else{block([El material suplementario se presenta en un archivo aparte.])}}
  }
}
