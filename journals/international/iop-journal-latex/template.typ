#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let named=not meta.is_blind
  let aa=if named {meta.authors} else {()}
  let serif=latin-serif.slice(4)
  let sans=latin-sans
  let gray=rgb("#808080")
  let rule(w:100%,s:.5pt)=line(length:w,stroke:s+gray)
  let divider()=rule(s:.4pt)
  let aff(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=aa.map(aff).flatten().dedup()
  let corr(a)=a.at("corresponding",default:false)
  let mails=aa.filter(a=>a.at("email",default:"")!="")
  let journal=meta.at("journal",default:"")
  let type-name=meta.at("article_type",default:"")
  let running=if named {meta.at("running_head",default:"")} else {""}
  let vol=meta.at("volume_label",default:"")
  let year=meta.at("volume_year",default:"")
  let article=meta.at("article_number",default:"")
  let cross=meta.at("crossmark_url",default:"")
  let received=meta.at("received_date",default:"")
  let revised=meta.at("revised_date",default:"")
  let highlight=rgb("#0000c0")
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"a4",margin:(left:44mm,right:13mm,top:17mm,bottom:25mm),
    header-ascent:18pt,footer-descent:28pt,
    header: move(dx:-27mm,block(width:180mm,{
      set text(font:serif,size:10pt)
      set par(leading:2pt,spacing:0pt,first-line-indent:0pt)
      grid(columns:(1fr,135pt),gutter:8pt,
        [#text(font:sans,size:9pt)[IOP Publishing]
        #if journal!="" {h(5mm);emph(journal)}
        #if vol!="" {[ #strong(vol)]}
        #if year!="" {[ (#year)]}
        #if article!="" {[ #article]}],
        align(right,running))
      v(2pt); rule()
    })),
    footer:context move(dx:-27mm,block(width:180mm,{
      set par(first-line-indent:0pt)
      rule(); v(3pt); align(center,text(font:serif,size:10pt,counter(page).display("1")))
    })))
  set text(font:serif,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:15pt,all:false),leading:4pt,spacing:4pt,justify:false)
  show regex("\\S{39,}"): t=>t.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  show link: set text(fill:highlight)
  set heading(numbering:"1.1")
  show heading: set text(size:10pt,weight:"bold")
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:14pt,below:3pt,sticky:true)
  show heading.where(level:2): set text(weight:"regular",style:"italic")
  show heading.where(level:3): it=>context {
    let tag=if it.numbering!=none {numbering(it.numbering,..counter(heading).at(it.location()))} else {[]}
    text(weight:"regular",style:"italic")[#tag#h(.8em)#it.body]
  }
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else {it}
  }
  set table(stroke:(_,y)=>(top:if y==0 {.45pt}else{none},bottom:if y==0 {.45pt}else{none}),inset:(x:4.5pt,y:2.6pt))
  show table: it=>align(center,block(breakable:true,stroke:(bottom:.45pt),it))
  show table: set text(size:8pt)
  show table: set par(first-line-indent:0pt,leading:3.6pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table):f=>{
   let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
   if f.placement!=none or (t!=none and t.children.len()<=1+t.columns.len()*3){f}else{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       show block:set block(breakable:true)
       f.body
     })
   }
 }
  show figure.caption: set text(size:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3.6pt,justify:false)
  show figure.caption: it=>context {
    let label=if it.numbering==none {[]} else {strong[#it.supplement #it.counter.display(it.numbering). ]}
    let cap=[#label#it.body]
    layout(sz=>align(if measure(box(cap)).width<=sz.width {center} else {left},cap))
  }
  show footnote.entry: set text(size:8pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:3.3pt)
  set footnote.entry(separator:line(length:1in,stroke:.4pt),clearance:9pt,gap:4pt)
  show raw: set text(font:mono-stack,size:8pt)
  show raw.where(block:true): oni-raw-block
  let author(a)={
    let ids=aff(a).map(p=>str(places.position(x=>x==p)+1)).join(",")
    let o=a.at("orcid",default:"")
    [#a.name#if ids!="" or corr(a) {super(ids+if corr(a) {(if ids!="" {","} else {""})+"*"}else{""})}#if o!="" {h(.2em);super(link("https://orcid.org/"+o,[iD]))}]
  }
  block({
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if journal!="" {block(sticky:true,text(font:sans,size:14.4pt,journal)); v(17pt)}
    if type-name!="" {block(sticky:true,text(font:sans,size:7pt,weight:"bold",upper(type-name))); v(7pt)}
    if cross!="" or received!="" or revised!="" {
      place(top+left,dx:-27mm,dy:37pt,block(width:24mm,{
        set par(first-line-indent:0pt,leading:2.4pt,spacing:2pt)
        if cross!="" {divider();block(link(cross,[Crossmark]));divider();v(10pt)}
        for (k,value) in (([RECEIVED],received),([REVISED],revised)) {
          if value!="" {block(text(font:sans,size:5pt,k));block(text(size:9pt,value))}
        }
      }))
    }
    block(sticky:named and aa.len()>0,text(font:sans,size:18pt,hyphenate:false,meta.title))
    if named and aa.len()>0 {
      v(13pt)
      block(sticky:places.len()>0,aa.map(author).join([, ],last:[ and ]))
      for (i,p) in places.enumerate() {block(text(size:8pt)[#super(str(i+1)) #p])}
      if aa.any(corr) {block(text(size:8pt)[#super("*") Author to whom any correspondence should be addressed.])}
      if mails.len()>0 {
        v(9pt)
        block(text(size:8pt)[#strong[E-mail:] #mails.map(a=>link("mailto:"+a.email,a.email)).join([; ])])
      }
    } else if not named {v(13pt);block[Author list removed for anonymity]}
    if meta.keywords_list.len()>0 {v(9pt);block(text(size:8pt)[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  })
  if "abstract" in slots {
    v(15pt)
    divider(); v(4pt)
    block(sticky:true,text(size:11pt,weight:"bold")[Abstract])
    block({
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:3.25pt,justify:false)
      slots.abstract
    })
    v(8pt); divider()
  }
  let flow(doc)={
    let nodes=if doc.func()==[].func() {doc.children} else {(doc,)}
    let h3=none
    let para=[]
    let started=false
    let finish(h3,para)={
      block(above:12pt,below:0pt,height:0pt,sticky:true,{show heading: _=>[]; h3})
      block(above:0pt,{
        set par(first-line-indent:0pt)
        let name=context numbering("1.1",..counter(heading).get())
        [#emph[#name #h3.body]#h(.8em)#para]
      })
    }
    for n in nodes {
      if n.func()==heading and n.depth==3 {
        if h3!=none {finish(h3,para)}
        h3=n; para=[]; started=false
      } else if h3==none {n}
      else if n.func()==heading or (started and n.func()==parbreak) {
        finish(h3,para)
        h3=none; para=[]; started=false
        if n.func()==heading {n}
      } else if n.func()!=parbreak and (started or repr(n.func())!="space") {
        started=true; para+=n
      }
    }
    if h3!=none {finish(h3,para)}
  }
  flow(slots.body)
  let sec(title,b,masked:false)={
    heading(numbering:none,title)
    if masked and not named {[Removed for anonymity]} else {b}
  }
  for (k,t) in (("acknowledgements",[Acknowledgments]),("funding",[Funding]),("author-contribution",[Author contributions]),("data-availability",[Data availability])) {
    if k in slots {sec(t,slots.at(k),masked:true)}
  }
  if "competing-interests" in slots {sec([Conflict of interest],slots.at("competing-interests"),masked:true)}
  if "ai-declaration" in slots {sec([AI use disclosure],slots.at("ai-declaration"),masked:true)}
  if "supplementary-data" in slots {sec([Supplementary data],slots.at("supplementary-data"))}
  if "appendix" in slots {
    oni-chapter-numbering(appendix:true,{
      let a=slots.appendix
      if a.func()!=heading and (a.func()!=[].func() or not a.children.any(n=>n.func()==heading and n.depth==1)) {heading[Appendix]}
      flow(a)
    })
  }
  if slots.bibliography!=none {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:9pt,leading:3.6pt,entry-spacing:3pt)
  }
}
