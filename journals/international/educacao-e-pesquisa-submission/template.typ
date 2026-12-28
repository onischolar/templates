#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    if p.kind in (table,image) and p.note==none{
      block(above:4pt,align(left,text(size:10pt,if meta.lang_code=="pt"{[Fonte não informada.]}else if meta.lang_code=="es"{[Fuente no indicada.]}else{[Source not provided.]})))
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es)=if lang=="pt"{pt}else if lang=="es"{es}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set block(inset:(left:4cm,right:0pt))
  set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt,weight:"regular")
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
  let funding=if named{s("funding")}else{s("anonymous-funding")}
  let thanks=if named{s("acknowledgements")}else{s("anonymous-acknowledgements")}
  let front-note()={
    if has(s("body")) or has(data){
      footnote([#strong(tr([Disponibilidade de dados:],[Data availability:],[Disponibilidad de datos:])) #if has(data){data}else{tr([Declaração não preenchida.],[Statement not provided.],[Declaración no cumplimentada.])}])
    }
    if has(funding) or has(thanks){
      if has(s("body")) or has(data){super(",")}
      footnote({
        if has(funding){strong(tr([Financiamento:],[Funding:],[Financiamiento:]));[ ];funding}
        if has(funding) and has(thanks){parbreak()}
        if has(thanks){strong(tr([Agradecimentos:],[Acknowledgments:],[Agradecimientos:]));[ ];thanks}
      })
    }
  }
  let author-info()={
    block(width:100%,strong(meta.title))
    if named{
      for a in authors{
        block(width:100%)[#strong(a.name)
          #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
          #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
          #if has(a.at("email",default:"")){linebreak();a.email}
        ]
      }
      section("author-bio",tr([Sobre a autoria],[About the authors],[Sobre la autoría]))
      section("author-contributions",tr([Contribuições da autoria],[Author contributions],[Contribuciones de autoría]))
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referências],[References],[Referencias]))
    set par(justify:false)
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:0pt)
  }
  if mode=="authors"{author-info();return}
  if mode=="ai"{
    heading(numbering:none,tr([Declaração de uso de IA],[AI use declaration],[Declaración de uso de IA]))
    block(width:100%,meta.title)
    if named{block(width:100%,authors.map(a=>a.name).join(", "))}
    if has(s("ai-use")){s("ai-use")}else{tr([Declaração não preenchida.],[Statement not provided.],[Declaración no cumplimentada.])}
    return
  }
  block(width:100%,align(center,strong([#meta.title#front-note()])))
  if named{block(width:100%,align(center,authors.map(a=>a.name).join(", ")))}
  section("abstract",tr([Resumo],[Abstract],[Resumen]))
  if meta.keywords_list.len()>0{
    block(width:100%)[#strong(tr([Palavras-chave:],[Keywords:],[Palabras clave:])) #meta.keywords_list.join("; ")]
  }
  if has(g("title_en")){block(width:100%,align(center,text(lang:"en",weight:"bold",g("title_en"))))}
  section("abstract-en",[Abstract])
  if has(g("keywords_en")){block(width:100%)[#strong[Keywords:] #g("keywords_en")]}
  {
    set par(first-line-indent:(amount:1.25cm,all:true))
    s("body")
  }
  s("tables");s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix],[Apéndice]));s("appendix")}
  }
  section(if named{"ethics"}else{"anonymous-ethics"},tr([Aprovação ética],[Ethics approval],[Aprobación ética]))
  section(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Conflicts of interest],[Conflictos de intereses]))
  section("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario]))
  if mode=="complete"{
    if named{author-info()}
    section("ai-use",tr([Declaração de uso de IA],[AI use declaration],[Declaración de uso de IA]))
  }else{
    if has(s("ai-use")){
      block(width:100%,text(style:"italic",tr([A declaração de uso de IA está na exportação Declaração de IA.],[The AI use declaration is in the AI declaration export.],[La declaración de uso de IA está en la exportación Declaración de IA.])))
    }
    if named and (has(s("author-bio")) or has(s("author-contributions"))){
      block(width:100%,text(style:"italic",tr([As informações sobre a autoria estão na exportação Sobre a autoria.],[Author biographies and contributions are in the About the authors export.],[La información de autoría está en la exportación Sobre la autoría.])))
    }
  }
  refs()
}
