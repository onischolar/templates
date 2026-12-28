#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(u=>u.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ix=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if ix.len()>0 and units.len()>1 {super(ix.join(","))}]
  }).join(if en {", "}else{"，"})
  let locations(en:false)=units.enumerate().map(((i,u))=>{
    let v=aff.find(x=>x.name==u and has(x.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and v!=none {v.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.75mm,right:31.75mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  // The current editorial submission form requests yellow highlighting of linked in-text references.
  let targets=slots.bib_entries.filter(e=>e.target!=none).map(e=>label(e.target))
  show link:ln=>if ln.dest in targets {highlight(fill:rgb("#ffff00"),ln)}else{ln}
  let row(body,size:10.5pt,font:zh-serif,weight:"regular",where:left,above:0pt,below:6pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:where==left)
    align(where,body)
  })
  row(meta.title,size:18pt,font:zh-strong,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {row(names(),font:zh-kai,where:center,sticky:true)}
  if units.len()>0 {row([(#locations())],where:center)}
  if has(s("abstract")) {row([#text(font:zh-strong,weight:"bold")[摘要：]#s("abstract")],font:zh-kai)}
  if meta.keywords_list.len()>0 {row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],font:zh-kai)}
  if has(m("classification")) {row([中图分类号：#m("classification")　文献标志码：#m("document_code")])}
  if named and has(m("funding")) {row([#strong[基金项目：]#m("funding")])}
  if named and has(m("funding_en")) {row(m("funding_en"),font:latin-serif)}
  if has(m("title_en")) {row(m("title_en"),size:14pt,font:latin-serif,weight:"bold",where:center,above:6pt,sticky:true)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,where:center,sticky:true)}
  if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#locations(en:true))],font:latin-serif,where:center)}
  if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:14pt)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:10.5pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式],number-align:right)
  body
  if has(s("appendix")) {
    let appendix-content = s("appendix")
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],size:14pt,font:zh-strong,weight:"bold",sticky:true)
    render-bib(refs,size:10.5pt,leading:4.5pt,entry-spacing:4.5pt)
  }
  if named {
    if has(m("author_bio")) {row([#strong[作者简介：]#m("author_bio")])}
    if ("contact_name","contact_phone","contact_email").any(k=>has(m(k))) {
      row([通信作者联系方式：],font:zh-strong,weight:"bold",sticky:true)
      if has(m("contact_name")) {row([文章联系人姓名：#m("contact_name")])}
      if has(m("contact_phone")) {row([联系电话：#m("contact_phone")])}
      if has(m("contact_email")) {row([E-mail：#m("contact_email")])}
    }
  }
}
