#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","competing-interests","ethics-statement","informed-consent","funding","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let article-type=g("article_type",d:"research")
  let type-name=("research":"Scientific Research Report","review":"Concise Review","rapid":"Succinct Rapid Communication","commentary":"Commentary").at(article-type,default:"Scientific Research Report")
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let val=g("correspondence")
    if has(val){block(width:100%,val)}
    if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
    }
    contact()
    if has(g("running_title")){block(width:100%,[Running title: #g("running_title")])}
    block(width:100%,[Article type: #type-name])
    if not meta.is_blind and has(g("consortium_name")){block([Collaborative author group: #g("consortium_name")])}
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if g("double_spacing",d:false){15.6pt}else if g("review_spacing",d:false){8.7pt}else{9pt},spacing:if g("double_spacing",d:false){15.6pt}else if g("review_spacing",d:false){8.7pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let record-art(f)=context {
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
  }
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): record-art
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show heading: set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    content
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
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
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let cover()=if not meta.is_blind {
    author-front()
    sec("cover-letter",[Cover letter])
    sec("cover-related-work",[Relevant prior publications])
  }
  if part=="cover-letter"{cover();return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="title-page"{
    author-front()
    return
  }
  if part in ("preview","main"){
    show figure.where(kind:image):f=>context{
      if part=="main"{
        record-art(f)
        let n=if f.numbering==none{[]}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[#f.supplement #n is supplied separately; see the figure legends at the end.]))
      }else{f}
    }
    author-front()
    if not meta.is_blind and has(meta.title) and a.len()>0{pagebreak(weak:true)}
    let aps=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-clinical-relevance",[Clinical relevance]))
    let structured=g("abstract_format",d:"article-type")=="structured" or (g("abstract_format",d:"article-type")=="article-type" and article-type=="research")
    if has(s("abstract")) or aps.any(x=>has(s(x.first()))){heading(numbering:none)[Abstract];if structured{s("abstract");for (key,label) in aps{if has(s(key)){block(width:100%,[#strong(label): #s(key)])}}}else{show parbreak:[ ];(s("abstract"),..aps.map(x=>s(x.first()))).filter(has).join([ ])}}
    if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    if has(s("abstract")) or aps.any(x=>has(s(x.first()))) or meta.keywords_list.len()>0 {pagebreak(weak:true)}
    s("body")
    sec("ethics-statement",[Ethics statement])
    sec("informed-consent",[Informed consent])
    if not meta.is_blind {sec("author-contributions",[Author contributions])}
    if has(s("competing-interests")){sec("competing-interests",[Conflicts of interest])}
    else if g("conflict_status")=="none"{block(width:100%,[Conflicts of interest: none.])}
    sec("data-availability",[Data availability])
    sec("tables",[Tables])
    sec("figures",[Figures])
    render-appendix()
    if not meta.is_blind{sec("consortium-members",[Group members])}
    sec("supplement-summary",[Supplementary material information])
    sec("ai-declaration",[Declaration of Generative AI and AI-assisted technologies in the writing process])
    sec("funding",[Funding])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    bib([References],11pt,if g("double_spacing",d:false){14.3pt}else if g("review_spacing",d:false){7.98pt}else{4pt})
    if part == "main" {
      context if has(s("figure-legends")) or query(<export-art>).any(m=>m.value.kind==image) {
        pagebreak(weak:true)
        heading(numbering:none,outlined:false,level:1,[Figure legends])
        if has(s("figure-legends")){s("figure-legends")}
        separate-art(image,legends:true)
      }
      if not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work"))){block(width:100%,[The cover letter is submitted separately.])}
      if not meta.is_blind and has(s("reviewer-response")){block([The response to reviewers is supplied separately.])}
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material is supplied in a separate file.]))
      }
    }
  }
  if part=="preview" and not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work"))){pagebreak(weak:true);cover()}
  if part=="preview" and not meta.is_blind and has(s("reviewer-response")){pagebreak(weak:true);sec("reviewer-response",[Response to reviewers])}
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if g("double_spacing",d:false){14.3pt}else if g("review_spacing",d:false){7.98pt}else{4pt})}
  }
  if part=="preview" and has(s("figure-legends")) {
    if part=="preview" {pagebreak(weak:true)}
    sec("figure-legends",[Figure captions])
  }
}
