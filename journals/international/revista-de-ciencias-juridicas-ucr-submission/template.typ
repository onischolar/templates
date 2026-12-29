#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let tr(a,b,c:none)=if code=="es"{a}else if code=="it" and c!=none{c}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"a4",margin:1in)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1.-")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:21pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],c:[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],c:[Tabella]))
  show: oni-figures
  let field(title,c,outlined:true)=if has(c){
    heading(numbering:none,outlined:outlined,title)
    c
    parbreak()
  }
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let key-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let cover()={
    for k in (code,"en","es").dedup(){
      let title=title-for(k)
      if has(title){block(width:100%,sticky:true,above:0pt,below:21pt,align(center,text(size:14pt,weight:"bold",title)))}
    }
    if not blind and (people.len()>0 or has(s("author-bio")) or has(m("telephone"))){
      v(41.4pt)
      for (i,a) in people.enumerate(){
        let info=(
          ..a.at("affiliation_list",default:()).map(u=>u.name),
          if has(a.at("email",default:"")){[#tr([Contacto:],[Contact:],c:[Contatto:]) #a.email]},
          if has(a.at("orcid",default:"")){[ORCID: #a.orcid]},
          if i==0 and has(m("telephone")){[#tr([Teléfono:],[Telephone:],c:[Telefono:]) #m("telephone")]},
          if i==0 and has(s("author-bio")){s("author-bio")}
        ).filter(has).join([; ])
        block(width:100%,align(right,[#a.name#if has(info){footnote(numbering:n=>"*"*(i+1),info)}]))
      }
      if people.len()==0{
        if has(m("telephone")){block(width:100%,m("telephone"))}
        if has(s("author-bio")){s("author-bio")}
      }
    }
    if has(m("received_date")) or has(m("accepted_date")){
      v(41.4pt)
      let dates=(
        if has(m("received_date")){[#tr([Recibido:],[Received:],c:[Ricevuto:]) #m("received_date")]},
        if has(m("accepted_date")){[#tr([Aceptado:],[Accepted:],c:[Accettato:]) #m("accepted_date")]}
      ).filter(has).join([ • ])
      block(width:100%,align(right,[(#dates)]))
    }
  }
  let abstracts()={
    for k in (code,"es","en","it").dedup(){
      let label=if k=="es"{[Resumen]}else if k=="it"{[Riassunto]}else{[Abstract]}
      let keys=if k=="es"{[Palabras clave]}else if k=="it"{[Parole chiave]}else{[Keywords]}
      let c=abs-for(k)
      if has(c){block(width:100%,sticky:true,above:13.8pt,below:8.7pt,text(size:14pt,label));c;parbreak()}
      if has(key-for(k)){block(width:100%,sticky:true,above:13.8pt,below:8.7pt,text(size:14pt,keys));block(width:100%,key-for(k))}
    }
  }
  // Preserve semantic heading fields and the original label when an opening/closing section
  // is supplied inside Body instead of its dedicated slot. No fixed number is injected.
  let plain-headings(c)=if has(c){
    let cs=if c.func()==[].func(){c.children}else{(c,)}
    for it in cs{
      if it.func()==heading and it.depth==1 and lower(number-text(it.body)) in ("introducción","introduction","introduzione","conclusión","conclusiones","conclusion","conclusions","conclusioni","raccomandazioni","recomendaciones","recommendations","bibliografía","bibliografia","bibliography","references"){
        let fs=it.fields()
        let lab=fs.at("label",default:none)
        if lab!=none{let _=fs.remove("label")}
        fs.insert("numbering",none)
        let b=fs.remove("body")
        if lab!=none{[#heading(b,..fs)#lab]}else{heading(b,..fs)}
      }else{it}
    }
  }
  let refs()={
    if has(s("bib_manual")) or slots.bib_entries.len()>0 or has(s("international-documents")) or has(s("legislation")) or has(s("judicial-decisions")){
      heading(numbering:none,tr([Bibliografía],[Bibliography],c:[Bibliografia]))
      if has(s("bib_manual")){s("bib_manual")}
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
      if has(s("international-documents")){heading(level:2,numbering:none,tr([Documentos internacionales],[International documents],c:[Documenti internazionali]));s("international-documents")}
      if has(s("legislation")){heading(level:2,numbering:none,tr([Normativa],[Legislation],c:[Normativa]));s("legislation")}
      if has(s("judicial-decisions")){heading(level:2,numbering:none,tr([Jurisprudencia],[Case law],c:[Giurisprudenza]));s("judicial-decisions")}
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],c:[Appendice]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],c:[Appendice]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  cover()
  counter(footnote).update(0)
  if has(s("body")) or has(s("introduction")) or has(s("abstract")) or has(s("abstract-es")) or has(s("abstract-en")) or has(s("abstract-it")){
    pagebreak(weak:true)
  }
  abstracts()
  if has(s("body")) or has(s("introduction")) or has(s("conclusions")){
    block(width:100%,sticky:true,above:21pt,below:8.7pt,text(size:14pt,tr([Índice],[Contents],c:[Indice])))
    outline(title:none,depth:3,indent:1em)
  }
  field(tr([Introducción],[Introduction],c:[Introduzione]),s("introduction"))
  plain-headings(s("body"))
  field(tr([Conclusiones],[Conclusions],c:[Conclusioni]),s("conclusions"))
  s("figures")
  s("tables")
  if not blind{field(tr([Financiamiento],[Funding],c:[Finanziamento]),s("funding"),outlined:false);field(tr([Agradecimientos],[Acknowledgements],c:[Ringraziamenti]),s("acknowledgements"),outlined:false)}
  field(tr([Conflicto de intereses],[Conflict of interest],c:[Conflitto d’interessi]),if blind{s("conflict-of-interest-blind")}else{s("conflict-of-interest")},outlined:false)
  refs()
  appendix()
}
