#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","ethics-statement","consent","ai-declaration","competing-interests","ethics-compliance","funding","grant-support","trial-registration") {k+"-blind"} else {k}, default: [])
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    let who=a.find(x=>x.at("corresponding",default:false))
    if who==none{who=a.find(x=>has(x.at("email",default:"")))}
    if has(g("correspondence")){block([Corresponding author: #g("correspondence")])}
    else if who!=none{block([Corresponding author: #who.name#if has(who.at("address",default:"")){[, #who.address]}#if has(who.at("email",default:"")){[, #who.email]}])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    if has(s("contact-details")){s("contact-details")}
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
    if a.len()>0{
      block(width:100%,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}]).join(", "))
      for x in a{if has(x.at("orcid",default:"")){block([#x.name: #x.orcid])}}
      for (i,u) in orgs.enumerate(){block([#super(numbering("1",i+1)) #u.name])}
    }
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,hyphenate:false,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:12pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:18pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:1.8pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:1.8pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  set table(inset:(x:4pt,y:4pt),stroke:(x:none,y:0.5pt))
  let source-art(content, main:false, tables:true, appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      if f.kind==table and not tables{f;return}
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,appendix:appendix,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if main{block(width:100%,above:6pt,below:6pt,if n==none{[An item is supplied separately.]}else if f.kind==table{[#f.supplement #n is supplied as a separate file.]}else{[#f.supplement #n is supplied as a separate file.]})}
      }
    }
    show table:t=>if not tables{t}else{pdf.artifact([#metadata((kind:table,appendix:appendix,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>#if main{block(above:6pt,below:6pt,[An unnumbered table is supplied as a separate file.])}])}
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
  let kind=g("article_type",d:"original")
  let title()=if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
  let title-page()={
    if meta.is_blind{title()}else{author-front()}
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if not meta.is_blind{
      contact()
      if a.any(x=>x.at("equal_contribution",default:false)){block([These authors contributed equally to this work.])}
      if has(g("preprint_url")){block([Preprint: #g("preprint_url")])}
      for x in a{if has(x.at("note",default:"")){block([#x.name: #x.note])};if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}}
    }
  }
  let abbreviate(x)={
    let words=x.name.split(" ").filter(v=>v!="")
    if words.len() < 2{x.name}else{words.last()+" "+words.slice(0,-1).map(v=>v.clusters().first()).join()}
  }
  let abs()={
    if has(meta.title) or has(s("abstract")){
      block([#strong[HOW TO CITE:] #if not meta.is_blind{if has(g("citation_authors")){g("citation_authors");[. ]}else if a.len()>0{a.map(abbreviate).join(", ");[. ]}}#(meta.title). Eur J Oral Sci.])
    }
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([#strong[KEYWORDS:] #meta.keywords_list.join("; ")])}
    if not meta.is_blind{
      if has(g("reprint_contact")){block([Author contact information: #g("reprint_contact")])}
      else{contact()}
    }
  }
  let decl(k,label,required:false)=if required or has(s(k)){
    heading(numbering:none,label)
    if has(s(k)){s(k)}else{[Not supplied.]}
    parbreak()
  }
  let main-body()={
  show heading.where(level:1):h=>block(width:100%,above:18pt,below:8pt,sticky:true,strong(upper(h.body)))
    let pieces=s("body").at("children",default:(s("body"),))
    let at=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Methods],[Materials and methods],[Materials and Methods],[Material and Methods],[Material and methods]))
    let fallback=pieces.position(h=>h.func()==heading and h.depth==1 and h.body in ([Results],[Discussion]))
    let end=if at==none{fallback}else{range(at+1,pieces.len()).find(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)}
    let cut=if end==none{pieces.len()}else{end}
    pieces.slice(0,cut).join()
    if has(s("ethics-statement")) or has(s("consent")) or has(s("ai-declaration")){
      if at==none{heading(numbering:none)[Material and Methods]}
      if has(s("ethics-statement")){sec("ethics-statement",[Ethical approval])}
      if has(s("consent")){sec("consent",[Informed consent])}
      if has(s("ai-declaration")){sec("ai-declaration",[AI assistance])}
    }
    pieces.slice(cut).join()
  }
  let declarations()={
    if not meta.is_blind{decl("acknowledgements",[Acknowledgements])}
    decl("funding",[Funding information],required:true)
    if not meta.is_blind{decl("author-contributions",[Author contribution statement],required:true)}
    decl("competing-interests",[Conflict of interest statement],required:true)
    decl("data-availability",[Data availability])
  }
  if part=="title-page"{title-page();return}
  if part=="cover"{if not meta.is_blind{title();sec("cover-letter",[Cover letter]);contact()};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part in ("figures","tables","captions"){
    source-art(main-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix(),appendix:true)
    if part=="captions"{heading(numbering:none)[Figure legends]}
    context{separate-art(if part=="tables"{table}else{image},legends:part=="captions",items:query(<export-art>).map(m=>m.value).filter(x=>x.kind==(if part=="tables"{table}else{image})))}
    if part=="captions"{s("figure-legends")};return
  }
  if part=="supplement"{set figure(numbering:"S1");sec("supplementary",[Supplementary material]);bib([References],12pt,8.7pt);return}
  if has(meta.title) or a.len()>0{title-page()}
  if has(s("abstract")) or meta.keywords_list.len()>0{pagebreak(weak:true);abs()}
  if has(s("body")){pagebreak(weak:true)}
  if part=="main"{source-art(main-body(),main:true);source-art(s("tables"),main:true);source-art(s("figures"),main:true);source-art(render-appendix(),main:true,appendix:true)}
  else{main-body();s("tables");s("figures");render-appendix()}
  declarations()
  if has(s("bibliography")) or has(s("bib_manual")){bib([References],12pt,8.7pt)}
  if part=="main"{
    context{let all=query(<export-art>).map(m=>m.value);let ims=all.filter(x=>x.kind==image);if ims.len()>0 or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true,items:ims);s("figure-legends")}}
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
  }else if part=="preview"{sec("figure-legends",[Figure legends]);sec("supplementary",[Supplementary material]);if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-response",[Response to reviewers])}}
}
