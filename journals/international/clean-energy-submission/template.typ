#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let alt-plain(c)=if c==none {""} else if c.has("text") {c.text} else if c.func() in ([ ].func(),linebreak,parbreak) {" "} else if c.has("children") {c.children.map(alt-plain).join("")} else if c.has("body") {alt-plain(c.body)} else {""}
  let image-alt-values(c)=if c==none {()} else if c.func()==image {(c.at("alt",default:none),)} else {c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=alt-plain(title)).dedup()
  let alt-line(body,title)=block(width:100%,above:4pt,align(left,[*Alt text:* #let values=meaningful-alt(body,title); #if values.len()==0 {[]} else {values.join("; ")}]))
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement","competing-interests","ai-declaration","funding","author-contributions") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let author-notes=a.filter(x=>has(x.at("note",default:"")))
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
      if has(x.at("phone",default:"")){block([#x.name: #x.phone])}
      if has(x.at("email",default:"")) or x.at("corresponding",default:false){
        block(width:100%,[#if x.at("corresponding",default:false){[Corresponding author: ]}#x.name#if has(x.at("email",default:"")){[, #x.email]}])
      }
      if g("include_orcid",d:true) and has(x.at("orcid",default:"")){block(width:100%,text(size:11pt,[#x.name: #x.orcid]))}
    }
  }
  let author-front()={
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:14pt,meta.title))}
    if a.len()>0{
      block(width:100%,below:8pt,a.enumerate().map(((i,x))=>[#x.name#if has(marks(x)){super(marks(x))}#if x.at("corresponding",default:false){super("*")}#if has(x.at("present_address",default:"")){footnote(numbering:"1",[Present address: #x.present_address])}#if x in author-notes{footnote(x.note)}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    contact()

  }
  set page(paper:"us-letter",margin:(top:1.25in,bottom:1in,left:1in,right:1in),numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:(amount:0.5in,all:true))
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:24pt,below:6pt,sticky:true)
  show heading.where(level:2):set block(above:6pt,below:0pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,style:"normal",weight:"bold")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"normal")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set footnote.entry(separator:none)
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  show figure.caption: set text(size:9pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(stroke:(x:none,y:.45pt),inset:(x:4pt,y:7.8pt))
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
    }else{oni-figure-layout(p);if p.kind==image{alt-line(p.body,p.title)}}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if legends and kind==image{alt-line(x.body,x.title)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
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
            show heading.where(level:1): h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let part=g("document_part",d:"manuscript")
  let private()=if not meta.is_blind{
    sec("author-contributions",[Author Contribution Statement])
    sec("author-note",[Author note])
  }
  let title-part()={author-front();private()}
  let graphical()={
    show figure.where(kind:image):set figure(numbering:none)
    show figure.caption:none
    show figure.where(kind:image):f=>{let p=oni-parts(f);if p!=none{p.body}else{f.body}}
    s("graphical-abstract")
  }
  if part=="graphical-abstract"{set page(numbering:none);graphical();return}
  if part=="teaser"{sec("teaser",[Teaser text]);return}
  if part in ("figures","tables","captions"){
    set page(numbering:none)
    source-art(s("body"))
    source-art(s("tables"))
    source-art(s("figures"))
    source-art(render-appendix())
    separate-art(if part=="tables"{table}else{image},legends:part=="captions")
    if part=="captions"{sec("figure-legends",[Additional figure captions])}
    return
  }
  if part=="cover-letter"{if not meta.is_blind{title-part();sec("cover-letter",[Cover letter])};return}
  if part=="title"{title-part();return}
  if part=="supplement"{sec("supplement",[Supplementary data]);return}
  author-front()
  if not meta.is_blind{private()}
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%)[*Keywords:* #meta.keywords_list.join("; ")]}
  let body()={s("body");s("tables");s("figures");render-appendix()}
  if part=="complete"{body()}else{
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((kind:image,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        block(width:100%,above:6pt,below:6pt,breakable:false)[#f.supplement #n. #p.title #alt-line(p.body,p.title)]
        if p.translated!=none{block(p.translated)}
        if p.note!=none{block(p.note)}
        p.footnotes
      }else{f}
    }
    body()
  }
  if not meta.is_blind{sec("acknowledgements",[Acknowledgements])}
  sec("funding",[Funding])
  sec("competing-interests",[Conflict of interest statement])
  sec("ethics-statement",[Ethics statement])
  sec("data-availability",[Data availability statement])
  sec("ai-declaration",[AI disclosure])
  sec("nomenclature",[Nomenclature])
  bib([References],12pt,8.7pt)
  sec("figure-legends",[Additional figure captions])
  if part=="complete"{
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary data])}
    if has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[Graphical abstract];graphical()}
    if has(s("teaser")){pagebreak(weak:true);sec("teaser",[Teaser text])}
    if not meta.is_blind and has(s("cover-letter")){pagebreak(weak:true);sec("cover-letter",[Cover letter])}
  }else{
    if has(s("supplement")){block([Supplementary data are supplied separately.])}
    if has(s("graphical-abstract")){block([Graphical abstract is supplied separately.])}
  }
}
