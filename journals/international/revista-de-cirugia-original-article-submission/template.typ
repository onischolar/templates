#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let en=meta.lang_code.starts-with("en")
  let tr(es,eng)=if en{eng}else{es}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(4pt)})
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let label(lab,val)=if has(val){block(width:100%)[#strong[#lab:] #val]}
  let section(lab,val)=if has(val){heading(numbering:none,lab);val}
  let title-for(k)=if (k=="en" and en) or (k=="es" and not en){meta.title}else{m("title_"+k)}
  let mode=m("document_part",default:"main")
  let titleblock()={
    for k in ("es","en"){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:6pt,align(center,strong(t)))}
      if k=="es" and has(m("short_title")){block(width:100%,align(center,m("short_title")))}
    }
  }
  let identities()=if named{
    if authors.len()>0{
      block(width:100%,align(left,{
        for (i,a) in authors.enumerate(){
          if i>0{[, ]}
          a.name
          super(str(i+1))
        }
      }))
      for (i,a) in authors.enumerate(){
        block(width:100%,{
          super(str(i+1));[ ]
          for (j,u) in a.at("affiliation_list",default:()).enumerate(){if j>0{[; ]};u.name}
          if has(a.at("orcid",default:"")){[. ORCID: #a.orcid]}
          if has(a.at("email",default:"")){[. #tr([Correo electrónico],[Email]): #a.email]}
        })
      }
    }
    label(tr([Dirección de correspondencia],[Correspondence address]),m("corresponding_address"))
    if has(m("corresponding_author")) or has(m("corresponding_email")){
      block(width:100%,align(center,[#strong[#tr([Autor de correspondencia],[Corresponding author]):] #m("corresponding_author") #m("corresponding_email")]))
    }
  }
  let abstract(k)={
    let native=s("abstract-"+k)
    let main-language=(k=="en" and en) or (k=="es" and not en)
    let general=if main-language{s("abstract")}else{none}
    let labs=(("objective",[Objetivo],[Objective]),("methods",[Materiales y Métodos],[Materials and Methods]),("results",[Resultados],[Results]),("discussion",[Discusión],[Discussion]),("conclusions",[Conclusión],[Conclusion]))
    let parts=labs.map(((q,es,eng))=>(if k=="en"{eng}else{es},(if main-language{s("abstract-"+q)}else{none},s("abstract-"+k+"-"+q)).filter(has)))
    if has(general) or has(native) or parts.any(x=>x.last().len()>0){
      heading(numbering:none,if k=="en"{[Abstract]}else{[Resumen]})
      set text(lang:k)
      if has(general){general;parbreak()}
      if has(native){native;parbreak()}
      for (lab,values) in parts{if values.len()>0{label(lab,values.join([ ]))}}
    }
    let keys=if main-language{meta.keywords_list.join("; ")}else{""}
    let extra=m("keywords_"+k)
    if has(keys) or has(extra){
      label(if k=="en"{[Keywords]}else{[Palabras clave]},[#keys#if has(keys) and has(extra) and keys!=extra{[; ]}#if has(extra) and keys!=extra{extra}])
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr([Apéndice],[Appendix]) #numbering("A",n.first())]}
      else{numbering("A.1",..n)}
    },supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let disclosure(k,es,eng,anonymous:none)={
    let val=if named{s(k)}else if anonymous!=none{s(anonymous)}else{none}
    section(tr(es,eng),val)
  }
  let decl()={
    disclosure("acknowledgements",[Agradecimientos],[Acknowledgments])
    disclosure("funding",[Financiamiento],[Funding],anonymous:"anonymous-funding")
    disclosure("conflict-of-interest",[Conflicto de intereses],[Conflicts of interest],anonymous:"anonymous-conflict-of-interest")
    disclosure("data-availability",[Disponibilidad de datos],[Data availability],anonymous:"anonymous-data-availability")
    if not named{disclosure("author-contributions",[Contribuciones de autoría],[Author contributions],anonymous:"anonymous-author-contributions")}
  }
  let ethics()={
    disclosure("ethical-approval",[Consideraciones éticas],[Ethical considerations],anonymous:"anonymous-ethical-approval")
    section(tr([Uso de inteligencia artificial],[Use of artificial intelligence]),s("ai-disclosure"))
  }
  let content-main()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let mid=nodes.position(e=>e.func()==heading and e.at("depth",default:e.at("level",default:1))==1 and e.body in ([Material y métodos],[Materiales y métodos],[Métodos],[Materials and methods],[Methods],[Method],[Método]))
    let stop=if mid!=none{range(mid+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:nodes.at(i).at("level",default:1))==1)}else{none}
    for (i,node) in nodes.enumerate(){
      if i==stop{ethics()}
      node
    }
    if stop==none{ethics()}
    section(tr([Conclusiones],[Conclusions]),{s("conclusion");s("conclusions")})
    s("figures")
    s("tables")
    appendix()
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Bibliografía],[References]))
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let num=[#f.supplement #n]
      pdf.artifact([#metadata((kind:f.kind,num:num,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<bv-art>])
      if not source-only{
        if f.kind==table{block(width:100%,tr([Insertar #num aquí. La tabla se incluye antes de la bibliografía.],[Insert #num here. The table appears before the references.]))}
        else{block(width:100%,tr([Insertar #num aquí. La figura se incluye antes de la bibliografía; también disponible en la exportación independiente.],[Insert #num here. The figure appears before the references and is also available in the separate figures export.]))}
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<bv-art>
      #if not source-only{block(width:100%,tr([La tabla se incluye antes de la bibliografía.],[The table appears before the references.]))}
    ])
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bv-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let draw-item(item,legend:false)={
    let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:item.kind==table,{
      set par(leading:15.6pt,spacing:15.6pt) if item.kind==image
      align(left,[#if has(item.num){strong(item.num);if has(item.title){[. ]}}#item.title])
    })}else{none}
    if legend{cap}
    else if item.kind==table{
      
      cap;item.body
    }
    else{align(center,item.body);cap}
    if has(item.translated){item.translated}
    if has(item.note){item.note}
    if has(item.footnotes){item.footnotes}
  }
  let replay(kind,legend:false,separate:false)=context{
    let items=query(<bv-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,item) in items.enumerate(){
      if separate and i>0{pagebreak(weak:true)}
      draw-item(item,legend:legend)
    }
  }
  let legends()=context{
    let items=query(<bv-art>).map(x=>x.value)
    let actual=items.filter(it=>it.kind==image)
    if actual.len()>0 or has(s("figure-legends")) {
      pagebreak(weak:true)
      heading(numbering:none,tr([Pies de figuras],[Figure legends]))
      for it in actual{draw-item(it,legend:true)}
      s("figure-legends")
      
    }
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<bv-source-note>).any(m=>m.value==e.note.location()){e}
  let titlepage()={
    titleblock();identities();if named{section(tr([Contribuciones de autoría],[Author contributions]),s("author-contributions"))}
  }
  let tables-at-end()=context{
    if query(<bv-art>).any(x=>x.value.kind==table){
      pagebreak(weak:true)
      heading(numbering:none,tr([Tablas],[Tables]))
      replay(table,separate:false)
    }
  }
  let abstract-keys=("abstract","abstract-es","abstract-en")+("objective","methods","results","discussion","conclusions").map(k=>("abstract-"+k,"abstract-es-"+k,"abstract-en-"+k)).flatten()
  let has-abstracts=abstract-keys.any(k=>has(s(k))) or meta.keywords_list.len()>0 or has(m("keywords_es")) or has(m("keywords_en"))
  if mode=="title-page"{titlepage()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    replay(image,separate:true)
    capture(content-main(),source-only:true)
  }
  else{
    let has-titlepage=named and (authors.len()>0 or has(m("corresponding_author")) or has(m("corresponding_email")) or has(s("author-contributions")))
    if has-titlepage{
      titlepage()
      if has-abstracts or has(s("body")){pagebreak(weak:true)}
    }
    if not has-titlepage or has-abstracts or has(s("body")){titleblock()}
    abstract("es")
    abstract("en")
    capture(content-main())
    decl()
    context if query(<bv-art>).len()>0{block(width:100%,tr([Las tablas y figuras completas se presentan a continuación.],[The complete tables and figures follow.]))}
    tables-at-end()
    context if query(<bv-art>).any(x=>x.value.kind==image){
      heading(numbering:none,tr([Figuras],[Figures]))
      replay(image,separate:false)
    }
    if has(s("figure-legends")){
      section(tr([Pies de figuras],[Figure legends]),s("figure-legends"))
    }
    refs()
  }
}
