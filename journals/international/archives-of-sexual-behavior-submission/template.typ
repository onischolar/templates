#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context align(right,str(counter(page).get().first())),footer:none)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold",style:"normal")
  show heading.where(level:3):set text(weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show quote.where(block:true):set text(size:12pt)
  show quote.where(block:true):set par(leading:lead,spacing:lead)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ])
  show figure.caption:set text(size:12pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(inset:4pt,align:left+top)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(gap:6pt,clearance:12pt)
  let section(title,k)=if present(k){heading(numbering:none,title);s(k);parbreak()}
  let title()={
    if meta.at("article_type",default:"Research article")=="Brief Report"{block(width:100%,align(left,[Brief Report]))}
    if has(meta.title){block(width:100%,below:lead,align(center,strong(meta.title)))}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let degrees=meta.at("author_degrees",default:"").split(";").map(str.trim)
    for (i,a) in people.enumerate(){
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      let details=units+("department","location","address").map(k=>a.at(k,default:"")).filter(has)
      let degree=degrees.at(i,default:"")
      block(width:100%,[#strong(a.name)#if has(degree){[, #degree]}#if details.len()>0{footnote(numbering:"1",details.join("; "))}])
    }
    let chosen=people.find(a=>a.at("corresponding",default:false))
    if chosen==none{chosen=people.find(a=>has(a.at("email",default:"")))}
    if chosen!=none{
      let contact=("address","phone","email").map(k=>chosen.at(k,default:"")).filter(has)
      block([Proofs and correspondence: #chosen.name#if contact.len()>0{[: #contact.join("; ")]}])
    }
    section("Contact details","contact-details")
  }
  let appendix()=if present("appendix"){{set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0);s("appendix")}}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Table #n appears after references.])}
          else{block(width:100%,above:6pt,below:6pt,[Figure #n appears after references.])}
        }
      }else if not source-only{f}
    }
    if source-only{
      show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none,supplement:[Figure],alt:i.at("alt",default:none),alt-values:graphic-alt(i)))<submission-art>])
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table appears after the manuscript.]))}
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
  show footnote.entry:e=>context{if not query(<export-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
  show: oni-figures.with(layout:p=>if p.kind==table{p.words;if p.above{p.captions;v(6pt,weak:true)};table-body(p.body);if not p.above{v(6pt,weak:true);p.captions};if p.note!=none{block(p.note)}}else{oni-figure-layout(p)})
  let deferred(kind, artwork:false, captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure legends]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and (mode=="manuscript" or i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,align(if kind==table{center}else{left},[#strong[#if kind==image{r.supplement}else{[Table]} #r.n] #if r.title!=none{r.title}]))}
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
  let body()={oni-run-in-headings(s("body"),levels:(4,5));s("figures");s("tables");appendix()}
  let declarations()={
    heading(numbering:none)[Compliance with Ethical Standards]
    for (lab,k) in (("Ethics approval","ethics"),("Informed consent","consent")){
      section(lab,if named{k}else{k+"-blind"})
    }
    heading(numbering:none)[Declarations]
    for (lab,k) in (("Funding","funding"),("Conflicts of interest/Competing interests","conflicts"),("Availability of data and material","data-availability"),("Code availability","code-availability")){
      let key=if named{k}else{k+"-blind"}
      heading(level:2,numbering:none,lab)
      if present(key){s(key)}else if named{[Not provided.]}else{[Not disclosed for anonymous review.]}
      parbreak()
    }
    section("Authors’ contributions",if named{"author-contributions"}else{"author-contributions-blind"})
  }
  let cover()=if named{
    section("Cover letter","cover-letter")
    section("Author note","author-note")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  if mode=="title"{
    set page(header:none,footer:none)
    title();identity();if named{section("Acknowledgments","acknowledgements");section("Author note","author-note")};return
  }
  if mode=="cover-letter"{set page(header:none,footer:none);title();identity();cover();return}
  if mode=="declarations"{title();if named{identity()};declarations();return}
  if mode=="figures"{capture(body(),source-only:true,tables:true);deferred(image,artwork:true);return}
  if mode=="tables"{capture(body(),source-only:true,tables:true);deferred(table,artwork:true);return}
  if mode=="supplement"{title();heading(numbering:none)[Supplementary information];s("supplement");refs();return}
  {
    set page(header:none,footer:none)
    title()
    if named{identity();section("Acknowledgments","acknowledgements");section("Author note","author-note");if mode=="complete"{section("Cover letter","cover-letter")}}
  }
  if present("body") or present("abstract") or present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    counter(footnote).update(0)
  }
  if present("abstract") or meta.keywords_list.len()>0{
    if present("abstract"){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")}}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
    if present("body"){pagebreak(weak:true)}
  }
  if mode=="complete"{body()}else{capture(body(),tables:true)}
  section("Use of generative AI",if named{"ai-declaration"}else{"ai-declaration-blind"})
  section("Additional notes","notes")
  declarations()
  refs()
  if mode!="complete"{
    context if query(<submission-art>).any(m=>m.value.kind==image){pagebreak(weak:true)}
    deferred(image,captions-only:true)
    deferred(image,artwork:true)
    deferred(table,artwork:true)
  }
  section("Additional figure legends","figure-legends")
  section("Table legends","table-legends")
  if named and mode!="complete" and present("cover-letter"){block([Cover letter is supplied separately.])}
  if present("supplement"){
    if mode=="complete"{section("Supplementary information","supplement")}
    else{block([Supplementary information is supplied separately.])}
  }
}
