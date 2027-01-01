#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("ai-declaration","ai-research","funding","competing-interests","author-contributions","ai-tool-details") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let corresponding=a.find(x=>x.at("corresponding",default:false))
  if corresponding==none{corresponding=a.find(x=>has(x.at("email",default:"")))}
  set document(title: if has(meta.title) { meta.title } else { "Manuscript" }, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let affmark(i)=if i < 3{"*"*(i+1)}else if i < 6{"#"*(i - 2)}else{"§"*(i - 5)}
  let marks(x)=units(x).map(u=>affmark(orgs.position(v=>v.name==u.name))).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,outlined:false,level:1,label)
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:0pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let contact()=if not meta.is_blind{
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x==corresponding{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:14pt,meta.title))}
    if not meta.is_blind and has(g("preprint")){block(g("preprint"))}
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#upper(x.name)#if has(marks(x)){super(marks(x))}#if x==corresponding{super("+")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", ",last:", and "))
      for (i,u) in orgs.enumerate(){block(width:100%,emph([#u.name#super(affmark(i))]))}
    }
    contact()
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading.where(level:1):set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:0pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table:set par.line(numbering:none)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<ab-inline-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=numbering("1",n)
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
    }else{oni-figure-layout(p);}
  })
  let separate-art(kind, legends:false, artwork:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not artwork{block(width:100%,above:6pt,caption)}
      if artwork and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
      if not artwork and x.translated!=none{block(x.translated)}
      if not artwork and x.note!=none{block(x.note)}
      if not artwork{x.footnotes}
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
            show heading.where(level:1): h=>block(width:100%,above:15.6pt,below:0pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
  let collect-image=part in ("main","complete")
  let collect-table=part in ("main","complete")
  let leading=15.6pt
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let title-page()={set par(first-line-indent:0pt,justify:false);author-front()}
  if part=="title-page"{title-page();if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])};return}
  if part=="graphical-abstract"{show figure:it=>it.body;s("graphical-abstract");return}
  if part=="cover-letter"{if not meta.is_blind{title-page();sec("cover-letter",[Cover letter])};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="supplement"{set figure(numbering:"1S");set math.equation(numbering:"(1S)");sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary material captions]);sec("ai-tool-details",[AI tools and versions]);bib([References],12pt,leading);return}
  if part in ("figures","captions","tables"){
    for content in (s("body"),s("tables"),s("figures"),render-appendix()){source-art(content)}
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions",artwork:part=="figures")
    return
  }
  {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if (f.kind==table and collect-table) or (f.kind==image and collect-image){
        let p=oni-parts(f)
        let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
        block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears at the end of the manuscript.]}else{[appears at the end of the manuscript.]}])
      }else{f}
    }
    show table:t=>if collect-table{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);[Unnumbered table appears after the references.]}else{t}
    title-page()
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted().join("; ").])}
    sec("highlights",[Highlights])
    sec("abbreviations",[Abbreviations])
    if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
    sec("funding",[Funding])
    sec("author-contributions",[Author contributions])
    heading(numbering:none,[Conflict of interest]);if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("no_competing_interests",d:false){[The authors declare no competing interests.]}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let stats=nodes.any(x=>x.func()==heading and lower(number-text(x.body)) in ("statistical analysis","statistics"))
    let ethics()={
      if not stats and (has(doc) or has(s("statistical-analysis"))){heading(level:2,numbering:none,[Statistical analysis])}
      s("statistical-analysis");parbreak()
      if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in Research]);s("ai-research")}
      if has(s("ai-declaration")){heading(level:2,numbering:none,[AI use in manuscript preparation]);s("ai-declaration")}
    }
    {
      if method!=none{
        let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
        let stop=if next==none{nodes.len()}else{method+1+next}
        nodes.slice(0,stop).join();ethics();nodes.slice(stop).join()
      }else{nodes.join();if has(s("ai-research")) or has(s("ai-declaration")) or has(s("statistical-analysis")){heading(numbering:none,[Materials and methods]);ethics()}}
    }
    s("tables");s("figures")
    render-appendix()
  }
  bib([References],12pt,leading)
  if collect-table{context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}}
  if collect-image{
    context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure captions]);s("figure-legends");separate-art(image,legends:true);pagebreak(weak:true);separate-art(image,artwork:true)}
  }else{sec("figure-legends",[Figure captions])}
  if has(s("supplementary-caption")) or has(s("supplementary")) or has(s("ai-tool-details")){heading(numbering:none,[Description of additional data files]);s("supplementary-caption");if part!="complete"{block([Supplementary material is supplied separately.])}}
  if part=="complete"{
    if has(s("graphical-abstract")){pagebreak(weak:true);sec("graphical-abstract",[Graphical abstract preview])}
    if has(s("supplementary")) or has(s("ai-tool-details")){pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);set figure(numbering:"1S");set math.equation(numbering:"(1S)");sec("supplementary",[Supplementary material]);sec("ai-tool-details",[AI tools and versions])}
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-response",[Response to reviewers])}
  }else{
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
    if not meta.is_blind and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
  }
}
