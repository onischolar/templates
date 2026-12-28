#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let signed=not meta.is_blind
  let authors=if signed {meta.authors}else{()}
  let affiliations=authors.map(a=>a.affiliation_list).flatten()
  let units=affiliations.map(u=>u.name).filter(has).dedup()
  let en-unit(n)={
    let u=affiliations.find(u=>u.name==n and has(u.at("name_en",default:"")))
    if u==none {n}else{u.name_en}
  }
  let people(en:false)=authors.filter(a => not en or a.at("name_en", default: "") not in (none, "")).map(a=>{
    let ids=a.affiliation_list.map(u=>u.name).filter(n=>n in units).dedup().map(n=>str(units.position(v=>v==n)+1))
    [#if en and has(a.at("name_en",default:"")) {a.name_en}else{a.name}#if ids.len()>0 {super(ids.join(","))}#if not en and a.at("corresponding",default:false) {super("*")}]
  }).join(if en {", "}else{"，"})
  let orgs(en:false)=units.enumerate().map(((i,u))=>[
    #(i+1). #if en {en-unit(u)}else{u}
  ]).join(linebreak())
  set document(title:meta.title,author:authors.map(a=>a.name))
  // Explicit single-column review format; Word's 1800-twip lateral margins.
  set page(paper:"a4",margin:(x:31.75mm,y:25.4mm))
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.4pt,spacing:8.4pt,justify:true)
  set footnote.entry(separator:line(length:35%,stroke:.45pt),clearance:6pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:true)
  let row(c,size:10.5pt,font:zh-serif,weight:"regular",where:left,lead:8.4pt,above:0pt,below:0pt,sticky:false)=block(width:100%,sticky:sticky,above:above,below:below,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:where==left)
    align(where,c)
  })
  if has(m("innovation")) {row([#strong[文章创新点：]#m("innovation")],below:9pt)}
  let dates=if signed {
    (
      if has(m("received_date")) {[收稿日期：#m("received_date")]},
      if has(m("revised_date")) {[修订日期：#m("revised_date")]},
    ).filter(has)
  }else{()}
  let notes=if signed {
    (
      if dates.len()>0 {dates.join([；])},
      if has(m("funding")) {[#strong[基金项目]：#m("funding")]},
      if has(m("author_bio")) {[#strong[作者简介]：#m("author_bio")]},
      if has(m("corresponding_bio")) {[#strong[\*通信作者]：#m("corresponding_bio")]},
    ).filter(has)
  }else{()}
  row([#meta.title#if notes.len()>0 {footnote(numbering:_=>[],notes.join(linebreak()))}],size:18pt,font:zh-sans,sticky:true,below:9pt)
  if notes.len()>0 {counter(footnote).update(0)}
  if has(m("subtitle")) {row([——#m("subtitle")],size:14pt,sticky:true,below:7pt)}
  if authors.len()>0 {row(people(),size:14pt,sticky:true,below:5pt)}
  if units.len()>0 {row(orgs(),below:8pt)}
  if has(s("abstract")) {row([#strong[摘　要：]#s("abstract")])}
  if meta.keywords_list.len()>0 {row([#strong[关键词：]#meta.keywords_list.join("；")])}
  let codes=()
  if has(m("classification")) {codes.push([中图分类号：#m("classification")])}
  if has(m("document_code")) {codes.push([文献标志码：#m("document_code")])}
  if codes.len()>0 {row(codes.join([　　]),below:8pt)}
  if has(m("section")) {row([·#m("section")·],size:14pt,below:8pt)}
  let body=s("body")
  let heads=if body==none {()}else{body.fields().at("children",default:(body,)).filter(c=>c.func()==heading)}
  let first=heads.at(0,default:none)
  let intro=first!=none and first.body in ([引言],[前言],[绪论])
  set heading(numbering:(..args)=>{
    let n=args.pos()
    if intro {n.at(0)-=1}
    [#numbering("1.1",..n)#h(1em)]
  },supplement:[节])
  show heading:set text(font:zh-sans,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-serif,size:14pt,weight:"regular")
  show heading.where(level:3):set text(font:zh-serif,size:10.5pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:9.45pt,below:9.45pt,sticky:true)
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]),layout:p=>{
    let captions={p.words;p.captions}
    if p.above {captions}
    p.body
    if p.note!=none {
      if p.kind==table {row([注：#p.note],size:7.5pt,lead:4.5pt,above:4pt)}
      else{row(p.note,size:9pt,lead:5pt,where:center,above:4pt)}
    }
    if not p.above {captions}
    p.footnotes
  })
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(1em))
  show figure.caption:set text(font:zh-sans,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,justify:false)
  show figure.caption:set align(center)
  show figure:set block(above:8.4pt,below:8.4pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table.cell:set text(font:zh-serif,size:7.5pt)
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
  if signed and has(s("acknowledgements")) {row([#strong[致谢]　#s("acknowledgements")],font:zh-kai,above:8pt)}
  let manual=s("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if has(manual) or refs.len()>0 {
    row([参考文献（References）：],font:zh-strong,size:9pt,sticky:true,above:8pt,below:5pt)
    set text(font:zh-serif,size:7.5pt)
    set par(first-line-indent:0pt,justify:false,leading:4.5pt,spacing:4.5pt)
    if has(manual) {
      render-bib(manual,size:7.5pt,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:15pt)
 parbreak()}
    {
      let ordered=if refs.any(e=>e.label!=none){refs}else{refs.sorted(key:e=>(if e.lang=="zh" {1}else{0},e.order))}
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:15pt,leading:4.5pt,entry-spacing:4.5pt)
    }
  }
  {
    set text(font:latin-serif,lang:"en")
    if has(m("title_en")) {row(m("title_en"),font:latin-serif,size:16pt,weight:"bold",sticky:true,above:9pt,below:6pt)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) {row(people(en:true),font:latin-serif,size:14pt,sticky:true,below:4pt)}
    if units.len()>0 and (authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")) or authors.any(oni-a => oni-a.at("affiliation_list", default: ()).any(oni-u => oni-u.at("name_en", default: "") not in (none, "")))) {row(emph(orgs(en:true)),font:latin-serif,below:6pt)}
    if has(s("abstract-en")) {row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
    if meta.keywords_en_list.len()>0 {row([#strong[Key words: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  }
  if has(s("abstract-long-zh")) {
    row([中文长摘要：],font:zh-strong,sticky:true,above:8pt)
    s("abstract-long-zh")
  }
}
