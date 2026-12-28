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
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join(", ")}else{""}
  let title=meta.title
  let title-en=vmeta("title_en")
  let school=vmeta("faculty",d:"Escuela de Ingeniería y Arquitectura")
  let program=vmeta("program",d:if doctor{"Ingeniería Mecánica"}else if master{"Máster en Ingeniería Industrial"}else{"Grado en Ingeniería Mecánica"})
  let adviser=if named{vmeta("advisor")}else{""}
  let coadvisor=if named{vmeta("coadvisor")}else{""}
  let tutor=if named{vmeta("tutor")}else{""}
  let date=vmeta("year")
  let mode=vmeta("work_type",d:"b")
  let family=if doctor{latin-sans}else{latin-serif}
  let body-size=if bachelor{12pt}else{11pt}
  let pitch=if doctor{15.45pt}else if master{13.2pt}else{13.8pt}
  let lead=pitch - body-size
  let pargap=if doctor{lead+6pt}else if master{lead+8pt}else{lead+13.8pt}
  let margins=if doctor{(x:54pt,top:72pt,bottom:66.6pt)}else{(left:85pt,right:82pt,top:71pt,bottom:if bachelor{61pt}else{48pt})}
  let blue=rgb("#526f96")
  let nxt()=pagebreak(weak:true)
  let center-line(c,size:12pt,bold:false)={
    set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
    align(center,text(font:latin-sans,size:size,weight:if bold{"bold"}else{"regular"},[#c]))
  }
  let art(k,w)={
    if has(k){
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:100%,height:70pt,fit:"contain")
      block(width:w,s(k))
    }
  }
  set document(title:title,author:names)
  set text(font:family,size:body-size,lang:"es",region:"ES",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:pargap,first-line-indent:0pt)
  show link:set text(fill:black)
  set page(paper:"a4",margin:(x:80pt,top:65pt,bottom:44pt),numbering:none,header:none,footer:none)
  {
    set text(font:latin-sans,fill:black)
    set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
    if has("university-logo"){
      align(center,art("university-logo",if doctor{94mm}else{82mm}))
    }else{
      block(width:100%,height:70pt,align(center+horizon,text(size:22pt,weight:"bold",[Universidad de Zaragoza])))
    }
    if doctor{v(1.3fr)}else if master{v(.7fr)}else{v(1fr)}
    block(width:100%,stroke:.7pt+blue,inset:5pt,align(center,text(size:28pt,if doctor{[Tesis Doctoral]}else if master{[Trabajo Fin de Máster]}else{[Trabajo Fin de Grado]})))
    v(if doctor{1fr}else{.7fr})
    if not doctor and mode=="a"{center-line([MEMORIA],size:20pt);v(6pt)}
    center-line(title,size:20pt)
    if not doctor and title-en!=""{v(12pt);center-line(title-en,size:20pt)}
    v(1fr)
    if author!=""{
      center-line(if doctor{[Autor/a]}else{[Autor/es]},size:if doctor{14pt}else{12pt})
      v(9pt)
      center-line(author,size:if doctor{20pt}else{18pt})
      v(.55fr)
    }
    if adviser!=""{
      center-line(if doctor{[Director/a]}else{[Director/es]},size:if doctor{14pt}else{12pt})
      v(8pt)
      center-line(adviser,size:if doctor{18pt}else{14pt})
      if coadvisor!=""{center-line(coadvisor,size:if doctor{18pt}else{14pt})}
      if tutor!=""{v(8pt);center-line(if doctor{[Tutor/a]}else{[Ponente]},size:12pt);center-line(tutor,size:14pt)}
      v(.55fr)
    }
    if doctor{
      center-line([Programa de Doctorado en #program],size:14pt)
      center-line([Escuela de Doctorado],size:14pt,bold:true)
      if date!=""{center-line(date,size:14pt)}
      v(10pt)
      block(width:100%,fill:rgb("#e6ebf1"),stroke:(bottom:1.2pt+blue),inset:4pt,{
        set align(right)
        text(size:11pt,weight:"bold",[Repositorio de la Universidad de Zaragoza – Zaguan])
        linebreak()
        text(size:11pt,weight:"bold",[http://zaguan.unizar.es])
      })
    }else{
      center-line(program,size:14pt)
      if vmeta("department")!=""{center-line(vmeta("department"))}
      center-line(school)
      if date!=""{center-line(date)}
    }
  }
  nxt()
  set page(paper:"a4",margin:margins,numbering:"1",
    header:if doctor{align(right,text(font:latin-sans,size:9pt,[Programa Doctorado #program]))}else{none},
    header-ascent:21%,
    footer:context {
      if doctor{
        set text(font:latin-sans,size:9pt)
        line(length:100%,stroke:.6pt+blue)
        grid(columns:(1fr,auto),align:(left,right),author,counter(page).display("1"))
      }else if master{
        align(right,text(font:latin-sans,size:11pt,counter(page).display("1")))
      }else{
        align(right,text(size:10pt,[pág. #counter(page).display("1")]))
      }
    },footer-descent:if master{12.4%}else{0%})
  // The normalised cover counts as1 without displaying a folio.
  counter(page).update(2)
  let front(c,size:if bachelor{20pt}else{14pt},outlined:true)={
    show heading:set text(font:latin-sans,size:size,weight:"regular")
    align(if doctor{left}else{center},heading(level:1,numbering:none,outlined:outlined,c))
  }
  set heading(numbering:none)
  show heading:set par(justify:false,first-line-indent:0pt,leading:lead,spacing:lead)
  show heading:set block(above:lead,below:lead,sticky:true)
  let supporting()={
    if named and has("declaration"){
      front([Declaración de originalidad, autoría y uso de IA],size:14pt)
      s("declaration")
      nxt()
    }
    if named and has("dedication"){align(right,s("dedication"));nxt()}
    if named and has("acknowledgements"){front([Agradecimientos]);s("acknowledgements");nxt()}
    if named and doctor and has("publications"){front([Tesis por compendio de publicaciones]);s("publications");nxt()}
  }
  if doctor{supporting()}
  if has("abstract") or has("abstract-en"){
    if not doctor{
      center-line(title,size:20pt)
      if title-en!=""{v(lead+5pt);center-line(title-en,size:20pt)}
      v(lead+4pt)
    }
    front([RESUMEN])
    if has("abstract"){s("abstract")}
    if meta.keywords_list.len()>0{parbreak();emph([Palabras clave:]);h(.3em);meta.keywords_list.join("; ")}
    if has("abstract-en"){
      v(lead+6pt)
      if doctor{nxt();front([ABSTRACT])}
      {set text(lang:"en");s("abstract-en")}
      if vmeta("keywords_en")!=""{parbreak();emph([Keywords:]);h(.3em);vmeta("keywords_en")}
    }
    nxt()
  }
  if not doctor{supporting()}
  context if query(heading.where(outlined:true)).len()>0{
    front([Índice],outlined:false)
    outline(title:none,depth:4,indent:auto)
    nxt()
  }
  if doctor or vmeta("lists",d:"no")=="yes"{
    context {
      if query(figure.where(kind:image)).len()>0{
        front([Listado de Figuras],outlined:false)
        outline(title:none,target:figure.where(kind:image))
        nxt()
      }
      if query(figure.where(kind:table)).len()>0{
        front([Listado de Tablas],outlined:false)
        outline(title:none,target:figure.where(kind:table))
        nxt()
      }
    }
  }
  if has("symbols"){front([Nomenclatura]);s("symbols");nxt()}
  set heading(numbering:"1.1.",supplement:[Sección])
  show heading:h=>{
    let sz=if h.level==1{if bachelor{20pt}else{18pt}}else if h.level==2{if bachelor{20pt}else if master{16pt}else{14pt}}else if h.level==3{if bachelor{18pt}else{14pt}}else{12pt}
    let above=if h.level==1{lead+8pt}else{lead+4pt}
    block(width:100%,above:above,below:lead+if doctor and h.level==1{15pt}else if bachelor{14pt}else{6pt},sticky:true,
      text(font:latin-sans,size:sz,weight:"regular",h))
  }
  set table(align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  set figure(numbering:"1",gap:lead+3pt)
  show figure.where(kind:image):set figure(supplement:if master{[Ilustración]}else{[Figura]})
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:latin-sans,size:if bachelor{12pt}else{9pt},style:"italic")
  show figure.caption:set par(justify:false,leading:lead,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(center)
  show figure:set block(above:lead+4pt,below:lead+4pt)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(clearance:pitch)
  s("body")
  if has("conclusions"){
    {
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if not section-titled { heading(level:1,[Conclusiones]) }; section-content
  }
  }
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    nxt()
    heading(level:1,[Bibliografía])
    render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead+3pt,hanging-indent:18pt)
  }
  if has("appendix"){
    nxt()
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Anexo])
    show heading.where(level:1):h=>{
      nxt()
      text(font:latin-sans,size:18pt,[Anexo #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    }
    s("appendix")
  }
  if not doctor {
    for (k,lab) in (("specifications",[Pliego de condiciones]),("measurements",[Mediciones]),("budget",[Presupuesto]),("drawings",[Planos])){
      if has(k){nxt();heading(level:1,numbering:none,lab);s(k)}
    }
  }
  if doctor and ("specifications","measurements","budget","drawings").any(has){block(width:100%,above:8pt,below:8pt,text(weight:"regular",style:"normal",[El pliego de condiciones, las mediciones, el presupuesto y los planos no se incluyen en el formato de tesis doctoral. Seleccione el tipo de trabajo de grado o máster correspondiente para exportar esos documentos.]))}
}
