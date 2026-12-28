#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let es=meta.lang_code=="es"
  let l(en,spanish)=if es{spanish}else{en}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:l([Table],[Tabla]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,strong(value))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([The authors declare no competing interests.],[Los autores declaran no tener conflictos de interés.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([No funding was received.],[No se recibió financiación.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,l([References],[Referencias]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let support()=if named{
    field(l([Financial disclosure],[Financiamiento]),fund)
    field(l([Conflict of interest],[Conflicto de intereses]),conflict-value)
    field(l([Acknowledgments],[Agradecimientos]),s("acknowledgements"))
  }
  let title-page()={
    title()
    if has(g("translated_title")){title(value:g("translated_title"))}
    pair(l([Word count],[Recuento de palabras]),g("word_count"))
    if named {
      for a in authors {
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        parbreak()
        pair([Email],a.at("email",default:""))
        pair([ORCID],a.at("orcid",default:""))
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair(l([Corresponding author],[Autor de correspondencia]),a.name)
        pair([Email],a.at("email",default:""))
      }
      pair(l([Professions],[Profesiones]),g("author_professions"))
      pair(l([Address],[Dirección]),g("correspondence_address"))
      pair(l([Telephone],[Teléfono]),g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Email],[Correo electrónico]),g("correspondence_email"))}
      pair(l([Trial registration],[Registro de investigación]),g("trial_registration"))
      field(l([Author contributions],[Contribuciones de autoría]),s("author-contributions"))
      field(l([Data sharing conditions],[Condiciones para compartir datos]),s("data-sharing"))
      field(l([Financial disclosure],[Financiamiento]),fund)
      field(l([Conflict of interest],[Conflicto de intereses]),conflict-value)
      field(l([Authorship approval],[Aprobación de autoría]),s("authorship-approval"))
    }

  }
  let translated-abstract()={
    set text(lang:if es{"en"}else{"es"})
    let groups=((if es{[Objective]}else{[Objetivo]},"translated-abstract-objective"),(if es{[Subjects and Methods]}else{[Sujetos y Método]},"translated-abstract-methods"),(if es{[Results]}else{[Resultados]},"translated-abstract-results"),(if es{[Conclusions]}else{[Conclusiones]},"translated-abstract-conclusion"))
    if has(s("abstract-translated")) or groups.any(v=>has(s(v.last()))){
      heading(numbering:none,if es{[Abstract]}else{[Resumen]})
      if has(s("abstract-translated")){s("abstract-translated");parbreak()}
      for (label,key) in groups{pair(label,s(key))}
    }
    pair(if es{[Keywords]}else{[Palabras clave]},g("translated_keywords"))
  }
  let abstracts()={
    let groups=((l([Objective],[Objetivo]),"abstract-objective"),(l([Subjects and Methods],[Sujetos y Método]),"abstract-methods"),(l([Results],[Resultados]),"abstract-results"),(l([Conclusion],[Conclusiones]),"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,l([Abstract],[Resumen]))
      if has(s("abstract")){s("abstract");parbreak()}
      if has(s("abstract-background")){s("abstract-background");parbreak()}
      for (label,k) in groups{pair(label,s(k))}
      if has(s("abstract-conclusions")) and not has(s("abstract-conclusion")){pair(l([Conclusion],[Conclusiones]),s("abstract-conclusions"))}
    }
    if meta.keywords_list.len()>0{pair(l([Keywords],[Palabras clave]),meta.keywords_list.join(", "))}
    translated-abstract()
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=((l([Introduction],[Introducción]),"introduction",([Introduction],[Introducción])),(l([Materials and Methods],[Métodos]),"methods",([Materials and Methods],[Material and Methods],[Methods],[Métodos])),(l([Results],[Resultados]),"results",([Results],[Resultados])),(l([Discussion],[Discusión]),"discussion",([Discussion],[Discusión])),(l([Study Limitations],[Limitaciones]),"limitations",([Study Limitations],[Limitations],[Limitaciones])),(l([Conclusion],[Conclusiones]),"conclusion",([Conclusion],[Conclusions],[Conclusiones])))
    let idx=groups.map(d=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in d.at(2)))
    let disclosures()={
      field(l([Ethical approval],[Aprobación ética]),s(if meta.is_blind{"ethics-blind"}else{"ethics"}))
      field(l([Informed consent],[Consentimiento informado]),s(if meta.is_blind{"consent-blind"}else{"consent"}))
      field(l([Statistics],[Estadística]),s("statistics"))
      field(l([AI in the research],[IA en la investigación]),s("ai-methods"))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
        if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if method-end==i{disclosures()}
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none{field(groups.at(i).first(),s(groups.at(i).at(1)))}
    }
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if mode=="complete"{l([is included in the separate display pages.],[se incluye en las páginas de ilustraciones.])}else if kind==table{l([is supplied separately. Select Separate tables.],[se entrega por separado. Elija Tablas independientes.])}else{l([is supplied separately. Select Separate figures.],[se entrega por separado. Elija Figuras independientes.])}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:l([Table],[Tabla]),body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#l([Unnumbered table],[Tabla sin numerar]) #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (i>0 or mode not in ("tables","figures","legends")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{cap;p.body}
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let supplement(appendix-only:false)={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #l([Appendix],[Anexo]) #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:l([Appendix],[Anexo]))
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#l([Appendix],[Anexo])]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
          e
        }
      }
    }
    if not appendix-only{field(l([Supplementary material],[Material suplementario]),s("supplementary"))}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{
    title(value:l([Commitment letter content],[Contenido de la Carta de Compromiso]))
    title()
    if named{
      field(l([Commitment letter],[Carta de Compromiso]),s("cover-letter"))
      support()
      field(l([Data sharing conditions],[Condiciones para compartir datos]),s("data-sharing"))
      field(l([Suggested reviewers],[Revisores sugeridos]),s("suggested-reviewers"))
      field(l([AI disclosure],[Declaración sobre el uso de inteligencia artificial]),s("ai-declaration"))
      for a in authors{block(width:100%,sticky:true,[#a.name #a.at("email",default:"")]);v(18pt);line(length:55mm,stroke:.6pt);parbreak()}
    }
  }
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures","legends"){
    set footnote.entry(separator:none)
    capture({sections();s("tables");s("figures")},source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode=="legends"{field(l([Figure legends],[Leyendas de figuras]),s("figure-legends"))}
  }
  else{
    if named and mode=="complete"{title-page();pagebreak(weak:true)}
    title()
    if has(g("translated_title")){title(value:g("translated_title"))}
    if named and mode!="complete"{for a in authors{a.name;parbreak()};for u in orgs{u;parbreak()}}
    field(l([What is known about the subject of this study?],[¿Qué se sabe del tema que trata este estudio?]),s("what-known"))
    field(l([What does this study add to what is known?],[¿Qué aporta este estudio a lo ya conocido?]),s("what-new"))
    abstracts()
    pair(l([Trial registration],[Registro de investigación]),g("trial_registration"))
    if has(s("body")) and (has(s("abstract")) or has(s("abstract-objective"))){pagebreak(weak:true)}
    capture(sections())
    capture({s("tables");s("figures")},notices:false)
    field(l([Data availability],[Disponibilidad de datos]),s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    if named{field(l([Acknowledgments],[Agradecimientos]),s("acknowledgements"))}
    else if has(conflict-value){field(l([Conflict of interest],[Conflicto de intereses]),conflict-value)}
    if meta.is_blind{field(l([Data sharing conditions],[Condiciones para compartir datos]),s("data-sharing-blind"))}
    field(l([Declaration Regarding the Use of AI and AI-Assisted Technologies],[Declaración sobre el uso de inteligencia artificial]),s(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"}))
    refs()
    if mode=="complete"{replay(table);replay(image)}else{
      if has(s("tables")){block(width:100%,above:lead,l([Tables are supplied separately. Choose Separate tables.],[Las tablas se entregan por separado. Elija Tablas independientes.]))}
      if has(s("figures")){block(width:100%,above:lead,l([Figures are supplied separately. Choose Separate figures.],[Las figuras se entregan por separado. Elija Figuras independientes.]))}
    }

    if has(s("figure-legends")){pagebreak(weak:true);field(l([Figure legends],[Leyendas de figuras]),s("figure-legends"))}
    if mode=="complete"{supplement()}
    if mode!="complete" and (has(s("appendix")) or has(s("supplementary"))){block(width:100%,above:lead,[#l([Supplementary material is provided separately. Choose Supplementary material.],[El material suplementario se presenta por separado. Seleccione Material suplementario.])])}
    if named and mode=="complete"{field(l([Commitment letter],[Carta de Compromiso]),s("cover-letter"))}
  }
}
