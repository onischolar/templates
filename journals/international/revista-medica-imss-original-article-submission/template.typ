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
  set page(paper:"us-letter",margin:(x:25mm,y:30mm),numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:15.6pt+5pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table]),numbering:"I")
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):it=>block(width:100%,sticky:true,{it;v(4pt)})
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let label(lab,val)=if has(val){block(width:100%)[#strong[#lab:] #val]}
  let section(lab,val)=if has(val){heading(numbering:none,lab);val}
  let title-for(k)=if (k=="en" and en) or (k=="es" and not en){meta.title}else{m("title_"+k)}
  let titleblock()={
    for k in ("es","en"){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:15.6pt,strong(t))}
    }
  }
  let identities()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      for u in a.at("affiliation_list",default:()){
        if has(u.name){block(width:100%,u.name)}
      }
      if has(a.at("orcid",default:"")){label([ORCID],a.orcid)}
    }
    label(tr([Correspondencia],[Correspondence]),m("corresponding_author"))
    label([Email],m("corresponding_email"));label(tr([Teléfono],[Telephone]),m("corresponding_phone"))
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
  let manuscript(with-identity:true)={
    titleblock()
    if with-identity{identities()}
    abstract("es")
    abstract("en")
    s("body")
    section(tr([Conclusiones],[Conclusions]),{s("conclusion");s("conclusions")})
    s("figures")
    s("tables")
    appendix()
    if named{
      section(tr([Agradecimientos],[Acknowledgments]),{s("acknowledgements"); if has(s("funding")){label(tr([Financiamiento],[Funding]),s("funding"))}})
    }
    section(tr([Conflicto de intereses],[Conflicts of interest]),s(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"}))
    section(tr([Uso de inteligencia artificial],[Use of artificial intelligence]),s("ai-disclosure"))
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References]))
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)
    }
  }
  let mode=m("document_part",default:"main")
  if mode=="title-page"{titleblock();identities()}
  else if mode=="complete"{
    titleblock();identities()
    pagebreak(weak:true)
    manuscript(with-identity:false)
  }
  else{manuscript()}
}
