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
  let fs=if font-choice=="serif12"{12pt}else{11pt}
  let lead=fs * .725
  let single=fs * .15
  let font=if font-choice=="sans11"{("Arial",)+latin-sans}else{latin-serif}
  let next()=pagebreak(weak:true)
  let phase=state("iscte-phase",0)
  let marker=metadata("iscte-blank")
  let blank-page()={
    let blank=query(metadata.where(value:"iscte-blank")).any(m=>m.location().page()==here().page())
    let used=query(metadata.where(value:"iscte-used")).any(m=>m.location().page()==here().page()) or query(heading.where(level:1)).any(h=>h.location().page()==here().page())
    blank and not used
  }
  let odd()={next();marker;pagebreak(to:"odd",weak:true)}
  let used=metadata("iscte-used")
  set document(title:meta.title,author:if author!=""{(author,)}else{()})
  set text(font:font,size:fs,lang:tr("pt","en"),region:tr("PT","GB"),top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:.7cm)
  set page(paper:"a4",margin:21.3mm,numbering:none)
  let cover(sub:false)={
    set text(font:latin-serif,size:14pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    if has(g("partner-institution")){grid(columns:(1fr,1fr),align:(left+top,right+top),column-gutter:12pt,text(size:16pt,[Iscte – Instituto Universitário de Lisboa]),text(size:14pt,g("partner-institution")))}else{text(size:16pt,[Iscte – Instituto Universitário de Lisboa])}
    place(top+left,dy:124pt,line(length:100%,stroke:1.5pt+rgb("#253b80")))
    v(1.6fr)
    if sub and has(g("school")){g("school");v(.42fr)}
    meta.title
    v(.9fr)
    if named{author}
    v(.65fr)
    [#if doctor{tr([Doutoramento em],[PhD in])}else{tr([Mestrado em],[Master in])} #g("programme")]
    v(.65fr)
    if named{
      if sub and doctor and g("stage",d:"defense")=="final"{
        tr([Júri:],[Examination committee:])
        for m in g("committee").split(";").filter(x=>x!=""){parbreak();m}
      }else{
        tr([Orientador(a):],[Supervisor:])
        parbreak()
        g("advisor")
        if has(g("cosupervisor")){
          v(.5fr)
          tr([Co-Orientador(a):],[Co-supervisor:])
          parbreak()
          g("cosupervisor")
        }
      }
    }
    v(1.1fr)
    g("date")
    v(16mm)
  }
  cover()
  next()
  if doctor or has(g("school")) or has(g("partner-institution")){cover(sub:true);next()}
  // The body begins on a recto; the dedication is counted but unprinted.
  set page(margin:25mm,numbering:"i",footer-descent:5mm,footer:context{
    if phase.get()>0 and not blank-page(){
      align(if calc.odd(counter(page).get().first()){right}else{left},text(size:10pt,counter(page).display(if phase.get()==1{"i"}else{"1"})))
    }
  })
  pagebreak(to:"odd",weak:true)
  counter(page).update(1)
  let front-h(c,listed:true)={
    show heading:set text(size:16pt,weight:"bold")
    show heading:set align(center)
    show heading:set block(above:0pt,below:lead,sticky:true)
    heading(level:1,outlined:listed,numbering:none,c)
  }
  if named and has(s("dedication")){
    used
    align(center+horizon,s("dedication"))
    odd()
  }
  phase.update(1)
  if named and (has(s("acknowledgements")) or has(s("funding"))){
    used
    front-h(tr([Agradecimento],[Acknowledgements]))
    if has(s("acknowledgements")){s("acknowledgements")}
    if has(s("funding")){parbreak();s("funding")}
    odd()
  }
  let summary(body,english,keys)=if has(body){
    used
    front-h(if english{[Abstract]}else{[Resumo]})
    text(lang:if english{"en"}else{"pt"},region:if english{"GB"}else{"PT"},body)
    if has(keys){parbreak();[#strong(if english{[Keywords:]}else{[Palavras-chave:]}) #keys]}
    if has(g("classification")){parbreak();g("classification")}
    odd()
  }
  summary(if en{s("abstract-pt")}else if has(s("abstract")){s("abstract")}else{s("abstract-pt")},false,if en{g("keywords_pt")}else{meta.keywords_list.join("; ")})
  summary(if en{s("abstract")}else{s("abstract-en")},true,if en{meta.keywords_list.join("; ")}else{g("keywords_en")})
  context if query(heading.where(outlined:true)).len()>0{
    used
    front-h(tr([Índice],[Contents]),listed:false)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    outline(title:none,depth:3)
    odd()
  }
  let listing(title,target)=context if query(target).len()>0{
    used
    front-h(title,listed:false)
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    outline(title:none,target:target)
    odd()
  }
  listing(tr([Índice de quadros],[List of Tables]),figure.where(kind:table).or(figure.where(kind:"quadro")))
  listing(tr([Índice de figuras],[List of Figures]),figure.where(kind:image))
  if has(s("abbreviations")){used;front-h(tr([Glossário de siglas],[Glossary of abbreviations]),listed:false);s("abbreviations");odd()}
  if has(s("symbols")){used;front-h(tr([Glossário de símbolos],[Glossary of symbols]),listed:false);s("symbols");odd()}
  phase.update(2)
  set page(numbering:"1",header:context if not blank-page() and has(g("short-title")){text(size:10pt,g("short-title"))})
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:"1.1.",supplement:tr([Secção],[Section]))
  show heading:set text(size:fs,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:lead+fs,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set text(size:18pt,weight:"bold")
  show heading.where(level:1):set block(above:0pt,below:lead+fs,sticky:true)
  show heading.where(level:1):h=>{
    if h.numbering!=none{
      context text(size:12pt,weight:"regular",[#tr([CAPÍTULO],[CHAPTER]) #counter(heading).display("1")])
      linebreak()
    }
    h.body
  }
  show heading.where(level:2):set text(size:14pt,weight:"bold")
  set figure(numbering:n=>[#counter(heading).get().first().#n],gap:lead)
  let quadros=figure.where(kind:table).or(figure.where(kind:"quadro"))
  show figure.where(kind:table):set figure(supplement:tr([Quadro],[Table]),numbering:n=>[#counter(heading).get().first().#counter(quadros).get().first()])
  show figure.where(kind:"quadro"):set figure(supplement:tr([Quadro],[Table]),numbering:n=>[#counter(heading).get().first().#counter(quadros).get().first()])
  show figure.where(kind:"quadro"):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]))
  show figure.where(kind:table):set figure.caption(position:top,separator:[ ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[ ])
  show figure.caption:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(if c.position==top{left}else{center},c))
  show figure:set block(above:lead,below:lead)
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  show footnote.entry:set text(size:fs - 1pt)
  show footnote.entry:set par(first-line-indent:0pt,hanging-indent:.4cm,leading:single,spacing:single)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:tr([Equação],[Equation]))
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
  for (i,(h,markers,body)) in groups(s("body")).enumerate(){
    if h!=none{
      if i>0{odd()}
      used
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(quadros).update(0)
      counter(math.equation).update(0)
      markers.join()
      h
    }else{used}
    body.join()
  }
  if has(s("sources")){odd();used;front-h(tr([Fontes],[Sources]));s("sources")}
  if has(s("bibliography")) or has(s("bib_manual")){
    odd();used
    front-h(tr([Referências Bibliográficas],[Bibliographic References]))
    render-bib(s("bibliography"),size:fs,leading:single,entry-spacing:single,hanging-indent:.7cm)
  }
  if has(s("appendix")){
    odd()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#tr([Anexo],[Annex]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:tr([Anexo],[Annex]))
    show heading.where(level:1):h=>{context [#counter(heading).display(h.numbering) #h.body]}
    set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#n])
    show figure.where(kind:table):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#counter(quadros).get().first()])
    show figure.where(kind:"quadro"):set figure(numbering:n=>[#numbering("A",counter(heading).get().first()).#counter(quadros).get().first()])
    set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
    for (i,(h,markers,body)) in groups(s("appendix")).enumerate(){
      if h!=none{
        if i>0{odd()}
        used
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
      counter(quadros).update(0)
        counter(math.equation).update(0)
        markers.join()
        h
      }else{used}
      body.join()
    }
  }
}
