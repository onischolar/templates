#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let spanish=m("manuscript_language",default:"es")=="es"
  let tr(es,en)=if spanish{es}else{en}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:if spanish{"es"}else{"en"},region:if spanish{"ES"}else{"GB"},top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()={
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    if has(m("alternate_title")){block(width:100%,sticky:true,text(lang:if spanish{"en"}else{"es"},m("alternate_title")))}
  }
  let sig()=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
        #if has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
      ]).join([, ])
      if has(s("present-addresses")){footnote(s("present-addresses"))}
      parbreak()
    }
    for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
    for a in authors{if has(a.at("email",default:"")){field([#a.name:],a.email)}}
    let c=authors.filter(a=>a.at("corresponding",default:false))
    if c.len()==0{c=authors.slice(0,calc.min(1,authors.len()))}
    for a in c{field(tr([Autor de correspondencia:],[Corresponding author:]),a.name);field(tr([Correo electrónico:],[Email:]),a.at("email",default:""))}
    field(tr([Dirección postal:],[Postal address:]),m("correspondence_address"))
    field(tr([Teléfono:],[Telephone:]),m("correspondence_phone"))
    field([Fax:],m("correspondence_fax"))
  }
  let title-decl(k,label,status:none,none-text:none)={
    let v=safe(k)
    if has(v){heading(numbering:none,label);v;parbreak()}
    else if named{
      heading(numbering:none,label)
      if status!=none and m(status)=="none" and none-text!=none{none-text;parbreak()}
    }
  }
  let details()={
    title();sig()
    if named{part("author-note",tr([Notas de los autores],[Author notes]))}
    title-decl("ethics",tr([Consideraciones éticas],[Ethical considerations]),status:"ethics_status",none-text:tr([No procede.],[Not applicable.]))
    title-decl("consent",tr([Consentimiento informado],[Informed consent]),status:"consent_status",none-text:tr([No procede.],[Not applicable.]))
    title-decl("funding",tr([Financiación],[Funding]),status:"funding_status",none-text:tr([Sin financiación.],[No funding.]))
    title-decl("conflict-of-interest",tr([Conflicto de intereses],[Conflict of interest]),status:"conflict_status",none-text:tr([Ninguno.],[None.]))
    title-decl("ai-title-declaration",tr([Uso de la inteligencia artificial],[Use of artificial intelligence]),status:"ai_status",none-text:tr([No se ha utilizado.],[Not used.]))
    title-decl("author-contributions",tr([Autorías],[Author contributions]))
    if named{part("acknowledgements",tr([Agradecimientos],[Acknowledgments]))}
  }
  let abs()={
    let parts=(("abstract-introduction",tr([Introducción],[Introduction])),("abstract-methods",tr([Métodos],[Methods])),("abstract-results",tr([Resultados],[Results])),("abstract-conclusions",tr([Conclusiones],[Conclusions])))
    if has(s("abstract")) or parts.any(p=>has(s(p.first()))) or has(s("trial-registration")){
      heading(numbering:none,tr([Resumen],[Abstract]))
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}
      field(tr([Registro del ensayo clínico:],[Clinical trial registration:]),s("trial-registration"))
    }
    if meta.keywords_list.len()>0{field(tr([Palabras clave:],[Keywords:]),meta.keywords_list.join("; "))}
    if has(s("abstract-translation")){
      heading(numbering:none,tr([Abstract],[Resumen]))
      text(lang:if spanish{"en"}else{"es"},s("abstract-translation"));parbreak()
    }
    if has(s("abbreviations")){footnote(s("abbreviations"))}
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("material y métodos","material y método","métodos","metodología","methods","materials and methods","methodology"))
    let ai()=if has(safe("ai-research-disclosure")){heading(level:2,numbering:none,tr([Uso de inteligencia artificial en la investigación],[Use of artificial intelligence in the research]));safe("ai-research-disclosure");parbreak()}
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,end).join();ai();nodes.slice(end).join()
    }else{doc;parbreak();ai()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,tr([Bibliografía],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let supp()={title();heading(numbering:none,tr([Material suplementario],[Supplementary material]));s("supplementary")}
  let highlights()=if has(s("highlights")){
    heading(numbering:none,tr([Puntos destacados],[Highlights]))
    let v=s("highlights")
    if v.at("children",default:(v,)).any(e=>e.func()==list){v}else{list(v)}
  }
  if mode=="author-details"{details()}
  else if mode=="highlights"{highlights()}
  else if mode=="graphical-abstract"{
    set page(width:13cm,height:5cm,margin:2mm,numbering:none)
    set figure(numbering:none)
    set image(width:12.6cm,height:4.6cm,fit:"contain")
    show figure.where(kind:image): f=>{
      let v=oni-parts(f)
      if v==none{f.body}else{v.body}
    }
    s("graphical-abstract")
  }
  else if mode=="supplement"{supp()}
  else{
    if named or mode=="complete"{
      details()
      if has(meta.title) and (has(s("body")) or has(s("abstract")) or has(s("abstract-introduction")) or has(s("abstract-methods"))){pagebreak(weak:true)}
    }else{title()}
    if not named{
      for (k,l) in (("ethics",tr([Consideraciones éticas],[Ethical considerations])),("consent",tr([Consentimiento informado],[Informed consent])),("funding",tr([Financiación],[Funding])),("conflict-of-interest",tr([Conflicto de intereses],[Conflict of interest])),("ai-title-declaration",tr([Uso de inteligencia artificial],[Use of artificial intelligence])),("author-contributions",tr([Autorías],[Author contributions]))){
        if mode!="complete" and has(safe(k)){heading(numbering:none,l);safe(k);parbreak()}
      }
    }
    abs();body()
    if not named and has(safe("acknowledgements")){heading(numbering:none,tr([Agradecimientos],[Acknowledgments]));safe("acknowledgements");parbreak()}
    if has(safe("data-availability")){heading(numbering:none,tr([Disponibilidad de datos],[Data availability]));safe("data-availability");parbreak()}
    if has(s("appendix")){heading(numbering:none,tr([Apéndice],[Appendix]));counter(heading).update(0);set heading(supplement:tr([Apéndice],[Appendix]),numbering:"A.1");s("appendix")}
    if has(safe("ai-disclosure")){heading(numbering:none,tr([Declaración de la IA Generativa y las tecnologías asistidas por IA en el proceso de escritura],[Declaration of generative AI and AI-assisted technologies in the writing process]));safe("ai-disclosure");parbreak()}
    refs()
    s("tables");s("figures");part("figure-legends",tr([Leyendas de las figuras],[Figure legends]))
    if mode=="complete"{
      if has(s("highlights")){pagebreak(weak:true);highlights()}
      if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none,tr([Resumen gráfico],[Graphical abstract]));s("graphical-abstract")}
      if has(s("supplementary")){pagebreak(weak:true);supp()}
    }else{
      if has(s("highlights")){tr([Los puntos destacados se presentan por separado.],[Highlights are supplied separately.]);parbreak()}
      if has(s("graphical-abstract")){tr([El resumen gráfico se presenta por separado.],[The graphical abstract is supplied separately.]);parbreak()}
      if has(s("supplementary")){tr([El material suplementario se presenta por separado.],[Supporting information is supplied separately.]);parbreak()}
    }
  }
}
