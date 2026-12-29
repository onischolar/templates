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
  set page(paper:"us-letter",margin:(x:3cm,y:2.5cm),numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0.5cm,leading:1.8pt,spacing:1.8pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:18pt,below:1.8pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt,justify:true)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura],d:[Figure]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],c:[Tabela],d:[Tableau]))
  show: oni-figures
  show quote.where(block:true):q=>block(width:100%,inset:(left:0.5cm),above:13.8pt,below:13.8pt,{set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt);q.body;if q.attribution!=none{align(right,[— #q.attribution])}})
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
    for k in (code,"es","en","fr").dedup(){
      let label=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else if k=="fr"{[Résumé]}else{[Abstract]}
      let key-label=if k=="es"{[Palabras clave:]}else if k=="pt"{[Palavras-chave:]}else if k=="fr"{[Mots-clés :]}else{[Keywords:]}
      field(label,abs-for(k))
      if has(keys-for(k)){block(width:100%)[#strong(key-label) #keys-for(k)]}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,tr([Referencias bibliográficas],[References],d:[Références bibliographiques]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5cm,leading:1.8pt,entry-spacing:1.8pt)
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
    if has(m("profession")){field(tr([Profesión],[Profession],d:[Profession]),m("profession"))}
    if has(m("academic_degree")){field(tr([Formación académica],[Academic background],d:[Formation]),m("academic_degree"))}
    field(tr([Líneas de investigación],[Research interests],d:[Axes de recherche]),s("research-interests"))
    field(tr([Publicaciones recientes],[Recent publications],d:[Publications récentes]),s("recent-publications"))
    field(tr([Proyecto de investigación],[Research project],d:[Projet de recherche]),s("research-project"))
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
    if not blind and (has(s("author-bio")) or has(s("author-contributions")) or has(m("profession")) or has(m("academic_degree")) or has(s("research-interests")) or has(s("recent-publications")) or has(s("research-project"))){block(width:100%,tr([Los datos de autoría se incluyen en la exportación de datos de autor.],[Author details are available in the Author information export.],d:[Les renseignements sur les auteurs figurent dans l’export des données d’auteur.]))}
    if not blind and (has(s("originality-statement")) or false){block(width:100%,tr([Los documentos firmados se incluyen en la exportación de la declaración de originalidad.],[Signed statements are available in the Originality declaration export.],d:[Les déclarations signées figurent dans l’export de déclaration d’originalité.]))}
    refs()
    appendix()
  }

  let art(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    let label=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    pdf.artifact([#metadata((label:label,supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes))<rmcps-art>])
    if mode=="main"{block(width:100%)[#f.supplement #label. #data.title — #tr([Insertar aquí; la imagen figura en la exportación independiente de imágenes.],[Insert here; the image is in the Separate figures export.],d:[Insérer ici ; l’image figure dans l’export indépendant des figures.])]}
  }
  let capture(c,source-only:false)={
    show figure.where(kind:image):art
    if source-only{
      show figure.where(kind:table):none
      show table:none
      show selector(text).or(raw,quote,heading,ref,math.equation,list,enum,parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(c)
    }else{c}
  }
  set footnote.entry(separator:none) if mode=="artwork"
  show footnote.entry:e=>context if mode!="artwork" or not query(<source-note>).any(m=>m.value==e.note.location()){e}
  if mode=="author-info"{titles();authorinfo()}
  else if mode=="originality"{declarations()}
  else if mode=="complete"{front();body()}
  else if mode=="main"{front();capture(body())}
  else{
    block(width:100%,sticky:true,below:8pt,strong(meta.title))
    capture({s("body");s("figures");s("tables");appendix()},source-only:true)
    context{
      for (i,p) in query(<rmcps-art>).map(x=>x.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,p.body)
        if has(p.title) or has(p.label){block(width:100%,sticky:true,above:6pt,[#strong[#p.supplement #p.label.] #p.title])}
        if has(p.translated){p.translated}
        if has(p.note){p.note}
        if has(p.footnotes){p.footnotes}
      }
    }
  }
}
