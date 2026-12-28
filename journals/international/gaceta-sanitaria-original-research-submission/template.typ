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
  let lead=8.7pt
  let en=meta.lang_code=="en"
  let l(es,english)=if en{english}else{es}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:lead+6pt,below:lead,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#if h.level>=3{emph(h.body)}else{h.body}]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tabla],[Table]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(stroke:none,align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[*#label:* #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,strong(value)))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([Ninguno.],[None.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([Sin financiación.],[No funding.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([Bibliografía],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{l([se presenta en las tablas.],[appears in the tables.])}else{l([se presenta en el archivo de figuras.],[is supplied in the figure file.])}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,[#f.supplement #n #destination(f.kind)])}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:l([Tabla],[Table]),body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(above:6pt,[#[#l([Tabla sin número],[Unnumbered table])] #destination(table)])}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (mode in ("tables","figures") and i>0 or kind in (table,image) and mode in ("main","complete")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}
      if kind==table{
        cap
        if not legend{
          counter("local-table-notes").update(0)
          context {
            {show footnote:f=>{
              counter("local-table-notes").step()
              context {let mark=numbering("a",counter("local-table-notes").get().first())
                [#super(mark)#metadata((table:i,mark:mark,loc:f.location(),body:f.body))<local-table-note>]}
            };p.body}
            if p.note!=none{block(p.note)}
            context for item in query(<local-table-note>).filter(m=>m.value.table==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
          }
        }
      }
      else{if not legend{align(center,p.body)};cap}
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let supplement()={
    let doc=s("appendix")
    if has(doc){
      set heading(numbering:(..ns)=>if ns.pos().len()==1{[ #l([Anexo],[Appendix]) #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:l([Anexo],[Appendix]))
      counter(heading).update(0)
      let nodes=doc.at("children",default:(doc,))
      let part=0
      if not nodes.any(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1){heading[#l([Anexo],[Appendix])]}
      for e in nodes{
        if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
          part+=1
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          e
        }else{
          let letter=calc.max(1,part)
          set figure(numbering:n=>numbering("A.1",letter,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",letter,n))
          set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
          e
        }
      }
    }
    field(l([Material suplementario],[Supplementary material]),s("supplementary"))
  }
  let title-page()={
    title()
    if has(g("translated_title")){title(value:g("translated_title"))}
    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}]
        if has(a.at("orcid",default:"")){[ — ORCID: #a.at("orcid")]}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair(l([Correspondencia],[Corresponding author]),a.name)
        pair(l([Correo electrónico],[Email]),a.at("email",default:""))
      }
      pair(l([Dirección postal],[Postal address]),g("correspondence_address"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Correo electrónico],[Email]),g("correspondence_email"))}
      pair(l([Perfil social],[Social profile]),g("social_profile"))
      field(l([Contactos adicionales],[Additional author contacts]),s("author-contacts"))
      field(l([Contribuciones de autoría],[Author contributions]),s("author-contributions"))
      field(l([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
      field(l([Financiación],[Funding]),fund)
      field(l([Conflictos de intereses],[Competing interests]),conflict-value)
      field(l([Declaración de transparencia],[Transparency declaration]),s("transparency"))
    }
    pair(l([Palabras del texto],[Main text words]),g("word_count"))
    pair(l([Palabras del resumen en español],[Spanish abstract words]),g("es_abstract_words"))
    pair(l([Palabras del resumen en inglés],[English abstract words]),g("en_abstract_words"))
    pair(l([Registro],[Registration]),g("trial_registration"))
  }
  let abstract-group(translated:false)={
    let english=if translated{not en}else{en}
    let prefix=if translated{"abstract-translation"}else{"abstract"}
    let lab=if english{([Objective],[Methods],[Results],[Conclusions])}else{([Objetivo],[Métodos],[Resultados],[Conclusiones])}

    let keys=("-background","-objective","-methods","-results","-conclusion").map(k=>prefix+k)
    let present=has(s(prefix)) or keys.any(k=>has(s(k)))
    set text(lang:if english{"en"}else{"es"})
    let value=if translated{g("translated_title")}else{meta.title}
    if not translated or present or has(g("translated_keywords")){title(value:value)}
    if not translated and mode=="main" and named and authors.len()>0{
      authors.map(a=>a.name).join([, ]);parbreak()
      l([Para el envío anónimo, active la revisión anónima.],[For blinded submission, enable anonymous review.]);parbreak()
    }
    if present{
      heading(numbering:none,if english{[Abstract]}else{[Resumen]})
      if has(s(prefix)){s(prefix);parbreak()}
      if has(s(keys.at(0))) or has(s(keys.at(1))){
        let objectives=if has(s(keys.at(0))) and has(s(keys.at(1))){[#s(keys.at(0)) #s(keys.at(1))]}else if has(s(keys.at(0))){s(keys.at(0))}else{s(keys.at(1))}
        pair(lab.first(),objectives)
      }
      for i in range(1,4){pair(lab.at(i),s(keys.at(i+1)))}
    }
    let kw=if translated{g("translated_keywords")}else{meta.keywords_list.join("; ")}
    if has(kw){pair(if english{[Keywords]}else{[Palabras clave]},kw)}
    if not translated{pair(if english{[Registration]}else{[Registro]},g("trial_registration"))}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let headings=(l([Introducción],[Introduction]),l([Métodos],[Methods]),l([Resultados],[Results]),l([Discusión],[Discussion]))
    let aliases=(([Introducción],[Introduction]),([Métodos],[Methods],[Material y métodos],[Material y Métodos],[Sujetos y métodos],[Materials and Methods],[Material and Methods],[Subjects and methods]),([Resultados],[Results]),([Discusión],[Discussion],[Discusión/Conclusiones],[Discussion/Conclusions]))
    let keys=("introduction","methods","results","discussion")
    let idx=aliases.map(a=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in a))
    let method-extra()={
      field(l([Ética],[Ethics]),s(if named{"ethics"}else{"ethics-blind"}),level:2)
      field(l([Consentimiento informado],[Informed consent]),s(if named{"consent"}else{"consent-blind"}),level:2)
      field(l([Análisis de género],[Gender analysis]),s("gender-analysis"),level:2)
    }
    let section-end(i)=if i==none{none}else{range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:nodes.at(j).at("level",default:1))==1)}
    let method-end=section-end(idx.at(1))
    let discussion-end=section-end(idx.at(3))
    let discussion-extra()={s("limitations");parbreak();s("conclusion");parbreak()}
    for i in range(2){
      if idx.at(i)==none and has(s(keys.at(i))){field(headings.at(i),s(keys.at(i)));if i==1{method-extra()}}
    }
    let emitted-results=false
    for (i,e) in nodes.enumerate(){
      if i==idx.at(3) and idx.at(2)==none and has(s("results")){field(headings.at(2),s("results"));emitted-results=true}
      if method-end==i{method-extra()}
      if discussion-end==i{discussion-extra()}
      e
      if i in idx{s(keys.at(idx.position(v=>v==i)));parbreak()}
    }
    if (idx.at(1)!=none and method-end==none) or (idx.at(1)==none and not has(s("methods"))){method-extra()}
    if idx.at(2)==none and not emitted-results{field(headings.at(2),s("results"))}
    if idx.at(3)==none and (has(s("discussion")) or has(s("limitations")) or has(s("conclusion"))){heading(headings.at(3));s("discussion");parbreak();discussion-extra()}
    else if idx.at(3)!=none and discussion-end==none{discussion-extra()}
  }
  let summary-box()={
    let items=((l([¿Qué se sabe sobre el tema?],[What is known about this topic?]),"what-known"),(l([¿Qué añade el estudio realizado a la literatura?],[What does this study add to the literature?]),"what-adds"),(l([¿Cuáles son las implicaciones de los resultados obtenidos?],[What are the implications of the findings?]),"implications"))
    if items.any(x=>has(s(x.last()))) or ("body","introduction","methods","results","discussion").any(k=>has(s(k))){
      block(width:100%,stroke:0.6pt,inset:9pt,above:12pt,below:8pt,{
        for (label,k) in items{strong(label);parbreak();s(k);parbreak()}
      })
    }
  }
  let combined()={sections();s("tables");s("figures")}
  let cover()=if named{
    title(value:l([Carta de presentación],[Cover letter]))
    title()
    field(l([Carta de presentación],[Cover letter]),s("cover-letter"))
    field(l([Declaración de transparencia],[Transparency declaration]),s("transparency"))
    field(l([Conflictos de intereses],[Competing interests]),conflict-value)
    field(l([Contribuciones de autoría],[Author contributions]),s("author-contributions"))
    field(l([Personas revisoras propuestas],[Suggested reviewers]),s("suggested-reviewers"))
    for a in authors{a.name;parbreak()}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode=="graphical"{title();s("graphical-abstract")}
  else if mode in ("tables","figures","legends"){
    capture(combined(),source-only:true)
    replay(if mode=="tables"{table}else{image},legend:mode=="legends")
    if mode in ("figures","legends"){field(l([Leyendas de figuras],[Figure legends]),s("figure-legends"))}
  }
  else{
    if mode=="complete" and (authors.len()>0 or has(g("translated_title")) or ("abstract","body","introduction","methods","results","discussion").any(k=>has(s(k)))){title-page();pagebreak(weak:true)}
    abstract-group()
    if has(s("abstract-translation")) or ("-background","-objective","-methods","-results","-conclusion").any(k=>has(s("abstract-translation"+k))){pagebreak(weak:true);abstract-group(translated:true)}
    else if has(g("translated_keywords")){abstract-group(translated:true)}
    if ("body","introduction","methods","results","discussion").any(k=>has(s(k))) and ("abstract","abstract-objective","abstract-background","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){pagebreak(weak:true)}
    capture(combined())
    field(l([Disponibilidad de datos],[Data availability]),s(if named{"data-availability"}else{"data-availability-blind"}))
    field(l([Declaración de IA],[AI disclosure]),s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
    if meta.is_blind{field(l([Conflictos de intereses],[Competing interests]),conflict-value)}
    refs()
    replay(table)
    if mode=="complete"{replay(image);supplement();field(l([Resumen gráfico],[Graphical abstract]),s("graphical-abstract"))}
    else{
      replay(image,legend:true)
      if ("appendix","supplementary").any(k=>has(s(k))){l([El material suplementario se entrega por separado. Seleccione Material suplementario.],[Supplementary material is submitted separately. Choose Supplementary material.]);parbreak()}
      if has(s("graphical-abstract")){l([Seleccione Resumen gráfico para el archivo independiente.],[Choose Graphical abstract for the separate file.]);parbreak()}
    }
    field(l([Leyendas de figuras],[Figure legends]),s("figure-legends"))
    if mode=="main" and named and (authors.len()>0 or ("funding","acknowledgements","author-contributions","transparency","cover-letter","suggested-reviewers").any(k=>has(s(k))) or has(fund) or has(conflict-value)){l([Los datos de autoría y las declaraciones se entregan en Primera página y Carta de presentación.],[Author details and declarations are supplied in the Title page and Cover letter exports.]);parbreak()}
    if mode=="complete" and named{field(l([Carta de presentación],[Cover letter]),s("cover-letter"));field(l([Personas revisoras propuestas],[Suggested reviewers]),s("suggested-reviewers"))}
    summary-box()
  }
}
