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
  set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt+5pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(4pt)})
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let label(lab,val)=if has(val){block(width:100%)[#strong[#lab:] #val]}
  let section(lab,val)=if has(val){heading(numbering:none,lab);val}
  let title-for(k)=if (k=="en" and en) or (k=="es" and not en){meta.title}else{m("title_"+k)}
  let mode=m("document_part",default:"main")
  let titleblock()={
    for k in ("es","en"){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:15.6pt,align(center,strong(t)))}
    }
  }
  let identities()=if named{
    let degrees=m("author_degrees").split(regex(";\\s*"))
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
          if has(degrees.at(i,default:"")){[; #degrees.at(i)]}
          if has(a.at("orcid",default:"")){[. ORCID: #a.orcid]}
          if has(a.at("email",default:"")){[. #tr([Correo electrónico],[Email]): #a.email]}
        })
      }
    }
    if has(m("corresponding_author")) or has(m("corresponding_email")){
      block(width:100%,align(center,[#strong[#tr([Autor de correspondencia],[Corresponding author]):] #m("corresponding_author") #m("corresponding_email")]))
    }
  }
  let abstract(k)={
    let native=s("abstract-"+k)
    let main-language=(k=="en" and en) or (k=="es" and not en)
    let general=if main-language{s("abstract")}else{none}
    let labs=(("background",[Introducción],[Background]),("objective",[Objetivos],[Objectives]),("methods",[Materiales y métodos],[Methods]),("results",[Resultados],[Results]),("conclusions",[Conclusiones],[Conclusions]))
    let parts=labs.map(((q,es,eng))=>(if k=="en"{eng}else{es},(if main-language{s("abstract-"+q)}else{none},s("abstract-"+k+"-"+q)).filter(has)))
    if has(general) or has(native) or parts.any(x=>x.last().len()>0){
      heading(numbering:none,if k=="en"{[Abstract]}else{[Resumen]})
      set text(lang:k)
      if has(general){general;parbreak()}
      if has(native){native;parbreak()}
      for (lab,values) in parts{if values.len()>0{label(lab,values.join([ ]))}}
    }
    let keys=if main-language{meta.keywords_list.sorted().join(". ")}else{""}
    let extra=m("keywords_"+k).split(regex(";\\s*")).filter(has).sorted().join(". ")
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
    disclosure("funding",[Financiamiento],[Funding],anonymous:none)
    disclosure("conflict-of-interest",[Conflicto de intereses],[Conflicts of interest],anonymous:"anonymous-conflict-of-interest")
    disclosure("data-availability",[Disponibilidad de datos],[Data availability],anonymous:"anonymous-data-availability")
    disclosure("author-contributions",[Contribuciones de autoría],[Author contributions],anonymous:"anonymous-author-contributions")
    section(tr([Uso de inteligencia artificial],[Use of artificial intelligence]),s("ai-disclosure"))
  }
  let ethics()=disclosure("ethical-approval",[Consideraciones éticas],[Ethical considerations],anonymous:"anonymous-ethical-approval")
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
    heading(numbering:none,tr([Referencias],[References]))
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
        if f.kind==table{block(width:100%,tr([Insertar #num aquí. La tabla se incluye en la exportación independiente de tablas.],[Insert #num here. The table is included in the separate tables export.]))}
        else{block(width:100%,tr([Insertar #num aquí. La imagen se incluye en la exportación independiente de figuras.],[Insert #num here. The image is included in the separate figures export.]))}
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<bv-art>
      #if not source-only{block(width:100%,tr([La tabla se incluye en la exportación independiente de tablas.],[The table is included in the separate tables export.]))}
    ])
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bv-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let draw-item(item,legend:false)={
    let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:item.kind==table,align(left,[#if has(item.num){strong(item.num);if has(item.title){[. ]}}#item.title]))}else{none}
    if legend{cap}
    else if item.kind==table{
      set footnote(numbering:n=>{let seq=("†","‡","§","‖","¶","**");seq.at(calc.rem(n - 1,seq.len()))*calc.ceil(n/seq.len())})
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
    let actual=items.filter(it=>has(it.title) or has(it.num) or has(it.note))
    if actual.len()>0 or has(s("figure-legends")) or has(s("table-legends")){
        heading(numbering:none,tr([Leyendas],[Legends]))
      if items.len()>0{block(width:100%,tr([Las tablas y figuras se incluyen completas en sus exportaciones independientes.],[The complete tables and figures are included in their separate exports.]))}
      for it in actual{draw-item(it,legend:true)}
      s("figure-legends")
      s("table-legends")
    }
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<bv-source-note>).any(m=>m.value==e.note.location()){e}
  let cover()={
    set page(paper:"a4",margin:(top:15mm,bottom:20mm,x:30mm))
    set text(font:("Aptos",)+latin-sans,size:12pt)
    set par(leading:4pt,spacing:8pt)
    if has(m("cover_date")){align(right,m("cover_date"))}
    heading(numbering:none,tr([Carta de presentación],[Cover letter]))
    titleblock()
    if named{
      label(tr([Sección],[Section]),tr([Artículo original],[Original article]))
      identities()
      s("cover-letter")
      decl()
      ethics()
      section(tr([Consentimiento de publicación],[Publication consent]),s("publication-consent"))
      if authors.len()>0 or has(m("corresponding_author")){
        block(width:100%,breakable:false,above:12pt,{
          v(15mm);line(length:65mm,stroke:.5pt)
          tr([Firma del autor responsable],[Signature of corresponding author])
          if has(m("corresponding_author")){parbreak();m("corresponding_author")}
        })
      }
    }
  }
  let body-header()={
    titleblock()
    if named and mode=="main"{identities()}
    abstract("es");abstract("en")
  }
  if mode=="cover-letter"{cover()}
  else if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    replay(if mode=="figures"{image}else{table},separate:true)
    capture(content-main(),source-only:true)
  }
  else{
    if mode=="complete" and named{cover();pagebreak(weak:true)}
    set page(paper:"a4",margin:30mm,numbering:"1",number-align:bottom+right)
    set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",default:true)
    show footnote.entry:set par.line(numbering:none)
    body-header()
    capture(content-main())
    if not named{decl()}
    if named and mode=="main"{
      if ("acknowledgements","funding","conflict-of-interest","data-availability","author-contributions","ai-disclosure","cover-letter","publication-consent").any(k=>has(s(k))){
        block(width:100%,tr([Las declaraciones y la carta del autor se incluyen en «Carta de presentación».],[Author declarations and the cover letter are included in the separate cover letter export.]))
      }
    }
    refs();legends()
    if mode=="complete"{
      set par.line(numbering:none)
      context if query(<bv-art>).any(x=>x.value.kind==table){
        pagebreak(weak:true);heading(numbering:none,tr([Tablas],[Tables]));replay(table,separate:true)
      }
      context if query(<bv-art>).any(x=>x.value.kind==image){
        pagebreak(weak:true);heading(numbering:none,tr([Figuras],[Figures]));replay(image,separate:true)
      }
    }
  }
}
