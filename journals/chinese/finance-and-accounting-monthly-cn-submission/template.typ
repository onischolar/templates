#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_use: meta.at("ai_use_blind", default: "")) } else { meta }
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the existing front/end note collection does not retain notes here.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en","appendix") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let val(k)=meta.at(k,default:none)
  let some(v)=v!=none and v!=""
  let units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.name).filter(some).dedup()
  let fld(k,v,sticky:false)=if some(v) {block(sticky:sticky,above:4pt,[#strong(k)#v])}
  let sec(title)=block(sticky:true,above:10pt,below:6pt,text(font:zh-sans,weight:"bold",title))
  let flow(body,sz:10.5pt,advance:16pt,indent:0pt,just:false)={
    set text(font:zh-serif,size:sz,top-edge:sz,bottom-edge:0pt,lang:"zh")
    set par(leading:advance - sz,spacing:advance - sz,first-line-indent:(amount:indent,all:true),justify:just)
    body
  }
  let note-kind=<ckyk-text-note>
  let note-tag(n)=label("ckyk-note-"+str(n))
  let nc(n)=numbering("①",n)
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set heading(numbering:(..ns)=>{
    let n=ns.pos()
    numbering(if n.len()==1 {"一、"}else if n.len()==2 {"（一）"}else if n.len()==3 {"1."}else{"（1）"},n.last())
  })
  show heading:set block(sticky:true,above:9pt,below:5pt)
  show heading:set text(font:zh-sans,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:_=>none
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set align(center)
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:.5pt+black,inset:(x:3pt,y:3pt))
  show table:set text(size:9pt)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  align(center,block(sticky:true,below:7pt,text(font:zh-sans,size:16pt,weight:"bold",meta.title)))
  if some(val("subtitle")) {align(center,block(sticky:true,below:6pt,text(size:13pt,[——#val("subtitle")])) )}
  if some(val("title_en")) {align(center,block(sticky:true,below:7pt,text(font:latin-serif,size:12pt,val("title_en"))))}
  if authors.len()>0 {
    align(center,block(sticky:true,below:5pt,authors.map(a=>{
      let nums=a.affiliation_list.map(u=>u.name).dedup().filter(n=>n in units).map(n=>str(units.position(x=>x==n)+1))
      [#a.name#if units.len()>1 and nums.len()>0 {super(nums.join(","))}]
    }).join("，")))
  }
  if units.len()>0 {align(center,block(sticky:true,below:6pt,units.map(u=>[
    #if units.len()>1 {[#(units.position(x=>x==u)+1). ]}#u
  ]).join("；")))}
  flow({
    fld("摘要：",slots.at("abstract",default:none),sticky:meta.keywords_list.len()>0)
    if meta.keywords_list.len()>0 {fld("关键词：",meta.keywords_list.join("；"))}
    if some(val("clc")) or some(val("doc_code")) {
      block(above:4pt,[
        #if some(val("clc")) {[中图分类号：#val("clc")]}#if some(val("clc")) and some(val("doc_code")) {h(2em)}#if some(val("doc_code")) {[文献标识码：#val("doc_code")]}
      ])
    }
    if named {fld("基金项目：",val("funding"))}
  })
  {
    show footnote:n=>context {
      let i=query(selector(note-kind).before(here(),inclusive:false)).len()+1
      [#metadata(n.body)#note-kind#super(link(note-tag(i),nc(i)))]
    }
    flow(slots.body,indent:2em,just:true)
  }
  if named and some(slots.at("acknowledgements",default:none)){sec([致谢]);flow(slots.acknowledgements,indent:2em,just:true)}
  if some(val("ai_use")) {flow(fld("生成式人工智能工具使用说明：",val("ai_use")))}
  context {
    let entries=query(note-kind)
    if entries.len()>0 {
      sec([注释])
      for (i,e) in entries.enumerate() {
        block(above:4pt,below:4pt,[#metadata(none)#note-tag(i+1)#link(e.location(),nc(i+1))#h(.4em)#e.value])
      }
    }
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    sec([参考文献])
    show:flow.with(sz:9pt,advance:14pt)
    slots.at("bib_manual", default: none)
    let sorted=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
    let zh=sorted.filter(e=>e.lang=="zh")
    let external=sorted.filter(e=>e.lang!="zh")
    for group in (if slots.bib_entries.any(e=>e.label!=none){(slots.bib_entries,)}else{(zh,external)}) {
      if group.len()>0 {
        if group==external and zh.len()>0 {v(4pt)}
        for e in group {
          block(width:100%,below:5pt,{
            set par(hanging-indent:18pt)
            [#if e.target!=none {[#metadata(none)#label(e.target)]}#if e.label!=none{[#e.label ]}#e.body]
          })
        }
      }
    }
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
    render-appendix(slots.appendix,heading-style:sec,flow:x=>flow(x,indent:2em,just:true))
  }
  let card(a,n)={
    let info(k)=a.at(k,default:if some(val("card_"+k)) {val("card_"+k).split("\n").at(n,default:"")}else{""})
    let content(k)=if some(info(k)) {info(k)}else{[]}
    let c(span,it)=table.cell(colspan:span,it)
    let unit=a.affiliation_list.map(x=>x.name).filter(some).dedup().join("；")
    let widths=(85,139,60,19,47,12,73,42,61,32,28,22,70)
    flow({
      align(center,block(sticky:true,below:8pt,[#strong[作者信息表]（建“作者档案”用）]))
      table(columns:widths.map(n=>n*1fr),align:(x,y)=>if x==0 {center}else{left},stroke:.65pt+black,
        inset:(x:3pt,y:5pt),
        [作者姓名],a.name,[性别],c(2,content("sex")),c(2,[出生年月]),c(2,content("birth")),c(2,[籍贯]),c(2,content("hometown")),
        [毕业院校],c(4,content("graduated_from")),c(2,[已获学位]),c(2,content("earned_degree")),c(2,[专业]),c(2,content("earned_major")),
        [在读院校],c(4,content("study_at")),c(2,[在读学位]),c(2,content("study_degree")),c(2,[专业]),c(2,content("study_major")),
        [工作单位],c(4,unit),c(2,[研究方向]),c(6,content("research_area")),
        [工作岗位],c(4,content("position")),c(2,[技术职称]),c(2,content("academic_rank")),c(3,[是否博导]),content("doctoral_advisor"),
        [近五年在财会月刊发论文后被引用的具体情况],c(12,block(above:2pt,below:4pt,[
          #content("monthly_citations")
          #linebreak()
          （请每篇文章分别注明被C刊、核心期刊、普刊、博士论文、硕士论文等的引用数据）
        ])),
        [近五年在其它刊物发论文的题目、刊名和期数],c(12,content("other_publications")),
        [通讯地址],c(7,content("mail_address")),c(2,[邮政编码]),c(3,content("postcode")),
        [常用手机],c(3,content("mobile")),c(2,[电话]),c(2,content("phone")),c(2,[电子邮箱]),c(3,content("email")),
      )
      block(above:5pt,[说明：请各位投稿人务必认真、如实地填写上述《作者信息表》])
    },sz:9pt,advance:14pt)
  }
  if named {
    for (i,a) in authors.enumerate() {
      pagebreak(weak:true)
      card(a,i)
    }
  }
}
