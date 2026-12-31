#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in,right:.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","biographies","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=15.6pt
  let paragraph-gap=15.6pt
  set par(first-line-indent:0.5in,leading:lead,spacing:paragraph-gap,justify:false)
  show quote.where(block:true):set block(above:15.6pt,below:15.6pt)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  let numbered=g("heading_style",d:"numbered")=="numbered"
  set heading(numbering:if numbered{(..n)=>if n.pos().len()==1{numbering("1.",..n.pos())}else{numbering("1.1",..n.pos())}}else{none})
  show heading:set text(size:12pt,weight:"bold")
  
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading.where(level:2):set block(above:paragraph-gap,below:paragraph-gap)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:1):set text(style:"italic",weight:"bold")
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap)
  show figure:set block(above:10pt,below:10pt)
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:4pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote:f=>{
    counter("tis-note").step()
    context{let n=counter("tis-note").get().first();[#super(str(n))#metadata((n:n,body:f.body))<tis-note>]}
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
  show: oni-figures.with(layout:p=>block(width:12cm,breakable:true,{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  }))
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
    section("Professional biography","biography")
    if has(g("short_title")){block([Short title: #g("short_title")])}
  }
  let abstract()={
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let appendix()=if present("appendix"){heading(numbering:none)[Appendix];{set heading(numbering:none);s("appendix")}}
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let actual-alt(original,title)=graphic-alt(original).map(v=>if has(v) and v!=number-text(title){v}else{none})
  let notes(include-manual:true)=context{
    let entries=query(<tis-note>)
    if entries.len()>0 or (include-manual and present("notes")){heading(numbering:none)[Notes];for m in entries{block(width:100%,[#super(str(m.value.n)) #m.value.body])};if include-manual{s("notes")}}
  }
  let statements()={
    if named{
      for (t,k) in (("Funding information","funding"),("Acknowledgments","acknowledgements"),("Author contributions","author-contributions"),("Author note","author-note"),("Ethical approval","ethics"),("Informed consent","consent"),("Conflicts of interest","conflicts"),("Data availability","data-availability"),("AI use declaration","ai-declaration")){section(t,k)}
    }else{
      for (t,k) in (("Ethical approval","ethics-blind"),("Informed consent","consent-blind"),("Conflicts of interest","conflicts-blind"),("Data availability","data-availability-blind"),("AI use declaration","ai-declaration-blind")){section(t,k)}
    }
  }
  let run-in(body)={
    if not has(body){return}
    let pending=none
    let markers=()
    let flush(node,marks)={
      block(width:100%,height:0pt,above:lead,below:0pt,sticky:true,{show heading:_=>[];node})
      for marker in marks{marker}
      if numbered{context{counter(heading).display("1.1")};h(.4em)}
      emph(node.body)+[. ]
    }
    for part in body.at("children",default:(body,)){
      if part.func()==heading{
        if pending!=none{flush(pending,markers);parbreak();pending=none;markers=()}
        if part.depth>=3 and numbered{pending=part}else{part}
      }else if pending!=none and part.func() in (parbreak,[ ].func()){}
      else if pending!=none and part.func() in (metadata,(context none).func()){markers.push(part)}
      else{if pending!=none{flush(pending,markers);pending=none;markers=()};part}
    }
    if pending!=none{flush(pending,markers)}
  }
  if mode=="title"{title();if named{identity();statements();notes(include-manual:false)}}
  else if mode=="cover"{title(t:[Cover letter]);title();if named{identity();section("Cover letter","cover-letter");section("Permissions","permissions")};notes(include-manual:false)}
  else if mode=="supplement"{title(t:[Supporting information]);s("supplement");section("Source text","source-text");notes();refs()}
  else{
    title()
    if named{identity()}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    abstract()
    section("Translator introduction","translator-introduction")
    run-in(s("body"));s("figures");s("tables")
    section("Figure captions","figure-legends");section("Table captions","table-legends")
    statements()
    notes();refs();appendix()
    if mode=="complete"{
      section("Supporting information","supplement");section("Source text","source-text");if named{section("Permissions","permissions")}
      if named{section("Cover letter","cover-letter")}
    }else{
      if present("supplement") or present("source-text"){notice("Supporting information is supplied separately.","补充材料另交。","補充資料另交。")}
      if named and present("cover-letter"){notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
    }
  }
}
