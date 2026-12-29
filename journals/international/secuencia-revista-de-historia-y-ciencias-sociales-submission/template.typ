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
  set par(justify:false,first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20pt,below:15.6pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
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
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:15.6pt,entry-spacing:15.6pt)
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

  show quote.where(block:true):q=>block(width:100%,inset:(left:0.5in),above:12pt,below:12pt,{
    set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
    q.body
    if q.attribution!=none{align(right,[— #q.attribution])}
  })
  let art(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let label=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,label:label,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<seq-art>])
    block(width:100%)[#f.supplement #label — #tr([Insertar aquí; véase al final del manuscrito.],[Insert here; see at the end of the manuscript.],c:[Inserir aqui; ver no final do manuscrito.],d:[Insérer ici ; voir à la fin du manuscrit.])]
  }
  let capture(c)={
    show figure.where(kind:table).or(figure.where(kind:image)):art
    show table:t=>pdf.artifact([#metadata((kind:table,label:none,supplement:none,body:t,title:none,translated:none,note:none,footnotes:none))<seq-art>#block(width:100%,tr([Tabla al final del manuscrito.],[Table at the end of the manuscript.],c:[Tabela no final do manuscrito.],d:[Tableau à la fin du manuscrit.]))])
    c
  }
  let replay()=context{
    for p in query(<seq-art>).map(x=>x.value){
      pagebreak(weak:true)
      if has(p.title) or has(p.label){block(width:100%,sticky:true,above:6pt,below:6pt,[#strong[#p.supplement #p.label.] #p.title])}
      if has(p.translated){block(width:100%,sticky:true,p.translated)}
      if p.kind==table{p.body}else{align(center,p.body)}
      if has(p.note){block(width:100%,p.note)}
      if has(p.footnotes){p.footnotes}
    }
  }
  let funding=if has(s("funding")){s("funding")}else if m("no_funding",d:false){tr([Esta investigación es resultado de los intereses investigativos del autor y no contó con financiación.],[This research arose from the author's research interests and did not receive funding.],c:[Esta pesquisa resulta dos interesses de investigação do autor e não recebeu financiamento.],d:[Cette recherche est issue des intérêts de recherche de l’auteur et n’a reçu aucun financement.])}
  if mode=="author-info"{
    titles()
    authorsheet()
    if not blind{field(tr([Financiamiento],[Funding],c:[Financiamento],d:[Financement]),funding)}
    field(tr([Conflicto de intereses],[Conflict of interest],c:[Conflito de interesses],d:[Conflit d’intérêts]),safe("conflict-of-interest"))
    field(tr([Declaratoria de uso de IA],[AI use declaration],c:[Declaração de uso de IA],d:[Déclaration d’utilisation de l’IA]),safe("ai-disclosure"))
  }else if mode=="originality"{
    titles()
    if not blind{
      identities()
      field(tr([Declaración de originalidad],[Originality declaration],c:[Declaração de originalidade],d:[Déclaration d’originalité]),s("originality-statement"))
      if has(s("originality-statement")){v(24pt);block(width:45%,line(length:100%,stroke:0.7pt));block(width:100%,tr([Firma],[Signature],c:[Assinatura],d:[Signature]))}
    }
  }else{
    titles()
    identities()
    abstracts()
    capture({s("body");s("figures");s("tables")})
    if not blind{field(tr([Financiamiento],[Funding],c:[Financiamento],d:[Financement]),funding);field(tr([Agradecimientos],[Acknowledgements],c:[Agradecimentos],d:[Remerciements]),s("acknowledgements"))}
    field(tr([Declaratoria de uso de IA],[AI use declaration],c:[Declaração de uso de IA],d:[Déclaration d’utilisation de l’IA]),safe("ai-disclosure"))
    refs()
    field(tr([Otras fuentes],[Other sources],c:[Outras fontes],d:[Autres sources]),s("other-sources"))
    capture(appendix())
    replay()
    if not blind and (has(s("author-bio")) or has(s("author-contributions")) or has(s("research-interests")) or has(s("recent-publications")) or has(s("conflict-of-interest")) or has(m("postal_address")) or has(m("academic_degree"))){block(width:100%,tr([Los datos de autoría y declaración de conflicto se incluyen en la portada de autores.],[Author details and the conflicts declaration are in the Author cover sheet export.],c:[Os dados de autoria e a declaração de conflito estão na folha de autores.],d:[Les renseignements sur les auteurs et les conflits figurent dans la page de garde.]))}
    if not blind and has(s("originality-statement")){block(width:100%,tr([La declaración de originalidad se incluye en su exportación independiente.],[The originality declaration is in its separate export.],c:[A declaração de originalidade está na exportação separada.],d:[La déclaration d’originalité figure dans son export distinct.]))}
  }
}
