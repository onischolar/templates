#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ethics-statement") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: if g("document_part",d:"main")=="supplement" {()} else {a.map(x => x.name)})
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
      if has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:4.5pt,align(center,text(weight:"bold",size:18pt,meta.title)))}
    if a.len()>0{
      if a.any(x=>x.at("equal_contribution",default:false)){counter(footnote).update(1)}
      block(width:100%,below:8pt,align(center,a.map(x=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("equal_contribution",default:false){super("1")}#if x.at("corresponding",default:false){super("*")}#if x in author-notes{if x.at("equal_contribution",default:false) or x.at("corresponding",default:false){super(",")};footnote([#x.at("note",default:"")#if has(x.at("present_address",default:"")){[ Present address: #x.present_address]}])} ]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,style:"italic",[#super(numbering("a",i+1)) #u.name]))}
    }
    {set text(size:11pt,style:"italic");contact()}
    if a.any(x=>x.at("equal_contribution",default:false)){block(width:100%,text(size:11pt,style:"italic",[#super("1") These authors contributed equally to this work.]))}
  }
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm),numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:if g("double_spacing",d:false){15.6pt}else{3.6pt},spacing:if g("double_spacing",d:false){15.6pt}else{3.6pt},justify:false,first-line-indent:24pt)
  set heading(numbering:"1.1")
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:if g("double_spacing",d:false){20pt}else{12pt},below:if g("double_spacing",d:false){15.6pt}else{6pt},sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure.caption(position:top,separator:[: ])
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show figure.caption.where(position:top):set align(center)
  show figure.caption.where(position:top):set text(weight:"bold")
  show table: set text(size:12pt)
  show table.cell: set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}),inset:(x:5.4pt,y:2pt))
  show table:it=>block(stroke:(bottom:.5pt),breakable:true,it)
  // Collect original numbered figures and raw tables only in the separate export.
  let record-art(f)=context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<export-art>])
    }
  let source-art(content) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): record-art
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:[])=context {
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
    after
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
      table-body(p.body,after:if not p.above{v(6pt,weak:true);p.captions}else{[]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      let captions={if caption!=none{block(width:100%,above:6pt,caption)};if x.translated!=none{block(x.translated)}}
      if not legends and kind==table{if caption!=none{block(width:100%,below:6pt,sticky:true,align(center,strong(caption)))};if x.translated!=none{block(x.translated)};table-body(x.body)}else{
        if not legends{align(center,x.body)}
        captions
      }
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix() = {
      if has(s("appendix")) {
        let pieces=s("appendix").at("children",default:(s("appendix"),))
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
            show figure.where(kind:table).or(figure.where(kind:image)): set figure(numbering:n=>numbering("A.1",i+1,n))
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
    source-art(s("body"))
    source-art(s("experimental"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    if part=="captions"{sec("figure-legends",[Figure captions])}
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    return
  }
  if part=="contributions"{
    if not meta.is_blind{author-front();sec("author-contributions",[CRediT authorship contribution statement])}
    return
  }
  if part=="title-page"{
    author-front()
    if not meta.is_blind{
      sec("author-contributions",[CRediT authorship contribution statement])
      if has(s("competing-interests")){sec("competing-interests",[Declaration of competing interest])}
      else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none,outlined:false)[Declaration of competing interest];[The authors declare that they have no conflicts of interest in this work.]}
    }
  }
  if part in ("preview","main"){
    author-front()
    let structured-abstract = (("abstract-background",[Introduction]),("abstract-methods",[Material and Methods]),("abstract-key-results",[Results]),("abstract-discussion",[Discussion]),("abstract-conclusions",[Conclusions]))
    if (g("abstract_format",d:"structured") == "structured" and has(s("abstract"))) or structured-abstract.any(x=>has(s(x.first()))) {
      heading(numbering:none,outlined:false,level:1,[Abstract])
      for (k,label) in structured-abstract {
        if has(s(k)) {if g("abstract_format",d:"structured")=="standard" {[#s(k) ]} else {block(width:100%,below:4pt,[#strong(label): #s(k)])}}
      }
      if has(s("abstract")) {s("abstract")}
    } else {sec("abstract",[Abstract])}
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("notation",[Nomenclature])
    {
      show figure.where(kind:image):f=>if g("figures_placement",d:"tail")=="tail"{record-art(f)}else{f}
      s("body")
      if has(s("experimental")){heading(level:1,[Materials and methods]);s("experimental")}
      s("tables")
      s("figures")
    }
    if not meta.is_blind {sec("author-contributions",[CRediT authorship contribution statement])}
    if has(s("ethics-statement")){sec("ethics-statement",[Ethics statement])}else{
      heading(numbering:none,outlined:false)[Ethics statement]
      if g("ethics_status",d:"unspecified")=="not-applicable"{[Not applicable.];parbreak()}
    }
    if has(s("competing-interests")){sec("competing-interests",[Declaration of competing interest])}
    else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none,outlined:false)[Declaration of competing interest];[The authors declare no competing interests.];parbreak()}
    sec("data-availability",[Data availability])
    sec(if meta.is_blind or not has(s("ai-declaration")){"ai-declaration-blind"}else{"ai-declaration"},[Declaration of generative AI and AI-assisted technologies])
    if not meta.is_blind and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none,outlined:false)[Acknowledgments]
      if has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(s("funding")){block(width:100%,[Funding: #s("funding")])}
    }
    bib([References],12pt,if g("double_spacing",d:false){15.6pt}else{3.6pt})
    {
      show figure.where(kind:image):f=>if g("figures_placement",d:"tail")=="tail"{record-art(f)}else{f}
      render-appendix()
    }
    if g("figures_placement",d:"tail")=="tail"{
      context if query(<export-art>).any(m=>m.value.kind==image){
        pagebreak(weak:true)
        heading(numbering:none,outlined:false)[Figures]
        separate-art(image)
      }
      sec("figure-legends",[Figure legends])
    }else{sec("figure-legends",[Figure legends])}
    if not meta.is_blind{sec("author-biographies",[Author profile])}
  }
  if part=="highlights" or (part=="preview" and has(s("highlights"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("highlights",[Highlights])
  }
  if part=="graphical-abstract" {
    set page(width:1328 / 300 * 1in,height:531 / 300 * 1in,margin:0pt,numbering:none)
    show figure.where(kind:image): f=>context {
      let p=oni-parts(f)
      if p==none{return f}
      let caption-text=if p.title!=none{p.title.at("text",default:"")}else{""}
      let alt-text=p.body.at("alt",default:"")
      let caption=if p.title!=none and not (has(caption-text) and caption-text==alt-text){p.title}
      let extra={if has(caption){caption};if has(p.translated){parbreak();p.translated};if has(p.note){parbreak();p.note}}
      if has(extra){grid(rows:(1fr,auto),columns:1,align:center,p.body,extra)}
      else{align(center+horizon,p.body)}
    }
    {show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],11pt,if g("double_spacing",d:false){14.3pt}else{4pt})}
  }
  if not meta.is_blind and part=="biographies"{sec("author-biographies",[Author profile])}
}
