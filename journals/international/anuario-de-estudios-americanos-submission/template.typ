#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let selected=g("manuscript_language",d:"auto")
  let lang=if selected=="auto"{meta.lang_code.split("-").first()}else{selected}
  let tr(es,en,fr:none,pt:none)=if lang=="es"{es}else if lang=="fr" and fr!=none{fr}else if lang=="pt" and pt!=none{pt}else{en}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:lang,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:1em,justify:true)
  show strong: e=>e.body
  show underline: e=>e.body
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:lead,below:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],fr:[Tableau],pt:[Tabela]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],fr:[Figure],pt:[Figura]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#c.supplement#if n!=none{[ #n]}. #c.body])
  }
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:8pt,spacing:8pt,first-line-indent:0pt,hanging-indent:0.5cm)
  let section(title,k)=if present(k){heading(numbering:none,title);s(k)}
  let title()=if has(meta.title){block(width:100%,below:6pt,sticky:true,align(center,meta.title))}
  let identity()=if named{
    set par(first-line-indent:0pt,justify:false)
    for a in authors{
      block(width:100%,a.name)
      let info=(a.affiliation_list.map(u=>u.at("name",default:"")).join("; "),a.at("location",default:""),a.at("address",default:""),a.at("email",default:"")).filter(has)
      if info.len()>0{block(info.join("; "))}
      let orcid=a.at("orcid",default:"")
      if has(orcid){block([ORCID: #link(if orcid.starts-with("https://"){orcid}else{"https://orcid.org/"+orcid},orcid)])}
    }
    section(tr([Nota de autoría],[Author note],fr:[Note d’auteur],pt:[Nota de autoria]),"author-note")
  }
  let front-item(k,title,label,kw,kw-label)={
    if present(k){block(width:100%,[#label: #s(k)])}
    if has(kw){block(width:100%,above:6pt,[#kw-label: #kw])}
  }
  let front()={
    title()
    let other=(g("title_es"),g("title_en")).filter(v=>has(v) and v!=meta.title).dedup()
    for v in other{block(width:100%,below:lead,sticky:true,align(center,v))}
    identity()
    front-item("abstract",none,tr([Resumen],[Abstract],fr:[Résumé],pt:[Resumo]),meta.keywords_list.join("; "),tr([Palabras clave],[Keywords],fr:[Mots-clés],pt:[Palavras-chave]))
    if present("abstract-es") and s("abstract-es")!=s("abstract") or has(g("keywords_es")){front-item("abstract-es",none,[Resumen],g("keywords_es"),[Palabras clave])}
    if present("abstract-en") and s("abstract-en")!=s("abstract") or has(g("keywords_en")){front-item("abstract-en",none,[Abstract],g("keywords_en"),[Keywords])}
    if has(g("word_count")){block([#tr([Número de palabras],[Word count],fr:[Nombre de mots],pt:[Número de palavras]): #g("word_count")])}
  }
  let decls()={
    if named{
      section(tr([Agradecimientos],[Acknowledgments],fr:[Remerciements],pt:[Agradecimentos]),"acknowledgements")
      section(tr([Financiación],[Funding],fr:[Financement],pt:[Financiamento]),"funding")
      if present("conflicts"){section(tr([Declaración de conflicto de intereses],[Conflict of interest declaration],fr:[Déclaration de conflits d’intérêts],pt:[Declaração de conflitos de interesse]),"conflicts")}
      else if g("no_conflicts",d:false){heading(numbering:none,tr([Declaración de conflicto de intereses],[Conflict of interest declaration]));tr([Las personas autoras declaran no tener conflictos de intereses financieros, profesionales o personales.],[The authors declare no financial, professional or personal conflicts of interest.],fr:[Les auteurs déclarent n’avoir aucun conflit d’intérêts.],pt:[Os autores declaram não ter conflitos de interesses.])}
    }
    section(tr([Disponibilidad de datos],[Data availability],fr:[Disponibilité des données],pt:[Disponibilidade de dados]),if named{"data-availability"}else{"data-availability-blind"})
    section(tr([Declaración de uso de IA],[AI declaration],fr:[Déclaration d’utilisation de l’IA],pt:[Declaração de uso de IA]),if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none,tr([Referencias bibliográficas],[References],fr:[Références bibliographiques],pt:[Referências bibliográficas]))
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:1em)}else{s("bib_manual")}
  }
  if mode=="supplement"{
    title()
    heading(numbering:none,tr([Anexo],[Annex],fr:[Annexe],pt:[Anexo]))
    s("supplement");refs()
  }else{
    front()
    s("body");s("figures");s("tables")
    if present("appendix"){{
      let unit=tr([Anexo],[Annex],fr:[Annexe],pt:[Anexo])
      set heading(numbering:(..n)=>if n.pos().len()==1{[#unit #numbering("1",n.pos().first())]}else{numbering("1.1",..n.pos())},supplement:unit)
      counter(heading).update(0)
      s("appendix")
    }}
    if mode=="complete"{section(tr([Material suplementario],[Supplementary material],fr:[Matériel supplémentaire],pt:[Material suplementar]),"supplement")}
    else if present("supplement"){block(tr([El material suplementario se presenta en archivos Anexo separados.],[Supplementary material is supplied in separate annex files.],fr:[Le matériel supplémentaire est fourni en annexes séparées.],pt:[O material suplementar é enviado em anexos separados.]))}
    decls()
    section(tr([Notas],[Notes],fr:[Notes],pt:[Notas]),"notes")
    if named{section(tr([Declaración de contribución de autoría],[Author contribution declaration],fr:[Déclaration de contribution des auteurs],pt:[Declaração de contribuição dos autores]),"author-contributions")}
    refs()
  }
}
