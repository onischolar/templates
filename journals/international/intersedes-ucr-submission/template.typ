#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let es=code=="es"
  let tr(a,b,c:none,d:none)=if code=="es"{a}else if code=="pt" and c!=none{c}else if code=="fr" and d!=none{d}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  let mode=m("document_mode",d:"main")
  set document(title:meta.title,author:people.map(a=>a.name))
  let lead=11pt*(1.15*1.5-1)
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,top-edge:11pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0.5cm,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"regular")
  show heading:set block(width:100%,sticky:true,above:18pt,below:lead)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura],d:[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],c:[Tabela],d:[Tableau]))
  show figure.caption:set text(weight:"regular")
  show: oni-figures
  let field(label,c)=if has(c){heading(numbering:none,label);c;parbreak()}
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{m("title")}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let titles()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:6pt,below:12pt,align(center,strong(t)))}
    }
  }
  let identities()=if not blind{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,a.orcid)}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let label=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else if k=="fr"{[Résumé]}else{[Abstract]}
      let key-label=if k=="es"{[Palabras clave:]}else if k=="pt"{[Palavras-chave:]}else if k=="fr"{[Mots-clés :]}else{[Keywords:]}
      field(label,abs-for(k))
      if has(keys-for(k)){block(width:100%)[#strong(key-label) #keys-for(k)]}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,tr([Referencias bibliográficas],[References],d:[Références bibliographiques]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5cm,leading:lead,entry-spacing:lead)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],c:[Apêndice],d:[Annexe]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],c:[Apêndice],d:[Annexe]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }

  let authorinfo()=if not blind{
    identities()
    if has(m("postal_address")){field(tr([Dirección postal],[Postal addresses]),m("postal_address"))}
    field(tr([Personas especialistas recomendadas],[Recommended reviewers]),s("recommended-reviewers"))
    field(tr([Semblanza],[Author biography],d:[Notice biographique]),s("author-bio"))
    field(tr([Contribución de autoría],[Author contributions],d:[Contributions des auteurs]),s("author-contributions"))
  }
  let sign()={v(24pt);block(width:45%,line(length:100%,stroke:0.7pt));block(width:100%,tr([Nombre y firma],[Name and signature],d:[Nom et signature]))}
  let declarations()={
    titles()
    if not blind{
      identities()
      field(tr([Declaración de originalidad],[Originality declaration],d:[Déclaration d’originalité]),s("originality-statement"))
      if has(s("originality-statement")){sign()}
      field(tr([Autorización de uso de imagen],[Image permission]),s("image-permission"))
      if has(s("image-permission")){sign()}
    }
  }
  let front()={titles();identities();abstracts()}
  let body()={
    s("body")
    s("figures")
    s("tables")
    if not blind{
      field(tr([Financiamiento],[Funding],d:[Financement]),s("funding"))
      field(tr([Agradecimientos],[Acknowledgements],d:[Remerciements]),s("acknowledgements"))
    }
    field(tr([Conflicto de intereses],[Conflict of interest],d:[Conflits d’intérêts]),safe("conflict-of-interest"))
    if not blind and (has(s("author-bio")) or has(s("author-contributions")) or has(m("postal_address")) or has(s("recommended-reviewers"))){block(width:100%,tr([Los datos de autoría se incluyen en la exportación de datos de autor.],[Author details are available in the Author information export.],d:[Les renseignements sur les auteurs figurent dans l’export des données d’auteur.]))}
    if not blind and (has(s("originality-statement")) or has(s("image-permission"))){block(width:100%,tr([Los documentos firmados se incluyen en la exportación de la declaración de originalidad.],[Signed statements are available in the Originality declaration export.],d:[Les déclarations signées figurent dans l’export de déclaration d’originalité.]))}
    refs()
    appendix()
  }

  if mode=="author-info"{titles();authorinfo()}
  else if mode=="originality"{declarations()}
  else{front();body()}
}
