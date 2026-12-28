#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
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
      align(center,block(sticky:true,above:12pt,below:7pt,text(font:if en {latin-serif}else{zh-fangsong},size:if en {10.5pt}else{14pt},aa.map(a=>{
        let nn=a.affiliation_list.map(u=>u.name).dedup().filter(u=>u in institutions and (not en or translation(u)!=none))
          .map(u=>str(institutions.position(x=>x==u)+1))
        [#a.at(k)#if nn.len()>0 {super(nn.join(","))}]
      }).join(if en {", "}else{"，"}))))
      let lines=institutions.enumerate().map(((i,u))=>{
        let name=if en {translation(u)}else{u}
        if name!=none {[#[#(i+1). ]#name]}
      }).filter(x=>x!=none)
      if lines.len()>0 {
        align(center,block(below:7pt,text(size:if en {8pt}else{7.5pt},style:if en {"italic"}else{"normal"},if en {[(#lines.join("; "))]}else{[（#lines.join("；")）]})))
      }
    }
  }
  let flow(sz:10.5pt,pitch:15.6pt,face:zh-serif,locale:"zh",indent:21pt,just:true)=it=>{
    set text(font:face,size:sz,lang:locale,top-edge:sz,bottom-edge:0pt)
    set par(leading:pitch - sz,spacing:pitch - sz,first-line-indent:(amount:indent,all:true),justify:just)
    it
  }
  let first-notes=(("基金项目：","funding"),("作者简介：","first_author_bio"))
    .filter(((_,k))=>named and present(value(k)))
    .map(((title,k))=>[#title#value(k)])
  set footnote(numbering:n=>numbering("①",calc.max(1,n - if first-notes.len()>0 {1}else{0})))
  show footnote.entry:set text(size:7.5pt,font:zh-serif,top-edge:7.5pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let label-field(k,v,follow:false)=if present(v) {block(sticky:follow,above:5pt,[#strong(k)#v])}
  let section(it)=block(sticky:true,above:10pt,below:7pt,text(font:zh-serif,size:10.5pt,it))
  set page(width:521.65pt,height:736.8pt,margin:(top:56.7pt,bottom:34pt,left:56.7pt,right:56.7pt),header:none,footer:none,numbering:none)
  set document(title:meta.title,author:authors.map(x=>x.name))
  let body-nodes=slots.body.at("children",default:(slots.body,))
  let first-heading=body-nodes.find(x=>x.func()==heading and x.at("depth",default:1)==1)
  let intro=first-heading!=none and first-heading.body==[引言]
  set heading(numbering:(..ns)=>{
    let xs=ns.pos()
    if xs.len()==4 {"("+str(xs.last())+")"}
    else {((xs.first() - if intro {1}else{0},) + xs.slice(1)).map(str).join(".")}
  })
  show heading:it=>block(sticky:true,
    above:if it.level==1 {10pt}else if it.level==2 {6.24pt}else{4.68pt},
    below:if it.level==1 {8pt}else if it.level==2 {6.24pt}else{4.68pt},
    text(font:zh-serif,size:if it.level==1 {14pt}else{10.5pt},weight:"regular",it))
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,
        table.header(table.hline(stroke:.8pt),..h.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[#h(.5em)])
  show figure.caption:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:5pt,spacing:5pt)
  show figure.caption:set align(center)
  show:flow()
  {
    show:flow(sz:9pt,pitch:15.6pt,indent:0pt)
    align(center,block(sticky:true,below:8pt,[
      #text(font:zh-serif,size:18pt,top-edge:18pt,bottom-edge:0pt,meta.title)
      #if first-notes.len()>0 {set footnote(numbering:_=>[]);footnote(first-notes.join(linebreak()))}
    ]))
    if named {contributors()}
    pad(x:31.5pt,[
      #label-field("摘要: ",slots.at("abstract",default:none),follow:meta.keywords_list.len()>0)
      #if meta.keywords_list.len()>0 {label-field("关键词: ",meta.keywords_list.join("；"))}
    ])
  }
  v(10pt)
  slots.body
  if named and "acknowledgements" in slots {section([致谢]);slots.acknowledgements}
  if slots.bibliography not in (none,[]){
    section([参考文献])
    show:flow(sz:7.5pt,pitch:12pt,indent:0pt,just:false)
    set par(hanging-indent:16pt)
    slots.at("bib_manual",default:none)
    for e in slots.bib_entries {
      block(width:100%,breakable:true,below:4.5pt,{
        if e.target!=none {[#metadata(none)#label(e.target)]}
        if e.label!=none {[#e.label#h(.4em)]}
        e.body
      })
    }
  }
  if present(value("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    show:flow(sz:10.5pt,pitch:15.6pt,face:latin-serif,locale:"en",indent:0pt,just:false)
    if present(value("title_en")) {align(center,block(sticky:true,above:13pt,below:7pt,
      text(size:14pt,top-edge:14pt,bottom-edge:0pt,value("title_en"))))}
    if named {contributors(en:true)}
    label-field("Abstract: ",slots.at("abstract-en",default:none),follow:meta.keywords_en_list.len()>0)
    if meta.keywords_en_list.len()>0 {label-field("Key words: ",meta.keywords_en_list.join("; "))}
  }
  let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
    counter(heading).update(0)
    set heading(supplement: lab, numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    show heading.where(level: 1): h => if heading-style == none { h } else { context {
      let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
      heading-style(if n == [] { h.body } else { [#n #h.body] })
    }}
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
      flow(content)
    }
    if cuts.len() == 0 {
      heading(numbering: none)[#lab A]
      counter(heading).update((1,))
      part(doc, "A")
    } else {
      for (i, start) in cuts.enumerate() {
        let stop = cuts.at(i + 1, default: nodes.len())
        nodes.at(start)
        let prefix = if i == 0 { nodes.slice(0, start) } else { () }
        part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
      }
    }
  }
  if "appendix" in slots {
    render-appendix(slots.appendix,heading-style:section)
  }
  if named and present(value("contact")) {label-field("通信地址：",value("contact"))}
}
