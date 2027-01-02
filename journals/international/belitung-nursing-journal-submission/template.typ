#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("ethics-statement","consent","instrument-permission") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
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
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      let degrees=()
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x.at("equal_contribution",default:false){super("†")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("1",i+1)) #u.name]))}
      if a.any(x=>x.at("equal_contribution",default:false)){block([#text("†") These authors contributed equally to this work.])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    }
    contact()
    if not meta.is_blind{if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}}
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:1.8pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:1.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set table(inset:(x:4pt,y:4pt))
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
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
  let kind=g("article_type",d:"quantitative")
  let title()=if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
  let title-page()={
    author-front()
    let names=(quantitative:"Quantitative research",qualitative:"Qualitative research",mixed:"Mixed methods",review:"Review article",theory:"Theory and concept development",case:"Case study")
    block([Article type: #names.at(kind,default:"Research article")])
    if not meta.is_blind{
      for (k,l) in (("competing-interests",[Conflict of interest]),("funding",[Funding]),("acknowledgements",[Acknowledgments]),("author-contributions",[Author contributions]),("biography",[Author biographies]),("data-availability",[Data availability statement]),("ai-declaration",[AI use declaration]),("ethics-statement",[Ethical consideration]),("consent",[Informed consent]),("preprint-disclosure",[Preprint disclosure]),("apc-statement",[Article processing charge statement]),("trial-registration",[Trial or review registration])){sec(k,l)}
    }
  }
  let abstract()={
    let fields=(("background",[Background]),("objective",[Objective]),("design",[Design]),("data-sources",[Data Sources]),("methods",if kind=="review" and not has(s("review-methods")){[Review Methods]}else{[Methods]}),("review-methods",[Review Methods]),("results",[Results]),("conclusions",[Conclusion]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in fields{if has(s(k)){block(width:100%,[#strong[#l:] #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let main-body()={
    let pieces=s("body").at("children",default:(s("body"),))
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and lower(number-text(h.body)).contains("method"))
    let next=if at==none{pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Results],[Discussion]))}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
    let cut=if next==none{pieces.len()}else{next}
    pieces.slice(0,cut).join()
    for (k,l) in (("instrument-permission",[Instrument permission]),("ethics-statement",[Ethical consideration]),("consent",[Informed consent])){if has(s(k)){heading(numbering:none,level:2,l);s(k)}}
    pieces.slice(cut).join()
  }
  let main()={
    title()
    if not meta.is_blind{
      if a.len()>0{block(a.map(x=>x.name).join(", "))}
      contact()
    }
    abstract()
    main-body()
    s("tables");s("figures")
    bib([References],12pt,15.6pt)
    render-appendix()
  }
  if part=="title-page"{title-page();return}
  if part=="supplement"{title();sec("supplementary",[Supporting information]);return}
  if part=="response"{sec("reviewer-response",[Response to reviewers]);pagebreak(weak:true)}
  if part=="preview" and not meta.is_blind{title-page();if has(s("body")){pagebreak(weak:true)}}
  main()
  if part=="preview"{sec("supplementary",[Supporting information]);sec("reviewer-response",[Response to reviewers])}
  else if has(s("supplementary")){block([Supporting information is supplied separately.])}
}
