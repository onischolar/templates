#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let part=m("document_part",d:"manuscript")
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let es=meta.lang_code=="es"
  let tr(en,sp)=if es{sp}else{en}
  let safe(k)=if blind{k+"-blind"}else{k}
  let priv(k)=m(if blind{k+"_blind"}else{k})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:true),justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:none),inset:4pt,align:left+top)
  show table.cell.where(y:0):set table.cell(stroke:(top:.5pt,bottom:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  let flow(x)=if has(x){x;parbreak()}
  let field(label,x)=if has(x){heading(numbering:none,label);flow(x)}
  let titles()={
    set par(first-line-indent:0pt)
    let en=if es{m("title_en")}else{meta.title}
    let sp=if es{meta.title}else{m("title_es")}
    if has(en){block(width:100%,align(center,strong(en)))}
    if has(sp){block(width:100%,align(center,strong(sp)))}
    if not blind{
      for a in people{
        block(width:100%,a.name)
        let aff=a.at("affiliation_list",default:()).map(x=>x.name).filter(has)
        if aff.len()>0{block(width:100%,aff.join("; "))}
        for k in ("email","orcid"){if has(a.at(k,default:"")){block(width:100%,a.at(k))}}
      }
    }
    if has(m("running_title")){block(width:100%,[#tr("Running title","Título abreviado"): #m("running_title")])}
    if has(m("word_count")){block(width:100%,[#tr("Word count","Número de palabras"): #m("word_count")])}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for (lang,name,labels) in (
      ("en",[Abstract],("Background/Objectives","Method","Results","Conclusions")),
      ("es",[Resumen],("Antecedentes/objetivos","Método","Resultados","Conclusiones")),
    ){
      let current=(lang=="es" and es) or (lang=="en" and not es)
      let keys=("background","methods","results","conclusions")
      let values=keys.map(k=>(if current{s("abstract-"+k)},s("abstract-"+k+"-"+lang)).filter(has).join([ ]))
      let legacy=(if current{s("abstract")},s("abstract-"+lang)).filter(has).join([ ])
      let key=if lang=="es"{if es{meta.keywords_list.join("; ")}else{m("keywords_es")}}else{if es{meta.keywords_en_list.join("; ")}else{meta.keywords_list.join("; ")}}
      if values.any(has) or has(legacy){
        heading(numbering:none,name)
        let row=range(4).filter(i=>has(values.at(i))).map(i=>[#strong(labels.at(i)+":") #values.at(i)])
        (row+if has(legacy){(legacy,)}else{()}).join([ ])
        parbreak()
      }
      if has(key){block(width:100%,[#strong(if lang=="es"{[Palabras clave:]}else{[Keywords:]}) #key])}
    }
  }
  let ethics()={
    let e=s(safe("ethics"))
    let c=s(if blind{"consent-blind"}else{"consent-participate"})
    if has(e){flow(e)}
    if has(c){flow(c)}
    if has(priv("preregistration_url")){block([#tr("Preregistration","Prerregistro"): #priv("preregistration_url")])}
  }
  let body()={
    let b=s("body")
    let pieces=if not has(b){()}else if b.has("children"){b.children}else{(b,)}
    let names=(intro:"(?i)^(introduction|introducción)$",method:"(?i)^(methods?|methodology|métodos?|metodología|materials and methods|materiales y métodos)$",participants:"(?i)^(participants|participantes)$",instruments:"(?i)^(instruments|instrumentos)$",procedure:"(?i)^(procedure|procedimiento)$",analysis:"(?i)^(data analysis|análisis de datos)$",results:"(?i)^(results|resultados)$",discussion:"(?i)^(discussion|discusión)$",conclusion:"(?i)^(conclusions?|conclusiones?|limitations|limitaciones)$")
    let buckets=(:)
    let heads=(:)
    let current="intro"
    for p in pieces{
      let key=if p.func()==heading{names.keys().find(k=>number-text(p.body).match(regex(names.at(k)))!=none)}
      if key!=none{
        current=if key=="conclusion"{"discussion"}else{key}
        if key=="conclusion"{buckets.insert(current,buckets.at(current,default:[])+p+parbreak())}
        else if not heads.keys().contains(key){heads.insert(key,p)}
      }else{buckets.insert(current,buckets.at(current,default:[])+p)}
    }
    let supplied(k,slot)=has(buckets.at(k,default:[])) or has(s(slot))
    let h(k,label,level:1)=if heads.keys().contains(k){heads.at(k)}else{heading(level:level,label)}
    {
      show heading:x=>block(width:100%,x.body)
      if heads.keys().contains("intro"){show heading:x=>[];heads.at("intro")}
    }
    {
      show heading:x=>block(width:100%,x.body)
      flow(s("introduction"));flow(buckets.at("intro",default:[]))
    }
    let eth=ethics()
    let method-items=(("participants","participants",tr([Participants],[Participantes])),("instruments","instruments",tr([Instruments],[Instrumentos])),("procedure","procedure",tr([Procedure],[Procedimiento])),("analysis","data-analysis",tr([Data Analysis],[Análisis de Datos])))
    if supplied("method","methods") or method-items.any(x=>supplied(x.at(0),x.at(1))) or has(eth){
      h("method",tr([Method],[Método]))
      {show heading:x=>block(width:100%,x.body);flow(s("methods"));flow(buckets.at("method",default:[]))}
      for (k,slot,label) in method-items{
        if supplied(k,slot) or (k=="procedure" and has(eth)){
          h(k,label,level:2)
          {
            show heading:x=>block(width:100%,x.body)
            flow(s(slot))
            flow(buckets.at(k,default:[]))
            if k=="procedure"{eth}
          }
        }
      }
    }
    if supplied("results","results"){h("results",tr([Results],[Resultados]));flow(s("results"));flow(buckets.at("results",default:[]))}
    let end=("limitations","conclusion","conclusions").map(s).filter(has)
    if supplied("discussion","discussion") or end.len()>0{
      h("discussion",tr([Discussion],[Discusión]))
      {
        show heading:x=>block(width:100%,x.body)
        flow(s("discussion"));flow(buckets.at("discussion",default:[]));flow(end.join(parbreak()))
      }
    }
    flow(s("tables"));flow(s("figures"))
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<submission-art>])
    block(width:100%,align(center,if f.kind==table{tr([Insert Table #n here.],[Insertar Tabla #n aquí.])}else{tr([Insert Figure #n here.],[Insertar Figura #n aquí.])}))
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:tr([Appendix],[Apéndice]))
    show heading.where(level:1):h=>{counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    flow(s("appendix"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(tr([References],[Referencias]))
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)}
    else{flow(s("bib_manual"))}
  }
  let supplement()={
    field(tr([Supplementary material],[Material suplementario]),s("supplementary"))
    field(tr([Supplementary captions],[Leyendas suplementarias]),s("supplementary-caption"))
    appendix()
  }
  if part=="supplement"{supplement();refs();return}
  if part=="title"{titles();return}
  titles()
  let abs-keys=("abstract","abstract-en","abstract-es")+("background","methods","results","conclusions").map(k=>("abstract-"+k,"abstract-"+k+"-en","abstract-"+k+"-es")).flatten()
  if abs-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0 or has(m("keywords_es")){pagebreak(weak:true);abstracts()}
  if has(s("body")) or has(s("introduction")){pagebreak(weak:true)}
  set footnote.entry(separator:none)
  show footnote:f=>[ (#tr("Note","Nota"): #f.body) ]
  show footnote.entry:none
  {
    show figure.where(kind:image).or(figure.where(kind:table)):record
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<submission-art> #tr([Unnumbered table appears after the references.],[La tabla sin título aparece después de las referencias.])])
    body()
  }
  field(tr([Author Contributions],[Contribuciones de Autoría]),s(safe("author-contributions")))
  field(tr([Acknowledgements],[Agradecimientos]),s(safe("acknowledgements")))
  let funding=s(safe("funding"))
  if has(funding){field(tr([Funding],[Financiación]),funding)}
  else if m("funding_status")=="none"{field(tr([Funding],[Financiación]),tr([This work received no specific funding from public, commercial, or nongovernmental agencies.],[El presente trabajo no recibió financiación específica de agencias del sector público, comercial o de organismos no gubernamentales.]))}
  let coi=s(safe("conflict-of-interest"))
  if has(coi){field(tr([Conflict of Interest],[Conflicto de intereses]),coi)}
  else if m("conflict_status")=="none"{field(tr([Conflict of Interest],[Conflicto de intereses]),tr([The authors declare that there are no conflicts of interest.],[Los autores declaran que no existe conflicto de intereses.]))}
  field(tr([Data Availability Statement],[Disponibilidad de datos]),s(safe("data-availability")))
  field(tr([AI use disclosure],[Declaración de uso de IA]),s(safe("ai-declaration")))
  if has(priv("supplement_link")){block([#tr("Supplementary material","Material suplementario"): #priv("supplement_link")])}
  if part=="manuscript" and ("appendix","supplementary","supplementary-caption").any(k=>has(s(k))){
    block(tr([Appendices are not accepted in the main manuscript. Their content remains available in the separate additional-material file.],[No se admiten apéndices en el manuscrito principal. Su contenido se conserva en el archivo independiente de material adicional.]))
  }
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
  context{
    let items=query(<submission-art>).map(x=>x.value)
    if items.any(x=>x.n==none){block(tr([Unnumbered tables are included below.],[Las tablas sin numeración se incluyen a continuación.]))}
    for p in items{
      pagebreak(weak:true)
      set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
      let width=if m("artwork_width")=="7"{7cm}else{14cm}
      if p.n!=none{block(width:100%,sticky:true,strong([#p.supplement #p.n]))}
      if p.title!=none{block(width:100%,sticky:true,emph(p.title))}
      {
        show footnote:f=>[ (#tr("Note","Nota"): #f.body) ]
        align(center,block(width:width,p.body))
      }
      if p.translated!=none{block(p.translated)}
      if p.note!=none{block(p.note)}
      if p.footnotes!=none{p.footnotes}
    }
  }
  if part=="complete" and ("appendix","supplementary","supplementary-caption").any(k=>has(s(k))){pagebreak(weak:true);supplement()}
}
