#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","biographies","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(weight:"regular")
  show heading.where(level:1):it=>upper(it.body)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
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
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote:f=>{
    counter("raj-note").step()
    context{let n=counter("raj-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<raj-note>]}
  }
  set footnote.entry(gap:15.6pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>[]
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
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      heading(numbering:none)[REFERENCES]
      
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
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){counter(heading).update(0);{set heading(numbering:(..n)=>if n.pos().len()==1{"Appendix "+numbering("A",n.pos().first())+"."}else{numbering("A.1",..n.pos())});s("appendix")}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=actual-alt(original,if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title})
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:descriptions))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[INSERT TABLE #n ABOUT HERE]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[INSERT FIGURE #n ABOUT HERE]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table appears at the end.]))}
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
    
    if captions-only and rows.len()>0{heading(numbering:none,if kind==image{[Figure captions]}else{[Table captions]})}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and i>0) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#if kind==image{r.supplement}else{[Table]} #r.n.] #if r.title!=none{r.title}])}
      if captions-only{caption;if kind==image{if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}}}else if kind==table{caption;table-body(r.body)}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if r.alt-values.filter(has).len()>0{r.alt-values.filter(has).join("; ")}else if has(r.title){number-text(r.title)}else{none})
          oni-figure(r.body,kind:image,caption:r.title)
        }
        if r.alt-values.filter(has).len()>0{block([Alt text: #r.alt-values.filter(has).join("; ")])}
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let run-in(body)={
    let pending=none
    let marks=()
    let flush(node,markers)={
      block(width:100%,height:0pt,above:15.6pt,below:0pt,sticky:true,{show heading:_=>[];node})
      for marker in markers{marker}
      if node.depth in (3,4){h(.5in)}
      text(style:"italic",node.body+[. ])
    }
    for part in body.at("children",default:(body,)){
      if part.func()==heading{
        if pending!=none{flush(pending,marks);parbreak();pending=none;marks=()}
        if part.depth in (3,4){pending=part}else{part}
      }else if pending!=none and part.func() in (parbreak,[ ].func()){}
      else if pending!=none and part.func() in ((context none).func(),metadata){marks.push(part)}
      else{if pending!=none{flush(pending,marks);pending=none;marks=()};part}
    }
    if pending!=none{flush(pending,marks)}
  }
  let main-text()={if present("body"){run-in(s("body"))};s("figures");s("tables")}
  let notes()=context{
    let entries=query(<raj-note>)
    if entries.len()>0{pagebreak(weak:true);heading(numbering:none)[ENDNOTES];for m in entries{block(width:100%,[#super(str(m.value.n)) #m.value.body])}}
  }
  let title-block()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
      }
  let declarations()={
    for (t,k,a) in (("Ethical considerations","ethics","ethics-blind"),("Consent to participate","consent","consent-blind"),("Consent for publication","consent-publication","consent-publication-blind"),("Declaration of conflicting interests","conflicts","conflicts-blind"),("Funding","funding","funding-blind"),("Data availability","data-availability","data-availability-blind"),("AI use declaration","ai-declaration","ai-declaration-blind")){section(t,if named{k}else{a})}
  }
  let author-statements()={
    if named{section("Acknowledgments","acknowledgements");section("Author contributions","author-contributions");for (t,k) in (("Conceptual/theoretical development","contrib-concept"),("Research/methodological design","contrib-design"),("Data collection/coding/analysis","contrib-data"),("Manuscript drafting","contrib-draft"),("Critical analytical/writing revisions","contrib-revision"),("Managing/supervising the project","contrib-supervision"),("Securing external funding","contrib-funding")){if has(g(k)){block([#strong(t): #g(k)])}};section("Author note","author-note") }
    declarations()
  }
  if mode=="title"{
    title-block()
    if named{identity();author-statements()}
    notes()
  }else if mode=="biographies"{
    title(t:[Author biographies])
    if named{title();section("Biographical sketches","biography")}
    notes()
  }else if mode=="cover"{
    title(t:[Cover Letter]);title()
    if named{identity();section("Cover letter","cover-letter")}
    notes()
  }else if mode=="response"{
    title(t:[Response to reviewers]);title()
    if named{identity();section("Response","revision-letter")}
    else{section("Response","revision-letter-blind")}
    notes()
  }else if mode=="supplement"{
    title(t:[Supplementary material])
    if present("supplement-title"){s("supplement-title")}
    section("Description","supplement-description")
    s("supplement");notes();refs()
  }else{
    if named{title-block();identity();author-statements();pagebreak(weak:true)}
    title();abstract();pagebreak(weak:true);title()
    capture(main-text(),tables:true)
    if not named{declarations()}
    notes();pagebreak(weak:true);refs()
    pagebreak(weak:true);deferred(table,artwork:true);section("Table captions","table-legends")
    deferred(image,artwork:true);section("Figure captions","figure-legends")
    if present("appendix"){pagebreak(weak:true);appendix()}
    if mode=="complete"{
      if named{section("Biographical sketches","biography");section("Cover letter","cover-letter");section("Response to reviewers","revision-letter")}
      else{section("Response to reviewers","revision-letter-blind")}
      section("Supplementary title","supplement-title");section("Supplementary description","supplement-description");section("Supplementary material","supplement")
    }else{
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
      if named and present("biography"){notice("Biographical sketches are supplied separately.","作者简介另交。","作者簡介另交。")}
      if present(if named{"revision-letter"}else{"revision-letter-blind"}){notice("Response to reviewers is supplied separately.","返修回复另交。","返修回覆另交。")}
    }
  }
}
