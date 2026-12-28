#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  show: oni-caption-en-above
  show: oni-figures.with(translated:(image:[Fig.],table:[Tab.]))
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let all-units=authors.map(a=>a.affiliation_list).flatten()
  let units=all-units.map(u=>u.name).filter(has).dedup()
  let author(a,en:false)={
    let ix=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ix.len()>0 {super(ix.join(","))}]
  }
  let unit-list(en:false)=units.enumerate().map(((i,u))=>{
    let translated=all-units.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 {[#(i+1). ]}#if en and translated!=none {translated.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(body,font:zh-serif,weight:"regular",where:left,above:0pt,below:5.25pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:10.5pt,weight:weight)
    set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt,justify:where==left)
    align(where,body)
  })
  row(meta.title,weight:"bold",where:center,sticky:true)
  if authors.len()>0 {row(authors.map(a=>author(a)).join("，"),where:center,sticky:true)}
  if units.len()>0 {row([（#unit-list()）],where:center)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")) {row([中图分类号：#m("classification")　文献标志码：#m("document_code")])}
  if has(m("title_en")) {row(m("title_en"),font:latin-serif,weight:"bold",where:center,sticky:true)}
  if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(authors.filter(a=>a.at("name_en",default:"") not in (none,"")).map(a=>author(a,en:true)).join(", "),font:latin-serif,where:center,sticky:true)}
  if units.len()>0 and (authors.any(a=>a.at("name_en",default:"") not in (none,"")) or authors.any(a=>a.at("affiliation_list",default:()).any(u=>u.at("name_en",default:"") not in (none,"")))) {row([(#unit-list(en:true))],font:latin-serif,where:center)}
  if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  // Paper's contributor data belong in the first-page footer.
  if named and ("author_bio","corresponding_bio","funding").any(k=>has(m(k))) {
    let footer=block(width:100%,{
      set text(size:9pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
      line(length:35%,stroke:.4pt)
      if has(m("author_bio")) {[作者简介：#m("author_bio")];parbreak()}
      if has(m("funding")) {[基金项目：#m("funding")];parbreak()}
      if has(m("corresponding_bio")) {[通信作者：#m("corresponding_bio")]}
    })
    context {
      if measure(footer,width:160mm).height<=175pt {place(bottom,float:true,clearance:5pt,footer)}
      else{footer}
    }
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set block(above:5.25pt,below:5.25pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5.25pt,below:5.25pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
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
  if named and has(s("acknowledgements")) {row([#strong[致谢：]#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献],weight:"bold",sticky:true)
    render-bib(refs,size:10.5pt,leading:5.25pt,entry-spacing:5.25pt)
  }
}
