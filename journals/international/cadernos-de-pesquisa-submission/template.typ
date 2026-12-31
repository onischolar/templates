#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    if p.kind in (table,image) and p.note==none{
      let lang=meta.lang_code
      block(above:4pt,align(left,text(size:10pt,if lang=="pt"{[Fonte não informada.]}else if lang=="es"{[Fuente no indicada.]}else if lang=="fr"{[Source non renseignée.]}else{[Source not provided.]})))
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let lang=meta.lang_code
  let tr(pt,en,es,fr)=if lang=="pt"{pt}else if lang=="es"{es}else if lang=="fr"{fr}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:2.54cm)
  set text(font:(if g("font_face",d:"arial")=="calibri"{"Calibri"}else{"Arial"},)+latin-sans,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:12pt,below:8.7pt,sticky:true)
  show heading.where(level:1):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:2):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:3):set par(justify:false,first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set block(inset:(left:1.27cm,right:0pt))
  set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table],[Tabla],[Tableau]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura],[Figure]))
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  let section(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  block(width:100%,align(center,strong(meta.title)))
  if named{
    for a in authors{
      block(width:100%,align(center,[
        #strong(a.name)
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
        #if has(a.at("email",default:"")){linebreak();a.email}
      ]))
    }
  }
  section("abstract",tr([Resumo],[Abstract],[Resumen],[Résumé]))
  if meta.keywords_list.len()>0{
    block(width:100%)[#strong(tr([Palavras-chave:],[Keywords:],[Palabras clave:],[Mots-clés:])) #meta.keywords_list.join("; ")]
  }
  {
    set par(first-line-indent:(amount:1.27cm,all:true))
    oni-run-in-headings(s("body"))
  }
  s("tables");s("figures")
  if has(s("appendix")){
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix],[Apéndice],[Annexe]));s("appendix")}
  }
  if named{
    if has(s("funding")) or has(s("acknowledgements")){
      heading(numbering:none,tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))
      s("acknowledgements");s("funding")
    }
    section("author-contributions",tr([Nota sobre autoria],[Note on authorship],[Nota sobre autoría],[Note sur les auteurs]))
    section("author-bio",tr([Sobre a autoria],[About the authors],[Sobre la autoría],[À propos des auteurs]))
  }
  let cof=if named{s("competing-interests")}else{s("anonymous-competing-interests")}
  let eth=if named{s("ethics")}else{s("anonymous-ethics")}
  if has(cof){
    block(width:100%)[#strong(tr([Conflitos de interesse:],[Conflicts of interest:],[Conflictos de intereses:],[Conflits d’intérêts:]))#footnote(cof)]
  }
  if has(eth){
    block(width:100%)[#strong(tr([Ética:],[Ethics:],[Ética:],[Éthique:]))#footnote(eth)]
  }
  let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
  if has(s("body")) or has(data){
    heading(numbering:none,tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[Disponibilité des données]))
    if has(data){data}else{tr([Declaração não preenchida.],[Statement not provided.],[Declaración no cumplimentada.],[Déclaration non renseignée.])}
  }
  section("ai-use",tr([Uso de inteligência artificial],[Use of artificial intelligence],[Uso de inteligencia artificial],[Usage de l’intelligence artificielle]))
  section("supplementary",tr([Material suplementar],[Supplementary material],[Material suplementario],[Matériel supplémentaire]))
  if has(s("bibliography")){
    heading(numbering:none,tr([Referências],[References],[Referencias],[Références]))
    render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:1.27cm)
  }
}
