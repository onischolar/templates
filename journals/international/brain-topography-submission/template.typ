#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(quote-inset:(left:.5in))
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=3.8pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:10pt)
  show heading:set block(width:100%,above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading:set par(first-line-indent:0pt)
  show quote.where(block:true):set text(size:10pt)
  show quote.where(block:true):set par(leading:lead,spacing:lead)
  set figure(gap:6pt)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:f=>context block(width:100%,sticky:f.position==top,[#strong[#f.supplement #f.counter.display(f.numbering)] #f.body])
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:4pt,align:left+top)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(gap:6pt,clearance:12pt)
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()={if has(meta.title){block(width:100%,below:lead,align(center,text(size:10pt,weight:"bold",meta.title)))}}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address","email","phone","orcid").map(k=>a.at(k,default:"")).filter(has)
      if a.at("corresponding",default:false){details.push("Corresponding author")}
      block(width:100%,[#strong(a.name)#if details.len()>0{[: #details.join("; ")] }])
    }
    section("Contact details","contact-details")
  }
  let appendix()=if present("appendix"){{
    set heading(supplement:[Appendix],numbering:"A.1")
    counter(heading).update(0)
    show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,align(left,strong([Appendix #counter(heading).display(h.numbering). #h.body])))
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      counter(math.equation).update(0)
      {
        set math.equation(numbering:n=>[(#numbering("A",i+1)#n)])
        if starts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        {
          if f.kind==image{{
            show figure.caption:c=>context block(width:100%,[#strong[#c.supplement #c.counter.display(c.numbering)]])
            f
          }}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Table #n here]))}
        }
      }else{f}
    }
    show table:t=>{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>];block(width:100%,above:6pt,below:6pt,align(center,[Insert uncaptioned table here]))}
    body
  }
  let table-body(body)=context{
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{let mark=numbering("a",counter("export-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]}
      }
      body
    }
    context{for m in query(selector(<export-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show footnote.entry:e=>context{if not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  show: oni-figures.with(layout:p=>if p.kind==table{p.words;if p.above{p.captions;v(6pt,weak:true)};table-body(p.body);if not p.above{v(6pt,weak:true);p.captions};if p.note!=none{block(p.note)}}else{oni-figure-layout(p)})
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure legends]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and (i>0 or mode=="manuscript")) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n] #if r.title!=none{r.title}])}
      if captions-only{caption;}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          if r.n==none{r.body}else{oni-figure(r.body,kind:image,caption:r.title)}
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let body()={oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables")}
  let declarations()={
    if present("body") or present("abstract") or ("funding","conflicts","ethics","data-availability","author-contributions").any(present){
      heading(numbering:none)[Statements and Declarations]
      for (label,key) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Code availability","code-availability"),("Author contributions","author-contributions")){
        let k=if named{key}else{key+"-blind"}
        if key in ("conflicts","data-availability"){heading(numbering:none,label);s(k);parbreak()}else{section(label,k)}
      }
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let head()={title();identity();if named{section("Title note","source-note");section("Acknowledgements","acknowledgements")}}
  if mode=="title"{head();return}
  if mode=="supplement"{title();block[Brain Topography];identity();heading(numbering:none)[Supplementary information];set figure(numbering:"S1");set math.equation(numbering:"(S1)");s("supplement");section("Supplementary material captions","supplementary-caption");refs();return}
  head()
  if present("abstract") or has(meta.at("trial_registration",default:"")){heading(numbering:none)[Abstract];s("abstract");if has(meta.at("trial_registration",default:"")){block([Trial registration: #meta.trial_registration])}}
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(" · ")])}
  capture(body())
  section("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
  section("Additional notes","notes")
  declarations()
  refs()
  deferred(table,artwork:true)
  section("Table legends","table-legends")
  deferred(image,captions-only:true)
  section("Additional figure legends","figure-legends")
  appendix()
  if present("supplement") or present("supplementary-caption"){if mode=="complete"{section("Supplementary information","supplement");section("Supplementary material captions","supplementary-caption")}else{block[Supplementary information is supplied separately.]}}
}
