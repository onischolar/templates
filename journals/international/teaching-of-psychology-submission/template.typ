#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let endnote=false
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header:context{set text(size:12pt);grid(columns:(1fr,auto),gutter:12pt,if has(g("short_title")){upper(g("short_title"))}else{[]},str(counter(page).get().first()))},footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:lead*2,below:lead,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if endnote
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if endnote or mode in ("artwork","figures","tables","captions") or query(<export-table-note>).any(m=>m.value.loc==e.note.location()){none}else{e}}
  show footnote:f=>if endnote{counter("ep-note").step();context{let n=counter("ep-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ep-note>]}}else{f}
  let notes()=context{
    let entries=query(<ep-note>).map(m=>m.value)
    if endnote and entries.len()>0{pagebreak(weak:true);heading(numbering:none)[Notes];for e in entries{block(width:100%,[#e.n. #e.body])}}
  }
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context {
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(numbering("a",i+1)) #f.body])}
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
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,strong(text(size:12pt,t))))}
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
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","present_address","note").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    if has(g("short_title")){block([Short title: #g("short_title")])}
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Author biographies","biography")
  }
  let abstract()={
    let data=(("Background","abstract-background"),("Objective","abstract-objective"),("Method","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusions"),("Teaching Implications","abstract-teaching"))
    let position=(("Introduction","abstract-introduction"),("Statement of the Problem","abstract-problem"),("Literature Review","abstract-literature"),("Teaching Implications","abstract-teaching"),("Conclusion","abstract-conclusions"))
    let chosen=if g("abstract_type",d:"data")=="position"{position}else{data}
    let all=(chosen+data+position).dedup()
    if present("abstract") or all.any(x=>present(x.at(1))){
      heading(numbering:none)[Abstract]
      block(width:100%,{set par(first-line-indent:0pt);if present("abstract"){s("abstract");parbreak()};for (t,k) in all{if present(k){[#strong[#t:] #s(k)];parbreak()}}})
    }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let appendices-here()=if present("appendix"){pagebreak(weak:true);appendix()}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,[Table #n appears after the references.])}
          else{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately.])}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,[Uncaptioned table appears after the references.])}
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
      if captions-only{if has(caption){table-body(caption)};if kind==image{block([Alt text: #r.alt-values.filter(has).join("; ")])}}else if kind==table{if has(caption){table-body(caption)};table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          table-body(oni-figure(r.body,kind:image,caption:r.title))
        }
        block([Alt text: #r.alt-values.filter(has).join("; ")])
      }else{caption}
      if r.translated!=none{table-body(block(r.translated))}
      if r.note!=none{table-body(block(r.note))}
    }
  }
  let body-flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  let main-text()={body-flow(s("body"));s("figures");s("tables");appendix()}
  let declarations()={
    if named{
      section("Acknowledgments","acknowledgements")
      heading(numbering:none)[Author Contributions]
      s("author-contributions")
      heading(numbering:none)[Statements and Declarations]
      for (t,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
        heading(level:2,numbering:none,t)
        if present(k){s(k)}
        parbreak()
      }
      section("AI use disclosure","ai-declaration")
      section("Author note","author-note")
    }else{
      for (t,k) in (("Competing interests","conflicts-blind"),("Data availability","data-availability-blind"),("Ethics approval","ethics-blind"),("Consent","consent-blind"),("AI disclosure","ai-declaration-blind")){section(t,k)}
    }
  }
  if mode in ("artwork","figures","tables","captions"){
    title(t:if mode=="artwork"{[Tables and figures]}else if mode=="tables"{[Tables]}else if mode=="captions"{[Captions]}else{[Figures]})
    capture(main-text(),source-only:true,tables:mode!="figures",images:mode!="tables")
    if mode in ("artwork","tables"){deferred(table)}
    if mode in ("artwork","figures"){deferred(image,artwork:true)}
    if mode=="captions"{deferred(image,captions-only:true);deferred(table,captions-only:true)}
    if mode in ("artwork","captions","figures"){section("Figure captions","figure-legends")}
    if mode in ("artwork","captions","tables"){section("Table captions","table-legends")}
  }else if mode=="title"{
    title();identity();declarations()
  }else if mode=="cover"{
    title();if named{identity();section("Cover letter","cover-letter")}
  }else if mode=="transparency"{
    title(t:[Transparency and Open Science Statement]);s("transparency-statement")
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement")
  }else{
    title()
    if named{identity();declarations();pagebreak(weak:true);title()}
    abstract()
    if mode=="complete"{body-flow(s("body"));s("figures");s("tables")}else{capture({body-flow(s("body"));s("figures");s("tables")})}
    section("Abbreviations","abbreviations")
    if not named{declarations()}
    refs()
    notes()
    if mode=="complete"{appendices-here()}else{capture(appendices-here())}
    if mode!="complete"{deferred(image,captions-only:true);section("Table notes","table-legends");section("Figure captions","figure-legends")}
    
    pagebreak(weak:true);heading(numbering:none)[Transparency and Open Science Statement];s("transparency-statement")
    if mode=="complete"{
      section("Figure captions","figure-legends")
      section("Table captions","table-legends")
      section("Supplementary material","supplement")
      if named{section("Cover letter","cover-letter")}
    }else{
      if present("supplement"){notice([Supplementary material is supplied separately.])}
      if named and present("cover-letter"){notice([Cover letter is supplied separately.])}
    }
  }
}
