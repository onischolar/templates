#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let es=meta.lang_code.starts-with("es")
  let pt=meta.lang_code.starts-with("pt")
  let tr(en,sp,port:none)=if es{sp}else if pt and port!=none{port}else if pt{sp}else{en}
  let authors=if named{meta.authors}else{()}
  let lead=1.2pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:481.1pt,height:680.1pt,margin:(inside:42.55pt,outside:28.9pt,y:28.9pt),numbering:"1",number-align:bottom+right)
  set text(font:("Century Gothic",)+latin-sans,size:8pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead+6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:"1.1.")
  show heading:set text(size:8pt,weight:"bold",style:"normal")
  show heading.where(level:2).or(heading.where(level:3)):set text(weight:"bold",style:"normal")
  show heading.where(level:1):set align(left)
  show heading.where(level:3).or(heading.where(level:4),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:true)
  show heading:set block(width:100%,above:9.2pt,below:6pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla],port:[Tabela]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura],port:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,align(center,strong([#c.supplement#if n!=none{[ #n: ]}#c.body])))
  }
  set table(align:left+top,inset:2pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let brand()={
    grid(columns:(1fr,1fr),gutter:8pt,align:(left+top,right+top),
      pdf.artifact(image("journal-logo.png",width:197.85pt,height:44.17pt)),
      align(right,text(size:7.5pt,[Revista Mediterránea de Comunicación (RMC)#linebreak()
        Mediterranean Journal of Communication (MJC)#linebreak()
        ISSN 1989-872X · 2530-0024#linebreak()
        #pdf.artifact(image("cc-logo.png",width:65.79pt,height:22.61pt))])))
  }
  let title()={
    let sp=if es{meta.title}else{g("title_es")}
    let en=if es or pt{g("title_en")}else{meta.title}
    if pt and has(meta.title){block(width:100%,below:4pt,sticky:true,align(center,text(size:10pt,weight:"bold",meta.title)))}
    if has(sp){block(width:100%,below:4pt,sticky:true,align(center,text(size:10pt,weight:"bold",sp)))}
    if has(en) and en!=sp{block(width:100%,below:6pt,sticky:true,align(center,text(size:10pt,weight:"bold",style:"italic",en)))}
  }
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    for a in authors{
      block(text(size:9pt,weight:"bold",a.name))
      let units=a.affiliation_list.map(u=>if not es and has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
      for v in (units.join("; "),a.at("department",default:""),a.at("location",default:""),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block(text(size:7.5pt,v))}}
      if has(a.at("present_address",default:"")){block([#tr("Present address","Dirección actual",port:"Endereço atual"): #a.present_address])}
      if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia",port:"Autor correspondente"))}
    }
    sect(tr("Contact details","Datos de contacto",port:"Dados de contacto"),"contact-details")
    sect(tr("Author note","Nota de autoría",port:"Nota de autoria"),"author-note")
  }
  let abs(lang,lab,klab)={
    set text(size:7.5pt,style:if lang=="en"{"italic"}else{"normal"})
    set par(first-line-indent:0pt,leading:1.1pt,spacing:1.1pt,justify:true)
    let current=meta.lang_code.starts-with(lang)
    let vals=if current{("abstract","abstract-"+lang).filter(available).map(s)}else{("abstract-"+lang,).filter(available).map(s)}
    let tags=((("abstract-purpose",),if lang=="es" or lang=="pt"{"Propósito"}else{"Purpose"}),(("abstract-methods",),if lang=="es"{"Metodología"}else if lang=="pt"{"Metodologia"}else{"Methodology"}),(("abstract-results","abstract-conclusions"),if lang=="es"{"Resultados y conclusiones"}else if lang=="pt"{"Resultados e conclusões"}else{"Results and Conclusions"}),(("abstract-novelty",),if lang=="es"{"Aportación original"}else if lang=="pt"{"Contributo original"}else{"Novelty"}))
    if vals.len()>0 or current and tags.any(x=>x.first().any(available)){
      block(width:100%,sticky:true,text(weight:"bold",lab))
      let inline(c)=if c.func()==parbreak{[ ]}else if c.func()==par{inline(c.body)}else if c.has("children"){c.children.map(inline).join()}else{c}
      let items=vals.map(inline)
      if current{for (ks,l) in tags{let v=ks.filter(available).map(k=>inline(s(k)));if v.len()>0{items.push([#strong(l). #v.join([ ])])}}}
      items.join([ ])
    }
    let key=g("keywords_"+lang)
    let words=if current{meta.keywords_list}else{()}
    if has(key) or words.len()>0{
      block(width:100%,above:4pt,sticky:true,text(weight:"bold",klab))
      [#words.join("; ")#if has(key){if words.len()>0{[; ]};key}]
    }
  }
  let front()={
    grid(columns:(1fr,1fr),gutter:12.5pt,align:top,
      abs("es","Resumen","Palabras clave"),abs("en","Abstract","Keywords"))
    if pt or available("abstract-pt"){abs("pt","Resumo","Palavras-chave")}
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let datasheet()=if named{
    heading(numbering:none)[HOJA DE DATOS]
    ident();title()
    sect(tr("Author contributions (CRediT)","Contribución específica de cada firmante",port:"Contribuições dos autores (CRediT)"),"author-contributions")
    sect(tr("Acknowledgments","Agradecimientos",port:"Agradecimentos"),"acknowledgements")
    sect(tr("Funding","Financiación",port:"Financiamento"),"funding")
    sect(tr("Conflicts of interest","Declaración de conflicto de intereses",port:"Declaração de conflito de interesses"),"conflicts")
    sect(tr("AI declaration","Declaración responsable de uso de IA",port:"Declaração de uso de IA"),"ai-declaration")
    sect(tr("Similarity report","Informe de similitud antiplagio",port:"Relatório de similaridade"),"similarity-report")
    sect(tr("Ethics information","Información ética",port:"Informação ética"),"ethics")
    sect(tr("Consent details","Consentimiento informado",port:"Consentimento informado"),"consent")
    sect(tr("Data and repositories","Datos y repositorios",port:"Dados e repositórios"),"data-availability")
    sect(tr("Questionnaire URL","URL del cuestionario",port:"URL do questionário"),"questionnaire-url")
    sect(tr("Consent model URL","URL del modelo de consentimiento",port:"URL do modelo de consentimento"),"consent-model-url")
    sect(tr("Additional materials","Materiales adicionales",port:"Materiais adicionais"),"additional-materials")
    sect(tr("Reasons for not sharing links","Motivos por no aportar las URL",port:"Motivos para não fornecer os URLs"),"data-sharing-reasons")
  }
  let declarations()={
    if available(safe("author-contributions")){heading(tr("Authors’ specific contributions","Contribución específica de cada firmante",port:"Contribuição específica de cada autor"));if not named or mode!="complete"{s(safe("author-contributions"))}}
    for (k,l) in (("acknowledgements",tr("Acknowledgments","Agradecimientos",port:"Agradecimentos")),("funding",tr("Funding","Financiación",port:"Financiamento")),("conflicts",tr("Conflicts of interest","Declaración de conflicto de intereses",port:"Declaração de conflito de interesses"))){
      heading(l)
      if named and mode!="complete" and available(k){s(k)}
    }
    if available(safe("data-availability")){heading(tr("Additional materials","Materiales adicionales",port:"Materiais adicionais"));if not named or mode!="complete"{s(safe("data-availability"))}}
  }
  let enote(f)=context{
    counter("rmc-endnotes").step()
    context{
      let n=counter("rmc-endnotes").get().first()
      [#metadata((n:n,loc:f.location(),body:f.body))<rmc-endnote>#link(label("rmc-note-"+str(n)),super(str(n)))]
    }
  }
  let notes()=context{
    set text(size:7pt)
    set par(leading:1.05pt,spacing:7.05pt,justify:true)
    let rows=query(<rmc-endnote>).map(m=>m.value)
    if rows.len()>0 or available("notes"){
      heading(numbering:none,tr("Notes","Notas",port:"Notas"))
      for e in rows{[#block(width:100%,text(size:7pt,[#e.n. #e.body]))#label("rmc-note-"+str(e.n))]}
      s("notes")
    }
  }
  show footnote.entry:e=>context if not query(<rmc-endnote>).any(m=>m.value.loc==e.note.location()) and not query(<rmc-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<rmc-source-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,note,caption:none)=context{
    let owner=here()
    let tc=counter("rmc-table-notes")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<rmc-table-note>#super(mark)]
        }
      }
      body
    }
    if caption!=none{v(4pt,weak:true);caption}
    if note!=none{block(width:100%,above:6pt,align(center,note))}
    context for e in query(<rmc-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show: if mode in ("figures","tables"){x=>x}else{oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body,p.note,caption:if p.above{none}else{p.captions})
    p.footnotes
  }else{oni-figure-layout(p)})}
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(tr("Bibliographic references","Referencias bibliográficas",port:"Referências bibliográficas"))
    if available("bibliography"){render-bib(s("bibliography"),size:8pt,leading:lead,entry-spacing:6pt,hanging-indent:0pt)}else{s("bib_manual")}
  }
  let flow(body)=if has(body){body}
  let main()={
    flow(s("body"))
    s("figures");s("tables")
    sect(tr("Figure legends","Leyendas de figuras",port:"Legendas das figuras"),"figure-legends")
    sect(tr("Table notes","Notas de tablas",port:"Notas de tabelas"),"table-legends")
    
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
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:if alts.len()>0{alts.join("; ")}else{f.at("alt",default:none)}))<rmc-art>])
    }
    show figure.where(kind:table):set figure(alt:"Table")
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,alt:none))<rmc-art>])
    show selector(text).or(heading,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
    set heading(outlined:false,bookmarked:false)
    set math.equation(alt:"Equation")
    show math.equation:e=>pdf.artifact([])
    show image:none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rmc-source-note>])}
    body
  }
  let artwork(kind)=context{
    for (i,x) in query(<rmc-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0{pagebreak(weak:true)}
      if kind==table{
        let cap=if x.n!=none or has(x.title){block(width:100%,sticky:true,align(center,strong([#tr("Table","Tabla",port:"Tabela") #if x.n!=none{[ #x.n: ]}#x.title])))}else{none}
        if cap!=none{cap}
        table-body(x.body,x.note)
      }else{
        set figure(numbering:if x.n==none{none}else{_=>x.n},supplement:tr([Figure],[Figura],port:[Figura]),alt:x.alt)
        oni-figure(x.body,kind:image,caption:x.title)
      }
      if x.translated!=none{block(x.translated)}
      if x.kind!=table and x.note!=none{block(x.note)}
      if x.footnotes!=none{x.footnotes}
    }
  }
  if mode in ("figures","tables"){
    brand();title();capture({s("body");s("figures");s("tables");s("appendix")})
    artwork(if mode=="figures"{image}else{table})
    if mode=="figures"{s("figure-legends")}else{s("table-legends")}
  }

  else if mode=="title"{brand();if named{datasheet()}else{title();block(tr("The author data sheet is a named document.","La hoja de datos es un documento identificado.",port:"A folha de dados é um documento identificado."))}}
  else if mode=="supplement"{brand();title();heading(numbering:none,tr("Supporting material","Materiales adicionales",port:"Materiais adicionais"));{show footnote:enote;s("supplement")};refs();notes()}
  else{
    brand();ident();title();front()
    {show footnote:enote;main()}
    declarations()
    if mode=="complete"{
      if available("supplement"){heading(numbering:none)[Supporting material];{show footnote:enote;s("supplement")}}
    }else{
      if available("supplement"){block([Supplementary material is supplied separately.])}
      if named and authors.len()>0{block(tr("Author data sheet is supplied separately.","La hoja de datos se presenta por separado.",port:"A folha de dados é fornecida separadamente."))}
    }
    refs();notes();if available("appendix"){heading(numbering:none,tr("Appendix","Anexo",port:"Anexo"));s("appendix")}
    if named and mode=="complete"{pagebreak(weak:true);datasheet()}
  }
}
