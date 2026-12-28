#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let au=if blind{()}else{meta.authors}
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let present(x)=x not in (none,"",[],[ ])
  let face=zh-serif
  let headingface=zh-sans
  let row(c,fs:12pt,pitch:18pt,where:left,font:face,weight:"regular",above:0pt,below:0pt)=block(width:100%,above:above,below:below,{
    set text(font:font,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:where==left)
    align(where,c)
  })
  let raw=au.map(a=>a.affiliation_list).flatten()
  let units=raw.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:25.4mm,y:25.4mm),numbering:"1",number-align:center+bottom)
  set text(font:face,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  row(meta.title,fs:16pt,pitch:24pt,where:center,weight:"bold",below:12pt)
  if au.len()>0{
    row(au.map(a=>{
      let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
      [#a.name#if units.len()>1 and ids.len()>0{super(ids.join(","))}]
    }).join("　"),where:center,below:6pt)
    if units.len()>0{row(units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；"),where:center,below:8pt)}
  }
  if present(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")])}
  v(12pt)
  set heading(numbering:(..nums)=>{
    let ns=nums.pos()
    if ns.len()==1{numbering("一、",ns.first())}
    else if ns.len()==2{numbering("（一）",ns.last())}
    else if ns.len()==3{numbering("1.",ns.last())}
    else{numbering("（1）",ns.last())}
  })
  show heading:set text(font:headingface,size:12pt,weight:"bold")
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show quote.where(block:true):q=>block(width:100%,above:6pt,below:6pt,{
    set text(font:zh-fangsong,size:12pt)
    set par(first-line-indent:2em,leading:6pt,spacing:6pt)
    q.body
  })
  let circle(n)=[#text("["+str(n)+"]")]
  let flatten-note(c)={
    if c.func()==footnote{flatten-note(c.body)}
    else if c.func()==[].func(){c.children.map(flatten-note).join()}
    else if c.func()==strong{strong(flatten-note(c.body))}
    else if c.func()==emph{emph(flatten-note(c.body))}
    else if c.func()==link{link(c.dest,flatten-note(c.body))}
    else{c}
  }
  let mark(f)={
    counter("oni-endnote").step()
    context{
      let n=counter("oni-endnote").get().first()
      super(link(label("oni-endnote-"+str(n)),circle(n)))
      [#metadata((n:n,body:flatten-note(f.body))) <oni-endnote>]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (quote,strong,emph,link,list.item,enum.item){has-note(c.body)}
    else{false}
  }
  let render-endnotes(c)={
    if c.func()==footnote{mark(c)}
    else if c.func()==[].func(){c.children.map(render-endnotes).join()}
    else if not has-note(c){c}
    else if c.func()==quote{quote(block:c.block,render-endnotes(c.body))}
    else if c.func()==strong{strong(render-endnotes(c.body))}
    else if c.func()==emph{emph(render-endnotes(c.body))}
    else if c.func()==link{link(c.dest,render-endnotes(c.body))}
    else if c.func()==list.item{list.item(render-endnotes(c.body))}
    else if c.func()==enum.item{if c.fields().at("number",default:none)==none{enum.item(render-endnotes(c.body))}else{enum.item(c.number,render-endnotes(c.body))}}
    else if c.func()==list{list(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(it=>render-endnotes(it)),tight:c.tight)}
    else{c}
  }
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  set table(align:(x,y)=>if x==0{left+top}else{center+top},inset:(x:3pt,y:3pt))
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show figure:set block(above:6pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:end)
  render-endnotes(s("body"))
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
  if present(s("appendix")){
    render-appendix(s("appendix"),flow:render-endnotes)
  }
  if not blind and present(s("acknowledgements")){row([#strong[致谢：]#s("acknowledgements")])}
  context{
    let all=query(<oni-endnote>)
    for e in slots.bib_entries{if e.target!=none{[#metadata(none)#label(e.target)]}}
    let hand=slots.at("bib_manual", default: none)
    if all.len()>0 or present(hand){
      row([注释],where:left,weight:"bold",above:12pt,below:6pt)
      let edits=m("note_text").split("\n").map(x=>x.split("=")).filter(x=>x.len()>1 and x.first()!="")
      for e in all{
        let actual=edits.find(x=>x.first()==str(e.value.n))
        let entry=if actual==none{{show regex("\\[(J|M|C|D|N|S|R|P|EB|DB|CP)(/OL)?\\]"):_=>[];e.value.body}}else{actual.slice(1).join("=")}
        [#grid(columns:(2em,1fr),align:left+top,column-gutter:4pt,circle(e.value.n),entry)#label("oni-endnote-"+str(e.value.n))]
      }
      if present(hand){render-bib(hand,size:12pt,leading:6pt,entry-spacing:6pt)}
    }
  }
  if not blind {
    if present(m("funding")){row([#strong[基金项目：]#m("funding")],above:12pt)}
    if present(m("author_bios")){row([#strong[作者简介：]#m("author_bios")],above:12pt)}
    if present(m("contact_address")){row([#strong[通信地址：]#m("contact_address")])}
    if present(m("contact_phone")){row([#strong[联系电话：]#m("contact_phone")])}
    if present(m("email")){row([#strong[电子邮箱：]#m("email")])}
    if present(m("wechat")){row([#strong[微信：]#m("wechat")])}
    if present(m("postcode")){row([#strong[邮编：]#m("postcode")])}
  }
}
