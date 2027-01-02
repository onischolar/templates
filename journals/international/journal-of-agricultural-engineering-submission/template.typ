#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-statement"){k+"-blind"}else{k}, default: [])
  let g(k,d:"")=meta.at(k,default:d)
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:16pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:4pt,spacing:4pt)
  let units(x)=x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs=a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x)=units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let title-page()={
    if has(meta.title){block(width:100%,below:12pt,align(center,strong(meta.title)))}
    if not meta.is_blind {
      if a.len()>0 {
        block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("present_address",default:"")){footnote([Present address: #x.present_address])}]).join(", "))
        for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u.name])}
      }
      if has(g("correspondence")){block(g("correspondence"))}
      s("contact-details")
      for x in a{
        if has(x.at("email",default:"")){
          block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name, #x.email])
        }
        if has(x.at("orcid",default:"")){block(width:100%,[#x.name: #x.orcid])}
      }
      heading(outlined:false,[Contributions])
      s("author-contributions")
    }
    heading(outlined:false,[Conflict of interest])
    s("competing-interests")
    heading(outlined:false,[Availability of data and materials])
    s("data-availability")
    if not meta.is_blind and has(s("acknowledgements")){heading(outlined:false,[Acknowledgements]);s("acknowledgements")}
    if has(s("ai-statement")){heading(outlined:false,[Declaration of Gen-AI and AI-assisted technologies in the writing process]);s("ai-statement")}
    if not meta.is_blind and has(s("funding")){heading(outlined:false,[Funding]);s("funding")}
  }
  let sec(k,label,required:false)=if has(s(k)) or required{
    heading(outlined:false,label)
    s(k)
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(outlined:false,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let abstract()={
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.sorted(key:x=>lower(str(x))).join(", ")])}
  }
  let symbol(n)=numbering("a",n)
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
          let mark=symbol(counter("export-table-note").get().first())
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
    }else if p.kind==image{
      p.words
      align(center,p.body);p.captions;if p.note!=none{block(p.note)};p.footnotes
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
  let collect-displays(doc)={
    show selector(figure.where(kind:table)).or(figure.where(kind:image)):f=>context {
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:v.body,title:v.title,note:v.note,translated:v.translated,footnotes:v.footnotes))<export-art>])
      block(width:100%,[#f.supplement #if n!=none{n} #[appears at the end of the manuscript.]])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    doc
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
  if part in ("tables","figures","legends"){
    set page(numbering:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    if part=="legends"{sec("figure-legends",[Figure legends])}
    separate-art(if part=="tables"{table}else{image},legends:part=="legends")
    return
  }
  if part=="appendix"{render-appendix();return}
  if part=="supplement"{
    sec("supplementary",[Supporting information])
    return
  }
  if part=="cover-letter"{
    if not meta.is_blind{title-page();s("cover-letter")}
    return
  }
  if part=="title-page"{title-page();return}
  title-page()
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-clearance:9pt,number-align:right)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  abstract()
  collect-displays(s("body"))
  bib()
  collect-displays({s("tables");s("figures")})
  context if query(<export-art>).any(m=>m.value.kind==table){
    pagebreak(weak:true)
    separate-art(table)
  }
  context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true)
    heading(outlined:false,[Figures])
    separate-art(image)
    sec("figure-legends",[Figure legends])
  }
  if has(s("appendix")){
    pagebreak(weak:true)
    render-appendix()
  }
  if has(s("supplementary")){
    if part=="complete"{pagebreak(weak:true);sec("supplementary",[Supporting information])}
    else{[Supporting information is supplied separately.];parbreak()}
  }
  if not meta.is_blind and has(s("cover-letter")){
    if part=="complete"{pagebreak(weak:true);sec("cover-letter",[Cover letter])}
    else{[The cover letter is supplied separately.];parbreak()}
  }
}
