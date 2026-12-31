#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures.with(layout: p=>{
    oni-figure-layout(p)
    if p.kind in (table,image) and p.note==none{
      block(above:4pt,align(left,text(size:10pt,if meta.lang_code=="pt"{[Fonte não informada.]}else if meta.lang_code=="es"{[Fuente no indicada.]}else{[Source not provided.]})))
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let primary-abstract = {
    let primary = s("abstract")
    let explicit = s("abstract-" + lang)
    if has(primary) and has(explicit) and primary != explicit { primary; parbreak(); explicit }
    else if has(primary) { primary }
    else { explicit }
  }
  let tr(pt,en,es)=if lang=="pt"{pt}else if lang=="es"{es}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:3cm)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:3.87pt,spacing:15.87pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:12pt,style:"italic")
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(inset:(left:1cm,right:0pt))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(leading:3.87pt,spacing:3.87pt,first-line-indent:0pt)
  let nc=counter("ea-notes")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:n.body))<ea-note>#link(label("ea-note-"+str(i)),super(str(i)))]
    }
  }
  let notes()=context{
    let nn=query(<ea-note>).map(x=>x.value)
    if nn.len()>0 or has(s("notes")){
      heading(numbering:none,tr([Notas],[Notes],[Notas]))
      for n in nn{
        block(width:100%)[#metadata(none)#label("ea-note-"+str(n.index)) #super(str(n.index)) #n.body]
      }
      s("notes")
    }
  }
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let abstraction(code,value,keys)={
    set text(lang:code)
    let al=if code=="pt"{[Resumo]}else if code=="es"{[Resumen]}else{[Abstract]}
    let kl=if code=="pt"{[Palavras-chave:]}else if code=="es"{[Palabras clave:]}else{[Keywords:]}
    if has(value){block(width:100%)[#strong(al)];value}
    if has(keys){block(width:100%)[#strong(kl) #keys]}
  }
  block(width:100%,align(center,par(justify: false, first-line-indent: 0pt, text(size:16pt,weight:"bold",meta.title))))
  for code in ("pt","en","es").filter(c=>c!=lang){
    let v=g("title_"+code)
    if has(v){block(width:100%,align(center,text(lang:code,size:16pt,weight:"bold",v)))}
  }
  if named{block(width:100%,align(center,authors.map(a=>a.name).join(", ")))}
  abstraction(lang,primary-abstract,meta.keywords_list.join(", "))
  for code in ("pt","en","es").filter(c=>c!=lang){abstraction(code,s("abstract-"+code),g("keywords_"+code))}
  s("body")
  s("tables")
  s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix],[Apéndice]))
      s("appendix")
    }
  }
  if named{
    section("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
    if has(s("funding")) or has(s("body")){
      heading(numbering:none,tr([Financiamento],[Funding],[Financiamiento]))
      if has(s("funding")){s("funding")}else{tr([Declaração de financiamento não preenchida.],[Funding statement not provided.],[Declaración de financiación no cumplimentada.])}
    }
    section("author-contributions",tr([Contribuições dos autores],[Author contributions],[Contribuciones de los autores]))
    section("ethics",tr([Aprovação ética],[Ethics approval],[Aprobación ética]))
    section("competing-interests",tr([Conflitos de interesse],[Conflicts of interest],[Conflictos de intereses]))
  }else{section("anonymous-competing-interests",tr([Conflitos de interesse],[Conflicts of interest],[Conflictos de intereses]))}
  section(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade dos dados de pesquisa],[Availability of research data],[Disponibilidad de datos de investigación]))
  section("ai-use",tr([Uso de inteligência artificial],[Use of artificial intelligence],[Uso de inteligencia artificial]))
  section("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario]))
  notes()
  if has(s("bibliography")){
    heading(numbering:none,tr([Referências bibliográficas],[References],[Referencias bibliográficas]))
    render-bib(s("bibliography"),size:12pt,leading:3.87pt,entry-spacing:15.87pt,hanging-indent:0pt)
  }
  if named{
    for a in authors{
      block(width:100%)[#strong(a.name)
        #if a.affiliation_list.len()>0{[ — #a.affiliation_list.map(u=>u.name).filter(has).join("; ")]}
        #if has(a.at("orcid",default:"")){[ — ORCID: #a.orcid]}
        #if has(a.at("email",default:"")){[ — #a.email]}
      ]
    }
    s("author-bio")
  }
}
