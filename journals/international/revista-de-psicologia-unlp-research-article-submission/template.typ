#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let en=meta.lang_code.starts-with("en")
  let pt=meta.lang_code.starts-with("pt")
  let tr(es,eng,port:none)=if en{eng}else if pt and port!=none{port}else{es}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:if en{"en"}else if pt{"pt"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:15.6pt,spacing:21.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:21.6pt,below:21.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:21.6pt,below:21.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):it=>[#h(12.7mm)#strong[#it.body. ]]
  show heading.where(level:4):it=>[#h(12.7mm)#strong[#emph[#it.body. ]]]
  show heading.where(level:5):it=>[#h(12.7mm)#strong[#emph[#it.body. ]]]
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],port:[Figura]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],port:[Tabela]),numbering:"1")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(4pt)})
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let label(lab,val)=if has(val){block(width:100%)[#strong[#lab:] #val]}
  let section(lab,val)=if has(val){heading(numbering:none,lab);val}
  let mode=m("document_part",default:"main")
  show footnote.entry:e=>if mode=="main"{[]}else{e}
  set footnote.entry(separator:none) if mode=="main"
  show footnote:f=>if mode=="main"{[#tr([ (Nota: no se admiten notas al pie; contenido: ],[ (Footnote not permitted; content: ],port:[ (Nota de rodapé não permitida; conteúdo: ])#f.body)]}else{f}
  let primary=if en{"en"}else if pt{"pt"}else{"es"}
  let title-for(k)=if k==primary{meta.title}else{m("title_"+k)}
  let titleblock()={
    let t=if has(title-for("es")){title-for("es")}else{meta.title}
    if has(t){block(width:100%,sticky:true,align(center,strong(t)))}
    label(tr([Título abreviado],[Short title],port:[Título abreviado]),m("short_title"))
  }
  let identities()=if named{
    for a in authors{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){block(width:100%,u.name)}
      label(tr([Correo electrónico],[Email],port:[Correio eletrônico]),a.at("email",default:""))
      label([ORCID],a.at("orcid",default:""))
    }
    section(tr([CV biográfico],[Biographical note],port:[Currículo biográfico]),s("author-biographies"))
    section(tr([Agradecimientos],[Acknowledgments],port:[Agradecimentos]),s("acknowledgements"))
  }
  let abstract-for(k)={
    let vals=(if k==primary{s("abstract")}else{none},s("abstract-"+k)).filter(has)
    let keys=if k==primary{meta.keywords_list.join(", ")}else{""}
    let extra=m("keywords_"+k)
    let t=if k!="es"{title-for(k)}else{none}
    if vals.len()>0 or has(keys) or has(extra) or has(t){
      pagebreak(weak:true)
      set text(lang:k)
      if has(t){align(center,strong(t))}
      if vals.len()>0{heading(numbering:none,if k=="en"{[Abstract]}else if k=="pt"{[Resumo]}else{[Resumen]});for v in vals{v;parbreak()}}
      if has(keys) or has(extra){label(if k=="en"{[Keywords]}else if k=="pt"{[Palavras-chave]}else{[Palabras clave]},[#keys#if has(keys) and has(extra) and keys!=extra{[, ]}#if has(extra) and extra!=keys{extra}])}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr([Anexo],[Appendix],port:[Apêndice]) #numbering("A",n.first())]}
      else{numbering("A.1",..n)}
    },supplement:tr([Anexo],[Appendix],port:[Apêndice]))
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
  let content-main()={
    if has(s("body")){oni-run-in-headings(s("body"),levels:(3,4,5))}
    section(tr([Conclusiones],[Conclusions],port:[Conclusões]),{s("conclusion");s("conclusions")})
    s("figures");s("tables");appendix()
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referencias],[References],port:[Referências]))
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:12.7mm)
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let num=[#f.supplement #n]
      pdf.artifact([#metadata((kind:f.kind,num:num,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<bv-art>])
      if not source-only{
        if f.kind==table{block(width:100%,tr([Insertar #num aquí.],[Insert #num here.],port:[Inserir #num aqui.]))}
        else{block(width:100%,tr([Insertar #num aquí. La figura se exporta por separado.],[Insert #num here. Export the figure separately.],port:[Inserir #num aqui. A figura é exportada separadamente.]))}
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<bv-art>
      #if not source-only{block(width:100%,tr([La tabla se incluye después de las referencias.],[The table appears after the references.],port:[A tabela está depois das referências.]))}
    ])
    if source-only{
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<bv-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let draw-item(item,legend:false)={
    let cap=if has(item.num) or has(item.title){block(width:100%,above:6pt,below:6pt,sticky:item.kind==table,align(left,[#if has(item.num){strong(item.num);if has(item.title){linebreak()}}#emph(item.title)]))}else{none}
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
      heading(numbering:none,tr([Leyendas de figuras],[Figure legends],port:[Legendas de figuras]))
      for it in actual{draw-item(it,legend:true)}
      s("figure-legends")
      
    }
  }
  show footnote.entry:e=>context if mode not in ("figures","tables") or not query(<bv-source-note>).any(m=>m.value==e.note.location()){e}
  let tables-at-end()=context{
    if query(<bv-art>).any(x=>x.value.kind==table){
      pagebreak(weak:true)
      heading(numbering:none,tr([Tablas],[Tables],port:[Tabelas]))
      replay(table,separate:false)
    }
  }
  if mode=="title-page"{
    heading(tr([Información de autoría],[Author information],port:[Informações de autoria]))
    identities()
  }
  else if mode=="figures"{
    replay(image,separate:true)
    capture(content-main(),source-only:true)
  }
  else{
    titleblock()
    if named{identities()}
    abstract-for("es");abstract-for("pt");abstract-for("en")
    if has(s("highlights")){
      pagebreak(weak:true)
      heading(tr([Aspectos destacados],[Highlights],port:[Destaques]))
      s("highlights")
    }
    if has(s("body")) or has(s("figures")) or has(s("tables")) or has(s("appendix")){
      pagebreak(weak:true)
      if mode=="complete"{content-main()}
      else{capture(content-main())}
    }
    refs()
    if mode=="complete"{
      if has(s("figure-legends")){section(tr([Leyendas de figuras],[Figure legends],port:[Legendas de figuras]),s("figure-legends"))}
    }
    else{
      tables-at-end();legends()
    }
  }
}
