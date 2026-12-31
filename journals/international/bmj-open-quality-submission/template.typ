#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","ai-declaration","competing-interests","patient-public-involvement") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let kind=g("article_type",d:"quality-improvement")
  let squire=kind=="quality-improvement"
  let lead=if squire{2pt}else{15.6pt}
  let font-size=if squire{11pt}else{12pt}
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label)=if has(s(k)){
    heading(numbering:none,outlined:false,level:1,label)
    s(k)
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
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
    if has(meta.title){block(width:100%,below:10pt,stroke:if squire{.7pt}else{none},inset:if squire{5pt}else{0pt},text(weight:"bold",size:if squire{11pt}else{16pt},meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("†") These authors contributed equally to this work.])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    }
    contact()
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:if squire{("Arial",)+latin-sans}else{latin-serif},hyphenate:false,size:font-size,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:if squire{6pt}else{15.6pt},justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:font-size,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if squire{8pt}else{20pt},below:if squire{4pt}else{15.6pt},sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:1.8pt,justify:false)
  show figure.caption: set text(size:font-size)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:font-size)
  show table.cell: set par(leading:15.6pt,spacing:1.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set table(stroke:(x:none,y:1pt),inset:(x:4pt,y:4pt))
  let source-art(content, main:false, tables:true, appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,appendix:appendix,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied separately.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,appendix:appendix,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied separately.])}])}
    if main{content}else{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      content
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<health-inline-note>).any(m=>m.value==f.note.location()){f}}
  let sym(n)=numbering("a",n)
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=sym(counter("export-table-note").get().first())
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
    }else{table-body(oni-figure-layout(p))}
  })
  let separate-art(kind, legends:false, items: none)=context {
    let items=if items==none{query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.appendix)}else{items}
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#strong[#x.supplement #x.n.] #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{
        if caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
        if x.translated!=none{block(width:100%,below:4pt,x.translated)}
        table-body(x.body)
      }else if legends{
        captions
        if x.note!=none{block(x.note)}
      }else{
        table-body(align(center,x.body))
      }
      if kind==table and x.note!=none{block(x.note)}
      if kind==table or legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let pieces=s("appendix").at("children",default:(s("appendix"),))
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:18pt,below:8pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let box(label,key)=if has(s(key)){
    heading(numbering:none,label)
    block(width:100%,stroke:.7pt,inset:5pt,breakable:true,s(key))
  }
  let abstracts()={
    let fields=(("background",[Background]),("methods",[Methods]),("results",[Results]),("conclusions",[Conclusions]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))) or has(s("trial-registration")){
      heading(numbering:none)[Abstract]
      let content={
        if has(s("abstract")){s("abstract");parbreak()}
        for (key,label) in fields{if has(s(key)){if kind in ("original","systematic-review"){block(width:100%,[#strong[#label:] #s(key)])}else{s(key);parbreak()}}}
        if has(s("trial-registration")){block([#strong[Trial registration:] #s("trial-registration")])}
      }
      if squire{block(width:100%,stroke:.7pt,inset:5pt,breakable:true,content)}else{content}
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    let keys=(("key-known",[What is already known on this topic]),("key-adds",[What this study adds]),("key-implications",[How this study might affect research, practice or policy]))
    if keys.any(k=>has(s(k.first()))){
      heading(numbering:none)[Key messages]
      for (k,label) in keys{if has(s(k)){block(width:100%,[#strong(label) #linebreak() #s(k)])}}
    }
  }
  let ppi()={
    if has(s("patient-public-involvement")){heading(numbering:none,level:2)[Patient and public involvement];s("patient-public-involvement")}
    else if g("ppi_status")=="none"{heading(numbering:none,level:2)[Patient and public involvement];[Patients and the public were not involved in this research.]}
    else if kind=="original"{heading(numbering:none,level:2)[Patient and public involvement]}
  }
  let ordinary-body()={
    let pieces=s("body").at("children",default:(s("body"),))
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Materials and methods],[Materials and Methods]))
    let fallback=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Results],[Discussion]))
    let end=if at==none{fallback}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
    let cut=if end==none{pieces.len()}else{end}
    pieces.slice(0,cut).join()
    if at==none and (kind=="original" or has(s("patient-public-involvement")) or g("ppi_status")=="none"){heading(numbering:none)[Methods]}
    ppi()
    pieces.slice(cut).join()
  }
  let content()={
    let areas=(("problem",[Problem]),("squire-background",[Background]),("measurement",[Measurement]),("design",[Design]),("strategy",[Strategy]),("squire-results",[Results]),("lessons-limitations",[Lessons and limitations]),("squire-conclusion",[Conclusion]))
    for (key,label) in areas{
      if squire{box(label,key)}else{sec(key,label)}
      if key=="design" and squire{ppi()}
    }
    if squire{s("body")}else{ordinary-body()}
  }
  let declarations()={
    sec("ethics-statement",[Ethics approval]);sec("consent",[Patient consent for publication])
    if has(s("data-availability")){sec("data-availability",[Data availability statement])}else if kind in ("original","systematic-review"){heading(numbering:none)[Data availability statement]}
    if not meta.is_blind{sec("author-contributions",[Contributors]);sec("funding",[Funding])}
    if has(s("competing-interests")){sec("competing-interests",[Competing interests])}
    else if g("conflict_status")=="none"{heading(numbering:none)[Competing interests];[None declared.]}
    sec("ai-declaration",[AI declaration])
    if not meta.is_blind and not squire{sec("acknowledgements",[Acknowledgements])}
  }
  if part=="cover"{if not meta.is_blind{sec("cover-letter",[Cover letter]);contact()};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part in ("figures","tables","captions"){
    source-art(content());source-art(s("tables"));source-art(s("figures"))
    if part=="captions"{heading(numbering:none)[Figure legends];s("figure-legends")}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="supplement"{render-appendix();sec("supplementary",[Supplementary material]);bib([References],font-size,lead);return}
  author-front()
  if has(g("short_title")){block([#strong[Short title:] #g("short_title")])}
  if part=="title-page"{return}
  abstracts()
  if part=="main"{source-art(content(),main:true,tables:false);source-art({s("tables");s("figures")},main:true,tables:false)}
  else{content();s("tables");s("figures")}
  declarations()
  bib([References],font-size,lead)
  if squire and not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  if part=="main"{
    context{let images=query(<export-art>).map(m=>m.value).filter(x=>x.kind==image);if images.len()>0 or has(s("figure-legends")){heading(numbering:none)[Figure legends];separate-art(image,legends:true,items:images);s("figure-legends")}}
    if has(s("appendix")) or has(s("supplementary")){block([Appendices and supplementary material are supplied separately.])}
  }else{
    sec("figure-legends",[Figure legends]);render-appendix();sec("supplementary",[Supplementary material])
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-response",[Response to reviewers])}
  }
}
