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
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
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
      if has(t){block(width:100%,sticky:true,above:6pt,below:8.7pt,align(center,if k=="en"{emph(strong(t))}else{strong(t)}))}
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
    let labs=(("objective",[Objetivo],[Objective]),("methods",[Métodos],[Methods]),("results",[Resultados],[Results]),("conclusions",[Conclusión],[Conclusion]))
    let parts=labs.map(((q,es,eng))=>(if k=="en"{eng}else{es},(if main-language{s("abstract-"+q)}else{none},s("abstract-"+k+"-"+q)).filter(has)))
    if has(general) or has(native) or parts.any(x=>x.last().len()>0){
      heading(numbering:none,if k=="en"{[Abstract]}else{[Resumen]})
      set text(lang:k)
      if has(general){general;parbreak()}
      if has(native){native;parbreak()}
      for (lab,values) in parts{if values.len()>0{[#strong[#lab:] #values.join([ ]) ]}}
      parbreak()
    }
    let keys=if main-language{meta.keywords_list.join(if k=="en"{"; "}else{", "})}else{""}
    let extra=m("keywords_"+k)
    if k=="es"{extra=extra.replace(";",",")}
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
    set text(size:10pt)
    set par(leading:7.25pt,spacing:7.25pt)
    show heading:set text(size:10pt)
    section(tr([Material suplementario],[Supplementary material]),s("supplementary-material"))
    if named{section(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))}
    section(tr([Declaración de disponibilidad de datos],[Data availability statement]),s(if named{"data-availability"}else{"anonymous-data-availability"}))
    {set text(size:9pt);set par(leading:1.35pt,spacing:3pt);show heading:set text(size:9pt);section(tr([Declaración de uso de IA],[AI disclosure]),s("ai-disclosure"))}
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
    heading(numbering:none,tr([Referencias],[References]))
    render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)
  }
  if mode=="cover-letter"{cover()}
  else{
    titleblock();identities()
    abstract("es");abstract("en")
    content-main();declarations();refs()
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    else if named and has(s("cover-letter")){block(width:100%,tr([La carta de presentación se incluye en la exportación independiente.],[The cover letter is included in the separate export.]))}
  }
}
