#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","ai-research","ai-declaration","consent") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("1",orgs.position(v=>v.name==u.name)+1)).join(",")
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
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:true) and has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,align(center,text(weight:"bold",size:12pt,meta.title)))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
    if has(g("short_title")){block(width:100%,[Running title: #g("short_title")])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let part=g("document_part",d:"main")
  let main-file=part in ("main","complete")
  let line-leading=7pt
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:line-leading,spacing:7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"normal")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption: set par(leading:line-leading)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:line-leading,spacing:6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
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
  let prose(doc)={
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let start=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body))=="results")
    if start==none{doc}else{
      let next=nodes.slice(start+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{start+1+next}
      nodes.slice(0,start).join()
      {show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>]);[ (#f.body)]};nodes.slice(start,stop).join()}
      nodes.slice(stop).join()
    }
  }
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
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[Please add a description of this figure for readers who cannot see it.]} else {values.join("; ")}]))
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else if p.kind==image{
      p.words
      align(center,p.body);p.captions;if p.note!=none{block(p.note)};p.footnotes
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false, images-only:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not images-only{block(width:100%,above:6pt,caption);alt-line(x.body,x.title)}
      if x.translated!=none and not images-only{block(x.translated)}
      if x.note!=none and not images-only{block(x.note)}
      if not legends and not images-only{x.footnotes}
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
  let collect-displays(doc)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context {
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
      block(width:100%,[#f.supplement #if n!=none{n} #[appears at the end of the manuscript.]])
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);[Unnumbered table appears at the end of the manuscript.]}
    doc
  }
  let supplemental()={render-appendix();sec("supplementary",[Supporting information])}
  if part in ("figures","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("tables"));source-art(s("figures"));
    if part=="captions"{sec("figure-legends",[Figure legends])}
    separate-art(image,legends:part=="captions");return
  }
  let cover()=if not meta.is_blind{
    author-front()
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
    sec("cover-letter",[Cover letter])
    sec("competing-interests",[Conflict of interest])
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{author-front();return}
  if part=="graphical-abstract"{s("graphical-abstract");return}
  if part=="teaser"{s("teaser");return}
  if part=="supplement"{supplemental();bib([References],12pt,line-leading);return}
  author-front()
  pagebreak(weak:true)
  heading(numbering:none,[Abstract])
  if has(s("abstract")){prose(s("abstract"))}
  let doc=s("body")
  let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
  let disclosures()={
    for (k,label) in (("ethics-statement",[Ethics statement]),("consent",[Consent]),("ai-research",[Use of AI in research])){if has(s(k)){heading(level:2,numbering:none,label);s(k)}}
  }
  collect-displays({
  if method!=none{
    let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
    let stop=if next==none{nodes.len()}else{method+1+next}
    prose(nodes.slice(0,stop).join());disclosures();prose(nodes.slice(stop).join())
  }else{prose(nodes.join());if has(s("ai-research")) or has(s("ethics-statement")) or has(s("consent")){heading(numbering:none,[Materials and Methods]);disclosures()}}
  sec("tables",[Tables]);sec("figures",[Figures])
  })
  sec("author-contributions",[Author Contributions])
  if (not meta.is_blind and has(s("acknowledgements"))) or has(s("competing-interests")) or has(s("ai-declaration")){
    heading(numbering:none,[Acknowledgements])
    if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements");parbreak()}
    if has(s("competing-interests")){block([*Conflict of interest:* #s("competing-interests")])}
    if has(s("ai-declaration")){block([*AI disclosure:* #s("ai-declaration")])}
  }
  sec("funding",[Funding])
  sec("data-availability",[Data Availability Statement])
  bib([References],12pt,line-leading)
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);s("figure-legends");separate-art(image,legends:true);if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image,images-only:true)}}
  sec("supplementary-legends",[Supporting Information])
  if part=="complete"{
    if has(s("supplementary")) or has(s("appendix")){pagebreak(weak:true);supplemental()}
    if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical abstract])}
    if has(s("teaser")){pagebreak(weak:true);sec("teaser",[Teaser text])}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }else{
    if has(s("supplementary")) or has(s("appendix")){[Supporting information is supplied separately.];parbreak()}
    if has(s("graphical-abstract")){[Graphical abstract is supplied separately.];parbreak()}
    if has(s("teaser")){[Teaser text is supplied separately.];parbreak()}
  }
}
