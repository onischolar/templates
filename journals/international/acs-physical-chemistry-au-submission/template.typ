#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(if meta.is_blind and k in ("data-availability","competing-interests","ai-declaration","safety-statement"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let part=g("document_part",d:"main")
  let letter=g("article_type",d:"article")=="letter"
  let lead=if g("line_spacing",d:"double")=="one-and-half"{8.7pt}else{15.6pt}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1")
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false)
  set heading(numbering:if not letter and g("number_sections",d:"no")=="yes"{"1.1"}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(leading:4pt,spacing:4pt)
  let sec(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k)}
  let title()=if has(meta.title){block(width:100%,below:12pt,align(center,strong(meta.title)))}
  let contact()=if named{
    let units(x)=x.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let orgs=a.map(units).flatten().dedup()
    if a.len()>0{
      block(width:100%,align(center,a.map(x=>[#x.name#if units(x).len()>0{super(units(x).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if x.at("corresponding",default:false){super("*")}]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
    }
    let corr=a.filter(x=>x.at("corresponding",default:false))
    let emails=a.filter(x=>has(x.at("email",default:"")))
    let selected=if corr.len()>0{corr}else if emails.len()>0{(emails.first(),)}else{()}
    for x in selected{if has(x.at("email",default:"")){block(width:100%,[*Corresponding Author:* #x.name, #x.email])}}
    for x in a{
      if has(x.at("present_address",default:"")){block(width:100%,[*Present Address:* #x.name, #x.present_address])}
      if has(x.at("note",default:"")){block(width:100%,x.note)}
    }
    s("contact-details")
    sec("author-note",[Author Information])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let supplemental()={
    let ap=s("appendix")
    if has(ap){
      let nodes=ap.at("children",default:(ap,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:lead+6pt,below:lead,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
          show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if cuts.len()==0{heading(level:1)[Appendix]}
          nodes.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:nodes.len())).join()
        }
      }
    }
    if has(s("supporting-information")){
      heading(numbering:none,outlined:false)[Supporting Information]
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      set figure(numbering:"S1")
      set math.equation(numbering:"(S1)")
      s("supporting-information")
    }
  }
  if part=="title-page"{title();contact();return}
  if part=="cover-letter"{if named{title();contact();s("cover-letter")};return}
  if part=="supporting"{title();contact();supplemental();refs();return}
  if part=="toc-graphic"{
    show figure.where(kind:image):f=>f.body
    s("toc-graphic")
    return
  }
  title()
  contact()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join(", ")])}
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
  let print-narrative(body-content,method-content) = context {
    let art = ("schemes", "charts", "graphs").map(k => groups(s(k), artwork: true).enumerate().map(((i, c)) => (key:k, index:i, body:c))).flatten()
    let body-groups=groups(body-content)
    let method-groups=groups(method-content)
    let intro=body-groups.position(p=>"introduction" in labels(p))
    let rest=if intro!=none{range(intro+1,body-groups.len())}else{range(body-groups.len())}
    let end=rest.find(i=>labels(body-groups.at(i)).any(x=>x in ("results","results and discussion","results & discussion","discussion","conclusion","conclusions")))
    let known-method=body-groups.any(p=>labels(p).any(x=>x in ("methods","method","experimental","experimental section","materials and methods","methodology")))
    let insert-at=if not letter and end!=none{end}else{body-groups.len()}
    let method-heading=not known-method and not method-groups.any(p=>labels(p).any(x=>x in ("methods","method","experimental","experimental section","materials and methods","methodology")))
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
            if i==insert-at and method-groups.len()>0 and not letter and method-heading {
        heading(numbering:none,outlined:false)[Experimental Section]
      }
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
  let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","experimental","experimental section","methodology"))
  let body-with-safety=if has(s("safety-statement")) and not has(s("experimental-methods")){
    if method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      block(width:100%,[*Safety statement:* #s("safety-statement")])
      nodes.slice(stop).join()
    }else{
      body
      block(width:100%,[*Safety statement:* #s("safety-statement")])
    }
  }else{body}
  let method-content=if has(s("experimental-methods")){
    s("experimental-methods")
    if has(s("safety-statement")){parbreak();block(width:100%,[*Safety statement:* #s("safety-statement")])}
  }
  print-narrative(body-with-safety,method-content)
  s("tables")
  s("figures")
  if part=="main" and has(s("appendix")){block(width:100%,[Appendices are supplied in the separate Supporting Information file.])}
  sec("supporting-note",[Supporting Information])
  if named{
    sec("acknowledgements",[Acknowledgment])
    sec("funding",[Funding])
    sec("author-contributions",[Author Contributions])
  }
  sec("competing-interests",[Competing Interests])
  sec("data-availability",[Data Availability Statement])
  sec("ai-declaration",[AI declaration])
  refs()
  if has(s("toc-graphic")){heading(numbering:none,outlined:false)[TOC Graphic];s("toc-graphic")}
  if part=="complete"{
    if has(s("appendix")) or has(s("supporting-information")){pagebreak(weak:true);supplemental()}
    if named{sec("cover-letter",[Cover letter])}
  }else if has(s("supporting-information")){block(width:100%,[Supporting information is supplied separately.])}
}
