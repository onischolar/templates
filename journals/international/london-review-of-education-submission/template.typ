#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:12pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:8pt,below:8pt)
  set table(inset:4pt,align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set par(first-line-indent:0pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:12pt,weight:"bold",meta.title)))
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      block(width:100%,below:4pt,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}])
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      for u in aff{block(u)}
      for k in ("department","address","location","email","orcid"){if has(a.at(k,default:"")){block(a.at(k))}}
    }
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
    
  }
  let blind-section(t,k)=if named{section(t,k)}else{section(t,k+"-blind")}
  let declaration(t,k,fallback:none)={
    let value=if named{s(k)}else{s(k+"-blind")}
    heading(numbering:none,t)
    if has(value){value}else if fallback!=none{fallback}
    parbreak()
  }
  let body()={
    s("body")
    if present("appendix"){counter(heading).update(0);set heading(numbering:"A.");s("appendix")}
    section("Supporting information","supplement");s("supplementary")
    s("figures")
    s("tables")
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  let note-counter=counter("export-endnotes")
  show footnote:f=>context{
    note-counter.step()
    context{let n=note-counter.get().first();[#super(str(n))#metadata((n:n,body:f.body))<export-note>]}
  }
  show footnote.entry:e=>none
  let notes()=context{
    let entries=query(<export-note>).map(v=>v.value)
    if entries.len()>0 or present("endnotes"){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#e.n. #e.body])}
      s("endnotes")
    }
  }
  let image-description(c)={if c==none{return ()};if c.func()==image{return (c.at("alt",default:none),)};let kids=c.at("children",default:());if c.has("body"){kids.push(c.body)};kids.map(image-description).flatten()}
  show: oni-figures.with(layout:p=>{
    oni-figure-layout(p)
    if p.kind==image{let alts=image-description(p.body).filter(has).filter(v=>v!=number-text(p.title));block(width:100%,above:3pt,[Alt text: #if alts.len()>0{alts.join("; ")}else{[Description not supplied.]}])}
  })
  if mode=="title"{title();identity()}
  else{
    title()
    if named{identity();pagebreak(weak:true)}
    abstract()
    body()
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")}
    section("Data availability statement","data-availability")
    declaration("Conflicts of interest","conflicts")
    declaration("Ethics approval","ethics",fallback:[N/A])
    declaration("Consent for publication","consent",fallback:[N/A])
    blind-section("AI disclosure","ai-use")
    notes()
    refs()
    if named{section("Author biographies","biography")}
  }
}
