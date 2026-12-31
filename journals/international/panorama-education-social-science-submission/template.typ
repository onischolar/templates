#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let has(x)=x not in (none,"",[],[ ],())
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let mode=m("document_part",d:"main")
  let kind=m("article_type",d:"empirical")
  let arial=m("typeface",d:"times")=="arial"
  let size=if arial{11pt}else{12pt}
  let lead=if kind=="empirical"{size*.725}else{size*1.3}
  let code=m("lang_code",d:"es")
  let tr(es,en,pt)=if code=="en"{en}else if code=="pt"{pt}else{es}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:if arial{("Arial",)+latin-sans}else{("Times New Roman",)+latin-serif},size:size,lang:code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:lead,below:lead)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:4):it=>[#strong[#it.body.]#h(.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(.3em)]
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Tabla],[Table],[Tabela]))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>context if it.kind in (image,table){
    block(width:100%,sticky:true,below:4pt,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)])
    })
  }else{it}
  show figure:set align(left)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  let title-for(k)=if k==code{meta.title}else{m("title_"+k)}
  let titles()={
    set par(first-line-indent:0pt)
    for k in ("es","en","pt"){
      let t=title-for(k)
      if has(t){block(width:100%,sticky:true,above:lead,below:lead,align(center,strong(text(lang:k,t))))}
    }
  }
  let field(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(t,k)=if named and has(s(k)){field(t,k)}else{field(t,k+"-blind")}
  let identities()=if named{
    set par(first-line-indent:0pt)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
    for a in authors{
      let assoc=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      block(width:100%,sticky:true,[#strong(a.name)#if units.len()>1 and assoc.len()>0{super(assoc.map(u=>str(units.position(x=>x==u)+1)).join(","))}])
      for u in assoc{block(width:100%,[#if units.len()>1{super(str(units.position(x=>x==u)+1))} #u])}
      if has(a.at("email",default:"")){block(a.email)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
  }
  let authors-form()=if named{
    set text(font:("Arial",)+latin-sans,size:11pt,top-edge:11pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:4pt,justify:false)
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.at("name",default:""))).flatten().filter(has).dedup()
    titles()
    align(center,{
      authors.map(a=>{
        let assoc=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
        [#a.name#if units.len()>1 and assoc.len()>0{super(assoc.map(u=>str(units.position(x=>x==u)+1)).join(","))}]
      }).join([, ],last:[ y ])
      for (i,u) in units.enumerate(){block(width:100%,[#if units.len()>1{super(str(i+1))} #u])}
      for a in authors{if has(a.at("email",default:"")){block(a.email)}}
    })
    heading[Información de autores]
    let ids=m("author_ids").split(";")
    let cvlac=m("author_cvlac").split(";")
    for (i,a) in authors.enumerate(){
      block(width:100%,sticky:true,strong(a.name))
      if has(ids.at(i,default:"")){block([ID: #ids.at(i)])}
      if has(cvlac.at(i,default:"")){block([CvLAC: #cvlac.at(i)])}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    if has(s("author-bio")){s("author-bio")}
    heading[Tipo de artículo]
    if kind=="empirical"{[Artículo de investigación empírica]}
    else if kind=="review"{[Artículo de revisión o sistematización de literatura]}
    else if kind=="reflection"{[Artículo de reflexión]}
    else{[Artículo de sistematización de experiencias educativas]}
    field([Información sobre el artículo],"project-info")
    let corr=authors.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{corr=(first,)}}
    if corr.len()>0{
      heading[Autor de correspondencia]
      for a in corr{block([#a.name#if has(a.at("email",default:"")){[ — #a.email]}])}
    }
    field([Recomendación de pares externos],"reviewer-recommendations")
  }
  let abstracts()={
    set par(first-line-indent:0pt)
    for k in ("es","en","pt"){
      let a=if k==code{s("abstract")}else{s("abstract-"+k)}
      let extra=if k==code{s("abstract-"+k)}else{none}
      let keys=if k==code{meta.keywords_list.join("; ")}else if k=="en"{meta.keywords_en_list.join("; ")}else{m("keywords_"+k)}
      let al=if k=="es"{[Resumen]}else if k=="en"{[Abstract]}else{[Resumo]}
      let kl=if k=="es"{[Palabras clave]}else if k=="en"{[Keywords]}else{[Palavras-chave]}
      if has(a) or has(extra){
        heading(numbering:none,al)
        if has(a){text(lang:k,a)}
        if has(extra){parbreak();text(lang:k,extra)}
      }
      if has(keys){block(width:100%,above:lead,below:lead,[#emph(kl): #text(lang:k,keys)])}
    }
  }
  let refs()=if has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading(tr([Referencias],[References],[Referências]))
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has(s("bib_manual")){s("bib_manual")}
    oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:.5in,leading:lead,entry-spacing:lead)
  }
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(supplement:tr([Apéndice],[Appendix],[Apêndice]),numbering:(..n)=>if n.pos().len()==1{[#tr([Apéndice],[Appendix],[Apêndice]) #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    show heading.where(level:2):set heading(numbering:none)
    show heading.where(level:3):set heading(numbering:none)
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    show figure.where(kind:image):set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    oni-run-in-headings(s("appendix"))
  }
  if mode=="authors"{authors-form()}
  else{
    titles()
    if named{identities()}
    abstracts()
    if has(s("body")){oni-run-in-headings(s("body"))}
    if has(s("tables")){s("tables")}
    if has(s("figures")){s("figures")}
    if named{field(tr([Agradecimientos],[Acknowledgments],[Agradecimentos]),"acknowledgements");field(tr([Financiación],[Funding],[Financiamento]),"funding");field(tr([Contribuciones de autoría],[Author contributions],[Contribuições dos autores]),"author-contributions")}
    safe(tr([Conflicto de intereses],[Conflict of interest],[Conflitos de interesse]),"conflicts")
    safe(tr([Declaración ética],[Ethics statement],[Declaração ética]),"ethics")
    safe(tr([Disponibilidad de datos],[Data availability],[Disponibilidade de dados]),"data-availability")
    safe(tr([Declaración de IA],[AI disclosure],[Declaração de IA]),"ai-declaration")
    refs()
    appendix()
    if mode=="complete" and named{pagebreak(weak:true);authors-form()}
    else if named and ("author-bio","project-info","reviewer-recommendations").any(k=>has(s(k))){
      block(width:100%,above:lead,text(style:"italic",tr([La información de autores se entrega en un archivo independiente. Expórtela como Información de autores.],[Author information is submitted as a separate file. Select Author information when exporting.],[As informações dos autores são entregues em arquivo separado. Selecione Informações dos autores ao exportar.])))
    }
  }
}
