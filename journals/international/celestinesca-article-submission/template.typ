#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:1cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let lang=meta.lang_code
  let ca=("Resumen original":"Resum original","Palabras clave:":"Paraules clau:","Apéndice":"Apèndix","Agradecimientos":"Agraïments","Financiación":"Finançament","Nota del autor":"Nota de l’autor","Notas":"Notes","Obras citadas":"Obres citades","Material complementario":"Material complementari")
  let gl=("Resumen original":"Resumo orixinal","Palabras clave:":"Palabras clave:","Apéndice":"Apéndice","Agradecimientos":"Agradecementos","Financiación":"Financiamento","Nota del autor":"Nota do autor","Notas":"Notas","Obras citadas":"Obras citadas","Material complementario":"Material complementario")
  let local(es,en,fr,it,pt)=if lang=="es"{es}else if lang=="ca"{ca.at(es,default:es)}else if lang=="gl"{gl.at(es,default:es)}else if lang=="fr"{fr}else if lang=="it"{it}else if lang=="pt"{pt}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:true)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:12pt,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:7.25pt,spacing:7.25pt,first-line-indent:0pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title-es=if lang=="es" and has(meta.title){meta.title}else if has(g("title_es")){g("title_es")}else{none}
  let title-en=if lang=="en" and has(meta.title){meta.title}else if has(g("title_en")){g("title_en")}else{none}
  if lang not in ("es","en") and has(meta.title){block(width:100%,above:lead,below:lead,sticky:true,align(center,strong(meta.title)))}
  for (l,t) in (("es",title-es),("en",title-en)){
    if has(t){block(width:100%,above:lead,below:lead,sticky:true,align(center,text(lang:l,weight:"bold",t)))}
  }
  if named{for a in people{
    block(width:100%,align(center,a.name))
    for u in a.at("affiliation_list",default:()){block(width:100%,align(center,u.name))}
    if has(a.at("email",default:"")){block(width:100%,align(center,a.email))}
  }}
  let abstract-l(l,label,param)={
    let primary=lang==l
    let value=if primary and present("abstract"){s("abstract")}else{g(param)}
    if has(value){
      block(width:100%,above:lead,below:lead,sticky:true,strong(label))
      block({set text(lang:l);set par(first-line-indent:0pt);value})
    }
  }
  let keywords-l(l,label,param)={
    let value=if lang==l and meta.keywords_list.len()>0{meta.keywords_list.join(", ")}else{g(param)}
    if has(value){block(width:100%,above:lead,below:lead,[#strong(label) #text(lang:l,value)])}
  }
  abstract-l("es","Resumen","abstract_es")
  keywords-l("es","Palabras clave:","keywords_es")
  abstract-l("en","Abstract","abstract_en")
  keywords-l("en","Keywords:","keywords_en")
  if lang not in ("es","en"){
    if present("abstract"){section(local("Resumen original","Original-language abstract","Résumé original","Riassunto originale","Resumo original"),"abstract")}
    if meta.keywords_list.len()>0{block([#strong(local("Palabras clave:","Keywords:","Mots-clés :","Parole chiave:","Palavras-chave:")) #meta.keywords_list.join(", ")])}
  }
  s("body")
  s("figures")
  s("tables")
  if present("appendix"){{
    let a=local("Apéndice","Appendix","Annexe","Appendice","Apêndice")
    set heading(numbering:(..n)=>if n.pos().len()==1{[#a #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:a)
    counter(heading).update(0)
    s("appendix")
  }}
  if named{
    section(local("Agradecimientos","Acknowledgments","Remerciements","Ringraziamenti","Agradecimentos"),"acknowledgements")
    section(local("Financiación","Funding","Financement","Finanziamento","Financiamento"),"funding")
    section(local("Nota del autor","Author note","Note d’auteur","Nota dell’autore","Nota de autor"),"author-note")
  }
  section(local("Notas","Notes","Notes","Note","Notas"),"notes")
  if present("bibliography") or present("bib_manual"){
    heading(numbering:none,local("Obras citadas","Works cited","Ouvrages cités","Opere citate","Obras citadas"))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  section(local("Material complementario","Supplementary material","Matériel supplémentaire","Materiale supplementare","Material complementar"),"supplement")
}
