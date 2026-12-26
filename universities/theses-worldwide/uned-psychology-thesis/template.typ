#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let vmeta(k,d:"")={
    let x=meta.at(k,default:d)
    if x in (none,""){d}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let degree=vmeta("degree",d:"doctoral")
  let doctor=degree=="doctoral"
  let master=degree=="master"
  let bachelor=degree=="bachelor"
  let compact=doctor and vmeta("page_format",d:"a4")=="compact"
  let title=meta.title
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(", ")}else{""}
  let mail=if named{vmeta("email",d:meta.authors.first(default:(:)).at("email",default:""))}else{""}
  let advisor=if named{vmeta("advisor")}else{""}
  let coadvisor=if named{vmeta("coadvisor")}else{""}
  let tutor=if named{vmeta("tutor")}else{""}
  let program=vmeta("program",d:if doctor{"Psicología"}else if master{"Máster Universitario en Psicología General Sanitaria"}else{"Grado en Psicología"})
  let date=vmeta("date")
  let width=if compact{170mm}else{210mm}
  let height=if compact{240mm}else{297mm}
  let trim=if compact{.81}else{1}
  let body-size=if doctor{if compact{11pt}else{11.4pt}}else{12pt}
  let pitch=if doctor{if compact{13.75pt}else{20pt}}else{20.7pt}
  let leading=pitch - body-size
  let margins=if compact{(inside:16mm,outside:34mm,top:38mm,bottom:25mm)}else if doctor{(inside:25mm,outside:15mm,top:28.5mm,bottom:25mm)}else{1in}
  let family=if doctor{latin-sans}else{latin-serif}
  let nxt()=pagebreak(weak:true)
  let center-line(c,size:12pt,bold:false,gap:4pt)={
    set par(justify:false,leading:gap,spacing:gap,first-line-indent:0pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  }
  let art(k,w)={
    if has(k){
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      block(width:w,s(k))
    }
  }
  let folio-right(fmt:"1")=context align(right,text(size:if doctor{10pt}else{12pt},counter(page).display(fmt)))
  let outer-folio(fmt:"1")=context {
    let n=counter(page).display(fmt)
    align(if calc.odd(here().page()){right}else{left},text(size:10pt,n))
  }
  set document(title:title,author:names)
  set page(width:width,height:height,margin:margins,numbering:none,header:none,footer:none)
  set text(font:family,size:body-size,lang:"es",region:"ES",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:(amount:if doctor{if compact{20pt}else{0pt}}else{.5in},all:true))
  show link:set text(fill:black)
  if doctor{
    set page(margin:(top:12mm*trim,bottom:16mm*trim,x:25mm*trim),numbering:none,header:none,footer:none)
    set text(font:latin-sans,size:16pt*trim,weight:"bold")
    set par(leading:3pt*trim,spacing:3pt*trim,first-line-indent:0pt,justify:false)
    if has("university-logo") or has("doctoral-school-logo"){
      align(right,grid(columns:(24mm*trim,24mm*trim),column-gutter:2mm*trim,align:center+horizon,art("university-logo",24mm*trim),art("doctoral-school-logo",24mm*trim)))
    }else{v(24mm*trim)}
    v(8mm*trim)
    center-line([TESIS DOCTORAL],size:36pt*trim,bold:true)
    v(4mm*trim)
    if date!=""{center-line(date,size:18pt*trim,bold:true)}
    v(4mm*trim)
    if has("cover-emblem"){align(center,art("cover-emblem",77mm*trim))}else{v(77mm*trim)}
    v(1fr)
    center-line(upper(title),size:24pt*trim,bold:true)
    if author!=""{v(3mm*trim);center-line(upper(author),size:20pt*trim,bold:true)}
    v(1fr)
    block(width:100%,inset:(left:17mm*trim),{
      set align(left)
      text(size:20pt*trim,weight:"bold",[PROGRAMA DE DOCTORADO EN #upper(program)])
      if advisor!=""{parbreak();text(size:16pt*trim,weight:"bold",upper(advisor))}
      if coadvisor!=""{parbreak();text(size:16pt*trim,weight:"bold",upper(coadvisor))}
      if tutor!=""{parbreak();text(size:16pt*trim,weight:"bold",upper(tutor))}
      if vmeta("institution")!=""{parbreak();text(size:13pt*trim,vmeta("institution"))}
    })
    v(3mm*trim)
    nxt()
  } else if bachelor{
    // Student APA title page, modeled on the faculty's recent deposited thesis.
    set page(margin:1in,numbering:"1",header:folio-right(),footer:none,header-ascent:35%)
    counter(page).update(1)
    if has("university-logo") or has("faculty-logo"){
      place(top+center,grid(columns:(35mm,35mm),column-gutter:4mm,align:center+horizon,art("university-logo",35mm),art("faculty-logo",35mm)))
    }
    if has("cover-emblem"){place(center+horizon,art("cover-emblem",105mm))}
    v(89mm)
    center-line(title,bold:true,gap:8.7pt)
    v(20.7pt)
    if author!=""{center-line(author,gap:8.7pt);v(20.7pt)}
    center-line([#program, Universidad Nacional de Educación a Distancia (UNED)],gap:8.7pt)
    center-line([62014260: Trabajo de Fin de Grado],gap:8.7pt)
    if mail!=""{center-line(mail,gap:8.7pt)}
    if advisor!=""{v(20.7pt);center-line(advisor,gap:8.7pt)}
    if date!=""{v(20.7pt);center-line(date,gap:8.7pt)}
    nxt()
  }else{
    set page(margin:1in,numbering:none,header:none,footer:none)
    v(14mm)
    if has("university-logo") or has("faculty-logo"){align(center,grid(columns:(40mm,40mm),column-gutter:12mm,align:center+horizon,art("university-logo",40mm),art("faculty-logo",40mm)))}else{v(30mm)}
    v(29mm)
    center-line(title,size:18pt,bold:true)
    v(20mm)
    center-line([TRABAJO FIN DE MÁSTER],bold:true)
    v(10pt)
    center-line(upper(program))
    v(10pt)
    center-line([FACULTAD DE PSICOLOGÍA])
    v(16pt)
    if author!=""{center-line([Alumno/a: #author]);v(10pt)}
    if mail!=""{center-line(mail);v(10pt)}
    if advisor!=""{center-line([Tutor/a: #advisor]);v(16pt)}
    center-line([Universidad Nacional de Educación a Distancia (UNED)],bold:true)
    if date!=""{center-line([Curso #date],bold:true)}
    nxt()
  }
  // The signed declaration in the virtual course is supplied by the candidate; never simulated.
  if named and has("declaration"){
    set page(margin:margins,numbering:none,header:none,footer:none)
    set par(first-line-indent:0pt)
    center-line([DECLARACIÓN JURADA DE AUTORÍA],bold:true)
    v(leading)
    s("declaration")
    nxt()
  }
  set text(font:family,size:body-size)
  set par(leading:leading,spacing:leading,justify:false,first-line-indent:(amount:if doctor{if compact{20pt}else{0pt}}else{.5in},all:true))
  set heading(numbering:none)
  show heading:set text(size:body-size,weight:"bold")
  let display-heading = if doctor{heading}else{heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3))}
  show display-heading:set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
  show display-heading:set block(above:leading,below:leading,sticky:true)
  let unnum(c,outlined:false)=heading(level:1,numbering:none,outlined:outlined,c)
  let front(c,outlined:false)=align(center,unnum(c,outlined:outlined))
  set page(width:width,height:height,margin:margins,
    numbering:if doctor{"i"}else if bachelor{"1"}else{none},
    header:if bachelor{folio-right()}else{none},
    footer:if doctor{outer-folio(fmt:"i")}else{none},
    header-ascent:35%,footer-descent:if compact{42%}else{18%})
  if not bachelor{counter(page).update(1)}
  if named and has("dedication"){
    v(1fr)
    align(right,s("dedication"))
    v(1fr)
    nxt()
  }
  if named and has("acknowledgements"){front([Agradecimientos],outlined:doctor);s("acknowledgements");nxt()}
  if named and has("funding"){front([Financiación],outlined:doctor);s("funding");nxt()}
  let abs(k,c,kw,lab,language:"es")={
    if has(k){
      front(c,outlined:doctor or master)
      set text(lang:language)
      set par(first-line-indent:0pt)
      s(k)
      if kw!=""{parbreak();emph(lab);h(.3em);kw}
    }
  }
  if master or doctor or vmeta("show_toc",d:"no")=="yes" {
    context if query(heading.where(outlined:true)).len()>0{
      front(if doctor{[Índice General]}else{[Índice]})
      outline(title:none,depth:4,indent:auto)
      nxt()
    }
  }
  if doctor{
    context for (selector,c) in ((figure.where(kind:table),[Lista de Tablas]),(figure.where(kind:image),[Lista de Figuras])){
      if query(selector).len()>0{front(c);outline(title:none,target:selector);nxt()}
    }
    if has("symbols"){front([Lista de Símbolos, Abreviaturas y Acrónimos]);s("symbols");nxt()}
  }
  set page(width:width,height:height,margin:margins,
    numbering:if doctor{"i"}else{"1"},
    header:if bachelor{folio-right()}else{none},
    footer:if doctor{outer-folio(fmt:"i")}else if master{folio-right()}else{none},
    header-ascent:35%,footer-descent:if compact{42%}else{18%})
  if master{counter(page).update(1)}
  abs("abstract",[Resumen],meta.keywords_list.join("; "),[Palabras clave:])
  if has("abstract") and doctor{nxt()}else if has("abstract") and has("abstract-en"){v(leading)}
  abs("abstract-en",[Abstract],vmeta("keywords_en"),[Keywords:],language:"en")
  if has("abstract") or has("abstract-en"){nxt()}
  set page(width:width,height:height,margin:margins,numbering:"1",
    header:if bachelor{folio-right()}else{none},
    footer:if doctor{outer-folio()}else if master{folio-right()}else{none},
    header-ascent:35%,footer-descent:if compact{42%}else{18%})
  if doctor{counter(page).update(1)}
  // APA headings have no displayed numbering in the two psychology taught-degree formats.
  set heading(numbering:if doctor{"1.1"}else{none},supplement:[Sección])
  show ref:r=>{
    if r.element!=none and r.element.func()==heading and r.element.numbering==none{
      link(r.target,r.element.body)
    }else{r}
  }
  show heading.where(level:1):h=>{
    if doctor{
      nxt()
      block(above:leading,below:leading+if compact{10pt}else{8pt},sticky:true,text(size:if compact{14pt}else{20pt},weight:"bold",h))
    }else{block(width:100%,above:leading,below:leading,sticky:true,align(center,strong(h.body)))}
  }
  show heading.where(level:2):h=>if doctor{block(above:leading,below:leading,sticky:true,text(size:if compact{12pt}else{15pt},weight:"bold",h))}else{block(above:leading,below:leading,sticky:true,strong(h.body))}
  show heading.where(level:3):h=>if doctor{block(above:leading,below:leading,sticky:true,text(size:body-size,weight:"bold",h))}else{block(above:leading,below:leading,sticky:true,emph(strong(h.body)))}
  show heading.where(level:4):h=>if doctor{block(above:leading,below:leading,sticky:true,emph(h))}else{strong[#h.body.] + [ ]}
  show heading.where(level:5):h=>if doctor{h}else{emph(strong[#h.body.]) + [ ]}
  set table(align:left+top)
  show table.cell:set text(size:if master{10pt}else{body-size})
  show table.cell:set par(first-line-indent:0pt)
  set figure(numbering:"1",gap:leading)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if master{10pt}else{body-size})
  show figure.caption:set par(first-line-indent:0pt,leading:if master{5pt}else{leading},spacing:leading,justify:false)
  show figure.caption:cap=>context {
    if cap.kind==image or cap.kind==table{
      block(width:100%,sticky:true,align(left,{
        strong([#cap.supplement #cap.counter.display(cap.numbering)])
        linebreak()
        emph(cap.body)
      }))
    }else{cap}
  }
  show figure:set block(above:leading,below:leading)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt)
  set footnote.entry(clearance:pitch)
  if doctor {
    set par(spacing: if compact { leading } else { leading + pitch / 2 })
    s("body")
  } else { oni-run-in-headings(s("body")) }
  if has("conclusions"){
    unnum([Conclusiones],outlined:true)
    s("conclusions")
  }
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    nxt()
    front(if doctor{[Bibliografía]}else{[Referencias Bibliográficas]},outlined:true)
    render-bib(s("bibliography"),size:body-size,leading:if master{2pt}else{leading},entry-spacing:if master{2pt}else{leading},hanging-indent:.5in)
  }
  if has("appendix"){
    nxt()
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Anexo])
    show heading.where(level:1):h=>{
      nxt()
      align(center,strong([Anexo #numbering("A",counter(heading).at(h.location()).first())]))
      align(center,strong(h.body))
    }
    if doctor{s("appendix")}else{oni-run-in-headings(s("appendix"))}
  }
  if has("reflection"){
    nxt()
    front([Reflexión Final sobre el TFM],outlined:true)
    s("reflection")
  }
}
