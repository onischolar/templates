#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k)=meta.at(k,default:"")
  let mode=meta.at("document_mode",default:"main")
  let complete=mode=="complete"
  let named=not meta.is_blind and mode in ("main","complete","title-page","cover")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let es=meta.lang_code!="en"
  let l(a,b)=if es{a}else{b}
  let lead=11pt*23/20*1.5 - 11pt
  set par(first-line-indent:0pt,justify:true,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:14pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:5).or(heading.where(level:6)):set text(weight:"regular")
  show figure.where(kind:image):set figure(supplement:l([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tabla],[Table]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:(x:5pt,y:6pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    [*#label:* #value]
    parbreak()
  }
  let title-line(t:meta.title)=if has(t) {block(width:100%,below:12pt,sticky:true,text(size:11pt,weight:"bold",t))}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading[ #l([Referencias],[References])]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead)}
    else {s("bib_manual")}
  }
  let title-page()={
    title-line()
    title-line(t:if has(g("translated_title")){g("translated_title")}else{meta.at("title_en",default:"")})
    if named {
      let degrees=g("author_degrees").split(";")
      for (i,a) in authors.enumerate() {
        [#a.name#if has(degrees.at(i,default:"")) {[, #degrees.at(i)]}#if units(a).len()>0 {super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if has(g("author_roles").replace("; ",";").split(";").at(i,default:"")){super(numbering("a",i+1))}]
        parbreak()
      }
      for (i,u) in orgs.enumerate() { [#super(str(i+1)) #u];parbreak() }
      for a in authors.filter(a=>a.at("corresponding",default:false)) {
        pair(l([Correspondencia],[Corresponding author]),a.name)
        pair([Email],a.at("email",default:""))
        pair(l([Dirección postal],[Postal address]),a.at("address",default:""))
      }
      for (i,v) in g("author_roles").replace("; ",";").split(";").enumerate(){if has(v){[#super(numbering("a",i+1)) #v];parbreak()}}
      for (label,key) in ((l([Dirección],[Postal address]),"correspondence_address"),(l([Teléfono],[Telephone]),"correspondence_phone"),(l([Título abreviado],[Running title]),"short_title"),(l([Título abreviado traducido],[Translated running title]),"translated_short_title"),(l([Registro del ensayo],[Trial registration]),"trial_registration")){
        pair(label,g(key))
      }
      field(l([Financiamiento],[Funding]),s("funding"))
      field(l([Conflictos de interés],[Competing interests]),s("competing-interests"))
    }
  }
  let abstracts()={
    let main-groups=((l([Introducción],[Background]),"abstract-background"),(l([Hipótesis u objetivo],[Hypothesis or Aim]),"abstract-objective"),(l([Métodos],[Methods]),"abstract-methods"),(l([Resultados],[Results]),"abstract-results"),(l([Conclusiones],[Conclusions]),"abstract-conclusion"))
    if has(s("abstract")) or has(s("abstract-conclusions")) or main-groups.any(x=>has(s(x.last()))) {
      heading(l([Resumen],[Abstract]))
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,key) in main-groups{pair(label,if key=="abstract-conclusion"{(s(key),s("abstract-conclusions")).filter(has).join([ ])}else{s(key)})}
    }
    if meta.keywords_list.len()>0{pair(l([Palabras clave],[Keywords]),meta.keywords_list.join("; "))}
    let translated=((l([Background],[Introducción]),"abstract-en-background"),(l([Hypothesis or Aim],[Hipótesis u objetivo]),"abstract-en-objective"),(l([Methods],[Métodos]),"abstract-en-methods"),(l([Results],[Resultados]),"abstract-en-results"),(l([Conclusions],[Conclusiones]),"abstract-en-conclusion"))
    if has(s("abstract-en")) or translated.any(x=>has(s(x.last()))) {
      title-line(t:if has(g("translated_title")){g("translated_title")}else{meta.at("title_en",default:"")})
      heading(l([Abstract],[Resumen]))
      if has(s("abstract-en")){s("abstract-en");parbreak()}
      for (label,key) in translated{pair(label,s(key))}
    }
    let terms=meta.at("keywords_en_list",default:())
    if terms.len()>0{pair(l([Keywords],[Palabras clave]),terms.join("; "))}
    else{pair(l([Keywords],[Palabras clave]),g("translated_keywords"))}
    for (label,key) in ((l([Número de figuras],[Figures]),"figure_count"),(l([Número de tablas],[Tables]),"table_count"),(l([Número de palabras],[Word count]),"word_count")){pair(label,g(key))}
  }
  let declarations()={
    if named{
      for (label,key) in ((l([Agradecimientos],[Acknowledgments]),"acknowledgements"),(l([Contribución de autoría],[Author contributions]),"author-contributions"),(l([Disponibilidad de datos],[Data availability]),"data-availability")){field(label,s(key))}
    }else{
      field(l([Conflictos de interés],[Competing interests]),s("competing-interests-blind"))
      field(l([Disponibilidad de datos],[Data availability]),s("data-availability-blind"))
    }
  }
  let method-disclosure()={
    field(l([Aprobación ética],[Ethics approval]),s(if meta.is_blind {"ethics-blind"} else {"ethics"}),level:2)
    field(l([Consentimiento informado],[Informed consent]),s(if meta.is_blind {"consent-blind"} else {"consent"}),level:2)
    field(l([Declaración de IA],[AI disclosure]),s("ai-disclosure"),level:2)
  }
  let narrative()={
    let body=s("body")
    let nodes=if has(body) {body.at("children",default:(body,))}else{()}
    let groups=((l([Introducción],[Introduction]),"introduction",([Introducción],[Introduction])),(l([Métodos],[Methods]),"methods",([Métodos],[Methods],[Materiales y métodos],[Material y métodos],[Pacientes y métodos],[Materials and Methods],[Patients and Methods])),(l([Resultados],[Results]),"results",([Resultados],[Results])),(l([Discusión],[Discussion]),"discussion",([Discusión],[Discussion])),(l([Limitaciones],[Limitations]),"limitations",([Limitaciones],[Limitations])),(l([Conclusiones],[Conclusions]),"conclusions",([Conclusiones],[Conclusions])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let emit(i)={
      field(groups.at(i).first(),s(groups.at(i).at(1)))
      if i==1 {method-disclosure()}
    }
    for i in range(2) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
    let method-end=if idx.at(1)!=none{
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for (i,e) in nodes.enumerate() {
      if method-end==i{method-disclosure()}
      e
      if i in idx {
        let n=idx.position(v=>v==i)
        s(groups.at(n).at(1))
        parbreak()
      }
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))) {method-disclosure()}
    for i in range(2,groups.len()) {
      if idx.at(i)==none and has(s(groups.at(i).at(1))) {emit(i)}
    }
  }
  let supplied=("appendix","supplementary","supplementary-references").any(k=>has(s(k)))
  let supplementary()={
    let doc=s("appendix")
    if has(doc) {
      set heading(numbering:"A.1",supplement:l([Apéndice],[Appendix]))
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1) {heading[ #l([Apéndice],[Appendix])]}
      for e in nodes {
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 {
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(part,1)
          set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    field(l([Material suplementario],[Supplementary material]),s("supplementary"))
    field(l([Referencias suplementarias],[Supplementary references]),s("supplementary-references"))
  }
  let paragraphs(c,art:false)=if not has(c){()}else{c.at("children",default:(c,)).fold(([],),(out,el)=>if el.func()==parbreak {out+([],)} else if art and ((el.has("child") and el.child.func()==(context none).func()) or el.func() in (figure,table)){out.slice(0,-1)+(out.last()+el,[],)} else {out.slice(0,-1)+(out.last()+el,)}).filter(c=>c!=[])}
  let references(c)={
    if not has(c){return ()}
    if c.func()==ref {return (c.target,)}
    let children=c.at("children",default:())
    if c.has("body") {children.push(c.body)}
    if c.has("child") {children.push(c.child)}
    children.map(references).flatten()
  }
  let art-chunk(i,c)={
    show figure:f=>[#if f.has("label"){pdf.artifact([#metadata((i,f.label))<source-art-position>])}#f]
    c
    parbreak()
  }
  let place-art(c)=context {
    let chunks=("tables","figures").map(s).filter(has).map(v=>paragraphs(v,art:true)).flatten().enumerate().map(((i,c))=>art-chunk(i,c))
    let labels=query(<source-art-position>).map(m=>m.value)
    let used=()
    for paragraph in paragraphs(c) {
      paragraph
      parbreak()
      let next=references(paragraph).map(t=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().filter(i=>labels.filter(m=>m.last()==t).map(m=>m.first()).dedup().len()==1)).flatten().dedup().filter(i=>i not in used)
      for i in next {chunks.at(i)}
      used+=next
    }
    for (i,chunk) in chunks.enumerate().filter(((i,c))=>i not in used) {chunk}
  }
  let art-data(f,group)=context {
    let p=oni-parts(f)
    let data=if p==none {(body:f.body,title:if f.caption==none {none}else{f.caption.body},translated:none,note:none,footnotes:none)} else {p}
    pdf.artifact([#metadata((kind:f.kind,n:f.counter.at(f.location()).first(),numbering:f.numbering,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,group:group))<art-item>])
  }
  let raw-data(t,group)=pdf.artifact([#metadata((kind:table,n:none,numbering:none,supplement:l([Tabla],[Table]),body:t,title:none,translated:none,note:none,footnotes:none,group:group))<art-item>])
  let capture(c,source-only:false,group:0)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      art-data(f,group)
      let num=if f.numbering!=none {numbering(f.numbering,f.counter.at(f.location()).first())} else {[]}
      if not source-only {block(above:6pt,below:6pt,[#f.supplement #num #l([se incluye en la exportación independiente.],[is supplied in the separate export.])])}
    }
    show table:t=>{raw-data(t,group);if not source-only{pdf.artifact(block(above:6pt,below:6pt,l([La tabla sin número se incluye en la exportación de tablas.],[The unnumbered table is supplied in Separate tables.])))}}
    if source-only {
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  set footnote.entry(separator:none) if mode in ("artwork","tables")
  show footnote.entry:e=>context if mode not in ("artwork","tables") or not query(<source-note>).any(m=>m.value==e.note.location()) {e}
  let replay(kind:none,legend:false,fresh:true,group:none)=context {
    for (i,item) in query(<art-item>).map(m=>m.value).filter(v=>(kind==none or v.kind==kind) and (group==none or v.group==group)).enumerate() {
      if fresh and (i>0 or (not legend and mode not in ("artwork","tables"))) {pagebreak(weak:true)}
      let caption-label=item.supplement
      let title=if item.numbering!=none and item.n!=none {block(width:100%,below:5pt,sticky:kind==table or item.kind==table,[#strong[#caption-label #numbering(item.numbering,item.n).] #if item.title!=none {item.title}])} else {item.title}
      if item.kind==table {title}
      if not legend {if item.kind==table {item.body} else {align(center,item.body)}}
      if item.kind==image {title}
      if item.translated!=none {block(item.translated)}
      if item.note!=none {block(item.note)}
      item.footnotes
    }
  }
  let figure-legends()=context {
    if query(<art-item>).any(m=>m.value.kind==image) or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading[ #l([Leyendas de figuras],[Figure legends])]
      replay(kind:image,legend:true,fresh:false)
      if has(s("figure-legends")) {s("figure-legends")}
    }
  }
  let table-legends()=context {
    if query(<art-item>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(l([Leyendas de tablas],[Table legends]));replay(kind:table,legend:true,fresh:false)}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{title-line();if named{field(l([Carta de presentación],[Cover letter]),s("cover-letter"))}}
  else if mode=="supplement"{title-line();supplementary();refs()}
  else if mode in ("artwork","tables"){capture(place-art(narrative()),source-only:true);replay(kind:if mode=="tables"{table}else{image})}
  else{
    if named{title-page();pagebreak(weak:true)}else{title-line()}
    abstracts()
    if has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0{pagebreak(weak:true)}
    field(l([Abreviaturas],[Abbreviations]),s("abbreviations"))
    capture(place-art(narrative()))
    declarations()
    refs()
    figure-legends()
    table-legends()
    if complete{replay(kind:table);replay(kind:image)}
    if supplied{if complete{pagebreak(weak:true);supplementary()}else{l([El material suplementario se exporta por separado. Seleccione Material suplementario.],[Supplementary material is supplied separately. Choose Supplementary material.])}}
    if named and has(s("cover-letter")){if complete{field(l([Carta de presentación],[Cover letter]),s("cover-letter"))}else{l([Seleccione Carta de presentación para exportar la carta.],[Choose Cover letter to export the letter.])}}
  }
}
