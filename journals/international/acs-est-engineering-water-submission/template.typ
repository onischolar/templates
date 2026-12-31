#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k=="ai-declaration" {"ai-declaration-blind"} else if (meta.is_blind) and k in ("data-availability","ethics-statement") {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let section(k,title,allow:true)={
    if allow and has(s(k)){
      heading(numbering:none,title)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")){
      heading(numbering:none)[References]
      render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:6pt)
    }else if has(s("bib_manual")){
      heading(numbering:none)[References]
      s("bib_manual")
    }
  }
  let notice(body)=block(width:100%,above:6pt,below:6pt,text(style:"italic",body))
  let toc-content()=context{
    let art=block(width:234pt,{
      show figure:f=>f.body
      s("toc-graphic")
    })
    let height=measure(art,width:234pt).height
    let ratio=if height>126pt{126pt/height*100%}else{100%}
    align(center,scale(x:ratio,y:ratio,reflow:true,art))
  }
  let title-line()={
    if has(meta.title){block(width:100%,below:10pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
  }
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8pt,spacing:12pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:16pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show table:set text(size:10pt)
  show table.cell:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  set table(inset:(x:4pt,y:4pt))
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  if mode in ("supporting","review-only"){
    let k=if mode=="supporting"{"supporting-information"}else{"review-only"}
    if has(s(k)){
      heading(numbering:none,if mode=="supporting"{[Supporting Information]}else{[Information for Review Only]})
      title-line()
      if named and authors.len()>0{block(width:100%,below:8pt,align(center,authors.map(a=>a.name).join(", ")))}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      show figure.where(kind:image):set figure(numbering:n=>"S"+str(n))
      show figure.where(kind:table):set figure(numbering:n=>"S"+str(n))
      set math.equation(numbering:n=>[(S#n)])
      s(k)
      refs()
    }
    return
  }
  if mode=="toc-graphic"{
    set page(width:234pt,height:126pt,margin:0pt,header:none,footer:none,numbering:none)
    if has(s("toc-graphic")){toc-content()}
    return
  }
  set footnote.entry(separator:none,clearance:3pt) if mode=="main"
  let in-table=state("est-in-table",false)
  let in-body=state("est-in-body",false)
  show table:it=>{
      in-table.update(true)
      set footnote(numbering:"a)") if mode=="main"
      if mode=="main"{counter(footnote).update(0)}
      it
      in-table.update(false)
    }
  show footnote:f=>context{
      if mode!="main" or in-table.get() or not in-body.get(){f}else{
        [#metadata(f.location()) <est-body-note> #text(style:"italic")[\[Body footnote not accepted by ACS ES&T Engineering / Water; integrate into the text: #f.body\]]]
      }
    }
  show footnote.entry:f=>context{
      if not query(<est-body-note>).any(e=>e.value==f.note.location()){f}
    }
  title-line()
  if named and authors.len()>0{
    block(width:100%,below:8pt,align(center,authors.map(a=>[
      #a.name
      #let indices=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if indices.len()>0{super(indices.join(","))}
      #if a in contacts{super([\*])}
    ]).join(", ")))
    for (i,u) in orgs.enumerate(){
      block(width:100%,below:4pt,align(center,[#super(str(i+1)) #u]))
    }
    for a in contacts{
      if has(a.at("email",default:"")){block(width:100%,below:4pt,align(center,[*Correspondence:* #a.email]))}
    }
    if has(s("author-note")){block(width:100%,below:6pt,s("author-note"))}
  }
  if has(g("word_count")){block(width:100%,below:6pt,[Word count: #g("word_count")])}
  in-body.update(true)
  section("abstract",[Abstract])
  in-body.update(false)
  if meta.keywords_list.len()>0 {
    block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])
  }
  in-body.update(true)
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and (el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = {
    if c.func() == ref { return (c.target,) }
    if c.has("children") { return c.children.map(references).flatten() }
    if c.has("body") { return references(c.body) }
    if c.has("child") { return references(c.child) }
    ()
  }
  let print-narrative(parts) = context {
    let art = ("schemes", "charts", "graphs").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      let token = (chunk.key, chunk.index)
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == token and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    let put(i, placed) = {
      let chunk = art.at(i)
      let special = chunk.key in ("schemes", "charts")
      let label = if chunk.key == "schemes" { [Scheme] } else if chunk.key == "charts" { [Chart] } else { [Figure] }
      let number = placed.filter(j => art.at(j).key == chunk.key and found.any(m => (m.key, m.index) == (chunk.key, art.at(j).index) and m.image)).len() + 1
      show figure.where(kind:image): set figure(supplement:label, numbering: _ => str(number)) if special
      show figure.where(kind:image): set figure.caption(position:top) if special
      {
        show figure: f => context {
          pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
          f
        }
        chunk.body
      }
      if special and found.any(m => (m.key,m.index)==(chunk.key,chunk.index) and m.image) {
        counter(figure.where(kind:image)).update(n=>calc.max(n - 1, 0))
      }
      parbreak()
    }
    let placed = ()
    for (i, paragraph) in paragraphs.enumerate() {
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<acs-main-position>]) }
          f
        }
        paragraph
      }
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i) {
        put(j, placed)
        placed.push(j)
      }
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none) {
      put(j, placed)
      placed.push(j)
    }
  }
  print-narrative((s("body"),))
  in-body.update(false)
  section("ethics-statement",[Ethics Statement])
  section("key-messages",[Key Messages])
  section("supporting-note",[Supporting Information])
  if (named and has(s("acknowledgements"))) or has(s("ai-declaration")){
    heading(numbering:none)[Acknowledgments]
    if named and has(s("acknowledgements")){s("acknowledgements")}
    if has(s("ai-declaration")){
      if named and has(s("acknowledgements")){parbreak()}
      s("ai-declaration")
    }
  }
  section("funding",[Funding],allow:named)
  section("author-contributions",[Author Contributions],allow:named)
  section("competing-interests",[Competing Interests],allow:named)
  section("data-availability",[Data Availability Statement])
  if has(s("appendix")){
    in-body.update(true)
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let starts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      let lo=if i==0{0}else{starts.at(i)}
      let hi=starts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:16pt,below:6pt,sticky:true,strong([Appendix #letter.#if h.body!=[Appendix]{[ #h.body]}]))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        nodes.slice(lo,hi).join()
      }
    }
  }
  in-body.update(false)
  refs()
  if has(s("toc-graphic")){
    heading(numbering:none)[TOC Graphic]
    block(width:100%,toc-content())
  }
  if mode=="preview"{
    for (k,t) in (("supporting-information",[Supporting Information]),("review-only",[Information for Review Only])){
      if has(s(k)){
        pagebreak(weak:true)
        heading(numbering:none,t)
        if k in ("supporting-information","review-only"){
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          {
            show figure.where(kind:image):set figure(numbering:n=>"S"+str(n))
            show figure.where(kind:table):set figure(numbering:n=>"S"+str(n))
            set math.equation(numbering:n=>[(S#n)])
            s(k)
          }
        }else{s(k)}
      }
    }
  }else if mode=="main" {
    if has(s("supporting-information")){notice([Supporting information: Not included in this submission — export Document output → Supporting information.])}
    if has(s("review-only")){notice([Review-only information: Not included in this submission — export Document output → Review-only information.])}
  }
}
