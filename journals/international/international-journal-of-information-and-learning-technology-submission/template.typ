#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","funding","author-contributions","ethics-statement","consent","ai-declaration","ai-research") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  set document(title: meta.title, author: a.map(x => x.name))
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
    if has(s("contact-details")){s("contact-details");parbreak()}
    for x in a{
      let address=x.at("address",default:"")
      if has(address) and not units(x).any(u=>address in (u.name,u.at("name_en",default:""))){block(width:100%,[#x.name: #address])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if has(x.at("orcid",default:"")){block(width:100%,text(size:12pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:12pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:12pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:8.7pt)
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<ijilt-note>).any(m=>m.value.loc==f.note.location()){f}}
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
  let separate-art(kind, legends:false, artwork:false, plates:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and (kind==table or (x.supplement==[Plate])==plates))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none and not artwork{block(width:100%,above:6pt,caption)}
      if artwork and x.n!=none{block(width:100%,above:6pt,[#x.supplement #x.n])}
      if not artwork and x.translated!=none{block(x.translated)}
      if not artwork and x.note!=none{block(x.note)}
      if not legends and not artwork{x.footnotes}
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
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let full=part=="complete"
  let plate-content()={
    if has(s("plates")){
      counter(figure.where(kind:image)).update(0)
      {show figure.where(kind:image):set figure(supplement:[Plate],numbering:"1");s("plates")}
    }
  }
  let title-page()={
    author-front()
    if not meta.is_blind{
      sec("acknowledgements",[Acknowledgements]);sec("funding",[Research funding]);sec("author-biography",[Author biographies])
      sec("competing-interests",[Competing interests])
    }
  }
  let statements()={
    sec("ethics-statement",[Ethics approval]);sec("consent",[Consent]);sec("data-availability",[Data availability])
    sec("author-contributions",[Author contributions])
    if meta.is_blind{sec("competing-interests",[Competing interests]);sec("funding",[Funding])}
    sec("ai-declaration",[AI use declaration])
  }
  let structured()={
    heading(numbering:none,[Abstract])
    s("abstract")
    for (k,t,required) in (("purpose",[Purpose],true),("design",[Design/methodology/approach],true),("findings",[Findings],true),("research_implications",[Research limitations/implications],false),("practical_implications",[Practical implications],false),("social_implications",[Social implications],false),("originality",[Originality],true)){
      if required or has(g(k)){parbreak();[#strong(t)#if has(g(k)){[ – #g(k)]}]}
    }
    if meta.keywords_list.len()>0{parbreak();[*Keywords:* #meta.keywords_list.join(", ")]}
    if has(g("article_classification")){parbreak();[*Paper type:* #g("article_classification")]}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{if not meta.is_blind{author-front();sec("cover-letter",[Cover letter])};return}
  if part=="supplement"{set figure(numbering:"S1");set math.equation(numbering:"(S1)");sec("supplementary",[Supplementary material]);return}
  if part in ("figures","plates","tables","captions"){
    for c in (s("body"),s("tables"),s("figures"),render-appendix(),plate-content()){source-art(c)}
    if part=="captions"{sec("figure-legends",[Figure and plate captions]);separate-art(image,legends:true);separate-art(image,legends:true,plates:true)}
    else{separate-art(if part=="tables"{table}else{image},artwork:part!="tables",plates:part=="plates")}
    return
  }
  author-front()
  structured()
  {
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if full{f}
        else if n!=none{block(align(center,[\[Insert #f.supplement #n here\]]))}
      }
      else{f}
    }
    show footnote:f=>{
      counter("ijilt-note").step()
      context{let n=counter("ijilt-note").get().first();[#super([\[#n\]])#metadata((n:n,loc:f.location(),body:f.body))<ijilt-note>]}
    }
    let b=s("body");let ns=if has(b){b.at("children",default:(b,))}else{()}
    let method=ns.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","material and methods","methodology"))
    let method-last()=if has(s("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);s("ai-research")}
    if method!=none{let next=ns.slice(method+1).position(e=>e.func()==heading and e.depth==1);let stop=if next==none{ns.len()}else{method+1+next};ns.slice(0,stop).join();method-last();ns.slice(stop).join()}
    else{ns.join();if has(s("ai-research")){heading(numbering:none,[Methods]);method-last()}}
    s("tables");s("figures");render-appendix();plate-content()
  }
  statements()
  if full and not meta.is_blind{sec("acknowledgements",[Acknowledgements]);sec("funding",[Research funding]);sec("author-biography",[Author biographies]);sec("competing-interests",[Competing interests])}
  context {
    let entries=query(<ijilt-note>)
    if entries.len()>0 or has(s("endnotes")){
      heading(numbering:none,[Notes])
      for e in entries{block(width:100%,above:4pt,[\[#e.value.n\] #e.value.body])}
      s("endnotes")
    }
  }
  bib([References],12pt,8.7pt)
  if not full{
    context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){heading(numbering:none,[Figure and plate captions]);s("figure-legends");separate-art(image,legends:true);separate-art(image,legends:true,plates:true)}
    if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding")) or has(s("author-biography"))){block([Author acknowledgements, funding and biographies are supplied separately.])}
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if not meta.is_blind and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }else{
    sec("figure-legends",[Figure and plate captions]);sec("supplementary",[Supplementary material])
    if not meta.is_blind{sec("cover-letter",[Cover letter])}
  }
}
