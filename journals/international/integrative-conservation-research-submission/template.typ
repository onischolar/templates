#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","consent","ai-declaration","ai-research","permission") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let corresponding=a.find(x=>x.at("corresponding",default:false))
  if corresponding==none{corresponding=a.find(x=>has(x.at("email",default:"")))}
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
        block(width:100%,[#if x==corresponding{[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x==corresponding{super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if not meta.is_blind and has(g("short_title")){block(width:100%,[Running title: #g("short_title")])}
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:7.5pt,spacing:7.5pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:7.5pt,spacing:7.5pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:7.5pt)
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
          let mark=str(counter("export-table-note").get().first())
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
    for content in (s("body"),s("tables"),s("figures")){
      source-art(content)
    }
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let cover()=if not meta.is_blind {
    author-front()
    sec("cover-letter",[Cover letter])
  }
  if part=="cover-letter"{cover();return}
  let acknowledgments()={
    if (not meta.is_blind and has(s("acknowledgements"))) or has(s("funding")) or has(s("ai-declaration")){
      heading(numbering:none,[Acknowledgments])
      if not meta.is_blind and has(s("acknowledgements")){s("acknowledgements")}
      if has(s("funding")){parbreak();[*Funding:* #s("funding")]}
      if has(s("ai-declaration")){parbreak();[*Use of AI in writing:* #s("ai-declaration")]}
    }
  }
  let declarations()={
    acknowledgments()
    for (k,label) in (("author-contributions",[Author Contributions]),("competing-interests",[Conflict of Interest]),("ethics-statement",[Ethics Approval]),("consent",[Consent]),("permission",[Permission])){sec(k,label)}
    if has(s("data-availability")) or (not meta.is_blind and has(s("body"))){heading(numbering:none,[Data Availability Statement]);s("data-availability")}
  }
  let toc()={
    if has(meta.title){block(text(weight:"bold",meta.title))}
    if a.len()>0{block(a.map(x=>[#x.name#if x==corresponding{super("*")}]).join(", "))}
    sec("toc-summary",[Summary]);if has(s("graphical-abstract")){
      show figure:f=>f.body
      set image(width:50mm,height:60mm,fit:"contain")
      align(center,s("graphical-abstract"))
    }
  }
  if part=="title-page"{author-front();declarations();return}
  if part=="toc"{toc();return}
  let separate=part=="main" and g("submission_stage",d:"initial")=="revision"
  let collect=part=="main"
  if part in ("preview","main"){
    {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      if collect{
        let p=oni-parts(f)
        let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
        block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{if separate{[is supplied as a separate table file.]}else{[appears after the references.]}}else{if separate{[is supplied as a separate artwork file.]}else{[appears after the figure legends.]}}])
      }else{f}
    }
    show table:t=>if collect{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);if separate{[Unnumbered table supplied separately.]}else{[Unnumbered table appears after the references.]}}else{t}
    author-front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("practitioner-points",[Practitioner Points])
    sec("plain-language-summary",[Plain Language Summary])
    if has(s("translated-abstract")){sec("translated-abstract",[Translated Abstract])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={
      if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    }
    if method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join();ethics();nodes.slice(stop).join()
    }else{nodes.join();if has(s("ai-research")){heading(numbering:none,[Materials and Methods]);ethics()}}
    declarations()
    sec("tables",[Tables]);sec("figures",[Figures])
    bib([References],12pt,7.5pt)
    }
    if collect{
      context if not separate and query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
      context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);s("figure-legends");separate-art(image,legends:true);if not separate{pagebreak(weak:true);separate-art(image,artwork:true)}}
    }else if has(s("figure-legends")){sec("figure-legends",[Figure legends])}
    if part == "main" {
      if not meta.is_blind and (has(s("cover-letter"))){block(width:100%,[The cover letter is submitted separately.])}
      if has(s("toc-summary")) or has(s("graphical-abstract")){block([The graphical table of contents is submitted separately.])}
      if has(s("appendix")) or has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting information, including any appendix, is supplied in a separate file.]))
      }

    }
  }
  if part=="preview" and not meta.is_blind and (has(s("cover-letter"))){pagebreak(weak:true);cover()}
  if part=="preview" and (has(s("toc-summary")) or has(s("graphical-abstract"))){pagebreak(weak:true);toc()}
  if part=="supplement" or (part=="preview" and (has(s("appendix")) or has(s("supplementary")))) {
    if part=="preview"{pagebreak(weak:true)}
    render-appendix();counter(figure.where(kind:table)).update(0);counter(figure.where(kind:image)).update(0);counter(math.equation).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],12pt,7.5pt)}
  }
}
