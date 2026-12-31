#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults.with(quote-inset: (left: 1.27cm))
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let lang=meta.lang_code
  let tr(pt,en,es,fr)=if lang=="pt"{pt}else if lang=="es"{es}else if lang=="fr"{fr}else{en}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.54cm,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,lang:lang,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:4):it=>[#emph[#strong[#it.body.]]#h(.3em)]
  show heading.where(level:5):it=>[#emph[#it.body.]#h(.3em)]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)

  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let sec(k,l)=if has(s(k)){heading(numbering:none,l);s(k)}
  let notice(v)=block(width:100%,text(style:"italic",v))
  let title(v)=if has(v){block(width:100%,align(center,strong(v)))}
  let translations()={
    for (lc,abs,kw) in (("pt",[Resumo],[Palavras-chave:]),("en",[Abstract],[Keywords:]),("es",[Resumen],[Palabras clave:])) {
      let current=lang==lc
      let tt=if current{meta.title}else{g("title_"+lc)}
      let av=if current and has(s("abstract")){s("abstract")}else{s("abstract-"+lc)}
      let kv=if current{meta.keywords_list.join("; ")}else{g("keywords_"+lc)}
      if has(tt) or has(av) or has(kv) or has(s("body")){
        if has(tt){title(tt)}
        else{notice(tr([Título não preenchido.],[Title not provided.],[Título no indicado.],[Titre non renseigné.]))}
        heading(numbering:none,abs)
        if has(av){av}else if has(s("body")){notice(tr([Resumo não preenchido.],[Abstract not provided.],[Resumen no indicado.],[Résumé non renseigné.]))}
        if current and has(s("abstract")) and has(s("abstract-"+lc)) and s("abstract")!=s("abstract-"+lc){
          notice(tr([Resumo adicional no mesmo idioma:],[Additional abstract in the same language:],[Resumen adicional en el mismo idioma:],[Résumé supplémentaire dans la même langue :]))
          s("abstract-"+lc)
        }
        if has(kv){block(width:100%)[#strong(kw) #kv]}
      }
    }
    if lang=="fr"{
      title(meta.title)
      sec("abstract",[Résumé])
      if meta.keywords_list.len()>0{block(width:100%)[*Mots-clés:* #meta.keywords_list.join("; ")]}
    }
  }
  let identity()=if named{
    for a in authors{
      block(width:100%)[#strong(a.name)
        #if a.affiliation_list.len()>0{linebreak();a.affiliation_list.map(u=>u.name).filter(has).join("; ")}
        #if has(a.at("email",default:"")){linebreak();a.email}
        #if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}]
    }
    if has(g("correspondence_address")){block(width:100%)[#strong(tr([Correspondência:],[Correspondence:],[Correspondencia:],[Correspondance:])) #g("correspondence_address")]}
    sec("author-citation-names",tr([Nomes para citação],[Names for citation],[Nombres para cita],[Noms pour citation]))
    sec("author-note",tr([Nota de autoria],[Author note],[Nota de autoría],[Note d’auteur]))
    sec("author-bio",tr([Titulação e biografia],[Qualifications and biography],[Titulación y biografía],[Titres et biographie]))
    sec("correspondence",tr([Correspondência],[Correspondence],[Correspondencia],[Correspondance]))
  }
  let titlepage()={
    for lc in ("pt","en","es"){title(if lang==lc{meta.title}else{g("title_"+lc)})}
    if has(g("short_title")){block(width:100%)[#strong(tr([Título reduzido:],[Short title:],[Título abreviado:],[Titre court:])) #g("short_title")]}
    identity()
    if named{
      sec("funding",tr([Financiamento],[Funding],[Financiación],[Financement]))
      sec("author-contributions",tr([Contribuições],[Author contributions],[Contribuciones],[Contributions]))
    }
  }
  let cover()={
    title(tr([Carta à Editora e Editor-Chefes],[Letter to the editors],[Carta a los editores],[Lettre aux rédacteurs]))
    title(meta.title)
    let typ=g("article_type",d:"research")
    block(width:100%)[#strong(tr([Tipo de texto:],[Article type:],[Tipo de texto:],[Type de texte:])) #if typ=="theory"{[Estudo teórico]}else if typ=="experience"{[Relato de experiência]}else{[Relato de pesquisa]}]
    if named{identity();sec("cover-letter",tr([Carta],[Cover letter],[Carta],[Lettre]));sec("ethics",tr([Ética],[Ethics],[Ética],[Éthique]))
      sec("author-contributions",tr([Contribuições],[Author contributions],[Contribuciones],[Contributions]))
      for a in authors{block(width:100%,above:24pt)[#line(length:50%)#linebreak()#a.name]}
    }
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let parts=if material.has("children"){material.children}else{(material,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr([Apêndice],[Appendix],[Apéndice],[Annexe]))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:15.6pt,below:8.7pt,sticky:true,strong([#tr([Apêndice],[Appendix],[Apéndice],[Annexe]) #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let refs()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none,tr([Referências],[References],[Referencias],[Références]))
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.27cm)
  }
  if mode=="title"{titlepage();return}
  if mode=="cover"{cover();return}
  if mode=="appendix"{title(tr([Apêndice para conferência — não submeter],[Appendix proof — do not submit],[Apéndice para revisión — no enviar],[Annexe de contrôle — ne pas soumettre]));appendix();s("supplementary");refs();return}
  translations()
  if named{identity()}
  {
    set par(first-line-indent:(amount:1.27cm,all:true))
    oni-run-in-headings(s("body"),levels:(3,4,5))
  }
  s("tables");s("figures")
  if has(s("appendix")) or has(s("supplementary")){
    if mode=="complete"{appendix();s("supplementary")}
    else{notice(tr([A PCP não aceita anexos. O conteúdo está disponível na exportação de conferência do apêndice; não o envie à revista.],[PCP does not accept appendices. This material is available in the Appendix proof export; do not submit it.],[PCP no acepta anexos. El contenido está en la exportación de revisión del apéndice; no lo envíe.],[PCP n’accepte pas les annexes. Ce contenu figure dans l’export de contrôle; ne pas le soumettre.]))}
  }
  if named{
    sec("acknowledgements",tr([Agradecimentos],[Acknowledgments],[Agradecimientos],[Remerciements]))
    if mode=="complete"{titlepage();cover()}
    else if has(s("funding")) or has(s("author-contributions")) or has(s("ethics")) or has(s("cover-letter")){
      notice(tr([Financiamento e contribuições: exporte a folha de rosto. Carta e informações éticas: exporte a carta aos editores.],[Funding and contributions: export the Title page. Letter and ethics details: export the Cover letter.],[Financiación y contribuciones: exporte la portada. Carta y ética: exporte la carta a los editores.],[Financement et contributions : exportez la page de titre. Lettre et éthique : exportez la lettre aux rédacteurs.]))
    }
  }
  sec(if named{"data-availability"}else{"anonymous-data-availability"},tr([Disponibilidade de dados],[Data availability],[Disponibilidad de datos],[Disponibilité des données]))
  sec(if named{"competing-interests"}else{"anonymous-competing-interests"},tr([Conflitos de interesse],[Conflicts of interest],[Conflictos de intereses],[Conflits d’intérêts]))
  sec("ai-use",tr([Uso de IA],[AI use],[Uso de IA],[Usage de l’IA]))
  refs()
}
