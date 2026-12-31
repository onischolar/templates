#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-declaration","ethics-statement","consent-participate","consent-publication") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = if has(s(k)) {
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let bib(label, size, lead) = if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false,level:1,label)
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
    else{s("bib_manual")}
  }
  let contact()=if not meta.is_blind{
    if has(g("correspondence")){block(width:100%,g("correspondence"))}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){
      block(width:100%,below:10pt,text(weight:"bold",size:16pt,[#meta.title#if g("document_part",d:"preview") in ("main","preview") and has(s("abbreviations")){footnote([Abbreviations: #s("abbreviations")])}]))
    }
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("note",default:"")){footnote(x.note)}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:if g("double_spacing",d:false){15.6pt}else{9pt},spacing:if g("double_spacing",d:false){15.6pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  let table-pos=if g("table_caption_position",d:"top")=="bottom"{bottom}else{top}
  show figure.where(kind:table): set figure.caption(position:table-pos)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:if g("table_style",d:"horizontal")=="three-line"{(_,y)=>if y==0{(top:.9pt,bottom:.5pt)}}else{(x:none,y:.45pt)},inset:(x:4pt,y:4pt))
  let source-art(content) = {
    set heading(bookmarked:false,outlined:false)
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let v=if p!=none{p}else{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:[])=context {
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
    after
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
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and table-pos==top and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body,after:if table-pos==bottom{if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}else{[]})}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none and (kind!=table or table-pos==top){block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = if has(s("appendix")) {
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
  let part=g("document_part",d:"preview")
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
  let cover-letter()=if not meta.is_blind{
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    contact()
    sec("cover-letter",[Cover letter])
    sec("editor-suggestions",[Suggested editorial board member and reviewers])
  }
  let coi()={
    if has(s("competing-interests")){sec("competing-interests",[Declaration of competing interests])}
    else if not meta.is_blind and g("no_conflict",d:false){block([*Declaration of competing interests:* None declared.])}
    else{heading(numbering:none,[Declaration of competing interests])}
  }
  if part=="conflict"{author-front();coi();return}
  if part=="cover-letter"{cover-letter();return}
  if part=="title-page"{
    author-front()
    if not meta.is_blind{
      sec("funding",[Funding])
      sec("author-contributions",[CRediT authorship contribution statement])
      sec("competing-interests",[Declaration of competing interest])
    }
  }
  if part in ("preview","main"){
    show figure.where(kind:image):set figure(alt:"Figure supplied separately") if part=="main" and g("figure_placement",d:"inline")=="separate"
    show figure.where(kind:image):f=>context{
      if part=="main" and g("figure_placement",d:"inline")=="separate"{
        let p=oni-parts(f)
        block(width:100%,breakable:true,{
          if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
          else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
          block(above:3pt,text(style:"italic",[Figure supplied as a separate artwork file.]))
        })
      }else{f}
    }
    author-front()
    if has(g("article_type")){block([*Article type:* #g("article_type")])}
    if not has(meta.title) and has(s("abbreviations")){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(s("notation")){
      pagebreak(weak:true)
      sec("notation",[Nomenclature])
    }
    let body=s("body")
    let pieces=body.at("children",default:(body,))
    let methods=pieces.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let ethical()={sec("ethics-statement",[Ethics approval]);sec("consent-participate",[Consent to participate]);sec("consent-publication",[Consent for publication])}
    if methods!=none and ("ethics-statement","consent-participate","consent-publication").any(k=>has(s(k))){
      let cut=range(methods+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
      let end=if cut==none{pieces.len()}else{cut}
      pieces.slice(0,end).join();ethical();pieces.slice(end).join()
    }else{body;ethical()}
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    coi()
    sec("data-availability",[Data availability])
    sec("tables",[Tables])
    sec("figures",[Figures])
    render-appendix()
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    bib([References],11pt,if g("double_spacing",d:false){14.3pt}else{4pt})
    if part == "main" {
      if not meta.is_blind and (has(s("cover-letter")) or has(s("editor-suggestions"))){
        block(width:100%,above:6pt,text(style:"italic",[The cover letter and editor suggestions are supplied separately.]))
      }
      let separate-parts=(("highlights",[Highlights: supplied separately.]),("graphical-abstract",[Graphical abstract: supplied separately.]),("supplementary",[Supplementary material: supplied separately.]),("figure-legends",[Figure captions: supplied separately.]))
      for (k,note) in separate-parts {
        if has(s(k)){block(width:100%,above:6pt,below:6pt,text(style:"italic",note))}
      }
      if not meta.is_blind and has(s("author-biographies")) {
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[Author biographies: supplied separately.]))
      }
    }
  }
  if part=="preview" and not meta.is_blind and (has(s("cover-letter")) or has(s("editor-suggestions"))){
    pagebreak(weak:true)
    cover-letter()
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part=="graphical-abstract" {
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    show figure:it=>it.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    show figure:it=>it.body
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if g("double_spacing",d:false){14.3pt}else{4pt})}
  }
  if part=="preview" and has(s("figure-legends")) {
    pagebreak(weak:true)
    sec("figure-legends",[Figure captions])
  }
  if not meta.is_blind and (part=="biographies" or (part=="preview" and has(s("author-biographies")))) {
    if part=="preview" {pagebreak(weak:true)}
    sec("author-biographies",[Author biographies])
  }
}
