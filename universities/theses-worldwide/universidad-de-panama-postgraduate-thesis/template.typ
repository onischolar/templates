#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let grade=p("degree",default:"master")
  let doctor=grade=="doctor"
  let project=grade=="project"
  let summary=p("page_start",default:"summary")=="summary"
  let kind=if doctor{[TESIS DOCTORAL]}else if project{[PROYECTO DE INTERVENCIÓN]}else{[TESIS MAGISTERIAL]}
  let public=not meta.is_blind
  let author=if public and meta.authors.len()>0{meta.authors.first().name}else{""}
  let fs=12pt
  let lead=15.6pt
  let single=1.8pt
  let next()=pagebreak(weak:true)
  let suppress()=metadata("panama-no-folio")
  let folio(n)=context {
    if not query(metadata.where(value:"panama-no-folio")).any(m=>m.location().page()==here().page()){
      set text(size:fs,top-edge:fs,bottom-edge:0pt)
      align(right,counter(page).display(n))
    }
  }
  let c(body)=block(width:100%,align(center,body))
  show: oni-academic-defaults.with(table-align:left,continued:(i,last)=>if i==0{none}else{block({[(continuación)];v(4pt)})},repeat-caption:true,mark-first:false)
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:("Arial",)+latin-sans,size:fs,lang:"es",region:"PA",top-edge:fs,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:1.25cm,all:true),leading:lead,spacing:lead,justify:true)
  set page(paper:"us-letter",margin:(left:3cm,right:2.5cm,y:2.5cm),numbering:"i",header:folio("i"),footer:none,header-ascent:1.23cm)
  let logo()=if public and has(s("cover-logo")){
    set figure(numbering:none,outlined:false)
    show figure:f=>{let parts=oni-parts(f);if parts==none{f}else{parts.body}}
    show image:set image(width:26mm,height:30mm,fit:"contain")
    c(s("cover-logo"))
  }
  suppress()
  {
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    if not doctor{logo();v(10pt)}
    c([UNIVERSIDAD DE PANAMÁ])
    c([VICERRECTORÍA DE INVESTIGACIÓN Y POSTGRADO])
    if has(p("faculty")){c(upper(p("faculty")))}
    if has(p("programme")){c(upper(p("programme")))}
    if doctor{v(10pt);logo();v(10pt)}
    v(1fr)
    c(strong(kind))
    v(16pt)
    c(strong(upper(meta.title)))
    v(1fr)
    let award()=c([#if project{[Proyecto de intervención presentado]}else{[Tesis presentada]} como requisito para optar por el grado de #p("award")])
    if not doctor and has(p("award")){award();v(18pt)}
    if has(author){c([#if project{[Presentado por:]}else{[Presentada por:]} #author])}
    if public and has(p("candidate_id")){c([Cédula: #p("candidate_id")])}
    if public and has(p("advisor")){c([Asesor(a): #p("advisor")])}
    if doctor and has(p("award")){v(18pt);award()}
    v(.6fr)
    c([#p("city",default:"Panamá")#if has(p("year")){[, #p("year")]}])
  }
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:fs)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  let section(t,body,listed:true)={next();heading(level:1,numbering:none,outlined:listed,t);body}
  if public and has(s("approval")){section([HOJA DE EVALUACIÓN],s("approval"),listed:false)}
  if public and has(s("dedication")){section([DEDICATORIA],s("dedication"))}
  if public and has(s("acknowledgements")){section([AGRADECIMIENTO],s("acknowledgements"))}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{numbering("I",n.first())}else{numbering("1.1.",..n)}
  }
  let appnum="A"
  context if query(heading.where(outlined:true)).len()>0{
    section([ÍNDICE GENERAL],{
      set par(first-line-indent:0pt,leading:single,spacing:6pt,justify:false)
      show outline.entry:e=>{
        let h=e.element
        let label=if h.numbering==appnum{[ANEXO #e.prefix() ]}else if h.numbering!=none and h.level==1{[CAPÍTULO #e.prefix(). ]}else{e.prefix()}
        link(h.location(),e.indented(label,[#if h.level==1{upper(e.body())}else{e.body()} #box(width:1fr,e.fill) #e.page()]))
      }
      outline(title:none,depth:3)
    },listed:false)
    for (t,k) in (([ÍNDICE DE TABLAS],table),([ÍNDICE DE FIGURAS],image)){
      if query(figure.where(kind:k,outlined:true)).len()>0{
        section(t,{
          set par(first-line-indent:0pt,leading:single,spacing:6pt,justify:false)
          if doctor{
            grid(columns:(25mm,1fr,15mm),align:(left,left,right),[N.º],[Título],[Página])
            v(4pt)
            show outline.entry:e=>link(e.element.location(),grid(columns:(25mm,1fr,15mm),align:(left,left,right),e.prefix(),e.body(),e.page()))
            outline(title:none,target:figure.where(kind:k,outlined:true))
          }else{
            outline(title:none,target:figure.where(kind:k,outlined:true))
          }
        },listed:false)
      }
    }
    if query(heading.where(level:1,numbering:appnum)).len()>0{
      section([ÍNDICE DE ANEXOS],outline(title:none,target:heading.where(level:1,numbering:appnum)),listed:false)
    }
  }
  if has(s("abbreviations")){section([LISTA DE ABREVIATURAS],s("abbreviations"))}
  next()
  if summary{counter(page).update(1)}
  set page(numbering:if summary{"1"}else{"i"},header:folio(if summary{"1"}else{"i"}))
  if has(s("abstract")){
    heading(level:1,numbering:none,[RESUMEN])
    s("abstract")
    if has(meta.at("keywords",default:())){parbreak();[*Palabras clave:* #meta.keywords]}
  }
  if has(s("abstract-en")){
    section([ABSTRACT],{
      s("abstract-en")
      let kw=meta.at("keywords_en",default:())
      if has(kw){parbreak();[*Keywords:* #kw]}
    })
  }
  next()
  if not summary{counter(page).update(1)}
  set page(numbering:"1",header:folio("1"))
  if has(s("introduction")){let slot-nodes=if s("introduction").has("children"){s("introduction").children}else{(s("introduction"),)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if slot-has-title{
      for it in slot-nodes{
        if it.func()==heading and it.depth==1{{set heading(numbering:none);it}}else{it}
      }
    }else{heading(level:1,numbering:none,[INTRODUCCIÓN]);s("introduction")};next()}
  counter(heading).update(0)
  set heading(numbering:hnum,supplement:[Capítulo])
  show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,[
    #if h.numbering!=none{[CAPÍTULO ];context counter(heading).display(h.numbering);[. ]}
    #upper(h.body)
  ]))
  show figure.where(kind:image):set figure(supplement:[Figura],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tabla],numbering:"1")
  set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
    align(left,{
      if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()}
      emph(c.body)
      if c.position==top{v(4pt)}
    })
  })
  set table(align:center+top)
  show table.cell:set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
  set math.equation(numbering:"(1)",supplement:[Ecuación])
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let groups(body)={
    let out=()
    let h=none
    let pre=()
    let tail=()
    let empty(x)=x in ([],[ ]) or x.func()==parbreak
    for x in body.at("children",default:(body,)){
      if x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1{
        let k=tail.enumerate().filter(p=>not empty(p.last())).last(default:none)
        let m=if k!=none and k.last().func()==(context []).func(){tail.slice(k.first())}else{()}
        if m.len()>0{tail=tail.slice(0,k.first())}
        if h!=none or tail.any(x=>not empty(x)){out.push((h,pre,tail))}
        h=x
        pre=m
        tail=()
      }else{tail.push(x)}
    }
    if h!=none or tail.len()>0{out.push((h,pre,tail))}
    out
  }
  for (h,pre,b) in groups(s("body")){
    if h==none{b.join()}else{
      next()
      suppress()
      if doctor{
        v(1fr)
        {
          show heading.where(level:1):k=>block(width:100%,above:0pt,below:lead,align(center,[
            CAPÍTULO #context counter(heading).display(k.numbering) \
            #upper(k.body)
          ]))
          pre.join()
          h
        }
        v(1fr)
        next()
        block(width:100%,below:lead,sticky:true,context align(center,strong([CAPÍTULO #counter(heading).display(hnum). #upper(h.body)])))
      }else{pre.join();h}
      b.join()
    }
  }
  for (t,key) in (([CONCLUSIONES],"conclusion"),([RECOMENDACIONES],"recommendations"),([GLOSARIO],"glossary")){
    if has(s(key)){if key=="conclusion"{let section-content=s(key)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      next();
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { section(t,s(key)) }}else{section(t,s(key))}}
  }
  if has(s("bibliography")) or has(s("bib_manual")){
    section([REFERENCIAS BIBLIOGRÁFICAS],{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:lead,hanging-indent:1.25cm)
    })
  }
  if has(s("appendix")){
    next()
    heading(level:1,numbering:none,[ANEXOS])
    counter(heading).update(0)
    set heading(numbering:appnum,supplement:[Anexo])
    show heading.where(level:1,numbering:appnum):h=>block(width:100%,above:lead,below:lead,sticky:true,context align(center,strong([ANEXO #counter(heading).display(appnum) — #upper(h.body)])))
    for (i,(h,pre,b)) in groups(s("appendix")).enumerate(){
      if h!=none{if i>0{next()};pre.join();h}
      b.join()
    }
  }
}
