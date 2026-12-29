#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let g(k,d:"")={let value=meta.at(k,default:d);if value==none{d}else{value}}
  let s(k)={
    let primary=slots.at(k,default:[])
    if k!="abstract" or meta.lang_code not in ("pt","en"){return primary}
    let explicit=slots.at("abstract-"+meta.lang_code,default:none)
    if primary in (none,[],[ ],""){explicit}
    else if explicit not in (none,[],[ ],"") and explicit!=primary{primary;parbreak();explicit}
    else{primary}
  }
  let has(x)=x not in (none,"",[],[ ])
  let en=meta.lang_code=="en"
  let tr(a,b)=if en{b}else{a}
  let doctor=g("degree",d:"master")=="doctor"
  let named=not meta.is_blind
  let names=meta.authors.map(a=>a.name).filter(a=>a not in (none,""))
  let author=if named and names.len()>0{names.join(", ")}else{""}
  let font-choice=g("font_style",d:"serif12")
  let fs=12pt
  let lead=fs * .725
  let single=fs * .15
  let font=if font-choice=="sans12"{("Arial",)+latin-sans}else{latin-serif}
  let next()=pagebreak(weak:true)
  let phase=state("uab-phase",0)
  let marker=metadata("uab-blank")
  let blank-page()={
    let blank=query(metadata.where(value:"uab-blank")).any(m=>m.location().page()==here().page())
    let used=query(metadata.where(value:"uab-used")).any(m=>m.location().page()==here().page()) or query(heading.where(level:1)).any(h=>h.location().page()==here().page())
    blank and not used
  }
  let odd()={next();marker;pagebreak(to:"odd",weak:true)}
  let used=metadata("uab-used")
  set document(title:meta.title,author:if author!=""{(author,)}else{()})
  set text(font:font,size:fs,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let printing=g("output-mode",d:"electronic")=="print"
  let degree-kind=g("degree-kind",d:"dissertation")
  let degree-label=if doctor{tr([Tese de Doutoramento],[Doctoral Thesis])}else if degree-kind=="project"{tr([Trabalho de Projeto],[Project Report])}else if degree-kind=="report"{tr([Relatório de Estágio],[Internship Report])}else{tr([Dissertação de Mestrado],[Master’s Dissertation])}
  let cover(outer:false)={
    set text(font:latin-sans,size:14pt,weight:"bold")
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,text(size:16pt,[UNIVERSIDADE ABERTA]))
    v(1.3fr)
    align(center,meta.title)
    v(.6fr)
    if named{align(center,author)}
    v(.7fr)
    align(center,degree-label)
    align(center,g("programme"))
    if has(g("area")){align(center,[#tr([na área de especialização de],[in the specialization of]) #g("area")])}
    v(.8fr)
    if named and not outer{
      align(center,[#tr([Orientação de],[Supervised by]) #g("advisor")])
      if has(g("cosupervisor")){align(center,[#tr([Coorientação de],[Co-supervised by]) #g("cosupervisor")])}
    }
    v(.8fr)
    align(center,g("date"))
  }
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:30mm,bottom:30mm),numbering:none)
  if printing{cover(outer:true);next()}
  cover()
  next()
  set page(numbering:"i",footer-descent:7mm,footer:context{
    if not blank-page(){align(center,text(size:10pt,counter(page).display(if phase.get()==2{"1"}else{"i"})))}
  })
  counter(page).update(2)
  phase.update(1)
  let front-h(c,listed:true)={
    show heading:set text(size:16pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(level:1,outlined:listed,numbering:none,c)
  }
  if named and has(s("copyright")){
    used
    front-h(tr([Condições de utilização],[Conditions of use]),listed:false)
    s("copyright")
    next()
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    used
    front-h(tr([Agradecimentos],[Acknowledgements]),listed:false)
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){parbreak();s("funding")}
    next()
  }
  if named and has(s("dedication")){
    used
    align(bottom+right,block(width:100%,inset:(right:3cm),align(right,s("dedication"))))
    next()
  }
  if named{
    used
    front-h([DECLARAÇÃO DE INTEGRIDADE],listed:false)
    align(center,strong([STATEMENT OF INTEGRITY]))
    v(lead)
    if has(s("declaration")){s("declaration")}else{
      [Declaro ter atuado com integridade na elaboração da presente dissertação/tese. Confirmo que em todo o trabalho conducente à sua elaboração não recorri à prática de plágio ou a qualquer outra forma de falsificação de resultados.]
      parbreak()
      [Mais declaro que tomei conhecimento integral do Regulamento Disciplinar da Universidade Aberta, publicado no Diário da República, 2.ª série, n.º 215, de 6 de novembro de 2013.]
      v(lead)
      text(lang:"en",[I hereby declare having conducted my thesis with integrity. I confirm that I have not used plagiarism or any form of falsification of results in the process of the thesis elaboration.])
      parbreak()
      text(lang:"en",[I further declare that I have fully acknowledged Disciplinary Regulations of the Universidade Aberta (regulation published in the official journal Diário da República, 2.ª série, N.º 215, de 6 de novembro de 2013).])
      v(lead)
      [Universidade Aberta, #g("signature-date")]
      parbreak()
      [Nome completo/Full name: #author]
      parbreak()
      [Assinatura/Signature:]
      v(14mm)
      align(center,line(length:70%))
      align(center,text(size:10pt,[manuscrita ou digital / handwritten or digital]))
      v(8mm)
      text(size:10pt,[Imp 12-26_A00])
    }
    next()
  }
  let summary(body,english,keys)=if has(body){
    used
    if has(if en==english{meta.title}else{g("translated_title")}){align(center,strong(if en==english{meta.title}else{g("translated_title")}))}
    front-h(if english{[Abstract]}else{[Resumo]},listed:false)
    text(lang:if english{"en"}else{"pt"},region:if english{"GB"}else{"PT"},body)
    if has(keys){parbreak();[#strong(if english{[Keywords:]}else{[Palavras-chave:]}) #keys]}
    next()
  }
  summary(if en{s("abstract-pt")}else if has(s("abstract")){s("abstract")}else{s("abstract-pt")},false,if en{g("keywords_pt")}else{meta.keywords_list.join("; ")})
  summary(if en{s("abstract")}else{s("abstract-en")},true,if en{meta.keywords_list.join("; ")}else{g("keywords_en")})
  if has(s("abstract-extended")){used;front-h([Resumo alargado],listed:false);s("abstract-extended");next()}
  context if query(heading.where(outlined:true)).len()>0{
    used
    front-h(tr([Índice],[Contents]),listed:false)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    outline(title:none,depth:3)
    next()
  }
  let listing(title,target)=context if query(target).len()>0{
    used
    front-h(title,listed:false)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    outline(title:none,target:target)
    next()
  }
  listing(tr([Índice de tabelas e quadros],[List of Tables]),figure.where(kind:table).or(figure.where(kind:"quadro")))
  listing(tr([Índice de figuras],[List of Figures]),figure.where(kind:image))
  if has(s("abbreviations")){used;front-h(tr([Lista de abreviaturas, siglas e acrónimos],[Glossary of abbreviations]),listed:false);s("abbreviations");next()}
  if has(s("symbols")){used;front-h(tr([Glossário de símbolos],[Glossary of symbols]),listed:false);s("symbols");next()}
  if printing{odd()}
  phase.update(2)
  set page(numbering:"1",header:context if not blank-page() and has(g("short-title")){text(size:10pt,g("short-title"))})
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:"1.1",supplement:tr([Secção],[Section]))
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead+fs,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(size:16pt,weight:"bold")
  show heading.where(level:1):set block(above:0pt,below:lead,sticky:true)
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:lead)
  let quadros=figure.where(kind:table)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]))
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Chart]))
  show figure.where(kind:"quadro"):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,if c.position==bottom{c.body}else{c}))
  show figure.where(kind:image):f=>{
    if f.caption!=none{
      context block(width:100%,sticky:true,align(center,[#f.supplement: #f.caption.counter.display(f.numbering):]))
    }
    f
  }
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:.4cm,leading:single,spacing:single)
  set math.equation(numbering:"(1)",supplement:tr([Equação],[Equation]))
  let groups(body)={
    let out=()
    let header=none
    let content=()
    let markers=()
    let top(e)=e.func()==heading and e.fields().at("depth",default:e.fields().at("level",default:1))==1
    let blank(e)=e in ([],[ ]) or e.func()==parbreak
    for e in body.at("children",default:(body,)){
      if top(e){
        let k=content.enumerate().filter(q=>not blank(q.last())).last(default:none)
        let lead-in=if k!=none and k.last().func()==(context []).func(){content.slice(k.first())}else{()}
        if lead-in.len()>0{content=content.slice(0,k.first())}
        if header!=none or content.any(x=>not blank(x)){out.push((header,markers,content))}
        header=e
        markers=lead-in
        content=()
      }else{content.push(e)}
    }
    if header!=none or content.len()>0{out.push((header,markers,content))}
    out
  }
  let prose(c) = {
    set par(spacing: lead + 8pt)
    c
  }
  for (i,(h,markers,body)) in groups(s("body")).enumerate(){
    if h!=none{
      if i>0{next()}
      used
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(quadros).update(0)

      markers.join()
      h
    }else{used}
    prose(body.join())
  }

  if has(s("bibliography")) or has(s("bib_manual")){
    if printing{odd()}else{next()}
    used
    front-h(tr([Bibliografia],[Bibliography]))
    render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:single,hanging-indent:.7cm)
  }
  let appendix(key,name)=if has(s(key)){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#name #numbering("I",ns.pos().first())]}else{numbering("I.1",..ns.pos())},supplement:name)
    set figure(numbering:n=>[#numbering("I",counter(heading).get().first()).#n])
    show heading.where(level:1):h=>block(width:100%,height:100%,align(center+horizon,{
      context strong([#counter(heading).display(h.numbering) #h.body])
    }))
    for (i,(h,markers,body)) in groups(s(key)).enumerate(){
      if i>0{next()}
      if h!=none{
        used
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:"quadro")).update(0)
        markers.join()
        h
        if printing{odd()}else{next()}
        used
        prose(body.join())
      }else{used;prose(body.join())}
    }
  }
  appendix("annex",tr([Anexo],[Annex]))
  appendix("appendix",tr([Apêndice],[Appendix]))
}
