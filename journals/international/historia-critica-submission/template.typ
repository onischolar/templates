#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","proposal","revised","complete","title","cover","response")
  let people=if named{meta.authors}else{()}
  let es=meta.lang_code=="es"
  let tr(en,sp)=if es{sp}else{en}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:3cm,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=1.8pt
  let paragraph-gap=6pt
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
  show quote.where(block:true):set text(size:11pt)
  show quote.where(block:true):q=>block(inset:(left:.5in,right:.5in),[“#q.body”#if q.attribution!=none{align(right,[— #q.attribution])}])
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
  show heading.where(level:2):set block(above:8pt,below:8pt)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(weight:"bold",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:tr([Figure],[Figura]))
  show figure.where(kind:table):set figure(supplement:tr([Table],[Tabla]))
  show figure.where(kind:image):set figure.caption(position:bottom)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1.5pt,spacing:1.5pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:1.5pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","tables","captions")
  show footnote.entry:e=>context{if mode not in ("artwork","tables","captions") and not query(<submission-source-footnote>).any(x=>x.value==e.note.location()) and not query(<export-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("a",n)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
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
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual") or present("primary-sources"){
      heading(numbering:none,tr([Bibliography],[Bibliografía]))
      if present("primary-sources"){
        heading(level:2,numbering:none,tr([Primary sources],[Fuentes primarias]));text(size:11pt,s("primary-sources"))
        if present("bibliography") or present("bib_manual"){heading(level:2,numbering:none,tr([Secondary sources],[Fuentes secundarias]))}
      }
      if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:1.65pt,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{text(size:11pt,s("bib_manual"))}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    if ("abstract","abstract-objective","abstract-methods","abstract-conclusions","abstract-originality").any(present){heading(numbering:none,tr([Abstract],[Resumen]))}
    for (label,k) in ((tr("Objective/context","Objetivo/contexto"),"abstract-objective"),(tr("Methodology","Metodología"),"abstract-methods"),(tr("Originality","Originalidad"),"abstract-originality"),(tr("Conclusions","Conclusiones"),"abstract-conclusions")){if present(k){block([#strong(label+":") #s(k)])}}
    s("abstract")
    if meta.keywords_list.len()>0{block(width:100%,[#strong(tr([Keywords:],[Palabras clave:])) #meta.keywords_list.join("; ")])}
    if ("abstract-en","abstract-en-objective","abstract-en-methods","abstract-en-conclusions","abstract-en-originality").any(present){
      heading(numbering:none)[Abstract]
      for (label,k) in (("Objective/context","abstract-en-objective"),("Methodology","abstract-en-methods"),("Originality","abstract-en-originality"),("Conclusions","abstract-en-conclusions")){if present(k){block([#strong(label+":") #s(k)])}}
      s("abstract-en")
    }
    if meta.keywords_en_list.len()>0 and (es or meta.keywords_en_list!=meta.keywords_list){block(width:100%,[*Keywords:* #meta.keywords_en_list.join("; ")])}
    if ("abstract-es","abstract-es-objective","abstract-es-methods","abstract-es-conclusions","abstract-es-originality").any(present){
      heading(numbering:none)[Resumen]
      for (label,k) in (("Objetivo/contexto","abstract-es-objective"),("Metodología","abstract-es-methods"),("Originalidad","abstract-es-originality"),("Conclusiones","abstract-es-conclusions")){if present(k){block([#strong(label+":") #s(k)])}}
      s("abstract-es")
    }
    if has(g("keywords_es")){block(width:100%,[*Palabras clave:* #g("keywords_es")])}
  }
  let appendix()=if present("appendix"){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:tr("Appendix","Apéndice"))
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([#tr("Appendix","Apéndice") #letter. #h.body]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,tr("Additional material","Material adicional"))}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[\[#tr("Table","Tabla") #n #tr("about here","aproximadamente aquí")\]])}
          else{block(width:100%,above:6pt,below:6pt,[\[#tr("Figure","Figura") #n #tr("about here","aproximadamente aquí")\]])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table appears after the references.]))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if captions-only and rows.len()>0 and mode!="captions"{pagebreak(weak:true);heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#r.supplement #r.n. #if r.title!=none{r.title}])}
      if captions-only{caption}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{number-text(r.supplement)+" "+if r.n==none{""}else{str(r.n)}})
          show figure.where(kind:image):set figure(supplement:r.supplement)
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)};if r.note!=none{block(r.note)};if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={
    {
      set heading(numbering:"1.1")
      show heading.where(level:1):h=>if lower(number-text(h.body)) in ("introduction","introducción","introdução","conclusion","conclusions","conclusión","conclusiones","conclusão"){
        counter(heading).update((n,..rest)=>(calc.max(0,n - 1),))
        block(width:100%,sticky:true,strong(h.body))
      }else{h}
      s("body")
    }
    appendix();s("figures");s("tables")
  }
  let title-block()={title();if has(g("translated_title")){title(t:g("translated_title"))}}
  let coi()=if named{section("Competing interests","conflicts")}else{section("Competing interests","conflicts-blind")}
  let captions()={deferred(image,captions-only:true);section("Additional figure captions","figure-legends")}
  if mode in ("artwork","captions","tables"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Illustration captions]}else{[Illustrations]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table);section("Table notes","table-legends")}
    else if mode=="captions"{captions();if not meta.is_blind{section("Permissions","permissions")}}
    else{deferred(image,artwork:true)}
  }else if mode=="abstract"{title-block();abstract()}
  else if mode=="title"{title-block();identity();coi();if named{section(tr("Academic qualifications and research group","Títulos académicos y grupo de investigación"),"academic-profile");section(tr("Two recent publications","Dos últimas publicaciones"),"recent-publications");section(tr("Origin of article and project","Procedencia del artículo y proyecto"),"project-origin");section(tr("Funding","Financiación"),"funding");section(tr("Author biography","Biografía"),"biography");section(tr("Acknowledgements","Agradecimientos"),"acknowledgements")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");s("supplementary")}
  else if mode=="cover"{if named{section("Cover letter","cover-letter")}}
  else if mode=="response"{if named{section("Response to reviewers","reviewer-response")}}
  else{
    title-block()
    if named{identity();if mode=="complete"{section(tr("Academic qualifications and research group","Títulos académicos y grupo de investigación"),"academic-profile");section(tr("Two recent publications","Dos últimas publicaciones"),"recent-publications");section(tr("Origin of article and project","Procedencia del artículo y proyecto"),"project-origin");section(tr("Funding","Financiación"),"funding");section(tr("Author biography","Biografía"),"biography");section(tr("Acknowledgements","Agradecimientos"),"acknowledgements")}}
    abstract()
    main-text()
    if mode=="complete" and named{coi();section(tr("AI disclosure","Declaración de IA"),"ai-use");section("Contribuciones de autoría","author-contributions");section("Ética y consentimiento","ethics")}
    else{coi();section(tr("AI disclosure","Declaración de IA"),"ai-use-blind")}
    
    refs()

    section("Table notes","table-legends")
    if mode=="complete" and not meta.is_blind{section("Permissions","permissions")}
    if mode=="complete"{section("Supplementary material","supplement");s("supplementary");if named{section("Cover letter","cover-letter");section("Response to reviewers","reviewer-response")}}
    else if present("supplement") or present("supplementary"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
    section("Figure captions","figure-legends")
  }
}
