#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-caption-en-above
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let english=g("manuscript_lang")=="en"
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if en and not has(n) and a.name.match(regex("^\\p{Latin}[\\p{Latin} .’'\\-]+$"))!=none{n=a.name}
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none))
      .dedup().map(index)
    let flag=a.at("corresponding",default:false)
    if not en and n.clusters().len()==2 and n.match(regex("^\p{Han}+$"))!=none{
      n=n.clusters().join(" ")
    }
    if has(n){
      [#n#if units.len()>1 and nums.len()>0 or flag{
        super(nums.join(",")+(if flag{"*"}else{""}))
      }]
    }
  }).filter(has).join(if en{", "}else{"，"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>
      [#if units.len()>1{[#index(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:9pt,pitch:15.6pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:90pt,y:72pt),numbering:"1",number-align:center)
  set text(font:zh-serif,size:9.5pt,lang:if english{"en"}else{"zh"},top-edge:9.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:19pt,all:true),leading:6.1pt,spacing:6.1pt,justify:true)
  let zh-front(title-size:24pt)={
    row(meta.title,size:title-size,pitch:title-size + 7pt,font:zh-serif,weight:"bold",
      where:center,below:15.6pt,sticky:true)
    row(names(),size:10.5pt,where:center,below:5pt,sticky:true)
    row(addresses(),where:center,below:12pt,sticky:true)
    if has(s("abstract")){row([#strong[摘 要：]#s("abstract")])}
    if meta.keywords_list.len()>0{
      row([#strong[关键词：]#meta.keywords_list.join("；")],below:8pt)
    }
  }
  let en-front(title-size:10.5pt)={
    row(g("title_en"),font:latin-serif,size:title-size,pitch:calc.max(15.6pt,title-size + 6pt),
      where:center,above:8pt,below:8pt,sticky:true)
    row(names(en:true),font:latin-serif,where:center,below:5pt,sticky:true)
    row(addresses(en:true),font:latin-serif,where:center,below:8pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{
      row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)
    }
  }
  if english{en-front();zh-front(title-size:16pt)}
  else{
    zh-front()
    if (has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0
      or meta.authors.any(a => has(a.at("name_en", default: "")) or a.affiliation_list.any(u => has(u.at("name_en", default: ""))))) {en-front()}
  }
  let fields=(
    if has(g("clc")){[中图分类号：#g("clc")]}else{[]},
    if has(g("document_code")){[文献标志码：#g("document_code")]}else{[]},
    if has(g("article_number")){[文章编号：#g("article_number")]}else{[]}
  ).filter(has)
  if fields.len()>0{row(fields.join(h(1em)),above:8pt)}
  if english and fields.len()>0{
    let ef=(
      if has(g("clc")){[CLC number: #g("clc")]}else{[]},
      if has(g("document_code")){[Document code: #g("document_code")]}else{[]},
      if has(g("article_number")){[Article ID: #g("article_number")]}else{[]}
    ).filter(has)
    row(ef.join(h(1em)),font:latin-serif)
  }
  if has(g("doi")){row([DOI: #g("doi")],font:latin-serif)}
  let notes=(
    if has(g("received")){[收稿日期：#g("received")]}else{[]},
    if named and has(g("funding")){[基金项目：#g("funding")]}else{[]},
    if named and has(g("first_author")){[第一作者简介：#g("first_author")]}else{[]},
    if named and has(g("correspondence")){[\*通信作者简介：#g("correspondence")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:15.6pt,{
      line(length:30%,stroke:.5pt)
      for n in notes{row(n,size:9pt)}
    })
  }
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:9.5pt,weight:"regular")
  show heading.where(level:1):set text(weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6.1pt,spacing:6.1pt,justify:false)
  show heading:set block(sticky:true,above:6.1pt,below:6.1pt)
  show heading.where(level:1):set block(above:15.6pt,below:15.6pt)
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:6.6pt,spacing:6.6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:15.6pt,below:15.6pt)
  set figure(gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-serif,size:7.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,stroke:none,inset:(x:2.5pt,y:2.5pt))
  show table:t=>{
    let head=t.children.at(0,default:none)
    if head!=none and head.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:1.5pt),
        ..head.children,table.hline(stroke:.75pt)),..t.children.slice(1),table.hline(stroke:1.5pt))
    }else{t}
  }
  show table.cell:set text(font:zh-serif,size:7.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1"):h=>if h.body in ([前言],[引言],[绪论],[Introduction]){
      block(height: 0pt)
      counter(heading).update(0)
    }else{h}
    s("body")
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
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("bibliography")){
    row([参考文献：],size:9pt,font:zh-serif,weight:"bold",above:15.6pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:7.5pt,leading:4.5pt)
  }
}
