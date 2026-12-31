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
  let named=not meta.is_blind and mode in ("manuscript","complete","biography","cover")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:25mm,right:20mm),header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=1.8pt
  let paragraph-gap=1.8pt
  set par(first-line-indent:(amount:1cm,all:true),leading:lead,spacing:paragraph-gap,justify:true)
  show quote.where(block:true):set block(above:lead,below:lead)
  show quote.where(block:true):set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:13.8pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:4):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:5):set text(size:12pt,weight:"bold",style:"normal")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap);if it.numbering!=none{strong([#it.supplement #context it.counter.display(it.numbering)]);linebreak()};emph(it.body)}))
  show figure:set block(above:13.8pt,below:13.8pt)
  set table(align:left+top,inset:4pt,stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}))
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:paragraph-gap,first-line-indent:0pt)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt) if endnote
  set footnote(numbering:"1")
  show footnote.entry:none
  show footnote:f=>[ (#f.body)]
  let find-notes(c)={
    if c==none{return ()}
    if c.func()==footnote{return (c,)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(find-notes).flatten()
  }
  let note-mark(n)=numbering("a",n)
  let table-body(body,after:none)={
    let entries=find-notes(body)
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context [#super(note-mark(counter("export-table-note").get().first()))]
      }
      body
    }
    if after!=none{after}
    for (i,f) in entries.enumerate(){block(width:100%,above:4pt,[#super(note-mark(i+1)) #f.body])}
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
  let title(t:meta.title)=if has(t){block(width:100%,below:13.8pt,sticky:true,align(center,strong(text(size:14pt,upper(t)))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      {show heading:set text(size:11pt,weight:"bold");heading(numbering:none)[References]}
      if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:paragraph-gap,hanging-indent:.5in)}
      else{text(size:11pt,s("bib_manual"))}
    }
  }
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{block(width:100%,align(center,[#strong(a.name)#if a.at("corresponding",default:false){super("*")}#linebreak()#text(size:11pt,style:"italic",affiliations(a).join("; "))]))}
    v(13.8pt)
  }
  let bios()=if named{
    heading(numbering:none)[Author biographical summaries]
    for a in people{
      block([#strong(a.name)#if a.at("corresponding",default:false){[ (Corresponding author)]}])
      let details=(affiliations(a).join("; "),a.at("degree",default:""),a.at("rank",default:""),a.at("department",default:""),a.at("address",default:""),a.at("location",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("fax",default:""),a.at("orcid",default:""),a.at("website",default:""),a.at("present_address",default:""),a.at("note",default:"")).filter(has)
      for d in details{block(d)}
    }
    section("Academic degrees","author-degrees")
    section("Academic ranks","author-ranks")
    section("Websites","author-websites")
    section("Contact details","contact-details")
    section("Present address","present-address")
    section("Biographical notes","biography")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];block(width:100%,{set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.sorted(key:k=>lower(k)).join(", ")])}
  }
  let appendix()=if present("appendix"){section("Appendix","appendix")}
  let body-flow(x)=if has(x){x}
  let heading-text(x)={
    if x.func()==text{x.text}
    else if x.has("children"){x.children.map(heading-text).join("")}
    else if x.has("body"){heading-text(x.body)}
    else{""}
  }
  let methods(x)={
    let ethics=if named{s("ethics")}else{s("ethics-blind")}
    if not has(ethics){body-flow(x);return}
    let pieces=if not has(x){()}else if x.has("children"){x.children}else{(x,)}
    let hi=pieces.position(h=>h.func()==heading and heading-text(h.body).match(regex("(?i)^(method|methods|methodology|materials and methods|research methods|research methodology)$"))!=none)
    if hi==none{body-flow(x);heading(numbering:none)[Ethics compliance];ethics}
    else{
      let depth=pieces.at(hi).at("depth",default:1)
      let next=range(hi+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)<=depth)
      let stop=if next==none{pieces.len()}else{next}
      body-flow(pieces.slice(0,stop).join()+parbreak()+heading(level:calc.min(depth+1,6),numbering:none,[Ethics compliance])+ethics+parbreak()+pieces.slice(stop).join())
    }
  }
  let declarations()=if named{
    for (t,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Conflicts of interest","conflicts"),("Author contributions","author-contributions"),("Data availability","data-availability"),("AI use disclosure","ai-declaration"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Author note","author-note")){section(t,k)}
  }else{
    for (t,k) in (("Competing interests","conflicts-blind"),("Data availability","data-availability-blind"),("Consent","consent-blind"),("AI use disclosure","ai-declaration-blind")){section(t,k)}
  }
  if mode=="biography"{
    if named{bios()}
  }else if mode=="cover"{
    title(t:[Cover letter]);if named{bios();section("Cover letter","cover-letter");section("Originality statement","originality-statement")}
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement")
  }else{
    title();identity();abstract()
    methods(s("body"));s("figures");s("tables")
    section("Abbreviations","abbreviations")
    declarations();refs();appendix()
    section("Figure captions","figure-legends");section("Table notes","table-legends")
    if named{pagebreak(weak:true);bios()}
    if mode=="complete"{section("Supplementary material","supplement");if named{section("Cover letter","cover-letter");section("Originality statement","originality-statement")}}
    else{
      if present("supplement"){notice([Supplementary material is supplied separately.])}
      if named and present("cover-letter"){notice([Cover letter is supplied separately.])}
      if named and present("originality-statement"){notice([The signed originality declaration is supplied separately.])}
    }
  }
}
