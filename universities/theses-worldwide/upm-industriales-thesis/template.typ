#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  show: oni-academic-defaults
  let val(k,d:"") = {
    let x=meta.at(k,default:d)
    if x in (none,"") {d} else {x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let degree=val("degree",d:"doctoral")
  let phd=degree=="doctoral"
  let bachelor=degree=="bachelor"
  let title=meta.title
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(", ")}else{""}
  let advisor=if named{val("advisor")}else{""}
  let coadvisor=if named{val("coadvisor")}else{""}
  let schoolname=if phd{val("school",d:"Escuela Técnica Superior de Ingenieros Industriales")}else{"Escuela Técnica Superior de Ingenieros Industriales"}
  let program=val("program",d:if phd{""}else if bachelor{"Ingeniería en Tecnologías Industriales"}else{"Ingeniería Industrial"})
  let date=val("date")
  let kind=if bachelor{"TRABAJO FIN DE GRADO"}else{"TRABAJO FIN DE MASTER"}
  let bodyfont=if phd or val("font_choice",d:"sans")=="serif"{latin-serif}else{latin-sans}
  let sz=if not phd and val("font_choice",d:"sans")=="sans"{11pt}else{12pt}
  let pitch=if phd{18.7pt}else{sz*1.15}
  let lead=pitch - sz
  let next()=pagebreak(weak:true)
  let section=state("upm-section","")
  let chap=state("upm-chapter",[])
  let fmt(n)={let c=section.get();if c==""{str(n)}else{[#c.#n]}}
  let blank-page()={
    let p=here().page()
    let marked=query(metadata.where(value:"upm-blank")).any(x=>x.location().page()==p)
    let headed=query(heading.where(level:1)).any(x=>x.location().page()==p)
    let body=query(metadata.where(value:"upm-body-start")).any(x=>x.location().page()==p)
    let front = query(metadata.where(value:"upm-front-content")).any(x=>x.location().page()==p)
    marked and not headed and not body and not front
  }
  let chapter-break() = {
    if phd {
      next()
      metadata("upm-blank")
      pagebreak(to:"odd",weak:true)
    } else { next() }
  }
  set document(title:title,author:names,keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:none,footer:none,header:none)
  set text(font:bodyfont,size:sz,lang:"es",region:"ES",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:0pt)
  show link:set text(fill:black)
  let cl(c,size:14pt,bold:false)={
    set par(leading:4pt,spacing:4pt,justify:false)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},c))
  }
  let art(k,w)={
    if has(k) {
      set figure(outlined:false,numbering:none)
      show figure: f=>f.body
      block(width:w,s(k))
    }
  }
  if not phd {
    // Native book-cover spread. The decorative dome and marks require the author's authorized asset.
    set page(width:433mm,height:297mm,margin:7mm,header:none,footer:none,numbering:none)
    set text(font:latin-sans)
    set par(leading:3pt,spacing:3pt,justify:false)
    let blue=rgb("#075b95")
    let accent=if bachelor{rgb("#829f4c")}else{rgb("#479cc7")}
    let back=block(width:195mm,height:282mm,fill:gradient.linear(rgb("#1f77a7"),rgb("#064574")),inset:10mm,{
      v(1fr)
      if has("university-logo"){align(center,art("university-logo",45mm))}
      else{cl(text(fill:white,[POLITÉCNICA]),size:20pt,bold:true)}
      v(1fr)
      if has("cover-art"){align(center,art("cover-art",110mm))}
      v(1fr)
      cl(text(fill:white,upper(schoolname)),size:13pt,bold:true)
      cl(text(fill:white,[UNIVERSIDAD POLITÉCNICA DE MADRID]),size:13pt,bold:true)
      cl(text(fill:white,[José Gutiérrez Abascal, 2. 28006 Madrid]),size:11pt)
      cl(text(fill:white,[www.industriales.upm.es]),size:11pt)
      v(4mm)
    })
    let spine=block(width:27mm,height:282mm,inset:3mm,{
      v(1fr)
      align(center,rotate(-90deg,reflow:true,text(fill:blue,size:13pt,weight:"bold",author)))
      v(6mm)
      align(center,rotate(-90deg,reflow:true,box(fill:accent,inset:5pt,text(fill:white,size:12pt,[#if val("project_code")!=""{[#val("project_code") #h(6pt)]} #kind]))))
      v(1fr)
      align(center,rotate(-90deg,reflow:true,text(fill:blue,size:14pt,weight:"bold",[INDUSTRIALES])))
      v(3mm)
    })
    let front=block(width:197mm,height:282mm,{
      block(width:100%,height:171mm,fill:accent,inset:10mm,{
        box(fill:rgb("#575b49"),inset:6pt,text(size:19pt,fill:white,kind))
        v(13mm)
        text(size:29pt,weight:"bold",fill:white,upper(title))
      })
      v(6mm)
      block(width:100%,height:73mm,fill:blue,inset:8mm,{
        set text(fill:white)
        grid(columns:(.95fr,1pt,1.3fr),column-gutter:7mm,align:left+top,
          {text(size:14.5pt,weight:"bold",[#kind PARA LA OBTENCIÓN DEL TÍTULO DE #if bachelor{[GRADUADO EN]}else{[MASTER EN]} #upper(program)])},
          line(start:(0pt,0pt),end:(0pt,46mm),stroke:2pt+rgb("#a0c3dc")),
          {if date!=""{text(size:12pt,upper(date));parbreak()}
            if author!=""{text(size:19pt,weight:"bold",author);parbreak()}
            if advisor!=""{v(7pt);text(size:10pt,weight:"bold",[#if bachelor{[DIRECTOR DEL TRABAJO FIN DE GRADO:]}else{[DIRECTOR DEL TRABAJO FIN DE MASTER:]}]);linebreak();text(size:16pt,weight:"bold",advisor)}
          })
      })
      v(4mm)
      if has("school-logo") or has("university-logo") {
        grid(columns:(1fr,1fr),align:center,art("school-logo",25mm),art("university-logo",25mm))
      }else{cl(text(fill:blue,[INDUSTRIALES · UPM]),size:14pt,bold:true)}
    })
    grid(columns:(195mm,27mm,197mm),column-gutter:0pt,align:left+top,back,spine,front)
    next()
  } else {
    set text(font:("Book Antiqua",) + latin-serif)
    cl([UNIVERSIDAD POLITÉCNICA DE MADRID],size:16pt,bold:true)
    cl(schoolname,size:14pt)
    v(6mm)
    if has("university-logo"){align(center,art("university-logo",42mm))}else{v(42mm)}
    v(8mm)
    cl(text(font:("Century",) + latin-serif,title),size:24pt,bold:true)
    v(24mm)
    cl([TESIS DOCTORAL],size:24pt,bold:true)
    cl([Presentada para optar al título de Doctor por:],size:16pt)
    v(9mm)
    if author!=""{cl(author,size:18pt,bold:true)}
    if val("prior_degree")!=""{cl(val("prior_degree"))}
    v(1fr)
    if date!=""{cl([Madrid, #date])}
    next()
    pagebreak(to:"odd",weak:true)
    grid(columns:(1fr,1fr,2.3fr),column-gutter:4mm,align:center+horizon,
      art("school-logo",28mm),art("university-logo",28mm),
      {cl([UNIVERSIDAD POLITÉCNICA DE MADRID],size:12pt);cl(schoolname,size:12pt)})
    v(18mm)
    if program!=""{cl([Doctorado en #program],size:16pt,bold:true)}
    v(10mm)
    cl(text(font:("Century",) + latin-serif,title),size:24pt,bold:true)
    v(12mm)
    cl([TESIS DOCTORAL],size:24pt,bold:true)
    cl([Presentada para optar al título de Doctor por:],size:16pt)
    v(7mm)
    if author!=""{cl(author,size:18pt,bold:true)}
    if val("prior_degree")!=""{cl(val("prior_degree"))}
    v(10mm)
    if advisor!=""{cl([Bajo la dirección de:],size:12pt);cl(advisor)}
    if coadvisor!=""{cl(coadvisor)}
    v(1fr)
    if date!=""{cl([Madrid, #date])}
    next()
    pagebreak(to:"odd",weak:true)
  }
  set page(paper:"a4",margin:25mm,numbering:if phd{"i"}else{"1"},header:none,footer:context if not blank-page(){align(center,counter(page).display(if phd{"i"}else{"1"}))},footer-descent:15%)
  counter(page).update(1)
  set text(font:bodyfont,size:sz)
  set par(leading:lead,spacing:if phd{lead+6pt}else{lead+pitch},justify:true)
  if phd {
    set text(font:("Century",) + latin-serif)
    set par(leading:lead,spacing:lead+6pt,justify:false)
    grid(columns:(auto,1fr),column-gutter:4mm,row-gutter:6pt,align:left+top,
      [Título:],title,
      ..if author!=""{([Autor:],author)}else{()},
      ..if program!=""{([Programa de Doctorado:],program)}else{()},
    )
    parbreak()
    [Dirección de tesis:]
    if advisor!=""{parbreak();pad(left:12mm,[#advisor #val("advisor_details") (Director)])}
    if coadvisor!=""{parbreak();pad(left:12mm,[#coadvisor #val("coadvisor_details") (Codirector)])}
    v(12mm)
    [*Revisores externos:*]
    v(16mm)
    [*Tribunal de tesis:*]
    v(35mm)
    [*Fecha de defensa:*]
    v(1fr)
    if named and has("funding"){text(size:11pt,s("funding"))}
    chapter-break()
  }
  set heading(numbering:none)
  show heading:set text(size:if phd{20pt}else{sz+3pt},weight:"bold")
  show heading:set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show heading:set block(above:lead,below:lead,sticky:true)
  let unnum(c,listed:false)=heading(numbering:none,outlined:listed,c)
  let part(k,c,listed:false,odd:false)={
    if has(k){unnum(c,listed:listed);s(k);if odd{chapter-break()}else{next()}}
  }
  if named{
    if has("dedication"){metadata("upm-front-content");if phd{v(38mm)};align(right,s("dedication"));if phd{chapter-break()}else{next()}}
    part("acknowledgements",[Agradecimientos],listed:phd,odd:phd)
    if not phd{part("funding",[Agradecimientos institucionales])}
  }
  if phd and has("abstract-en"){unnum([Abstract],listed:true);s("abstract-en");next()}
  if has("abstract"){
    unnum([Resumen],listed:phd)
    s("abstract")
    if not phd{
      if meta.keywords_list.len()>0{parbreak();[*Palabras clave:* #meta.keywords_list.join("; ")]}
      if val("unesco")!=""{parbreak();[*Cód. UNESCO:* #val("unesco")]}
    }
    next()
  }
  context if query(heading.where(outlined:true)).len()>0{
    unnum(if phd{[Tabla de Contenido]}else{[Índice]})
    outline(title:none,depth:4,indent:auto)
    next()
  }
  let lists()=context for (target,c) in ((figure.where(kind:image),if phd{[Lista de Figuras]}else{[Índice de figuras]}),(figure.where(kind:table),if phd{[Lista de Tablas]}else{[Índice de tablas]})){
    if query(target).any(x=>x.outlined){unnum(c,listed:phd);outline(title:none,target:target);next()}
  }
  if phd{lists();part("symbols",[Abreviaturas y Acrónimos],listed:true);chapter-break()}
  let header-title=val("running_title",d:if title.clusters().len()>64{short-word(title,64,suffix:"…")}else{title})
  set page(margin:(top:if phd{28.7mm}else{25mm},bottom:25mm,x:25mm),numbering:"1",footer-descent:if phd{15%}else{14%},
    footer:context if not blank-page(){
      let n=counter(page).display("1")
      if phd{align(center,text(size:10pt,n))}
      else{
        line(length:100%,stroke:.4pt)
        if calc.odd(counter(page).get().first()){
          grid(columns:(1fr,auto),align:(left,right),text(size:9pt,author),text(size:9pt,n))
        }else{grid(columns:(auto,1fr),align:(left,right),text(size:9pt,n),text(size:9pt,[Escuela Técnica Superior de Ingenieros Industriales (UPM)]))}
      }
    },
    header:context if not blank-page(){
      let this-heading = query(heading.where(level:1)).filter(h=>h.location().page()==here().page())
      let header-chapter=if this-heading.len()>0{this-heading.first().body}else{chap.get()}
      if phd{
        if calc.odd(counter(page).get().first()){align(right,text(size:12pt,header-chapter))}else{align(left,text(size:12pt,author))}
        line(length:100%,stroke:.4pt)
      }else{
        if calc.odd(counter(page).get().first()){align(right,text(size:9pt,header-title))}else{align(left,text(size:9pt,header-chapter))}
        line(length:100%,stroke:.4pt)
      }
    }
  )
  if phd{counter(page).update(1)}
  set par(leading:lead,spacing:if phd{lead+6pt}else{lead+pitch},justify:true)
  counter(heading).update(0)
  set heading(numbering:"1.1.")
  show heading.where(level:1):set text(size:if phd{20pt}else{sz+3pt})
  show heading.where(level:2):set text(size:if phd{16pt}else{sz})
  show heading.where(level:3):set text(size:if phd{14pt}else{sz})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:sz)
  show heading.where(level:1):set block(above:if phd{24pt}else{lead},below:if phd{pitch+19.25pt}else{lead},sticky:true)
  show heading.where(level:2):set block(above:if phd{18pt}else{lead},below:lead,sticky:true)
  show heading.where(level:3):set block(above:if phd{18pt}else{lead},below:lead,sticky:true)
  show footnote.entry:set text(size:if phd{10pt}else{sz - 2pt})
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt)
  set footnote.entry(clearance:pitch)
  set table(align:left+top)
  set figure(numbering:if phd{fmt}else{"1"},gap:6pt)
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if phd{11pt}else{sz - 1pt})
  show figure.caption:set par(leading:1.5pt,spacing:1.5pt,justify:false)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:lead,below:lead)
  set math.equation(numbering:if phd{n=>[(#fmt(n))]}else{"(1)"},supplement:[Ecuación])
  let enter(h,appendix:false)={
    chapter-break()
    chap.update(h.body)
    if phd{v(44pt)}
    if phd and h.numbering!=none{
      let n=counter(heading).at(h.location()).first()
      section.update(if appendix{numbering("A",n)}else{str(n)})
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    upper(h)
  }
  {
    metadata("upm-body-start")
    show heading.where(level:1):enter
    s("body")
  }
  if not phd{
    if has("future"){next();unnum([Líneas futuras],listed:true);s("future")}
    if has("budget"){next();unnum([Planificación temporal y presupuesto],listed:true);s("budget")}
  }
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    chapter-break()
    chap.update([Referencias])
    if phd{v(44pt)}
    unnum([Referencias],listed:true)
    render-bib(s("bibliography"),size:sz,leading:lead,entry-spacing:lead,hanging-indent:1.27cm)
  }
  if not phd{
    next()
    lists()
    part("symbols",[Abreviaturas, unidades y acrónimos],listed:true)
    part("glossary",[Glosario],listed:true)
  }
  if has("appendix"){
    chapter-break()
    chap.update([Anexos])
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Anexo])
    show heading.where(level:1):h=>enter(h,appendix:true)
    s("appendix")
  }
  if phd and ("cover-art","future","budget","glossary").any(has){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[La imagen de cubierta, las líneas futuras, el presupuesto y el glosario no se incluyen como apartados independientes en este formato de tesis doctoral. Seleccione el formato de trabajo de grado o máster que corresponda, o incorpore los apartados pertinentes en el cuerpo de la tesis.]))}
}
