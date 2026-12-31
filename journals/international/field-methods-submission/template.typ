#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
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
    counter("fmx-note").step()
    context{let n=counter("fmx-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<fmx-note>]}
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
    if mode=="complete" and meta.keywords_list.len()>0{block([Keywords (checking copy only): #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let main-text()={s("body");s("figures");s("tables");appendix()}
  let notes()=context{
    let entries=query(selector(<fmx-note>).before(here()))
    if entries.len()>0{heading(numbering:none)[Notes];for m in entries{block(width:100%,[#m.value.n. #m.value.body])}}
  }
  let title-block()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if has(g("article_type")){block(g("article_type"))}
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (t,k,b) in (("Ethical considerations","ethics","ethics-blind"),("Consent to participate","consent","consent-blind"),("Consent for publication","consent-publication","consent-publication-blind"),("Declaration of conflicting interest","conflicts","conflicts-blind"),("Funding statement","funding","funding-blind"),("Data availability","data-availability","data-availability-blind")){
      heading(level:2,numbering:none,t)
      let v=s(if named{k}else{b})
      if has(v){v;parbreak()}
    }
    section("AI statement",if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  let author-statements()={
    if named{section("Acknowledgments","acknowledgements")}
    heading(numbering:none)[Author Contributions]
    if named and present("author-contributions"){s("author-contributions")}
    declarations()
    if named{section("Author information","biography");section("Author note","author-note")}
  }
  if mode=="cover"{
    title(t:[Cover Letter]);title-block()
    if named{identity();section("Cover letter","cover-letter")}
    notes()
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");notes();refs()
  }else{
    title-block()
    if named{identity()}
    abstract()
    main-text()
    section("Abbreviations","abbreviations")
    author-statements()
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
