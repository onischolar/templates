#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults.with(quote-inset:(left:.5in),table-align:left)
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let kind=g("article_type",d:"original")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","contributions")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none,header:context [#if mode!="response"{g("short_title")}#h(1fr)#counter(page).display("1")])
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  let lead=14.3pt
  set par(first-line-indent:(amount:0.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure.caption(position:top,separator:[. ])
  set table(stroke:(x:none,y:.45pt))
  set table(align:(x,y)=>if y==0{center+top}else if x==0{left+top}else{right+top},inset:(x:4pt,y:7.15pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt) if mode in ("figures","tables","captions")
  show footnote.entry:e=>context{if mode not in ("figures","tables","captions") and not query(<export-table-note>).any(m=>m.value.loc==e.note.location()){e}}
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
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()={
    if present("bibliography") or present("bib_manual"){
      pagebreak(weak:true);heading(numbering:none)[References]
      if present("bibliography"){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>str(units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(g("author_degrees").split(";").at(people.position(x=>x==a),default:"")){[, #g("author_degrees").split(";").at(people.position(x=>x==a))]}#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
    for a in people{
      let details=("department","address","location","email","phone","fax","orcid","note","present_address").map(k=>if k=="present_address" and has(a.at(k,default:"")){[Present address: #a.at(k)]}else{a.at(k,default:"")}).filter(has)
      if details.len()>0 or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in details{linebreak();v}])
      }
    }
    for (label,k) in (([Postal address:],"correspondence_address"),([Telephone:],"correspondence_phone"),([Fax:],"correspondence_fax")){if has(g(k)){block([#label #g(k)])}}
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let abstract()={
    let first=if g("abstract_start",d:"background")=="problem"{"Problem"}else{"Background"}
    let aim=if g("abstract_aim",d:"aim")=="question"{"Question"}else if g("abstract_aim",d:"aim")=="hypothesis"{"Hypothesis"}else{"Aim"}
    let parts=((first,"abstract-background"),(aim,"abstract-aim"),("Methods","abstract-methods"),("Findings","abstract-findings"),("Discussion","abstract-discussion"),("Conclusion","abstract-conclusion"))
    if present("abstract") or parts.any(p=>present(p.at(1))){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      if present("abstract"){s("abstract");parbreak()}
      for (label,k) in parts{if present(k){block(width:100%,[#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let relevance()=if (kind=="original" and (present("body") or present("abstract"))) or ("relevance-problem","relevance-known","relevance-adds").any(present){
    heading(numbering:none)[Summary of Relevance]
    for (label,k) in (("Problem or Issue","relevance-problem"),("What is Already Known","relevance-known"),("What this Paper Adds","relevance-adds")){
      heading(level:2,numbering:none,label)
      s(k)
    }
  }
  let appendix()=if present("appendix"){
    pagebreak(weak:true)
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
  let graphic-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{
    c.at("children",default:()).map(graphic-alt).flatten()+graphic-alt(c.at("body",default:none))
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(alt:none):set figure(alt:"Description not supplied.")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(v=>has(v))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement,alt:if descriptions.filter(has).len()>0{descriptions.filter(has).join("; ")}else{f.at("alt",default:none)},alt-values:if f.kind==table{(f.at("alt",default:none),).filter(v=>has(v) and v!="Description not supplied." and v!=number-text(if p==none{if f.caption==none{[]}else{f.caption.body}}else{p.title}))}else{descriptions}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(left,[Table #n appears after References.]))}
          else{block(width:100%,above:6pt,below:6pt,align(left,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>if tables{
        pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table],alt:none,alt-values:()))<submission-art>#if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Uncaptioned table appears after References.]))}])
      }
      if source-only{
        set heading(outlined:false,bookmarked:false)
        show selector(text).or(raw,heading,ref,math.equation,list,enum,parbreak,line,rect,pagebreak):none
        show quote:q=>q.body
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        body
      }else{body}
    }else{body}
  }
  let artwork(kind,captions-only:false)=context{
    for (i,r) in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind).enumerate(){
      if not captions-only{pagebreak(weak:true)}
      set par(first-line-indent:0pt)
      if r.n!=none{
        block(width:100%,sticky:true,below:8pt,strong([#r.supplement #r.n]))
        if r.title!=none{block(width:100%,sticky:true,below:8pt,emph(r.title))}
      }
      if not captions-only and kind==table{table-body(r.body)}else if not captions-only{
        set figure(numbering:none,alt:if has(r.alt){r.alt}else{"Figure"})
        oni-figure(r.body,kind:image,caption:none)
      }
      r.translated
      r.note
      r.footnotes
    }
  }
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let main-text()={
    let v=s("body");let nodes=if has(v){v.at("children",default:(v,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Methods],[Participants, Ethics and Methods],[Materials and Methods],[Method]))
    let after=if method==none{nodes.position(e=>e.func()==heading and e.depth==1 and e.body in ([Results],[Findings],[Discussion]))}else{let q=nodes.enumerate().find(p=>p.at(0)>method and p.at(1).func()==heading and p.at(1).depth==1);if q!=none{q.at(0)}}
    let ethics()=if ("ethics","consent","animal-care","funding-role").any(k=>has(safe(k))){
      if method==none{heading(numbering:none)[Methods]}
      for (label,k) in (([Ethics approval:],"ethics"),([Informed consent:],"consent"),([Humane animal care:],"animal-care"),([Role of funding organisation:],"funding-role")){
        if has(safe(k)){block(width:100%,[#strong(label) #safe(k)])}
      }
    }
    oni-run-in-headings({for (i,e) in nodes.enumerate(){if i==after{ethics()};e};if after==none{ethics()}},levels:(4,5))
    s("figures");s("tables")
  }
  let declarations()={
    if present("body") or has(safe("acknowledgements")) or has(safe("funding")){
      heading(numbering:none)[Acknowledgments and Disclosures]
      safe("acknowledgements");safe("funding");parbreak()
      if has(safe("conflicts")){block([#strong[Competing interests:] #safe("conflicts")])}
    }
    for (label,k) in (([Data availability],"data-availability"),([Consent for publication],"consent-publication"),([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],"ai-declaration")){
      if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
    }
  }
  if mode in ("figures","tables","captions"){
    title(t:if mode=="figures"{[Figures]}else if mode=="tables"{[Tables]}else{[Figure legends]})
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    capture({main-text();appendix()},source-only:true,tables:mode=="tables",images:mode!="tables")
    artwork(if mode=="tables"{table}else{image},captions-only:mode=="captions")
    if mode=="tables"{section("Table captions","table-legends")}else{section("Figure legends","figure-legends")}
  }else if mode=="title"{
    title()
    if named{identity();section("Acknowledgments","acknowledgements");section("Funding","funding");section("Declaration of interest","conflicts")}
  }else if mode=="cover"{
    title()
    if named{
      identity()
      section("Cover letter","cover-letter")
      section("Author agreement","author-agreement")
      section("Competing interests","conflicts")
      section("Sources of outside support","funding")
      section("Ethical statement","ethical-statement")
      section("Permissions","permissions")
    }
  }else if mode=="contributions"{
    if named{title();section("CRediT author contributions","author-contributions")}
  }else if mode=="response"{
    title(t:[Response to reviewers]);s("reviewer-response")
  }else if mode=="supplement"{
    title(t:[Supplementary material]);s("supplement");section("Notes","notes");refs()
  }else{
    title()
    if named{
      identity()
      if present("body") or present("abstract"){pagebreak(weak:true);title()}
    }
    {
      set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true)
      abstract();relevance()
      capture(main-text(),tables:true,images:true)
      capture(appendix(),tables:true,images:true)
      section("Abbreviations","abbreviations")
      declarations()
      section("Notes","notes")
      refs()
    }
    context if query(<submission-art>).any(m=>m.value.kind==table){artwork(table)}
    section("Table captions","table-legends")
    context if query(<submission-art>).any(m=>m.value.kind==image) or present("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[Figure legends];artwork(image,captions-only:true);s("figure-legends")
    }
    if mode=="complete"{
      artwork(image)
      section("Supplementary material","supplement")
      section("Response to reviewers","reviewer-response")
      if named{
        section("Cover letter","cover-letter");section("Author agreement","author-agreement");section("Ethical statement","ethical-statement");section("Permissions","permissions");section("CRediT author contributions","author-contributions")
      }
    }else{
      if present("supplement"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
      if present("reviewer-response"){notice("Response to reviewers is supplied separately.","审稿回复另交。","審稿回覆另交。")}
      if named and ("cover-letter","author-agreement","ethical-statement","permissions").any(present){notice("Cover letter and accompanying statements are supplied separately.","投稿信及附件声明另交。","投稿信及附件聲明另交。")}
      if named and present("author-contributions"){notice("Author contributions are supplied separately.","作者贡献另交。","作者貢獻另交。")}
    }
  }
}
