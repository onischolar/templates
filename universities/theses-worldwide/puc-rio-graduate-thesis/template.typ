#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Same-language abstract aliases share one section; keep both distinct texts.
  let same-abstract-key = if meta.at("lang_code", default: "pt") == "en" { "abstract-en" } else { "abstract-pt" }
  // Preserve distinct keywords entered alongside the same-language alias.
  let main-abstract-keywords = meta.at("keywords", default: "")
  if slots.at(same-abstract-key, default: none) not in (none, [], [ ], "") {
    let source-keywords = meta.keywords_list
    let alias-keywords = if same-abstract-key == "abstract-en" {
      meta.keywords_en_list
    } else {
      str(meta.at("keywords_pt", default: "")).split(regex("\\s*;\\s*")).filter(k => k != "")
    }
    if alias-keywords.len() > 0 {
      main-abstract-keywords = (source-keywords + alias-keywords).fold((), (acc, k) => if k in acc { acc } else { acc + (k,) }).join("; ")
    }
  }
  if same-abstract-key != none {
    let primary-abstract = slots.at("abstract", default: none)
    let language-abstract = slots.at(same-abstract-key, default: none)
    if language-abstract not in (none, [], [ ], "") {
      slots.insert("abstract", if primary-abstract in (none, [], [ ], "") or primary-abstract == language-abstract {
        language-abstract
      } else {
        [#primary-abstract #parbreak() #language-abstract]
      })
      slots.insert(same-abstract-key, none)
    }
  }

  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"
  let tr(a,b)=if en {b}else{a}
  let doctor=g("degree",default:"master")=="doctor"
  let feminine=g("degree_gender",default:"masculine")=="feminine"
  let kind=if doctor {"Tese"} else {"Dissertação"}
  let degree=if doctor {if feminine {"Doutora"} else {"Doutor"}} else {if feminine {"Mestra"} else {"Mestre"}}
  let form=if doctor {"Tese de Doutorado"} else {"Dissertação de Mestrado"}
  let cen=g("centre",default:"CTC")
  let centres=(CTC:"Centro Técnico Científico",CTCH:"Centro de Teologia e Ciências Humanas",CCS:"Centro de Ciências Sociais")
  let centre=centres.at(cen,default:centres.CTC)
  let shades=(CTC:("#00a3ab","#005966"),CTCH:("#7514af","#360858"),CCS:("#c80032","#790024"))
  let shade=shades.at(cen,default:shades.CTC)
  let brand=rgb(shade.first())
  let dark=rgb(shade.last())
  let named=not meta.is_blind
  let names=meta.authors.map(x=>x.name).filter(x=>x!=none and x!="")
  let author=if named and names.len()>0 {names.first()} else {""}
  let school="Pontifícia Universidade Católica do Rio de Janeiro"
  let supervisor=if named {g("supervisor")}else{""}
  let cosupervisor=if named {g("cosupervisor")}else{""}
  let city=g("city",default:"Rio de Janeiro")
  let date=g("defence_date")
  let department=g("department")
  let programme=g("programme")
  let sub=g("subtitle")
  let statement()=if en {[
    #if doctor {[Thesis]}else{[Dissertation]} presented to the Programa de Pós-Graduação#if programme!="" { [ em #programme] } of PUC-Rio in partial fulfillment of the requirements for the degree of #degree#if programme!="" { [ em #programme] }.
  ]}else{[
    #kind apresentada como requisito parcial para a obtenção do grau de #degree#if programme!="" { [ em #programme pelo programa de Pós-Graduação em #programme] }#if department!="" { [, no Departamento de #department] }.
  ]}
  let next()=pagebreak(weak:true)
  let base=12pt
  let lead=6pt
  let mf=latin-serif
  let sf=("Arial",)+latin-sans
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:mf,size:base,lang:tr("pt","en"),region:tr("BR","GB"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:(amount:1cm,all:true),justify:true)
  set page(paper:"a4",margin:(left:3cm,right:4cm,top:2.5cm,bottom:2.5cm),numbering:none,header:none,footer:none)
  {
    set page(margin:(left:3.75cm,right:1.75cm,top:3.8cm,bottom:3.7cm),fill:brand,background:{
      place(top+left,rect(width:100%,height:3cm,fill:dark,stroke:none))
      place(top+left,dy:3cm,rect(width:3cm,height:26.7cm,fill:rgb("#f3f3ef"),stroke:none))
    })
    set text(fill:white,font:sf)
    set par(first-line-indent:0pt,leading:9pt,spacing:0pt,justify:false)
    place(top+left,dx:0pt,dy:-3.4cm,text(size:32pt,weight:"bold",[PUC-Rio]))
    if has("cover-brand") {
      place(top+left,dx:-3.5cm,dy:-3.5cm,{
        show image:set image(width:2.6cm,alt:"Identidade visual PUC-Rio")
        s("cover-brand")
      })
    }
    text(size:17pt,form)
    v(1fr)
    text(size:27pt,weight:"semibold",meta.title)
    if sub!="" {v(8pt);text(size:20pt,sub)}
    if author!="" {v(26pt);text(size:20pt,weight:"medium",author)}
    v(27pt)
    text(font:mf,size:14pt,school)
    linebreak()
    text(font:mf,size:12pt,centre)
    if department!="" {linebreak();text(font:mf,size:12pt,[Departamento de #department])}
    if date!="" {v(14pt);text(font:mf,size:12pt,[#city, #date])}
    next()
  }
  counter(page).update(1)
  {
    set page(margin:(left:5cm,right:2.5cm,top:1.3cm,bottom:3cm),fill:white,background:none)
    set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:0pt)
    let logo()={
      if has("cover-logo") {
        place(top+left,dx:-3cm,{
          show image:set image(width:5cm,alt:school)
          s("cover-logo")
        })
      }
      v(3.1cm)
    }
    logo()
    text(font:sf,size:14pt,form)
    v(1fr)
    text(font:sf,size:27pt,weight:"semibold",meta.title)
    if sub!="" {v(6pt);text(font:sf,size:20pt,sub)}
    if author!="" {v(20pt);text(font:sf,size:20pt,weight:"medium",author)}
    if supervisor!="" {v(20pt);text(size:14pt,[#tr("Orientação","Advisor"): #supervisor])}
    if cosupervisor!="" {linebreak();text(size:14pt,[#tr("Coorientação","Co-advisor"): #cosupervisor])}
    v(30pt)
    statement()
    if date!="" {v(26pt);text(size:12pt,[#city, #date])}
    v(25pt)
    next()
    logo()
    text(font:sf,size:22pt,weight:"semibold",meta.title)
    if sub!="" {v(6pt);text(font:sf,size:15pt,sub)}
    if author!="" {v(14pt);text(font:sf,size:15pt,weight:"medium",author)}
    v(16pt)
    text(weight:"bold",[ #statement() #tr("Aprovada pela Comissão examinadora abaixo:","Approved by the Examination Committee:") ])
    v(14pt)
    let person(name,role,aff)={
      if name!="" {
        text(size:11pt,weight:"semibold",name)
        if role!="" {linebreak();text(size:11pt,role)}
        if aff!="" {linebreak();text(size:11pt,aff)}
        v(10pt)
      }
    }
    person(supervisor,tr("Orientador(a)","Advisor"),g("advisor_affiliation"))
    person(cosupervisor,tr("Coorientador(a)","Co-advisor"),g("cosupervisor_affiliation"))
    if named {
      for entry in g("committee").split(regex("\\s*;\\s*")) {
        let p=entry.split(regex("\\s*\\|\\s*"))
        person(p.first(),"",p.at(1,default:""))
      }
    }
    v(1fr)
    if date!="" {text(size:11pt,[#city, #date])}
    next()
    logo()
    if en {[All rights reserved. No part of this work may be reproduced without authorization from the university, author and advisor.]}else{[Todos os direitos reservados. A reprodução total ou parcial exige autorização da universidade, do autor e do orientador.]}
    if named and has("author-profile") {
      v(28pt)
      if author!="" {text(font:sf,size:14pt,weight:"medium",author)}
      linebreak()
      text(size:11pt,s("author-profile"))
    }
    if named and has("catalogue-card") {
      v(25pt)
      text(font:sf,size:11pt,tr("Ficha Catalográfica","Bibliographic data"))
      block(width:100%,stroke:0.5pt,inset:5pt,text(size:11pt,s("catalogue-card")))
    }
    next()
  }
  let h(t,listed:false)=heading(level:1,numbering:none,outlined:listed,t)
  set heading(numbering:"1.1")
  show heading:set text(font:sf,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set text(size:14pt)
  if named and has("dedication") {
    v(1fr)
    align(right,s("dedication"))
    next()
  }
  if named and has("acknowledgements") {
    h(tr([Agradecimentos],[Acknowledgements]))
    s("acknowledgements")
    next()
  }
  let abstract(k,english,kws)=if has(k) {
    h(if english {[Abstract]}else{[Resumo]})
    {set text(size:12pt)
      if author!="" {[#author. ]}
      text(weight:"bold",if (english==en) or g("translated_title")=="" {meta.title} else {g("translated_title")})
      [. #city#if date!=""{[, #date]}. #if g("page_count")!="" {[#g("page_count") p. ]} #form – #school.]
    }
    v(18pt)
    if english {text(font:latin-serif,lang:"en",s(k))} else {text(font:latin-serif,lang:"pt",region:"BR",s(k))}
    if kws!="" {
      v(24pt)
      h(if english {[Keywords]}else{[Palavras-chave]})
      kws
    }
    next()
  }
  abstract("abstract",en,main-abstract-keywords)
  abstract("abstract-en",true,g("keywords_en"))
  abstract("abstract-pt",false,g("keywords_pt"))
  context if query(heading.where(outlined:true)).len()>0 {
    h(tr([Sumário],[Table of contents]))
    {
      set text(font:sf)
      set par(first-line-indent:0pt,leading:6pt,spacing:lead,justify:false)
      outline(title:none,depth:3,indent:0pt)
    }
    next()
  }
  context if query(figure.where(kind:image)).len()>0 {
    h(tr([Lista de figuras],[List of figures]))
    outline(title:none,target:figure.where(kind:image))
    next()
  }
  context if query(figure.where(kind:table)).len()>0 {
    h(tr([Lista de tabelas],[List of tables]))
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    h(tr([Lista de quadros],[List of charts]))
    outline(title:none,target:figure.where(kind:"quadro"))
    next()
  }
  if has("abbreviations") {h(tr([Lista de abreviaturas],[List of abbreviations]));s("abbreviations");next()}
  if has("symbols") {h(tr([Lista de símbolos],[List of symbols]));s("symbols");next()}
  if has("epigraph") {v(1fr);align(right,s("epigraph"));next()}
  set page(header-ascent:13mm,header:context {
    let pagehere=here().page()
    if not query(heading.where(level:1)).any(x=>x.location().page()==pagehere) {
      align(right,text(font:sf,size:10pt,counter(page).display("1")))
    }
  })
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:"1")
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:"1")
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ – ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[ – ])
  show figure.where(kind:"quadro"):set figure.caption(position:top,separator:[ – ])
  show figure.caption:set text(font:sf,size:10pt)
  show figure.caption:cap=>block(width:100%,sticky:cap.position==top,align(left,cap))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set text(font:sf,size:10pt)
  show table.cell:set align(left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:3pt)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):set par(leading:2pt,first-line-indent:0pt)
  counter(heading).update(0)
  {
    show heading:it=>context {
      if it.level==1 {next()}
      if it.numbering==none {it}
      else {
        block(sticky:true,above:lead,below:lead,[
          #counter(heading).display(it.numbering)
          #linebreak()
          #it.body
        ])
      }
    }
    if has("introduction") {let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if not slot-has-title{heading(level:1,tr([Introdução],[Introduction]))};s("introduction")}
    s("body")
    if has("conclusions") {{
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1,tr([Conclusão],[Conclusion])) }; section-content
  }}
    if has("bibliography") or has("bib_manual") {
      next()
      heading(level:1,tr([Referências bibliográficas],[References]))
      set par(justify: false)
      render-bib(s("bibliography"),size:12pt,leading:2pt,entry-spacing:12pt,hanging-indent:0pt)
    }
    if has("glossary") {next();heading(level:1,tr([Glossário],[Glossary]));s("glossary")}
  }
  if has("appendix") {
    next()
    h(tr([Apêndices],[Appendices]),listed:true)
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:tr([Apêndice],[Appendix]));s("appendix")}
  }
  if has("annex") {
    next()
    h(tr([Anexos],[Annexes]),listed:true)
    counter(heading).update(0)
    {set heading(numbering:"A.1",supplement:tr([Anexo],[Annex]));s("annex")}
  }
}
