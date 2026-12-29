#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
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
  let final=g("version",default:"final")=="final"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0 {names.first()}else{""}
  let department=g("department")
  let programme=g("programme")
  let previous=g("previous_degree")
  let date=g("date")
  let family=if g("font",default:"serif")=="sans" {("Arial",)+latin-sans}else{latin-serif}
  let sz=if g("font",default:"serif")=="sans" {10pt}else{11pt}
  let lead=if g("spacing",default:"1.5")=="1.5" {sz*.725}else{sz*.15}
  let note=sz - 1pt
  let cent(x)=block(width:100%,align(center,x))
  let next()=pagebreak(weak:true)
  set document(title:meta.title,author:if author!="" {(author,)}else{()})
  set text(font:latin-sans,size:11pt,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt)
  set par(leading:4pt,spacing:4pt,justify:false,first-line-indent:0pt)
  let cover-color=if doctor {rgb("#438b49")}else{rgb("#4378bb")}
  let dot-color=if doctor {rgb("#3e8442")}else{rgb("#3e75bc")}
  let background={
    rect(width:100%,height:100%,fill:cover-color,stroke:none)
    for x in range(0,39){
      for y in range(0,52){
        let xx=5+x*5
        let yy=45+y*5
        let r=calc.sqrt(calc.pow(xx - 70,2)+calc.pow(yy - 158,2))
        if r > 30 and r < 113 {
          let d=calc.max(0.5,2.3 - calc.abs(r - 75)/35)
          place(top+left,dx:xx*1mm,dy:yy*1mm,circle(radius:d*1mm,fill:dot-color,stroke:none))
        }
      }
    }
    place(top+left,rect(width:100%,height:40mm,fill:black,stroke:none))
  }
  let brand(inner:false)={
    set text(font:latin-sans,size:13pt,fill:if inner {black}else{white})
    set par(leading:3pt,spacing:3pt,justify:false)
    grid(columns:(85mm,1fr),column-gutter:8mm,align:(left+top,left+top),[
      #if has(if inner {"title-logo"}else{"cover-logo"}) {
        show image:set image(width:70mm,alt:"NOVA School of Science and Technology, Universidade NOVA de Lisboa")
        s(if inner {"title-logo"}else{"cover-logo"})
      }else{
        strong[NOVA SCHOOL OF SCIENCE#linebreak()AND TECHNOLOGY]
        linebreak()
        text(size:10pt,"Universidade NOVA de Lisboa")
      }
    ],[
      #if department!="" {upper(tr("Departamento de ","Department of ")+department)}
    ])
  }
  let bottom-info()={
    if programme!="" {
      upper((if doctor {tr("Doutoramento em ","Doctorate in ")}else{tr("Mestrado em ","Master’s in ")})+programme)
      parbreak()
    }
    [Universidade NOVA de Lisboa]
    if date!="" {parbreak();date}
  }
  let cover-author()={
    if author!="" {upper(author)}
    if previous!="" {parbreak();previous}
  }
  let cover-title()={
    text(size:22pt,upper(meta.title))
    if g("subtitle")!="" {v(7pt);text(size:14pt,upper(g("subtitle")))}
  }
  set page(paper:"a4",margin:(left:12mm,right:20mm,top:12mm,bottom:12mm),numbering:none,header:none,footer:none,background:background)
  brand()
  {
    set text(font:latin-sans,size:16pt,fill:white)
    set par(leading:4pt,spacing:4pt)
    block(inset:(left:23mm),[
      #if doctor {
        v(57mm)
        cover-title()
        v(30mm)
        cover-author()
      }else{
        v(63mm)
        cover-author()
        v(43mm)
        cover-title()
      }
    ])
    v(1fr)
    block(inset:(left:23mm),text(size:13pt,bottom-info()))
  }
  next()
  set page(background:none,margin:(left:12mm,right:20mm,top:12mm,bottom:12mm))
  pagebreak(weak:true,to:"odd")
  brand(inner:true)
  v(10pt)
  line(length:100%,stroke:0.5pt)
  let split(k)=g(k).split(regex("\\s*;\\s*")).filter(x=>x!="")
  let person(x)={
    let parts=x.split(regex("\\s*\\|\\s*"))
    parts.first()
    if parts.len()>1 {
      linebreak()
      text(size:8pt,parts.slice(1).join(" – "))
    }
  }
  let info(rows)={
    let cells=()
    for r in rows {
      if r.last().len()>0 {
        cells.push(strong(r.first()))
        cells.push(r.last().map(person).join(linebreak()))
      }
    }
    if cells.len()>0 {
      grid(columns:(auto,1fr),column-gutter:8pt,row-gutter:5pt,align:(right+top,left+top),..cells)
    }
  }
  {
    set par(leading:3pt,spacing:3pt,justify:false)
    block(inset:(left:23mm),[
      #v(26mm)
      #text(size:17pt,upper(meta.title))
      #if g("subtitle")!="" {v(5pt);text(size:12pt,upper(g("subtitle")))}
      #v(12mm)
      #if author!="" {text(size:12pt,weight:"bold",upper(author))}
      #if previous!="" {parbreak();text(size:14pt,previous)}
      #v(16mm)
      #if named {info(((tr("Orientador:","Supervisor:"),split("advisor")),(tr("Coorientadores:","Co-supervisors:"),split("cosupervisor"))))}
    ])
    v(1fr)
    if named and final {
      block(inset:(left:55mm),[
        #cent(strong(tr([Júri:],[Examination Committee:])))
        #v(5pt)
        #info(((tr("Presidente:","Chairperson:"),split("chairperson")),(tr("Arguentes:","Examiners:"),split("examiners")),(tr("Orientador:","Supervisor:"),split("jury_supervisor")),(tr("Membros:","Members:"),split("committee"))))
      ])
    }
    v(1fr)
    block(inset:(left:23mm),text(size:10pt,bottom-info()))
  }
  next()
  counter(page).update(2)
  set text(font:family,size:sz,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  let blank()={
    let pg=here().page()
    query(metadata).any(m=>m.value=="nova-before-odd" and m.location().page()==pg - 1 and (query(metadata).any(z=>z.value=="nova-part-start" and z.location().page()==pg + 1) or query(heading.where(level:1)).any(z=>z.location().page()==pg + 1)))
  }
  let odd()={
    metadata("nova-before-odd")
    pagebreak(weak:true,to:"odd")
    metadata("nova-part-start")
  }
  let folio(style)=context {
    if not blank() {cent(text(size:10pt,counter(page).display(style)))}
  }
  set page(margin:25mm,numbering:"i",footer:folio("i"))
  if final {
    v(1fr)
    strong(meta.title)
    parbreak()
    if author!="" {[Copyright © #author, NOVA School of Science and Technology | FCT NOVA];parbreak()}
    if en {
      [NOVA School of Science and Technology | FCT NOVA and Universidade NOVA de Lisboa have the perpetual and geographically unlimited right to archive and publish this dissertation in paper or digital form, or by any other existing or future means, and to disseminate it through scientific repositories and permit its copying and distribution for non-commercial educational or research purposes, as long as due credit is given to the author and publisher.]
    }else{
      [A NOVA School of Science and Technology | FCT NOVA e a Universidade NOVA de Lisboa têm o direito, perpétuo e sem limites geográficos, de arquivar e publicar esta dissertação através de exemplares impressos reproduzidos em papel ou de forma digital, ou por qualquer outro meio conhecido ou que venha a ser inventado, e de a divulgar através de repositórios científicos e de admitir a sua cópia e distribuição com objetivos educacionais ou de investigação, não comerciais, desde que seja dado crédito ao autor e editor.]
    }
  }
  odd()
  show heading:set text(font:latin-sans,size:sz,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:2):set text(size:13pt,weight:"bold")
  show heading.where(level:3):set text(size:11pt,weight:"bold")
  let front(t,b,listed:false)={
    heading(level:1,numbering:none,outlined:listed,t)
    b
    odd()
  }
  if named and has("dedication") {
    v(1fr)
    align(right,block(width:70%,text(style:"italic",s("dedication"))))
    v(1fr)
    odd()
  }
  if named and has("acknowledgements") {
    front(tr([Agradecimentos],[Acknowledgements]),{
      set par(leading:0pt,spacing:sz)
      s("acknowledgements")
      if g("funding")!="" {v(12pt);g("funding")}
    })
  }else if named and g("funding")!="" {front(tr([Financiamento],[Funding]),g("funding"))}
  if g("ai_used",default:"unset")!="unset" or has("ai-disclosure") {front(tr([Declaração de utilização de inteligência artificial generativa],[Declaration on the use of generative artificial intelligence]),{
    let ai=g("ai_used",default:"unset")
    if ai=="no" {
      tr([Não foram utilizadas ferramentas de inteligência artificial generativa neste trabalho.],[No generative artificial intelligence tools were used in this work.])
    }else if ai=="yes" {
      tr([Neste trabalho foram utilizadas ferramentas de inteligência artificial generativa. As ferramentas, versões e tarefas específicas são identificadas abaixo.],[Generative artificial intelligence tools were used in this work. The tools, versions and specific tasks are identified below.])
      parbreak()
      if has("ai-disclosure") {s("ai-disclosure")}else if g("ai_details")!="" {g("ai_details")}
      parbreak()
      tr([A autoria, a validação dos conteúdos e a responsabilidade pelo trabalho permanecem inteiramente com o autor, em conformidade com as normas institucionais de integridade académica.],[Authorship, validation of the content and responsibility for the work remain with the author, in compliance with the institutional academic integrity standards.])
    }else if has("ai-disclosure") {s("ai-disclosure")}
  })}
  let summary(k,english,kws)=if has(k) {
    front(if english {[Abstract]}else{[Resumo]},{
      text(lang:if english {"en"}else{"pt"},region:if english {"GB"}else{"PT"},s(k))
      if kws not in (none,"",[]) {
        v(12pt)
        [#strong(if english {[Keywords:]}else{[Palavras-chave:]}) #kws]
      }
    },listed:true)
  }
  if en {
    summary("abstract-pt",false,g("keywords_pt"))
    summary("abstract",true,meta.keywords)
  }else{
    summary(if has("abstract"){"abstract"}else{"abstract-pt"},false,meta.keywords)
    summary("abstract-en",true,g("keywords_en"))
  }
  context if query(heading.where(outlined:true)).len()>0 {
    front(tr([Índice],[Contents]),{
      set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
      outline(title:none,depth:3,indent:1em)
    })
  }
  context if query(figure.where(kind:image)).len()>0 {
    front(tr([Índice de figuras],[List of Figures]),outline(title:none,target:figure.where(kind:image)))
  }
  context if query(figure.where(kind:table)).len()>0 {
    front(tr([Índice de tabelas],[List of Tables]),outline(title:none,target:figure.where(kind:table)))
  }
  context if query(figure.where(kind:"quadro")).len()>0 {
    front(tr([Índice de quadros],[List of Charts]),outline(title:none,target:figure.where(kind:"quadro")))
  }
  if has("abbreviations") {front(tr([Lista de abreviaturas e siglas],[List of Abbreviations]),s("abbreviations"))}
  if has("symbols") {front(tr([Lista de símbolos],[List of Symbols]),s("symbols"))}
  counter(page).update(1)
  counter(heading).update(0)
  set page(numbering:"1",footer:folio("1"))
  set heading(numbering:"1.1",supplement:tr([Secção],[Section]))
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:"quadro")).update(0)
    counter(math.equation).update(0)
  }
  show heading.where(level:1):it=>{
    if it.numbering!=none {
      odd()
      reset()
    }
    it
  }
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]),numbering:n=>numbering("1.1",counter(heading).get().first(),n))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:"quadro"):set figure.caption(position:bottom)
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
    odd()
    heading(level:1,numbering:none,tr([Referências Bibliográficas],[References]))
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
