#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:),slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict","anonymous_conflict"), ("data_access","anonymous_data_access"), ("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let records=people.map(a=>a.affiliation_list).flatten()
  let orgs=records.map(u=>u.name).filter(has).dedup()
  let translation(n)=records.find(u=>u.name==n and has(u.at("name_en",default:"")))
  let byline(en:false)=people.map(a=>{
    let n=if en{a.at("name_en",default:"")}else{a.name}
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let ids=a.affiliation_list.map(u=>orgs.position(x=>x==u.name)).filter(i=>i!=none).map(i=>str(i+1)).dedup()
    if has(n){[#n#if orgs.len()>1 and ids.len()>0{super(ids.join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let institutions(en:false)=orgs.enumerate().filter(((i,n))=>not en or translation(n)!=none).map(((i,n))=>[
    #if orgs.len()>1{super(str(i+1))}
    #if en{translation(n).name_en}else{n}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let front(c,size:11pt,font:zh-serif,weight:"regular",where:left,sticky:false,above:5pt,below:5pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
      align(where,c)
    })
  }
  let field(label,value,en:false)=if has(value){
    front([#text(weight:"bold",font:if en{latin-serif}else{zh-strong},label) #value],font:if en{latin-serif}else{zh-serif})
  }
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:35%,stroke:.4pt),indent:0pt,gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
  front(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true,above:9pt,below:9pt)
  if people.len()>0{front(byline(),size:12pt,where:center,sticky:true)}
  if orgs.len()>0{front(institutions(),where:center,sticky:true)}
  if has(m("quick_reading")) or has(s("quick-reading")){
    front([文章快速阅读：],font:zh-strong,weight:"bold",sticky:true)
    if has(m("quick_reading")){front(m("quick_reading"))}
    if has(s("quick-reading")){s("quick-reading")}
  }
  if has(m("term_1")) or has(m("term_2")){
    front([文题释义：],font:zh-strong,weight:"bold",sticky:true)
    front(m("term_1"))
    front(m("term_2"))
  }
  if has(s("abstract")){
    front([摘要],font:zh-strong,weight:"bold",sticky:true)
    front(s("abstract"))
  }
  if meta.keywords_list.len()>0{field([关键词：],meta.keywords_list.join("；"))}
  if named{field([基金资助：],m("funding"))}
  field([试验注册：],m("trial_registration"))
  let has-english-content = (has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
    or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: "")))))
  if has-english-content {
    if has(m("title_en")){front(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,sticky:true)}
    if has(byline(en:true)){front(byline(en:true),font:latin-serif,where:center,sticky:true)}
    if orgs.any(n=>translation(n)!=none){front(institutions(en:true),font:latin-serif,where:center)}
    if has(s("abstract-en")){
      front([Abstract],font:latin-sans,weight:"bold",sticky:true)
      front(s("abstract-en"),font:latin-serif)
    }
    if meta.keywords_en_list.len()>0{field([Key words:],meta.keywords_en_list.join("; "),en:true)}
  }
  if named{
    field([Funding:],m("funding_en"),en:true)
    field([第一作者：],m("first_author_bio"))
    field([通讯作者：],m("corresponding_bio"))
    field([ORCID：],m("orcid"))
  }
  set heading(numbering:(..nums)=>{
    let a=nums.pos()
    numbering("1.1.1",a.first()-1,..a.slice(1))
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[ ｜ ])
  show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%,sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if named and has(s("acknowledgements")){field([致谢：],s("acknowledgements"))}
  if named{field([作者贡献：],m("contributions"))}
  field([利益冲突：],m("conflict"))
  field([数据开放获取声明：],m("data_access"))
  field([伦理审批：],m("ethics"))
  field([写作指南：],m("writing_guide"))
  field([文章查重：],m("originality_check"))
  if named{field([文章外审：],m("peer_review"))}
  if named{field([文章版权：],m("copyright"))}
  field([开放获取声明：],m("open_access"))
  field([AI 使用声明：],m("ai_disclosure"))
  let refs=if has(s("bibliography")){s("bibliography")}else{s("bib_manual")}
  if has(refs){
    heading(level:1)[参考文献 #h(.6em)#text(font:latin-sans)[References]]
    set par(justify:false)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  let render-appendix(doc) = {
    counter(heading).update(0)
    set heading(supplement: [附录], numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    })
    let nodes = doc.fields().at("children", default: (doc,))
    let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
    let part(content, letter) = {
      for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
      counter(math.equation).update(0)
      let num(n) = letter + str(n)
      show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      content
    }
    if cuts.len() == 0 {
      heading(numbering: none)[附录 A]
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
}
