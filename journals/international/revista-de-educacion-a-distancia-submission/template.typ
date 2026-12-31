#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  let journal-header()=block(width:100%,text(size:11pt,[RED. Revista de Educación a Distancia. #linebreak()  #text("https://revistas.um.es/red")]))
  set page(paper:"a4",margin:(x:3cm,y:2.5cm),header:context{
    if counter(page).get().first()>1{journal-header();line(length:100%,stroke:.5pt)}
  },footer:context{
    if counter(page).get().first()==1{line(length:100%,stroke:.5pt);journal-header()}
    else{line(length:100%,stroke:.5pt);block(width:100%,text(size:11pt,[#if has(g("running_title")){g("running_title")}else{meta.title}#if authors.len()>0{[. #authors.map(a=>a.name).join(", ")]}. #tr("Page","Página") #counter(page).display() #tr("of","de") #counter(page).final().first()]))}
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:14pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading:set par(first-line-indent:0pt,justify:true)
  show heading:set block(width:100%,above:13.8pt,below:3pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(left,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)]))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()={
    let vals=if es{(meta.title,g("title_en"))}else{(g("title_es"),meta.title)}
    for (i,v) in vals.filter(has).dedup().enumerate(){block(width:100%,below:13.8pt,sticky:true,align(center,text(size:if i==0{16pt}else{14pt},weight:"bold",v)))}
  }
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(width:100%,align(center,text(size:10pt,a.name)))
      let units=a.affiliation_list.map(u=>if not es and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
      for v in (units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block(width:100%,align(center,text(size:9pt,v))) }}
      if has(a.at("present_address",default:"")){block([#tr("Present address","Dirección actual"): #a.present_address])}
      if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia"))}
    }
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Author note","Nota de autoría"),"author-note")
  }
  let abstract-part(lang,key,label,kw,kw-label)={
    let parts=if meta.lang_code.starts-with(lang){("abstract",key).filter(available).map(s)}else{(key,).filter(available).map(s)}
    let current=meta.lang_code.starts-with(lang)
    let structured=(("abstract-introduction",if lang=="es"{"Introducción"}else{"Introduction"}),("abstract-methods",if lang=="es"{"Metodología"}else{"Methodology"}),("abstract-results",if lang=="es"{"Resultados"}else{"Results"}),("abstract-discussion",if lang=="es"{"Discusión"}else{"Discussion"}),("abstract-conclusion",if lang=="es"{"Conclusiones"}else{"Conclusions"}))
    if parts.len()>0 or current and structured.any(p=>available(p.first())){
      block(width:100%,inset:(x:1cm),text(size:11pt,[#strong(label)#linebreak()#parts.join([ ])#if current{for (k,l) in structured{if available(k){[ *#l:* #s(k)]}}}]))
    }
    let words=(g(kw),if meta.lang_code.starts-with(lang){meta.keywords_list.join("; ")}else{""}).filter(has).dedup()
    if words.len()>0{block(width:100%,inset:(x:1cm),above:6pt,text(size:11pt,[#strong(kw-label): #words.join("; ")]))}
  }
  let front()={
    abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave")
    abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")}
    if has(g("completion_date")){block(width:100%,align(right,[#tr("Manuscript completed","Fecha de finalización"): #g("completion_date")]))}
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)"),"author-contributions")}
    if named{sect(tr("Funding","Financiación"),"funding")}
    sect(tr("Authors’ declaration on the use of LLMs","Declaración de las personas autoras sobre el uso de LLM"),safe("ai-declaration"))
    sect(tr("Conflicts of interest","Conflictos de intereses"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos"),safe("data-availability"))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:6pt,hanging-indent:17pt)}else{s("bib_manual")}
  }
  let flow(body)=if has(body){
    let consent=s(safe("consent"))
    let ai=s(safe("ai-methods"))
    if not has(consent) and not has(ai){body}
    else{
      let parts=body.at("children",default:(body,))
      let i=parts.position(x=>x.func()==heading and ("method","métod").any(v=>lower(number-text(x.body)).contains(v)))
      let details={if has(consent){block([#tr("Informed consent","Consentimiento informado"): #consent])};if has(ai){block([#tr("AI use in methods","Uso de IA en métodos"): #ai])}}
      if i==none{body;heading(numbering:none,tr("Methodological disclosures","Declaraciones metodológicas"));details}
      else{parts.slice(0,i+1).join();details;parts.slice(i+1).join()}
    }
  }
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")
    if available("appendix"){heading(numbering:none,tr("Appendix","Anexo"));s("appendix")}
  }
  if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario"));s("supplement");refs()}
  else{
    title();ident();front()
    main()
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario"));s("supplement")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado."))}
    }
    sect(tr("Notes","Notas"),"notes");refs()
  }
}
