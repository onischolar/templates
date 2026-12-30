#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):q=>block(inset:(x:2em),{q.body;if q.attribution!=none{align(right,q.attribution)}})
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let tr(en,es,pt)=if meta.lang_code=="es"{es}else if meta.lang_code=="pt"{pt}else{en}
  let named=not meta.is_blind and mode in ("manuscript","accepted","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:1):set align(center)
  
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(style:"italic")
  show figure.where(kind:image):set figure(supplement:tr("Figure","Figura","Figura"))
  show figure.where(kind:table):set figure(supplement:tr("Table","Tabla","Tabela"))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(stroke:none,align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:lead)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("artwork","figures","tables")
  show footnote.entry:e=>if mode in ("artwork","figures","tables"){[]}else{e}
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(t)))}
  let notice(en,es,pt)=block(width:100%,above:6pt,below:6pt,text(style:"italic",tr(en,es,pt)))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none,tr("Reference list (working copy)","Referencias (copia completa)","Referências (cópia completa)"))
      
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (#tr("Corresponding author","Autor de correspondencia","Autor correspondente"))]}#for v in details{linebreak();v}])
      }
    }
    section(tr("Contact details","Datos de contacto","Dados de contacto"),"contact-details")
    section(tr("Present address","Dirección actual","Endereço atual"),"present-address")
  }
  let abstract()={
    heading(numbering:none,tr("Abstract","Resumen","Resumo"))
    s("abstract")
    block([#tr("Keywords","Palabras clave","Palavras-chave"): #meta.keywords_list.join(", ")])
  }
  let declarations()={
    if named{

      section("Funding","funding")

      section("Data availability statement","data-availability")
      section("AI declaration","ai-use")
    }else{

      section("Data availability statement","data-availability-blind")
      section("AI declaration","ai-use-blind")
    }
  }
  let appendix()=if present("appendix"){section(tr("Appendix","Apéndice","Apêndice"),"appendix")}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let alt-line(values)={
    let supplied=values.filter(has)
    if supplied.len()>0{block([Alt text: #supplied.join("; ")])}
    if supplied.len()==0 or values.any(v=>not has(v)){block([Alt text: A distinct image description is required.])}
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[<#upper(tr("Table","Tabla","Tabela")) #n>]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[<#upper(tr("Figure","Figura","Figura")) #n>]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[#tr("Uncaptioned table supplied separately.","Tabla sin título adjunta por separado.","Tabela sem título apresentada separadamente.")]))}
      }
      if source-only{
        set heading(outlined:false)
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
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if captions-only and rows.len()>0{pagebreak(weak:true);heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#emph[#if kind==image{tr("Figure","Figura","Figura")}else{tr("Table","Tabla","Tabela")} #r.n. #if r.title!=none{r.title}]])}
      if captions-only{caption}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={s("body");s("figures");s("tables");appendix()}
  let title-block()={
    title()
    if has(g("word_count")){block([#tr("Word count","Número de palabras","Número de palavras"): #g("word_count")])}
  }
  let coi()={
    heading(numbering:none,tr("Competing interests","Conflictos de intereses","Conflitos de interesse"))
    if named{s("conflicts")}else{s("conflicts-blind")}
  }
  if mode=="artwork"{
    title(t:tr("Tables and Figures","Tablas y figuras","Tabelas e figuras"))
    capture(main-text(),source-only:true,tables:true,images:true)
    deferred(table);pagebreak(weak:true);deferred(image,artwork:true)
    section(tr("Table sources","Fuentes de las tablas","Fontes das tabelas"),"table-legends")
    section(tr("Figure sources","Fuentes de las figuras","Fontes das figuras"),"figure-legends")
  }else if mode=="title" or mode=="cover"{
    title-block();identity();coi()
    if named{
      section(tr("Academic post","Cargo académico","Cargo académico"),"academic-post")
      section(tr("Acknowledgements","Agradecimientos","Agradecimentos"),"acknowledgements")
      section(tr("Financial support","Apoyo financiero","Apoio financeiro"),"funding")
      if mode=="cover"{s("cover-letter")}
    }
  }else if mode=="supplement"{
    title(t:tr("Supplementary material","Material suplementario","Material suplementar"));s("supplement");refs()
  }else{
    title-block()
    if named{identity()}
    if mode=="complete"{coi()}
    abstract()
    if mode=="accepted"{capture(main-text(),tables:true)}else{main-text()}
    if named and mode=="complete"{section(tr("Academic post","Cargo académico","Cargo académico"),"academic-post");section(tr("Acknowledgements","Agradecimientos","Agradecimentos"),"acknowledgements");section(tr("Financial support","Apoyo financiero","Apoio financeiro"),"funding")}
    else if present("acknowledgements") or present("conflicts") or present("funding"){notice("Author acknowledgements and declarations are supplied on the separate title page.","Los agradecimientos y las declaraciones se adjuntan en la portada separada.","Os agradecimentos e as declarações são apresentados na folha de rosto separada.")}
    if named{section(tr("Data availability","Disponibilidad de datos","Disponibilidade de dados"),"data-availability");section(tr("AI declaration","Declaración de IA","Declaração de IA"),"ai-use")}
    else{section(tr("Data availability","Disponibilidad de datos","Disponibilidade de dados"),"data-availability-blind");section(tr("AI declaration","Declaración de IA","Declaração de IA"),"ai-use-blind")}
    if mode=="complete"{refs()}else if present("bibliography") or present("bib_manual"){notice("References are in the notes; the reference list is retained in the complete copy.","Las referencias están en las notas; la lista bibliográfica se conserva en la copia completa.","As referências estão nas notas; a lista bibliográfica permanece na cópia completa.")}
    if mode=="accepted"{deferred(table);deferred(image,artwork:true)}
    section(tr("Figure sources","Fuentes de las figuras","Fontes das figuras"),"figure-legends")
    section(tr("Table sources","Fuentes de las tablas","Fontes das tabelas"),"table-legends")
    if present("supplement"){
      if mode=="complete"{section(tr("Supplementary material","Material suplementario","Material suplementar"),"supplement")}
      else{notice("Supplementary material is supplied separately.","El material suplementario se adjunta por separado.","O material suplementar é apresentado separadamente.")}
    }
  }
}
