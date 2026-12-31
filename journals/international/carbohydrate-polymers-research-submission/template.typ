#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k) = slots.at(if (meta.is_blind) and k in ("data-availability","ethics-statement") {k+"-blind"} else {k}, default: [])
  let g(k, d: "") = meta.at(k, default: d)
  let has(x) = x not in (none, "", [], (), [ ])
  let a = if meta.is_blind { () } else { meta.authors }
  let title = if has(meta.title) { meta.title } else { "Manuscript" }
  set document(title: title, author: a.map(x => x.name))
  let units(x) = x.at("affiliation_list",default:()).filter(u=>has(u.name))
  let orgs = a.map(units).flatten().dedup(key:u=>u.name)
  let marks(x) = units(x).map(u=>str(orgs.position(v=>v.name==u.name)+1)).join(",")
  let enname(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let enunit(x) = if has(x.at("name_en", default: "")) { x.name_en } else { x.name }
  let sec(k, label) = {
    if has(s(k)) {
      heading(numbering:none,outlined:false,level:1,label)
      s(k)
    }
  }
  let bib(label, size, lead) = {
    if has(s("bibliography")) {
      heading(numbering:none,outlined:false,level:1,label)
      render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:12pt)
    }
  }
  let contact() = {
    if not meta.is_blind {
      let val = g("correspondence")
      if has(val) { block(width:100%,val) }
      if has(s("contact-details")) { s("contact-details");parbreak() }
      if has(g("present_address")){block([Present address: #g("present_address")])}
      let contacts=a.filter(x=>x.at("corresponding",default:false))
      let e=a.filter(x=>has(x.at("email",default:"")))
      if contacts.len()==0 and e.len()>0{contacts=(e.first(),)}
      for x in contacts {
        if has(x.at("email", default:"")) {
          block(width:100%,[Corresponding author: #x.name (#x.email)])
        }
        if has(x.at("orcid",default:"")) {
          block(width:100%,text(size:11pt,[#x.name: #x.orcid]))
        }
      }
    }
  }
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption: set text(size:12pt)
  show figure.caption.where(position:top): set block(sticky:true)
  show table: set text(size:12pt)
  show table.cell: set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  set table(inset: (x:3pt,y:3pt))
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:2pt)

  set table(inset:(x:4pt,y:4pt))
  let part=g("document_part",d:"preview")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if (g("line_numbers",d:true) and part in ("preview","main"))
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  let plain(c)={
    if c.func()==text{c.text}
    else if c.has("children"){c.children.map(plain).join("")}
    else{""}
  }
  let section-key(x)={
    let name=lower(plain(x.body))
    if name in ("introduction","background"){"introduction"}
    else if name in ("methods","method","materials and methods","materials & methods","experimental"){"methods"}
    else if name in ("results","result"){"results"}
    else if name in ("discussion",){"discussion"}
    else if name in ("conclusion","conclusions"){"conclusions"}
    else{none}
  }
  let named-section(k,title)=if has(s(k)){
    let content=s(k)
    let nodes=content.fields().at("children",default:(content,))
    if not nodes.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1){heading(title)}
    content
    parbreak()
  }
  let content=s("body")
  let nodes=if has(content){content.fields().at("children",default:(content,))}else{()}
  let keys=nodes.filter(x=>x.func()==heading and x.fields().at("depth",default:0)==1).map(section-key)
  let has-body(k)=k in keys
  let print-body()={
    if not has-body("introduction"){named-section("introduction",[Introduction])}
    if not has-body("introduction") and not has-body("methods"){named-section("methods",[Materials and methods])}
    let intro-start=nodes.position(x=>x.func()==heading and x.fields().at("depth",default:0)==1 and section-key(x)=="introduction")
    let next=if intro-start==none{none}else{nodes.enumerate().find(((i,x))=>i>intro-start and x.func()==heading and x.fields().at("depth",default:0)==1)}
    let after-intro=if next==none{nodes.len()}else{next.first()}
    show heading.where(level:1):h=>context {
      h
      let key=section-key(h)
      if key!=none and key in keys and has(s(key)) {
        let seen=counter("cp-named-"+key)
        if seen.get().first()==0{seen.step();s(key);parbreak()}
      }
    }
    for (i,x) in nodes.enumerate(){
      if has-body("introduction") and not has-body("methods") and i==after-intro{named-section("methods",[Materials and methods])}
      x
    }
    if has-body("introduction") and not has-body("methods") and after-intro==nodes.len(){named-section("methods",[Materials and methods])}
    for (k,title) in (("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions])){
      if not has-body(k){named-section(k,title)}
    }
  }

  set footnote.entry(separator:none) if part=="captions"
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if part=="title-page" {
    if has(meta.title){block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind {
      contact()

    }
  }
  if part in ("preview","main") {
    if has(meta.title) {block(width:100%,below:10pt,text(weight:"bold",size:16pt,meta.title))}
    if a.len()>0 {
      block(width:100%,below:8pt,a.map(x=>[#x.name#if has(marks(x)){super(units(x).map(u=>numbering("a",orgs.position(v=>v.name==u.name)+1)).join(","))}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,text(size:11pt,[#super(numbering("a",i+1)) #u.name]))}
    }
    if not meta.is_blind{contact()}
    sec("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
    sec("abbreviations",[Abbreviations])
    print-body()
    if not meta.is_blind {sec("funding",[Funding]);sec("author-contributions",[CRediT authorship contribution statement])}
    sec("competing-interests",[Declaration of competing interest])
    sec("ethics-statement",[Ethics statement])
    sec("data-availability",[Data availability])
    sec("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    if has(s("tables")){s("tables")}
    if has(s("figures")){s("figures")}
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
    if not meta.is_blind {sec("acknowledgements",[Acknowledgements])}
    bib([References],12pt,8.7pt)
  }
  if part == "main" {
    if has(s("supplementary")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supplementary material: Not included in this submission — export Document output → Supplementary material.]))
    }
    if has(s("figure-legends")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Separate figure captions: Not included in this submission — export Document output → Separate figure captions.]))
    }
    if has(s("graphical-abstract")) {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Graphical abstract: Not included in this submission — export Document output → Graphical abstract.]))
    }
  }
  if part=="graphical-abstract"{
    set page(width:13cm,height:auto,margin:0pt,numbering:none)
    set par.line(numbering:none)
    show figure:f=>f.body
    s("graphical-abstract")
  }else if part=="preview" and has(s("graphical-abstract")){
    pagebreak(weak:true)
    sec("graphical-abstract",[Graphical abstract])
  }
  if part=="supplement" or (part=="preview" and has(s("supplementary"))) {
    if part=="preview"{pagebreak(weak:true)}
    sec("supplementary",[Supplementary material])
    if part=="supplement" and has(s("supplementary")) {bib([References],12pt,8.7pt)}
  }
  if part=="captions" or (part=="preview" and has(s("figure-legends"))) {
    if part=="preview" {pagebreak(weak:true)}
    if part=="captions"{heading(numbering:none)[Figure captions];artwork(image,legends:true);parbreak();s("figure-legends")}else{sec("figure-legends",[Figure captions])}
  }
}
