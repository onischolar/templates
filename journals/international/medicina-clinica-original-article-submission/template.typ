#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let es=meta.at("manuscript_language",default:"en")=="es"
  let tr(en,es-label)=if es{es-label}else{en}
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","funding","ai-declaration","author-contributions") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#if has(x.at("note",default:"")){x.note}#if has(x.at("present_address",default:"")){[ #tr([Present address],[Dirección actual]): #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:if es{"es"}else{"en"},top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{tr([appears after the references.],[se presenta después de las referencias.])}else{tr([is supplied separately.],[se entrega por separado.]) }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block(tr([Table appears after the references.],[La tabla se presenta después de las referencias.]))}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()=if has(s("appendix")){context{
    let old-h=counter(heading).get()
    let old-i=counter(figure.where(kind:image)).get()
    let old-t=counter(figure.where(kind:table)).get()
    let old-e=counter(math.equation).get()
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:tr([Appendix],[Apéndice]),numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        if starts.len()==0{heading(level:1,tr([Appendix],[Apéndice]))}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
    counter(heading).update(old-h)
    counter(figure.where(kind:image)).update(old-i)
    counter(figure.where(kind:table)).update(old-t)
    counter(math.equation).update(old-e)
  }}
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
  let declaration(label,value)=block(width:100%,above:3pt,below:3pt,[#strong(label): #if has(value){value}else if meta.is_blind{tr([Withheld for anonymous review.],[Omitido para revisión anónima.])}])
  let first-page()={
    if meta.is_blind{title-line()}else{author-front()}
    if not meta.is_blind and has(g("phone")){block([#tr([Telephone],[Teléfono]): #g("phone")])}
    if has(g("word_count")){block([#tr([Word count],[Número de palabras]): #g("word_count")])}
    declaration(tr([Ethical considerations],[Consideraciones éticas]),s("ethics-statement"))
    declaration(tr([Informed consent],[Consentimiento informado]),s("consent-participate"))
    declaration(tr([Funding],[Financiación]),if has(s("funding")){s("funding")}else if not meta.is_blind and g("no_funding",d:false){tr([No funding.],[Sin financiación.])})
    declaration(tr([Conflict of interest],[Conflicto de intereses]),if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("conflict_status")=="none"{tr([Declarations of interest: none.],[Declaraciones de intereses: ninguna.])})
    declaration(tr([Use of artificial intelligence],[Uso de inteligencia artificial]),s("ai-declaration"))
    declaration(tr([Authors’ contributions],[Contribución de los autores]),s("author-contributions"))
  }
  let method-ethics()={
    if has(s("ethics-statement")){parbreak();[*#tr([Ethical considerations],[Consideraciones éticas]):* #s("ethics-statement")];parbreak()}
    if has(s("consent-participate")){[*#tr([Informed consent],[Consentimiento informado]):* #s("consent-participate")];parbreak()}
  }
  let manuscript-body()={
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let is-method(e)=e.func()==heading and e.at("depth",default:0)==1 and e.body in ([Methods],[Patients and Methods],[Patients and methods],[Materials and Methods],[Material and methods],[Material and Methods],[Material y métodos],[Pacientes y métodos],[Métodos])
    let is-section(e)=e.func()==heading and e.at("depth",default:0)==1
    let method-start=nodes.position(is-method)
    let in-method=false
    let inserted=false
    for e in nodes{
      if in-method and is-section(e){method-ethics();in-method=false}
      if method-start==none and not inserted and is-section(e) and e.body in ([Results],[Results and Discussion],[Resultados],[Resultados y discusión],[Discussion],[Discusión]) and (has(s("ethics-statement")) or has(s("consent-participate"))){
        heading(level:1,numbering:none,tr([Patients and Methods],[Pacientes y métodos]))
        method-ethics();inserted=true
      }
      e
      if is-method(e){in-method=true;inserted=true}
    }
    if in-method{method-ethics()}
    if not inserted and (has(s("ethics-statement")) or has(s("consent-participate"))){heading(level:1,numbering:none,tr([Patients and Methods],[Pacientes y métodos]));method-ethics()}
  }
  if part=="title-page"{first-page();return}
  if part=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure.where(kind:image):f=>f.body
    s("graphical-abstract")
    return
  }
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{sec("supplementary",tr([Supplementary material],[Material suplementario]));bib(tr([References],[Referencias]),12pt,15.6pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  first-page()
  let ab=(("abstract-objective",tr([Introduction and Objectives],[Introducción y objetivos])),("abstract-methods",tr([Patients or Materials and Methods],[Pacientes o materiales y métodos])),("abstract-results",tr([Results],[Resultados])),("abstract-conclusions",tr([Conclusions],[Conclusiones])))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))) or has(g("trial_registration")){
    heading(numbering:none,tr([Abstract],[Resumen]))
    if has(s("abstract")){s("abstract");parbreak()}
    for (k,label) in ab{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
    if has(g("trial_registration")){block([#strong(tr([Trial registration],[Registro del ensayo])): #g("trial_registration")])}
  }
  if meta.keywords_list.len()>0{block([#strong(tr([Keywords],[Palabras clave])): #meta.keywords_list.join("; ")])}
  if part=="preview" and has(s("graphical-abstract")){{show figure.where(kind:image):set figure(numbering:none,outlined:false);sec("graphical-abstract",tr([Graphical abstract],[Resumen gráfico]))}}
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
  sec("data-availability",tr([Data availability],[Disponibilidad de datos]))
  if not meta.is_blind{sec("acknowledgements",tr([Acknowledgements],[Agradecimientos]))}
  bib(tr([References],[Referencias]),12pt,15.6pt)
  separate-art(table,tail:true)
  if part=="preview"{separate-art(image,tail:true);sec("figure-legends",tr([Additional figure legends],[Leyendas de figuras]))}
  else{context if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,tr([Figure legends],[Leyendas de figuras]));separate-art(image,legends:true);s("figure-legends")}}
  if part=="main" and has(s("supplementary")){block(tr([Supplementary material is supplied separately.],[El material suplementario se entrega por separado.]))}
  if part=="preview"{sec("supplementary",tr([Supplementary material],[Material suplementario]))}
}
