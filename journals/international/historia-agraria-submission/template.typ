#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(x:2cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let es=meta.lang_code.starts-with("es")
  let pt=meta.lang_code.starts-with("pt")
  let tr(en,sp)=if es{sp}else if pt{(
    "Department":"Departamento","Location":"Localidade","Address":"Endereço","Telephone":"Telefone","Email":"Correio eletrónico","Present address":"Endereço atual","Author note":"Nota de autoria","Corresponding author":"Autor correspondente","Word count:":"Número de palavras:","Contact details":"Dados de contato","Competing interests":"Conflitos de interesses","Author contributions and order":"Contribuições e ordem de autoria","JEL classification:":"Classificação JEL:","Acknowledgements":"Agradecimentos","Funding:":"Financiamento:","AI use:":"Uso de IA:","Data availability":"Disponibilidade de dados","Ethics statement":"Declaração ética","AI use disclosure":"Declaração de uso de IA","Sources and Official Publications":"Fontes e publicações oficiais","REFERENCES":"Referências","AI use in methods:":"Uso de IA nos métodos:","Appendix":"Apêndice","Statement of originality and AI use":"Declaração de originalidade e uso de IA","The signed statement is a named document.":"A declaração assinada é um documento identificado.","Figure legends":"Legendas das figuras","Table notes":"Notas das tabelas","Supplementary material":"Material suplementar","Notes":"Notas","Supplementary material accompanies the submission separately.":"O material suplementar é apresentado separadamente."
  ).at(en,default:en)}else{en}
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  
  set enum(numbering:"1.")
  set heading(numbering:none)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:if es{[Cuadro]}else if pt{[Tabela]}else{[Table]})
  show figure.where(kind:image):set figure(supplement:if es or pt{[Figura]}else{[Figure]})
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:false)
  set footnote.entry(gap:8pt,clearance:12pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let title()={
    let vals=(meta.title,g("title_en"),g("title_es"),g("title_pt")).filter(has).dedup()
    for v in vals{block(width:100%,below:12pt,sticky:true,align(left,text(size:14pt,weight:"regular",v)))}
  }
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(a.name)
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")) and not es{u.name_en}else{u.at("name",default:u.at("name_en",default:""))}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in ((tr("Department","Departamento"),"department"),(tr("Location","Localidad"),"location"),(tr("Address","Dirección"),"address"),(tr("Telephone","Teléfono"),"phone"),(tr("Email","Correo electrónico"),"email"),("ORCID","orcid"),(tr("Present address","Dirección actual"),"present_address"),(tr("Author note","Nota de autoría"),"note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block(tr("Corresponding author","Autor de correspondencia"))}
    }
    if has(g("word_count")){block([#tr("Word count:","Número de palabras:") #g("word_count")])}
    sect(tr("Contact details","Datos de contacto"),"contact-details")
    sect(tr("Competing interests","Conflictos de intereses"),"conflicts")
    sect(tr("Author contributions and order","Contribuciones y orden de autoría"),"author-contributions")
    sect(tr("Author note","Nota de autoría"),"author-note")
  }
  let abstract-part(lang,key,label,kw,kw-label)={
    let contents=if meta.lang_code.starts-with(lang){("abstract",key).filter(available).map(s)}else{(key,).filter(available).map(s)}
    if contents.len()>0{heading(numbering:none,label);contents.join(parbreak())}
    let vals=g(kw)
    let local=if meta.lang_code.starts-with(lang){meta.keywords_list.join("; ")}else{""}
    let words=(vals,local).filter(has).dedup()
    if words.len()>0{block(width:100%,[#text(weight:"regular")[#kw-label:] #words.join("; ")])}
  }
  let front()={
    if pt{abstract-part("pt","abstract-pt","Resumo","keywords_pt","Palavras-chave");abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")}
    else if es{abstract-part("es","abstract-es","Resumen","keywords_es","Palabras clave");abstract-part("en","abstract-en","Abstract","keywords_en","Keywords")}
    else{abstract-part("en","abstract-en","Abstract","keywords_en","Keywords");abstract-part(if available("abstract-pt"){"pt"}else{"es"},if available("abstract-pt"){"abstract-pt"}else{"abstract-es"},if available("abstract-pt"){"Resumo"}else{"Resumen"},if available("abstract-pt"){"keywords_pt"}else{"keywords_es"},if available("abstract-pt"){"Palavras-chave"}else{"Palabras clave"})}
    if has(g("jel_codes")){block([#text(weight:"regular")[#tr("JEL classification:","Clasificación JEL:")] #g("jel_codes")])}
  }
  let private()=if named{
    if ("acknowledgements","funding","ai-declaration").any(available){
      heading(numbering:none,tr("Acknowledgements","Agradecimientos"))
      s("acknowledgements")
      if available("funding"){block([#tr("Funding:","Financiación:") #s("funding")])}
      if available("ai-declaration"){block([#tr("AI use:","Uso de IA:") #s("ai-declaration")])}
    }
  }
  let public()={
    sect(tr("Data availability","Disponibilidad de datos"),if named{"data-availability"}else{"data-availability-blind"})
    sect(tr("Ethics statement","Declaración ética"),if named{"ethics"}else{"ethics-blind"})
    if not named{sect(tr("AI use disclosure","Declaración de uso de IA"),"ai-declaration-blind")}
  }
  let refs()={
    {
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      sect(tr("Sources and Official Publications","Fuentes y publicaciones oficiales"),"sources")
      if available("bibliography") or available("bib_manual"){
        heading(numbering:none,tr("REFERENCES","Bibliografía"))
        if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:.5in)}else{s("bib_manual")}
      }
    }
  }
  show footnote.entry:e=>context if not query(<rhe-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("rhe-table-symbol")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<rhe-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<rhe-table-note>).map(m=>m.value).filter(e=>e.owner==owner){block(width:100%,above:3pt,[#super(e.mark) #e.body])}
  }
  let table-layout(p)={
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:true, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((
          kind:f.kind,n:n,body:if p==none{f.body}else{p.body},
          title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},
          note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},
          supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<ajil-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n is supplied separately.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n: INSERT FIGURE #n ABOUT HERE]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<ajil-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Table supplied separately.\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        set heading(outlined:false,bookmarked:false)
        show heading:none
        show ref:none
        set math.equation(alt:"Equation")
        show math.equation:e=>pdf.artifact([])
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<ajil-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind,break-first:true)=context{
    let rows=query(<ajil-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if break-first or i>0{pagebreak(weak:true)}
      set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
      if kind==table and r.n!=none{block(width:100%,text(size:12pt,[#text(weight:"regular")[#r.supplement #r.n:] #r.title]))}
      if kind==table{table-body(r.body)}else{align(center,r.body)}
      if kind==image and r.n!=none{
        block(width:100%,text(size:12pt,[#text(weight:"regular")[#r.supplement #r.n:] #r.title]))
      }else if kind==image and r.title!=none{block(width:100%,text(size:12pt,r.title))}
      if kind==image{block(width:100%,text(size:12pt,[#text(weight:"regular")[Alt text:] #if has(r.alt) and number-text(r.alt)!=number-text(r.title) and number-text(r.alt)!="Figure"{r.alt}else{[A meaningful image description is needed.]}]))}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }

  let flow(body)=if has(body){
    let ai=if named{s("ai-methods")}else{s("ai-methods-blind")}
    if has(ai){
      let children=body.at("children",default:(body,))
      let j=children.position(x=>x.func()==heading and ("method","métod").any(v=>lower(number-text(x.body)).contains(v)))
      if j==none{body;block([#tr("AI use in methods:","Uso de IA en métodos:") #ai])}
      else{children.slice(0,j+1).join();block([#tr("AI use in methods:","Uso de IA en métodos:") #ai]);children.slice(j+1).join()}
    }else{body}
  }
  let main()={
    counter(heading).update(0)
    set heading(numbering:"1.1")
    show heading.where(level:4):set heading(numbering:none)
    show heading.where(level:5):set heading(numbering:none)
    flow(s("body"))
    s("tables")
    s("figures")
  }
  let appendices()=if available("appendix"){sect(tr("Appendix","Apéndice"),"appendix")}
  let artwork()={main();appendices()}
  let titlepage()={title();ident()}
  if mode=="title"{titlepage()}
  else if mode=="originality"{title();if named{sect(tr("Statement of originality and AI use","Declaración de originalidad y uso de IA"),"originality")}else{block(tr("The signed statement is a named document.","La declaración firmada es un documento identificado."))}}
  else if mode=="figures" or mode=="tables"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<ajil-source-footnote>).any(m=>m.value==e.note.location()) and not query(<rhe-table-note>).any(m=>m.value.loc==e.note.location()){e}}
    capture(artwork(),source-only:true)
    deferred(if mode=="figures"{image}else{table},break-first:false)
    sect(if mode=="figures"{tr("Figure legends","Leyendas de figuras")}else{tr("Table notes","Notas de cuadros")},if mode=="figures"{"figure-legends"}else{"table-legends"})
  }
  else if mode=="supplement"{title();sect(tr("Supplementary material","Material suplementario"),"supplement");refs()}
  else{
    if named{titlepage();pagebreak(weak:true)}
    title()
    front()
    if available("body"){pagebreak(weak:true)}
    set page(footer:context{let loc=query(<ha-body-start>);if loc.len()>0{align(right,str(counter(page).get().first()-counter(page).at(loc.first().location()).first()+1))}})
    [#metadata(none)<ha-body-start>]
    show:oni-figures.with(layout:p=>if p.kind==table{table-layout(p)}else{oni-figure-layout(p)})
    main()
    private()
    public()
    appendices()
    sect(tr("Notes","Notas"),"notes")
    sect(tr("Figure legends","Leyendas de figuras"),"figure-legends")
    sect(tr("Table notes","Notas de cuadros"),"table-legends")
    if mode=="review-copy"{if named{sect(tr("Statement of originality and AI use","Declaración de originalidad y uso de IA"),"originality")};sect(tr("Supplementary material","Material suplementario"),"supplement")}
    else if available("supplement"){block(tr("Supplementary material accompanies the submission separately.","El material suplementario se presenta por separado."))}
    refs()
  }
}
