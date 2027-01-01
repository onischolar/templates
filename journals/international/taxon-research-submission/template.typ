#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("ai-declaration","ai-research","funding","author-contributions","data-availability","competing-interests") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let corresponding=a.find(x=>x.at("corresponding",default:false))
  if corresponding==none{corresponding=a.find(x=>has(x.at("email",default:"")))}
  set document(title: meta.title, author: a.map(x => x.name))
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
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x==corresponding{super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("1",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading.where(level:1):set align(left)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:8.7pt,below:0pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"normal")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table:set par.line(numbering:none)
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:8.7pt)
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
            show heading.where(level:1): h=>block(width:100%,above:8.7pt,below:0pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            show footnote:f=>context{pdf.artifact([#metadata(f.location())<ab-inline-note>]);[ (#f.body)]}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let collect-image=part=="main"
  let collect-table=part=="main"
  let leading=8.7pt
  let lines-on=part in ("main","complete") and g("line_numbers",d:true)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if lines-on
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let title-page()={set par(first-line-indent:0pt,justify:false);author-front()}
  if part=="title-page"{title-page();if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract")};if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted().join("; ")])};return}
  let graphical()={
    if has(meta.title){block(width:100%,strong(meta.title))}
    if a.len()>0{block(width:100%,a.map(x=>[#x.name#if x==corresponding{super("*")}]).join(", "))}
    s("graphical-abstract-summary")
    show figure:it=>it.body
    s("graphical-abstract")
  }
  if part=="graphical-toc"{graphical();return}
  if part=="appendix"{render-appendix();return}
  if part=="cover-letter"{if not meta.is_blind{title-page();sec("cover-letter",[Cover letter])};return}
  if part=="response"{if not meta.is_blind{sec("reviewer-response",[Response to reviewers])};return}
  if part=="supplement"{set figure(numbering:"S1");set math.equation(numbering:"(S1)");sec("supplementary",[Supplementary material]);bib([Literature Cited],12pt,leading);return}
  if part in ("figures","captions","tables"){
    for content in (s("body"),s("tables"),s("figures")){source-art(content)}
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
        block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied separately; see figure captions.]}])
      }else{f}
    }
    show table:t=>if collect-table{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);[Unnumbered table appears after the references.]}else{t}
    title-page()
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.sorted().join("; ")])}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={
      
      if has(s("ai-research")) or has(s("ai-declaration")){heading(level:2,numbering:none,[Use of AI-generated content]);s("ai-research");if has(s("ai-research")) and has(s("ai-declaration")){parbreak()};s("ai-declaration")}
    }
    {
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ab-inline-note>]);[ (#f.body)]}
      if method!=none{
        let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
        let stop=if next==none{nodes.len()}else{method+1+next}
        nodes.slice(0,stop).join();ethics();nodes.slice(stop).join()
      }else{nodes.join();if has(s("ai-research")) or has(s("ai-declaration")){heading(numbering:none,[Materials and Methods]);ethics()}}
    }
    s("tables");s("figures")
    if not meta.is_blind or has(s("author-contributions")){heading(numbering:none,[Author Contributions]);s("author-contributions")}
    if not meta.is_blind or has(s("data-availability")){heading(numbering:none,[Data Availability]);s("data-availability")}
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("funding")){
      heading(numbering:none,[Acknowledgments])
      if not meta.is_blind{s("acknowledgements")}
      if has(s("funding")){parbreak();s("funding")}
    }
    if not meta.is_blind or has(s("competing-interests")){
      heading(numbering:none,[Conflicts of Interest Statement])
      if has(s("competing-interests")){s("competing-interests")}else if not meta.is_blind and g("no_competing_interests",d:false){[The authors declare no conflicts of interest.]}
    }
  }
  bib([Literature Cited],12pt,leading)
  if collect-table{context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}}
  if collect-image{
    context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none,[Figure legends]);s("figure-legends");separate-art(image,legends:true)}
  }else{sec("figure-legends",[Figure legends])}
  if has(s("appendix")){if part=="complete"{pagebreak(weak:true);render-appendix()}else{heading(numbering:none,[Appendices]);[Appendices are supplied separately.]}}
  if part=="complete"{
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){pagebreak(weak:true);heading(numbering:none,[Graphical Table of Contents]);graphical()}
    if has(s("supplementary")){pagebreak(weak:true);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);set figure(numbering:"S1");set math.equation(numbering:"(S1)");sec("supplementary",[Supplementary material])}
    if not meta.is_blind{sec("cover-letter",[Cover letter]);sec("reviewer-response",[Response to reviewers])}
  }else{
    if has(s("graphical-abstract")) or has(s("graphical-abstract-summary")){heading(numbering:none,[Graphical Table of Contents]);[Graphical table of contents is supplied separately.]}
    if has(s("supplementary")){heading(numbering:none,[Supporting Information]);[Supporting information is supplied separately.]}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
    if not meta.is_blind and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
  }
}
