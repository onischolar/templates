#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","competing-interests","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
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
      if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:21pt)}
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
    set par(justify:false,first-line-indent:0pt)
    block(width:100%,below:6pt,text(weight:"bold",size:18pt,g("article_type",d:"Research")))
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:18pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,align(center,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10.5pt,style:"italic",[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()
  }
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:latin-serif,size:10.5pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:13.65pt,spacing:13.65pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:16pt,below:10pt,sticky:true)
  show heading.where(level:2):set text(size:10.5pt,style:"italic")
  show heading.where(level:3):set text(size:10.5pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10.5pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:10.5pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry: set text(size:9pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3pt)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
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
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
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
  let prose(x) = {
    if g("document_part",d:"main") != "main" or not has(x) { x }
    else if x.func() == footnote {
      [ (#prose(x.body))]
    } else if x.func() in (figure, table) {x}
    else if x.func() in (emph, strong, underline, strike) {x.func()(prose(x.body))}
    else if x.func() == quote {
      let fields = x.fields()
      let body = fields.remove("body")
      quote(..fields, prose(body))
    }
    else if x.func() == list.item {list.item(prose(x.body))}
    else if x.func() == enum.item {
      let n = x.at("number", default: none)
      if n != none {enum.item(n, prose(x.body))} else {enum.item(prose(x.body))}
    }
    else if x.func() in (list, enum) {
      let fields = x.fields()
      let children = fields.remove("children")
      x.func()(..fields, ..children.map(prose))
    }
    else if x.has("children") {x.children.map(prose).join()}
    else {x}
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
            show heading.where(level:1): h=>block(width:100%,above:16pt,below:10pt,sticky:true,strong([Appendix#if starts.len()>1{[ #letter]}#if h.body!=[Appendix]{[. #h.body]}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            prose(pieces.slice(start,stop).join())
          }
        }
      }
  }
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let required(k,label,private:false)={
    if not private or named{
      heading(numbering:none,outlined:false,level:1,label)
      if has(s(k)){s(k)}
    }
  }
  let cover()=if named{author-front();sec("cover-letter",[Cover letter])}
  let ga()={
    show figure:f=>f.body
    s("graphical-abstract")
  }
  let abstract()=if has(s("abstract")){
    heading(numbering:none,outlined:false,level:1,[Abstract])
    if part=="main"{
      show selector(figure).or(table,image): it=>block(width:100%,[Figures and tables are not allowed in the abstract. Move this item to the main text. It is retained in Complete proof.])
      show footnote:f=>[ (Footnotes are not allowed in the abstract; the original is retained in Complete proof.)]
      s("abstract")
    }else{s("abstract")}
  }
  if part in ("figures","tables"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(s("body"));source-art(s("figures"));source-art(s("tables"));source-art(render-appendix())
    separate-art(if part=="tables"{table}else{image})
  }else if part=="cover-letter"{cover()}
  else if part=="graphical-abstract"{
    set page(width:80mm,height:auto,margin:0pt,numbering:none)
    ga()
  }else if part=="highlights"{sec("highlights",[Highlights])}
  else if part=="supplement"{
    author-front()
    sec("supplementary",[Electronic Supplementary Material])
    bib([References],10.5pt,13.65pt)
  }else{
    author-front()
    abstract()
    if meta.keywords_list.len()>0{heading(numbering:none,outlined:false,level:1,[Keywords]);block(width:100%,meta.keywords_list.join("; "))}
    sec("notation",[Nomenclature])
    prose(s("body"))
    sec("figures",[Figures]);sec("tables",[Tables])
    render-appendix()
    if has(s("supplementary")) or has(s("supplementary-description")){
      heading(numbering:none,outlined:false,level:1,[Electronic Supplementary Material])
      if has(s("supplementary-description")){s("supplementary-description")}
      if part=="main" and has(s("supplementary")){block[Electronic supplementary material is supplied separately.]}
    }
    required("author-contributions",[CRediT authorship contribution statement],private:true)
    required("competing-interests",[Declaration of competing interest])
    required("acknowledgements",[Acknowledgements],private:true)
    if named{sec("funding",[Funding])}
    required("data-availability",[Data availability])
    required("ai-declaration",[Use of AI statement])
    bib([References],10.5pt,13.65pt)
    heading(numbering:none,outlined:false,level:1,[Graphical abstract])
    if has(s("graphical-abstract")){ga()}
    if part=="preview"{
      if has(s("highlights")){pagebreak(weak:true);sec("highlights",[Highlights])}
      if has(s("supplementary")){pagebreak(weak:true);sec("supplementary",[Electronic Supplementary Material])}
      if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    }else{
      if has(s("highlights")){block[Highlights are supplied separately.]}
      if named and has(s("cover-letter")){block[The cover letter is supplied separately.]}
    }
  }
}
