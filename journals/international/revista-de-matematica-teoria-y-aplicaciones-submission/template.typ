#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",default:"main")
  let en=meta.lang_code.starts-with("en")
  let tr(es,eng)=if en{eng}else{es}
  show: oni-academic-defaults
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"es"},top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,leading:1.8pt,spacing:6pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:4pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure.caption.where(position:top): c=>block(width:100%,sticky:true,{align(center,c);v(3pt)})
  set table(align:center+top,inset:(x:5pt,y:3pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  // Native table semantics: paired outside horizontal rules, one header rule and the stub-column divider.
  set table(stroke:(x,y)=>if y==0{(top:.45pt,bottom:.45pt,right:if x==0{.45pt}else{none})}else{(right:if x==0{.45pt}else{none})})
  show table:t=>align(center,block(breakable:true,stroke:(top:.45pt,bottom:.45pt),inset:(top:1.2pt,bottom:1.2pt),t))
  let field(lab,v)=if has(v){heading(numbering:none,lab);v}
  let title-for(k)=if k==(if en{"en"}else{"es"}){meta.title}else{m("title_"+k)}
  let title-block()={
    for k in ("es","en"){
      let title=title-for(k)
      if has(title){block(width:100%,sticky:true,above:6pt,below:8pt,align(center,strong(title)))}
    }
  }
  let people()=if authors.len()>0{
    block(width:100%,below:8pt,align(center,strong(authors.map(a=>a.name).join(", "))))
    for a in authors{
      for u in a.at("affiliation_list",default:()){
        if has(u.name){block(width:100%,align(center,u.name))}
      }
      if has(a.at("email",default:"")){block(width:100%,align(center,[#a.name: #a.email]))}
      if has(a.at("orcid",default:"")){block(width:100%,align(center,[ORCID: #a.orcid]))}
    }
  }
  let front()={
    title-block()
    people()
    for k in ("es","en"){
      let main=k==(if en{"en"}else{"es"})
      let native=s("abstract-"+k)
      let generic=if main{s("abstract")}else{none}
      if has(native) or has(generic){
        block(width:100%,sticky:true,above:10pt,below:4pt,strong(if k=="es"{[Resumen]}else{[Abstract]}))
        set text(lang:k)
        if has(generic){generic;parbreak()}
        if has(native){native;parbreak()}
      }
      let keys=if main{meta.keywords_list.join("; ")}else{m("keywords_"+k)}
      let extra=if main{m("keywords_"+k)}else{""}
      if has(keys) or has(extra){
        block(width:100%)[#strong[#if k=="es"{[Palabras clave]}else{[Keywords]}:] #keys#if has(keys) and has(extra) and keys!=extra{[; ]}#if has(extra) and keys!=extra{extra}]
      }
    }
    if has(m("msc")){block(width:100%)[#strong[MSC 2020:] #m("msc")]}
  }
  let body()={
    s("body")
    s("figures")
    s("tables")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:(..ns)=>{
        let n=ns.pos()
        if n.len()==1{[#tr([Apéndice],[Appendix]) #numbering("A",n.first())]}
        else{numbering("A.1",..n)}
      },supplement:tr([Apéndice],[Appendix]))
      show heading.where(level:1):it=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        it
      }
      show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
      set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
      s("appendix")
    }
    if named{
      field(tr([Agradecimientos],[Acknowledgments]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding]),s("funding"))
    }
    field(tr([Conflicto de intereses],[Conflicts of interest]),s(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"}))
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias],[References]))
      render-bib(slots.bibliography,size:12pt,leading:1.8pt,entry-spacing:6pt,hanging-indent:0.3in)
    }
  }
  let letter()={
    heading(numbering:none,tr([Carta de presentación],[Cover letter]))
    title-block()
    if named{
      people()
      s("cover-letter")
      if authors.len()>0{
        block(width:100%,above:12pt,strong(tr([Firmas],[Signatures])))
        for a in authors{
          block(width:100%,breakable:false,above:12pt,below:5pt,{v(15mm);line(length:65mm,stroke:.5pt);a.name})
        }
      }
    }
  }
  if mode=="cover-letter"{letter()}
  else{
    front()
    body()
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);letter()}
    else if named and has(s("cover-letter")){block(width:100%,tr([La carta de presentación se incluye en su exportación independiente.],[The cover letter is included in the separate Cover letter export.]))}
  }
}
