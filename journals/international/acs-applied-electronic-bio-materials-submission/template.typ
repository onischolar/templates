#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show:oni-academic-defaults
  let s(k)=slots.at(if (meta.is_blind) and k in ("data-availability",) {k+"-blind"} else {k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let aem=g("target_journal",d:"aabm")=="aem"
  let aom=g("target_journal",d:"aabm")=="aom"
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  show: if aom{oni-figures.with(layout:p=>{
    if p.kind==image{
      oni-figure-layout((..p,note:none,footnotes:none))
      let alt=alt-values(p.body).filter(x=>x not in (none,"") and x!=number-text(p.title)).dedup()
      if alt.len()>0{block(width:100%,above:4pt,[*Alt text:* #alt.join("; ")])}
      if p.note!=none{block(above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })}else{body=>body}
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let section(k,title,allow:true)=if allow and has(s(k)){
    heading(numbering:none,title)
    s(k)
  }
  let toc-content()=context{
    let art=block(width:234pt,{
      show figure:f=>f.body
      s("toc-graphic")
    })
    let height=measure(art,width:234pt).height
    let ratio=if height>126pt{126pt/height*100%}else{100%}
    align(center,scale(x:ratio,y:ratio,reflow:true,art))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:14.3pt,entry-spacing:14.3pt)}
    else{s("bib_manual")}
  }
  let notice(body)=block(width:100%,above:6pt,below:6pt,text(style:"italic",body))
  let title-line()=if has(meta.title){block(width:100%,below:10pt,align(center,text(size:16pt,weight:"bold",meta.title)))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:center)
  set text(font:latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:16pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  let art-lead=if g("article_type",d:"article")=="review"{13pt}else{3pt}
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(leading:art-lead,spacing:art-lead,first-line-indent:0pt)
  show table:set text(size:10pt)
  show table.cell:set par(leading:art-lead,spacing:art-lead,first-line-indent:0pt)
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
  section("abstract",[Abstract])
  if meta.keywords_list.len()>0 {
    block(width:100%,above:6pt,below:8pt,[*Keywords:* #meta.keywords_list.join(", ")])
  }
  let artwork-node(el) = el.func() in (figure, table) or (el.has("child") and el.child.func() == (context none).func())
  let groups(c, artwork: false) = if not has(c) { () } else {
    c.at("children", default: (c,)).fold(([],), (acc, el) => {
      if el.func() == parbreak { acc + ([],) }
      else if artwork and artwork-node(el) { acc + (el, []) }
      else { acc.slice(0, -1) + (acc.last() + el,) }
    }).filter(has)
  }
  let references(c)=if c.func()==ref{(c.target,)}
  else if c.has("children"){c.children.map(references).flatten()}
  else if c.has("body") or c.has("child"){references(c.at("body",default:c.at("child",default:none)))}
  else{()}
  let labels(c)=if c.func()==heading and c.depth==1{(lower(number-text(c.body)),)}
  else if c.has("children"){c.children.map(labels).flatten()}
  else if c.has("body") or c.has("child"){labels(c.at("body",default:c.at("child",default:none)))}
  else{()}
  let print-narrative() = context {
    let art = ("schemes", "charts", "graphs").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let communication = g("article_type",d:"article")=="letter" and not aom
    let experimental-run = aem and communication
    let narrative(k) = if (if k=="body" { communication } else { experimental-run }) and has(s(k)) { oni-run-in-headings(s(k), levels:range(1,7)) } else { s(k) }
    let body-groups=groups(narrative("body"))
    let method-groups=groups(narrative("experimental-methods"))
    let intro=if aem{body-groups.position(p=>"introduction" in labels(p))}else{none}
    let end=if intro!=none{range(intro+1,body-groups.len()).find(i=>labels(body-groups.at(i)).any(x=>x in ("results","results and discussion","results & discussion","discussion","conclusion","conclusions")))}else{none}
    let known-method=aem and body-groups.any(p=>labels(p).any(x=>x in ("methods","method","experimental","experimental section","materials and methods","methodology")))
    let insert-at=if aem and g("article_type",d:"article")=="article" and not known-method and end!=none{end}else{body-groups.len()}
    let method-heading=not (aem or aom) or not method-groups.any(p=>labels(p).any(x=>x in ("methods","method","experimental","experimental section","materials and methods","methodology")))
    let paragraphs=body-groups.slice(0,insert-at)+method-groups+body-groups.slice(insert-at)
    let found = query(<acs-artwork-position>).map(m => m.value)
    let main-found = query(<acs-main-position>).map(m => m.value)
    let target-first=art.map(chunk=>paragraphs.position(paragraph=>found.any(m=>{
      (m.key,m.index)==(chunk.key,chunk.index) and m.target!=none and m.target in references(paragraph) and found.filter(x=>x.target==m.target).len()==1 and m.target not in main-found
    })))
    // Each native artwork gets an independent Scheme/Chart number; the original Figure counter
    // is restored after that element, so an ordinary Figure or a legacy graph remains sequential.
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
      let in-method = i >= insert-at and i < insert-at + method-groups.len()
      if i==insert-at and method-groups.len()>0 and not experimental-run and method-heading {
        heading(numbering:none,outlined:false)[Experimental Section]
      }
      {
        show figure: f => context {
          if f.has("label") { pdf.artifact([#metadata(f.label)<acs-main-position>]) }
          f
        }
        if (if in-method {experimental-run}else{communication}) {
          show heading: h => text(size:12pt,weight:"regular",style:"normal",h.body)+[. ]
          paragraph
        } else { paragraph }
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
  print-narrative()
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
  refs()
  if mode=="main" {
    if has(s("supporting-information")){notice([Supporting information is submitted separately.])}
    if has(s("review-only")){notice([Information for review only is submitted separately.])}
  }
  if has(s("toc-graphic")){
    heading(numbering:none)[TOC Graphic]
    block(width:100%,toc-content())
  }
  if mode=="preview"{
    for (k,t) in (("supporting-information",[Supporting Information]),("review-only",[Information for Review Only])){
      if has(s(k)){
        pagebreak(weak:true)
        heading(numbering:none,t)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          show figure.where(kind:image):set figure(numbering:n=>"S"+str(n))
          show figure.where(kind:table):set figure(numbering:n=>"S"+str(n))
          set math.equation(numbering:n=>[(S#n)])
          s(k)
        }
      }
    }
  }
}
