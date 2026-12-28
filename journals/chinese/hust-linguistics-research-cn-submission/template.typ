#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show figure.where(kind: image): it => context {
    let step = 4.5pt
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let value(k)=meta.at(k,default:none)
  let present(v)=v!=none and v!=""
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let institutions=affiliations.map(u=>u.name).filter(present).dedup()
  let translation(unit)={
    let r=affiliations.find(u=>u.name==unit and present(u.at("name_en",default:none)))
    if r!=none {r.name_en}
  }
  let contributors(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>present(a.at(k,default:none)))
    if aa.len()>0 {
      let body=aa.map(a=>{
        let nn=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in institutions and (not en or translation(u)!=none))
          .map(u=>str(institutions.position(x=>x==u)+1))
        [#a.at(k)#if institutions.len()>1 and nn.len()>0 {super(nn.join(","))}]
      }).join(if en {", "}else{"，"})
      align(center,block(sticky:true,above:if en {0pt}else{26.3pt},below:if en {6pt}else{33.05pt},
        if en {body}else{text(font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt,body)}))
      let lines=institutions.enumerate().map(((i,u))=>{
        let name=if en {translation(u)}else{u}
        if name!=none {[#if institutions.len()>1 {[#(i+1). ]}#name]}
      }).filter(x=>x!=none)
      if lines.len()>0 {
        align(center,block(below:if en {7pt}else{9.3pt},if en {[(#lines.join("; "))]}
          else{text(font:zh-fangsong,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,[（#lines.join("；")）])}))
      }
    }
  }
  let flow(sz:10.5pt,pitch:15pt,face:zh-serif,locale:"zh",indent:21pt,just:true)=it=>{
    set text(font:face,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:indent,all:true),justify:just)
    it
  }
  let fields=(("基金项目：","funding"),("作者简介：","first_author_bio"),
    ("通信作者：","corresponding_bio"))
  let first-page=fields.filter(((_,k))=>present(value(k))).map(((s,k))=>[#strong(s)#value(k)])
  let label-field(k,v,follow:false)=if present(v) {block(sticky:follow,above:5pt,[#strong(k)#v])}
  let section(it)=block(sticky:true,above:10pt,below:7pt,text(font:zh-sans,size:12pt,weight:"bold",it))
  set page(paper:"a4",margin:(left:57.25pt,right:64.9pt,top:72pt,bottom:72pt),header:none,footer:context {
    align(if calc.odd(here().page()) {right}else{left},text(font:latin-serif,size:9pt,[·#counter(page).display("1")·]))
  })
  set document(title:meta.title,author:authors.map(x=>x.name))
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set heading(numbering:(..x)=>{
    let n=x.pos()
    if n.len()==1 {numbering("一",n.last())}
    else if n.len()==2 {numbering("（一）",n.last())}
    else if n.len()==3 {numbering("1.",n.last())}
    else if n.len()==4 {numbering("（1）",n.last())}
    else {numbering("1)",n.last())}
  })
  show heading: it=>context {
    let top=it.level==1
    let emph=it.level==3
    let tag=if it.numbering!=none {counter(heading).display(it.numbering)}
    let rendered=[#if emph {strong(tag)}else{tag}#h(if top {1em}else{.33em})#it.body]
    let title=text(font:zh-serif,size:if top {14pt}else{10.5pt},rendered)
    if top {align(center,block(above:15.15pt,below:4.55pt,sticky:true,title))}
    else if emph {[#title#h(.5em)]}
    else {block(inset:(left:21pt),above:4.55pt,below:4.55pt,sticky:true,title)}
  }
  show quote.where(block:true):q=>block(inset:(left:21pt),above:4.55pt,below:4.55pt,{
    show:flow(sz:10.5pt,pitch:15.15pt,face:zh-kai,indent:21pt)
    q.body
    if q.attribution!=none {align(right,q.attribution)}
  })

  set table(stroke:(x,y)=>(top:.5pt,bottom:.5pt,left:if x>0 {.5pt}else{none}),inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[#h(.5em)])
  show figure.caption:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show figure.caption.where(kind:table):cap=>context{
    block(sticky:true,width:100%,grid(columns:(1fr,2fr,1fr),align:(center,center,right),
      [],cap.body,[表#numbering(cap.numbering, ..counter(figure.where(kind:table)).at(cap.location()))]))
  }
  show:flow()
  {
    show:flow(sz:10.5pt,pitch:19.3pt,indent:0pt)
    v(72.4pt)
    align(center,block(sticky:true,below:25.3pt,[
      #text(font:zh-serif,size:22pt,top-edge:22pt,bottom-edge:0pt,meta.title)
      #if named and first-page.len()>0 {set footnote(numbering:_=>[]);footnote(first-page.join(linebreak()))}
    ]))
    if present(value("subtitle")) {align(center,block(sticky:true,below:26.3pt,text(font:zh-serif,size:18pt,top-edge:18pt,bottom-edge:0pt,[——#value("subtitle")])))}
    if named {contributors()}
    pad(x:21pt,{
      show:flow(sz:10.5pt,pitch:19.3pt,face:zh-kai,indent:0pt)
      let front(k,v,sticky:false)=if present(v) {block(sticky:sticky,above:8.8pt,below:0pt,[#text(font:zh-sans,k)#v])}
      front("摘要：",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
      if meta.keywords_list.len()>0 {front("关键词：",meta.keywords_list.join("；"))}
    })
    let codes=(("中图分类号：","class_code"),("文献标识码：","doc_code"),("文章编号：","article_number"))
      .filter(((_,k))=>present(value(k))).map(((s,k))=>[#s#value(k)])
    if codes.len()>0 {pad(x:21pt,block(above:8.8pt,codes.join(h(1em))))}
  }
  v(15.15pt)
  oni-run-in-headings(slots.body,levels:(3,))
  if named and "acknowledgements" in slots {section([【附记】]);slots.acknowledgements}
  if "appendix" in slots {render-appendix(slots.appendix)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    section([参考文献：])
    show:flow(sz:10.5pt,pitch:16pt,indent:0pt,just:false)
    set par(hanging-indent:20pt)
    render-bib(slots.at("bib_manual", default: none))
    for e in slots.bib_entries {
      block(width:100%,breakable:true,below:5.5pt,{
        if e.target!=none {[#metadata(none)#label(e.target)]}
        if e.label!=none {[#e.label#h(.4em)]}
        e.body
      })
    }
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow(sz:10.5pt,pitch:16pt,face:latin-serif,locale:"en",indent:0pt,just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:8pt,below:7pt,
      text(size:13pt,weight:"bold",top-edge:13pt,bottom-edge:0pt,value("title_en"))))}
    if present(value("subtitle_en")) {align(center,block(sticky:true,below:6pt,[──#value("subtitle_en")]))}
    if named {contributors(en:true)}
    label-field("Abstract: ",slots.at("abstract-en",default:none),follow:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {label-field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
}
