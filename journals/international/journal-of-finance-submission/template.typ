#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let preserve-heading(old, new) = {
    let tag = if old == none { none } else { old.at("label", default: none) }
    if tag == none { new } else { [#new#tag] }
  }

  show:oni-academic-defaults
  let people=if meta.is_blind{()}else{meta.authors}
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1in,y:1.5in),header:none,footer:none,numbering:none)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:12pt,spacing:12pt,first-line-indent:(amount:12pt,all:true),justify:true)
  let sn(..n)={
    let x=n.pos()
    if x.len()==1{numbering("I.",x.first())}
    else if x.len()==2{numbering("A.",x.last())}
    else{numbering("A.1.",..x.slice(1))}
  }
  set heading(numbering:sn)
  show heading:h=>context {
    let n=counter(heading).at(h.location())
    let label=if h.numbering!=none{[#numbering(h.numbering,..n) #h.body]}else{h.body}
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,above:12pt,below:6pt,sticky:true,align(
      if h.depth==2{left}else{center},
      if h.depth==2{text(style:"italic",label)}else{strong(label)}
    ))
  }
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:10pt)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>context{
    set par(first-line-indent:0pt,justify:false,leading:6pt)
    let lab=if c.numbering==none{[]}else{strong([#c.supplement #c.counter.display(c.numbering)])}
    if c.kind==table{block(width:100%,sticky:true,{align(center,lab);align(center,strong(c.body))})}
    else{block(width:100%,[#lab#if lab!=[]{[. ]}#c.body])}
  }
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:(x:3pt,y:3pt))
  show table:set text(size:12pt)
  show table:t=>block(breakable:true,stroke:(bottom:.5pt),t)
  show raw.where(block:true):oni-raw-block
  show link:l=>{show regex("\\S{32,}"):p=>p.text.clusters().chunks(8).map(c=>c.join()).join(sym.zws);l}
  {
    set par(first-line-indent:0pt,leading:12pt)
    align(center,text(meta.title,size:16pt,weight:"bold"))
    if people.len()>0{
      let units=people.map(a=>a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.name}}).filter(u=>u!="").dedup()).flatten().dedup()
      let note=(units.join("; "),slots.at("author-note",default:none),slots.at("acknowledgements",default:none),slots.at("funding",default:none)).filter(x=>x!=none and x!="" and x!=[]).join(parbreak())
      align(center,[#people.map(a=>a.name).join(", ",last:if people.len()==2{" and "}else{", and "})#if note not in (none,[],[ ]){footnote(note,numbering:"*");counter(footnote).update(0)}])
    }
    if "abstract" in slots{
      block(width:100%,above:12pt,below:9pt,sticky:true,align(center,strong[ABSTRACT]))
      block(inset:(x:12pt),{set par(justify:true,leading:12pt);slots.abstract})
    }
  }
  if not meta.is_blind and slots.at("conflicts",default:none) not in (none,[],[ ]) {
    pagebreak(weak:true)
    block(width:100%,below:12pt,sticky:true,align(center,strong[Conflict-of-Interest Disclosure Statement]))
    slots.conflicts
  }
  pagebreak(weak:true)
  let nodes(x)=if x.has("children"){x.children}else{(x,)}
  let h1(x)=x.func()==heading and x.depth==1
  let body=nodes(slots.body)
  let start=body.position(x=>h1(x))
  if start!=none and lower(body.at(start).body.at("text",default:""))=="introduction"{
    let tag=body.at(start).at("label",default:none)
    body.slice(0,start).join()
    // Keep the semantic heading target for the manuscript line anchor; the journal omits its printed label.
    {show heading: _=>box(width:0pt,height:0pt);preserve-heading(body.at(start),heading(level:1,numbering:none,outlined:false,bookmarked:false,[Introduction]))}
    counter(heading).update(0)
    let rest=body.slice(start+1)
    let boundary=rest.enumerate().find(((i,x))=>x.func()==parbreak and rest.slice(0,i).any(y=>y.has("text") and y.text.match(regex("\\S"))!=none))
    let first=if boundary==none{none}else{boundary.first()}
    if first!=none {
      {set par(first-line-indent:0pt);rest.slice(0,first).join()}
      rest.slice(first).join()
    }else{set par(first-line-indent:0pt);rest.join()}
  }else{slots.body}
  if "appendix" in slots{
    let groups=()
    let g=(title:[],tag:none,body:())
    let started=false
    for x in nodes(slots.appendix){
      if h1(x){
        if started{groups.push(g)}
        g=(title:x.body,tag:x.at("label",default:none),body:if started{()}else{g.body})
        started=true
      }else{g.body=g.body+(x,)}
    }
    if started or g.body.len()>0{groups.push(g)}
    for (i,g) in groups.enumerate(){
      let s=numbering("A",i+1)
      {
        show heading:h=>block(width:100%,sticky:true,above:12pt,align(center,strong([Appendix#if groups.len()>1{[ #s]}#if h.body!=[] and h.body!=[Appendix]{[. #h.body]}])))
        let title=heading(numbering:(..ns)=>s,supplement:[Appendix],g.title)
        if g.tag==none{title}else{[#title#g.tag]}
      }
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>s+str(n))
        show figure.where(kind:table):set figure(numbering:n=>s+numbering("I",n))
        set math.equation(numbering:n=>"("+s+str(n)+")")
        g.body.join()
      }
    }
  }
  if slots.at("bibliography",default:none) not in (none,[]){
    pagebreak(weak:true)
    heading(numbering:none)[REFERENCES]
    render-bib(slots.bibliography,size:12pt,leading:12pt,entry-spacing:12pt)
  }
  if "internet-appendix" in slots{
    pagebreak(weak:true)
    align(center,text(size:16pt,weight:"bold",[Internet Appendix]))
    slots.at("internet-appendix")
  }
}
