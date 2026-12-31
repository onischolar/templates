#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"main")
  let tr(es,en)=if meta.lang_code=="es"{es}else{en}
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading:set par(first-line-indent:0pt)
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figura])
  show figure.where(kind:table):set figure(supplement:[Tabla])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:4pt,align:left+top)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("hm-note").step()
    context{let n=counter("hm-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<hm-note>]}
  }
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering!="1"{e}
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()=block(width:100%,below:lead,align(center,strong(meta.title)))
  let notes()=context{
    let entries=query(<hm-note>)
    if entries.len()>0 or present("notes"){heading(numbering:none)[Notas];for e in entries{block(width:100%,above:lead,[#e.value.n. #e.value.body])};s("notes")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(a.name)
      for u in a.at("affiliation_list",default:()).map(v=>v.name).filter(has).dedup(){block(u)}
      if has(a.at("email",default:"")){block(a.email)}
    }
    section("Datos de contacto","contact-details")

  }
  let appendix()=if present("appendix"){{set heading(supplement:[Anexo],numbering:"A.1");counter(heading).update(0);s("appendix")}}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Table #n placed here. #if p!=none{p.title;if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note}}])}
          else{block(width:100%,above:6pt,below:6pt,[Figura #n: inserción aquí. #if p!=none{p.title;if p.translated!=none{linebreak();p.translated};if p.note!=none{linebreak();p.note}}]);let alts=descriptions.filter(has);if alts.len()>0{block([Texto alternativo: #alts.join("; ")])}}
        }
      }else if not source-only{f}
    }
    if source-only{
      show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,supplement:[Figura],alt:i.at("alt",default:none),alt-values:graphic-alt(i)))<submission-art>])
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}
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
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Pies de figura]}else{[Títulos de tablas]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{if r.alt-values.filter(has).len()>0{block([Texto alternativo: #r.alt-values.filter(has).join("; ")])}}}else if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          if r.n==none{r.body}else{oni-figure(r.body,kind:image,caption:r.title)}
        }
        if r.alt-values.filter(has).len()>0{block([Texto alternativo: #r.alt-values.filter(has).join("; ")])}
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let body()={s("body");s("figures");s("tables");appendix()}
  if mode=="title"{title();identity();return}
  if mode=="figures"{capture(body(),source-only:true);deferred(image,artwork:true);return}
  if mode=="supplement"{heading[Material complementario];s("supplement");notes();return}
  title()
  if named{identity()}
  section("Resumen","abstract")
  if meta.keywords_list.len()>0{block(width:100%,[*Palabras clave:* #meta.keywords_list.join(", ")])}
  if mode=="complete"{body()}else{capture(body())}
  section("Pies de figura","figure-legends")
  if named{section("Agradecimientos","acknowledgements");section("Financiación","funding")}
  notes()
  let entries=slots.at("bib_entries",default:()).filter(e=>not (e.type in ("article-newspaper","manuscript","speech")))
  if present("bib_manual") or entries.len()>0 or present("archival-sources") or present("abbreviations"){
    heading[Siglas y Referencias]
    if has(s("abbreviations")){s("abbreviations");parbreak()}
    if has(s("archival-sources")){s("archival-sources");parbreak()}
    if has(s("bib_manual")){{set par(first-line-indent:0pt,hanging-indent:.5in);s("bib_manual");parbreak()}}
    oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.5in,leading:lead,entry-spacing:lead)
  }
  if present("supplement"){
    if mode=="complete"{section("Material complementario","supplement")}
    else{block([El material complementario se entrega por separado. Seleccione Supplement para exportarlo.])}
  }
}
