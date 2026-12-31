#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let table-note-counter=counter("jbcs-table-note")
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{
    if not query(<jbcs-note-origin>).any(m=>m.value==e.note.location()){e}
  }
  show: oni-figures.with(layout:p=>context{
    if p.number==none{oni-figure-layout(p)}
    else{
      let cap=block(width:100%,sticky:p.above,above:6pt,below:6pt)[#strong[#p.number.] #if p.title!=none{p.title}]
      let titles={p.words;cap;if p.translated!=none{block(width:100%,p.translated)}}
      if p.kind==table{
        titles
        let table-origin=here()
        table-note-counter.update(0)
        {
          show footnote:f=>context {
            table-note-counter.step()
            context{
              let n=table-note-counter.get().first()
              pdf.artifact([#metadata(f.location())<jbcs-note-origin>])
              pdf.artifact([#metadata((table-origin:table-origin,n:n,body:f.body))<jbcs-note>])
              super(numbering("a",n))
            }
          }
          p.body
        }
        for m in query(<jbcs-note>).map(x=>x.value).filter(x=>x.table-origin==table-origin){
          block(width:100%,align(left,text(size:10pt)[#super(numbering("a",m.n)) #m.body]))
        }
      }else{p.body;titles}
      if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
      p.footnotes
    }
  })
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="pt"{pt}else if lang=="es"{es}else{en}
  let mode=g("document_part",d:"main")
  let typed=g("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:if typed in ("review","account"){"1.1"}else{none})
  show heading:set text(size:12pt)
  show heading:set block(width:100%,above:12pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(weight:"bold")
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:it=>{show strong:x=>x.body;it}
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(v)=block(width:100%,text(style:"italic",v))
  let identity-title(v)=v
  let title(v)=if has(v){block(width:100%,align(center,strong(identity-title(v))))}
  let identity()=if named{
    let units=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
    let index(a)=a.affiliation_list.map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(i=>numbering("a",i+1)).dedup().join(",")
    block(width:100%,align(center,strong(authors.map(a=>[#a.name#if has(index(a)) or a.at("corresponding",default:false){super([#index(a)#if a.at("corresponding",default:false){[\*]}])}]).join(", "))))
    for (i,u) in units.enumerate(){
      block(width:100%,align(center,[#super(numbering("a",i+1)) #emph(u)]))
    }
    for a in authors{
      if a.at("corresponding",default:false) and has(a.at("email",default:"")){block([\*e-mail: #a.email])}
      if has(a.at("orcid",default:"")){block([ORCID — #a.name: #a.orcid])}
    }
    if has(s("present-address")){block([#tr([Endereço atual:],[Present address:],[Dirección actual:]) #s("present-address")])}
  }
  let refs()=if has(s("bibliography")){
    heading(numbering:none,[References])
    render-bib(s("bibliography"),size:if mode=="supplement"{10pt}else{12pt},leading:if mode=="supplement"{7.25pt}else{15.6pt},entry-spacing:if mode=="supplement"{7.25pt}else{15.6pt},hanging-indent:0pt)
  }
  let supplementary()={
    title([Supplementary Information])
    title(meta.title)
    if mode=="supplement"{identity()}
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
    {
      set text(size:10pt)
      show heading:set text(size:10pt)
      show figure.caption:set text(size:10pt)
      show figure.caption:set par(leading:7.25pt,spacing:7.25pt)
      show table.cell:set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt)
      set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt)
      show figure.where(kind:table):set figure(numbering:"S1")
      show figure.where(kind:image):set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix],[Apéndice]))
      s("appendix");s("supplementary")
      sec("supplementary-references",tr([Referências do material suplementar],[Supplementary references],[Referencias suplementarias]))
    }
  }
  let front()={
    if has(s("body")) or has(s("graphical-abstract")) or has(g("graphical_abstract_text")){
      block(width:100%,align(center,strong([Graphical Abstract])))
      if has(s("graphical-abstract")){
        {show figure:set figure(numbering:none);align(center,s("graphical-abstract"))}
      }else{notice(tr([Resumo gráfico não preenchido.],[Graphical abstract not provided.],[Resumen gráfico no indicado.]))}
      if has(g("graphical_abstract_text")){block(width:100%,align(center,g("graphical_abstract_text")))}
      else if has(s("body")){notice(tr([Texto do resumo gráfico não preenchido.],[Graphical abstract text not provided.],[Texto del resumen gráfico no indicado.]))}
      pagebreak(weak:true)
    }
    title(meta.title)
    identity()
    if has(s("body")) or has(s("abstract")) or has(s("abstract-en")){pagebreak(weak:true)}
    heading(numbering:none)[Abstract]
    if has(s("abstract")){s("abstract")}else if has(s("body")){notice([Abstract not provided.])}
    if meta.keywords_list.len()>0{block(width:100%)[*Keywords:* #meta.keywords_list.join(", ")]}
    if has(s("abstract-en")){notice([Additional abstract text: use the abstract above for the submission.]);s("abstract-en")}
    if has(g("title_en")) and g("title_en")!=meta.title{title(g("title_en"))}
    if has(g("keywords_en")){block([*Additional keywords:* #g("keywords_en")])}
  }
  if mode=="cover"{title(tr([Carta de apresentação],[Cover letter],[Carta de presentación]));title(meta.title);identity();if named{s("cover-letter")};return}
  if mode=="supplement"{supplementary();refs();return}
  front()
  counter(figure.where(kind:image)).update(0)
  {
    set par(first-line-indent:(amount:35.4pt,all:true))
    s("body")
  }
  s("tables");s("figures")
  if has(s("appendix")) or has(s("supplementary")) or has(s("supplementary-description")){
    heading(numbering:none,[Supplementary Information])
    s("supplementary-description")
    notice(if mode=="complete"{[The complete supplementary information follows the references.]}else{[Supplementary information is included in the separate Supplementary information export.]})
  }
  let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
  if has(data) or has(s("body")){
    heading(numbering:none,tr([Disponibilidade de dados],[Data Availability Statement],[Disponibilidad de datos]))
    if has(data){data}else{notice(tr([Declaração não preenchida.],[Statement not provided.],[Declaración no indicada.]))}
  }
  sec(if named{"ethics"}else{"anonymous-ethics"},tr([Ética],[Ethics approval],[Ética]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Conflicts of interest],[Conflictos de intereses]))
  sec("ai-use",tr([Uso de IA],[AI use],[Uso de IA]))
  if named{
    sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos]))
    sec("funding",tr([Financiamento],[Funding],[Financiación]))
  }
  let contribution=if named{s("author-contributions")}else{s("anonymous-author-contributions")}
  if has(contribution){heading(numbering:none,tr([Contribuição dos autores],[Author Contributions],[Contribuciones]));contribution}
  if named and has(s("cover-letter")){
    if mode=="complete"{heading(numbering:none,tr([Carta de apresentação],[Cover letter],[Carta de presentación]));s("cover-letter")}
    else{notice(tr([A carta de apresentação está na exportação correspondente.],[The cover letter is available in the Cover letter export.],[La carta está en la exportación correspondiente.]))}
  }
  refs()
  if mode=="complete" and (has(s("appendix")) or has(s("supplementary"))){pagebreak(weak:true);supplementary()}
  
}
