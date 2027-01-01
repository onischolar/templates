#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:))={
  let named=not meta.is_blind
  let aa=if named {meta.authors} else {()}
  let serif=latin-serif.slice(4)
  let sans=latin-sans
  let rule(w:100%,s:.5pt)=line(length:w,stroke:s+rgb("#808080"))
  let safe(k)=slots.at(if named{k}else{k+"-blind"},default:none)
  let has(v)=v not in (none,[],[ ],"")
  let sec(title,b,masked:false)=if not masked or named {
    heading(numbering:none,title)
    b
  }
  let emit-references(size,lead,space)=if slots.at("bibliography",default:none)!=none or slots.at("bib_manual",default:none)!=none {
    let bib=if slots.at("bibliography",default:none)!=none{render-bib(slots.bibliography,size:size,leading:lead,entry-spacing:space)}else{slots.at("bib_manual")}
    sec([References],bib)
  }
  let aff(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(t=>t!="").dedup()
  let places=aa.map(aff).flatten().dedup()
  let corr(a)=a.at("corresponding",default:false)
  let mails=aa.filter(a=>a.at("email",default:"")!="")
  let jbr=meta.at("journal_profile",default:"standard")=="jbr"
  let journal=if jbr and meta.at("journal",default:"")==""{"Journal of Breath Research"}else{meta.at("journal",default:"")}
  let erc=lower(journal) in ("environmental research: climate","environmental research climate")
  let type-name=meta.at("article_type",default:"")
  let vol=meta.at("volume_label",default:"")
  let year=meta.at("volume_year",default:"")
  let article=meta.at("article_number",default:"")
  let cross=meta.at("crossmark_url",default:"")
  let received=meta.at("received_date",default:"")
  let revised=meta.at("revised_date",default:"")
  set document(title:meta.title,author:aa.map(a=>a.name))
  let mode=meta.at("document_mode",default:"main")
  let cover=slots.at("cover-letter",default:none)
  let justification=slots.at("justification-statement",default:none)
  if mode in ("cover-letter","justification") {
    set page(paper:"a4",margin:25mm)
    set text(font:serif,size:12pt,lang:meta.lang_code)
    set par(first-line-indent:0pt,leading:4pt,spacing:8pt)
    heading(numbering:none,if mode=="justification"{[Justification statement]}else{[Cover letter]})
    if journal!="" {block(journal)}
    if meta.title!="" {block(text(weight:"bold",meta.title))}
    if named and aa.len()>0 {block(aa.map(a=>a.name).join(", ",last:" and "))}
    if mode=="justification" {
      if has(justification){justification}
      return
    }
    if has(cover){cover}
    if jbr and named and has(safe("competing-interests")){heading(numbering:none)[Conflict of interest];safe("competing-interests")}
    if not erc and has(justification){sec([Justification statement],justification)}
    return
  }
  let main-size=if mode=="main"{12pt}else{10pt}
  let front-size=if mode=="main"{12pt}else{8pt}
  let supplementary=slots.at("supplementary-data",default:none)
  let has-supplement=supplementary not in (none,[],[ ],"")
  if mode=="supplement" {
    set page(paper:"a4",margin:25mm,numbering:"1")
    set text(font:serif,size:11pt,lang:meta.lang_code)
    set par(leading:4pt,spacing:5pt,first-line-indent:0pt)
    if has-supplement {
      heading(numbering:none)[#if meta.at("supplement_title",default:"")!=""{meta.supplement_title}else{[Supplementary material]}]
      if meta.at("supplement_description",default:"")!="" {block(below:8pt,meta.supplement_description)}
      supplementary
      emit-references(9pt,3.6pt,3pt)
    }
    return
  }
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
        align(right,if named{meta.at("running_head",default:"")}else{""}))
      v(2pt); rule()
    })),
    footer:context move(dx:-27mm,block(width:180mm,{
      set par(first-line-indent:0pt)
      rule(); v(3pt); align(center,text(font:serif,size:10pt,counter(page).display("1")))
    })))
  set text(font:serif,size:main-size,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:15pt,all:false),leading:4pt,spacing:4pt,justify:false)
  show regex("\\S{39,}"): t=>t.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  show link: set text(fill:rgb("#0000c0"))
  set heading(numbering:"1.1")
  show heading: set text(size:main-size,weight:"bold")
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
    [#a.name#if ids!="" or corr(a) {super(ids+if corr(a) {(if ids!="" {","} else {""})+"*"}else{""})}#if o!="" {h(.2em);super(link("https://orcid.org/"+o,[iD]))}#if a.at("note",default:"")!=""{h(.12em);footnote(numbering:"a",a.note)}#if a.at("present_address",default:"")!=""{h(.12em);footnote(numbering:"a",[Present address: #a.present_address])}]
  }
  block({
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    if journal!="" {block(sticky:true,text(font:sans,size:14.4pt,journal)); v(17pt)}
    if type-name!="" {block(sticky:true,text(font:sans,size:7pt,weight:"bold",upper(type-name))); v(7pt)}
    if cross!="" or received!="" or revised!="" {
      place(top+left,dx:-27mm,dy:37pt,block(width:24mm,{
        set par(first-line-indent:0pt,leading:2.4pt,spacing:2pt)
        if cross!="" {rule(s:.4pt);block(link(cross,[Crossmark]));rule(s:.4pt);v(10pt)}
        for (k,value) in (([RECEIVED],received),([REVISED],revised)) {
          if value!="" {block(text(font:sans,size:5pt,k));block(text(size:9pt,value))}
        }
      }))
    }
    block(sticky:named and aa.len()>0,text(font:sans,size:18pt,hyphenate:false,meta.title))
    if named and aa.len()>0 {
      v(13pt)
      block(sticky:places.len()>0,aa.map(author).join([, ],last:[ and ]))
      for (i,p) in places.enumerate() {block(text(size:front-size)[#super(str(i+1)) #p])}
      for a in aa {
        let address=a.at("address",default:"")
        if address!="" and address not in aff(a){block(text(size:front-size)[#a.name: #address])}
      }
      if aa.any(corr) {block(text(size:front-size)[#super("*") Author to whom any correspondence should be addressed.])}
      if mails.len()>0 {
        v(9pt)
        block(text(size:front-size)[#strong[E-mail:] #mails.map(a=>link("mailto:"+a.email,a.email)).join([; ])])
      }
    }
    if meta.keywords_list.len()>0 {v(9pt);block(text(size:front-size)[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  })
  if "abstract" in slots or has(safe("trial-registration")) {
    v(15pt)
    rule(s:.4pt); v(4pt)
    block(sticky:true,text(size:calc.max(11pt,main-size),weight:"bold")[Abstract])
    block({
      set text(size:calc.max(11pt,main-size))
      set par(first-line-indent:0pt,leading:3.25pt,justify:false)
      slots.at("abstract",default:[])
      if has(safe("trial-registration")){parbreak();[Trial registration: #safe("trial-registration")]}
    })
    v(8pt); rule(s:.4pt)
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
  let research()={
    if jbr and has(safe("safety-procedures")){heading(level:2,numbering:none)[Safety procedures];safe("safety-procedures")}
    if has(safe("ethics")){heading(level:2,numbering:none,[Ethical statement]);safe("ethics")}
    if has(safe("ai-research")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-research")}
  }
  if has(safe("ethics")) or has(safe("ai-research")) or (jbr and has(safe("safety-procedures"))){
    let doc=slots.at("body",default:[])
    let nodes=doc.at("children",default:(doc,))
    let start=nodes.position(x=>x.func()==heading and x.depth==1 and lower(number-text(x.body)).contains("method"))
    let next=if start!=none{nodes.slice(start+1).position(x=>x.func()==heading and x.depth==1)}
    let end=if start==none or next==none{nodes.len()}else{start+1+next}
    flow(nodes.slice(0,end).join());research();flow(nodes.slice(end).join())
  }else if "body" in slots {flow(slots.body)}
  for (k,t) in (("acknowledgements",[Acknowledgments]),("funding",[Funding])) {
    if k in slots {sec(t,slots.at(k),masked:true)}
  }
  let contributions=("author-contributions","author-contribution").filter(k=>k in slots).map(k=>slots.at(k)).dedup()
  if contributions.len()>0 {sec([Author contributions],contributions.join(parbreak()),masked:true)}
  sec([Data availability],safe("data-availability"))
  for (k,t) in (("code-availability",[Code availability]),("competing-interests",[Conflict of interest]),("ai-declaration",[AI use disclosure])){
    if (if named{k}else{k+"-blind"}) in slots {sec(t,safe(k))}
  }
  if has(cover) or (not erc and has(justification)){block(width:100%,above:6pt,below:6pt,text(style:"italic",[Cover letter supplied separately.]))}
  if erc and has(justification){block(width:100%,above:6pt,below:6pt,text(style:"italic",[Justification statement supplied separately.]))}
  if has-supplement and mode=="main" {
    block(width:100%,above:6pt,below:6pt,text(style:"italic",[Supplementary material is supplied separately.]))
  }else if has-supplement {sec([Supplementary data],supplementary)}
  if "appendix" in slots {
    let a=slots.appendix
    let pieces=if a.has("children"){a.children}else{(a,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())) {
      let letter=numbering("A",i+1)
      let start=if i==0 {0} else {starts.at(i)}
      let stop=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:14pt,below:3pt,sticky:true,strong([Appendix #letter.#if h.body!=[Appendix] and h.body!=[]{[ #h.body]}]))
        show figure.where(kind:table): set figure(supplement:[Table],numbering:n=>letter+str(n))
        show figure.where(kind:image): set figure(supplement:[Figure],numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#letter.#n)])
        if starts.len()==0 {heading(level:1,[Appendix])}
        flow(pieces.slice(start,stop).join())
      }
    }
  }
  emit-references(if mode=="main"{12pt}else{9pt},if mode=="main"{4pt}else{3.6pt},if mode=="main"{4pt}else{3pt})
}