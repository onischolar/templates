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
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):set text(style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:l([Table],[Tabla]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,strong(value))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([The authors declare no competing interests.],[Los autores declaran no tener conflictos de interés.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([No funding was received.],[No se recibió financiación.])}
  let refs(label:l([References],[Referencias]))=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,label)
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
      pair(l([Address],[Dirección]),g("correspondence_address"))
      pair(l([Telephone],[Teléfono]),g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Email],[Correo electrónico]),g("correspondence_email"))}
      support()
      field(l([Author contributions],[Contribuciones de autoría]),s("author-contributions"))
    }

  }
  let translated-abstract()={
    let groups=((if es{[Introduction]}else{[Introducción]},"translated-abstract-introduction"),(if es{[Objectives]}else{[Objetivos]},"translated-abstract-objective"),(if es{[Methods]}else{[Métodos]},"translated-abstract-methods"),(if es{[Results]}else{[Resultados]},"translated-abstract-results"),(if es{[Discussion]}else{[Discusión]},"translated-abstract-discussion"),(if es{[Conclusions]}else{[Conclusiones]},"translated-abstract-conclusion"))
    set text(lang:if es{"en"}else{"es"})
    if has(s("abstract-translated")) or groups.any(v=>has(s(v.last()))){
      heading(numbering:none,if es{[Abstract]}else{[Resumen]})
      if has(s("abstract-translated")){s("abstract-translated");parbreak()}
      for (label,key) in groups{pair(label,s(key))}
    }
    pair(if es{[Keywords]}else{[Palabras clave]},g("translated_keywords"))
  }
  let abstracts()={
    let groups=((l([Introduction],[Introducción]),"introduction-abstract"),(l([Objective],[Objetivos]),"abstract-objective"),(l([Materials and Methods],[Métodos]),"abstract-methods"),(l([Results],[Resultados]),"abstract-results"),(l([Discussion],[Discusión]),"abstract-discussion"),(l([Conclusion],[Conclusiones]),"abstract-conclusion"))
    if has(s("abstract")) or groups.any(v=>has(s(v.last()))) or has(s("abstract-background")) or has(s("abstract-conclusions")){
      heading(numbering:none,l([Abstract],[Resumen]))
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,k) in groups{
        if has(s(k)) or (k=="abstract-objective" and has(s("abstract-background"))){
          pair(label,[#s(k) #if k=="abstract-objective"{s("abstract-background")}])
        }
      }
      if has(s("abstract-conclusions")) and not has(s("abstract-conclusion")){pair(l([Conclusion],[Conclusiones]),s("abstract-conclusions"))}
    }
    if meta.keywords_list.len()>0{pair(l([Keywords],[Palabras clave]),meta.keywords_list.join("; "))}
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
      pair(l([Trial registration],[Registro del ensayo]),g("trial_registration"))
      field(l([AI in the research],[IA en la investigación]),s(if meta.is_blind{"ai-methods-blind"}else{"ai-methods"}))
    }
    let method-end=if idx.at(1)!=none {
      range(idx.at(1)+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)
    }else{none}
    for i in range(2){
      if i==1 and idx.at(1)==none{field(l([Objective],[Objetivo]),s("objective"))}
      if idx.at(i)==none and has(s(groups.at(i).at(1))){
        field(groups.at(i).first(),s(groups.at(i).at(1)))
        if i==1{disclosures()}
      }
    }
    for (i,e) in nodes.enumerate(){
      if idx.at(1)==i{field(l([Objective],[Objetivo]),s("objective"))}
      if method-end==i{disclosures()}
      e
      if i in idx {s(groups.at(idx.position(v=>v==i)).at(1));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){disclosures()}
    for i in range(2,groups.len()){
      if idx.at(i)==none{field(groups.at(i).first(),s(groups.at(i).at(1)))}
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
  let ai-statement()={
    let value=s(if meta.is_blind{"ai-declaration-blind"}else{"ai-declaration"})
    if has(value){field(l([AI declaration],[Declaración de uso de IA]),value)}
    else if g("ai_status")=="none"{field(l([AI declaration],[Declaración de uso de IA]),l([No AI tools were used.],[No se utilizaron herramientas de inteligencia artificial.]))}
  }
  let author-statements()={
    title()
    if named{
      field(l([Authorship declaration],[Declaración de responsabilidad de autoría]),s("authorship-declaration"))
      field(l([Author contributions],[Contribuciones de autoría]),s("author-contributions"))
      field(l([Ethics certificate],[Certificación de Comité de Ética]),s("ethics-certificate"))
      support()
      for a in authors{
        block(width:100%,sticky:true,a.name)
        v(18pt)
        line(length:55mm,stroke:.6pt)
        parbreak()
      }
    }
  }
  if mode=="title-page"{title-page()}
  else if mode=="declarations"{author-statements()}
  else if mode=="translation"{
    set text(lang:if es{"en"}else{"es"})
    title(value:g("translated_title"))
    if named{
      for a in authors{a.name;parbreak()}
      for u in orgs{u;parbreak()}
    }
    translated-abstract()
    if has(s("translated-body")){s("translated-body")}
    refs(label:if es{[References]}else{[Referencias]})
  }
  else if mode=="supplement"{title();supplement();refs()}
  else{
    if named{title-page();pagebreak(weak:true)}else{title();title(value:g("translated_title"))}
    abstracts()
    sections()
    s("tables")
    s("figures")
    field(l([Data availability],[Disponibilidad de datos]),s(if meta.is_blind{"data-availability-blind"}else{"data-availability"}))
    ai-statement()
    if not named and has(conflict-value){field(l([Conflict of interest],[Conflicto de intereses]),conflict-value)}
    refs()
    field(l([Figure legends],[Leyendas de figuras]),s("figure-legends"))
    if has(s("translated-body")){
      if mode=="complete"{pagebreak(weak:true);set text(lang:if es{"en"}else{"es"});title(value:g("translated_title"));s("translated-body")}
      else{block(width:100%,above:lead,l([The second language manuscript can be exported using Translated manuscript.],[La versión del manuscrito en el otro idioma se exporta con Manuscrito traducido.]))}
    }
    if has(s("appendix")){supplement(appendix-only:true)}
    if mode=="complete"{field(l([Supplementary material],[Material suplementario]),s("supplementary"));if named and (authors.len()>0 or ("authorship-declaration","author-contributions","ethics-certificate","acknowledgements").any(k=>has(s(k))) or has(fund) or has(conflict-value)){author-statements()}}
    else if has(s("supplementary")){block(width:100%,above:lead,l([Supplementary material is supplied separately. Choose Supplementary material.],[El material suplementario se entrega por separado. Seleccione Material suplementario.]))}
  }
}
