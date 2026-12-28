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
  let lead=1.8pt
  let en=meta.lang_code=="en"
  let l(es,english)=if en{english}else{es}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading.where(level:1):h=>context block(width:100%,above:10pt,below:4pt,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  show heading.where(level:2).or(heading.where(level:3),heading.where(level:4),heading.where(level:5),heading.where(level:6)):h=>context block(width:100%,above:10pt,below:4pt,sticky:true,align(left,[#if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}#h.body]))
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Tabla],[Table]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:5pt,y:5pt))
  show table.cell:set text(size:10pt)
  let note-mark(n)=("*","†","‡","§","||","¶").at(calc.rem(n - 1,6))*(calc.floor((n - 1)/6)+1)
  show table.cell:set footnote(numbering:note-mark)
  show table.cell:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show strong:it=>it.body
  set list(marker:[-])
  let field(label,value,level:1)=if has(value){heading(level:level,numbering:none,label);value;parbreak()}
  let pair(label,value)=if has(value){[#label: #value];parbreak()}
  let title(value:meta.title)=if has(value){block(width:100%,below:lead,sticky:true,align(left,value))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let conflict=if meta.is_blind{s("competing-interests-blind")}else{s("competing-interests")}
  let conflict-value=if has(conflict){conflict}else if g("conflict_status")=="none"{l([Ninguno.],[None.])}
  let fund=if has(s("funding")){s("funding")}else if g("funding_status")=="none"{l([Sin financiación.],[No funding.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,l([Bibliografía],[References]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let ai-value=if not named{s("ai-declaration-blind")}else{s("ai-declaration")}
  let art-data(f)=context{
    let p=oni-parts(f)
    if p==none{return}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<art-item>])
  }
  let destination(kind)=if kind==table{l([aquí — véase archivo de tablas.],[here — see separate tables.])}else{l([aquí — véase archivo de figuras.],[here — see separate figures.])}
  let capture(content,source-only:false,notices:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-data(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      if not source-only and notices{block(width:100%,above:6pt,below:6pt,align(left,[#f.supplement #n #destination(f.kind)]))}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:l([Tabla],[Table]),body:t,title:none,translated:none,note:none,footnotes:none))<art-item>
      #if not source-only and notices{block(width:100%,above:6pt,align(left,[#l([Tabla sin número],[Unnumbered table]) #destination(table)]))}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<local-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<inline-note>).any(m=>m.value==e.note.location()) and (mode not in ("tables","figures","legends") or not query(<source-note>).any(m=>m.value==e.note.location())){e}
  let replay(kind,legend:false)=context{
    set par(leading:lead,spacing:lead,first-line-indent:0pt)
    for (i,p) in query(<art-item>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if (mode in ("tables","figures") and i>0 or kind in (table,image) and mode in ("main","complete")) and not legend{pagebreak(weak:true)}
      let cap=if p.n==none{p.title}else{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#p.supplement #p.n. #p.title])}
      if kind==table{
        cap
        if not legend{
          counter("local-table-notes").update(0)
          context {
            {show footnote:f=>{
              counter("local-table-notes").step()
              context {let mark=note-mark(counter("local-table-notes").get().first())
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
    title(value:g("translated_title"))
    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]
        if has(a.at("orcid",default:"")){[ — ORCID: #a.at("orcid")]}
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        pair(l([Correspondencia],[Corresponding author]),a.name)
        pair(l([Correo electrónico],[Email]),a.at("email",default:""))
      }
      pair(l([Dirección postal],[Postal address]),g("correspondence_address"))
      if not authors.filter(a=>a.at("corresponding",default:false)).any(a=>a.at("email",default:"")==g("correspondence_email")){pair(l([Correo electrónico],[Email]),g("correspondence_email"))}
      pair([Títulos académicos y especialidades],g("author_degrees"))
      pair([Fecha de envío],g("submission_date"))
      pair([Registro Nacional de Investigaciones en Salud (RENIS)],g("research_registry"))
      field(l([Contactos adicionales],[Additional author contacts]),s("author-contacts"))
      field(l([Participación de cada persona autora],[Author contributions]),s("author-contributions"))
      field(l([Financiación],[Funding]),fund)
      field(l([Conflicto de intereses],[Competing interests]),conflict-value)
    }
  }
  let abstract-group(translated:false)={
    let english=if translated{not en}else{en}
    let prefix=if translated{"abstract-translation"}else{"abstract"}
    let keys=("-background","-objective","-methods","-results","-conclusion").map(k=>prefix+k)
    let present=has(s(prefix)) or keys.any(k=>has(s(k)))
    set text(lang:if english{"en"}else{"es"})
    if not translated or present or has(g("translated_keywords")){title(value:if translated{g("translated_title")}else{meta.title})}
    if not translated and mode=="main" and named and authors.len()>0{authors.map(a=>a.name).join([, ]);parbreak()}
    if present{
      heading(numbering:none,if english{[Abstract]}else{[Resumen]})
      if has(s(prefix)){s(prefix);parbreak()}
      for (i,lab) in (if english{([Introduction],[Objectives],[Methods],[Results],[Discussion])}else{([Introducción],[Objetivos],[Métodos],[Resultados],[Discusión])}).enumerate(){pair(lab,s(keys.at(i)))}
    }
    let kw=if translated{g("translated_keywords")}else{meta.keywords_list.join("; ")}
    if has(kw){pair(if english{[Keywords]}else{[Palabras clave]},kw)}
  }
  let sections()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let heads=(l([Introducción],[Introduction]),l([Métodos],[Methods]),l([Resultados],[Results]),l([Discusión],[Discussion]))
    let aliases=(([Introducción],[Introduction]),([Métodos],[Methods],[Método],[Materiales y métodos]),([Resultados],[Results]),([Discusión],[Discussion]))
    let keys=("introduction","methods","results","discussion")
    let extra(i)=if i==1{field(l([Consideraciones éticas],[Ethical considerations]),s(if named{"ethics"}else{"ethics-blind"}),level:2);field(l([Consentimiento informado],[Informed consent]),s(if named{"consent"}else{"consent-blind"}),level:2)}else if i==3{
      s("limitations");parbreak()
      s("conclusion");parbreak()
      field(l([Relevancia para políticas e intervenciones sanitarias],[Relevance to health policies and interventions]),s("relevance-policy"),level:2)
      field(l([Relevancia para la formación de recursos humanos en salud],[Relevance to health workforce training]),s("relevance-training"),level:2)
      field(l([Relevancia para la investigación en salud],[Relevance to health research]),s("relevance-research"),level:2)
    }
    let idx=aliases.map(a=>nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in a))
    let has-extra(i)=if i==1{has(s("ethics")) or has(s("ethics-blind")) or has(s("consent")) or has(s("consent-blind"))}else if i==3{("limitations","conclusion","relevance-policy","relevance-training","relevance-research").any(k=>has(s(k)))}else{false}
    let emit(i)=if has(s(keys.at(i))) or has-extra(i){heading(numbering:none,heads.at(i));s(keys.at(i));parbreak();extra(i)}
    let done=()
    let active=none
    for (n,e) in nodes.enumerate(){
      if e.func()==heading and e.at("depth",default:e.at("level",default:1))==1{
        if active!=none{extra(active);active=none}
        if n in idx {
          let i=idx.position(v=>v==n)
          for j in range(i){if idx.at(j)==none and j not in done{emit(j);done.push(j)}}
          e;s(keys.at(i));parbreak()
          done.push(i);active=i
        }else{e}
      }else{e}
    }
    if active!=none{extra(active)}
    for j in range(keys.len()){if j not in done{emit(j)}}
  }
  let combined()={sections();s("tables");s("figures")}
  let cover()=if named{
    heading(numbering:none,l([Carta al Editor],[Author statement]))
    title()
    s("cover-letter");parbreak()
    field([Publicaciones y presentaciones previas],s("prior-publication"))
    field([Aprobación ética],s("ethics-letter"))
    pair([Registro Nacional de Investigaciones en Salud],g("research_registry"))
    field(l([Participación de cada persona autora],[Author contributions]),s("author-contributions"))
    field(l([Conflicto de intereses],[Competing interests]),conflict-value)
    field(l([Declaración de IA],[AI disclosure]),ai-value)
    for a in authors{a.name;parbreak()}
  }
  if mode=="title-page"{title-page()}
  else if mode=="cover"{cover()}
  else if mode=="supplement"{title();supplement();refs()}
  else if mode in ("tables","figures"){
    capture(combined(),source-only:true)
    replay(if mode=="tables"{table}else{image})
    if mode=="figures"{field(l([Leyendas de figuras],[Figure legends]),s("figure-legends"))}
  }
  else{
    if mode=="complete" and named and (authors.len()>0 or ("author-contributions","author-contacts","funding","competing-interests").any(k=>has(s(k))) or has(fund) or has(conflict-value)){title-page();pagebreak(weak:true)}
    set par.line(numbering:if mode=="main" and g("line_numbers")!=false{"1"}else{none},number-align:left,numbering-scope:"document",number-clearance:10pt)
    abstract-group()
    if has(s("abstract-translation")) or ("-background","-objective","-methods","-results","-conclusion").any(k=>has(s("abstract-translation"+k))) or has(g("translated_keywords")){abstract-group(translated:true)}
    capture(combined())
    field(l([Abreviaturas],[Abbreviations]),s("abbreviations"))
    field(l([Disponibilidad de datos],[Data availability]),s(if named{"data-availability"}else{"data-availability-blind"}))
    field(l([Declaración de IA],[AI disclosure]),ai-value)
    if named{field(l([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    if has(conflict-value) { field(l([Conflicto de intereses],[Competing interests]),conflict-value) }
    else { heading(numbering:none,l([Conflicto de intereses],[Competing interests])) }
    heading(numbering:none,l([Contribución de las personas autoras],[Author contributions]))
    if g("authorship_confirmed")==true{
      l([Todas las personas autoras han efectuado una contribución sustancial a la concepción o el diseño del estudio o a la recolección, análisis o interpretación de los datos; han participado en la redacción del artículo o en la revisión crítica de su contenido intelectual; han aprobado la versión final del manuscrito; y son capaces de responder respecto de todos los aspectos del manuscrito de cara a asegurar que las cuestiones relacionadas con la veracidad o integridad de todos sus contenidos han sido adecuadamente investigadas y resueltas.],[All authors have made a substantial contribution to the conception or design of the study or the collection, analysis or interpretation of the data; have contributed to the drafting or critical review of its intellectual content; have approved the final manuscript; and can take responsibility for all aspects of the manuscript to ensure that questions related to the accuracy or integrity of its contents have been appropriately investigated and resolved.])
      parbreak()
    }
    refs()
    if mode=="complete"{replay(table);replay(image);field(l([Leyendas de figuras],[Figure legends]),s("figure-legends"))}
    else if has(s("figure-legends")){l([Las leyendas se entregan en el archivo de figuras.],[Legends are supplied in the separate figure file.]);parbreak()}
    if mode=="complete"{supplement()}
    else if ("appendix","supplementary").any(k=>has(s(k))){l([Los anexos se entregan por separado. Seleccione Material suplementario.],[Appendices are supplied separately. Choose Supplementary material.]);parbreak()}
    if mode=="main" and named and (authors.len()>0 or ("funding","author-contributions","cover-letter").any(k=>has(s(k))) or has(fund)){l([Los datos de autoría y otras declaraciones se entregan en la Portada y Carta al Editor.],[Author details and declarations are supplied in the Title page and Author statement files.]);parbreak()}
    if mode=="complete" and named{
      field([Publicaciones y presentaciones previas],s("prior-publication"));field([Aprobación ética],s("ethics-letter"))
      field(l([Carta al Editor],[Author statement]),s("cover-letter"))
    }
  }
}
