#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)={
    let primary=slots.at(k,default:none)
    if k!="abstract" or meta.lang_code not in ("pt","en"){return primary}
    let explicit=slots.at("abstract-"+meta.lang_code,default:none)
    if primary in (none,[],[ ],""){explicit}
    else if explicit not in (none,[],[ ],"") and explicit!=primary{primary;parbreak();explicit}
    else{primary}
  }
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"
  let tr(a,b)=if en {b}else{a}
  let doctor=g("degree",default:"master")=="doctor"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0 {names.first()}else{""}
  let program=g("programme")
  let department=g("department")
  let year=g("year")
  let pt-title=if en and g("translated_title")!="" {g("translated_title")}else{meta.title}
  let en-title=if en and g("translated_title")!="" {meta.title}else if not en and g("title_en")!="" {g("title_en")}else{""}
  let colors=("264":rgb("#c1afe5"),"3105":rgb("#71d6e0"),"1505":rgb("#ff6e00"),"1787":rgb("#f53f5b"),"484":rgb("#983222"),"301":rgb("#005293"),"115":rgb("#ffda25"))
  let pantone=g("pantone",default:"484")
  let family=if g("font",default:"sans")=="serif" {latin-serif}else{latin-sans}
  let sz=int(g("font_size",default:"11"))*1pt
  let lead=if g("spacing",default:"1.5")=="1" {sz*.15}else{sz*.725}
  let note=sz - 1pt
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:latin-sans,size:10pt,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,justify:false,first-line-indent:0pt)
  set page(paper:"a4",margin:(left:15mm,right:13mm,top:0pt,bottom:15mm),numbering:none,header:none,footer:none)
  let pair(a,b)=grid(columns:(49mm,1fr),column-gutter:8mm,align:(left+top,left+top),a,b)
  let stripe()=if pantone=="301-1787" {
    grid(columns:(1fr,1fr),gutter:0pt,rect(width:100%,height:14pt,fill:colors.at("301"),stroke:none),rect(width:100%,height:14pt,fill:colors.at("1787"),stroke:none))
  }else{
    rect(width:100%,height:14pt,fill:colors.at(pantone,default:colors.at("484")),stroke:none)
  }
  let university(inner:false)={
    if not inner {pair([],stripe());v(12pt)}else{v(36pt)}
    pair(align(right,if has("logo") {
      show image:set image(width:15mm,alt:"Universidade de Aveiro")
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      show figure.where(kind:image):it=>it.body
      s("logo")
    }else{[]}),{
      strong[Universidade de Aveiro]
      linebreak()
      year
      if g("partner_institution")!="" {
        parbreak()
        g("partner_institution")
        if has("partner-logo") {
          show image:set image(width:18mm,alt:"Partner institution")
          show figure.where(kind:image):set figure(numbering:none,outlined:false)
          show figure.where(kind:image):it=>it.body
          s("partner-logo")
        }
      }
    })
  }
  let cover-title()=pair(text(size:14pt,weight:"bold",upper(author)),{
    text(size:14pt,weight:"bold",upper(pt-title))
    if en-title!="" {
      parbreak()
      text(lang:"en",size:11pt,weight:"bold",en-title)
    }
  })
  university()
  v(109pt)
  cover-title()
  next()
  university(inner:true)
  v(111pt)
  cover-title()
  v(45pt)
  pair([],{
    set text(lang:"pt",region:"PT")
    if program!="" {
      if doctor {
        [Tese apresentada à Universidade de Aveiro para cumprimento dos requisitos necessários à obtenção do grau de Doutor em #program]
      }else{
        [Dissertação apresentada à Universidade de Aveiro para cumprimento dos requisitos necessários à obtenção do grau de Mestre em #program]
      }
      if named and g("advisor")!="" {[, realizada sob a orientação científica de #g("advisor")]}
      if named and g("cosupervisor")!="" {[, e de #g("cosupervisor")]}
      if department!="" {[, do Departamento de #department da Universidade de Aveiro]}
      [.]
    }
  })
  if named and g("funding")!="" {
    v(1fr)
    pair([],text(lang:"pt",g("funding")))
    v(44mm)
  }
  next()
  let front(a,b)={
    v(248pt)
    pair(text(size:11pt,weight:"bold",a),b)
    next()
  }
  if doctor and named and has("dedication") {front([],s("dedication"))}
  if not doctor and named and has("dedication") {
    block(width:100%,above:6pt,below:6pt,tr([A dedicatória é prevista no modelo de doutoramento. No mestrado, utilize a secção de agradecimentos, se adequado.],[The dedication is included in the doctoral format. In a master’s dissertation, use acknowledgements where appropriate.]))
  }
  let split(k)=g(k).split(regex("\\s*;\\s*")).filter(x=>x!="")
  let person(x)={
    let fields=x.split(regex("\\s*\\|\\s*"))
    fields.first()
    if fields.len()>1 {
      linebreak()
      text(size:8pt,fields.slice(1).join(" – "))
    }
  }
  if named and (g("chairperson")!="" or g("committee")!="") {
    v(248pt)
    pair(strong[o júri],[])
    v(12pt)
    if g("chairperson")!="" {pair([presidente],person(g("chairperson")));v(24pt)}
    if g("committee")!="" {
      pair([vogais],split("committee").map(person).join(v(24pt)))
    }
    next()
  }
  if named and has("acknowledgements") {front(tr([agradecimentos],[acknowledgement]),s("acknowledgements"))}
  let summary(k,english,kws)=if has(k) {
    v(248pt)
    set text(lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"PT"})
    pair(text(size:11pt,weight:"bold",if english {[keywords]}else{[palavras-chave]}),kws)
    v(46pt)
    pair(text(size:11pt,weight:"bold",if english {[abstract]}else{[resumo]}),s(k))
    next()
  }
  if en {
    summary("abstract-pt",false,g("keywords_pt"))
    summary(if has("abstract") {"abstract"} else {"abstract-en"},true,meta.keywords)
  }else{
    summary(if has("abstract") {"abstract"} else {"abstract-pt"},false,meta.keywords)
    summary("abstract-en",true,g("keywords_en"))
  }
  if has("other-abstract") {front([],s("other-abstract"))}
  if g("ai_used",default:"unset")!="unset" or has("ai-disclosure") {front(tr([reconhecimento do uso de ferramentas IA],[acknowledgement of use of AI tools]),{
    strong(tr([Reconhecimento do uso de tecnologias e ferramentas de Inteligência Artificial (IA) generativa, softwares e outras ferramentas de apoio.],[Recognition of the use of generative Artificial Intelligence technologies and tools, software and other support tools.]))
    v(12pt)
    let ai=g("ai_used",default:"unset")
    if not named and ai=="yes" {
      tr([Declaração anonimizada.],[Disclosure withheld for anonymous review.])
    }else if ai=="no" {
      tr([Não foram utilizados no presente trabalho quaisquer conteúdos gerados por tecnologias de IA.],[No content generated by AI technologies has been used in this work.])
    }else if ai=="yes" {
      if has("ai-disclosure") {s("ai-disclosure")}else if g("ai_details")!="" {g("ai_details")}
    }else if named and has("ai-disclosure"){s("ai-disclosure")}
    if named and has("ai-disclosure") and ai=="no"{
      parbreak()
      tr([A descrição preenchida só é exportada quando se seleciona a opção de utilização de IA.],[The entered AI description is exported when the AI-use option is selected.])
    }
  })}
  set page(margin:(top:3cm,bottom:3cm,inside:3cm,outside:2.5cm))
  set text(font:family,size:sz,lang:tr("pt","en"),region:tr("PT","GB"))
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  show heading:set text(font:family,size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:2):set text(size:13pt)
  let list-page(title,body)={
    heading(level:1,numbering:none,outlined:false,title)
    body
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    list-page(tr([Índice],[Index]),outline(title:none,depth:3,indent:1em))
  }
  context if query(figure.where(kind:image)).len()>0 {
    list-page(tr([Lista de figuras],[List of Figures]),outline(title:none,target:figure.where(kind:image)))
  }
  context if query(figure.where(kind:table)).len()>0 {
    list-page(tr([Lista de tabelas],[List of Tables]),outline(title:none,target:figure.where(kind:table)))
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    list-page(tr([Lista de quadros],[List of Charts]),outline(title:none,target:figure.where(kind:"quadro")))
  }
  if has("symbols") {list-page(tr([Lista de símbolos],[List of Symbols]),s("symbols"))}
  if has("abbreviations") {list-page(tr([Lista de siglas e abreviaturas],[List of Abbreviations]),s("abbreviations"))}
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:context align(center,text(size:10pt,counter(page).display("1"))))
  set heading(numbering:"1.1",supplement:tr([Secção],[Section]))
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:"quadro")).update(0)
    counter(math.equation).update(0)
  }
  show heading.where(level:1):it=>{
    if it.numbering!=none {next();reset()}
    it
  }
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:note)
  show figure.caption:set par(first-line-indent:0pt,leading:0pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:calc.max(5pt,lead),below:calc.max(5pt,lead))
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:sz)
  show table:set par(first-line-indent:0pt,leading:lead,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:note)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt)
  let prose(c) = {
    set par(first-line-indent: (amount: 1em, all: true))
    c
  }
  prose(s("body"))
  if has("bibliography") or has("bib_manual") {
    next()
    heading(level:1,numbering:none,tr([Referências bibliográficas],[Bibliographical references]))
    set par(first-line-indent:0pt,leading:0pt,spacing:sz,justify:false)
    render-bib(s("bibliography"),size:sz,leading:0pt,hanging-indent:12pt)
  }
  let appendix(k,tag)=if has(k) {
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 { [#tag #numbering("A",ns.first())] }else{numbering("A.1",..ns)}
    },supplement:tag)
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:"quadro"):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    prose(s(k))
  }
  appendix("appendix",tr([Apêndice],[Appendix]))
  appendix("annex",tr([Anexo],[Annex]))
}
