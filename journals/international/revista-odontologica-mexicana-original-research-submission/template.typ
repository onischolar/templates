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
  set page(paper:"us-letter",margin:(x:30mm,y:25mm),numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:8.7pt+5pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(4pt)})
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let label(lab,val)=if has(val){block(width:100%)[#strong[#lab:] #val]}
  let section(lab,val)=if has(val){heading(numbering:none,lab);val}
  let title-for(k)=if (k=="en" and en) or (k=="es" and not en){meta.title}else{m("title_"+k)}
  let mode=m("document_part",default:"main")
  let titleblock()={
    for k in ("es","en"){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:8.7pt,align(center,strong(t)))}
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
    if has(m("corresponding_author")) or has(m("corresponding_email")){
      block(width:100%,align(center,[#strong[#tr([Autor de correspondencia],[Corresponding author]):] #m("corresponding_author") #m("corresponding_email")]))
    }
  }
  let abstract(k)={
    let native=s("abstract-"+k)
    let main-language=(k=="en" and en) or (k=="es" and not en)
    let general=if main-language{s("abstract")}else{none}
    let labs=(("background",[Introducción],[Background]),("objective",[Objetivo],[Objective]),("methods",[Material y métodos],[Materials and methods]),("results",[Resultados],[Results]),("conclusions",[Conclusiones],[Conclusions]))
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
  let cover()={
    heading(numbering:none,tr([Carta de presentación],[Cover letter]))
    titleblock()
    if named{
      identities()
      s("cover-letter")
      if authors.len()>0{
        for a in authors{
          block(width:100%,breakable:false,above:12pt,{
            v(15mm)
            line(length:60mm,stroke:.5pt)
            a.name
          })
        }
      }
    }
  }
  let declarations()={
    section(tr([Material suplementario],[Supplementary material]),s("supplementary-material"))
    if named{section(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))}
    section(tr([Declaración de disponibilidad de datos],[Data availability statement]),s(if named{"data-availability"}else{"anonymous-data-availability"}))
    section(tr([Declaración de uso de IA],[AI disclosure]),s("ai-disclosure"))
    section(tr([Contribución de los autores],[Author contributions]),s(if named{"author-contributions"}else{"anonymous-author-contributions"}))
    if named{section(tr([Financiamiento],[Funding]),s("funding"))}
    section(tr([Conflictos de interés],[Conflicts of interest]),s(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"}))
  }
  let content-main()={
    s("body")
    section(tr([Conclusiones],[Conclusions]),{s("conclusion");s("conclusions")})
    s("figures")
    s("tables")
    appendix()
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,tr([Referencias bibliográficas],[References]))
    render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)
  }
  let record(f,source-only:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let num=[#f.supplement #n]
    pdf.artifact([#metadata((kind:f.kind,num:num,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<rom-art>])
    if not source-only{
      block(width:100%,above:6pt,below:6pt,if f.kind==image{
        tr([Insertar #num aquí; el pie de figura aparece después de las referencias. La imagen se exporta en «Figuras independientes».],[Insert #num here; the caption follows the references. The image is in the separate figures export.])
      }else{tr([Insertar #num aquí; la tabla aparece después de las referencias.],[Insert #num here; the table follows the references.])})
    }
  }
  let record-table(t)={
    pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<rom-art>
      #block(width:100%,above:6pt,below:6pt,tr([Insertar tabla aquí; aparece después de las referencias.],[Insert table here; it follows the references.]))])
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>record(f,source-only:source-only)
    show figure.where(kind:table):f=>if not source-only{record(f)}
    show table:t=>if not source-only{record-table(t)}
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<rom-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let caption(item)={
    if has(item.title) or has(item.num){
      block(width:100%,sticky:true,above:6pt,below:5pt)[#if has(item.num){strong(item.num)} #if has(item.title){item.title}]
    }
    if has(item.translated){block(width:100%,sticky:true,below:5pt,item.translated)}
  }
  let notes(item)={
    if has(item.note){block(width:100%,above:5pt,item.note)}
    if has(item.footnotes){item.footnotes}
  }
  let artwork()=context{
    for (i,item) in query(<rom-art>).map(x=>x.value).filter(x=>x.kind==image).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,item.body)
      caption(item);notes(item)
    }
  }
  let postrefs()=context{
    let entries=query(<rom-art>).map(x=>x.value)
    let ts=entries.filter(x=>x.kind==table)
    let fs=entries.filter(x=>x.kind==image)
    if ts.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,tr([Tablas],[Tables]))
      for item in ts{caption(item);block(width:100%,breakable:true,item.body);notes(item);parbreak()}
    }
    if fs.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,tr([Pies de figura],[Figure legends]))
      for item in fs{caption(item);notes(item);parbreak()}
    }
  }
  show footnote.entry:e=>context if mode!="figures" or not query(<rom-source-note>).any(m=>m.value==e.note.location()){e}
  if mode=="cover-letter"{cover()}
  else if mode=="figures"{
    set footnote.entry(separator:none)
    artwork()
    capture(content-main(),source-only:true)
  }
  else{
    let lang-present(k)=has(title-for(k)) or has(s("abstract-"+k)) or has(m("keywords_"+k)) or (k==if en{"en"}else{"es"}) and (has(s("abstract")) or meta.keywords_list.len()>0) or ("background","objective","methods","results","conclusions").any(q=>has(s("abstract-"+k+"-"+q)) or (k==if en{"en"}else{"es"}) and has(s("abstract-"+q)))
    let first=true
    for k in ("es","en"){
      if lang-present(k){
        if not first{pagebreak(weak:true)}
        let t=title-for(k)
        if has(t){block(width:100%,sticky:true,above:6pt,below:8.7pt,align(center,strong(t)))}
        if first{if has(m("short_title")){block(width:100%,align(center,m("short_title")))};identities()}
        abstract(k)
        first=false
      }
    }
    if first{identities()}
    if ("body","conclusion","conclusions","figures","tables","appendix","bibliography").any(k=>has(s(k))){pagebreak(weak:true)}
    if mode=="complete"{content-main()}else{capture(content-main())}
    declarations();refs()
    if mode!="complete"{postrefs()}
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    else if named and has(s("cover-letter")){block(width:100%,tr([La carta de presentación se incluye en la exportación independiente.],[The cover letter is included in the separate export.]))}
  }
}
