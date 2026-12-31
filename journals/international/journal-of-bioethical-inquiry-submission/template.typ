#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(x:2em))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=8.7pt
  let paragraph-gap=8.7pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:8.7pt,below:8.7pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"normal",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:8.7pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode=="figures"
  show footnote.entry:e=>context{if mode!="figures" and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[References]
      
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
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
    if present("abstract"){
      heading(numbering:none)[Abstract]
      s("abstract")
      if present("trial-registration"){parbreak();s("trial-registration")}
    }else if present("trial-registration"){section("Trial registration","trial-registration")}
    if meta.keywords_list.len()>0{block([#strong[Keywords] #meta.keywords_list.join("; ")])}
    if present("abstract-translated"){
      section("Translated abstract","abstract-translated")
      if g("translation_certified",d:false){block(text(style:"italic",[This translation is supplied and certified by the authors for readers’ convenience; the published English abstract remains the version of record for citation.]))}
    }
  }
  let appendix()=if present("appendix"){
    let doc=s("appendix")
    let nodes=doc.fields().at("children",default:(doc,))
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{
      for k in (image,table){counter(figure.where(kind:k)).update(0)}
      counter(math.equation).update(0)
      h
    }
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    if not nodes.any(h=>h.func()==heading and h.fields().at("depth",default:1)==1){heading[Additional material]}
    doc
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body)={
    show figure.where(alt:none):set figure(alt:"Description not supplied.")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let original=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let descriptions=actual-alt(original,cap)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((n:n,body:original,title:cap,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<mil-art>])
    }
    set heading(outlined:false,bookmarked:false)
    show figure.where(kind:table):none
    show table:none
    show selector(text).or(raw,line,heading,ref,math.equation,list,enum,parbreak,pagebreak):none
    show quote:q=>q.body
    show footnote:none
    pdf.artifact(body)
  }
  let artwork()=context{
    for (i,r) in query(<mil-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      {
        set figure(supplement:r.supplement,numbering:_=>r.n,alt:r.alt)
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}
      r.translated
      r.note
      r.footnotes
    }
  }
  let main-text()={s("body");s("figures");s("tables");appendix()}
  let notes()=context{
    if present("notes"){heading(numbering:none)[Notes];s("notes")}
  }
  let title-block()={
    if has(g("issue")){block(g("issue"))}
    if has(g("article_category")){block(g("article_category"))}
    title()
    if has(g("subtitle")){block(strong(g("subtitle")))}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let declarations()={
    heading(numbering:none)[Declarations]
    for (t,k) in (("Ethics approval","ethics"),("Funding","funding"),("Competing interests","conflicts"),("Consent","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Authorship","author-contributions")){
      heading(level:2,numbering:none,t)
      if present(k){s(k);parbreak()}
      
      else if k=="conflicts" and g("no_conflicts",d:false){[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.];parbreak()}
      else if k=="funding" and g("no_funding",d:false){[The author(s) received no financial support for the research, authorship, and/or publication of this article.];parbreak()}
    }
    section("AI statement","ai-declaration")
  }
  let author-statements()={
    section("Acknowledgments","acknowledgements")
    declarations()
    section("Author information","biography")
  }
  if mode=="figures"{
    title(t:[Figures])
    capture(main-text())
    artwork()
    section("Figure captions","figure-legends")
    notes()
  }else if mode=="title"{
    title-block()
    if named{identity()};abstract();if named{author-statements()}
    notes()
  }else if mode=="cover"{
    title-block()
    if named{identity();section("Cover Letter","cover-letter")}
    notes()
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");notes();refs()
  }else{
    title-block()
    if named{
      identity()
      if mode=="complete"{author-statements()}
      if present("body") or present("abstract"){pagebreak(weak:true);title();if has(g("subtitle")){block(strong(g("subtitle")))}}
    }
    abstract()
    main-text()
    if named{
      section("Ethics approval","ethics")
      section("Funding","funding")
    }
    section("Abbreviations","abbreviations")
    if named and mode!="complete" {
      if ("acknowledgements","funding","conflicts","data-availability","ethics","consent","consent-publication","ai-declaration","biography","author-contributions").any(present) or g("no_conflicts",d:false) or g("no_funding",d:false){
        notice("Author declarations and acknowledgments are supplied on the separate title page.","作者声明和致谢随独立题页另交。","作者聲明和致謝隨獨立題頁另交。")
      }
    }
    else if not named{
      section("Competing interests","conflicts-blind")
      section("Funding","funding-blind")
      section("Availability of data and materials","data-availability-blind")
      section("Ethical considerations","ethics-blind")
      section("Consent to participate","consent-blind")
      section("Consent for publication","consent-publication-blind")
      section("AI statement","ai-declaration-blind")
    }
    section("Figure captions","figure-legends")
    section("Table captions","table-legends")
    if mode=="complete"{
      section("Supplementary material","supplement")
      if named{section("Cover Letter","cover-letter")}
    }else{
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
    }
    notes()
    refs()
  }
}
