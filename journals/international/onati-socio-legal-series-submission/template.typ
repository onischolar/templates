#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1.5cm,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let chosen=g("manuscript_language",d:"auto")
  let primary=if chosen=="auto"{meta.lang_code.split("-").first()}else{chosen}
  let es=primary=="es"
  let ca=primary=="ca"
  let fr-labels=("Present address":"Adresse actuelle","Contact details":"Coordonnées","Author contributions (CRediT)":"Contributions des auteurs (CRediT)","AI declaration":"Déclaration d’usage de l’IA","Conflicts of interest":"Conflits d’intérêts","Ethics statement":"Déclaration éthique","Data availability":"Disponibilité des données","References":"Références","Informed consent":"Consentement éclairé","AI use in methods":"Usage de l’IA dans les méthodes","Methodological disclosures":"Déclarations méthodologiques","Figure legends":"Légendes des figures","Table notes":"Notes des tableaux","Appendix":"Annexe","Figure":"Figure","Table":"Tableau","Supplementary material":"Matériel supplémentaire","Supplementary material is supplied separately.":"Le matériel supplémentaire est fourni séparément.","Notes":"Notes","Legal sources":"Sources juridiques","Case law":"Jurisprudence","Artwork permissions":"Autorisations","Author biography":"Notice biographique","Acknowledgments":"Remerciements","Funding":"Financement","Cover letter":"Lettre de soumission","Suggested reviewers":"Évaluateurs suggérés","Prior publications":"Publications antérieures")
  let eu-labels=("Present address":"Egungo helbidea","Contact details":"Harremanetarako datuak","Author contributions (CRediT)":"Egileen ekarpenak (CRediT)","AI declaration":"AAren erabileraren adierazpena","Conflicts of interest":"Interes-gatazkak","Ethics statement":"Etika-adierazpena","Data availability":"Datuen eskuragarritasuna","References":"Erreferentziak","Informed consent":"Baimen informatua","AI use in methods":"AAren erabilera metodoetan","Methodological disclosures":"Metodoen adierazpenak","Figure legends":"Irudien oinak","Table notes":"Taulen oharrak","Appendix":"Eranskina","Figure":"Irudia","Table":"Taula","Supplementary material":"Material osagarria","Supplementary material is supplied separately.":"Material osagarria bereizita aurkezten da.","Notes":"Oharrak","Legal sources":"Iturri juridikoak","Case law":"Jurisprudentzia","Artwork permissions":"Baimenak","Author biography":"Egilearen biografia","Acknowledgments":"Esker onak","Funding":"Finantzaketa","Cover letter":"Aurkezpen-gutuna","Suggested reviewers":"Iradokitako berrikusleak","Prior publications":"Aurreko argitalpenak")
  let tr(en,sp,ct:none)=if es{sp}else if primary=="fr"{fr-labels.at(number-text(en),default:en)}else if primary=="eu"{eu-labels.at(number-text(en),default:en)}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set block(above:12pt)
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none,outlined:false,bookmarked:false)
  show heading.where(level:5):set heading(outlined:false,bookmarked:false)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],ct:[Taula]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],ct:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(center,text(size:10pt,[#c.supplement#if n!=none{[ #n. ]}#c.body])))
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=block(width:100%,below:3pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set text(size:12pt)
    set par(first-line-indent:0pt)
    for (i,a) in authors.enumerate(){
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).filter(has)
      let vals=(units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("note",default:"")).filter(has)
      let orcid=a.at("orcid",default:"")
      block([#vals.join("; ")#if has(orcid){[; #link(if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid},orcid)]}#if has(a.at("present_address",default:"")){[; #tr("Present address","Dirección actual"): #a.present_address]}])
    }
    parbreak()
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Author biography","Nota biográfica"),"author-biography");sect(tr("Artwork permissions","Permisos"),"permissions")
  }
  let ab-label(lang,en,sp,ct)=if lang=="es"{sp}else if lang=="ca"{ct}else{en}
  let abstract-part(lang,key,label,kw,kw-label)={
    let parts=if primary==lang{("abstract",key).dedup().filter(available).map(s)}else{(key,).filter(available).map(s)}
    let current=primary==lang
    let structured=(("abstract-introduction",ab-label(lang,"Introduction","Introducción","Introducció")),("abstract-methods",ab-label(lang,"Method","Método","Mètode")),("abstract-results",ab-label(lang,"Results","Resultados","Resultats")),("abstract-discussion",ab-label(lang,"Discussion","Discusión","Discussió")),("abstract-conclusion",ab-label(lang,"Conclusions","Conclusiones","Conclusions")))
    if parts.len()>0 or current and structured.any(p=>available(p.first())){
      block(width:100%,text(size:12pt,[#strong(label). #parts.join([ ])#if current{for (k,l) in structured{if available(k){[ *#l:* #s(k)]}}}]))
    }
    let words=(g(kw),if primary==lang{meta.keywords_list.join(", ")}else{""}).filter(has).dedup()
    if words.len()>0{block(width:100%,above:6pt,text(size:12pt,[#strong(kw-label): #words.join(", ")]))}
  }
  let front()={
    let languages=(primary,"en").dedup()
    for lang in languages{
      let v=g("title_"+lang)
      if has(v) and (lang!=primary or v!=meta.title){block(width:100%,above:6pt,align(center,text(size:14pt,weight:"bold",v)))}
      abstract-part(lang,"abstract-"+lang,if lang=="es"{"Resumen"}else if lang=="fr"{"Résumé"}else if lang=="eu"{"Laburpena"}else{"Abstract"},"keywords_"+lang,if lang=="es"{"Palabras clave"}else if lang=="fr"{"Mots-clés"}else if lang=="eu"{"Gako-hitzak"}else{"Keywords"})
    }


  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    if named{sect(tr("Acknowledgments","Agradecimientos"),"acknowledgements")}
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)",ct:"Contribució de les persones autores (CRediT)"),"author-contributions")}
    if named{sect(tr("Funding","Financiación"),"funding")}
    sect(tr("AI declaration","Declaración de uso de IA",ct:"Declaració d’ús d’IA"),safe("ai-declaration"))
    sect(tr("Conflicts of interest","Conflictos de intereses",ct:"Conflictes d’interès"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética",ct:"Declaració ètica"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos",ct:"Disponibilitat de dades"),safe("data-availability"))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:0.5cm,leading:1.5pt,spacing:1.5pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("References","Referencias"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5cm)}else{s("bib_manual")}
  }
  let flow(body)=if has(body){
    let consent=s(safe("consent"))
    let ai=s(safe("ai-methods"))
    if not has(consent) and not has(ai){body}
    else{
      let parts=body.at("children",default:(body,))
      let i=parts.position(x=>x.func()==heading and ("method","métod","mètod").any(v=>lower(number-text(x.body)).contains(v)))
      let details={if has(consent){block([#tr("Informed consent","Consentimiento informado",ct:"Consentiment informat"): #consent])};if has(ai){block([#tr("AI use in methods","Uso de IA en métodos",ct:"Ús d’IA en mètodes"): #ai])}}
      if i==none{body;heading(numbering:none,tr("Methodological disclosures","Declaraciones metodológicas",ct:"Declaracions metodològiques"));details}
      else{parts.slice(0,i+1).join();details;parts.slice(i+1).join()}
    }
  }
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras",ct:"Llegendes de figures"),"figure-legends")
    sect(tr("Table notes","Notas de tablas",ct:"Notes de taules"),"table-legends")

  }
  show: if mode in ("figures","tables"){x=>x}else{oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    let caption-gap=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]}
    if p.above{captions;caption-gap;p.body}else{p.body;caption-gap;captions}
    if p.note!=none{block(above:0.35em,align(left,text(size:0.85em,p.note)))}
    p.footnotes
  })}
  if mode=="title"{title();if named{ident()}}
  else if mode=="cover"{if named{title();ident();sect(tr("Cover letter","Carta de presentación"),"cover-letter");sect(tr("Suggested reviewers","Revisores sugeridos"),"suggested-reviewers")}}
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement");if named{sect(tr("Prior publications","Publicaciones previas"),"prior-publications")};refs()}
  else{
    title();if named{block(authors.map(a=>a.name).join("; "));block(authors.map(a=>a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).join("; ")).join("; "))}else{block(if meta.at("anonymous_author_count",default:1)<=1{"Author"}else{range(int(meta.at("anonymous_author_count",default:1))).map(i=>"Author "+numbering("A",i+1)).join("; ")})};front()
    main()
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado.",ct:"El material complementari es presenta per separat."))}
    }
    sect(tr("Notes","Notas",ct:"Notes"),"notes");refs();sect(tr("Legal sources","Fuentes jurídicas"),"legal-sources");sect(tr("Case law","Jurisprudencia"),"case-law");if available("appendix"){heading(numbering:none,tr("Appendix","Anexo"));{set heading(numbering:none);s("appendix")}};if mode=="complete" and named{ident();sect(tr("Cover letter","Carta de presentación"),"cover-letter");sect(tr("Suggested reviewers","Revisores sugeridos"),"suggested-reviewers");sect(tr("Prior publications","Publicaciones previas"),"prior-publications")}
  }
}
