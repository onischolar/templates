#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let rec=au.map(a=>a.affiliation_list).flatten()
  let units=rec.map(u=>u.name).filter(has).dedup()
  let tr(u)=rec.find(x=>x.name==u and has(x.at("name_en",default:none)))
  let index(u)=str(units.position(x=>x==u)+1)
  let names(en:false)=au.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units and (not en or tr(u)!=none)).dedup().map(index)
    if has(n){[#n#if units.len()>1 and nums.len()>0{super(nums.join(","))}]}
  }).filter(has).join(if en{", "}else{"　"})
  let addresses(en:false)={
    let rows=units.filter(u=>not en or tr(u)!=none).map(u=>[#if units.len()>1{[#index(u). ]}#if en{tr(u).name_en}else{u}])
    if rows.len()>0{[(#rows.join(if en{[; ]}else{[；]}))]}
  }
  let row(c,size:10.5pt,pitch:15.8pt,font:zh-serif,where:left,weight:"regular",
    above:0pt,below:0pt,indent:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  let first=if g("first_page").match(regex("^[0-9]+$"))!=none{int(g("first_page"))}else{1}
  let issue=[保险研究#if has(g("year")){[ #g("year")年]}#if has(g("issue")){[第#g("issue")期]}]
  let short=if has(g("short_title")){g("short_title")}else{meta.title}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(x:67.2pt,top:80pt,bottom:72pt),header-ascent:10pt,
    header:context{
      set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
      let n=first+counter(page).get().first()-1
      if calc.even(n){
        align(center,short)
      }else{
        grid(columns:(1fr,1fr),align:(left,right),issue,text(font:latin-serif,weight:"bold")[INSURANCE STUDIES #if has(g("issue")){[No. #g("issue")]} #g("year")])
      }
      v(3pt)
      line(length:100%,stroke:.5pt)
    },
    footer:context align(if calc.even(first+counter(page).get().first()-1){left}else{right},
      text(font:latin-serif,size:10.5pt)[— #(first+counter(page).get().first()-1) —]))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:21pt,all:true),leading:5.3pt,spacing:5.3pt,justify:true)
  row(meta.title,font:zh-strong,size:24pt,pitch:30pt,weight:"bold",where:center,above:25pt,below:16pt,sticky:true)
  row(names(),font:zh-kai,size:14pt,pitch:20pt,where:center,below:10pt,sticky:true)
  row(addresses(),size:10.5pt,pitch:15.8pt,where:center,below:10pt,sticky:true)
  block(width:100%,inset:(x:20.9pt),{
    if has(s("abstract")){row([#strong[［摘 要］] #s("abstract")])}
    if meta.keywords_list.len()>0{row([#strong[［关键词］] #meta.keywords_list.join("；")])}
    let fields=(("classification","［中图分类号］"),("document_code","［文献标识码］"),("article_number","［文章编号］")).filter(p=>has(g(p.first())))
    if fields.len()>0{row(fields.map(((k,n))=>[#strong(n) #g(k)]).join(h(1em)))}
    if has(g("doi")){row([DOI: #g("doi")])}
  })
  let notes=(
    if named and has(g("funding")){[#strong[［基金项目］] #g("funding")]}else{[]},
    if named and has(g("author_bio")){[#strong[［作者简介］] #g("author_bio")]}else{[]}
  ).filter(has)
  if notes.len()>0{
    place(bottom,float:true,clearance:12pt,{
      line(length:33%,stroke:.5pt)
      for n in notes{row(n,size:9pt,pitch:14.25pt)}
    })
  }
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[#numbering("一",n.last())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{[#n.last()．]}
    else{[（#n.last()）]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt,justify:false)
  show heading:set block(sticky:true,above:5.3pt,below:5.3pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:15.8pt,below:15.8pt)
  show heading.where(level:2):set block(inset:(left:21pt))
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt,weight:"regular")
  set footnote.entry(separator:line(length:33%,stroke:.5pt),clearance:12pt,gap:4pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show footnote.entry:f=>{show super:ss=>ss.body;f}
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:15.8pt,below:15.8pt)
  show figure:set align(left)
  set figure(gap:4pt)
  set figure.caption(separator:h(.7em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:2.5pt))
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  set math.equation(numbering:"(1)",number-align:end)
  s("body")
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
    row([［参考文献］],font:zh-strong,weight:"bold",where:center,size:9pt,pitch:14.25pt,above:31.6pt,below:6pt,sticky:true)
    render-bib(s("bibliography"),size:9pt,leading:5.25pt)
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    row(g("title_en"),font:latin-serif,weight:"bold",where:center,size:14pt,pitch:18pt,above:31.6pt,below:6pt,sticky:true)
    row(names(en:true),font:latin-serif,where:center,below:5pt,sticky:true)
    row(addresses(en:true),font:latin-serif,where:center,below:8pt,sticky:true)
    if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0{row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
}
