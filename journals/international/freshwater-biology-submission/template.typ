#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let has(x) = x not in (none, "", [], (), [ ])
  let s(k) = slots.at(if meta.is_blind and k in ("author-contributions","data-availability","competing-interests","ethics-statement","consent","ai-declaration"){k+"-blind"}else{k}, default: [])
  let g(k,d:"")=meta.at(k,default:d)
  let a=if meta.is_blind{()}else{meta.authors}
  let part=g("document_part",d:"main")
  let ai-mode=g("ai_use",d:"none")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:right)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8pt,spacing:8pt,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:6pt) if part in ("main","revision","complete")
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
    }
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let sec(k,label,required:false)=if has(s(k)) or required{
    heading(outlined:false,label)
    s(k)
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(outlined:false,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8pt,entry-spacing:8pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let abstract()={
    heading([Abstract])
    let doc=s("abstract")
    if has(doc){
      let nodes=doc.at("children",default:(doc,))
      let groups=()
      let current=()
      for node in nodes{
        if node.func()==parbreak {
          if current.len()>0{groups.push(current.join());current=()}
        }else{current.push(node)}
      }
      if current.len()>0{groups.push(current.join())}
      if groups.len()==0{doc}
      else if nodes.any(n=>n.func()==enum){doc}
      else{enum(..groups,numbering:"1.")}
    }
  }
  let symbol(n)={
    let syms=("†","‡","§","¶")
    syms.at(calc.rem(n - 1,syms.len()))*int(calc.floor((n - 1)/syms.len())+1)
  }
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
      block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{[is supplied as separate artwork.]}else{[is supplied as a separate table.]}])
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
  if part in ("tables","figures"){
    set page(numbering:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(s("appendix"))
    separate-art(if part=="tables"{table}else{image})
    return
  }
  if part=="supplement"{
    sec("supplementary",[Supporting information])
    return
  }
  if part=="cover-letter"{
    if not meta.is_blind{title-page();s("cover-letter")}
    return
  }
  if part=="title-page"{
    title-page()
    sec("data-availability",[Data Availability Statement],required:true)
    sec("competing-interests",[Conflict of Interest],required:true)
    sec("funding",[Funding])
    sec("ethics-statement",[Ethics statement])
    sec("consent",[Consent])
    return
  }
  title-page()
  abstract()
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
  let body-with-disclosure()={
    if ai-mode=="content" and has(s("ai-declaration")) and method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      sec("ai-declaration",[AI disclosure])
      nodes.slice(stop).join()
    }else{
      body
      if ai-mode=="content" and has(s("ai-declaration")){
        sec("ai-declaration",[AI disclosure for Methods])
      }
    }
  }
  if part=="revision"{collect-displays(body-with-disclosure())}
  else{body-with-disclosure()}
  if (not meta.is_blind and (has(s("acknowledgements")) or has(s("funding")))) or has(s("ai-declaration")){
    heading(outlined:false,[Acknowledgments])
    if not meta.is_blind{
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){s("funding");parbreak()}
    }
    sec("ai-declaration",[AI disclosure])
  }
  if meta.authors.len()>2 or has(s("author-contributions")){
    heading(outlined:false,[Author Contributions])
    if has(s("author-contributions")){s("author-contributions")}
    else{[Supply the author contribution statement before submission.]}
  }
  sec("data-availability",[Data Availability Statement],required:true)
  sec("competing-interests",[Conflict of Interest],required:true)
  sec("ethics-statement",[Ethics statement])
  sec("consent",[Consent])
  bib()
  if part=="revision"{
    collect-displays({s("tables");s("figures");render-appendix()})
    context if query(<export-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      heading(outlined:false,[Figure captions])
      s("figure-legends")
      separate-art(image,legends:true)
    }
  }else{
    if has(s("tables")){s("tables")}
    if has(s("figures")){s("figures")}
    sec("figure-legends",[Figure captions])
    render-appendix()
  }
  if has(s("supplementary")){
    if part=="complete"{pagebreak(weak:true);sec("supplementary",[Supporting information])}
    else{[Supporting information is supplied separately.];parbreak()}
  }
  if not meta.is_blind and has(s("cover-letter")){
    if part=="complete"{pagebreak(weak:true);title-page();s("cover-letter")}
    else{[The cover letter is supplied separately.];parbreak()}
  }
}
