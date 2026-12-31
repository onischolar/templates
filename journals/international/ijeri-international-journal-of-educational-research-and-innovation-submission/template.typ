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
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:top+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"normal")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:13.8pt,below:3pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()={
    for t in (meta.title,g("translated_title")).filter(has).dedup(){
      block(width:100%,above:3pt,below:13.8pt,sticky:true,align(left,strong(t)))
    }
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
    if parts.len()>0{heading(numbering:none,label);parts.join(parbreak())}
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
    sect(tr("Funding","Financiación"),safe("funding"))
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")}
    sect(tr("Conflicts of interest","Conflictos de intereses"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos"),safe("data-availability"))
    sect(tr("AI disclosure","Declaración de uso de IA"),safe("ai-declaration"))
  }
  let enote(f)=context{
    counter("ijeri-endnotes").step()
    context{
      let n=counter("ijeri-endnotes").get().first()
      [#metadata((n:n,loc:f.location(),body:f.body))<ijeri-endnote>#link(label("ijeri-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    let rows=query(<ijeri-endnote>).map(m=>m.value)
    if rows.len()>0 or available("notes"){
      heading(numbering:none,tr("Notes","Notas"))
      for e in rows{[#block(width:100%,[#super(str(e.n)) #e.body])#label("ijeri-note-"+str(e.n))]}
      s("notes")
    }
  }
  show footnote.entry:e=>context if not query(<ijeri-endnote>).any(m=>m.value.loc==e.note.location()){e}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let main()={
    counter(heading).update(0)
    {
      set heading(numbering:"1.1.1.")
      show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
      s("body")
    }
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas"),"table-legends")
    sect(tr("Appendix","Apéndice"),"appendix")
  }
  if mode=="title"{title();ident();declarations()}
  else if mode=="originality"{title();if named{sect(tr("Authorship and originality statement","Declaración de autoría y originalidad"),"originality")}else{block(tr("The signed statement is a named document.","La declaración firmada es un documento identificado."))}}
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario"));{show footnote:enote;s("supplement")};notes();refs()}
  else{
    title();ident();front()
    {show footnote:enote;main()}
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario"));{show footnote:enote;s("supplement")}}
      if named{sect(tr("Authorship and originality statement","Declaración de autoría y originalidad"),"originality")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado."))}
      if named and available("originality"){block(tr("The authorship and originality statement is supplied separately.","La declaración de autoría y originalidad se presenta por separado."))}
    }
    notes();refs()
  }
}
