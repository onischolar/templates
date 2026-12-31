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
  let lead=3.2pt
  let study=g("study_type",d:"quantitative")
  let letter=mode in ("title","originality")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:if study=="mixed" and not letter{595.3pt}else{481.95pt},height:if study=="mixed" and not letter{841.9pt}else{681.55pt},margin:if letter{(top:70.9pt,bottom:70.9pt,x:48.2pt)}else if study=="mixed"{(x:72pt,y:72pt)}else{(top:70.9pt,bottom:70.9pt,left:70.9pt,right:if study=="quantitative"{48.2pt}else{56.7pt})},header:context{if counter(page).get().first()>1{let n=counter(page).get().first();align(center,text(size:8pt,if calc.rem(n,2)==0{if named{authors.map(a=>a.name).join(", ")}else{[]}}else{meta.title}))}},footer:context{align(right,text(size:8pt,[RIE #counter(page).display("1")]))})
  set text(font:("Palatino Linotype",)+latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:if study=="quantitative"{21.3pt}else{14.2pt},all:true),justify:true)
  set heading(numbering:none)
  show heading:set text(font:("Gill Sans MT",)+latin-sans,size:10pt,weight:"bold",style:"normal")
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"normal")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:13.8pt,below:13.8pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    if c.kind==table{block(width:100%,sticky:true,align(left,[#c.supplement#if n!=none{[ #n]}#linebreak()#emph(c.body)]))}else if c.kind==image{block(width:100%,align(center,[#emph([#c.supplement#if n!=none{[ #n]}.]) #c.body]))}else{c}
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()={
    let vals=if es{(meta.title,g("title_en"))}else{(g("title_es"),meta.title)}
    for (i,v) in vals.filter(has).dedup().enumerate(){block(width:100%,below:8pt,sticky:true,align(center,text(font:("Gill Sans MT",)+latin-sans,size:14pt,weight:if i==0{"bold"}else{"regular"},v)))}
  }
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(a.name)
      let units=a.affiliation_list.map(u=>if not es and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
      for v in (units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block(v)}}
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
      heading(numbering:none,label);emph(parts.join(parbreak()))
      if current{for (k,l) in structured{if available(k){block([*#l:* #s(k)])}}}
    }
    let words=(g(kw),if meta.lang_code.starts-with(lang){meta.keywords_list.join("; ")}else{""}).filter(has).dedup()
    if words.len()>0{block(width:100%,above:6pt,[#kw-label: #words.join("; ")])}
  }
  let front()={
    abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave")
    abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)"),"author-contributions")}
    if named{sect(tr("Funding","Financiación"),"funding")}
    if named and (available("acknowledgements") or available("ai-declaration")){heading(numbering:none,tr("Acknowledgments","Agradecimientos"));s("acknowledgements");if available("ai-declaration"){block([#tr("AI disclosure","Declaración de uso de IA"): #s("ai-declaration")])}}
    sect(tr("Conflicts of interest","Conflictos de intereses"),safe("conflicts"))
    
    sect(tr("Data availability","Disponibilidad de datos"),safe("data-availability"))
    if not named and available("ai-declaration-blind"){heading(numbering:none,tr("Acknowledgments","Agradecimientos"));block([#tr("AI disclosure","Declaración de uso de IA"): #s("ai-declaration-blind")])}
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let flow(body)=if has(body){
    let consent=s(safe("consent"))
    let ethics=s(safe("ethics"))
    let ai=s(safe("ai-methods"))
    if not has(consent) and not has(ai) and not has(ethics){body}
    else{
      let parts=body.at("children",default:(body,))
      let proc=parts.position(x=>x.func()==heading and ("procedure","procedimiento").any(v=>lower(number-text(x.body)).contains(v)))
      let i=if proc!=none{proc}else{parts.position(x=>x.func()==heading and ("method","métod").any(v=>lower(number-text(x.body)).contains(v)))}
      let details={if has(ethics){block([#tr("Ethics","Ética"): #ethics])};if has(consent){block([#tr("Informed consent","Consentimiento informado"): #consent])};if has(ai){block([#tr("AI use in methods","Uso de IA en métodos"): #ai])}}
      if i==none{body;heading(numbering:none,tr("Methodological disclosures","Declaraciones metodológicas"));details}
      else{parts.slice(0,i+1).join();details;parts.slice(i+1).join()}
    }
  }
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")
    sect(tr("Appendix","Apéndice"),"appendix")
  }
  if mode=="title"{title();if named{ident();block([#tr("Study design","Modalidad del estudio"): #tr(if study=="quantitative"{"Quantitative"}else if study=="qualitative"{"Qualitative"}else{"Mixed"},if study=="quantitative"{"Cuantitativo"}else if study=="qualitative"{"Cualitativo"}else{"Mixto"})]);if has(g("word_count")){block([#tr("Word count","Extensión del artículo"): #g("word_count")])};declarations();sect(tr("Authorship responsibility and signatures","Declaración de responsabilidad y firmas"),"originality")}}
  else if mode=="originality"{title();if named{sect(tr("Authorship and originality statement","Declaración de autoría y originalidad"),"originality")}else{block(tr("The signed statement is a named document.","La declaración firmada es un documento identificado."))}}
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario"));s("supplement");refs()}
  else{
    title();ident();front()
    main()
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario"));s("supplement")}
      if named{sect(tr("Authorship and originality statement","Declaración de autoría y originalidad"),"originality")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado."))}
      if named and available("originality"){block(tr("The authorship and originality statement is supplied separately.","La declaración de autoría y originalidad se presenta por separado."))}
    }
    sect(tr("Notes","Notas"),"notes");refs()
  }
}
