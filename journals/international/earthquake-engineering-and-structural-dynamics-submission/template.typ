#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-declaration","ethics-statement","consent","permission-to-reproduce","trial-registration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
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
    if has(g("short_title")){block(width:100%,[Short title: #g("short_title")])}
    if has(g("correspondence_phone")){block(width:100%,[Telephone: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block(width:100%,[Fax: #g("correspondence_fax")])}
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:10pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote(x.note)}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:1.5pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:10pt,style:"italic")
  show heading.where(level:3):set text(size:10pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:10pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:4pt,y:4pt))
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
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
      if not legends{x.footnotes}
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
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
  let conflict()={
    if has(s("competing-interests")){sec("competing-interests",[Conflict of interest disclosure])}
    else if g("no_competing_interests",d:false){heading(numbering:none)[Conflict of interest disclosure];[The authors declare no competing interests.]}
  }
  let private-statements(title-only:false)={
    if title-only{
      if not meta.is_blind{sec("funding",[Funding statement])}
      conflict()
    }
    sec("data-availability",[Data availability statement])
    sec("ethics-statement",[Ethics approval statement])
    sec("consent",[Patient consent])
    sec("permission-to-reproduce",[Permission to reproduce material])
    sec("trial-registration",[Clinical trial registration])
  }
  let abstract-front()={
    if has(s("abstract")){heading(numbering:none)[Abstract];block(width:100%,{set text(size:9.5pt);set par(leading:1.4pt,spacing:5pt);s("abstract")})}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("practitioner-points",[Practitioner points])
  }
  let file-section(k,label) = {
    if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",meta.title))}
    heading(numbering:none,label)
    s(k)
  }
  if part=="novelty"{file-section("novelty",[Author novelty]);return}
  if part=="author-consent"{if not meta.is_blind{file-section("author-consent",[Co-author consent])};return}
  if part=="title-page"{author-front();abstract-front();private-statements(title-only:true);return}
  if part=="supplement"{sec("supplementary",[Supporting information]);bib([References],10pt,1.5pt);return}
  if part in ("main","complete"){
    author-front()
    abstract-front()
    private-statements()
    s("body")
    if not meta.is_blind {
      if has(s("acknowledgements")) or has(s("funding")){
        heading(numbering:none)[Acknowledgements]
        if has(s("acknowledgements")){s("acknowledgements");parbreak()}
        if has(s("funding")){block([Funding: #s("funding")])}
      }
      sec("author-contributions",[Author contributions])
    }
    conflict()
    sec("ai-declaration",[Declaration of AI use])
    sec("tables",[Tables])
    sec("figures",[Figures])
    render-appendix()
    if part=="main" and has(s("novelty")){block([The novelty statement is submitted separately.])}
    if part=="main" and not meta.is_blind and has(s("author-consent")){block([Co-author consent is submitted separately.])}
    bib([References],10pt,1.5pt)
    context{
      let fs=query(figure.where(kind:image))
      if fs.len()>0 or has(s("figure-legends")){
        heading(numbering:none)[Figure legends]
        for f in fs{
          let p=oni-parts(f)
          if p!=none and p.title!=none{
            let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
            block(width:100%,[#f.supplement #n. #p.title])
          }
        }
        s("figure-legends")
      }
    }
    if part=="complete"{
      if has(s("supplementary")){pagebreak(weak:true);sec("supplementary",[Supporting information])}
      if has(s("novelty")){pagebreak(weak:true);file-section("novelty",[Author novelty])}
      if not meta.is_blind and has(s("author-consent")){pagebreak(weak:true);file-section("author-consent",[Co-author consent])}
    }else{
      if has(s("supplementary")){block([Supporting information is submitted separately.])}
    }
  }
}
