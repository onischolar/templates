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
  let lead=2.9pt
  let orange=rgb("#e36c0a")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:3cm,left:3cm,right:3cm,bottom:2.5cm),numbering:none,header:none,footer:none)
  set text(font:("Candara",)+latin-sans,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold",style:"normal",fill:orange)
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"normal")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:24.2pt,below:6pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set text(size:10pt,style:"italic")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:6pt)
  show figure.caption:c=>context{block(width:100%,sticky:c.position==top,align(center,[#c.supplement#if c.numbering!=none{[ #c.counter.display(c.numbering)]}. #c.body]))}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title(t)=if has(t){block(width:100%,above:6pt,below:12pt,sticky:true,align(left,text(size:16pt,weight:"regular",t)))}
  let primary=if es{meta.title}else if has(g("title_es")){g("title_es")}else{meta.title}
  let translated=if es{g("title_en")}else if has(g("title_es")){meta.title}else{""}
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
    if parts.len()>0{
      heading(numbering:none,label)
      set text(size:10pt)
      set par(leading:2.65pt,spacing:8.65pt,first-line-indent:0pt,justify:true)
      parts.join(parbreak())
    }
    let words=(g(kw),if meta.lang_code.starts-with(lang){meta.keywords_list.join("; ")}else{""}).filter(has).dedup()
    if words.len()>0{block(width:100%,above:6pt,[*#kw-label*]);block(words.join("; "))}
  }
  let front()={
    abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave")
    if translated!=primary{title(translated)}
    abstract-part("en","abstract-en","Abstract","keywords_en","Key words")
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)"),"author-contributions")}
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")}
    sect(tr("Conflicts of interest","Conflictos de intereses"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos"),safe("data-availability"))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let main()={
    s("body");s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")

  }
  if mode=="supplement"{title(primary);sect(tr("Supplementary material","Material complementario"),"supplement");refs()}
  else{
    title(primary);ident()
    if named{sect(tr("Project funding","Financiación del proyecto"),"funding")}
    front();main();declarations();sect(tr("Notes","Notas"),"notes");refs()
    sect(tr("AI note","Nota sobre IA"),safe("ai-declaration"))
    sect(tr("Appendix","Anexos"),"appendix")
    if mode=="complete"{sect(tr("Supplementary material","Material complementario"),"supplement")}
    else if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado."))}
  }
}
