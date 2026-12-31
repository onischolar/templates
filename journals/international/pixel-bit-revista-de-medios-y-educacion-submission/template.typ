#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let red=rgb("#a42035")
  let lead=3.55pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:70.85pt,bottom:53.85pt,left:76.55pt,right:76.55pt),
    footer:context{align(right,text(size:9pt,fill:red,[P. #counter(page).display("1")]))})
  set text(font:("Arial",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:(amount:21.25pt,all:true),justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set block(above:18pt,below:0pt)
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:6pt,justify:false)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(left,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)]))
  }
  show figure.where(kind:image):set align(center)
  show figure.where(kind:table):set align(left)
  set table(align:center+top,inset:4pt,stroke:(_,y)=>if y==0{(top:1pt,bottom:.5pt)}else{none})
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2.9pt,spacing:2.9pt)
  let brand()={
    block(width:100%,below:6pt,pdf.artifact(align(center,image("pixel-bit-logo.png",width:284.33pt,height:56.69pt))))
  }
  let title()={
    let main=meta.title
    let second=if es{g("title_en")}else{g("title_es")}
    if has(main){block(width:100%,above:18pt,below:0pt,sticky:true,align(center,text(size:16pt,weight:"bold",main)))}
    if has(second) and second!=main{block(width:100%,below:30pt,sticky:true,align(center,text(size:12pt,fill:red,second)))}
  }
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let native(a)=a.affiliation_list.map(u=>if not es and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
  let ident(compact:false)=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in authors{
      block(text(size:9pt,weight:"bold",a.name))
      let units=native(a)
      if compact{
        let info=(units.join("; "),a.at("email",default:""),a.at("orcid",default:"")).filter(has)
        if info.len()>0{block(text(size:7pt,info.join("; ")))}
      }else{
        for (l,v) in ((tr("Institution","Institución"),units.join("; ")),(tr("Department","Departamento"),a.at("department",default:"")),(tr("City and country","Ciudad y país"),a.at("location",default:"")),(tr("Professional address","Dirección profesional"),a.at("address",default:"")),(tr("Telephone","Teléfono"),a.at("phone",default:"")),("E-mail",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),(tr("Present address","Dirección actual"),a.at("present_address",default:"")),(tr("Professional details","Datos profesionales"),a.at("note",default:""))){
          if has(v){block([#l: #v])}
        }
        if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia"))}
      }
    }
    if not compact{sect(tr("Additional author details","Otros datos de autores"),"author-details");sect(tr("Correspondence","Correspondencia"),"contact-details");sect(tr("Author note","Nota de autoría"),"author-note")}
  }
  let abs-head(t)=block(width:100%,above:30pt,below:0pt,sticky:true,text(size:9pt,weight:"bold",fill:red,t))
  let abstract-part(lang,key,label)={
    let current=meta.lang_code.starts-with(lang)
    let parts=if current{("abstract",key).filter(available).map(s)}else{(key,).filter(available).map(s)}
    let structured=(("abstract-introduction",if lang=="es"{"Introducción"}else{"Introduction"}),("abstract-methods",if lang=="es"{"Metodología"}else{"Methodology"}),("abstract-results",if lang=="es"{"Resultados"}else{"Results"}),("abstract-discussion",if lang=="es"{"Discusión"}else{"Discussion"}))
    if parts.len()>0 or current and structured.any(p=>available(p.first())){
      abs-head(label)
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2.58pt,spacing:2.58pt)
      parts.join(parbreak())
      if current{for (k,l) in structured{if available(k){block([*#l:* #s(k)])}}}
    }
  }
  let fronts()={
    if es{abstract-part("es","abstract-es","RESUMEN");abstract-part("en","abstract-en","ABSTRACT")}
    else{abstract-part("en","abstract-en","ABSTRACT");abstract-part("es","abstract-es","RESUMEN")}
    let keys-es=(g("keywords_es"),if es{meta.keywords_list.join("; ")}else{""}).filter(has).dedup()
    let keys-en=(g("keywords_en"),if not es{meta.keywords_list.join("; ")}else{""}).filter(has).dedup()
    if keys-es.len()>0 or keys-en.len()>0{
      abs-head(tr("KEYWORDS · PALABRAS CLAVES","PALABRAS CLAVES · KEYWORDS"))
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:2.58pt,spacing:2.58pt)
      if es{if keys-es.len()>0{block(keys-es.join("; "))};if keys-en.len()>0{block(keys-en.join("; "))}}
      else{if keys-en.len()>0{block(keys-en.join("; "))};if keys-es.len()>0{block(keys-es.join("; "))}}
    }
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    sect(tr("Author contributions","Contribución de los autores"),safe("author-contributions"))
    if available(safe("funding")){sect(tr("Funding","Financiación"),safe("funding"))}
    else if not named and available("funding"){heading(numbering:none,tr("Funding","Financiación"));[XXXX]}
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")}
    sect(tr("Conflicts of interest","Conflictos de intereses"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos"),safe("data-availability"))
    sect(tr("AI disclosure","Declaración de uso de IA"),safe("ai-declaration"))
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3.23pt,spacing:3.23pt)
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:3.23pt,entry-spacing:3.23pt,hanging-indent:11.35pt)}else{s("bib_manual")}
  }
  let body()={
    counter(heading).update(0)
    {
      set heading(numbering:"1.1.")
      s("body")
    }
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")
    sect(tr("Appendix","Apéndice"),"appendix")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let contents=if p==none{f.body}else{p.body}
      let alts=graphic-alt(f.body).filter(has)
      pdf.artifact([#metadata((n:n,body:contents,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<pixel-art>])
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show figure.where(kind:table):f=>pdf.artifact([])
    show table:none
    show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    set heading(outlined:false,bookmarked:false)
    set math.equation(alt:"Equation")
    show math.equation:e=>pdf.artifact([])
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<pixel-source-note>])}
    body
  }
  show footnote.entry:e=>context if not query(<pixel-source-note>).any(m=>m.value==e.note.location()){e}
  let images()=context{
    for (i,x) in query(<pixel-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:tr([Figure],[Figura]),alt:x.alt)
      oni-figure(x.body,kind:image,caption:x.title)
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  show: if mode=="figures"{x=>x}else{oni-figures}
  if mode=="title"{title();heading(numbering:none,tr("Author information","Datos autores"));ident()}
  else if mode=="originality"{title();if named{sect(tr("Rights and commitments declaration","Cesión de derechos y compromisos"),"originality")}else{block(tr("The signed declaration identifies its authors.","La declaración firmada identifica a sus autores."))}}
  else if mode=="figures"{title();capture({s("body");s("figures");s("tables");s("appendix")});images();s("figure-legends")}
  else if mode=="supplement"{title();sect(tr("Supplementary material","Material complementario"),"supplement");refs()}
  else{
    brand();title();ident(compact:mode!="complete");fronts();body();declarations()
    if mode=="complete"{sect(tr("Supplementary material","Material complementario"),"supplement");if named{sect(tr("Rights and commitments declaration","Cesión de derechos y compromisos"),"originality")}}
    else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado."))}
      if named and available("originality"){block(tr("The signed declaration is supplied separately.","La declaración firmada se presenta por separado."))}
      if named and authors.len()>0{block(tr("Author information is supplied separately.","Los datos de autores se presentan por separado."))}
    }
    sect(tr("Notes","Notas"),"notes");refs()
  }
}
