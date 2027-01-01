#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","ai-declaration","ai-research","consent","permissions","data-repository-analysis") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let double-spaced=true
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x==corresponding{super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
    if has(g("short_title")){block(width:100%,[Running title: #g("short_title")])}
  }
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:if double-spaced{15.6pt}else{9pt},spacing:if double-spaced{15.6pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading.where(level:1):set align(center)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):h=>align(center,text(weight:"bold",upper(h.body)))
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if double-spaced{20pt}else{12pt},below:if double-spaced{15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:2pt,spacing:4pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10pt,font:latin-sans)
  show table:set par.line(numbering:none)
  show table.cell: set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt)
  set table(stroke:none,inset:(x:4pt,y:4pt))
  show table.cell.where(y:0):set table.cell(stroke:(bottom:.5pt))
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
    set par(leading:2pt,spacing:4pt)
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
            show heading.where(level:1): h=>block(width:100%,above:if double-spaced{20pt}else{12pt},below:if double-spaced{15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
  let named=not meta.is_blind
  let lead=15.6pt
  let decl(k,label)=if has(s(k)){sec(k,label)}
  let title-page()={
    if has(g("short_title")){block([Running head: #upper(g("short_title"))])}
    if has(meta.title){align(center,block(width:100%,below:12pt,meta.title))}
    if named{
      for x in a{
        align(center,block(width:100%,above:6pt,[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#linebreak()#if has(x.at("position",default:"")){[#x.position#linebreak()]}#units(x).map(u=>u.name).join([, ])]))
      }
      sec("author-qualifications",[Author qualifications and affiliations]);sec("author-note",[Author Note])
      if ("acknowledgements","funding","ai-declaration","ai-research").any(k=>has(s(k))){heading(numbering:none,[Acknowledgement]);s("acknowledgements");s("funding");s("ai-declaration");s("ai-research")}
      if has(s("competing-interests")){sec("competing-interests",[Conflicts of Interest and Source of Funding])}else if g("no_conflicts",d:false){heading(numbering:none,[Conflicts of Interest and Source of Funding]);[The authors have no conflicts of interest to report.]}
      contact();sec("ethics-statement",[Ethical Conduct of Research]);sec("trial-registration",[Clinical Trial Registration])
    }
  }
  let cover()=if named{
    author-front();sec("cover-letter",[Cover letter])
    sec("cover-overlap",[Related manuscripts and sample overlap]);sec("cover-color",[Colour figures]);if ("cover-ai","ai-declaration","ai-research").any(k=>has(s(k))){heading(numbering:none,[AI disclosure]);s("ai-declaration");s("ai-research");s("cover-ai")};sec("cover-trial",[Trial registration]);sec("cover-reporting",[Reporting guidelines])
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{title-page();return}
  if part=="response"{if named{sec("reviewer-response",[Response to reviewers])};return}
  if part=="supplement"{title-page();set figure(numbering:"S1");sec("supplementary",[Supplemental digital content]);return}
  if part in ("figures","captions","tables"){
    for content in (s("body"),s("tables"),s("figures"),render-appendix()){source-art(content)}
    if part=="captions"{sec("figure-legends",[Figure legends])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions",artwork:part=="figures")
    return
  }
  set page(numbering:none) if part in ("main","complete")
  if part=="complete"{
    title-page();pagebreak(weak:true)
  }
  if part=="main" and named{title-page()}
  if part=="main" and named{pagebreak(weak:true)}
  counter(page).update(1)
  set page(numbering:none,header:context{pdf.artifact(grid(columns:(1fr,auto),text(size:10pt,upper(g("short_title"))),counter(page).display("1")))})
  {
    set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if g("line_numbers",d:true)
    if has(s("abstract")) or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-discussion").any(k=>has(s(k))){
      heading(numbering:none,[Abstract]);s("abstract")
      for (k,l) in (("abstract-background",[Background]),("abstract-objective",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-discussion",[Discussion])){if has(s(k)){block([#strong(l): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    {
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
        block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after the references.]}else{[is supplied as a separate artwork file.]}])
      }
      show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>]);[Unnumbered table appears after the references.]}
      let doc=s("body")
      let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
      let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
      let eth()={
        if meta.is_blind and has(s("ethics-statement")){heading(level:2,numbering:none,[Ethics approval]);s("ethics-statement")}
        if meta.is_blind and has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
      }
      if method!=none{
        let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
        let stop=if next==none{nodes.len()}else{method+1+next}
        nodes.slice(0,stop).join();eth();nodes.slice(stop).join()
      }else{nodes.join();eth()}
      s("tables");s("figures");render-appendix()
    }
    sec("data-availability",[Data availability]);sec("author-contributions",[Author contributions])
    if meta.is_blind{sec("ai-declaration",[AI disclosure])}
    if meta.is_blind and has(s("competing-interests")){sec("competing-interests",[Conflict of Interest])}
  }
  bib([References],12pt,lead)
  context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none,[Figure Legends]);s("figure-legends");separate-art(image,legends:true)}
  context if query(<export-art>).any(m=>m.value.kind==table){heading(numbering:none,[Tables]);separate-art(table)}
  if part=="complete"{separate-art(image,artwork:true)}
  if part=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);set figure(numbering:"S1");sec("supplementary",[Supplementary material])}
    if named{cover();sec("reviewer-response",[Response to reviewers])}
  }else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
  }
}
