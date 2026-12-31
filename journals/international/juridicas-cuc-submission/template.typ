#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:2.54cm,right:0pt))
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
  let tr(en,sp,ct:none)=if es{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1.27cm,all:false),justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:1):set block(above:12pt)
  show heading.where(level:4):set heading(outlined:false,bookmarked:false)
  show heading.where(level:5):set heading(outlined:false,bookmarked:false)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],ct:[Taula]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],ct:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:13pt,spacing:13pt)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    if c.kind==table{block(width:100%,sticky:true,align(left,[#strong[#c.supplement#if n!=none{[ #n]}]#linebreak()#emph(c.body)]))}
    else{block(width:100%,sticky:true,align(left,text(size:10pt,[#emph[#c.supplement#if n!=none{[ #n.] }] #c.body])))}
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=block(width:100%,below:3pt,sticky:true,align(center,[#text(size:14pt,weight:"bold",meta.title)#if named and mode in ("title","manuscript","complete") and available("project-origin"){footnote(s("project-origin"))}]))
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,justify:false)
    if authors.len()>0{
      align(center,authors.map(a=>{
        let units=a.affiliation_list.map(u=>u.at("name",default:u.at("name_en",default:""))).filter(has)
        let vals=(units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("note",default:""),a.at("present_address",default:"")).filter(has)
        let orcid=a.at("orcid",default:"")
        [#a.name#if a.at("corresponding",default:false){super("*")}#if vals.len()>0 or has(orcid){footnote([#vals.join("; ")#if has(orcid){[; #link(if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid},orcid)]}])}]
      }).join([; ]))
    }
    if available("author-qualifications"){block(above:3pt,[#tr("Author qualifications and research group","Formación académica y grupo de investigación")#footnote(s("author-qualifications"))])}
    if available("author-note"){block(above:3pt,[#tr("Author note","Nota de autoría")#footnote(s("author-note"))])}
    if available("contact-details"){block([#tr("Contact details","Datos de contacto")#footnote(s("contact-details"))])}
  }
  let ab-label(lang,en,sp,ct)=if lang=="es"{sp}else if lang=="ca"{ct}else{en}
  let abstract-part(lang,key,label,kw,kw-label)={
    let parts=if primary==lang{("abstract",key).filter(available).map(s)}else{(key,).filter(available).map(s)}
    let current=primary==lang
    let structured=(("abstract-introduction",ab-label(lang,"Introduction","Introducción","Introducció")),("abstract-objective",ab-label(lang,"Objective","Objetivo","Objectiu")),("abstract-methods",ab-label(lang,"Design/Methodology","Diseño/Metodología","Mètode")),("abstract-results",ab-label(lang,"Results","Resultados","Resultats")),("abstract-originality",ab-label(lang,"Originality/Value","Originalidad/Valor","Originalitat")),("abstract-conclusion",ab-label(lang,"Conclusions","Conclusiones","Conclusions")))
    if parts.len()>0 or current and structured.any(p=>available(p.first())){
      block(width:100%,{set par(first-line-indent:0pt);text(size:12pt,[#strong(label). #parts.join([ ])#if current{for (k,l) in structured{if available(k){[ *#l:* #s(k)]}}}])})
    }
    let words=(g(kw).split(regex("\s*[,;]\s*")).filter(has)+if primary==lang{meta.keywords_list}else{()}).dedup().sorted()
    if words.len()>0{block(width:100%,above:6pt,text(size:12pt,[#strong(kw-label): #words.join(", ")]))}
  }
  let front()={
    for lang in ("es","en"){
      if lang==primary{title();if named{ident()}}else{
        let v=g("title_"+lang)
        if has(v){block(width:100%,above:6pt,align(center,text(size:14pt,weight:"bold",v)))}
      }
      abstract-part(lang,"abstract-"+lang,if lang=="es"{"Resumen"}else{"Abstract"},"keywords_"+lang,if lang=="es"{"Palabras clave"}else{"Keywords"})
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
    heading(tr("Bibliographic references","Referencias bibliográficas",ct:"Referències bibliogràfiques"))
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
    sect(tr("Introduction","Introducción"),"introduction")
    if ("development","methods","results-discussion").any(available){heading(numbering:none,tr("Development","Desarrollo"));s("development");if available("methods"){heading(level:2,numbering:none,tr("Methodology","Metodología"));s("methods")};if available("results-discussion"){heading(level:2,numbering:none,tr("Results and discussion","Resultados-Discusión"));s("results-discussion")}}
    sect(tr("Discussion","Discusión"),"discussion");sect(tr("Research results–review","Resultados de investigación-Revisión"),"review-results")
    flow(s("body"));sect(tr("Conclusions","Conclusiones"),"conclusions")
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras",ct:"Llegendes de figures"),"figure-legends")
    sect(tr("Table notes","Notas de tablas",ct:"Notes de taules"),"table-legends")
    if available("appendix"){heading(numbering:none,tr("Appendix","Anexo",ct:"Annex"));s("appendix")}
  }
  show: if mode in ("figures","tables"){x=>x}else{oni-figures.with(layout:p=>{
    let captions={p.words;p.captions}
    let caption-gap=if p.caption!=none or p.translated!=none{v(6pt,weak:false)}else{[]}
    if p.above{captions;caption-gap;p.body}else{p.body;caption-gap;captions}
    if p.note!=none{block(above:0.35em,{set par(first-line-indent:0pt,leading:13pt,spacing:13pt);align(left,text(size:10pt,[#emph(tr("Note.","Nota.")) #p.note]))})}
    p.footnotes
  })}
  if mode=="title"{title();if named{ident()}}
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement");refs()}
  else{
    front()
    main()
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado.",ct:"El material complementari es presenta per separat."))}
    }
    sect(tr("Notes","Notas",ct:"Notes"),"notes");refs();if mode=="complete" and named{sect(tr("Artwork permissions","Permisos"),"permissions")}
  }
}
