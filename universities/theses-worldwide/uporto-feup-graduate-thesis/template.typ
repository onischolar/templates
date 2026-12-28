#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let en=meta.lang_code=="en"
  let tr(a,b)=if en {b}else{a}
  let doctor=g("degree",default:"master")=="doctor"
  let final=g("version",default:"final")=="final"
  let duplex=g("layout",default:"digital")=="duplex"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0 {names.first()}else{""}
  let advisor=if named {g("advisor")}else{""}
  let coadvisor=if named {g("cosupervisor")}else{""}
  let programme=g("programme")
  let date=g("date")
  let cent(t)=block(width:100%,align(center,t))
  let next()=pagebreak(weak:true)
  let body-size=11pt
  let leading=4pt
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set page(paper:"a4",margin:(inside:3.5cm,outside:2.5cm,top:2.5cm,bottom:2.5cm),binding:left,header:none,footer:none,numbering:none)
  set text(font:latin-serif,size:body-size,lang:tr("pt","en"),region:tr("PT","GB"),fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,first-line-indent:5mm,justify:true)
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    cent(text(size:14pt,weight:"bold",smallcaps[Faculdade de Engenharia da Universidade do Porto]))
    v(1fr)
    cent(text(size:22pt,weight:"bold",meta.title))
    if g("subtitle")!="" {v(12pt);cent(text(size:16pt,g("subtitle")))}
    if author!="" {v(25pt);cent(text(size:14pt,weight:"bold",author))}
    v(1.25fr)
    if has("cover-logo") {
      cent({
        show image:set image(width:55mm,alt:"Faculdade de Engenharia da Universidade do Porto")
        s("cover-logo")
      })
    } else {
      cent(text(size:12pt,weight:"bold",[U.PORTO#linebreak()FACULDADE DE ENGENHARIA]))
    }
    v(1fr)
    if programme!="" {cent(text(size:12pt,programme))}
    if advisor!="" {v(10pt);cent([#tr("Orientador:","Supervisor:") #advisor])}
    if coadvisor!="" {v(5pt);cent([#tr("Coorientador:","Co-supervisor:") #coadvisor])}
    if not final {v(12pt);cent(text(weight:"bold",tr([Versão de Trabalho],[Working version])))}
    if date!="" {v(20pt);cent(date)}
    v(8pt)
  }
  next()
  if named and author!="" {
    v(1fr)
    cent([© #author#if g("year")!="" {[, #g("year")]}])
    v(12mm)
  }
  next()
  {
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    v(20mm)
    cent(text(size:18pt,weight:"bold",meta.title))
    if author!="" {v(26pt);cent(text(size:14pt,author))}
    if programme!="" {v(36pt);cent(text(size:12pt,programme))}
    v(1fr)
    if doctor {
      if date!="" {date}
    } else if final and named {
      let chair=g("chairperson")
      let people=g("committee").split(regex("\\s*;\\s*")).filter(x=>x!="").map(x=>x.split(regex("\\s*\\|\\s*")).filter(y=>y!="").join(" – "))
      if chair!="" or people.len()>0 {
        text(size:12pt,tr([Aprovada em provas públicas pelo júri:],[Approved in oral examination by the committee:]))
        v(10pt)
        if chair!="" {[#tr("Presidente:","President:") #chair];parbreak()}
        for person in people {[#tr("Vogal:","Referee:") #person];parbreak()}
      }
      if date!="" {v(6pt);date}
    } else if not final {
      cent(text(weight:"bold",tr([Versão de Trabalho],[Working version])))
      if date!="" {cent(date)}
    }
    v(8pt)
  }
  next()
  counter(page).update(1)
  let blank-page()={
    let pg=here().page()
    duplex and query(metadata).any(m=>m.value=="feup-before-duplex" and m.location().page()==pg - 1 and query(heading.where(level:1,outlined:true)).any(h=>h.location().page()==pg + 1))
  }
  let folio(style)=context {
    let v=counter(page).get().first()
    if not blank-page() {align(if calc.odd(v) {right}else{left},text(size:11pt,counter(page).display(style)))}
  }
  set page(numbering:"i",footer:folio("i"))
  let front-h(t)={
    v(30mm)
    heading(level:1,numbering:none,outlined:false,t)
  }
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8pt,below:5pt,sticky:true)
  show heading.where(level:1):set text(size:22pt,weight:"bold")
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  show heading.where(level:5):set text(size:11pt,weight:"regular")
  let front(t,b)={
    front-h(t)
    v(30pt)
    set par(leading:4pt,spacing:4pt,first-line-indent:5mm)
    b
    next()
  }
  if doctor {
    if named and (advisor!="" or has("funding") or g("funding")!="") {
      front(tr([Informação e Financiamento],[Information and Funding]),{
        if programme!="" {
          [#tr("Apresentada à Faculdade de Engenharia da Universidade do Porto para obtenção do grau de Doutor em","Submitted to Faculdade de Engenharia da Universidade do Porto in partial fulfilment of the requirements for the degree of Doctor of Philosophy in") #programme#if advisor!="" {[, #tr("sob orientação de","supervised by") #advisor]}#if coadvisor!="" {[, #tr("e coorientação de","and co-supervised by") #coadvisor]}.]
          parbreak()
        }
        if has("funding-logo") {
          cent({
            show image:set image(width:55mm,alt:g("funder_name",default:"Funding institution"))
            s("funding-logo")
          })
        }
        if g("funding")!="" {g("funding");parbreak()}
        if has("funding"){s("funding")}
      })
    }
  } else if named and has("declaration") {
    front(tr([Declaração de honra],[Declaration of honour]),s("declaration"))
  }
  if named and has("dedication") {
    v(1fr)
    align(right,block(width:70%,text(style:"italic",s("dedication"))))
    v(1fr)
    next()
  }
  let summary(k,english,kws)=if has(k) {
    front(if english {[Abstract]}else{[Resumo]},{
      text(lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"PT"},s(k))
      if not english and not en and has("abstract") and has("abstract-pt"){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([O resumo em português já utiliza o campo Resumo. Reúna os textos num só resumo.],[The Portuguese abstract already uses the primary Abstract field. Combine both texts into one abstract.])))}
      if kws not in (none,"",[]) {
        v(12pt)
        [#strong(if english {[Keywords:]}else{[Palavras-chave:]}) #kws]
      }
    })
  }
  if en {
    summary("abstract",true,meta.keywords)
    summary("abstract-pt",false,g("keywords_pt"))
  } else {
    summary(if has("abstract"){"abstract"}else{"abstract-pt"},false,meta.keywords)
    summary("abstract-en",true,g("keywords_en"))
  }
  if has("sdg") {front(tr([Objetivos de Desenvolvimento Sustentável],[UN Sustainable Development Goals]),s("sdg"))}
  if named and has("acknowledgements") {
    front(tr([Agradecimentos],[Acknowledgements]),{
      s("acknowledgements")
      if author!="" {v(30pt);align(right,author)}
    })
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front(tr([Índice],[Contents]),{
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      show outline.entry.where(level:1):set text(weight:"bold")
      outline(title:none,depth:3,indent:1em)
    })
  }
  context if query(figure.where(kind:image)).len()>0 {
    front(tr([Lista de figuras],[List of Figures]),outline(title:none,target:figure.where(kind:image)))
  }
  context if query(figure.where(kind:table)).len()>0 {
    front(tr([Lista de tabelas],[List of Tables]),outline(title:none,target:figure.where(kind:table)))
  }
  context if query(figure.where(kind:"quadro")).len()>0 {front(tr([Lista de quadros],[List of Charts]),outline(title:none,target:figure.where(kind:"quadro")))}
  if has("abbreviations") {front(tr([Abreviaturas e Símbolos],[Abbreviations and Symbols]),s("abbreviations"))}
  if has("symbols") {front(tr([Lista de símbolos],[List of Symbols]),s("symbols"))}
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:folio("1"),header:context {
    let n=counter(page).get().first()
    let chapters=query(heading.where(level:1,outlined:true)).filter(h=>h.location().page()<=here().page())
    let sections=query(heading.where(level:2,outlined:true)).filter(h=>h.location().page()<=here().page())
    if not blank-page() and chapters.len()>0 and chapters.last().location().page()!=here().page() {
      let title=if calc.odd(n) and sections.len()>0 and sections.last().location().page()>=chapters.last().location().page() {
        let el=sections.last()
        [#numbering("1.1",..counter(heading).at(el.location())) #el.body]
      }else{chapters.last().body}
      text(size:11pt,style:"italic",title)
    }
  })
  set heading(numbering:"1.1",supplement:tr([Secção],[Section]))
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:"quadro")).update(0)
    counter(math.equation).update(0)
  }
  let chapter(it,label,form)={
    if it.numbering==none {it}else{
      if duplex {
        metadata("feup-before-duplex")
        pagebreak(weak:true,to:"odd")
      }else{next()}
      reset()
      context block(width:100%,above:0pt,below:30pt,sticky:true,[
        #v(30mm)
        #text(size:20pt,weight:"bold",[#label #counter(heading).display(form)])
        #v(25pt)
        #text(size:22pt,weight:"bold",it.body)
      ])
    }
  }
  show heading.where(level:1):it=>chapter(it,tr([Capítulo],[Chapter]),"1")
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:"quadro"):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:if en {[: ]}else{[ – ]})
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:true)
  show figure.caption:it=>context {
    let label=if it.numbering==none {[]}else{strong([#it.supplement #it.counter.display(it.numbering)])}
    let content=if label==[] {it.body}else{[#label#it.separator#it.body]}
    let natural=measure(content)
    block(width:100%,sticky:it.position==top,align(if natural.width>150mm {left}else{center},content))
  }
  show figure:set block(above:15pt,below:15pt)
  set figure(gap:6pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:n=>[(#numbering("1.1",counter(heading).get().first(),n))],supplement:tr([Equação],[Equation]))
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  s("body")
  if has("bibliography") or has("bib_manual") {
    next()
    v(30mm)
    heading(level:1,numbering:none,outlined:true,tr([Referências],[References]))
    v(30pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    render-bib(s("bibliography"),size:11pt,leading:4pt,hanging-indent:12pt)
  }
  let appendix(k,tag)=if has(k) {
    if not duplex {next()}
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:tag)
    show heading.where(level:1):it=>chapter(it,tag,"A")
    show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    show figure.where(kind:"quadro"):set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    s(k)
  }
  appendix("appendix",tr([Apêndice],[Appendix]))
  appendix("annex",tr([Anexo],[Annex]))
  if has("glossary") {next();front-h(tr([Glossário],[Glossary]));s("glossary")}
  if named and not doctor and has("funding"){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",tr([A página de informação e financiamento pertence ao formato de doutoramento. No mestrado, inclua a informação de financiamento nos agradecimentos ou selecione doutoramento se for esse o grau.],[The separate information and funding page belongs to the doctoral format. For a master’s dissertation, place the funding details in the acknowledgements, or select the doctoral degree when appropriate.])))}
}
