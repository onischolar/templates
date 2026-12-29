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
  let doctor=g("degree",default:"master")=="doctor"
  let kind=g("master_kind",default:"dissertation")
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0 {names.first()}else{""}
  let school=g("school")
  let programme=g("programme")
  let advisor=if named {g("advisor")}else{""}
  let coadvisor=if named {g("cosupervisor")}else{""}
  let date=g("date")
  let gray=rgb("#888b8d")
  let cover-gray=rgb("#97999b")
  let cent(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let degree-name=if doctor {tr("Tese de Doutoramento","Doctoral Thesis")}else if kind=="project" {tr("Trabalho de Projeto","Master’s Project")}else if kind=="report" {tr("Relatório de Estágio","Master’s Internship Report")}else{tr("Dissertação de Mestrado","Master’s Dissertation")}
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:("NewsGotT",) + latin-sans,size:12pt,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:6pt,spacing:6pt,justify:true,first-line-indent:0pt)
  let cover(inner:false)={
    set text(font:("NewsGotT",) + latin-sans,fill:if inner or not doctor {gray}else{white},size:17pt)
    set par(leading:3.4pt,spacing:3.4pt,justify:false)
    if has(if inner {"title-logo"}else{"cover-logo"}) {
      show image:set image(width:52mm,alt:"Universidade do Minho and "+school)
      s(if inner {"title-logo"}else{"cover-logo"})
    }else{
      v(23mm)
      text(size:12pt,weight:"bold","Universidade do Minho")
      parbreak()
      if school!="" {text(size:11pt,school)}
    }
    if has("partner-logo") and g("partner")!="" {
      v(8pt)
      show image:set image(width:26mm,alt:g("partner"))
      s("partner-logo")
    }
    v(48mm)
    if author!="" {author;v(10pt)}
    text(weight:"bold",meta.title)
    if g("subtitle")!="" {parbreak();text(size:15pt,g("subtitle"))}
    if inner {
      v(1fr)
      set text(size:14pt)
      set par(leading:2.8pt,spacing:2.8pt)
      degree-name
      if programme!="" {linebreak();programme}
      if g("speciality")!="" {linebreak();g("speciality")}
      if advisor!="" {
        v(12pt)
        tr("Trabalho realizado sob a orientação de","Work carried out under the supervision of")
        linebreak()
        strong(advisor)
      }
      if coadvisor!="" {
        linebreak()
        tr("e coorientação de","and co-supervision of")
        linebreak()
        strong(coadvisor)
      }
      v(1fr)
    }else{v(1fr)}
    if date!="" {text(size:10pt,date)}
  }
  set page(paper:"a4",margin:(top:0mm,bottom:10mm,left:79mm,right:20mm),fill:if doctor {cover-gray}else{white},header:none,footer:none,numbering:none)
  cover()
  next()
  set page(fill:white)
  cover(inner:true)
  next()
  set page(margin:25mm,numbering:"i",footer:context cent(text(size:10pt,counter(page).display("i"))))
  counter(page).update(2)
  show heading:set text(font:("NewsGotT",) + latin-sans,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  let front-h(t,listed:false)=heading(level:1,numbering:none,outlined:listed,cent(text(size:12pt,weight:"bold",t)))
  let license=g("license",default:"unset")
  front-h(tr([DIREITOS DE AUTOR E CONDIÇÕES DE UTILIZAÇÃO DO TRABALHO POR TERCEIROS],[COPYRIGHT AND CONDITIONS OF USE OF THE WORK BY THIRD PARTIES]))
  {
    set text(size:11pt)
    set par(leading:5.5pt,spacing:5.5pt,justify:true)
    if en {
      [This academic work may be used by third parties provided that internationally accepted rules and good practices concerning copyright and related rights are observed.]
      parbreak()
      [It may be used under the terms of the licence indicated below.]
      parbreak()
      [Permission for uses not covered by the indicated licence must be requested from the author through the University of Minho’s RepositóriUM.]
    }else{
      [Este é um trabalho académico que pode ser utilizado por terceiros desde que respeitadas as regras e boas práticas internacionalmente aceites, no que concerne aos direitos de autor e direitos conexos.]
      parbreak()
      [Assim, o presente trabalho pode ser utilizado nos termos previstos na licença abaixo indicada.]
      parbreak()
      [Caso o utilizador necessite de permissão para poder fazer um uso do trabalho em condições não previstas no licenciamento indicado, deverá contactar o autor, através do RepositóriUM da Universidade do Minho.]
    }
    v(16pt)
    strong(tr("Licença concedida aos utilizadores deste trabalho","Licence granted to users of this work"))
    parbreak()
    if named and license!="other" and has("license-custom") {block(width:100%,above:6pt,below:6pt,[O texto de licença personalizado é incluído ao selecionar Outra licença.])}
    if license=="other" {
      if has("license-custom") {s("license-custom")}else if g("license_text")!="" {g("license_text")}
    }else if license!="unset" {
      let labels=(
        "by":("Atribuição","Attribution"),
        "by-sa":("Atribuição-CompartilhaIgual","Attribution-ShareAlike"),
        "by-nd":("Atribuição-SemDerivações","Attribution-NoDerivatives"),
        "by-nc":("Atribuição-NãoComercial","Attribution-NonCommercial"),
        "by-nc-sa":("Atribuição-NãoComercial-CompartilhaIgual","Attribution-NonCommercial-ShareAlike"),
        "by-nc-nd":("Atribuição-NãoComercial-SemDerivações","Attribution-NonCommercial-NoDerivatives"),
      )
      let a=labels.at(license,default:("",""))
      strong(tr(a.first(),a.last()))
      linebreak()
      strong("CC "+upper(license))
      linebreak()
      let uri="https://creativecommons.org/licenses/"+license+"/4.0/"
      link(uri,uri)
    }else{
      text(style:"italic",tr("Licença por selecionar","Licence not yet selected"))
    }
  }
  next()
  if named and has("dedication") {
    front-h(tr([Dedicatória],[Dedication]))
    s("dedication")
    next()
  }
  if named and (has("acknowledgements") or has("funding") or g("funding")!="") {
    front-h(tr([Agradecimentos],[Acknowledgements]))
    if has("acknowledgements") {s("acknowledgements")}
    if has("funding") {v(12pt);s("funding")}
    if g("funding")!="" {v(12pt);g("funding")}
    next()
  }
  if en {
    front-h([STATEMENT OF INTEGRITY])
    [I hereby declare having conducted this academic work with integrity. I confirm that I have not used plagiarism or any form of undue use of information or falsification of results along the process leading to its elaboration.]
    parbreak()
    [I further declare that I have fully acknowledged the Code of Ethics and Conduct of the University of Minho.]
    v(12pt)
    front-h([DECLARATION ON THE USE OF ARTIFICIAL INTELLIGENCE (AI) TOOLS])
    [I hereby declare having acted this academic work with integrity and confirm that I have not resorted to any form of undue use of AI tools, nor to the falsification or omission of information, sources, data, results or processes in any of the stages leading to its elaboration.]
    parbreak()
    [I further declare that any use of AI tools was done in a transparent and responsible manner, being duly noted in the work, and that I critically verified the accuracy of the content produced with their support, assuming full responsibility for what I submit.]
    parbreak()
    [I further declare that I have fully acknowledged the Code of Ethics and Conduct of the University of Minho, as well as the applicable standards of academic integrity and data protection.]
  }else{
    front-h([DECLARAÇÃO DE INTEGRIDADE])
    [Declaro ter atuado com integridade na elaboração do presente trabalho académico e confirmo que não recorri à prática de plágio nem a qualquer forma de utilização indevida ou falsificação de informações ou resultados em nenhuma das etapas conducente à sua elaboração.]
    parbreak()
    [Mais declaro que conheço e que respeitei o Código de Ética e Conduta da Universidade do Minho.]
    v(12pt)
    front-h([DECLARAÇÃO DE USO DE FERRAMENTAS DE INTELIGÊNCIA ARTIFICIAL (IA)])
    [Declaro ter atuado com integridade na elaboração do presente trabalho académico e confirmo que não recorri a qualquer forma de utilização indevida de ferramentas de Inteligência Artificial (IA), nem à falsificação ou omissão de informações, fontes, dados, resultados ou processos em nenhuma das etapas conducentes à sua elaboração.]
    parbreak()
    [Declaro ainda que qualquer utilização de ferramentas de IA foi feita de forma transparente e responsável, encontrando-se devidamente assinalada/descrita no trabalho, e que procedi à verificação crítica da exatidão do conteúdo produzido com o seu apoio, assumindo integralmente a responsabilidade pelo que submeto.]
    parbreak()
    [Mais declaro que conheço e que respeitei o Código de Ética e Conduta da Universidade do Minho, bem como as normas aplicáveis de integridade académica e de proteção de dados.]
  }
  if named and has("ai-disclosure") {
    v(12pt)
    s("ai-disclosure")
  }
  next()
  // RT-80/2026, n.º 11: Portuguese keywords in alphabetical order.
  let keyword-key(word)= {
    let key=lower(word)
    for (accent,base) in (("á","a"),("à","a"),("â","a"),("ã","a"),("ä","a"),("ç","c"),("é","e"),("ê","e"),("è","e"),("ë","e"),("í","i"),("ì","i"),("î","i"),("ï","i"),("ó","o"),("ò","o"),("ô","o"),("õ","o"),("ö","o"),("ú","u"),("ù","u"),("û","u"),("ü","u")) {
      key=key.replace(accent,base)
    }
    key
  }
  let alphabetic(words,separator)=words.sorted(key:keyword-key).join(separator)
  let portuguese-translation=g("keywords_pt")
  let pt-separator=if portuguese-translation.contains(";") {"; "}else{", "}
  let pt-words=portuguese-translation.split(regex("\\s*[;,]\\s*")).filter(w=>w!="")
  let summary(k,english,kws)=if has(k) {
    let title=if en==english {meta.title}else{g("translated_title")}
    if title!="" {cent(text(size:12pt,weight:"bold",title));v(12pt)}
    front-h(if english {[Abstract]}else{[Resumo]})
    text(lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"PT"},s(k))
    if kws not in (none,"",[]) {
      v(12pt)
      [#strong(if english {[Keywords:]}else{[Palavras-chave:]}) #kws]
    }
    next()
  }
  if en {
    summary("abstract-pt",false,alphabetic(pt-words,pt-separator))
    summary("abstract",true,meta.keywords)
  }else{
    summary("abstract",false,alphabetic(meta.keywords_list,", "))
    summary("abstract-en",true,g("keywords_en"))
  }
  let part(t,b)={
    front-h(t)
    b
    next()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    part(tr([Índice],[Contents]),{
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
      outline(title:none,depth:3,indent:1em)
    })
  }
  if has("abbreviations") {part(tr([Lista de abreviaturas e siglas],[List of Abbreviations]),s("abbreviations"))}
  context if query(figure.where(kind:image)).len()>0 {
    part(tr([Lista de figuras],[List of Figures]),outline(title:none,target:figure.where(kind:image)))
  }
  if has("symbols") {part(tr([Lista de símbolos],[List of Symbols]),s("symbols"))}
  context if query(figure.where(kind:table)).len()>0 {
    part(tr([Lista de tabelas],[List of Tables]),outline(title:none,target:figure.where(kind:table)))
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    part(tr([Lista de quadros],[List of Charts]),outline(title:none,target:figure.where(kind:"quadro")))
  }
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:context cent(text(size:10pt,counter(page).display("1"))))
  set heading(numbering:"1.1",supplement:tr([Secção],[Section]))
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  set figure.caption(separator:[ – ])
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:12pt,below:12pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:11pt)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  let prose(c) = {
    set par(first-line-indent: (amount: 1em, all: true))
    c
  }
  prose(s("body"))
  if has("bibliography") or has("bib_manual") {
    next()
    heading(level:1,numbering:none,tr([Referências Bibliográficas],[References]))
    set par(first-line-indent:0pt,leading:0pt,spacing:6pt,justify:false)
    render-bib(s("bibliography"),size:12pt,leading:0pt,hanging-indent:12pt)
  }
  let appendix(k,tag)=if has(k) {
    next()
    counter(heading).update(0)
    set heading(numbering:(..n)=>{
      let ns=n.pos()
      if ns.len()==1 { [#tag #numbering("A",ns.first())] } else {numbering("A.1",..ns)}
    },supplement:tag)
    prose(s(k))
  }
  appendix("appendix",tr([Apêndice],[Appendix]))
  appendix("annex",tr([Anexo],[Annex]))
}
