#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete")
  let people=if named{meta.authors}else{()}
  set document(title:if mode=="supplement"{[Supplementary Material]}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(left:64.1pt,right:59.05pt,top:56.9pt,bottom:56.9pt),foreground:context pdf.artifact({
    if counter(page).get().first()==1{place(top+left,dx:64.1pt,dy:20.1pt,image("frontiers-word-mark.png",width:108.85pt))}
    place(top+right,dx:-66pt,dy:745pt,text(size:12pt,str(counter(page).get().first())))
  }))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt)
  let lead=4.2pt
  let paragraph-gap=16.2pt
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:true)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"regular")
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:4.2pt,spacing:4.2pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if mode in ("figures","tables") or query(<inline-result-note>).any(m=>m.value==e.note.location()) or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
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
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p);if p.kind==image and mode=="complete"{let a=actual-alt(p.body,p.title).filter(has).dedup();if a.len()>0{block([Alt text: #a.join("; ")])}}}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(left,strong(text(size:18pt,t))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true)
      heading(numbering:none,[References])
      if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    let moved=people.filter(a=>has(a.at("present_address",default:"")))
    if people.len()>0{block(width:100%,align(left,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if a.at("equal_contribution",default:false){super("†")}#if a in moved{super(numbering("a",moved.position(v=>v==a)+1))}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    for (i,a) in moved.enumerate(){block([#super(numbering("a",i+1)) Present address: #a.name — #a.present_address])}
    if people.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally to this work.])}
    if has(g("short_title")){block([Short title: #g("short_title")])}
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biographies","biography")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let appendices-here()=if present("appendix"){pagebreak(weak:true);appendix()}
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Table #n appears at the end of the manuscript.])}
          else{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately.])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[Uncaptioned table appears at the end of the manuscript.])}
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
        show footnote.entry:none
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
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{if has(caption){table-body(caption)};if kind==image and r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
        if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }
  let body-flow(x)=if has(x){
    set heading(numbering:"1.1")
    let pieces=x.at("children",default:(x,))
    let meth=pieces.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)).contains("method"))
    let stop=pieces.enumerate().find(((i,h))=>meth!=none and i>meth and h.func()==heading and h.depth==1)
    let at=if stop==none{pieces.len()}else{stop.first()}
    let in-results=false
    for (i,p) in pieces.enumerate(){
      if i==at{section("Ethics approval",if meta.is_blind{"methods-ethics-blind"}else{"methods-ethics"});section("Generative AI use",if meta.is_blind{"ai-methods-blind"}else{"ai-methods"})}
      if p.func()==heading and p.depth==1{in-results=lower(number-text(p.body)) in ("results","results and discussion")}
      if in-results{show footnote:f=>context[#h(.15em)\(#f.body\)#metadata(f.location())<inline-result-note>];p}else{p}
    }
    if at==pieces.len(){section("Ethics approval",if meta.is_blind{"methods-ethics-blind"}else{"methods-ethics"});section("Generative AI use",if meta.is_blind{"ai-methods-blind"}else{"ai-methods"})}
  }
  let main-text()={body-flow(s("body"));s("figures");s("tables");appendix()}
  let declarations()={
    if named{section("Author Contributions","author-contributions");section("Funding","funding");if present("acknowledgements") or present("ai-declaration"){heading(numbering:none)[Acknowledgments];if present("acknowledgements"){s("acknowledgements");parbreak()};if present("ai-declaration"){s("ai-declaration");parbreak()}};section("Author note","author-note")}
    else{section("Acknowledgments","ai-declaration-blind")}
    for (t,k,b) in (("Conflict of Interest Statement","conflicts","conflicts-blind"),("Ethics Statement","ethics","ethics-blind"),("Consent","consent","consent-blind"),("Data Availability Statement","data-availability","data-availability-blind")){section(t,if meta.is_blind{b}else{k})}
    if named{section("Consent to participate","consent-participate");section("Consent for publication","consent-publication")}
  }
  if mode in ("figures","tables"){
    title(t:if mode=="figures"{[Figures]}else{[Tables]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode=="figures")
    if mode=="tables"{deferred(table);section("Table captions","table-legends")}
    else{deferred(image,artwork:true);section("Figure captions","figure-legends")}
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement")
  }else{
    text(size:10pt,style:"italic",g("article_type",d:"Original Research"));title()
    if named{identity()}
    context {let rows=query(<submission-art>).map(m=>m.value);let f=rows.filter(r=>r.kind==image).len();let t=rows.filter(r=>r.kind==table).len();block(text(size:10pt)[#if has(g("word_count")){[Word count: #g("word_count"). ]}Figures: #f. Tables: #t.])}
    {
      set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},number-align:left,number-clearance:8pt)
      abstract()
      capture(main-text(),tables:true)
      section("Abbreviations","abbreviations")
      declarations()
      refs()
    }
    deferred(image,captions-only:mode!="complete",artwork:mode=="complete")
    section("Figure captions","figure-legends")
    deferred(table);section("Table captions","table-legends")
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Scope statement","scope-statement");section("Cover letter","cover-letter")}}
    else{if present("supplement"){notice([Supplementary material is supplied separately.])};if present("scope-statement"){notice([The scope statement is entered in the submission system.])};if named and present("cover-letter"){notice([Cover letter is supplied separately.])}}
  }
}
