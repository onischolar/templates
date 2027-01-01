#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,[],[ ],"")
  let part=meta.at("document_part",default:"main")
  let named=not meta.is_blind
  let authors=if named {meta.authors} else {()}
  let corr=authors.filter(a=>a.at("corresponding",default:false))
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
  set math.equation(numbering:"(1)")
  set figure.caption(separator:[: ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:4pt)
  show:oni-academic-defaults.with(table-align:center)
  show footnote.entry:f=>context{if not query(<par-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context{
    let start=here();counter("par-table-note").update(0);set text(size:9pt)
    {show footnote:f=>{counter("par-table-note").step();context{let mark=numbering("a",counter("par-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<par-table-note>]}};body}
    context{for m in query(selector(<par-table-note>).after(start).before(here())){block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}}
  }
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:3pt)
  show:oni-figures.with(layout:p=>{if p.kind==table{p.words;if p.above{p.captions;v(6pt,weak:true)};table-body(p.body);if not p.above{v(6pt,weak:true);p.captions};if p.note!=none{block(width:100%,above:4pt,p.note)}}else{oni-figure-layout(p)}})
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
    let val=s(if named or private{k}else{k+"-blind"})
    if named or has(val){
      heading(level:2,numbering:none,label)
      if has(val){val}else if named and k in na{fallback}
      parbreak()
    }
  }
  let cover-conflicts()=if has(s("competing-interests")) or "competing-interests" in na {declaration("competing-interests",[Conflicts of interest],[All authors declared that there are no conflicts of interest.],private:true)}
  if part=="cover-letter" {
    set par(first-line-indent:0pt,justify:false)
    heading[Cover letter]
    if named {
      separate-front()
      if c-mail.len()>0 {c-mail.map(a=>link("mailto:"+a.email,a.email)).join("; ");parbreak()}
      if meta.at("corresponding_postal_address",default:"")!="" {meta.corresponding_postal_address;parbreak()}
      s("cover-letter")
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
    if has(s("graphical-abstract")) {s("graphical-abstract")}
  } else {
  {
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:3pt)
    block(width:100%,sticky:authors.len()>0,align(center,{
      set par(leading:8.2pt)
      text(size:17.28pt,meta.title)
    }))
    if named and authors.len()>0 {
      v(12pt)
      block(width:100%,align(center,text(size:12pt,authors.map(a=>{
        let ids=affine(a).map(v=>str(places.position(b=>b==v)+1)).join(",")
        [#a.name#if a in corr {super("*")}#if ids!="" {super(ids)}]
      }).join(", ",last:", and "))))
      if places.len()>0 {
        v(8pt)
        for (i,p) in places.enumerate() {
          block(width:100%,align(center,text(size:12pt)[#super(str(i+1))#p]))
        }
      }
      for a in authors {
        if has(a.at("present_address",default:"")){block(width:100%,align(left,text(size:10pt,[#a.name — Present address: #a.present_address])))}
        if a.at("email",default:"")!="" or a.at("orcid",default:"")!=""{
          block(width:100%,align(left,text(size:10pt,[#a.name#if a in corr{[ (Corresponding author)]}: #if a.at("email",default:"")!=""{link("mailto:"+a.email,a.email)}#if a.at("orcid",default:"")!=""{[; ORCID: #a.orcid]}])))
        }
      }
      if meta.at("corresponding_postal_address",default:"")!="" {block(width:100%,align(center,text(size:10pt,meta.corresponding_postal_address)))}
      if has(s("author-note")){block(width:100%,align(center,text(size:10pt,s("author-note"))))}
    }
    let parts=(("abstract-aim",[Aim]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or parts.any(x=>has(s(x.first()))) or has(meta.at(if named{"trial_registration"}else{"trial_registration_blind"},default:"")){
      block(width:100%,sticky:true,below:6pt,strong([Abstract]))
      for (k,label) in parts{if has(s(k)){block(width:100%,[#strong(label): #s(k)])}}
      if has(s("abstract")){s("abstract")}
      if has(meta.at(if named{"trial_registration"}else{"trial_registration_blind"},default:"")){block(width:100%,[Trial registration: #meta.at(if named{"trial_registration"}else{"trial_registration_blind"},default:"")])}
    }
  }
  if meta.keywords_list.len()>0 {heading[Keywords]; meta.keywords_list.join(", ")}
  if has(s("abbreviations")){heading[Abbreviations];s("abbreviations")}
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
  let key(h)=if h.func()==heading and h.depth==1{
    let l=lower(number-text(h.body))
    if l in ("methods","materials and methods","methodology","methods and materials"){"methods"}
    else if l in ("results & discussion","results and discussion"){"results-and-discussion"}
    else{l}
  }else{""}
  let nodes=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
  let keys=ordered.map(x=>x.first())
  let seen=nodes.map(key).filter(x=>x in keys)
  let safe(k)=s(if named{k}else{k+"-blind"})
  let method-extra()={
    if has(safe("methods-ethics")){heading(level:2,numbering:none,[Ethical statement]);safe("methods-ethics")}
    if has(safe("ai-research")){heading(level:2,numbering:none,[Use of AI in research]);safe("ai-research")}
  }
  let section(k,label)=if has(s(k)) or k=="methods" and (has(safe("methods-ethics")) or has(safe("ai-research"))){
    heading(numbering:none,label);s(k);if k=="methods"{method-extra()}
  }
  let (parts,cursor,in-methods)=((),0,false)
  for n in nodes{
    let k=key(n)
    if n.func()==heading and n.depth==1{
      if in-methods{parts.push(method-extra());in-methods=false}
      if k in keys{
        let pos=keys.position(x=>x==k)
        if pos>=cursor{for x in ordered.slice(cursor,pos){if x.first() not in seen{parts.push(section(..x))}};cursor=pos+1}
      }
      parts.push(n)
      if k in keys and has(s(k)){parts.push(s(k))}
      if k=="methods"{in-methods=true}
    }else{parts.push(n)}
  }
  if in-methods{parts.push(method-extra())}
  for x in ordered.slice(cursor){if x.first() not in seen{parts.push(section(..x))}}
  print-narrative((parts.join(),))
  if named and has(s("acknowledgements")) {heading[Acknowledgments];s("acknowledgements")}
  if has(s("supporting-note")){heading[Supplementary material];s("supporting-note")}
  if named or ("author-contributions","data-availability","ai-declaration","funding","competing-interests","ethics-statement","consent-publication").any(k=>has(s(k+"-blind"))){heading[Declarations]}
  declaration("author-contributions",[Authors’ contributions],[])
  declaration("data-availability",[Availability of data and materials],[Not applicable.])
  declaration("ai-declaration",[AI and AI-assisted tools statement],[Not applicable.])
  declaration("funding",[Financial support and sponsorship],[None.])
  declaration("competing-interests",[Conflicts of interest],[All authors declared that there are no conflicts of interest.])
  declaration("ethics-statement",[Ethical approval and consent to participate],[Not applicable.])
  declaration("consent-publication",[Consent for publication],[Not applicable.])
  if has(safe("generative-ai-use")){heading[Declaration of Generative AI Use];safe("generative-ai-use")}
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
  if part=="preview" and has(s("supplementary-information")) {
    pagebreak(weak:true)
    heading[Supporting information]
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(math.equation).update(0)
    supplement-body()
  }
  if named and has(s("cover-letter")){
    if part=="preview"{pagebreak(weak:true);heading[Cover letter];s("cover-letter");cover-conflicts()}
  }
  if part=="preview" and has(s("graphical-abstract")) {
    pagebreak(weak:true)
    set text(font:latin-sans,size:10pt)
    block(width:100%,below:8pt,[Graphical abstract])
    show figure: it=>it.body
    set par(first-line-indent:0pt,leading:4pt,justify:false)
    s("graphical-abstract")
  }
  }
}
