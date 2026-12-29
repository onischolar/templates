#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let lang=meta.lang_code.split("-").first()
  let tr(es,en,pt)=if lang=="es"{es}else if lang=="pt"{pt}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_part",default:"main")
  show: oni-academic-defaults
  show: oni-figures
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set smartquote(quotes:(double:("«","»")))
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:1,body:[Introducción]):set heading(numbering:none)
  show heading.where(level:1,body:[Introduction]):set heading(numbering:none)
  show heading.where(level:1,body:[Introdução]):set heading(numbering:none)
  show heading.where(level:1,body:[Introducción]):it=>{it;counter(heading).update(0)}
  show heading.where(level:1,body:[Introduction]):it=>{it;counter(heading).update(0)}
  show heading.where(level:1,body:[Introdução]):it=>{it;counter(heading).update(0)}
  show quote.where(block:true):set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
  show quote.where(block:true):set par(leading:7.95pt,spacing:7.95pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.caption:set block(width:100%)
  show figure.caption:set align(left)
  show figure.caption.where(position:top): c=>block(width:100%,sticky:true,{align(left,c);v(3pt)})
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  // Author's normal footnotes become numbered endnotes before references, as required.
  let nc=counter("rfucr-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:n=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:n.body))<rfucr-endnote>#link(label("rfucr-endnote-"+str(i)),[ [#i] ])]
    }
  }
  let field(lab,v)=if has(v){heading(numbering:none,lab);v}
  let title-for(k)=if k==lang{meta.title}else{m("title_"+k)}
  let title-block()={
    for k in ("es","en",lang).dedup(){
      let title=title-for(k)
      if has(title){block(width:100%,above:6pt,below:8pt,sticky:true,align(center,strong(title)))}
    }
  }
  let people-name()=if authors.len()>0{block(width:100%,sticky:true,align(center,strong(authors.map(a=>a.name).join(", "))))}
  let biographies()=if named{
    let levels=m("academic_degree").split(regex(";\\s*"))
    if authors.len()>0 or has(s("author-bio")) or has(m("postal_address")) or has(m("academic_degree")){
      heading(numbering:none,tr([Datos biográficos],[Biographical details],[Dados biográficos]))
      for (i,a) in authors.enumerate(){
        block(width:100%,[#strong(a.name)#if has(a.at("email",default:"")){[ (#a.email)]}])
        for u in a.at("affiliation_list",default:()){if has(u.name){u.name;parbreak()}}
        if has(levels.at(i,default:"")){levels.at(i);parbreak()}
        if has(a.at("orcid",default:"")){[ORCID: #a.orcid];parbreak()}
      }
      if levels.len()>authors.len(){levels.slice(authors.len()).filter(has).join("; ");parbreak()}
      s("author-bio")
      if has(m("postal_address")){block(width:100%)[#strong[#tr([Dirección postal],[Postal address],[Endereço postal]):] #m("postal_address")]}
    }
  }
  let abs-for(k)={
    let native=s("abstract-"+k)
    let general=if k==lang{s("abstract")}else{none}
    let groups=(("objective",[Objetivo],[Objective],[Objetivo]),("problem",[Problema],[Problem],[Problema]),("methodology",[Metodología],[Methodology],[Metodologia]),("development",[Desarrollo],[Development],[Desenvolvimento]),("conclusions",[Conclusiones],[Conclusions],[Conclusões]))
    let vals=groups.map(((key,es,en,pt))=>(
      if k=="es"{es}else if k=="pt"{pt}else{en},
      (if k==lang{s("abstract-"+key)}else{none},s("abstract-"+k+"-"+key)).filter(has)
    ))
    if has(native) or has(general) or vals.any(x=>x.last().len()>0){
      block(width:100%,sticky:true,above:10pt,below:4pt,strong(if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else{[Abstract]}))
      set text(lang:k)
      if has(general){general;parbreak()}
      if has(native){native;parbreak()}
      for (lab,values) in vals{if values.len()>0{[#strong[#lab:] #values.join([ ])];parbreak()}}
    }
    let keys=if k==lang{meta.keywords_list.join("; ")}else{m("keywords_"+k)}
    let other=if k==lang and k in ("es","en"){m("keywords_"+k)}else{""}
    if has(keys) or has(other){
      block(width:100%)[#strong[#if k=="es"{[Palabras clave]}else if k=="pt"{[Palavras-chave]}else{[Keywords]}:] #keys#if has(keys) and has(other) and keys!=other{[; ]}#if has(other) and keys!=other{other}]
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[#tr([Apéndice],[Appendix],[Apêndice]) #numbering("A",n.first())]}
      else{numbering("A.1",..n)}
    },supplement:tr([Apéndice],[Appendix],[Apêndice]))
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
  let notes()=context{
    let entries=query(<rfucr-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none,tr([Notas],[Notes],[Notas]))
      for i in entries.map(e=>e.index).dedup(){
        let e=entries.find(e=>e.index==i)
        block(width:100%,[#metadata(none)#label("rfucr-endnote-"+str(i))#i. #e.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  let auth()={
    heading(numbering:none,tr([Declaración de originalidad y autorización de publicación],[Originality and publication authorization],[Declaração de originalidade e autorização de publicação]))
    title-block()
    if named{
      people-name()
      s("authorization")
      if authors.len()>0{
        block(width:100%,above:12pt,strong(tr([Firmas],[Signatures],[Assinaturas])))
        for a in authors{block(width:100%,breakable:false,above:12pt,below:5pt,{v(15mm);line(length:65mm,stroke:.5pt);a.name})}
      }
    }
  }
  if mode=="authorization"{auth()}
  else{
    people-name()
    title-block()
    for k in ("es","en",lang).dedup(){abs-for(k)}
    s("body")
    if has(s("conclusion")) or has(s("conclusions")){
      heading(numbering:none,tr([Conclusiones],[Conclusions],[Conclusões]))
      s("conclusion")
      s("conclusions")
    }
    s("figures")
    s("tables")
    appendix()
    if named{
      field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),s("acknowledgements"))
      field(tr([Financiamiento],[Funding],[Financiamento]),s("funding"))
    }
    field(tr([Conflictos de interés],[Conflicts of interest],[Conflitos de interesse]),s(if named{"conflict-of-interest"}else{"anonymous-conflict-of-interest"}))
    notes()
    if has(s("bibliography")){
      heading(numbering:none,tr([Referencias bibliográficas],[References],[Referências bibliográficas]))
      render-bib(slots.bibliography,size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0.5in)
    }
    biographies()
    if mode=="complete" and named and has(s("authorization")){pagebreak(weak:true);auth()}
    else if named and has(s("authorization")){block(width:100%,tr([La declaración de originalidad y autorización se incluye en su exportación independiente.],[The originality and publication authorization is included in its separate export.],[A declaração de originalidade e autorização está na exportação independente.]))}
  }
}
