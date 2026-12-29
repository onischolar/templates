#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","competing-interests","ethics-statement","informed-consent","code-availability") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let cofirst=if has(g("co_first_authors")){a.filter(x=>g("co_first_authors").split(regex("[ \\t]*;[ \\t]*")).contains(x.name))}else{()}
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0{
      if cofirst.len()>0{counter(footnote).update(1)}
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x in cofirst{super("1")}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if cofirst.len()>0{block(width:100%,[#super("1") These authors contributed equally.])}
    contact()
  }
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:if g("double_spacing",d:false){15.6pt}else if g("review_spacing",d:false){8.7pt}else{9pt},spacing:if g("double_spacing",d:false){15.6pt}else if g("review_spacing",d:false){8.7pt}else{8pt},justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:9pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)
  set table(stroke:(_,y)=>if y==0{(top:.9pt,bottom:.5pt)},align:top+left,inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let record-art(f)=context {
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
  }
  let raw-art(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
  let source-art(content) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):record-art
    show table:raw-art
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
      x.footnotes
    }
  }
  let render-appendix() = context {
      let regular=here()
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
            show heading.where(level:1): h=>block(width:100%,above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){context{c.update(c.at(regular))}}
      }
  }
  let section-order=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("methods",[Materials and methods]))
  let ordered-body()={
    let aliases=(introduction:("introduction","background"),results:("results","result"),discussion:("discussion","results and discussion"),methods:("methods","materials and methods","materials & methods","experimental","experimental methods"))
    let key(h)=aliases.keys().find(k=>lower(number-text(h.body)) in aliases.at(k))
    let b=s("body")
    let nodes=if has(b){b.fields().at("children",default:(b,))}else{()}
    let hs=nodes.enumerate().filter(((i,h))=>h.func()==heading and h.fields().at("depth",default:0)==1 and key(h)!=none)
    let keys=hs.map(((i,h))=>key(h))
    if hs.len()==0{
      for (k,label) in section-order.slice(0,3){sec(k,label)}
      if has(b){b;parbreak()}
      for (k,label) in section-order.slice(3){sec(k,label)}
    }else{
      let placements=section-order.enumerate().filter(((r,p))=>p.first() not in keys).map(((r,p))=>{
        let nxt=hs.find(((i,h))=>section-order.position(x=>x.first()==key(h))>r)
        (if nxt==none{nodes.len()}else{nxt.first()},p)
      })
      show heading.where(level:1):h=>context{h;let k=key(h);if k!=none and k in keys and has(s(k)){let seen=counter("jgg-section-"+k);if seen.get().first()==0{seen.step();s(k);parbreak()}}}
      for (i,x) in nodes.enumerate(){for (_,p) in placements.filter(((j,p))=>j==i){sec(p.first(),p.last())};x}
      for (_,p) in placements.filter(((j,p))=>j==nodes.len()){sec(p.first(),p.last())}
    }
  }
  let part=g("document_part",d:"main")
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    source-art(ordered-body())
    source-art(render-appendix())
    source-art(s("tables"))
    source-art(s("figures"))
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  let cover()=if not meta.is_blind {
    author-front()
    sec("cover-letter",[Cover letter])
    sec("cover-related-work",[Relevant prior publications])
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{author-front()}
  if part in ("preview","main"){
    author-front()
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    if has(g("word_count")){block(width:100%,text(size:10pt,[Word count: #g("word_count")]))}
    {
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
        record-art(f)
        let n=if f.numbering==none{[]}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        block(width:100%,above:6pt,below:6pt,text(style:"italic",[#f.supplement #n #if f.kind==table{[follows the references.]}else{[is supplied separately; see the figure legends.]}]))
      }
      show table:t=>pdf.artifact([#raw-art(t)#block(above:6pt)[Unnumbered table follows the references.]])
      ordered-body()
      render-appendix()
    }
    sec("ethics-statement",[Ethics statement])
    sec("informed-consent",[Informed consent])
    heading(numbering:none,outlined:false,level:1,[Data availability])
    if has(s("data-availability")){s("data-availability")}
    sec("code-availability",[Code availability])
    if not meta.is_blind {sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Conflict of interest])
    if not meta.is_blind {sec("funding",[Funding])}
    sec(if meta.is_blind or not has(s("ai-declaration")){"ai-declaration-blind"}else{"ai-declaration"},[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])
    if not meta.is_blind {sec("acknowledgements",[Acknowledgments])}
    bib([References],11pt,if g("double_spacing",d:false){14.3pt}else if g("review_spacing",d:false){7.98pt}else{4pt})
    // Collect external user art after body, preserving original numbering and all long table cells.
    {
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):record-art
      show table:raw-art
      s("tables");s("figures")
    }
    context if query(<export-art>).any(m=>m.value.kind==table){
      pagebreak(weak:true);heading(numbering:none,outlined:false,[Tables]);separate-art(table)
    }
    context if has(s("figure-legends")) or query(<export-art>).any(m=>m.value.kind==image){
      pagebreak(weak:true);heading(numbering:none,outlined:false,[Figure legends])
      if has(s("figure-legends")){s("figure-legends")}
      separate-art(image,legends:true)
    }
    if part=="preview"{context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none,outlined:false,[Figures]);for (i,x) in query(<export-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};if x.n!=none{block(width:100%,[#x.supplement #x.n])};align(center,x.body)}}}
    if part == "main" {
      if not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work"))){block(width:100%,[The cover letter is submitted separately.])}
      if has(s("supplementary")) {
        block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material is supplied in a separate file.]))
      }
    }
  }
  if part=="preview" and not meta.is_blind and (has(s("cover-letter")) or has(s("cover-related-work"))){pagebreak(weak:true);cover()}
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    {
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      set figure(numbering:"S1");set math.equation(numbering:"(S1)")
      show figure.where(kind:image):it=>{pagebreak(weak:true);it;pagebreak(weak:true)}
      sec("supplementary",[Supplementary material])
    }
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if g("double_spacing",d:false){14.3pt}else if g("review_spacing",d:false){7.98pt}else{4pt})}
  }
}
