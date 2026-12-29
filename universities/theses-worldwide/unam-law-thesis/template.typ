#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:10mm,right:10mm))
  let val(k,fallback:"") = {
    let x=meta.at(k,default:fallback)
    if x in (none,""){fallback}else{x}
  }
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let degree=val("degree",fallback:"master")
  let b=degree=="bachelor"
  let d=degree=="doctoral"
  let tesina=val("work_type")=="tesina" and not d
  let named=not meta.is_blind
  // Author metadata supplies only full names. Preserve the user's surname-sorted order.
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=if names.len()>0{names.join("\n")}else{""}
  let advisor=if named{val("advisor")}else{""}
  let coadvisor=if named{val("coadvisor")}else{""}
  let affiliation=if named{val("advisor_affiliation")}else{""}
  let coaff=if named{val("coadvisor_affiliation")}else{""}
  let committee=if named{val("committee")}else{""}
  let faculty=val("faculty",fallback:"Facultad de Estudios Superiores Acatlán")
  let program=val("program",fallback:"Programa de Posgrado en Derecho")
  let degree-title=val("degree_title",fallback:if b{"Licenciado en Derecho"}else if d{"Doctor en Derecho"}else{"Maestro en Derecho"})
  let partner=val("partner")
  let date=val("date")
  let field=val("field")
  let font=if b and val("font_family")=="serif"{latin-serif}else{("Arial",)+latin-sans}
  let pitch=20.7pt
  let lead=pitch - 12pt
  let next()=pagebreak(weak:true)
  let ct(body,size:12pt,weight:"regular")=align(center,text(size:size,weight:weight,body))
  let art(k,w,h)={
    if has(k){
      set figure(numbering:none,outlined:false)
      show figure:f=>f.body
      show image:set image(width:100%,height:h,fit:"contain")
      align(center,block(width:w,s(k)))
    }else{block(width:w,height:h)}
  }
  let number-chapter(..args)={
    let n=args.pos()
    if n.len()==1{
      [CAPÍTULO #if val("chapter_style")=="alphanumeric"{numbering("I",n.first())}else{str(n.first())}]
    }else if val("chapter_style")=="alphanumeric"{
      numbering(("1.","A.","I.","a.","i.").at(calc.min(4,n.len() - 2)),n.last())
    }else{numbering("1.1.",..n)}
  }
  set document(title:meta.title,author:names)
  set text(font:font,size:12pt,lang:"es",region:"MX",fill:black,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead+6pt,first-line-indent:5mm)
  show link:set text(fill:black)
  set page(paper:"us-letter",margin:(x:30mm,y:25mm),numbering:none,header:none,footer:none)
  {
    set par(justify:false,leading:3pt,spacing:3pt,first-line-indent:0pt)
    if b {
      // Acatlán's actual cover places both authorised marks in the left strip.
      grid(columns:(90pt,1fr),column-gutter:10pt,align:(center+top,center+top),
        {
          art("university-logo",82pt,105pt)
          v(1fr)
          art("faculty-logo",82pt,88pt)
        },
        {
          v(22pt)
          ct([UNIVERSIDAD NACIONAL AUTÓNOMA DE MÉXICO],weight:"bold")
          ct(upper(faculty),weight:"bold")
          if field!=""{ct(upper(field))}
          v(1fr)
          ct(meta.title,size:14pt,weight:"bold")
          v(.7fr)
          ct(if tesina{[TESINA]}else{[TESIS]},weight:"bold")
          v(.55fr)
          ct([QUE PARA OBTENER EL TÍTULO DE:])
          ct(upper(degree-title),weight:"bold")
          v(.5fr)
          if author!=""{
            ct([PRESENTA:])
            for a in names{ct(upper(a),weight:"bold")}
          }
          v(.5fr)
          if advisor!=""{
            ct([TUTOR/A DE TESIS])
            ct(upper(advisor),weight:"bold")
          }
          if coadvisor!=""{ct(upper(coadvisor),weight:"bold")}
          v(1fr)
          if date!=""{ct(upper(date))}
        })
    }else{
      if partner!=""{
        grid(columns:(75pt,1fr,75pt),column-gutter:12pt,align:center+top,
          art("university-logo",75pt,90pt),
          {
            ct([UNIVERSIDAD NACIONAL AUTÓNOMA DE MÉXICO],weight:"bold")
            ct(upper(program))
            ct(upper(partner))
            ct(upper(faculty))
            if field!=""{ct(upper(field))}
          },art("partner-logo",75pt,90pt))
      }else{
        art("university-logo",104pt,110pt)
        v(17pt)
        ct([UNIVERSIDAD NACIONAL AUTÓNOMA DE MÉXICO],weight:"bold")
        ct(upper(program))
        ct(upper(faculty))
        if field!=""{ct(upper(field))}
      }
      v(1fr)
      ct(meta.title,size:12pt)
      v(.9fr)
      ct(if tesina{[TESINA]}else{[TESIS]},weight:"bold")
      ct([QUE PARA OPTAR POR EL GRADO DE:])
      ct(upper(degree-title))
      v(.7fr)
      if author!=""{
        ct([PRESENTA:])
        for a in names{ct(upper(a),weight:"bold")}
      }
      v(.6fr)
      if advisor!=""{
        ct(advisor)
        if affiliation!=""{ct(affiliation)}
      }
      if coadvisor!=""{
        ct(coadvisor)
        if coaff!=""{ct(coaff)}
      }
      if committee!=""{
        v(8pt)
        ct([MIEMBROS DEL COMITÉ TUTOR])
        for member in committee.split("\n"){if member!=""{ct(member)}}
      }
      v(1fr)
      if date!=""{ct(date)}
      v(25pt)
    }
  }
  next()
  set page(numbering:"I",footer:context align(right,text(size:12pt,counter(page).display("I"))))
  set heading(numbering:none)
  let pre(t,outline:false)={
    show heading:h=>block(width:100%,above:lead,below:lead+4pt,sticky:true,ct(upper(h.body),size:14pt,weight:"bold"))
    heading(level:1,numbering:none,outlined:outline,t)
  }
  if named and has("declaration"){pre([Declaración de autoría],outline:true);s("declaration");next()}
  if not tesina and named and has("dedication"){pre([Dedicatorias],outline:true);s("dedication");next()}
  if not tesina and named and has("acknowledgements"){pre([Agradecimientos],outline:true);s("acknowledgements");next()}
  context if query(heading.where(outlined:true)).len()>0{
    pre([Tabla de contenido])
    outline(title:none,depth:6,indent:auto)
    next()
  }
  context if query(figure.where(kind:image,outlined:true)).len()>0{
    pre([Tabla de ilustraciones],outline:true)
    outline(title:none,target:figure.where(kind:image,outlined:true))
    next()
  }
  context if query(figure.where(kind:table)).len()>0{
    pre([Tabla de cuadros],outline:true)
    outline(title:none,target:figure.where(kind:table))
    next()
  }
  if has("abbreviations"){pre([Tabla de abreviaturas],outline:true);s("abbreviations");next()}
  if has("abstract") or has("abstract-en"){
    if has("abstract"){
      pre([Resumen],outline:true)
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();strong[Palabras clave:];h(.3em);meta.keywords_list.join(", ")}
    }
    if has("abstract-en"){
      v(pitch)
      pre([Abstract],outline:true)
      {set text(lang:"en");s("abstract-en")}
      if val("keywords_en")!=""{parbreak();strong[Keywords:];h(.3em);val("keywords_en")}
    }
    next()
  }
  if has("introduction"){let intro-content=s("introduction")
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(it=>it.func()==heading and it.depth==1)
    if intro-titled{
      show heading.where(level:1):h=>block(width:100%,above:lead,below:lead+4pt,sticky:true,ct(upper(h.body),size:14pt,weight:"bold"))
      for item in intro-nodes{
      if item.func()==heading and item.depth==1{{set heading(numbering:none,outlined:true);item}}else{item}
    }
    }else{pre([Introducción],outline:true);s("introduction")};next()}
  set page(numbering:"1",footer:context align(right,text(size:12pt,counter(page).display("1"))))
  counter(page).update(1)
  counter(heading).update(0)
  set heading(numbering:number-chapter,supplement:[])
  show heading:h=>{
    if h.level==1{
      next()
      v(25mm)
      block(width:100%,below:lead+5pt,sticky:true,
        ct(upper(h),size:14pt,weight:"bold"))
    }else{
      block(width:100%,above:lead+5pt,below:lead+5pt,sticky:true,
        text(weight:"bold",size:12pt,h))
    }
  }
  show heading:set par(justify:false,first-line-indent:0pt,leading:lead)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:0pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt)
  set figure(numbering:"1",gap:lead)
  show figure.where(kind:image):set figure(supplement:[Ilustración])
  show figure.where(kind:table):set figure(supplement:[Cuadro])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(justify:false,first-line-indent:0pt,leading:2pt)
  show figure.caption:set align(center)
  show figure:set block(above:lead+5pt,below:lead+5pt)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(justify:true,leading:2pt,spacing:2pt,first-line-indent:0pt)
  set footnote.entry(clearance:pitch,indent:5mm)
  s("body")
  if has("conclusions"){
    {
    let section-content = s("conclusions")
    let section-nodes = if section-content.has("children") { section-content.children } else { (section-content,) }
    let section-titled = section-nodes.any(it => it.func() == heading and (it.fields().at("level", default: auto) == 1 or (it.fields().at("level", default: auto) == auto and it.fields().at("depth", default: 1) == 1)))
    if section-titled {
      for it in section-nodes {
        if it.func() == heading and it.depth == 1 { { set heading(numbering:none); it } } else { it }
      }
    } else { heading(level:1,numbering:none,[Conclusiones]); section-content }
  }
  }
  if has("bibliography") or slots.at("bib_entries",default:()).len()>0{
    heading(level:1,numbering:none,[Fuentes de consulta])
    render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:5mm)
  }
  if has("bibliography-additional"){
    heading(level:1,numbering:none,[Bibliografía])
    s("bibliography-additional")
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:"A.1.",supplement:[Anexo])
    show heading.where(level:1):h=>{
      next()
      block(width:100%,below:lead+5pt,sticky:true,
        ct([ANEXO #numbering("A",counter(heading).at(h.location()).first()). #h.body],size:14pt,weight:"bold"))
    }
    s("appendix")
  }
}
