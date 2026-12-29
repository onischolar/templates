#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let tr(a,b,c:none)=if code=="es"{a}else if code=="pt" and c!=none{c}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,leading:8.7pt,spacing:8.7pt,first-line-indent:1em)
  set heading(numbering:(..n)=>{let p=n.pos();if p.len()==1{numbering("I.",p.at(0))}else if p.len()==2{numbering("1.",p.at(1))}else if p.len()==3{numbering("A.",p.last())}else{numbering("a.",p.last())}})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:21pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],c:[Tabela]))
  show: oni-figures
  let field(t,c,numbered:false)=if has(c){
    if numbered{heading(t)}else{heading(numbering:none,outlined:false,t)}
    c
    parbreak()
  }
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let titles()={
    set par(justify:false,first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,below:13.8pt,align(center,text(weight:"bold",style:if k=="en"{"italic"}else{"normal"},t)))}
    }
  }
  let identities()=if not blind{
    set par(justify:false,first-line-indent:0pt)
    let nations=m("nationality").split(";")
    for (i,a) in people.enumerate(){
      block(width:100%,above:13.8pt,align(center,a.name))
      let values=(..a.at("affiliation_list",default:()).map(u=>u.name),nations.at(i,default:""),if has(a.at("email",default:"")){[#tr([Correo electrónico:],[Email:],c:[E-mail:]) #a.email]},if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has)
      for v in values{block(width:100%,align(right,v))}
    }
    if has(m("principal_author")){block(width:100%,align(right,[#tr([Autoría principal:],[Principal author:],c:[Autoria principal:]) #m("principal_author")]))}
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en").dedup(){
      let a=abs-for(k)
      let keys=keys-for(k)
      let al=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else{[Abstract]}
      let kl=if k=="es"{[Palabras clave]}else if k=="pt"{[Palavras-chave]}else{[Keywords]}
      if has(a){block(width:100%,above:13.8pt,[#emph(al): #a])}
      if has(keys){block(width:100%,[#emph(kl): #keys]);parbreak()}
    }
    if has(s("abstract-pt")) and code!="pt"{block(width:100%,[ *Resumo:* #s("abstract-pt")])}
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Referencias],[References],c:[Referências]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],c:[Anexo]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],c:[Anexo]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  if m("document_mode",d:"main")=="declaration"{
    block(width:100%,sticky:true,below:21pt,align(center,strong(tr([Carta compromiso],[Commitment letter],c:[Carta de compromisso]))))
    if not blind{
      if has(m("declaration_place_date")){block(width:100%,align(right,m("declaration_place_date")))}
      block(width:100%,tr([A quien corresponda:],[To whom it may concern:],c:[A quem possa interessar:]))
      if has(meta.title){block(width:100%,text(style:"italic",meta.title))}
      s("originality-declaration")
      for a in people{v(24pt);line(length:45%);parbreak();a.name;parbreak()}
    }
  }else{
    titles()
    identities()
    abstracts()
    if has(s("introduction")) or has(s("body")) or has(s("conclusions")){
      block(width:100%,sticky:true,above:21pt,below:8.7pt,align(center,strong(tr([Sumario],[Contents],c:[Sumário]))))
      outline(title:none,depth:3,indent:1em)
    }
    field(tr([Introducción],[Introduction],c:[Introdução]),s("introduction"),numbered:true)
    s("body")
    field(tr([Conclusiones],[Conclusions],c:[Conclusões]),s("conclusions"),numbered:true)
    s("figures")
    s("tables")
    refs()
    appendix()
    if not blind{field(tr([Agradecimientos],[Acknowledgements],c:[Agradecimentos]),s("acknowledgements"))}
    field(tr([Financiamiento],[Funding],c:[Financiamento]),safe("funding"))
    field(tr([Declaración de conflicto de intereses],[Conflict of interest statement],c:[Conflito de interesses]),safe("conflict-of-interest"))
    field(tr([Contribución de autoría (CRediT)],[Author contributions (CRediT)],c:[Contribuições de autoria (CRediT)]),safe("author-contributions"))
    if not blind and has(s("originality-declaration")){
      block(width:100%,text(style:"italic",tr([La carta compromiso se entrega por separado. Seleccione Carta compromiso en la opción de exportación.],[Export the separate commitment letter using the export option.],c:[A carta de compromisso é enviada separadamente. Selecione Carta de compromisso na opção de exportação.])))
    }
  }
}
