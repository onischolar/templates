#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let corr=authors.filter(a=>a.at("corresponding",default:false))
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
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show:oni-figures.with(layout:p=>{
    if p.kind!=table{return oni-figure-layout(p)}
    p.words
    if p.above{p.captions}
    context{
      let start=here()
      counter("mtod-table-note").update(0)
      {show footnote:f=>{counter("mtod-table-note").step();context{let n=counter("mtod-table-note").get().first();[#super(numbering("a",n))#metadata((loc:f.location(),mark:n,body:f.body))<mtod-table-note>]}};p.body}
      if not p.above{p.captions}
      if p.note!=none{block(p.note)}
      context for n in query(selector(<mtod-table-note>).after(start).before(here())){block([#super(numbering("a",n.value.mark)) #n.value.body])}
    }
  })
  show footnote.entry:e=>context if not query(<mtod-table-note>).any(x=>x.value.loc==e.note.location()){e}
  let toc-art(w,h0) = context {
    let img=block(width:w,breakable:false,s("graphical-abstract"))
    let h1=measure(img,width:w).height
    let k=if h1<=h0 or h1==0pt {100%} else {h0/h1*100%}
    align(center+horizon,scale(x:k,y:k,reflow:true,img))
  }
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
    else if named and k in na{fallback}
    parbreak()
  }
  let cover-conflicts()=if has(s("competing-interests")) or "competing-interests" in na {declaration("competing-interests",[Conflicts of interest],[All authors declared that there are no conflicts of interest.],private:true)}
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    heading[Cover letter]
    if named {
      separate-front()
      for a in corr.filter(a=>a.at("email",default:"")!=""){link("mailto:"+a.email,a.email);parbreak()}
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      s("cover-letter");s("nomenclature-cover")
      cover-conflicts()
    }
  } else if part=="supporting" {
    set par(first-line-indent:0pt)
    heading[Supporting Information]
    separate-front()
    supplement-body()
    refs()
  } else if part=="graphical-abstract" {
    set page(width:12.28cm,height:7.30cm,margin:0pt,footer:none,header:none,numbering:none)
    show figure: f=>f.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if has(s("graphical-abstract")) {toc-art(12.28cm,7.30cm)}
  } else {
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    if has(meta.title){block(width:100%,sticky:true,align(center,text(size:17.28pt,meta.title)))}
    if named and authors.len()>0{
      align(center,authors.map(a=>[#a.name#if a in corr{super("*")}#if affine(a).len()>0{super(affine(a).map(u=>str(places.position(v=>v==u)+1)).join(","))}]).join(", "))
      for (i,u) in places.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){block([#a.name: #a.at("email",default:"") #if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}])}
        if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
      }
      if has(meta.at("corresponding_postal_address",default:"")){block([Correspondence address: #meta.corresponding_postal_address])}
      if has(s("author-note")){s("author-note")}
    }
    let parts=(("abstract-aim",[Aim]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))) or has(meta.at("trial_registration",default:"")){
      block(width:100%,sticky:true,below:6pt,strong([Abstract]))
      for (k,label) in parts{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
      if has(s("abstract")){s("abstract")}
      if has(meta.at("trial_registration",default:"")){block(width:100%,[Trial registration: #meta.trial_registration])}
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}
  if has(s("abbreviations")) {heading[Abbreviations];s("abbreviations")}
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
  let print-narrative(parts) = context {
    let art = ("figures", "tables").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let paragraphs = parts.map(groups).flatten()
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first = art.map(chunk => {
      paragraphs.position(paragraph => found.any(m => {
        (m.key, m.index) == (chunk.key, chunk.index) and m.target != none and m.target in references(paragraph) and found.filter(x => x.target == m.target).len() == 1 and m.target not in main-found
      }))
    })
    let put(i) = {
      let chunk = art.at(i)
      show figure: f => context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
        f
      }
      chunk.body
      parbreak()
    }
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
        put(j)
      }
    }
    for j in range(art.len()).filter(j=>target-first.at(j)==none) {
      put(j)
    }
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
  let method-ethics=s(if named{"methods-ethics"}else{"methods-ethics-blind"})
  let ai=s(if named{"ai-methods"}else{"ai-methods-blind"})
  let method-ai()=if has(ai){heading(level:2,numbering:none)[Use of artificial intelligence in research];ai;parbreak()}
  let sec(k,t)=if has(s(k)) or (k=="methods" and (has(method-ethics) or has(ai))){
    [#heading(numbering:none,t) #if has(s(k)){s(k)} #if k=="methods" and has(method-ethics){parbreak();method-ethics} #if k=="methods"{method-ai()}]
  }
  let missing(start,stop)=ordered.slice(start,stop).filter(x=>x.first() not in seen).map(x=>sec(..x))
  let cursor=if seen.len()==0{2}else{0}
  let parts=missing(0,cursor)
  let in-methods=false
  for n in nodes{
    let key=head-key(n)
    if n.func()==heading and n.depth==1 and in-methods{parts.push(method-ai());in-methods=false}
    if key=="methods"{in-methods=true}
    if key in keys{
      let pos=keys.position(x=>x==key)
      if pos>=cursor{parts+=missing(cursor,pos);cursor=pos+1}
    }
    parts.push(n)
    if key in keys and has(s(key)){parts.push(s(key))}
    if key=="methods" and has(method-ethics){parts.push(method-ethics)}
  }
  if in-methods{parts.push(method-ai())}
  parts+=missing(cursor,ordered.len())
  if has(s("nomenclature-rationale")){parts.push(s("nomenclature-rationale"))}
  print-narrative((parts.join(),))
  if named and has(s("acknowledgements")) {heading[Acknowledgments];s("acknowledgements")}
  if has(s("supporting-note")) {heading[Supplementary material];s("supporting-note")}
  heading[Declarations]
  if named{
    heading(level:2)[Authors’ contributions]
    if has(s("author-contributions")){s("author-contributions")}
    else if authors.len()==1{[The author contributed solely to the article.]}
    parbreak()
  }
  declaration("data-availability",[Availability of data and materials],[Not applicable.])
  declaration("ai-declaration",[Declaration of Generative AI Use],[Not applicable.])
  declaration("funding",[Financial support and sponsorship],[None.],private:true)
  declaration("competing-interests",[Conflicts of interest],[All authors declared that there are no conflicts of interest.])
  declaration("ethics-statement",[Ethical approval and consent to participate],[Not applicable.])
  declaration("consent-publication",[Consent for publication],[Not applicable.])
  if part=="complete" and has(s("supplementary-information")) {
    pagebreak(weak:true)
    heading[Supporting information]
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    supplement-body()
  }
  refs()
  if has(s("appendix")) {
    let pieces=s("appendix").at("children",default:(s("appendix"),))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())) {
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:18pt,below:10pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table).or(figure.where(kind:image)): set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  if named and (has(s("cover-letter")) or has(s("nomenclature-cover"))){
    if part=="complete"{pagebreak(weak:true);heading[Cover letter];s("cover-letter");s("nomenclature-cover");cover-conflicts()}
  }
  if part=="complete" and has(s("graphical-abstract")) {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    block(width:100%,below:8pt,[Graphical abstract])
    show figure: it=>it.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    toc-art(12.28cm,7.30cm)
  }
  }
}
