#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(x:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","accepted","complete","title")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  let final=mode=="accepted"
  set page(header:if final and named{align(right,text(font:("Times New Roman",)+latin-serif,size:12pt,[#g("running_surname") #context counter(page).display("1")]))}else{none},paper:"us-letter",margin:1in,numbering:if final and named{none}else{"1"},number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,hyphenate:false,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:it=>align(center,smallcaps(it.body))
  
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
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
    counter("eas-note").step()
    context{let n=counter("eas-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<eas-note>]}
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
    if (mode=="complete" and present("bibliography")) or present("bib_manual"){
      heading(numbering:none)[References]
      
      if mode=="complete" and present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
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
  let appendix()=if present("appendix"){section("Appendix","appendix")}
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,if final{[#{ "<Table "+str(n)+">" }]}else{[#{ "<insert table "+str(n)+">" }]}))}
          else{block(width:100%,above:6pt,below:6pt,align(center,if final{[#{ "<Figure "+str(n)+">" }]}else{[#{ "<insert figure "+str(n)+">" }]}))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>{
        if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>]}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table supplied separately.]))}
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
  let main-text()={s("body");s("figures");s("tables");appendix()}
  let notes()=context{
    let entries=query(selector(<eas-note>).before(here()))
    if entries.len()>0{heading(numbering:none)[Notes];for m in entries{block(width:100%,[#m.value.n. #m.value.body])}}
  }
  let title-block()={
    title()
    if has(g("subtitle")){block(width:100%,align(center,g("subtitle")))}
  }
  let short-identity()=if named{
    for a in people{
      align(center,smallcaps(a.name))
      for u in a.at("affiliation_list",default:()){
        let affiliation=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
        if has(affiliation){align(center,emph(affiliation))}
      }
    }
  }
  if mode in ("figures","tables","captions"){
    title(t:if mode=="tables"{[Tables]}else if mode=="captions"{[Figure captions]}else{[Figures]})
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="captions"{deferred(image,captions-only:true);section("Figure captions","figure-legends");section("Table captions","table-legends")}
    else{deferred(if mode=="tables"{table}else{image},artwork:mode=="figures")}
    notes()
  }else if mode=="title"{
    title-block()
    if g("article_type",d:"research")!="research"{block(if g("article_type")=="source"{[Consider the Source]}else{[From the Field]})}
    if named{
      identity()
      for (k,t) in (("preferred_pronouns","Preferred pronouns"),("home_address","Home postal address"),("office_address","Office postal address"),("social_handles","Social media")){
        if has(g(k)){block([#t: #g(k)])}
      }
      if has(g("word_count")){block([Word count: #g("word_count")])}
      abstract()
      section("Cover Letter","cover-letter")
      section("Competing interests","conflicts")
      section("Funding","funding")
      section("Acknowledgments","acknowledgements")
      section("Author contributions","author-contributions")
      section("Author information","biography")
      section("Ethics approval","ethics")
      section("Consent","consent")
      section("Availability of data and materials","data-availability")
      section("AI disclosure","ai-declaration")
    }
    notes()
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");notes();refs()
  }else{
    title-block()
    if final or mode=="complete"{short-identity();abstract()}
    else if named{short-identity()}
    if mode=="complete"{main-text()}else{capture(main-text(),tables:true)}
    section("Abbreviations","abbreviations")
    if named{
      if mode=="manuscript"{
        if present("acknowledgements"){notice("Acknowledgments accompany the cover sheet.","致谢随题页另交。","致謝隨題頁另交。")}
      }else if present("acknowledgements"){block(s("acknowledgements"))}
      section("Competing interests","conflicts")
      section("Funding","funding")
      section("Author contributions","author-contributions")
      section("Author information","biography")
    }else{section("Competing interests","conflicts-blind")}
    section("Availability of data and materials",if named{"data-availability"}else{"data-availability-blind"})
    section("Ethics approval",if named{"ethics"}else{"ethics-blind"})
    section("Consent",if named{"consent"}else{"consent-blind"})
    section("AI disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    if mode=="complete"{
      if named{identity();section("Cover Letter","cover-letter")}
      section("Figure captions","figure-legends");section("Table captions","table-legends");section("Supplementary material","supplement")
    }else{
      if present("figure-legends") or present("table-legends"){notice("Captions are supplied separately.","图表题注另交。","圖表題注另交。")}
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
      if named and present("cover-letter"){notice("Cover letter accompanies the cover sheet.","投稿信随题名页。","投稿信隨題名頁。")}
    }
    notes()
    refs()
  }
}
