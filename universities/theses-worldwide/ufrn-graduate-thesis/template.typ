#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset: (left: 4cm), continued:("(continua)","(continuação)","(conclusão)"),repeat-caption:true)
  let field(k,default:"")={
    let v=meta.at(k,default:default)
    if v in (none,""){default}else{v}
  }
  let content(k)=slots.at(k,default:none)
  let present(k)=content(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let people=if named{meta.authors.map(a=>a.name)}else{()}
  let degree=field("degree",default:"Mestre")
  let form=if degree in ("Doutor","Doutora"){"Tese"}else{"Dissertação"}
  let city=field("city",default:"Natal")
  let lead=8.7pt
  let blank=29.4pt
  let page-next()=pagebreak(weak:true)
  let centre(c)=block(width:100%,{
    set par(first-line-indent:0pt,justify:false)
    align(center,c)
  })
  let front-head(c)=block(width:100%,above:0pt,below:blank,sticky:true,centre(strong(c)))
  let full-title()=[#upper(meta.title)#if field("subtitle")!=""{[: #upper(field("subtitle"))]}]
  let degree-text()=[#form apresentada ao #if field("programme")!=""{[Programa de Pós-Graduação em #field("programme")]}else{[Programa de Pós-Graduação]} da Universidade Federal do Rio Grande do Norte, como requisito parcial à obtenção do título de #degree#if field("degree_area")!=""{[ em #field("degree_area")]}else if field("programme")!=""{[ em #field("programme")]}.]
  let nature(advisors:true)=pad(left:8cm,block(width:100%,{
    set align(left)
    set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:1.8pt)
    degree-text()
    if advisors and named and field("supervisor")!=""{v(10pt);[Orientador(a): #field("supervisor")]}
    if advisors and named and field("cosupervisor")!=""{parbreak();[Coorientador(a): #field("cosupervisor")]}
  }))
  let img-slot(k,w,h,alt)={
    if present(k){
      show figure:set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:w,height:h,fit:"contain",alt:alt)
      content(k)
    }
  }
  let licenses=(
    by:("Atribuição","Permite redistribuir, adaptar e utilizar a obra, inclusive comercialmente, com crédito à autoria."),
    "by-sa":("Atribuição-CompartilhaIgual","Permite adaptar e redistribuir, inclusive comercialmente, com crédito à autoria e as mesmas condições de licença."),
    "by-nd":("Atribuição-SemDerivações","Permite redistribuir a obra inalterada, inclusive comercialmente, com crédito à autoria."),
    "by-nc":("Atribuição-NãoComercial","Permite adaptar e redistribuir para fins não comerciais, com crédito à autoria."),
    "by-nc-sa":("Atribuição-NãoComercial-CompartilhaIgual","Permite adaptar e redistribuir para fins não comerciais, com crédito à autoria e a mesma licença."),
    "by-nc-nd":("Atribuição-NãoComercial-SemDerivações","Permite compartilhar a obra inalterada para fins não comerciais, com crédito à autoria."),
  )
  let license=field("cc_license",default:"none")
  let licensing()={
    if license!="none" and license in licenses.keys(){
      let item=licenses.at(license)
      set par(first-line-indent:0pt,justify:true,leading:1.8pt,spacing:1.8pt)
      let url="https://creativecommons.org/licenses/"+license+"/4.0/legalcode"
      align(left,block(width:60pt,img-slot("license-icon",60pt,26pt,"Creative Commons "+upper(license)+" 4.0")))
      [Esta obra está licenciada com uma licença #emph([Creative Commons]) #item.at(0) 4.0 Internacional. #item.at(1) Link dessa licença: #link(url,url)]
    }
  }
  set document(title:meta.title,author:people)
  set text(font:latin-sans,size:12pt,lang:"pt",region:"BR",top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1.5cm,all:true),justify:true)
  set page(paper:"a4",margin:(left:3cm,right:2cm,top:3cm,bottom:2cm),numbering:none,header:none,footer:none)
  show link:set text(fill:black)
  {
    set text(weight:"bold")
    centre(img-slot("cover-logo",58pt,68pt,"Universidade Federal do Rio Grande do Norte"))
    centre([UNIVERSIDADE FEDERAL DO RIO GRANDE DO NORTE])
    if field("unit")!=""{centre(upper(field("unit")))}
    if field("programme")!=""{centre(upper("Programa de Pós-Graduação em "+field("programme")))}
    v(1.3fr)
    for p in people{centre(upper(p))}
    v(1fr)
    centre(full-title())
    v(1.5fr)
    centre(upper(city))
    centre(field("year"))
  }
  page-next()
  counter(page).update(1)
  {
    for p in people{centre(upper(p))}
    v(.8fr)
    centre(full-title())
    v(.8fr)
    nature()
    v(1.5fr)
    centre(upper(city))
    centre(field("year"))
    if license=="none" and present("license-icon") {block(width:100%,above:6pt,below:6pt,[O símbolo da licença é incluído quando uma licença Creative Commons é selecionada. Escolha a licença correspondente.])}
    if license!="none"{v(14pt);licensing()}
  }
  page-next()
  if named and present("catalogue-card"){
    v(1fr)
    centre(content("catalogue-card"))
    page-next()
    counter(page).update(2)
  }
  if named and people.len()>0{
    for p in people{centre(upper(p))}
    v(1fr)
    centre(full-title())
    v(.65fr)
    nature(advisors:false)
    v(.35fr)
    if field("defense_date")!=""{
      block(width:100%,{set par(first-line-indent:0pt,justify:false);[Aprovada em: #field("defense_date")]})
    }
    v(.2fr)
    centre([BANCA EXAMINADORA])
    if field("committee")!=""{
      for (i,m) in field("committee").split(";").enumerate(){
        let parts=m.split("|")
        block(width:100%,above:18pt,below:6pt,{
          centre(parts.at(0,default:""))
          centre(if parts.at(2,default:"")!=""{parts.at(2)}else if i==0{[Orientador(a)]}else{[Membro da banca]})
          if parts.at(1,default:"")!=""{centre(upper(parts.at(1)))}
        })
      }
    }
    page-next()
  }
  if named and present("dedication"){
    v(1fr)
    pad(left:8cm,block(width:100%,{set par(first-line-indent:0pt,justify:true);content("dedication")}))
    page-next()
  }
  if named and present("acknowledgements"){
    front-head([AGRADECIMENTOS])
    content("acknowledgements")
    page-next()
  }
  if present("epigraph"){
    v(1fr)
    pad(left:4cm,block(width:100%,{
      set text(size:11pt)
      set par(first-line-indent:0pt,justify:true,leading:1.65pt,spacing:1.65pt)
      content("epigraph")
    }))
    page-next()
  }
  let summary(k,title,language,key,words)={
    front-head(title)
    set text(lang:language)
    set par(first-line-indent:0pt,justify:true)
    content(k)
    if words!=""{v(12pt);[#key: #words.]}
    page-next()
  }
  if present("abstract"){summary("abstract",[RESUMO],"pt",[Palavras-chave],meta.keywords_list.join("; "))}
  if present("abstract-en"){summary("abstract-en",[ABSTRACT],"en",[Keywords],meta.keywords_en_list.join("; "))}
  if present("abstract-other"){
    let lc=field("other_language",default:"es")
    let lang-label=(es:([RESUMEN],[Palabras clave]),fr:([RÉSUMÉ],[Mots-clés]),de:([ZUSAMMENFASSUNG],[Schlüsselwörter]))
    let lab=lang-label.at(lc)
    summary("abstract-other",lab.at(0),lc,lab.at(1),field("other_keywords"))
  }
  context {
    let fig=figure.where(kind:image,outlined:true)
    let graph=figure.where(kind:"graph",outlined:true)
    let qua=figure.where(kind:"quadro",outlined:true)
    let tab=figure.where(kind:table,outlined:true)
    set par(first-line-indent:0pt,justify:false)
    show outline.entry:e=>link(e.element.location(),e.indented([#e.prefix() –],[#e.body() #box(width:1fr,e.fill) #e.page()]))
    if field("lists",default:"combined")=="combined"{
      if query(figure.where(outlined:true)).filter(f=>f.kind in (image,"graph","quadro")).len()>0{
        front-head([LISTA DE ILUSTRAÇÕES])
        outline(title:none,target:selector.or(fig,graph,qua))
        page-next()
      }
    }else{
      for (target,label) in ((fig,[LISTA DE FIGURAS]),(graph,[LISTA DE GRÁFICOS]),(qua,[LISTA DE QUADROS])){
        if query(target).len()>0{front-head(label);outline(title:none,target:target);page-next()}
      }
    }
    if query(tab).len()>0{
      front-head([LISTA DE TABELAS])
      outline(title:none,target:tab)
      page-next()
    }
  }
  if present("abbreviations"){
    front-head([LISTA DE ABREVIATURAS E SIGLAS])
    set par(first-line-indent:0pt,justify:false)
    set table(align:left+top)
    content("abbreviations")
    page-next()
  }
  if present("symbols"){
    front-head([LISTA DE SÍMBOLOS])
    set par(first-line-indent:0pt,justify:false)
    set table(align:left+top)
    content("symbols")
    page-next()
  }
  let hierarchy(h,c)=if h.depth==1{strong(upper(c))}else if h.depth==2{strong(c)}else if h.depth==4{emph(c)}else{c}
  context if query(heading.where(outlined:true)).len()>0{
    front-head([SUMÁRIO])
    set par(first-line-indent:0pt,justify:false)
    show outline.entry:e=>{
      let h=e.element
      let appendix=h.depth==1 and h.supplement in ([APÊNDICE],[ANEXO])
      let prefix=if appendix{[]}else{hierarchy(h,e.prefix())}
      let title=if appendix{[#h.supplement #e.prefix() – #e.body()]}else{e.body()}
      link(h.location(),grid(columns:(47pt,1fr),column-gutter:5pt,align:left+top,prefix,[#hierarchy(h,title) #box(width:1fr,e.fill) #e.page()]))
    }
    outline(title:none,depth:5)
    page-next()
  }
  set page(numbering:"1",header:context align(right,text(size:11pt,counter(page).display("1"))),header-ascent:35pt)
  counter(heading).update(0)
  set heading(numbering:"1.1",supplement:[Seção])
  show heading:set text(size:12pt,weight:"regular")
  let number(h)=context if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()))}
  show heading.where(level:1):h=>{
    page-next()
    block(width:100%,above:0pt,below:blank,sticky:true,{
      set par(first-line-indent:0pt,justify:false)
      if h.numbering==none{centre(strong(upper(h.body)))}else{[#strong(number(h)) #strong(upper(h.body))]}
    })
  }
  let second(h)=block(width:100%,above:blank,below:blank,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    [#hierarchy(h,number(h)) #hierarchy(h,h.body)]
  })
  show heading.where(level:2):second
  show heading.where(level:3):second
  show heading.where(level:4):second
  show heading.where(level:5):second
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:1.65pt,spacing:1.65pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.65pt,justify:true)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:[ – ],position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:1.8pt)
  show figure.caption:set block(sticky:true)
  show figure.caption:set align(center)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabela])
  show figure.where(kind:"graph"):set figure(supplement:[Gráfico])
  show figure.where(kind:"quadro"):set figure(supplement:[Quadro])
  show figure.where(kind:"quadro"):set table(stroke:.45pt)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[Equação])
  if present("introduction"){let slot-nodes=if content("introduction").has("children"){content("introduction").children}else{(content("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level:1)[Introdução]};content("introduction")}
  if present("body"){content("body")}
  if present("conclusions"){{
    let section-content = content("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1)[Considerações finais] }; section-content
  }}
  if present("bibliography") or present("bib_manual"){
    heading(level:1,numbering:none)[REFERÊNCIAS]
    if present("bibliography"){
      set par(justify: false)
      render-bib(content("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:0pt)
    }
    else{set par(first-line-indent:0pt,justify:false,leading:1.8pt,spacing:13.8pt);content("bib_manual")}
  }
  let back(k,term)={
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:term)
    show heading.where(level:1):h=>{
      page-next()
      block(width:100%,above:0pt,below:blank,sticky:true,centre(strong([#term #number(h) – #upper(h.body)])))
    }
    let s=content(k)
    if s.fields().at("children",default:(s,)).filter(h=>h.func()==heading and h.depth==1).len()==0{heading(level:1)[Material complementar]}
    s
  }
  if present("appendix"){back("appendix",[APÊNDICE])}
  if present("annex"){back("annex",[ANEXO])}
}
