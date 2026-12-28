
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let some(v)=v!=none and v!=""
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(r=>r.name).filter(some).dedup()
  let tr(u)=records.find(r=>r.name==u and some(r.at("name_en",default:none)))
  let flow(body,sz:9.7pt,advance:15.75pt,font:zh-serif,indent:0pt,locale:"zh",just:false)={
    set text(font:font,size:sz,top-edge:sz,bottom-edge:0pt,lang:locale)
    set par(leading:advance - sz,spacing:advance - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let credits(en:false)={
    let k=if en {"name_en"}else{"name"}
    let aa=authors.filter(a=>some(a.at(k,default:none)))
    let uu=units.filter(u=>not en or tr(u)!=none)
    if aa.len()>0 {
      align(center,block(sticky:true,below:5pt,flow(aa.map(a=>{
        let n=a.affiliation_list.map(x=>x.name).dedup().filter(x=>x in uu).map(x=>str(units.position(u=>u==x)+1)+")")
        [#a.at(k)#if n.len()>0 {super(n.join(","))}]
      }).join(if en {"   "}else{"　　"}),font:if en {latin-serif}else{zh-kai},sz:if en {11.2pt}else{13.1pt},advance:19.3pt,locale:if en {"en"}else{"zh"})))
    }
    if uu.len()>0 {
      for u in uu {align(center,block(sticky:true,below:6.05pt,flow([
        #(units.position(x=>x==u)+1)) #if en {tr(u).name_en}else{u}
      ],sz:8.2pt,advance:14.25pt,locale:if en {"en"}else{"zh"})))}
    }
  }
  let fld(k,v,sticky:false)=if some(v) {block(sticky:sticky,above:6.05pt,[#strong(k)#v])}
  let band=(("〔收稿日期〕","received"),("〔基金项目〕","funding"))
    .filter(((_,k))=>named and some(val(k))).map(((s,k))=>[#strong(s)#h(.8em)#val(k)])
  let header(s)=align(center,block(sticky:true,above:14pt,below:12pt,text(font:zh-serif,weight:"bold",s)))
  set page(width:444.72pt,height:663.12pt,margin:(left:10.2pt,right:10.2pt,top:26pt,bottom:10.2pt),header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set footnote(numbering:n=>numbering("①",calc.max(1,n - if band.len()>0 {1}else{0})))
  show footnote.entry:set text(font:zh-serif,size:8.2pt,top-edge:8.2pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.05pt,spacing:6.05pt)
  let first-primary(node) = {
    if node.func() == heading and node.at("depth", default: 1) == 1 { node }
    else if node.has("children") {
      node.children.map(first-primary).find(x => x != none)
    }
    else if node.has("body") { first-primary(node.body) }
    else { none }
  }
  let first-raw-heading = first-primary(slots.at("body", default: []))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    let intro=first-raw-heading!=none and first-raw-heading.body==[引言]
    if n.len()>=4 {numbering("（1）",n.last())}
    else {((n.first() - if intro {1}else{0},)+n.slice(1)).map(str).join(".")}
  })
  show heading:set block(sticky:true,above:11pt,below:8pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-serif,size:9.7pt,weight:"regular")
  show heading.where(level:1):set text(size:13.1pt)
  show heading.where(level:2):set text(size:11.2pt)
  set table(stroke:none,inset:(x:4pt,y:3pt))
  show table:set text(size:8.2pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table:t=>{
    let h=t.children.at(0,default:none)
    if h!=none and h.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
    }else{t}
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set align(center)
  show figure.caption:set text(size:8.2pt)
  show figure.caption:set par(first-line-indent:0pt)
  v(64.7pt)
  align(center,block(sticky:true,below:9pt,[
    #text(font:zh-sans,size:19.7pt,weight:"bold",meta.title)#if band.len()>0 {footnote(numbering:_=>[],band.join(linebreak()))}
  ]))
  if some(val("subtitle")) {align(center,block(sticky:true,below:10pt,text(font:zh-kai,size:14.7pt,[——#val("subtitle")])) )}
  credits()
  pad(x:18.1pt,top:10pt,bottom:14pt,flow({
    fld("摘　要　",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {fld("关键词　",meta.keywords_list.join("　"),sticky:true)}
    if some(val("classification")) or some(val("doc_code")) {block(above:6.05pt,[
      #if some(val("classification")) {[#strong[中图分类号：]#val("classification")]}#if some(val("classification")) and some(val("doc_code")) {h(2em)}#if some(val("doc_code")) {[#strong[文献标识码：]#val("doc_code")]}
    ])}
  },sz:8.2pt,advance:14.25pt,just:true))
  flow(slots.body,indent:21pt,just:true)
  if named and "acknowledgements" in slots {flow(fld("致谢　",slots.acknowledgements),indent:21pt,just:true)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    header([参 考 文 献])
    show:flow.with(sz:8.2pt,advance:14.25pt)
    let all=slots.bib_entries
    render-bib(slots.at("bib_manual", default: none))
    for e in all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh") {
      block(width:100%,inset:(left:18.1pt),below:6.05pt,{
        set par(first-line-indent:(amount:-18.1pt,all:true))
        [#if e.target!=none {[#metadata(none)#label(e.target)]}#e.body]
      })
    }
  }
  if some(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
    if some(val("title_en")) {
      align(center,block(sticky:true,above:15pt,below:9pt,flow(text(weight:"bold",upper(val("title_en"))),font:latin-serif,sz:13.1pt,advance:19.3pt,locale:"en")))
    }
    credits(en:true)
    if "abstract-en" in slots {header(text(font:latin-serif,size:13.1pt,[Abstract]));flow(slots.at("abstract-en"),font:latin-serif,locale:"en",indent:21pt,just:true)}
    if meta.keywords_en_list.len()>0 {flow(fld("Key words　",meta.keywords_en_list.join("; ")),font:latin-serif,locale:"en")}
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
    render-appendix(slots.appendix,heading-style:header,flow:x=>flow(x,indent:21pt,just:true))
  }
  if named {flow(fld("〔作者简介〕　",val("first_author_bio")),sz:8.2pt,advance:14.25pt)}
}
