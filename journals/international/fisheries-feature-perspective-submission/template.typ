#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","ethics-statement","ai-declaration","ai-research") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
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
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}#if has(x.at("orcid",default:"")){[ (ORCID: #x.orcid)]}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if has(g("author_positions")){block(width:100%,g("author_positions"))}
  }
  let part=g("document_part",d:"main")
  set page(paper:"us-letter",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:if g("line_numbers",d:true) and part in ("main","complete","title-page"){"1"}else{none},numbering-scope:"document",number-align:left,number-clearance:8pt)
  show table:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:12pt)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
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
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(body,title)=block(width:100%,above:4pt,[*Alt text:* #let vals=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup(); #if vals.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{vals.join("; ")}])
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else if p.kind==image{p.words;align(center,p.body);p.captions;alt-line(p.body,p.title);if p.note!=none{block(p.note)};p.footnotes}else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and legends{block(width:100%,above:6pt,caption);alt-line(x.body,x.title)}
      if kind!=table and not legends and x.n!=none{block(width:100%,[#x.supplement #x.n])}
      if legends or kind==table{if x.translated!=none{block(x.translated)};if x.note!=none{block(x.note)}}
      if kind==table{x.footnotes}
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
            show heading.where(level:1): h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let named=not meta.is_blind
  let declared(k,label,empty:false,none-confirmed:false)=if has(s(k)) or named and empty{
    heading(numbering:none,outlined:false,label)
    if has(s(k)){s(k)}else if none-confirmed{[None declared.]}
  }
  let statements()={
    if named or has(s("ai-declaration")){heading(numbering:none,outlined:false,[Acknowledgments]);if named{s("acknowledgements");parbreak()};if has(s("ai-declaration")){heading(level:2,numbering:none,[AI-assisted writing]);s("ai-declaration")}}
    declared("ethics-statement",[Ethics Statement],empty:true)
    declared("competing-interests",[Conflicts of Interest],empty:true,none-confirmed:g("no_conflicts",d:false))
    declared("funding",[Funding],empty:true,none-confirmed:g("no_funding",d:false))
    declared("data-availability",[Data Availability])
  }
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology"))
    let stop=if method==none{nodes.len()}else{let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1);if next==none{nodes.len()}else{method+1+next}}
    let ai()=if has(s("ai-research")){if method==none{heading(numbering:none,[Methods])};heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    for (i,e) in nodes.enumerate(){if i==stop{ai()};e}
    if stop==nodes.len(){ai()}
    s("tables");s("figures")
  }
  let supplement()=if has(s("supplementary")){
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supplementary")
  }
  let plain-image(k)=if has(s(k)){show:oni-figures;set figure(numbering:none);s(k)}
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    for content in (s("body"),s("tables"),s("figures"),render-appendix()){source-art(content)}
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="graphical-abstract"{plain-image("graphical-abstract");return}
  if part=="featured-image"{plain-image("featured-image");return}
  if part=="supplement"{supplement();bib([References],12pt,15.6pt);return}
  if part=="response"{if named{author-front();contact();sec("cover-letter",[Cover letter])};return}
  if part=="title-page"{
    author-front();contact()
    return
  }
  author-front();contact()
  if named{pagebreak(weak:true)}
  if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")}
  sec("native-language-abstract",[Native-language abstract])
  sec("lay-summary",[Lay summary])
  let render-main-content(doc)={
    show figure.where(kind:image):f=>context if part=="main"{
      let p=oni-parts(f)
      if p!=none{block(width:100%,sticky:true,p.captions);alt-line(p.body,p.title);if p.note!=none{p.note};p.footnotes}
      else if f.caption!=none{block(width:100%,sticky:true,f.caption);alt-line(f.body,f.caption.body)}
    }else{f}
    doc
  }
  render-main-content(body())
  statements()
  bib([References],12pt,15.6pt)
  sec("figure-legends",[Figure captions])
  render-main-content(render-appendix())
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);plain-image("graphical-abstract")}
    if has(s("featured-image")){pagebreak(weak:true);plain-image("featured-image")}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
  }else if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
}
