#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)={
    let main=slots.at(k,default:none)
    let pt=slots.at("abstract-pt",default:none)
    if k=="abstract" and meta.lang_code!="en" and pt not in (none,[],[ ]){if main in (none,[],[ ]){pt}else{[#main#parbreak()#pt]}}else{main}
  }
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"

  let tr(a,b)=if en {b}else{a}
  let mode=g("degree",default:"master")
  let master=mode=="master"
  let draft=mode=="doctor-draft"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a!="" and a!=none)
  let author=if named and names.len()>0 {names.first()}else{""}
  let advisor=if named {g("advisor")}else{""}
  let coadvisor=if named {g("cosupervisor")}else{""}
  let programme=g("programme")
  let date=g("date")
  let centre(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let size=if master {10pt}else{12pt}
  let lead=size/2
  let family=if master {latin-sans}else{latin-serif}
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set page(paper:"a4",margin:2.5cm,header:none,footer:none,numbering:none)
  set text(font:family,size:size,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let logos()={
    grid(columns:(1fr,2fr,1fr),align:(left,center,right),[
      #if has("cover-logo") {
        show image:set image(width:35mm,alt:"Instituto Superior Técnico, Universidade de Lisboa")
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("cover-logo")
      }
    ],[
      #text(font:latin-sans,size:11pt,weight:"bold",[UNIVERSIDADE DE LISBOA#linebreak()INSTITUTO SUPERIOR TÉCNICO])
    ],[
      #if has("partner-logo") {
        show image:set image(width:30mm,alt:g("partner_institution",default:"Partner institution"))
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("partner-logo")
      }
    ])
    if g("partner_institution")!="" and not master {
      v(10pt)
      centre(text(size:10pt,g("partner_institution")))
    }
  }
  let info(pairs)={
    let cells=()
    for pair in pairs {
      if pair.last() not in ("",none,[]) {cells.push(text(weight:"bold",pair.first()));cells.push(pair.last())}
    }
    if cells.len()>0 {
      block(width:100%,align(center,grid(columns:(auto,1fr),column-gutter:6pt,row-gutter:5pt,align:(right+top,left+top),..cells)))
    }
  }
  let committee()={
    let people=if named {g("committee").split(regex("\\s*;\\s*")).filter(x=>x!="").map(x=>x.split(regex("\\s*\\|\\s*")).filter(y=>y!="").join(" – "))}else{()}
    let chair=if named {g("chairperson")}else{""}
    let supervisor=if named {g("committee_supervisor")}else{""}
    if chair!="" or people.len()>0 or (master and supervisor!="") {
      centre(text(weight:"bold",tr([Júri],[Examination Committee])))
      info(((tr("Presidente:","Chairperson:"),chair),(tr("Orientador:","Supervisor:"),if master {supervisor}else{""}),(tr("Vogais:","Members of the Committee:"),people.join(linebreak()))))
    }
  }
  let cover(inner:false)={
    set text(font:if master {latin-sans}else{latin-serif},size:12pt,weight:"regular")
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
    logos()
    if not inner and has("cover-image") {
      v(10pt)
      centre({
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>it.body
        s("cover-image")
      })
    } else if not inner {
      v(1fr)
    }
    v(if inner {1fr}else{20pt})
    centre(text(weight:"bold",size:16pt,meta.title))
    if g("subtitle")!="" {v(8pt);centre(text(size:12pt,g("subtitle")))}
    if author!="" {v(24pt);centre(text(weight:"bold",size:12pt,author))}
    if master {
      v(32pt)
      centre(tr([Dissertação para obtenção do Grau de Mestre em],[Thesis to obtain the Master of Science Degree in]))
      if programme!="" {v(15pt);centre(text(weight:"bold",size:16pt,programme))}
      v(24pt)
      info(((tr("Orientador(es):","Supervisor(s):"),advisor),(tr("Coorientador:","Co-supervisor:"),coadvisor)))
      v(1fr)
      committee()
    } else {
      v(24pt)
      info(((tr("Orientador:","Supervisor:"),advisor),(tr("Coorientador(es):","Co-supervisor(s):"),coadvisor)))
      v(20pt)
      centre(if draft {tr([Tese especialmente elaborada para obtenção do Grau de Doutor em],[Thesis specifically prepared to obtain the PhD Degree in])}else{tr([Tese aprovada em provas públicas para obtenção do Grau de Doutor em],[Thesis approved in public session to obtain the PhD Degree in])})
      if programme!="" {v(10pt);centre(text(weight:"bold",programme))}
      if draft {v(24pt);centre(text(weight:"bold",tr([Tese Provisória],[Draft])))} else {
        if named and g("classification")!="" {v(14pt);centre([#tr("Qualificação atribuída pelo Júri:","Jury final classification:") #g("classification")])}
        if inner {
          v(20pt)
          committee()
          if named and g("funding")!="" {v(14pt);centre(text(weight:"bold",tr([INSTITUIÇÕES FINANCIADORAS],[FUNDING INSTITUTIONS])));centre(g("funding"))}
        }
      }
    }
    v(1fr)
    if date!="" {centre(text(weight:"bold",size:12pt,date))}
    v(12pt)
  }
  cover()
  next()
  if not master {
    counter(page).update(1)
    cover(inner:mode=="doctor-final")
    next()
  } else {counter(page).update(2)}
  set page(numbering:"I",footer:context align(right,text(size:9pt,counter(page).display("I"))))
  let h(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  let hnum(..n)={
    let ns=n.pos()
    if ns.len()==1 {[#ns.first().]}else{numbering("1.1",..ns)}
  }
  set heading(numbering:hnum,supplement:tr([Secção],[Section]))
  show heading:set text(font:family,size:if master {11pt}else{12pt},weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:if master {12pt}else{15pt})
  show heading.where(level:1):it=>upper(it)
  if master {
    h(tr([DECLARAÇÃO],[DECLARATION]))
    let answer(key)={
      let value=g(key,default:"unset")
      if value=="yes" {tr("Sim","Yes")}else if value=="no" {tr("Não","No")}else{tr("Sim / Não","Yes / No")}
    }
    if en {
      [I, the undersigned, hereby declare that:]
      parbreak()
      [1 — This document is an original work of my own authorship, except as specified in point 3. (#answer("originality"))]
      parbreak()
      [2 — This document complies with all the requirements outlined in the Code of Conduct and Good Practices of the Universidade de Lisboa. (#answer("conduct"))]
      parbreak()
      [3 — Artificial intelligence-based tools were utilised in the development of this work. (#answer("ai_used"))]
      if g("ai_used")=="yes" {
        parbreak()
        [My use of the tools adheres to the guidelines contained in the Guide for the Responsible Use of Artificial Intelligence from the Instituto Superior Técnico.]
        parbreak()
        g("ai_details")
        parbreak()
        [All decisions and revisions to this work are my own. I take full responsibility for the content of the thesis.]
      }
    } else {
      [Eu, abaixo assinado, declaro que:]
      parbreak()
      [1 — Este documento é um trabalho original da minha autoria, exceto o que vier a ser especificado no ponto 3. (#answer("originality"))]
      parbreak()
      [2 — Este documento cumpre todos os requisitos constantes no Código de Conduta e Boas Práticas da Universidade de Lisboa. (#answer("conduct"))]
      parbreak()
      [3 — No desenvolvimento do trabalho, foram utilizadas ferramentas baseadas em Inteligência Artificial. (#answer("ai_used"))]
      if g("ai_used")=="yes" {
        parbreak()
        [A utilização que fiz respeita as orientações constantes no Guia para a utilização responsável de Inteligência Artificial do Instituto Superior Técnico.]
        parbreak()
        g("ai_details")
        parbreak()
        [Todas as decisões e revisão deste trabalho são da minha autoria. Tomo responsabilidade total pelo conteúdo da tese.]
      }
    }
    if named {
      v(1fr)
      align(right,block(width:70mm,align(center,[
        #tr("Assinatura","Signature")
        #v(14pt)
        #line(length:100%,stroke:0.5pt)
      ])))
    }
    next()
  }
  let thanks()=if named and has("acknowledgements") {
    h(tr([AGRADECIMENTOS],[ACKNOWLEDGEMENTS]))
    s("acknowledgements")
    next()
  }
  if master {thanks()}
  let summary(k,english,kws)=if has(k) {
    if not master {
      text(weight:"bold",if (en==english) or g("translated_title")=="" {meta.title}else{g("translated_title")})
      if not english {
        if author!="" {parbreak();[Nome: #author]}
        if programme!="" {parbreak();[Doutoramento em: #programme]}
        if advisor!="" {parbreak();[Orientador(es): #advisor]}
        if coadvisor!="" {parbreak();[Co-orientador(es): #coadvisor]}
      }
      v(18pt)
    }
    h(if english {[ABSTRACT]}else{[RESUMO]})
    text(lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"PT"},s(k))
    if kws!="" {v(12pt);[#strong(if english {[Keywords:]}else{[Palavras-chave:]}) #kws]}
    next()
  }
  if en {
    summary("abstract-pt",false,g("keywords_pt"))
    summary("abstract",true,meta.at("keywords",default:""))
  } else {
    summary("abstract",false,meta.at("keywords",default:""))
    summary("abstract-en",true,g("keywords_en"))
  }
  if not master {thanks()}
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([ÍNDICE],[TABLE OF CONTENTS]))
    {
      show outline.entry.where(level:1):it=>upper(it)
      set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    }
    next()
  }
  context if query(figure.where(kind:image)).len()>0 {
    h(tr([LISTA DE FIGURAS],[LIST OF FIGURES]))
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  context if query(figure.where(kind:table)).len()>0 {
    h(tr([LISTA DE TABELAS],[LIST OF TABLES]))
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    h(tr([LISTA DE QUADROS],[LIST OF CHARTS]))
    outline(title:none,target:figure.where(kind:"quadro"))
    next()
  }
  if has("abbreviations") {h(tr([LISTA DE ABREVIATURAS],[LIST OF ACRONYMS]));s("abbreviations");next()}
  if has("symbols") {h(tr([LISTA DE SÍMBOLOS],[LIST OF SYMBOLS]));s("symbols");next()}
  counter(page).update(1)
  set page(numbering:"1",footer:context align(right,text(size:9pt,counter(page).display("1"))))
  counter(heading).update(0)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:if master {bottom}else{top})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(spacing:lead)
  show figure.caption:caption=>block(width:100%,sticky:caption.position==top,align(center,caption))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:lead)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:lead)
  let prose(c) = {
    set par(spacing: lead + 12pt)
    c
  }
  prose(s("body"))
  if has("bibliography") or has("bib_manual") {
    next()
    heading(level:1,tr([Referências],[References]))
    render-bib(s("bibliography"),size:size,leading:lead,hanging-indent:12pt)
  }
  let endmatter(k,label)=if has(k) {
    next()
    counter(heading).update(0)
    {
      set heading(numbering:(..n)=>{
        let ns=n.pos()
        if ns.len()==1 {[#label #numbering("I",ns.first())]}
        else {numbering("I.1",..ns)}
      },supplement:label)
      prose(s(k))
    }
  }
  endmatter("appendix",tr([APÊNDICE],[APPENDIX]))
  endmatter("annex",tr([ANEXO],[ANNEX]))
}
