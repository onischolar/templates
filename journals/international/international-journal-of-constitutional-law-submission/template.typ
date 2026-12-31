#import "/__oni__/prelude.typ": *
#let oni-template(meta: (:), slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading:set block(width:100%,above:0pt,below:0pt,sticky:true)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(gap:7pt,clearance:12pt)
  let es=meta.lang_code.starts-with("es")
  let tr(en,sp)=if es{sp}else{en}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(left,strong(meta.title)))}
  let sect(l,k)=if available(k){heading(numbering:none,l);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Department","department"),("Location","location"),("Address","address"),("Telephone","phone"),("Email","email"),("ORCID","orcid"),("Present address","present_address"),("Author note","note")){
        let v=a.at(k,default:"")
        if has(v){block([#label: #v])}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    sect("Contact details","contact-details")
  }
  let front()={
    sect(tr("Abstract","Resumen"),"abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#emph[#tr("Keywords:","Palabras clave:")] #meta.keywords_list.join(", ")])}
  }
  let private()=if named{
    sect("Author note","author-note")
    sect("Acknowledgments","acknowledgements")
    sect("Funding","funding")
    sect("Competing interests","conflicts")
    sect("Author contributions","author-contributions")
    sect("AI use disclosure","ai-disclosure")
    sect("AI use statement","ai-declaration")
    sect("Author biography","biography")
    sect("Author biographies","author-bios")
  }
  let public()={
    sect(tr("Ethics statement","Declaración ética"),if named{"ethics"}else{"ethics-blind"})
    sect(tr("Data availability","Disponibilidad de datos"),if named{"data-availability"}else{"data-availability-blind"})
    sect(tr("Data access restrictions","Restricciones de acceso a datos"),if named{"data-restriction"}else{"data-restriction-blind"})
    if not named{sect(tr("AI use disclosure","Declaración de uso de IA"),"ai-declaration-blind");sect(tr("Competing interests","Conflictos de interés"),"conflicts-blind")}
  }
  let manual()=if available("bib_manual"){
    heading(numbering:none,tr("Additional references","Referencias adicionales"))
    s("bib_manual")
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let image-layout(p)={
    p.body
    p.words
    p.captions
    let raw-values=graphic-alt(p.body)
    let values=raw-values.filter(v=>has(v) and number-text(v)!=number-text(p.title) and number-text(v)!="Figure").dedup()
    if values.len()>0{block(width:100%,[#strong[Alt text:] #values.join("; ")])}
    if values.len()==0 or raw-values.any(v=>not has(v) or number-text(v)==number-text(p.title) or number-text(v)=="Figure"){
      block(width:100%,[#strong[Alt text:] #tr("Image description required.","Se requiere una descripción de la imagen.")])
    }
    if p.note!=none{block(p.note)}
    p.footnotes
  }
  let appendix() = if has(s("appendix")) {
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1): h => {
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      context {
        let n=counter(heading).at(h.location()).first()
        block(width:100%,sticky:true,[Appendix #numbering("A",n)#if h.body != [Appendix]{[. #h.body]}])
      }
    }
    let appendix-number(n)=[#numbering("A",counter(heading).get().first()).#n]
    set figure(numbering:appendix-number)
    set math.equation(numbering:n=>[(#appendix-number(n))])
    let contents=s("appendix")
    let nodes=contents.fields().at("children",default:(contents,))
    if not nodes.any(h=>h.func()==heading and (h.fields().at("level",default:auto)==1 or (h.fields().at("level",default:auto)==auto and h.fields().at("depth",default:1)==1))) {
      heading[Appendix]
    }
    contents
  }

  if mode=="title"{title();ident();if named{private();public()}}
  else if mode=="abstract"{title();front()}
  else if mode in ("cover","cover-letter"){
    if named{title();ident();sect("Cover letter","cover-letter");sect("Response to reviewers","response-to-reviewers");sect("Competing interests","conflicts")}
    else{block(tr("The identifying cover letter is omitted from the anonymous copy.","La carta identificativa se omite de la copia anónima."))}
  }
  else if mode=="cv"{
    if named{title();if available("author-bios") or available("curriculum-vitae"){heading(numbering:none,tr("Curriculum vitae","Currículum vitae"));s("author-bios");s("curriculum-vitae")}}
    else{block(tr("Identifying curricula vitae are omitted from the anonymous copy.","Los currículos identificativos se omiten de la copia anónima."))}
  }
  else if mode=="supplement"{title();sect("Supplementary material","supplement");public();manual()}
  else{
    title()
    if named{ident();private()}
    if mode=="review-copy"{front()}
    else if available("abstract") or meta.keywords_list.len()>0{block(width:100%,[#tr("Abstract supplied separately.","Resumen entregado por separado.")])}
    show:oni-figures.with(layout:p=>if p.kind==image{image-layout(p)}else{oni-figure-layout(p)})
    let body=s("body")
    let ai=if named{s("ai-methods")}else{s("ai-methods-blind")}
    if has(body) and has(ai){
      let children=body.at("children",default:(body,))
      let j=children.position(x=>x.func()==heading and ("method","métod").any(v=>lower(number-text(x.body)).contains(v)))
      if j==none{body;block([#tr("AI use in methods:","Uso de IA en métodos:") #ai])}
      else{children.slice(0,j+1).join();block([#tr("AI use in methods:","Uso de IA en métodos:") #ai]);children.slice(j+1).join()}
    }else{body}
    s("tables")
    s("figures")
    if available("notes"){block(width:100%,[#strong[Additional explanatory material:] #s("notes")])}
    public()
    manual()
    if available("appendix"){pagebreak(weak:true);appendix()}
    if mode=="review-copy"{
      if available("supplement"){pagebreak(weak:true);sect("Supplementary material","supplement")}
      if named and ("cover-letter","response-to-reviewers","curriculum-vitae").any(available){
        pagebreak(weak:true)
        sect("Cover letter","cover-letter")
        sect("Response to reviewers","response-to-reviewers")
        sect("Curriculum vitae","curriculum-vitae")
      }
    }else{
      if available("supplement"){block(width:100%,text(size:10pt,style:"italic",[Supporting material is supplied separately.]))}
      if named and ("cover-letter","curriculum-vitae","author-bios").any(available){block(width:100%,text(size:10pt,style:"italic",[Cover letter and curriculum vitae are supplied separately.]))}
    }
  }
}
