#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let meta = if meta.is_blind { meta + (ai_statement: meta.at("ai_statement_blind", default: "")) } else { meta }
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("conflict_statement","anonymous_conflict_statement"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
  show: oni-academic-defaults
  show: oni-figures.with(translated: (image:[Fig.],table:[Table]))
  let val(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let present(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let people=if named {meta.authors}else{()}
  let affiliations=people.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(a=>a.name).filter(present).dedup()
  let english-authors = people.filter(a => present(a.at("name_en", default: "")))
  let byline(en:false)=(if en { english-authors } else { people }).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>v==u)+1))
    [#if en and present(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }).join(if en {", "}else{"，"})
  let institutions(en:false)=units.enumerate().map(((i,u))=>{
    let a=affiliations.find(x=>x.name==u and present(x.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:20mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let line(c,size:10.5pt,font:zh-serif,weight:"regular",pos:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:pos==left)
    align(pos,c)
  })
  line(meta.title,size:16pt,font:zh-strong,weight:"bold",pos:center,below:8pt,sticky:true)
  if people.len()>0 {line(byline(),pos:center,sticky:true)}
  if units.len()>0 {line(institutions(),size:9pt,pos:center)}
  if present(slot("abstract")) {line([*摘要：*#slot("abstract")])}
  if meta.keywords_list.len()>0 {line([*关键词：*#meta.keywords_list.join("；")])}
  if present(val("classification")) {line([*中图分类号：*#val("classification")])}
  if present(val("title_en")) or present(slot("abstract-en")) or meta.keywords_en_list.len()>0 or english-authors.len() > 0 {
    if present(val("title_en")) {line(val("title_en"),font:latin-serif,size:14pt,weight:"bold",pos:center,above:6pt,sticky:true)}
    if english-authors.len() > 0 {line(byline(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (english-authors.len() > 0 or affiliations.any(a => present(a.at("name_en", default: "")))) {line(institutions(en:true),font:latin-serif,size:9pt,pos:center)}
    if present(slot("abstract-en")) {line([*Abstract:* #slot("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {line([*Keywords:* #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if named and ("received","revised","funding","author_bio","corresponding_bio","citation_format").any(k=>present(val(k))) {
    footnote(numbering:n=>[],{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
      for (k,label) in (("received","收稿日期"),("revised","改回日期"),("author_bio","作者简介"),("corresponding_bio","通信作者"),("funding","基金项目"),("citation_format","引用格式")) {
        if present(val(k)) {block([#label：#val(k)])}
      }
    })
    counter(footnote).update(0)
  }
  let body=slot("body")
  let intro=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let hidden=intro!=none and intro.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if hidden and n.first()==1 {[]}
    else {numbering("1.1.1.1",..(if hidden {(n.first()-1,)+n.slice(1)}else{n}))}
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading.where(level:1):h=>if hidden and h.body==intro.body {[]}else{h}
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[　])
  show figure.caption:set text(size:9pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(supplement:[式],numbering:"(1)")
  body
  if named and present(slot("acknowledgements")) {line([*致谢：*#slot("acknowledgements")])}
  if named and present(val("author_contributions")) {line([*作者贡献：*#val("author_contributions")])}
  if present(val("conflict_statement")) {line([*利益冲突：*#val("conflict_statement")])}
  if present(val("ai_statement")) {line([*AI使用声明：*#val("ai_statement")])}
  let manual=slot("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if present(manual) or refs.len()>0 {
    line([[参考文献]],weight:"bold",above:5.25pt,sticky:true)
    if present(manual) {render-bib(manual,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:21pt)
    }else{
      if refs.len()>0 {
        let ordered=refs.filter(e=>e.lang=="zh").sorted(key:e=>e.order)+refs.filter(e=>e.lang!="zh").sorted(key:e=>e.order)
        oni-bib-default(mode:"hanging",entries:ordered,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:21pt)
      }
    }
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
  if present(slot("appendix")) { render-appendix(slot("appendix")) }
}
