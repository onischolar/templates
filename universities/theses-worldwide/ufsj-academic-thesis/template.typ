#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)={
    let main=slots.at(k,default:[])
    let pt=slots.at("abstract-pt",default:none)
    if k=="abstract" and meta.lang_code!="en" and pt not in (none,[],[ ]){if main in (none,[],[ ]){pt}else{[#main#parbreak()#pt]}}else{main}
  }
  let has(x)=x not in (none,"",[],[ ])
  let en=meta.lang_code=="en"

  let tr(a,b)=if en{b}else{a}
  let named=not meta.is_blind
  let authors=if named{meta.authors.map(a=>a.name)}else{()}
  let degree=p("degree",d:"tcc")
  let pg=degree!="tcc"
  let doc=degree=="doctoral"
  let kind=if doc{"Tese"}else if pg{"Dissertação"}else{"Trabalho de Conclusão de Curso"}
  let qualification=if has(p("qualification")){p("qualification")}else if doc{"Doutor"}else if pg{"Mestre"}else{"Bacharel"}
  let school="Universidade Federal de São João del-Rei"
  let title=upper(meta.title+if has(p("subtitle")){": "+p("subtitle")}else{""})
  let lead=8.7pt
  let line-height=20.7pt
  let next()=pagebreak(weak:true)
  let center-full(body)=block(width:100%,align(center,body))
  let upper-names()=for a in authors{center-full(upper(a))}
  let program-caption=if pg{[PROGRAMA DE PÓS-GRADUAÇÃO EM #upper(p("program"))]}else{[CURSO DE GRADUAÇÃO EM #upper(p("program"))]}
  let city-year()={
    if has(p("city")){center-full(upper(p("city")))}
    if has(p("year")){center-full([#p("year")])}
  }
  let logo()=if has(s("logo")){
    {
      show image:set image(width:28mm,alt:school)
      show figure.where(kind:image):set figure(outlined:false,numbering:none)
      show figure.where(kind:image):it=>{
        let q=oni-parts(it)
        if q==none{it.body}else{q.body}
      }
      center-full(s("logo"))
    }
  }
  let nature()=block(width:100%,inset:(left:80mm),{
    set text(size:10pt,lang:"pt")
    set par(leading:0pt,spacing:0pt,first-line-indent:0pt,justify:true)
    [#kind #if pg{[apresentada ao Programa de Pós-graduação]}else{[apresentado ao curso de graduação]} #if has(p("program")){[em #p("program")]} da #school, como requisito parcial para a obtenção do título de #qualification.]
    if named and has(p("supervisor")){v(10pt);[Orientador(a): #p("supervisor")]}
    if named and has(p("co_supervisor")){parbreak();[Coorientador(a): #p("co_supervisor")]}
  })
  show: oni-academic-defaults.with(continued:tr(("(continua)","(continuação)","(conclusão)"),("(continues)","(continued)","(conclusion)")),repeat-caption:true)
  show: oni-figures.with(layout:q=>{
    q.captions
    q.words
    q.body
    if q.note!=none{
      block(width:100%,above:3pt,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
        align(left,q.note)
      })
    }
    q.footnotes
  })
  set document(title:meta.title,author:authors)
  set text(font:latin-serif,size:12pt,lang:tr("pt","en"),region:tr("BR","US"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:12.5mm,all:true),justify:true)
  set page(paper:"a4",margin:(top:30mm,left:30mm,right:20mm,bottom:20mm),numbering:none)
  {
    set text(lang:"pt")
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    if has(s("logo")){logo()}else{center-full(school)}
    if has(p("program")){v(12pt);center-full(program-caption)}
    v(1.2fr)
    upper-names()
    v(1.5fr)
    center-full(strong(title))
    v(2.5fr)
    city-year()
  }
  next()
  counter(page).update(1)
  {
    set par(first-line-indent:0pt,justify:false)
    upper-names()
    v(1.15fr)
    center-full(strong(title))
    if has(p("volume")){center-full(p("volume"))}
    v(1.1fr)
    nature()
    v(2.2fr)
    city-year()
  }
  next()
  if named and (has(s("metadata")) or has(s("catalog"))){
    {
      set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
      set text(size:10pt)
      if has(s("metadata")){
        center-full(strong[METADADOS COMPLEMENTARES DE IDENTIFICAÇÃO DA OBRA])
        v(10pt)
        s("metadata")
      }
      if has(s("catalog")){
        v(1fr)
        show figure.where(kind:image):set figure(numbering:none,outlined:false)
        show figure.where(kind:image):it=>{
          let q=oni-parts(it)
          if q==none{it.body}else{q.body}
        }
        center-full(s("catalog"))
        v(.25fr)
      }
    }
    next()
  }
  if named and (has(p("approval_date")) or has(p("supervisor")) or has(p("committee")) or has(s("approval"))){
    {
      set text(lang:"pt")
      set par(first-line-indent:0pt,justify:false,leading:0pt,spacing:0pt)
      upper-names()
      v(1.3fr)
      center-full(strong(title))
      v(1.3fr)
      nature()
      v(36pt)
      if has(p("approval_date")){[Data de aprovação: #p("approval_date").];v(24pt)}
      [Banca examinadora:]
      v(10pt)
      if has(s("approval")){s("approval")}else{
        if has(p("supervisor")){p("supervisor");v(30pt)}
        if has(p("co_supervisor")){p("co_supervisor");v(30pt)}
        for a in p("committee").split(regex("\\s*;\\s*")).filter(a=>a!=""){
          a
          v(30pt)
        }
      }
      v(1fr)
    }
    next()
  }
  if named and (pg or has(p("program")) or p("ai_use",d:"unselected")!="unselected" or has(s("ai_description"))){
    {
      set text(font:latin-sans,lang:"pt",size:12pt)
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      let state=p("ai_use",d:"unselected")
      let selected=p("ai_purposes").split(regex("\\s*,\\s*"))
      let check(b)=if b{[(X)]}else{[( )]}
      let fill-line()={line(length:100%,stroke:.5pt);v(6pt)}
      let form-title(body)=block(sticky:true,above:4pt,strong(body))
      logo()
      center-full(strong[DECLARAÇÃO DE USO DE FERRAMENTAS DE INTELIGÊNCIA ARTIFICIAL])
      form-title[1 DECLARAÇÃO SOBRE O USO DE FERRAMENTAS DE INTELIGÊNCIA ARTIFICIAL]
      parbreak()
      [Assinale apenas uma das alternativas.]
      parbreak()
      [#check(state=="no") Não utilizei ferramentas de Inteligência Artificial]
      parbreak()
      [Declaro que não utilizei ferramentas de Inteligência Artificial na elaboração deste trabalho.]
      parbreak()
      [#check(state=="yes") Utilizei ferramentas de Inteligência Artificial]
      parbreak()
      [Declaro que utilizei ferramentas de Inteligência Artificial durante a elaboração deste trabalho, em conformidade com a Instrução Normativa nº 001/2026 – PROPE/UFSJ.]
      parbreak()
      [As informações relativas à utilização encontram-se descritas a seguir.]
      parbreak()
      form-title[2 DESCRIÇÃO DO USO DE FERRAMENTAS DE IA]
      parbreak()
      [Ferramenta(s) utilizada(s):]
      parbreak()
      if has(p("ai_tools")){p("ai_tools");parbreak()}else{fill-line();fill-line()}
      form-title[Finalidade(s) da utilização (Marque todas as opções aplicáveis.)]
      parbreak()
      for (i,label) in ("Revisão linguística, ortográfica ou gramatical","Organização ou estruturação preliminar do texto","Reformulação de trechos originalmente elaborados pelo autor","Tradução ou retradução de texto de autoria própria","Apoio à programação computacional","Apoio ao tratamento, processamento ou análise de dados","Produção de elementos gráficos ou ilustrações","Explicações conceituais para fins de estudo","Outra(s): "+p("ai_other")).enumerate(){
        [#check(str(i+1) in selected) #label]
        parbreak()
      }
      form-title[Descrição objetiva da utilização]
      parbreak()
      [Descreva, de forma sucinta, como a ferramenta foi utilizada, indicando sua finalidade e as medidas adotadas para assegurar a supervisão humana significativa e a contribuição intelectual do autor.]
      parbreak()
      if has(s("ai_description")){s("ai_description");parbreak()}else{for _ in range(4){fill-line()}}
      block(sticky:true,above:4pt,{
        strong[3. DECLARAÇÃO DE RESPONSABILIDADE ACADÊMICA]
        parbreak()
        [Declaro que:]
      })
      parbreak()
      [I – a contribuição intelectual original deste trabalho, incluindo a formulação do problema de pesquisa, definição dos objetivos, escolhas metodológicas, interpretação dos resultados, discussão, conclusões e demais decisões científicas essenciais, é de minha autoria;]
      parbreak()
      [II – a utilização de ferramentas de Inteligência Artificial, quando existente, ocorreu sob supervisão humana significativa e não substituiu minha responsabilidade intelectual pela elaboração do trabalho;]
      parbreak()
      [III – as informações prestadas nesta declaração são verdadeiras;]
      parbreak()
      [IV – observei os princípios de integridade científica, transparência, proteção de dados, confidencialidade e responsabilidade previstos na Instrução Normativa nº 001/2026 – PROPE/UFSJ;]
      parbreak()
      [V – estou ciente de que eventual falsidade, omissão ou inexatidão das informações prestadas poderá caracterizar infração à integridade acadêmica, sujeitando-me às medidas previstas na regulamentação institucional aplicável.]
      parbreak()
      v(25pt)
      center-full({line(length:100%,stroke:.5pt);parbreak();[Assinatura do discente:]})
      v(20pt)
      form-title[CIÊNCIA DO ORIENTADOR]
      parbreak()
      [Declaro ter tomado ciência das informações constantes na presente Declaração de Transparência sobre o Uso de Ferramentas de Inteligência Artificial, nos termos da Instrução Normativa nº 001/2026 – PROPE/UFSJ.]
      parbreak()
      [A presente ciência não implica corresponsabilidade pela veracidade das informações declaradas pelo discente.]
      parbreak()
      v(25pt)
      center-full({line(length:100%,stroke:.5pt);parbreak();[Assinatura do orientador]})
    }
    next()
  }
  show heading:set text(size:12pt,weight:"bold")
  show heading:set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:line-height+lead,below:line-height+lead)
  let section(title,body,listed:false)={
    next()
    heading(numbering:none,outlined:listed,title)
    body
    next()
  }
  let lower(k)=if has(s(k)){
    v(1fr)
    block(width:100%,inset:(left:80mm),{
      set par(first-line-indent:0pt,justify:true)
      s(k)
    })
    next()
  }
  if named{lower("dedication")}
  if named and has(s("acknowledgements")){section(tr([AGRADECIMENTOS],[ACKNOWLEDGMENTS]),s("acknowledgements"))}
  lower("epigraph")
  let abstract-page(k,pt,kw)=if has(s(k)){
    section(if pt{[RESUMO]}else{upper(p("foreign_heading",d:"ABSTRACT"))},{
      set text(lang:if pt{"pt"}else{"en"})
      set par(first-line-indent:0pt)
      s(k)
      if has(kw){v(12pt);[#strong(if pt{[Palavras-chave:]}else{p("foreign_keywords_label",d:"Keywords:")}) #kw]}
    })
  }
  let kw=meta.keywords_list.join("; ")+if meta.keywords_list.len()>0{"."}else{""}
  if en{
    abstract-page("abstract-pt",true,p("other_keywords_pt"))
    abstract-page("abstract",false,kw)
  }else{
    abstract-page("abstract",true,kw)
    abstract-page("abstract-en",false,p("other_keywords"))
  }
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:"quadro"):set table(stroke:.5pt)
  show figure.where(kind:"graph"):set figure(supplement:tr([Gráfico],[Graph]),numbering:"1")
  set figure.caption(position:top,separator:" – ")
  show figure.caption:cap=>block(width:100%,sticky:true,below:4pt,{
    set par(first-line-indent:0pt,leading:0pt,spacing:0pt,justify:false)
    align(center,[#if cap.numbering!=none{[#cap.supplement #cap.counter.display(cap.numbering) – ]}#cap.body])
  })
  set table(align:left+top)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:0pt,justify:false)
  show table.cell:set align(left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:0pt,spacing:0pt)
  set footnote.entry(separator:line(length:50mm,stroke:.5pt))
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set block(inset:(left:40mm))
  show quote.where(block:true):set par(first-line-indent:0pt,leading:0pt)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  set heading(numbering:"1.1")
  let list-of(title,target)=context if query(target).len()>0{
    section(title,{
      set par(first-line-indent:0pt,justify:false)
      outline(title:none,target:target)
    })
  }
  list-of(tr([LISTA DE ILUSTRAÇÕES],[LIST OF ILLUSTRATIONS]),figure.where(kind:image).or(figure.where(kind:"graph")))
  list-of(tr([LISTA DE QUADROS],[LIST OF CHARTS]),figure.where(kind:"quadro"))
  list-of(tr([LISTA DE TABELAS],[LIST OF TABLES]),figure.where(kind:table))
  if has(s("abbreviations")){section(tr([LISTA DE ABREVIATURAS E SIGLAS],[LIST OF ABBREVIATIONS]),s("abbreviations"))}
  if has(s("symbols")){section(tr([LISTA DE SÍMBOLOS],[LIST OF SYMBOLS]),s("symbols"))}
  context if query(heading.where(outlined:true)).len()>0{
    section(tr([SUMÁRIO],[CONTENTS]),{
      set par(first-line-indent:0pt,justify:false)
      show outline.entry:e=>{
        let h=e.element
        let weight=if h.level<=2{"bold"}else{"regular"}
        let style=if h.level==4{"italic"}else{"normal"}
        let body=if h.level==1{upper(e.body())}else{e.body()}
        let prefix=if h.numbering!=none{e.prefix()}else{[]}
        if h.numbering=="1.1"{
          link(h.location(),e.indented(box(width:18mm,prefix),[#text(weight:weight,style:style,body) #box(width:1fr,e.fill) #e.page()]))
        }else{
          block(width:100%,link(h.location(),[#text(weight:"bold",[#prefix#if h.numbering!=none{[ ]}#body]) #box(width:1fr,e.fill) #e.page()]))
        }
      }
      outline(title:none,depth:5,indent:0pt)
    })
  }
  set page(numbering:"1",footer:none,header-ascent:10mm,header:context align(right,text(size:10pt,counter(page).display("1"))))
  counter(heading).update(0)
  {
    show heading:set align(left)
    show heading.where(level:1):h=>{next();upper(h)}
    show heading.where(level:3):set text(weight:"regular")
    show heading.where(level:4):set text(weight:"regular",style:"italic")
    show heading.where(level:5):set text(weight:"regular")
    s("body")
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section(tr([REFERÊNCIAS],[REFERENCES]),{
      set align(left)
      set par(first-line-indent:0pt,leading:0pt,spacing:12pt,justify:false)
      render-bib(s("bibliography"),leading:0pt,entry-spacing:12pt,hanging-indent:0pt)
    },listed:true)
  }
  if has(s("glossary")){section(tr([GLOSSÁRIO],[GLOSSARY]),s("glossary"),listed:true)}
  let supplement(k,name)=if has(s(k)){
    next()
    counter(heading).update(0)
    {
      let num(..ns)=if ns.pos().len()==1{[#name #numbering("A",ns.pos().first()) –]}else{numbering("A.1",..ns.pos())}
      set heading(numbering:num,supplement:name)
      show heading.where(level:1):h=>{next();upper(h)}
      s(k)
    }
    next()
  }
  supplement("appendix",tr([APÊNDICE],[APPENDIX]))
  supplement("annex",tr([ANEXO],[ANNEX]))
  if has(s("index")){section(tr([ÍNDICE],[INDEX]),s("index"),listed:true)}
}
