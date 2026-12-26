#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = {
    let v = meta.at(k,default:d)
    if v in (none,"") { d } else { v }
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let named=not meta.is_blind
  let names=if named {meta.authors.map(a=>a.name)} else {()}
  let name=if named and names.len()>0 {names.join(", ")} else {""}
  let degree=g("degree",d:"master")
  let phd=degree=="doctoral"
  let kind=if phd {"Tesis Doctoral"} else if degree=="bachelor" {"Trabajo Fin de Grado"} else {"Trabajo Fin de Máster"}
  let supervisor=if phd {"Director"} else {"Tutor"}
  let adv=if named {g("advisor")} else {""}
  let date=str(g("year"))
  let city=if date!="" {"Sevilla, "+date} else {""}
  let size=if phd {10pt} else {11pt}
  let lead=if phd {1.95pt} else {1.6pt}
  let pitch=size+lead
  let new()=pagebreak(weak:true)
  let section=state("etsi-section","")
  let front=state("etsi-front",true)
  let chapter-title=state("etsi-heading",[])
  let sep=if phd {"."} else {"–"}
  let num(n)={let c=section.get();if c=="" {str(n)} else {[#c#sep#n]}}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(top:25mm,bottom:25mm,x:25mm),numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:size,lang:"es",region:"ES",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  show link:set text(fill:black)
  let cl(c,sz:12pt,wt:"regular")={
    set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
    align(center,text(size:sz,weight:wt,c))
  }
  let art(k,w)={
    if has(k) {
      show figure:set figure(outlined:false,numbering:none)
      show figure:f=>f.body
      block(width:w,s(k))
    }
  }
  let fr-group(c,sz:15pt)={
    set par(leading:4pt,spacing:4pt,justify:false)
    text(size:sz,c)
  }
  let dept=g("department")
  let program=g("program")
  // Independent cover layout. Only author-supplied authorized graphics are used.
  {
    set par(leading:5pt,spacing:5pt,justify:false)
    let maroon=rgb("#5c1916")
    place(top+left,dx:-25mm,dy:-25mm,rect(width:34mm,height:297mm,fill:maroon,stroke:none))
    if phd {
      place(top+left,dx:9mm,dy:-25mm,rect(width:168mm,height:297mm,fill:rgb("#831e11"),stroke:none))
      set text(fill:white)
      pad(left:18mm,right:5mm,{
        v(26mm)
        fr-group(kind,sz:21pt)
        if program!="" {fr-group(program,sz:19pt)}
        v(18mm)
        fr-group(meta.title,sz:19pt)
        if has("cover-art"){v(8mm);art("cover-art",100mm)}
        v(1fr)
        if named and name!="" {fr-group([Autor: #name])}
        if adv!="" {fr-group([Director: #adv])}
        v(8mm)
        if dept!="" {fr-group(dept,sz:13pt)}
        fr-group([Escuela Técnica Superior de Ingeniería],sz:13pt)
        fr-group([Universidad de Sevilla],sz:13pt)
        if date!="" {fr-group(city,sz:11pt)}
        if has("cover-logo"){art("cover-logo",30mm)}
        v(10mm)
      })
    } else {
      pad(left:17mm,right:4mm,{
        fr-group(kind,sz:21pt)
        if program!="" {fr-group(program,sz:21pt)}
        v(65mm)
        fr-group(meta.title,sz:21pt)
        v(12mm)
        let rows=if named {(( [Autor:],name),( [Tutor:],adv )).filter(x=>x.at(1) not in (none,"",[]))} else {()}
        if rows.len()>0 {grid(columns:(auto,1fr),align:left+top,column-gutter:3mm,row-gutter:4pt,..rows.flatten().map(x=>text(size:15pt,x)))}
        v(12mm)
      })
      block(width:185mm,fill:maroon,inset:10pt,{
        set text(fill:white)
        grid(columns:(30mm,1fr,22mm),gutter:2mm,align:center+horizon,
          if has("cover-art"){art("cover-art",30mm)},
          {if dept!="" {cl(dept,sz:14pt,wt:"bold")}
          cl([Escuela Técnica Superior de Ingeniería],sz:14pt,wt:"bold")
          cl([Universidad de Sevilla],sz:14pt,wt:"bold")
          if city!="" {cl(city,sz:11pt)}},
          if has("school-logo"){art("school-logo",22mm)})
      })
      if has("cover-logo"){align(center,art("cover-logo",24mm))}
      v(4mm)
    }
    new()
    box(height:1pt)
    new()
  }
  // The outer cover and its reverse are present in the official duplex specimens.
  set page(margin:(inside:if phd {47.4mm}else{25mm},outside:if phd{38.6mm}else{20mm},top:if phd{47mm}else{20mm},bottom:if phd{42mm}else{18mm}),numbering:if phd{none}else{"i"},header:none,footer:if phd{none}else{context if calc.odd(here().page()){align(center,counter(page).display("i"))}},footer-descent:if phd{8%}else{12%})
  if not phd{counter(page).update(3)}
  cl(kind,sz:14.5pt)
  if program!="" {cl(program,sz:14.5pt)}
  v(if phd {23mm}else{26mm})
  cl(meta.title,sz:if phd{14.5pt}else{21pt},wt:"bold")
  v(16mm)
  if named {
    cl([Autor:],sz:12pt)
    if name!="" {cl(name,sz:12pt)}
    v(13mm)
    cl(supervisor+":",sz:12pt)
    if adv!="" {cl(adv,sz:12pt)}
    if g("advisor_role")!="" {cl(g("advisor_role"),sz:12pt)}
    if g("academic_tutor")!="" {cl([Tutor ponente: #g("academic_tutor")],sz:12pt)}
  }
  v(if phd {25mm}else{21mm})
  if dept!=""{cl(dept,sz:14pt,wt:"bold")}
  cl([Escuela Técnica Superior de Ingeniería],sz:14pt,wt:"bold")
  cl([Universidad de Sevilla],sz:14pt,wt:"bold")
  if date!=""{cl(if phd{date}else{city},sz:11pt)}
  let odd()=pagebreak(to:"odd",weak:true)
  odd()
  if named {
    // Blank fields are left unsigned and ungraded until the author supplies the official values.
    [#kind: #meta.title]
    v(14mm)
    grid(columns:(auto,1fr),column-gutter:4mm,row-gutter:6pt,align:left+top,[Autor:],name,[#supervisor:],adv)
    v(12mm)
    if has("approval"){s("approval")} else {
      if phd {[El tribunal nombrado para juzgar la Tesis arriba indicada, compuesto por los siguientes doctores:]}else{[El tribunal nombrado para juzgar el Proyecto arriba indicado, compuesto por los siguientes miembros:]}
      for (role,key) in (([Presidente:],"chair"),([Vocales:],"members"),([Secretario:],"secretary")) {
        v(10mm)
        grid(columns:(24mm,1fr),column-gutter:2mm,align:left+top,role,g(key))
      }
      v(12mm)
      [Acuerdan otorgarle la calificación de: #g("grade")]
      v(1fr)
      if date!=""{align(right,city)}
      v(12mm)
      align(right,[El Secretario del Tribunal])
    }
    odd()
  }
  if phd {counter(page).update(1)}
  let roman=if phd {"I"}else{"i"}
  let header-label=state("etsi-header",[])
  let chapter-break()={
    new()
    metadata("etsi-blank")
    odd()
  }
  let blank-page()={
    let p=here().page()
    let marked=query(metadata.where(value:"etsi-blank")).any(m=>m.location().page()==p)
    let titled=query(heading.where(level:1)).any(h=>h.location().page()==p)
    let body-start=query(metadata.where(value:"etsi-body-start")).any(m=>m.location().page()==p)
    marked and not titled and not body-start
  }
  let folio(fmt)=context if not blank-page(){align(center,counter(page).display(fmt))}
  set page(numbering:roman,header:none,footer:folio(roman),footer-descent:if phd{8%}else{12%})
  set heading(numbering:none)
  show heading:set text(font:latin-sans,size:if phd{19pt}else{24pt},weight:"bold")
  show heading:set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show heading:set block(above:0pt,below:pitch,sticky:true)
  let ruled(h,pre:0pt,after:15mm)={
    v(pre)
    align(right,h)
    line(length:100%,stroke:.6pt)
    v(after)
  }
  let title(t,listed:true)={
    header-label.update(t)
    ruled(heading(numbering:none,level:1,outlined:listed,t),pre:if phd{30mm}else{14mm},after:if phd{19mm}else{12mm})
  }
  let part(k,t,listed:true)={
    if has(k){title(t,listed:listed);s(k);chapter-break()}
  }
  if named and has("dedication"){align(right,s("dedication"));chapter-break()}
  if named{part("acknowledgements",[Agradecimientos])}
  if has("abstract"){
    title([Resumen])
    s("abstract")
    if meta.keywords_list.len()>0 {parbreak();[*Palabras clave:* #meta.keywords_list.join("; ")]}
    chapter-break()
  }
  if has("abstract-en"){
    title([Abstract])
    s("abstract-en")
    if meta.keywords_en_list.len()>0 {parbreak();[*Keywords:* #meta.keywords_en_list.join("; ")]}
    chapter-break()
  }
  context if query(heading.where(outlined:true)).len()>0 {
    if phd {
      title([Índice Abreviado],listed:false)
      outline(title:none,depth:2)
      chapter-break()
    }
    title([Índice],listed:false)
    outline(title:none,depth:4)
    chapter-break()
  }
  let lists()=context for (target,label) in ((figure.where(kind:table),[Índice de Tablas]),(figure.where(kind:image),[Índice de Figuras])) {
    if query(target).any(h=>h.outlined) {
      title(label)
      outline(title:none,target:target)
      chapter-break()
    }
  }
  if not phd{lists()}
  part("symbols",[Notación])
  front.update(false)
  set page(numbering:"1",footer:context if not blank-page() and (chapter-title.get()==[] or query(heading.where(level:1)).any(h=>h.location().page()==here().page())){align(center,counter(page).display("1"))},footer-descent:if phd{8%}else{12%},header:context {
    if chapter-title.get()!=[] and not blank-page() and not query(heading.where(level:1)).any(h=>h.location().page()==here().page()){
      set text(size:if phd{9pt}else{10pt})
      if calc.odd(here().page()){
        grid(columns:(1fr,auto),align:(left,right),meta.title,counter(page).display("1"))
      }else{
        grid(columns:(auto,1fr),align:(left,right),counter(page).display("1"),chapter-title.get())
      }
      line(length:100%,stroke:.4pt)
    }
  })
  counter(page).update(1)
  counter(heading).update(0)
  set par(leading:lead,spacing:if phd{lead}else{lead+6pt},justify:true,first-line-indent:if phd{10pt}else{0pt})
  set heading(numbering:"1.1")
  show heading.where(level:1):set text(font:latin-sans,size:24pt,weight:"bold")
  show heading.where(level:2):set text(font:latin-sans,size:if phd{13pt}else{12pt},weight:"bold")
  show heading.where(level:3):set text(font:latin-sans,size:if phd{10pt}else{12pt},weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(font:latin-sans,size:size,weight:"bold")
  show heading.where(level:2):set block(above:pitch,below:pitch,sticky:true)
  show heading.where(level:3):set block(above:pitch,below:pitch,sticky:true)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:pitch,below:pitch,sticky:true)
  set figure(numbering:num,gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:size)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:pitch,below:pitch)
  set table(align:left+top)
  set math.equation(numbering:n=>[(#num(n))],supplement:[Ecuación],number-align:right)
  show footnote.entry:set text(size:if phd{8pt}else{8pt})
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set footnote.entry(clearance:pitch)
  let start(h,appendix:false)={
    chapter-break()
    chapter-title.update(h.body)
    if h.numbering!=none{
      let n=counter(heading).at(h.location()).first()
      section.update(if appendix{numbering("A",n)}else{str(n)})
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    ruled(if phd{h}else{upper(h)},pre:if phd{33mm}else{14mm},after:if phd{39mm}else{35mm})
  }
  {
    metadata("etsi-body-start")
    show heading.where(level:1):start
    s("body")
  }
  if not phd and has("bibliography"){
    chapter-break()
    title([Referencias])
    render-bib(s("bibliography"),size:size,leading:lead,hanging-indent:1.3em)
  }
  if has("appendix"){{
    counter(heading).update(0)
    section.update("A")
    set heading(numbering:(..ns)=>{let a=ns.pos();if a.len()==1{[#if phd{[Apéndice]}else{[Anexo]} #numbering("A",a.first())]}else{numbering("A.1",..a)}},supplement:if phd{[Apéndice]}else{[Anexo]})
    show heading.where(level:1):h=>start(h,appendix:true)
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){a}else{heading(level:1)[Anexo];a}
  }}
  if phd{
    chapter-break()
    lists()
    if has("bibliography"){
      title([Bibliografía])
      render-bib(s("bibliography"),size:size,leading:lead,hanging-indent:1.3em)
    }
  }
  if has("index"){chapter-break();title([Índice de Conceptos]);s("index")}
  if has("glossary"){chapter-break();title([Glosario]);s("glossary")}
}
