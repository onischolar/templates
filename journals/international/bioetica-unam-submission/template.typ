#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let lang=m("lang",default:"es-MX").split("-").first()
  let tr(es,en)=if lang=="en"{en}else{es}
  let blind=m("is_blind",default:false)
  let people=if blind{()}else{m("authors",default:())}
  let title=m("title")
  let mode=m("document_mode",default:"main")
  let es-title=if lang=="es"{title}else{m("title_es")}
  let en-title=if lang=="en"{title}else{m("title_en")}
  let es-abstract=if lang=="es"{(s("abstract"),s("abstract-es")).filter(has).join([ ])}else{s("abstract-es")}
  let en-abstract=if lang=="en"{(s("abstract"),s("abstract-en")).filter(has).join([ ])}else{s("abstract-en")}
  let es-keys=if lang=="es"{m("keywords_list",default:()).join(", ")}else{m("keywords_es")}
  let en-keys=if lang=="en"{m("keywords_list",default:()).join(", ")}else{m("keywords_en_list",default:()).join(", ")}
  set document(title:title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:14pt,below:8.7pt)
  show heading.where(level:2):set block(above:8.7pt,below:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  set table(align:left+top,inset:(x:5pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let field(label,value)=if has(value){heading(numbering:none,label);value}
  let author-info()={
    for a in people{
      block(width:100%,sticky:true,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.at("name",default:"")){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if not blind{
      if has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:]) #m("correspondence")]}
    }
  }
  let front(t,a,k,l)={
    if has(t){block(width:100%,sticky:true,strong(text(lang:l,t)))}
    if has(a){
      block(width:100%,sticky:true,strong(if l=="es"{[Resumen]}else{[Abstract]}))
      text(lang:l,a)
      parbreak()
    }
    if has(k){block(width:100%)[#strong(if l=="es"{[Palabras clave:]}else{[Keywords:]}) #k]}
  }
  let abstracts()={
    if lang=="es"{
      front("",es-abstract,es-keys,"es")
      if has(en-title) or has(en-abstract) or has(en-keys){front(en-title,en-abstract,en-keys,"en")}
    }else{
      front("",en-abstract,en-keys,"en")
      if has(es-title) or has(es-abstract) or has(es-keys){front(es-title,es-abstract,es-keys,"es")}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>numbering("A.1",..n.pos()),supplement:tr([Apéndice],[Appendix]))
    show heading.where(level:1):it=>{
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      context block(width:100%,sticky:true,[#tr([Apéndice],[Appendix]) #counter(heading).display("A") #it.body])
    }
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s("appendix")
  }
  let capture(content)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,num:[#f.supplement #n],body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<articles-art>])
      block(width:100%,tr([Insertar #f.supplement #n aquí.],[Insert #f.supplement #n here.]))
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,num:none,body:t,title:none,translated:none,note:none,footnotes:none))<articles-art>#block(width:100%,tr([Insertar el cuadro aquí.],[Insert table here.]))])
    }
    content
  }
  let caption(item)=if has(item.num) or has(item.title){
    block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[#strong(item.num) #item.title])
  }
  let replay()=context{
    for item in query(<articles-art>).map(x=>x.value){
      pagebreak(weak:true)
      if item.kind==table{caption(item);item.body}else{align(center,item.body);caption(item)}
      if has(item.translated){block(width:100%,item.translated)}
      if has(item.note){block(width:100%,item.note)}
      if has(item.footnotes){item.footnotes}
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referencias],[References]))
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
  }
  let disclosures()=if not blind{
    field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))
    field(tr([Financiamiento],[Funding]),s("funding"))
    field(tr([Conflicto de interés],[Conflict of interest]),s("conflict-of-interest"))
    field(tr([Declaración de uso de IA],[AI use declaration]),m("ai_disclosure"))
  }
  let title-page()={
    set par(leading:5pt,spacing:5pt)
    align(center,strong(tr([PÁGINA TITULAR],[TITLE PAGE])))
    align(center,tr([Del manuscrito enviado a la revista Bioética UNAM],[Manuscript submitted to Bioética UNAM]))
    v(12pt)
    if has(title){block(width:100%)[#strong(tr([Título del artículo en idioma original:],[Original article title:])) #title]}
    if lang=="es" and has(en-title){block(width:100%)[#tr([Título del artículo en inglés:],[English title:]) #en-title]}
    if lang=="en" and has(es-title){block(width:100%)[#tr([Título en español:],[Spanish title:]) #es-title]}
    for (i,a) in people.enumerate(){
      v(8pt)
      block(width:100%,sticky:true,strong(tr([Persona autora #(i+1)],[Author #(i+1)])))
      block(width:100%)[#tr([Nombre completo:],[Full name:]) #a.name]
      for u in a.at("affiliation_list",default:()){
        if has(u.at("name",default:"")){block(width:100%)[#tr([Adscripción:],[Affiliation:]) #u.name]}
      }
      if has(a.at("email",default:"")){block(width:100%)[#tr([Correo electrónico:],[Email:]) #a.email]}
      if has(a.at("orcid",default:"")){block(width:100%)[ORCID: #a.orcid]}
    }
    if not blind and has(m("correspondence")){block(width:100%)[#tr([Correspondencia:],[Correspondence:]) #m("correspondence")]}
    disclosures()
  }
  if mode=="title-page"{title-page()}
  else{
    if not blind{title-page();if has(es-abstract) or has(en-abstract) or has(s("body")){pagebreak(weak:true)}}
    if has(title) and blind{block(width:100%,sticky:true,strong(title))}
    abstracts()
    if has(s("body")) or has(s("bibliography")) or has(s("appendix")){pagebreak(weak:true)}
    capture({s("body");s("figures");s("tables")})
    field(tr([Conclusiones],[Conclusions]),s("conclusions"))
    refs()
    capture(appendix())
    replay()
  }
}
