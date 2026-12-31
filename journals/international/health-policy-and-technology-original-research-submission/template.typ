#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","consent-participate","funding","ai-declaration") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")) or has(x.at("present_address",default:"")))
  let marks(x)=units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(",")
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none,level:1,label)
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
      if g("include_orcid",d:false) and has(x.at("orcid",default:"")){block(width:100%,text(size:10pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(size:10pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(x.at("degree",default:"")){[, #x.degree]}#if has(x.at("position",default:"")){[, #x.position]}#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:10pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    for x in author-notes{block([#x.name: #x.at("note",default:"") #if has(x.at("present_address",default:"")){[Present address: #x.present_address]}])}
    contact()
  }
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,top-edge:.85em,bottom-edge:-.15em,hyphenate:false)
  set par(leading:13pt,spacing:13pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:10pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt,weight:"regular")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption: set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  show figure.caption: set text(size:10pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:10pt)
  show table.cell: set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:4pt))
  // Collect original numbered figures and raw tables only in the separate export.
  let source-art(content, main:false, eaddenda:false) = {

    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes,eaddenda:eaddenda))<export-art>])
      if main and not eaddenda{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[is supplied separately.]}else{[is supplied separately.] }])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[],eaddenda:eaddenda))<export-art> #if main and not eaddenda{block([Table is supplied separately.])}])
    if main{content}else{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<inline-body-note>).any(m=>m.value==f.note.location()){f}}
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
  let separate-art(kind, legends:false, tail:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.eaddenda)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and (i>0 or tail){pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()=if has(s("appendix")){context{
    let old-h=counter(heading).get()
    let old-i=counter(figure.where(kind:image)).get()
    let old-t=counter(figure.where(kind:table)).get()
    let old-e=counter(math.equation).get()
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
    counter(heading).update(old-h)
    counter(figure.where(kind:image)).update(old-i)
    counter(figure.where(kind:table)).update(old-t)
    counter(math.equation).update(old-e)
  }}
  let part=g("document_part",d:"main")
  let title-line()=if has(meta.title){block(width:100%,below:10pt,text(size:10pt,meta.title))}
  let title-page()={
    if meta.is_blind{title-line();return}
    author-front()
    if has(g("phone")){block([Telephone: #g("phone")])}
    if has(g("fax")){block([Fax: #g("fax")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
    block([Running title: #g("short_title")])
    block([Funding: #if has(s("funding")){s("funding")}else if g("no_funding",d:false){[None]}])
    block([Competing interests: #if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[None declared]}])
    block([Ethical approval: #if has(s("ethics-statement")){s("ethics-statement")}else if g("no_ethics_required",d:false){[Not required]}])
    sec("acknowledgements",[Acknowledgements])
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let cover()=if not meta.is_blind{
    title-line()
    for (label,key) in (([Manuscript and software],"cover-file-software"),([Proprietary data, models or methods],"cover-proprietary"),([Sponsors and financial relationships],"cover-sponsors"),([Sponsor independence],"cover-sponsor-independence")){
      block(width:100%,label);s(key);parbreak()
    }
    s("cover-letter");parbreak();contact()
  }
  let manuscript-body()={
    // Art capture intercepts figures and bare tables before their footnotes are rendered.
    show footnote:f=>context {[(#f.body)#metadata(f.location())<inline-body-note>]}
    s("body")
  }
  if part=="highlights"{title-line();sec("highlights",[Highlights]);return}
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{cover();return}
  if part in ("figures","tables","captions","supplement"){
    set footnote.entry(separator:none)
    source-art(manuscript-body());source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())
    if part=="supplement"{sec("supplementary",[Supplementary material]);bib([References],10pt,13pt)}
    else{separate-art(if part=="tables"{table}else{image},legends:part=="captions");if part=="captions"{s("figure-legends")}}
    return
  }
  if part=="preview" or not meta.is_blind{title-page();pagebreak(weak:true)}
  title-line()
  let ab=(("abstract-objectives",[Objectives]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
  if has(s("abstract")) or ab.any(x=>has(s(x.first()))){
    heading(numbering:none,[Abstract])
    if has(s("abstract")){s("abstract");parbreak()}
    for (k,label) in ab{if has(s(k)){block(width:100%,[#label: #s(k)])}}
  }
  sec("plain-language-summary",[Public Interest Summary])
  if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  source-art({manuscript-body();s("tables");s("figures");render-appendix()},main:true)
  if part!="preview" and has(s("highlights")){block([Highlights are supplied separately.])}
  sec("data-availability",[Data availability])
  sec("ai-declaration",[Declaration of AI-assisted technologies])
  bib([References],10pt,13pt)
  if part=="preview"{sec("highlights",[Highlights]);separate-art(table,tail:true);separate-art(image,tail:true);sec("figure-legends",[Additional figure legends]);sec("supplementary",[Supplementary material]);if not meta.is_blind and ("cover-letter","cover-file-software","cover-proprietary","cover-sponsors","cover-sponsor-independence").any(k=>has(s(k))){pagebreak(weak:true);cover()}}
  else if has(s("supplementary")){block([Supplementary material is supplied separately.])}
}
