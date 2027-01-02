#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let article=meta.at("article_type",default:"original")
  let simple-abstract=article in ("review","mini-review")
  let authors=if named {meta.authors} else {()}
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>a.at("email",default:"")!="")
  let corr=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let lead=if meta.at("double_spacing",default:false) {15.6pt} else {3pt}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  set heading(numbering:none)
  show heading: set text(weight:"bold",size:14.4pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:10pt,style:"italic",weight:"regular")
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  let table-body(content)=context{
    let start=here()
    counter("mrr-table-note").update(0)
    {
      show footnote:fn=>{
        counter("mrr-table-note").step()
        context{let mark=numbering("a",counter("mrr-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:fn.location(),body:fn.body))<mrr-table-note>]}
      }
      content
    }
    context{
      let notes=query(selector(<mrr-table-note>).after(start).before(here()))
      for item in notes{block(width:100%,above:3pt,[#super(item.value.mark) #item.value.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:e=>context if not query(<mrr-table-note>).any(m=>m.value.loc==e.note.location()){e}
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let refs() = if has(slots.bibliography) or has(s("bib_manual")){
    heading[References]
    if has(slots.bibliography){render-bib(slots.bibliography,size:10pt,leading:lead,entry-spacing:5pt)}
    else {s("bib_manual")}
  }
  let separate-front()={
    if meta.title!=""{block(width:100%,below:10pt,align(center,text(size:14pt,meta.title)))}
    if named and authors.len()>0{block(width:100%,below:6pt,align(center,authors.map(a=>a.name).join(", ")))}
    if named and places.len()>0{block(width:100%,below:6pt,align(center,places.join("; ")))}
  }
  let supplement-body()={
    show figure.where(kind:image):set figure(supplement:[Supplementary Figure])
    show figure.where(kind:table):set figure(supplement:[Supplementary Table])
    set math.equation(numbering:"(S1)")
    s("supplementary-information")
  }
  let na=str(meta.at("not_applicable_declarations",default:"")).split(regex("\\s*;\\s*"))
  let declaration(k,label,fallback,private:false)={
    if private and not named{return}
    heading(level:2,numbering:none,label)
    let val=s(if named or private{k}else{k+"-blind"})
    if has(val){val}
    else if k in na{fallback}
    parbreak()
  }
  let cover-conflicts()=if has(s("competing-interests")) or "competing-interests" in na {declaration("competing-interests",[Conflicts of interest],[All authors declared that there are no conflicts of interest.],private:true)}
  let cover-body()={
    heading[Cover letter]
    if named {
      separate-front()
      if c-mail.len()>0 {c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ");parbreak()}
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      s("cover-letter")
      cover-conflicts()
    }
  }
  let graphical-body()={
    show figure:f=>f.body
    s("graphical-abstract")
  }
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    cover-body()
  } else if part=="supporting" {
    set par(first-line-indent:0pt)
    heading[Supporting Information]
    separate-front()
    supplement-body()
    refs()
  } else if part=="graphical-abstract" {
    set page(paper:"a4",margin:1in,footer:none,header:none,numbering:none)
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if has(s("graphical-abstract")){graphical-body()}
  } else {
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    block(width:100%,sticky:authors.len()>0,align(center,text(size:17.28pt,meta.title)))
    for a in authors {
      let contact=affine(a)+("department","location","address","email","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
      block(width:100%,[#strong(a.name)#if a in corr{[ (Corresponding author)]}#if contact.len()>0{[: #contact.join("; ")]}])
      if has(a.at("present_address",default:"")){block[Present address: #a.present_address]}
    }
    if named and has(meta.at("corresponding_postal_address",default:"")){block(meta.corresponding_postal_address)}
    if named and has(s("author-note")){block(s("author-note"))}
    if named{
      for (k,title,empty) in (("funding",[Financial disclosure:],[None.]),("competing-interests",[Conflict of interest:],[The authors declare no conflicts of interest.])){
        let value=if has(s(k)){s(k)}else if k in na{empty}else{none}
        if has(value){block(width:100%,[#strong(title) #value])}
      }
    }
    let opening=if article=="short-report"{[Aim]}else{text(meta.at("abstract_opening",default:"Background"))}
    let parts=(("abstract-aim",opening),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))) or has(meta.at("trial_registration",default:"")){
      block(width:100%,sticky:true,below:6pt,strong([Abstract]))
      if simple-abstract{((s("abstract"),)+parts.map(x=>s(x.first()))).filter(has).join([ ])}
      else{
        for (k,label) in parts{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
        s("abstract")
      }
      if has(meta.at("trial_registration",default:"")){block(width:100%,[Trial registration: #meta.trial_registration])}
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}
  if "abbreviations" in slots {heading[Abbreviations];slots.at("abbreviations")}
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and (el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c) = if c.func() == ref { (c.target,) }
    else if c.has("children") { c.children.map(references).flatten() }
    else if c.has("body") { references(c.body) }
    else if c.has("child") { references(c.child) }
    else { () }
  let print-narrative(doc) = context {
    let art=("figures","tables").map(k=>groups(s(k),artwork:true).enumerate().map(((i,c))=>(key:k,index:i,body:c))).flatten()
    let paragraphs=groups(doc)
    let found=query(<mrr-art-position>).map(m=>m.value)
    let target-first=art.map(chunk=>{
      let match=found.find(m=>(m.key,m.index)==(chunk.key,chunk.index) and m.target!=none)
      if match!=none and found.filter(x=>x.target==match.target).len()==1{paragraphs.position(p=>match.target in references(p))}
    })
    let put(i)={
      let chunk=art.at(i)
      show figure:f=>context{
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none)))<mrr-art-position>])
        f
      }
      chunk.body
      parbreak()
    }
    for (i,paragraph) in paragraphs.enumerate(){
      paragraph
      parbreak()
      for j in range(art.len()).filter(j=>target-first.at(j)==i){put(j)}
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none){put(j)}
  }
  let ordered=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("results-and-discussion",[Results and discussion]),("conclusions",[Conclusions]))
  let head-key(h)=if h.func()==heading and h.depth==1{
    let label=lower(h.body.at("text",default:""))
    if label in ("materials and methods","methods","experimental"){return "methods"}
    if label in ("results & discussion","results and discussion"){return "results-and-discussion"}
    label
  }else{""}
  let nodes=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
  let keys=ordered.map(x=>x.first())
  let seen=nodes.map(head-key).filter(x=>x in keys)
  let method-notes=("methods-ethics","methods-ai").map(k=>s(if named{k}else{k+"-blind"})).filter(has).join(parbreak())
  let sec(k,t)=if has(s(k)) or (k=="methods" and has(method-notes)){
    [#heading(numbering:none,t) #s(k) #if k=="methods"{method-notes}]
  }
  let missing(start,stop)=ordered.slice(start,stop).filter(x=>x.first() not in seen).map(x=>sec(..x))
  let cursor=if seen.len()==0{2}else{0}
  let parts=missing(0,cursor)
  let inside-method=false
  for n in nodes{
    if n.func()==heading and n.depth==1 and inside-method{if has(method-notes){parts.push(method-notes)};inside-method=false}
    let key=head-key(n)
    if key in keys{
      let pos=keys.position(x=>x==key)
      if pos>=cursor{parts+=missing(cursor,pos);cursor=pos+1}
    }
    parts.push(n)
    if key in keys and has(s(key)){parts.push(s(key))}
    if key=="methods"{inside-method=true}
  }
  if inside-method and has(method-notes){parts.push(method-notes)}
  parts+=missing(cursor,ordered.len())
  print-narrative(parts.join())
  if named and has(s("acknowledgements")) {heading[Acknowledgments];s("acknowledgements")}
  if "supporting-note" in slots {heading[Supplementary material];slots.at("supporting-note")}
  heading[Declarations]
  if named{declaration("author-contributions",[Authors’ contributions],none,private:true)}
  declaration("data-availability",[Availability of data and materials],[Not applicable.])
  if has(s(if named{"ai-declaration"}else{"ai-declaration-blind"})){declaration("ai-declaration",[Declaration of Generative AI Use],[Not applicable.])}
  declaration("funding",[Financial support and sponsorship],[None.],private:true)
  declaration("competing-interests",[Conflicts of interest],[All authors declared that there are no conflicts of interest.])
  declaration("ethics-statement",[Ethical approval and consent to participate],[Not applicable.])
  declaration("consent-publication",[Consent for publication],[Not applicable.])
  if part=="preview" and has(s("supplementary-information")) {
    pagebreak(weak:true)
    heading[Supporting information]
    for c in (counter(figure.where(kind:table)),counter(figure.where(kind:image)),counter(math.equation)){c.update(0)}
    supplement-body()
  }
  refs()
  if has(s("appendix")) {
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())) {
      let letter=numbering("A",i+1)
      for c in (counter(heading),counter(figure.where(kind:table)),counter(figure.where(kind:image)),counter(math.equation)){c.update(0)}
      set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
      show heading.where(level:1): h=>block(width:100%,above:18pt,below:10pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
      show figure.where(kind:table).or(figure.where(kind:image)): set figure(numbering:n=>numbering("A.1",i+1,n))
      set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
      if starts.len()==0{heading(level:1,[Appendix])}
      pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
    }
  }
  if named and has(s("cover-letter")){
    if part=="preview"{pagebreak(weak:true);cover-body()}else{block[The cover letter is supplied separately.]}
  }
  if part=="main" and has(s("supplementary-information")){block[Supporting information is supplied separately.]}
  if part=="main" and has(s("graphical-abstract")){block[The graphical abstract is supplied separately.]}
  if part=="preview" and has(s("graphical-abstract")) {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    heading[Graphical abstract]
    graphical-body()
  }
  }
}
