#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let authors=if named {meta.authors}else{()}
  let aff=authors.map(a=>a.affiliation_list).flatten()
  let units=aff.map(a=>a.name).filter(has).dedup()
  let names(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(v=>u==v)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if units.len()>1 and ids.len()>0 {super(ids.join(","))}]
  }).join(if en {", "}else{"，"})
  let addresses(en:false)=units.enumerate().map(((i,u))=>{
    let a=aff.find(v=>v.name==u and has(v.at("name_en",default:"")))
    [#if units.len()>1 {super(str(i+1))}#if en and a!=none {a.name_en}else{u}]
  }).join(if en {"; "}else{"；"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:20mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.25pt,spacing:5.25pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,pos:left,weight:"regular",above:0pt,below:5pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:pos==left)
    align(pos,c)
  })
  row(meta.title,font:zh-strong,size:16pt,weight:"bold",pos:center,below:10pt,sticky:true)
  if authors.len()>0 {row(names(),size:11pt,pos:center,sticky:true)}
  if units.len()>0 {row([（#addresses()）],pos:center,size:9pt)}
  if has(s("abstract")) {row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  if has(m("classification")) or has(m("document_code")) {
    row([#if has(m("classification")) [中图分类号：#m("classification")]#if has(m("document_code")) [　文献标识码：#m("document_code")]],size:9pt)
  }
  if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 or authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:14pt,pos:center,weight:"bold",above:7pt,sticky:true)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(names(en:true),font:latin-serif,pos:center,sticky:true)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row([(#addresses(en:true))],font:latin-serif,size:9pt,pos:center)}
    if has(s("abstract-en")) {row([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  let body=s("body")
  let first=if body==none {none}else{body.at("children",default:(body,)).find(x=>x.func()==heading and x.depth==1)}
  let intro=first!=none and first.body in ([引言],[前言],[绪论],[Introduction])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    numbering("1.1.1.1",..(if intro {(n.first()-1,)+n.slice(1)}else{n}))
  },supplement:[节])
  show heading:set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:7pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:12pt)
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(font:zh-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:5pt,below:5pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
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
  if named and has(m("funding")) {row([基金项目：#m("funding")],above:8pt)}
  if named and has(s("acknowledgements")) {row([致谢：#s("acknowledgements")])}
  let manual=s("bib_manual")
  let refs=s("bibliography")
  if has(refs) {
    row([参考文献：],font:zh-strong,size:10.5pt,weight:"bold",above:8pt,sticky:true)
    render-bib(refs,size:9pt,leading:3pt,entry-spacing:3pt)
  }
  if named and has(m("author_bio")) {row([作者简介：#m("author_bio")],above:8pt)}
  if named and has(m("correspondence")) {row([通信作者：#m("correspondence")])}
}
