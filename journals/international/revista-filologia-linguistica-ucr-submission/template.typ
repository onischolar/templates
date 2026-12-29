#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let tr(a,b,c)=if code=="pt"{c}else if code=="es"{a}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  let opened=m("section",d:"research")=="open-page"
  let size=if opened{12pt}else{11pt}
  let lead=if opened{8.7pt}else{14.3pt}
  set page(paper:"us-letter",margin:2.54cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:size,top-edge:size,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:1.25cm,leading:lead,spacing:lead)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:1):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:2):set text(size:11pt,weight:"bold",style:"normal")
  show heading:set block(width:100%,sticky:true,above:2*lead+size,below:lead)
  show heading.where(level:3):set block(above:lead+size)
  show heading:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.caption:set text(size:11pt,weight:"bold")
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show: oni-figures.with(layout:p=>{
    if p.kind in (table,image){
      let caption()=if has(p.title){
        block(width:100%,sticky:p.kind==table,above:5pt,below:5pt,{
          set align(center)
          set par(justify:false,first-line-indent:0pt)
          set text(size:11pt,weight:"bold",top-edge:11pt,bottom-edge:0pt)
          [#p.number. #p.title]
          if has(p.translated){linebreak();p.translated}
        })
      }
      if p.kind==table{caption()}
      p.body
      if p.kind==image{caption()}
      if has(p.note){block(width:100%,p.note)}
      if has(p.footnotes){p.footnotes}
    }else{p.body;if has(p.caption){p.caption};if has(p.note){p.note};if has(p.footnotes){p.footnotes}}
  })
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:1.35pt,spacing:1.35pt,first-line-indent:0pt)
  show quote.where(block:true):q=>block(width:100%,inset:(left:1.25cm),above:lead,below:lead,{
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(leading:1.35pt,spacing:1.35pt,first-line-indent:0pt)
    q.body
    if q.attribution!=none{parbreak();q.attribution}
  })
  let field(t,c,numbered:false)=if has(c){
    if numbered{heading(t)}else{heading(numbering:none,t)}
    c
    parbreak()
  }
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let titles()={
    set par(first-line-indent:0pt,justify:false)
    set align(center)
    for k in (code,"es","en").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,below:13.8pt,text(size:14pt,weight:"bold",t))}
    }
  }
  let identities()=if not blind{
    set par(justify:false,first-line-indent:0pt)
    let ids=m("author_identifiers").split(";")
    for (i,a) in people.enumerate(){
      block(width:100%,above:13.8pt,align(right,text(size:14pt,style:"italic",a.name)))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(ids.at(i,default:"")){block(width:100%,ids.at(i))}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(leading:11.7pt,spacing:11.7pt)
    for k in ("es","en",code,"pt","de","fr").dedup(){
      let a=abs-for(k)
      let keys=keys-for(k)
      let al=if k=="es"{[RESUMEN]}else if k=="pt"{[RESUMO]}else if k=="de"{[ZUSAMMENFASSUNG]}else if k=="fr"{[RÉSUMÉ]}else{[ABSTRACT]}
      let kl=if k=="es"{[Palabras clave]}else if k=="pt"{[Palavras-chave]}else if k=="de"{[Schlüsselwörter]}else if k=="fr"{[Mots-clés]}else{[Keywords]}
      if has(a){block(width:100%,sticky:true,above:18pt,below:8.7pt,align(center,strong(al)));a;parbreak()}
      if has(keys){block(width:100%,[#strong(kl): #keys]);parbreak()}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,tr([Bibliografía],[References],[Referências bibliográficas]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:lead,entry-spacing:lead)
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],[Anexo]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],[Anexo]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  titles()
  identities()
  abstracts()
  field(tr([Introducción],[Introduction],[Introdução]),s("introduction"),numbered:true)
  s("body")
  field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"),numbered:true)
  s("figures")
  s("tables")
  if not blind{field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))}
  field(tr([Financiamiento],[Funding],[Financiamento]),safe("funding"))
  field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),safe("conflict-of-interest"))
  if has(s("notes")){field(tr([Notas],[Notes],[Notas]),s("notes"))}
  refs()
  appendix()
}
