#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1.27cm))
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
  let tr(en,sp,ct:none)=if es{sp}else if ca and ct!=none{ct}else if ca{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=1.8pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:3cm,right:2.65cm,top:2.5cm,bottom:2.5cm),header:align(right,text(size:9pt,"ISSNe: 2386-8864")),footer:context align(right,text(size:10pt,[Panta Rei · #counter(page).display("1")])))
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:primary,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:14pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading:set par(first-line-indent:0pt,justify:true)
  show heading:set block(width:100%,above:13.8pt,below:3pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],ct:[Taula]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],ct:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    if c.supplement==tr([Table],[Tabla],ct:[Taula]){block(width:100%,sticky:true,align(left,text(size:14pt,[#c.supplement#if n!=none{[ #n]}#linebreak()#emph(c.body)])))}else{block(width:100%,sticky:true,text(size:10pt,[#c.supplement#if n!=none{[ #n. ]}#c.body]))}
  }
  set table(align:left+top,inset:4pt)
  show table:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()={
    let vals=if es{(meta.title,g("title_en"))}else{(meta.title,g("title_es"))}
    for (i,v) in vals.filter(has).dedup().enumerate(){block(width:100%,below:8pt,sticky:true,align(center,text(size:if i==0{20pt}else{14pt},weight:"bold",v)))}
  }
  show quote.where(block:true):set text(size:11pt)
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    let author-cell(a)={
      block(width:100%,align(center,text(size:12pt,a.name)))
      let units=a.affiliation_list.map(u=>if not es and not ca and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
      for v in (units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block(width:100%,align(center,text(size:11pt,v))) }}
      if has(a.at("present_address",default:"")){block([#tr("Present address","Dirección actual",ct:"Adreça actual"): #a.present_address])}
      if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia",ct:"Autor de correspondència"))}
    }
    grid(columns:(1fr,1fr),gutter:8pt,..authors.map(author-cell))
    sect(tr("Contact details","Datos de contacto",ct:"Dades de contacte"),"contact-details")
    sect(tr("Author note","Nota de autoría",ct:"Nota d’autoria"),"author-note")
  }
  let ab-label(lang,en,sp,ct)=if lang=="es"{sp}else if lang=="ca"{ct}else{en}
  let abstract-part(lang,key,label,kw,kw-label)={
    let parts=if primary==lang{("abstract",key).filter(available).map(s)}else{(key,).filter(available).map(s)}
    let current=primary==lang
    let structured=(("abstract-introduction",ab-label(lang,"Introduction","Introducción","Introducció")),("abstract-methods",ab-label(lang,"Method","Método","Mètode")),("abstract-results",ab-label(lang,"Results","Resultados","Resultats")),("abstract-discussion",ab-label(lang,"Discussion","Discusión","Discussió")),("abstract-conclusion",ab-label(lang,"Conclusions","Conclusiones","Conclusions")))
    if parts.len()>0 or current and structured.any(p=>available(p.first())){
      block(width:100%,text(size:11pt,[#strong(label)#linebreak()#parts.join([ ])#if current{for (k,l) in structured{if available(k){[ *#l:* #s(k)]}}}]))
    }
    let words=(g(kw),if primary==lang{meta.keywords_list.join(", ")}else{""}).filter(has).dedup()
    if words.len()>0{block(width:100%,above:6pt,text(size:11pt,[#strong(kw-label): #words.join(", ")]))}
  }
  let front()={
    grid(columns:(1fr,1fr),gutter:12pt,{abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave")},{abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")})
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()={
    sect(tr("Acknowledgments","Agradecimientos",ct:"Agraïments"),safe("acknowledgements"))
    if named{sect(tr("Author contributions (CRediT)","Contribución de los autores (CRediT)",ct:"Contribució de les persones autores (CRediT)"),"author-contributions")}
    sect(tr("Funding","Financiación",ct:"Finançament"),safe("funding"))
    sect(tr("AI declaration","Declaración de uso de IA",ct:"Declaració d’ús d’IA"),safe("ai-declaration"))
    sect(tr("Conflicts of interest","Conflictos de intereses",ct:"Conflictes d’interès"),safe("conflicts"))
    sect(tr("Ethics statement","Declaración ética",ct:"Declaració ètica"),safe("ethics"))
    sect(tr("Data availability","Disponibilidad de datos",ct:"Disponibilitat de dades"),safe("data-availability"))
  }
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none,tr("Bibliographic references","Referencias bibliográficas",ct:"Referències bibliogràfiques"))
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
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
    if available("appendix"){heading(numbering:none,tr("Appendix","Anexo",ct:"Annex"));s("appendix")}
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alts=graphic-alt(f.body).filter(has)
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<educar-art>])
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<educar-art>])
    show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    set heading(outlined:false,bookmarked:false)
    set math.equation(alt:"Equation")
    show math.equation:e=>pdf.artifact([])
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<educar-source-note>])}
    body
  }
  show footnote.entry:e=>context if not query(<educar-source-note>).any(m=>m.value==e.note.location()) and not query(<panta-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let artwork(kind)=context{
    for (i,x) in query(<educar-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        if x.n!=none or has(x.title){block(width:100%,sticky:true,strong([#tr("Table","Tabla",ct:"Taula") #if x.n!=none{[ #x.n. ]}#x.title]))}
        x.body
      }else{
        set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:tr([Figure],[Figura],ct:[Figura]),alt:x.alt)
        oni-figure(x.body,kind:image,caption:x.title)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let table-body(body,note)=context{
    let owner=here()
    let tc=counter("panta-table-notes")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<panta-table-note>#super(mark)]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:3pt,text(size:10pt,note))}
    context for e in query(<panta-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,text(size:10pt,[#super(e.mark) #e.body]))
    }
  }
  show: if mode in ("figures","tables","legends"){x=>x}else{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body,p.note)
    if not p.above{v(4pt,weak:true);p.captions}
    p.footnotes
  }else{oni-figure-layout(p)})}

  if mode in ("figures","tables"){
    title();capture({s("body");s("figures");s("tables");s("appendix")})
    artwork(if mode=="figures"{image}else{table})
    if mode=="figures"{s("figure-legends")}else{s("table-legends")}
  }
  else if mode=="legends"{title();capture({s("body");s("figures");s("tables");s("appendix")});context{for x in query(<educar-art>).map(m=>m.value).filter(x=>x.kind==image){block([#tr("Figure","Figura") #x.n. #x.title]);if has(x.note){x.note}}};s("figure-legends")}
  else if mode=="supplement"{title();heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement");refs()}
  else{
    title();ident();front()
    main()
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none,tr("Supplementary material","Material complementario",ct:"Material complementari"));s("supplement")}
    }else{
      if available("supplement"){block(tr("Supplementary material is supplied separately.","El material complementario se presenta por separado.",ct:"El material complementari es presenta per separat."))}
    }
    sect(tr("Notes","Notas",ct:"Notes"),"notes");refs();sect(tr("Sources","Fuentes"),"sources")
  }
}
