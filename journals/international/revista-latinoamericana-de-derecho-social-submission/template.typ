#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let tr(a,b,c,d,e)=if code=="es"{a}else if code=="fr"{c}else if code=="pt"{d}else if code=="it"{e}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:1em,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:(..n)=>{let p=n.pos();if p.len()==1{numbering("I.",p.at(0))}else if p.len()==2{numbering("1.",p.at(1))}else if p.len()==3{numbering("A.",p.last())}else{numbering("a.",p.last())}})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:21pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:12pt,top-edge:12pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figure],[Figura],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tableau],[Tabela],[Tabella]))
  show: oni-figures
  let field(t,c,numbered:false)=if has(c){
    if numbered{heading(t)}else{heading(numbering:none,outlined:false,t)}
    c
    parbreak()
  }
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else if k=="fr"{m("title_fr")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else if k=="fr"{m("keywords_fr")}else{""}
  let titles()={
    set par(justify:false,first-line-indent:0pt)
    for k in ("es","en","fr",code).dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,below:13.8pt,text(weight:if k==code{"bold"}else{"regular"},t))}
    }
  }
  let identities()=if not blind{
    set par(justify:false,first-line-indent:0pt)
    let ns=m("nationality").split(";")
    for (i,a) in people.enumerate(){
      block(width:100%,above:13.8pt,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(ns.at(i,default:"")){block(width:100%,ns.at(i))}
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in ("es","en","fr",code,"pt","it").dedup(){
      let a=abs-for(k)
      let keys=keys-for(k)
      let al=if k=="es"{[Resumen]}else if k=="fr"{[Résumé]}else if k=="pt"{[Resumo]}else if k=="it"{[Riassunto]}else{[Abstract]}
      let kl=if k=="es"{[Palabras clave]}else if k=="fr"{[Mots-clés]}else if k=="pt"{[Palavras-chave]}else if k=="it"{[Parole chiave]}else{[Keywords]}
      if has(a){block(width:100%,above:13.8pt,[#emph(al): #a])}
      if has(keys){block(width:100%,[#emph(kl): #keys]);parbreak()}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Bibliografía],[Bibliography],[Bibliographie],[Bibliografia],[Bibliografia]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],[Annexe],[Anexo],[Appendice]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],[Annexe],[Anexo],[Appendice]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  let mode=m("document_mode",d:"main")
  if mode=="contact"{
    titles()
    identities()
    if not blind{field(tr([Datos de contacto],[Contact details],[Coordonnées],[Dados de contato],[Contatti]),s("author-contact"))}
  }else if mode=="authorisation"{
    block(width:100%,sticky:true,below:21pt,align(center,strong(tr([Carta de autorización],[Publication authorisation],[Lettre d’autorisation],[Carta de autorização],[Lettera di autorizzazione]))))
    if not blind{
      if has(m("declaration_place_date")){block(width:100%,align(right,m("declaration_place_date")))}
      block(width:100%,tr([Instituto de Investigaciones Jurídicas, UNAM],[Institute for Legal Research, UNAM],[Institut de recherches juridiques, UNAM],[Instituto de Pesquisas Jurídicas, UNAM],[Istituto di ricerche giuridiche, UNAM]))
      if has(meta.title){block(width:100%,text(style:"italic",meta.title))}
      s("authorisation")
      for a in people{v(24pt);line(length:45%);parbreak();a.name;parbreak()}
    }
  }else{
    titles()
    identities()
    if not blind and has(s("author-contact")){
      block(width:100%,text(style:"italic",tr([Los datos de contacto se entregan por separado. Seleccione Datos de contacto en la opción de exportación.],[Export the separate author contact sheet using the export option.],[Les coordonnées sont envoyées séparément. Sélectionnez la fiche de contact dans les options d’exportation.],[Os dados de contato são enviados separadamente. Selecione a folha de contato na opção de exportação.],[I contatti vanno inviati separatamente. Selezionare il foglio dei contatti nell’opzione di esportazione.])))
    }
    if not blind and has(s("authorisation")){
      block(width:100%,text(style:"italic",tr([La carta de autorización se entrega por separado. Seleccione Carta de autorización en la opción de exportación.],[Export the separate authorisation letter using the export option.],[La lettre d’autorisation est envoyée séparément. Sélectionnez-la dans les options d’exportation.],[A carta de autorização é enviada separadamente. Selecione-a na opção de exportação.],[La lettera di autorizzazione va inviata separatamente. Selezionarla nell’opzione di esportazione.])))
    }
    abstracts()
    if has(s("introduction")) or has(s("body")) or has(s("conclusions")){
      block(width:100%,sticky:true,above:21pt,below:8.7pt,strong(tr([Sumario],[Contents],[Sommaire],[Sumário],[Sommario])))
      outline(title:none,depth:3,indent:1em)
    }
    field(tr([Introducción],[Introduction],[Introduction],[Introdução],[Introduzione]),s("introduction"),numbered:true)
    s("body")
    field(tr([Conclusiones],[Conclusions],[Conclusion],[Conclusões],[Conclusioni]),s("conclusions"),numbered:true)
    s("figures")
    s("tables")
    refs()
    appendix()
    if not blind{field(tr([Agradecimientos],[Acknowledgements],[Remerciements],[Agradecimentos],[Ringraziamenti]),s("acknowledgements"))}
    field(tr([Financiamiento],[Funding],[Financement],[Financiamento],[Finanziamento]),safe("funding"))
    field(tr([Conflicto de intereses],[Conflict of interest],[Conflit d’intérêts],[Conflito de interesses],[Conflitto d’interessi]),safe("conflict-of-interest"))
    field(tr([Contribución de autoría (CRediT)],[Author contributions (CRediT)],[Contributions des auteurs (CRediT)],[Contribuições de autoria (CRediT)],[Contributi degli autori (CRediT)]),safe("author-contributions"))

  }
}
