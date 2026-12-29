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
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:false,first-line-indent:0.5in,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura],d:[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],c:[Tabela],d:[Tableau]))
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
    for k in (code,"es","en","pt","fr").dedup(){
      let label=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else if k=="fr"{[Résumé]}else{[Abstract]}
      let key-label=if k=="es"{[Palabras clave:]}else if k=="pt"{[Palavras-chave:]}else if k=="fr"{[Mots-clés :]}else{[Keywords:]}
      field(label,abs-for(k))
      if has(keys-for(k)){block(width:100%)[#strong(key-label) #keys-for(k)]}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Referencias bibliográficas],[References],c:[Referências bibliográficas],d:[Références bibliographiques]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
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
  let authorsheet()=if not blind{
    identities()
    if has(m("postal_address")){field(tr([Dirección postal],[Postal address],c:[Endereço postal],d:[Adresse postale]),m("postal_address"))}
    if has(m("academic_degree")){field(tr([Grado académico],[Academic degree],c:[Grau acadêmico],d:[Diplôme]),m("academic_degree"))}
    if has(m("nationality")){field(tr([Nacionalidad],[Nationality]),m("nationality"))}
    if has(m("phone")){field(tr([Teléfono],[Telephone]),m("phone"))}
    field(tr([Líneas de investigación],[Research interests],c:[Linhas de pesquisa],d:[Axes de recherche]),s("research-interests"))
    field(tr([Publicaciones recientes],[Recent publications],c:[Publicações recentes],d:[Publications récentes]),s("recent-publications"))
    field(tr([Semblanza],[Author biography],c:[Biografia],d:[Biographie]),s("author-bio"))
    field(tr([Contribución de autoría],[Author contributions],c:[Contribuições dos autores],d:[Contributions des auteurs]),s("author-contributions"))
  }

  if mode=="declarations"{
    titles()
    if not blind{
      identities()
      field(tr([Compromiso de exclusividad],[Exclusivity undertaking]),s("originality-statement"))
      if has(s("originality-statement")){v(24pt);block(width:45%,line(length:100%,stroke:0.7pt));block(width:100%,tr([Nombre y firma],[Name and signature]))}
      if has(s("ai-signed-declaration")){pagebreak(weak:true);field(tr([Declaración de uso de inteligencia artificial],[AI use declaration]),s("ai-signed-declaration"));v(24pt);block(width:45%,line(length:100%,stroke:0.7pt));block(width:100%,tr([Nombre y firma],[Name and signature]))}
    }
  }else{
    titles()
    abstracts()
    s("body")
    s("figures")
    s("tables")
    if not blind{field(tr([Financiamiento],[Funding]),s("funding"));field(tr([Agradecimientos],[Acknowledgements]),s("acknowledgements"))}
    field(tr([Uso de IA en agradecimientos],[AI acknowledgement]),safe("ai-acknowledgement"))
    field(tr([Declaración sobre el uso de IA],[AI use declaration]),safe("ai-disclosure"))
    field(tr([Conflicto de intereses],[Conflict of interest]),safe("conflict-of-interest"))
    refs()
    appendix()
    if not blind and (people.len()>0 or has(s("author-bio")) or has(s("research-interests")) or has(s("recent-publications")) or has(s("author-contributions")) or has(m("postal_address")) or has(m("nationality")) or has(m("phone"))){
      pagebreak(weak:true)
      heading(tr([Ficha de autoría],[Author information]))
      authorsheet()
    }
    if not blind and (has(s("originality-statement")) or has(s("ai-signed-declaration"))){block(width:100%,tr([Los documentos que requieren firma se incluyen en la exportación de declaraciones.],[The documents requiring signatures are in the Signed declarations export.]))}
  }
}
