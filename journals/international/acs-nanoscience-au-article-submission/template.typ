#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {
    let filtered=slots
    for k in ("ai-declaration","ai-research","data-availability","author-contributions","funding","competing-interests"){filtered.insert(k,slots.at(k+"-blind",default:none))}
    filtered
  } else {slots}
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let title=meta.title
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  let c-mail=corr.filter(a=>a.at("email",default:"")!="")
  let affine(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=authors.map(affine).flatten().dedup()
  let lead=if meta.at("double_spacing",default:false) {14pt} else {2pt}
  set document(title: if title == "" {"Untitled manuscript"} else {title},author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,footer-descent:22pt,
    footer:context align(center,text(font:latin-serif,size:10pt,counter(page).display("1"))))
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,hyphenate:true,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:15pt,justify:true)
  set heading(numbering:none)
  show heading: set text(weight:"bold",size:14.4pt)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:18pt,below:10pt,sticky:true)
  show heading.where(level:1): h=>if h.body in ([Introduction], [INTRODUCTION], [introduction]){[]}else{h}
  show heading.where(level:2): set text(size:12pt)
  show heading.where(level:3): set text(size:10pt)
  show heading.where(level:4): set text(size:10pt,style:"italic")
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set table(inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{0.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show: oni-figures
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  show raw.where(block:true): oni-raw-block
  let bib()=if has(s("bibliography")) or has(s("bib_manual")) {
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:5pt)}else{s("bib_manual")}
  }
  let supplement-content(k)={
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s(k)
  }
  let toc-art(w,h0) = context {
    let img=block(width:w,breakable:false,s("toc-graphic"))
    let h1=measure(img,width:w).height
    let k=if h1<=h0 or h1==0pt {100%} else {h0/h1*100%}
    align(center+horizon,scale(x:k,y:k,reflow:true,img))
  }
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    heading[Cover letter]
    if named {
      if title!="" {block(width:100%,below:12pt,align(center,text(size:14pt,title)))}
      if authors.len()>0 {authors.map(a=>a.name).join(", ");parbreak()}
      if places.len()>0 {places.join("; ");parbreak()}
      if c-mail.len()>0 {c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ");parbreak()}
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      if "cover-letter" in slots {slots.at("cover-letter")}
    }
  } else if part in ("supporting","review-only") {
    set par(first-line-indent:0pt)
    heading(if part=="supporting"{[Supporting Information]}else{[Information for Review Only]})
    if title!="" {block(width:100%,below:10pt,align(center,text(size:17.28pt,title)))}
    if named and authors.len()>0 {block(width:100%,below:12pt,align(center,authors.map(a=>a.name).join(", ")))}
    if named and places.len()>0 {block(width:100%,below:12pt,align(center,places.join("; ")))}
    supplement-content(if part=="supporting"{"supplementary-information"}else{"review-only"})
    bib()
  } else if part=="toc-graphic" {
    set page(width:3.25in,height:1.75in,margin:0pt,footer:none,header:none,numbering:none)
    show figure: f=>f.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    if has(s("toc-graphic")) {toc-art(3.25in,1.75in)}
  } else {
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    block(width:100%,sticky:authors.len()>0,align(center,{
      set par(leading:8.2pt)
      text(size:17.28pt,title)
    }))
    if named and authors.len()>0 {
      block(width:100%,align(center,text(size:12pt,authors.map(a=>{
        let ids=affine(a).map(v=>str(places.position(b=>b==v)+1)).join(",")
        [#a.name#if a in corr {super("*")}#if ids!="" {super(ids)}]
      }).join(", ",last:", and "))))
      if places.len()>0 {
        for (i,p) in places.enumerate() {
          block(width:100%,align(center,text(size:12pt)[#super(str(i+1))#p]))
        }
      }
      if c-mail.len()>0 {
        block(width:100%,align(center,text(size:12pt)[\*Email: #c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ")]))
      }
      if meta.at("corresponding_postal_address",default:"")!="" {block(width:100%,align(center,text(size:10pt,meta.corresponding_postal_address)))}
      for a in authors{if has(a.at("note",default:"")) or has(a.at("present_address",default:"")){block(width:100%,align(center,text(size:10pt,[#a.name: #a.at("note",default:"")#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}])))}}
      if has(s("author-note")){block(width:100%,align(center,text(size:10pt,s("author-note"))))}
    }
    if has(s("abstract")) {
      pad(x:25pt,{
        set text(size:9pt)
        set par(first-line-indent:15pt,justify:true,leading:3.8pt,spacing:4pt)
        block(width:100%,sticky:true,align(center,strong([Abstract])))
        slots.abstract
      })
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", "); parbreak()}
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
      show figure: f => context {
        pdf.artifact([#metadata((key:chunk.key,index:chunk.index,target:f.at("label",default:none),image:f.kind==image))<acs-artwork-position>])
        f
      }
      chunk.body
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
  let body=s("body")
  let nodes=if has(body){body.at("children",default:(body,))}else{()}
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","experimental section","materials and methods","experimental methods","methodology"))
  let ai-method()=if has(s("ai-research")){heading(level:2,[Use of AI in research]);s("ai-research")}
  let methods=if method==none and (has(s("methods")) or has(s("ai-research"))){[ #heading[Methods] #s("methods") #ai-method() ]}
  if method!=none and (has(s("methods")) or has(s("ai-research"))){
    let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
    let stop=if next==none{nodes.len()}else{method+1+next}
    print-narrative((s("introduction"),nodes.slice(0,stop).join(),s("methods"),ai-method(),nodes.slice(stop).join()))
  }else{print-narrative((s("introduction"),body,methods))}
  if has(s("data-availability")) {heading[Data Availability];s("data-availability")}
  if has(s("supporting-note")) {heading[Supporting Information];s("supporting-note")}
  if has(s("author-contributions")){heading[Author Contributions];s("author-contributions")}
  if has(s("competing-interests")){heading[Competing Interests];s("competing-interests")}
  let ack=slots.at("acknowledgements",default:none)
  let ai=slots.at("ai-declaration",default:none)
  if (named and has(ack)) or has(ai) or has(s("funding")){
    heading[Acknowledgments]
    if named and has(ack){ack}
    if has(s("funding")){parbreak();s("funding")}
    if has(ai){
      if named and has(ack){parbreak()}
      ai
    }
  }
  if part == "main" and (
    slots.at("supplementary-information", default: none) not in (none, [], [ ])
  ) {
    block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", [Supporting information is supplied separately.]))
  }
  bib()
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
        show heading.where(level:1): h=>block(width:100%,above:18pt,below:10pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(start,stop).join()
      }
    }
  }
  if part=="preview"{
    for (k,label) in (("supplementary-information",[Supporting information]),("review-only",[Information for Review Only])){
      if has(s(k)){
        pagebreak(weak:true)
        heading(label)
        supplement-content(k)
      }
    }
  }else if has(s("review-only")){block([Information for review only is supplied separately.])}
  if named and part=="preview" and has(s("cover-letter")) {
    pagebreak(weak:true);heading[Cover letter];s("cover-letter")
  } else if named and part=="main" and has(s("cover-letter")) {
    block(width:100%,above:6pt,below:6pt,text(style:"italic",[The cover letter is supplied separately.]))
  }
  if has(s("toc-graphic")) {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    block(width:100%,below:8pt,[For Table of Contents Only])
    show figure: it=>it.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    toc-art(3.25in,1.75in)
  }
  }
}
