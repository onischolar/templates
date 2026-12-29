#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],(),[ ])
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let code=m("lang_code",d:"es")
  let tr(a,b,c)=if code=="es"{a}else if code=="pt"{c}else{b}
  let blind=meta.is_blind
  let people=if blind{()}else{meta.authors}
  set document(title:meta.title,author:people.map(a=>a.name))
  show: oni-academic-defaults
  set page(paper:"us-letter",margin:2.5cm)
  set text(font:("Arial",)+latin-sans,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:1em,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:21pt,below:8.7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show: oni-figures
  let nc=counter("document-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:it=>[]
  show footnote:n=>context{
    nc.step()
    context{
      let i=nc.get().first()
      [#metadata((index:i,body:n.body))<document-endnote>#link(label("document-endnote-"+str(i)),super(str(i)))]
    }
  }
  let field(t,c,numbered:false)=if has(c){
    if numbered{heading(t)}else{heading(numbering:none,t)}
    c
    parbreak()
  }
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="en"{m("title_en")}else if k=="pt"{m("title_pt")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join(", ")}else if k=="es"{m("keywords_es")}else if k=="en"{meta.keywords_en_list.join(", ")}else if k=="pt"{m("keywords_pt")}else{""}
  {
    set par(justify:false,first-line-indent:0pt)
    for k in ("es","en","pt",code).dedup(){
      let title=title-for(k)
      if has(title){block(width:100%,sticky:true,below:13.8pt,text(weight:if k==code{"bold"}else{"regular"},title))}
    }
    if not blind{
      let locations=m("author_location").split(";")
      for (i,a) in people.enumerate(){
        block(width:100%,above:13.8pt,strong(a.name))
        for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
        if has(locations.at(i,default:"")){block(width:100%,locations.at(i))}
        if has(a.at("email",default:"")){block(width:100%,a.email)}
        if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
      }
    }
  }
  {
    set par(first-line-indent:0pt)
    for k in ("es","en","pt",code).dedup(){
      let a=abs-for(k)
      let keys=keys-for(k)
      let al=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else{[Abstract]}
      let kl=if k=="es"{[Palabras clave]}else if k=="pt"{[Palavras-chave]}else{[Keywords]}
      if has(a){block(width:100%,sticky:true,above:18pt,below:8.7pt,strong(al));a;parbreak()}
      if has(keys){block(width:100%,[#strong(kl): #keys]);parbreak()}
    }
  }
  field(tr([Introducción],[Introduction],[Introdução]),s("introduction"),numbered:true)
  s("body")
  field(tr([Conclusión],[Conclusion],[Conclusão]),s("conclusions"),numbered:true)
  s("figures")
  s("tables")
  if not blind{field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))}
  field(tr([Financiamiento],[Funding],[Financiamento]),safe("funding"))
  field(tr([Permisos de uso de datos],[Data-use permissions],[Autorizações de utilização de dados]),safe("data-permission"))
  field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),safe("conflict-of-interest"))
  context{
    let entries=query(<document-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none,tr([Notas],[Notes],[Notas]))
      set par(first-line-indent:0pt)
      for i in entries.map(e=>e.index).dedup(){
        let e=entries.find(e=>e.index==i)
        block(width:100%,[#metadata(none)#label("document-endnote-"+str(i))#super(str(i)) #e.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(numbering:none,tr([Referencias],[References],[Referências]))
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0.5in,leading:8.7pt,entry-spacing:8.7pt)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..n)=>if n.pos().len()==1{[#tr([Anexo],[Appendix],[Anexo]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())},supplement:tr([Anexo],[Appendix],[Anexo]))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
}
