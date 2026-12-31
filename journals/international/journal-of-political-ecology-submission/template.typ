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
  set page(paper:"us-letter",margin:3cm,numbering:none)
  set page(header:context{if counter(page).get().first()>1{set text(size:9pt);align(left,[#if named and people.len()>0{people.first().name} #h(1fr) #g("short_title")])}},footer:context{if counter(page).get().first()>1{set text(size:9pt);[Journal of Political Ecology #h(1fr) #g("volume")];align(center,counter(page).display("1"))}}) if mode=="complete"
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=2pt
  set par(first-line-indent:1cm,leading:lead,spacing:2pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:8pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:5):set text(size:11pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top,separator:[. ])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:2pt)
  show figure:set block(above:8pt,below:8pt)
  set table(inset:4pt,align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set par(first-line-indent:0pt)
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))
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
    if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:2pt,hanging-indent:1cm)}else{s("bib_manual")}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
    section("Résumé","abstract-fr")
    if has(g("keywords_fr")){block([Mots-clés: #g("keywords_fr")])}
    section("Resumen","abstract-es")
    if has(g("keywords_es")){block([Palabras claves: #g("keywords_es")])}
    section("Abstract in another language","abstract-other")
  }
  let blind-section(t,k)=if named{section(t,k)}else{section(t,k+"-blind")}
  let declaration(t,k,fallback:none)={
    let value=if named{s(k)}else{s(k+"-blind")}
    heading(numbering:none,t)
    if has(value){value}else if fallback!=none{fallback}
    parbreak()
  }
  let body()={
    {
      set heading(numbering:"1.")
      set par(first-line-indent:(amount:1cm,all:true))
      show heading.where(level:2):set heading(numbering:none)
      show heading.where(level:3):set heading(numbering:none)
      s("body")
    }
    if present("appendix"){counter(heading).update(0);set heading(numbering:"A.");s("appendix")}
    section("Supplementary material","supplement");s("supplementary")
    s("figures")
    s("tables")
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:1pt,spacing:2pt,first-line-indent:0pt)
  
  if mode=="title"{title();identity()}
  else{
    title()
    if named{identity();}
    abstract()
    body()
    if named{section("Acknowledgements","acknowledgements");section("Funding","funding");section("Author contributions","author-contributions")}
    section("Data availability statement","data-availability")
    blind-section("Conflicts of interest","conflicts")
    blind-section("Ethics approval","ethics")
    blind-section("Consent","consent")
    blind-section("AI disclosure","ai-use")
    section("Endnotes","endnotes")
    refs()
    if named{section("Author biographies","biography")}
  }
}
