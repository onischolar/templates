#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=4pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2.5cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold",style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:c=>context{
    let n=if c.numbering==none{none}else{c.counter.display(c.numbering)}
    block(width:100%,sticky:true,[#strong([#c.supplement#if n!=none{[ #n]}])#linebreak()#emph(c.body)])
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  set footnote.entry(separator:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:e=>context if not query(<aprim-table-symbol-note>).any(m=>m.value.loc==e.note.location()) and not query(<aprim-souaprim-note>).any(m=>m.value==e.note.location()){e}
  let table-body(body,general:none)=context{
    let start=here()
    counter("aprim-table-symbol").update(0)
    {
      show footnote:f=>{
        counter("aprim-table-symbol").step()
        context{
          let n=counter("aprim-table-symbol").get().first()-1
          let mark=numbering("a",n+1)
          [#super(mark)#metadata((loc:f.location(),mark:mark,body:f.body))<aprim-table-symbol-note>]
        }
      }
      body
    }
    if has(general){block(width:100%,above:lead,[#emph[Nota.] #general])}
    context for m in query(selector(<aprim-table-symbol-note>).after(start).before(here())){
      block(width:100%,above:lead,[#super(m.value.mark) #m.value.body])
    }
  }
  let art-caption(kind,n,t)={
    if n!=none{block(width:100%,sticky:true,strong([#if kind==table{[Tabla]}else{[Figura]} #n]))}
    if has(t){block(width:100%,sticky:true,emph(t))}
  }
  show: if mode in ("tables","figures","legends"){it=>it}else{oni-figures.with(layout:p=>context{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    if p.kind==table{table-body(p.body,general:p.note)}else{p.body}
    if not p.above{p.captions}
    if p.kind!=table and p.note!=none{block(width:100%,above:lead,p.note)}
    p.footnotes
  })}
  let title(t:meta.title)=if has(t){
    if t==meta.title{block(g("article_type",d:"Investigación cuantitativa"))}
    block(width:100%,below:lead,sticky:true,align(center,strong(t)))
    if t==meta.title and has(g("title_en")){block(width:100%,align(center,text(lang:"en",strong(g("title_en")))))}
  }
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    let units=authors.map(a=>a.at("affiliation_list",default:()).map(u=>u.name)).flatten().filter(has).dedup()
    let corr=authors.find(a=>a.at("corresponding",default:false))
    if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
    block(width:100%,align(center,authors.map(a=>{
      let marks=a.at("affiliation_list",default:()).map(u=>units.position(x=>x==u.name)).filter(x=>x!=none).map(x=>numbering("a",x+1))
      [#a.name#if marks.len()>0{super(marks.join(","))}#if corr!=none and a==corr{super[\*]}#if has(a.at("present_address",default:"")){footnote([Dirección actual: #a.present_address])}]
    }).join([, ])))
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in authors{for v in (a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:""),a.at("phone",default:""),a.at("note",default:"")){if has(v){block([#a.name: #v])}}}
    if corr!=none{block([Autor de correspondencia: #corr.name #corr.at("email",default:"")])}
    for (l,v) in (([Teléfono],g("correspondence_phone")),([Fax],g("correspondence_fax")),([Dirección postal],g("correspondence_address"))){if has(v){block([#l: #v])}}
    section("contact-details",[Correspondencia]);section("author-note",[Nota del autor]);section("prior-presentation",[Presentación previa])
  }
  let safe(k)=if named{k}else{k+"-blind"}
  let declarations()=if named{
    heading(numbering:none)[Consideraciones éticas]
    s("ethics");s("consent")
    for (q,l) in (("funding",[Financiación]),("conflicts",[Conflicto de intereses])){
      heading(numbering:none,l)
      let v=s(q)
      if has(v){v}
      else if q=="funding" and g("no_funding",d:false){[La presente investigación no ha recibido ayudas específicas provenientes de agencias del sector público, sector comercial o entidades sin ánimo de lucro.]}
      else if q=="conflicts" and g("no_competing_interests",d:false){[Declaraciones de interés: ninguna.]}
      parbreak()
    }
    section("author-contributions",[Autorías])
    section("consent-publication",[Consentimiento para publicación])
    section("acknowledgements",[Agradecimientos])
  }
  let abstract()={
    let kind=g("article_type",d:"Investigación cuantitativa")
    let fields=if kind=="Revisión sistemática / metaanálisis"{
      ((("objectives",),[Objetivo],[Objective]),(("design",),[Diseño],[Design]),(("data-sources","setting"),[Fuentes de datos],[Data sources]),(("study-selection","participants"),[Selección de estudios],[Study selection]),(("data-extraction","methods","interventions","main-outcomes"),[Extracción de datos],[Data extraction]),(("results",),[Resultados],[Results]),(("conclusions",),[Conclusiones],[Conclusions]))
    }else if kind=="Investigación cualitativa"{
      ((("objectives",),[Objetivo],[Objective]),(("design",),[Diseño],[Design]),(("setting",),[Emplazamiento],[Setting]),(("participants",),[Participantes y/o contextos],[Participants and/or contexts]),(("methods","interventions","main-outcomes","data-sources","study-selection","data-extraction"),[Método],[Method]),(("results",),[Resultados],[Results]),(("conclusions",),[Conclusiones],[Conclusions]))
    }else{
      ((("objectives",),[Objetivo],[Objective]),(("design",),[Diseño],[Design]),(("setting",),[Emplazamiento],[Setting]),(("participants",),[Participantes],[Participants]),(("interventions",),[Intervenciones],[Interventions]),(("main-outcomes","methods","data-sources","study-selection","data-extraction"),[Mediciones principales],[Main measurements]),(("results",),[Resultados],[Results]),(("conclusions",),[Conclusiones],[Conclusions]))
    }
    if has(s("abstract")) or has(s("abstract-background")) or fields.any(f=>f.first().any(k=>has(s("abstract-"+k)))){
      heading(numbering:none)[Resumen]
      if has(s("abstract")){s("abstract");parbreak()};if has(s("abstract-background")){s("abstract-background");parbreak()}
      for (keys,l,_) in fields{let v=keys.map(k=>s("abstract-"+k)).filter(has).join([ ]);if has(v){[*#l:* #v];parbreak()}}
      section("trial-registration",[Registro del ensayo])
      if meta.keywords_list.len()>0{block(width:100%,[*Palabras clave:* #meta.keywords_list.join("; ")])}
    }else if meta.keywords_list.len()>0{block(width:100%,[*Palabras clave:* #meta.keywords_list.join("; ")])}
    if has(s("abstract-en")) or fields.any(f=>f.first().any(k=>has(s("abstract-en-"+k)))){
      pagebreak(weak:true)
      if has(g("title_en")){block(width:100%,align(center,strong(g("title_en"))))}
      heading(numbering:none)[Abstract]
      if has(s("abstract-en")){text(lang:"en",s("abstract-en"));parbreak()}
      for (keys,_,l) in fields{let v=keys.map(k=>s("abstract-en-"+k)).filter(has).join([ ]);if has(v){text(lang:"en",[*#l:* #v]);parbreak()}}
    }
    if has(g("keywords_en")){block(width:100%,[*Keywords:* #g("keywords_en")])}
  }
  let keypoints()=if has(s("key-points-known")) or has(s("key-points-contribution")){
    heading(numbering:none)[Puntos clave]
    block(width:100%,stroke:.5pt,inset:8pt)[
      #if has(s("key-points-known")){[*Lo conocido sobre el tema*];parbreak();s("key-points-known");parbreak()}
      #if has(s("key-points-contribution")){[*Qué aporta este estudio*];parbreak();s("key-points-contribution")}
    ]
  }
  let diagram()=section("study-diagram",[Esquema del estudio])
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[Bibliografía]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix(first-new-page:true,hidden:false)=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if not hidden and (i>0 or first-new-page){pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Apéndice],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>if hidden{pdf.artifact([])}else{block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Apéndice #letter#if has(h.body) and h.body!=[Apéndice]{[. #h.body]}]))}
        if cuts.len()==0{heading[Apéndice]}
        oni-run-in-headings(pieces.slice(start,end).join(),levels:(4,5))
      }
    }
  }
  let main-content()={
    let body=s("body")
    let insert()={section(safe("ethics"),[Consideraciones éticas]);section(safe("consent"),[Consentimiento informado]);section("trial-registration",[Registro del ensayo])}
    if has(body) and (safe("ethics"),safe("consent"),"trial-registration").any(k=>has(s(k))){
      let items=body.at("children",default:(body,))
      let i=items.position(x=>x.func()==heading and x.depth<=2 and x.body in ([Métodos],[Material y métodos],[Materiales y métodos],[Methods],[Materials and Methods]))
      if i==none{body;insert()}else{let j=items.slice(i+1).position(x=>x.func()==heading and x.depth<=items.at(i).depth);let stop=if j==none{items.len()}else{i+1+j};items.slice(0,stop).join();insert();items.slice(stop).join()}
    }else if has(body){body}else{insert()}
    s("tables");s("figures")
  }
  let collect(content,images:true,tables:false,move:false,souaprim-only:false,tail:false)={
    let capture-one(f)=context{
      if (f.kind!=image or not images) and (f.kind!=table or not tables){if not souaprim-only{f};return}
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},caption:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<aprim-art>])
      if not souaprim-only{
        if move{block(width:100%,above:6pt,below:6pt,align(center,[#text("--- Véase ")#f.supplement#if n!=none{[ #n]}#text(" aquí ---")]))}else{f}
      }
    }
    show figure.where(kind:image).or(figure.where(kind:table)):f=>if souaprim-only{pdf.artifact(capture-one(f))}else{capture-one(f)}
    if tables or souaprim-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,caption:none,translated:none,note:none,footnotes:none))<aprim-art>]}
        #if tables and not souaprim-only and not tail{block(width:100%,above:6pt,below:6pt,align(center,text("--- Véase la tabla aquí ---")))}
      ])
      if souaprim-only{
        show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
        set heading(bookmarked:false,outlined:false)
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<aprim-souaprim-note>])}
        show image:none
        content
      }else{content}
    }else{content}
  }
  let art(kind,display:false)=context{
    set par.line(numbering:none)
    let items=query(<aprim-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if not display and kind==image and items.len()>0{heading(numbering:none)[Pies de figura]}
    for (i,x) in items.enumerate(){
      if display{
        if i>0{pagebreak(weak:true)}
        if kind==table{
          art-caption(table,x.n,x.caption)
          align(left,table-body(x.body,general:x.note))
        }else{align(center,x.body);if x.n!=none{block(width:100%,strong([Figure #x.n]))}}
      }else if kind==image and x.caption!=none{art-caption(image,x.n,x.caption)}
      if (not display or kind==table) and x.translated!=none{block(x.translated)}
      if not display and kind!=table and x.note!=none{block(x.note)}
      if (not display or kind==table or mode=="figures") and x.footnotes!=none{x.footnotes}
    }
    if kind==image and not display{section("figure-legends",[Pies de figura adicionales])}
  }
  if mode=="title"{title();ident();declarations()}
  else if mode=="keypoints"{keypoints()}
  else if mode=="diagram"{diagram()}
  else if mode=="cover"{title(t:[Carta de presentación]);title();ident();if named{s("cover-letter")}}
  else if mode in ("figures","legends","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>if mode=="tables"{none}else{e}
    if mode!="legends"{title(t:if mode=="tables"{[Tablas]}else{[Figuras]})}
    collect({s("body");s("tables");s("figures")},images:true,tables:true,souaprim-only:true)
    art(if mode=="tables"{table}else{image},display:mode!="legends")
  }
  else if mode=="supplement"{title(t:[Material suplementario]);title();s("supplement");section("supplement-legends",[Pies de material suplementario]);refs()}
  else{
    title()
    if named{ident();declarations()}
    if named and authors.len()>0 and (has(s("abstract")) or has(s("body")) or meta.keywords_list.len()>0){pagebreak(weak:true);title()}
    abstract()
    if has(s("abbreviations")){block([Abreviaturas#footnote(s("abbreviations"))])}
    if has(s("body")) and (has(s("abstract")) or has(s("abstract-en")) or meta.keywords_list.len()>0 or ("objectives","design","methods","results","conclusions","setting","participants","data-sources","study-selection","data-extraction","interventions","main-outcomes").any(k=>has(s("abstract-"+k)) or has(s("abstract-en-"+k)))){pagebreak(weak:true)}
    collect(main-content(),images:true,tables:true,move:true,tail:false)
    for (key,label) in (("funding-blind",[Financiación]),("conflicts-blind",[Conflicto de intereses]),("consent-publication-blind",[Consentimiento para publicación])){
      if not named{section(key,label)}
    }
    section(safe("data-availability"),[Disponibilidad de datos])
    section(safe("ai-declaration"),[Declaración de la IA Generativa y las tecnologías asistidas por IA en el proceso de escritura])
    refs()
    appendix()
    if has(s("key-points-known")) or has(s("key-points-contribution")){pagebreak(weak:true);keypoints()}
    context if query(<aprim-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);art(image)}
    context if query(<aprim-art>).any(m=>m.value.kind==table){pagebreak(weak:true);art(table,display:true)}
    if has(s("study-diagram")){pagebreak(weak:true);diagram()}
    if mode=="complete"{
      context if query(<aprim-art>).any(m=>m.value.kind==image){pagebreak(weak:true);art(image,display:true)}
      section("supplement",[Material suplementario]);section("supplement-legends",[Pies de material suplementario])
      if named{section("cover-letter",[Carta de presentación])}
    }else{
      if has(s("supplement")) or has(s("supplement-legends")){block([El material suplementario se presenta en un archivo separado.])}
      if named and has(s("cover-letter")){block([La carta de presentación se entrega por separado.])}
    }
  }
}
