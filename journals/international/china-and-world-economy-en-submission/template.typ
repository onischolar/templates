
#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let part=get("document_part",d:"preview")
  let blind=meta.is_blind
  let au=if blind{()}else{get("authors",d:())}
  let names=au.map(a=>if has(a.at("name_en",default:"")){a.name_en}else{a.name})
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let has-cover=not blind and (au.len()>0 or part=="title-page" or has(slots.at("acknowledgements",default:none)) or has(get("funding_statement")))
  let abs=slots.at("abstract",default:none)
  let keys=get("keywords_list",d:()).sorted()
  let jel=get("jel_classification")
  let note=get("funding_statement")
  let pos=get("author_positions").split("\n")
  let lead=15.6pt
  let band(s)=block(width:100%,above:9pt,below:lead,sticky:true,strong(s))
  let href(u,s)=link(u,s.replace(regex("[@._/+:-]"),m=>m.text+str(sym.zws)))
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:30mm,header:none,footer:none)
  set text(font:latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let abstract-data()={
    if has(abs){band("Abstract");abs;parbreak()}
    if keys.len()>0{[#strong[Keywords:] #keys.join("; ")];parbreak()}
    if has(jel){[#strong[JEL codes:] #jel];parbreak()}
  }
  if has-cover{
    title()
    let da=get("correspondence_postal_address")
    let ph=get("correspondence_phone")
    let selected=au.position(a=>a.at("corresponding",default:false))
    for (i,a) in au.enumerate(){
      block(width:100%,below:lead,breakable:true,{
        strong(names.at(i))
        if i==selected{[ (corresponding author)]}
        let r=a.at("academic_title",default:pos.at(i,default:""))
        if has(r){[, #r]}
        for u in own(a){
          parbreak();if has(u.at("name_en",default:"")){u.name_en}else{u.name}
        }
        if i==selected{
          let em=a.at("email",default:"")
          if has(da){parbreak();[Postal address: #da]}
          if has(em){parbreak();[Email: #href("mailto:"+em,em)]}
          if has(ph){parbreak();[Telephone: #ph]}
        }
      })
    }
    abstract-data()
    let ack=slots.at("acknowledgements",default:none)
    if has(ack) or has(note){
      band("Acknowledgements")
      if has(ack){ack;parbreak()}
      if has(note){note;parbreak()}
    }
    if has(get("conflict_statement")){band("Disclosure Statement");get("conflict_statement");parbreak()}
    if part in ("preview","main"){pagebreak(weak:true)}
  }
  if part=="title-page" and not has-cover{title();abstract-data()}
  if part!="title-page"{
    let comments=counter("author-comments")
    set footnote(numbering:"1")
    set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
    show footnote.entry: e=>{}
    show footnote:n=>context{
      comments.step()
      context{
        let i=comments.get().first()
        [#metadata((index:i, body:n.body)) <cwe-comment>#link(label("cwe-note-"+str(i)),super(str(i)))]
      }
    }
    title()
    abstract-data()
    set heading(numbering:none)
    show heading:k=>block(width:100%,above:lead + 9pt,below:lead,sticky:true,strong([#if k.numbering!=none{counter(heading).display(k.numbering);h(.5em)}#k.body]))
    show ref:r=>context {let e=r.element;if e!=none and e.func()==heading and e.numbering==none{link(e.location(),e.body)}else{r}}
    set figure(placement:none,gap:6pt)
    show figure.where(kind:table):set figure.caption(position:top)
    show figure.where(kind:table): f=>{pagebreak(weak:true);f;pagebreak(weak:true)}
    show figure.where(kind:table):set block(breakable:true)
    show figure.caption:c=>block(sticky:c.kind == table,width:100%,strong([#if c.numbering!=none{[#c.supplement #c.counter.display(c.numbering). ]}#c.body]))
    set table(stroke:(x:none,y:.45pt),inset:(x:5pt,y:3pt))
    set math.equation(numbering:"(1)",number-align:right)
    {
    set par(first-line-indent:(amount:18pt,all:true))
    show heading:set par(first-line-indent:0pt)
    show figure.caption:set par(first-line-indent:0pt)
    show table:set par(first-line-indent:0pt)
    slots.body
    }
    if has(get("data_availability")){band("Data Availability Statement");get("data_availability");parbreak()}
    let rr=slots.at("bib_entries",default:())
    if slots.at("bibliography",default:none) not in (none,[]){
      band("References")
      slots.at("bib_manual", default: none)
      if rr.len()>0{oni-bib-default(mode:"hanging",entries:rr,hanging-indent:28pt,leading:lead,entry-spacing:lead)}
    }
    context{
      let nn=query(<cwe-comment>)
      if nn.len()>0{
        band("Footnotes")
        for n in nn{
          let i=n.value.index
          [#block(width:100%,above:lead,below:lead,breakable:true,[#link(n.location(),super(str(i))) #n.value.body])#label("cwe-note-"+str(i))]
        }
      }
    }
    if has(slots.at("appendix",default:none)){
      set heading(numbering:none)
      let ac=counter("appendix")
      let app=slots.appendix
      let kids=if app.has("children"){app.children}else{(app,)}
      if not kids.any(x=>x.func()==heading and x.depth==1){ac.step();context band("Appendix "+numbering("I",ac.get().first()))}
      show heading.where(depth:1):k=>{ac.step();context band([Appendix #numbering("I",ac.get().first()). #k.body])}
      app
    }
    let cn=get("chinese_reference_list")
    if has(cn){
      pagebreak(weak:true)
      band("References in Chinese")
      for item in cn.split("\n"){if has(item){item;parbreak()}}
    }
  }
}
