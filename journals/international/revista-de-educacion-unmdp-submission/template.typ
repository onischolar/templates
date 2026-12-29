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
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:code)
  set par(justify:true,first-line-indent:0pt,leading:7.25pt,spacing:10.25pt)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:17.25pt,below:7.25pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Cuadro],[Table],[Quadro]))
  show: oni-figures.with(layout:p=>{
    if p.kind in (image,table){
      if has(p.title){
        block(width:100%,sticky:true,above:10pt,below:5pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false)
          [#p.number. #p.title]
          if has(p.translated){linebreak();p.translated}
        })
      }
      p.body
      if has(p.note){
        block(width:100%,above:4pt,{
          set align(left)
          set par(first-line-indent:0pt,justify:false)
          p.note
        })
      }
      if has(p.footnotes){p.footnotes}
    }else{
      p.body
      if has(p.caption){p.caption}
      if has(p.note){p.note}
      if has(p.footnotes){p.footnotes}
    }
  })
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
  let field(t,c)=if has(c){heading(t);c;parbreak()}
  let safe(k)=if blind{s(k+"-blind")}else{s(k)}
  let title-for(k)=if k==code{meta.title}else if k=="es"{m("title_es")}else if k=="pt"{m("title_pt")}else if k=="en"{m("title_en")}else{""}
  let abs-for(k)=if k==code{(s("abstract"),s("abstract-"+k)).filter(has).join([ ])}else{s("abstract-"+k)}
  let keys-for(k)=if k==code{meta.keywords_list.join("; ")}else if k=="es"{m("keywords_es")}else if k=="pt"{m("keywords_pt")}else if k=="en"{meta.keywords_en_list.join("; ")}else{""}
  let titles()={
    set par(first-line-indent:0pt,justify:false)
    for k in (code,"es","en","pt").dedup(){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,below:10pt,text(size:11pt,weight:if k==code{"bold"}else{"regular"},t))}
    }
  }
  let identities()=if not blind{
    let countries=m("author_country").split(";")
    set par(justify:false,first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      block(width:100%,above:7.25pt,strong(a.name))
      for u in a.at("affiliation_list",default:()){if has(u.name){block(width:100%,u.name)}}
      if has(countries.at(i,default:"")){block(width:100%,countries.at(i))}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("orcid",default:"")){block(width:100%,[ORCID: #a.orcid])}
    }
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in (code,"es","en","pt").dedup(){
      let a=abs-for(k)
      let keys=keys-for(k)
      let al=if k=="es"{[Resumen]}else if k=="pt"{[Resumo]}else{[Abstract]}
      let kl=if k=="es"{[Palabras clave]}else if k=="pt"{[Palavras-chave]}else{[Keywords]}
      if has(a){
        block(width:100%,sticky:true,above:14pt,below:7.25pt,strong(al))
        {
          show footnote:n=>text(style:"italic",[#tr([Nota no admitida en el resumen. Traslade al texto:],[Notes are not accepted in the abstract. Move this to the main text:],[Não são permitidas notas no resumo. Mova para o texto:]) #n.body])
          a
        }
        parbreak()
      }
      if has(keys){block(width:100%,[#strong(kl): #keys]);parbreak()}
    }
  }
  let notes()=context{
    let entries=query(<document-endnote>).map(e=>e.value)
    if entries.len()>0 or has(s("notes")){
      heading(tr([Notas],[Notes],[Notas]))
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
      for i in entries.map(e=>e.index).dedup(){
        let e=entries.find(e=>e.index==i)
        block(width:100%,[#metadata(none)#label("document-endnote-"+str(i))#super(str(i)) #e.body])
      }
      if has(s("notes")){s("notes")}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Referencias bibliográficas],[References],[Referências bibliográficas]))
    set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:1.35pt,spacing:1.35pt)
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:0pt,leading:1.35pt,entry-spacing:1.35pt)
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
  if m("document_mode",d:"main")=="author-info"{
    if not blind{
      field(tr([CV resumido],[Short CV],[Currículo resumido]),s("author-bio"))
      field(tr([Proyectos de investigación],[Research projects],[Projetos de pesquisa]),s("project-info"))
      field(tr([Referencias omitidas en la versión anónima],[References omitted from the anonymous manuscript],[Referências omitidas no manuscrito anônimo]),s("supplemental-references"))
    }
  }else{
    if not blind and ("author-bio","project-info","supplemental-references").any(k=>has(s(k))){
      block(width:100%,text(style:"italic",tr([El CV, los proyectos y las referencias identificadoras se entregan en un archivo complementario. Seleccione Datos de autoría al exportar.],[Export the separate author-information file for CV, project details and identifying references.],[O currículo, os projetos e as referências identificadoras são enviados em arquivo complementar. Selecione Dados de autoria ao exportar.])))
    }
    abstracts()
    field(tr([Introducción],[Introduction],[Introdução]),s("introduction"))
    s("body")
    field(tr([Conclusiones],[Conclusions],[Conclusões]),s("conclusions"))
    s("figures")
    s("tables")
    if not blind{field(tr([Agradecimientos],[Acknowledgements],[Agradecimentos]),s("acknowledgements"))}
    field(tr([Financiamiento],[Funding],[Financiamento]),safe("funding"))
    field(tr([Conflicto de intereses],[Conflict of interest],[Conflito de interesses]),safe("conflict-of-interest"))
    notes()
    refs()
    appendix()
  }
}
